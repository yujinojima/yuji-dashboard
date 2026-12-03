"""Regime allocator hook.

Reads:
  - Latest approved regime tick from regime-log.jsonl
  - Routing matrix from regime-strategy-matrix.md (parsed for prim×state cells)

Writes:
  - book_weights.json — capital weights for champion / challenger-a / challenger-b
  - active_prims.json — list of prims allowed to deploy capital this tick
  - Optionally: writes back the active_prims/deactivated_prims/book_weights into
    the latest regime-log.jsonl line via a separate enrichment pass.

Hard rule: this is a *gate*, never an executor. It does not place orders. The
freqtrade strategies read book_weights.json and active_prims.json and decide
their own behaviour from there.

Usage:
    python regime_allocator.py \
        --regime-log ai-core/millionaire/state/regime-log.jsonl \
        --matrix ai-core/millionaire/knowledge/equities/regime-strategy-matrix.md \
        --out-dir ai-core/millionaire/state/allocator/
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

# Default freqtrade book bias (mirror of regime-strategy-matrix.md "Freqtrade book bias" section)
BOOK_STATE_BIAS: dict[str, set[str]] = {
    "champion": {"S1_calm_balance", "S2_active_rotation", "S3_healthy_uptrend"},
    "challenger-a": {"S3_healthy_uptrend", "S5_pre_event_coil", "S6_squeeze_chase"},
    "challenger-b": {"S4_liquidation", "S6_squeeze_chase"},
}

# Sizing semantics
SIZE_FULL = 1.0
SIZE_HALF = 0.5
SIZE_NONE = 0.0


@dataclass
class MatrixEntry:
    prim: str
    state_to_size: dict[str, float]   # state label → size multiplier (0, 0.5, 1.0)


def parse_matrix(path: Path) -> list[MatrixEntry]:
    """Parse regime-strategy-matrix.md tables into structured entries.

    Looks for rows of the form:
      | `prim-name` | ✅ | ⚠ | 🚫 | — | ... |
    The header row determines state ordering (S1..S6 in plain names).
    Multiple tables in the file are unioned.
    """
    text = path.read_text(encoding="utf-8")
    lines = text.splitlines()

    state_order: list[str] = []
    entries: dict[str, dict[str, float]] = {}

    plain_to_label = {
        "S1": "S1_calm_balance",
        "S2": "S2_active_rotation",
        "S3": "S3_healthy_uptrend",
        "S4": "S4_liquidation",
        "S5": "S5_pre_event_coil",
        "S6": "S6_squeeze_chase",
        "Calm": "S1_calm_balance",
        "Rotation": "S2_active_rotation",
        "Uptrend": "S3_healthy_uptrend",
        "Liquidation": "S4_liquidation",
        "Pre-event": "S5_pre_event_coil",
        "Squeeze": "S6_squeeze_chase",
    }

    in_table = False
    header_cells: list[str] = []
    for ln in lines:
        if not ln.strip().startswith("|"):
            in_table = False
            continue

        cells = [c.strip() for c in ln.strip().strip("|").split("|")]
        # Detect header row
        if any("S1" in c or "Calm" in c for c in cells):
            header_cells = cells
            # Map header columns (skipping first prim-name column) to canonical states
            state_order = []
            for c in cells[1:]:
                # find first matching key
                match = next((plain_to_label[k] for k in plain_to_label if k in c), None)
                state_order.append(match)
            in_table = True
            continue
        # Skip the alignment row :---:
        if all(re.fullmatch(r":?-+:?", c) for c in cells):
            continue
        if not in_table or not state_order:
            continue

        prim_cell = cells[0]
        m = re.search(r"`([a-z0-9_\-]+)`", prim_cell)
        if not m:
            continue
        prim = m.group(1)

        sizes: dict[str, float] = {}
        for col_idx, state_label in enumerate(state_order):
            if state_label is None or col_idx + 1 >= len(cells):
                continue
            cell = cells[col_idx + 1]
            if "✅" in cell:
                sizes[state_label] = SIZE_FULL
            elif "⚠" in cell:
                sizes[state_label] = SIZE_HALF
            elif "🚫" in cell:
                sizes[state_label] = SIZE_NONE
            # "—" or anything else → not applicable; absent from sizes map

        if prim in entries:
            entries[prim].update(sizes)
        else:
            entries[prim] = sizes

    return [MatrixEntry(prim=p, state_to_size=s) for p, s in entries.items()]


def latest_approved_tick(regime_log: Path) -> dict | None:
    """Read regime-log.jsonl backwards and return the latest is_approved=True line."""
    if not regime_log.exists():
        return None
    # Simple but inefficient on huge files; fine for our scale (one line per tick).
    last_approved = None
    with regime_log.open("r", encoding="utf-8") as f:
        for ln in f:
            ln = ln.strip()
            if not ln:
                continue
            try:
                obj = json.loads(ln)
            except json.JSONDecodeError:
                continue
            if obj.get("is_approved"):
                last_approved = obj
    return last_approved


def compute_allocation(
    tick: dict,
    matrix: list[MatrixEntry],
) -> tuple[list[str], list[str], dict[str, float]]:
    """Return (active_prims, deactivated_prims, book_weights) for the given tick."""
    label = tick.get("label", "")
    active: list[str] = []
    deactivated: list[str] = []

    for entry in matrix:
        size = entry.state_to_size.get(label, SIZE_NONE)
        if size > 0:
            active.append(entry.prim)
        else:
            # Deactivated only if the prim has any non-zero entry in the matrix
            # (otherwise it's structurally N/A and not worth listing).
            if any(s > 0 for s in entry.state_to_size.values()):
                deactivated.append(entry.prim)

    book_weights = {
        book: 1.0 if label in states else 0.0
        for book, states in BOOK_STATE_BIAS.items()
    }

    # In transition or unknown labels, all books idle.
    if label.startswith("S?_"):
        book_weights = {b: 0.0 for b in BOOK_STATE_BIAS}

    return sorted(active), sorted(deactivated), book_weights


# Exploration floor: a book the matrix says is appropriate stays at least this
# weight even if trust is low, so it can keep earning data to recover.
TRUST_FLOOR = 0.1


def apply_trust_haircut(
    book_weights: dict[str, float],
    label: str,
    trust_path: Path,
) -> tuple[dict[str, float], dict]:
    """Scale matrix-derived book weights by the Beta-posterior trust score.

    Reads state/learning/trust_scores.json. For each book with non-zero matrix
    weight, multiplies by the (book, regime) posterior mean if available, else
    by the book-level mean, else leaves it unchanged. Books with matrix
    weight 0 are not adjusted (they're structurally off).

    Returns (adjusted_weights, debug) where debug captures the inputs the
    allocator used so the dashboard can explain decisions.
    """
    debug = {
        "trust_scores_loaded": False,
        "per_book": {},
    }
    if not trust_path.exists():
        return book_weights, debug

    try:
        scores = json.loads(trust_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return book_weights, debug
    debug["trust_scores_loaded"] = True
    debug["trust_ts"] = scores.get("ts")
    debug["trades_in_window"] = scores.get("trades_in_window")

    by_br = scores.get("by_book_regime", {}) or {}
    by_b = scores.get("by_book", {}) or {}

    adjusted: dict[str, float] = {}
    for book, w in book_weights.items():
        if w <= 0:
            adjusted[book] = 0.0
            debug["per_book"][book] = {"matrix_weight": w, "trust_used": None, "final": 0.0, "source": "matrix_zero"}
            continue
        # Prefer book × regime score; fall back to book-level
        br = by_br.get(book, {}).get(label)
        bo = by_b.get(book)
        if br and br.get("n", 0) > 0:
            trust = float(br["posterior_mean"])
            source = f"book_regime:n={br['n']}"
        elif bo and bo.get("n", 0) > 0:
            trust = float(bo["posterior_mean"])
            source = f"book:n={bo['n']}"
        else:
            trust = 1.0  # no data — neutral, run at full matrix weight
            source = "no_data"

        scaled = w * trust
        # Floor only when we have data — no_data should pass through at full weight
        if source != "no_data":
            scaled = max(TRUST_FLOOR, scaled)
        scaled = min(1.0, scaled)
        adjusted[book] = round(scaled, 4)
        debug["per_book"][book] = {
            "matrix_weight": w,
            "trust_used": trust,
            "final": adjusted[book],
            "source": source,
        }
    return adjusted, debug


def write_outputs(
    out_dir: Path,
    tick: dict,
    active: list[str],
    deactivated: list[str],
    book_weights: dict[str, float],
    trust_debug: dict | None = None,
) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    payload = {
        "ts": tick["ts"],
        "label": tick["label"],
        "classifier_version": tick["classifier_version"],
        "active_prims": active,
        "deactivated_prims": deactivated,
        "book_weights": book_weights,
    }
    if trust_debug is not None:
        payload["trust_debug"] = trust_debug
    (out_dir / "current.json").write_text(
        json.dumps(payload, indent=2, sort_keys=False),
        encoding="utf-8",
    )
    (out_dir / "active_prims.json").write_text(
        json.dumps({"active_prims": active, "ts": tick["ts"]}, indent=2),
        encoding="utf-8",
    )
    (out_dir / "book_weights.json").write_text(
        json.dumps({"book_weights": book_weights, "ts": tick["ts"]}, indent=2),
        encoding="utf-8",
    )


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description="Regime → strategy allocator")
    p.add_argument("--regime-log", required=True)
    p.add_argument("--matrix", required=True)
    p.add_argument("--out-dir", required=True)
    args = p.parse_args(argv)

    matrix = parse_matrix(Path(args.matrix))
    if not matrix:
        print("ERROR: empty matrix — refusing to run", file=sys.stderr)
        return 2

    tick = latest_approved_tick(Path(args.regime_log))
    if tick is None:
        print("WARN: no approved tick in regime log; books → cash", file=sys.stderr)
        # Emit a safe-default cash allocation rather than nothing.
        Path(args.out_dir).mkdir(parents=True, exist_ok=True)
        Path(args.out_dir, "current.json").write_text(json.dumps({
            "ts": None,
            "label": "S?_UNKNOWN",
            "classifier_version": None,
            "active_prims": [],
            "deactivated_prims": [],
            "book_weights": {b: 0.0 for b in BOOK_STATE_BIAS},
        }, indent=2), encoding="utf-8")
        return 0

    active, deactivated, weights = compute_allocation(tick, matrix)

    # Apply Beta-posterior trust haircut so underperforming books get scaled down.
    trust_path = Path(args.out_dir).parent / "learning" / "trust_scores.json"
    weights_adj, trust_debug = apply_trust_haircut(weights, tick["label"], trust_path)

    write_outputs(Path(args.out_dir), tick, active, deactivated, weights_adj, trust_debug)
    print(
        f"state={tick['label']} prims_active={len(active)} weights={weights_adj} (matrix={weights})",
        file=sys.stderr,
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
