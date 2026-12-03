#!/usr/bin/env python3
"""Phase 1 library audit — prim observability.

Walks the research knowledge base, the registry, and the handler layer,
and produces a per-prim gap matrix so the research loop can see exactly
which prims are at which stage of the pipeline.

Pipeline stages (least to most deployed):
    1. RESEARCH         — markdown exists in knowledge/**/prims/**
    2. REGISTERED       — entry exists in prim_registry.json
    3. AXIS_ASSIGNED    — registry entry has non-null axis
    4. HANDLER_STUB     — axis in registry but handler file missing (stub fires)
    5. HANDLER_REAL     — handler file exists at swarm/handlers/axis_<N>_<slug>.py
    6. DEPLOYED         — (future) signals landing in prim_attribution.jsonl

Outputs:
    library/audit.jsonl   — one record per prim (machine-readable)
    library/audit.md      — human-readable summary with per-stage counts + tables

This tool is read-only against the source tree — it never modifies prims,
the registry, or the handler layer. Every write lands under library/.
"""
from __future__ import annotations

import json
import re
import sys
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path("/home/yuji/Desktop/Yuji Project")
KNOWLEDGE = ROOT / "ai-core/tradepractice/knowledge"
REGISTRY = ROOT / "ai-core/tradepractice/tools/prim_registry.json"
HANDLERS_DIR = ROOT / "freqtrade/user_data/strategies/swarm/handlers"
LIBRARY = ROOT / "ai-core/tradepractice/library"
AUDIT_JSONL = LIBRARY / "audit.jsonl"
AUDIT_MD = LIBRARY / "audit.md"

HANDLER_FILE_RE = re.compile(r"^axis_(\d+)_[a-z0-9_]+\.py$")


def walk_prims() -> list[dict]:
    """Yield dicts for every markdown under knowledge/**/prims/**."""
    prims: list[dict] = []
    for md in KNOWLEDGE.glob("*/prims/*/*.md"):
        parts = md.relative_to(KNOWLEDGE).parts
        project, _, tier, fname = parts
        name = fname.removesuffix(".md")
        prims.append(
            {
                "name": name,
                "project": project,
                "tier": tier,
                "markdown_path": str(md.relative_to(ROOT)),
            }
        )
    return prims


def load_registry() -> list[dict]:
    with REGISTRY.open() as f:
        data = json.load(f)
    if not isinstance(data, list):
        raise SystemExit(f"registry at {REGISTRY} is not a JSON array")
    return data


def handler_axes() -> dict[int, str]:
    """Return {axis_number: handler_filename} for every real handler."""
    found: dict[int, str] = {}
    for py in HANDLERS_DIR.glob("axis_*.py"):
        m = HANDLER_FILE_RE.match(py.name)
        if m:
            found[int(m.group(1))] = py.name
    return found


def classify_stage(
    in_knowledge: bool,
    reg_entry: dict | None,
    real_handlers: dict[int, str],
) -> str:
    if not in_knowledge and reg_entry is None:
        return "UNKNOWN"
    if reg_entry is None:
        return "RESEARCH"
    axis = reg_entry.get("axis")
    if axis is None:
        return "REGISTERED"
    if axis in real_handlers:
        return "HANDLER_REAL"
    return "HANDLER_STUB"


def build_records() -> list[dict]:
    by_name: dict[str, dict] = {}
    for p in walk_prims():
        # some prims have dupes across tiers (promoted without removing older tier);
        # keep the highest tier as canonical, but record all tiers observed.
        tier_rank = {"naive": 1, "intermediate": 2, "sophisticated": 3}
        cur = by_name.get(p["name"])
        if cur is None:
            p["observed_tiers"] = [p["tier"]]
            by_name[p["name"]] = p
        else:
            cur.setdefault("observed_tiers", [cur["tier"]]).append(p["tier"])
            if tier_rank.get(p["tier"], 0) > tier_rank.get(cur["tier"], 0):
                cur["tier"] = p["tier"]
                cur["markdown_path"] = p["markdown_path"]

    registry = load_registry()
    reg_by_name = {e["name"]: e for e in registry}
    real_handlers = handler_axes()

    records: list[dict] = []
    # Pass 1: every prim that has a markdown.
    for name, p in sorted(by_name.items()):
        reg = reg_by_name.get(name)
        stage = classify_stage(True, reg, real_handlers)
        records.append(
            {
                "name": name,
                "project": p["project"],
                "tier": p["tier"],
                "observed_tiers": sorted(set(p.get("observed_tiers", [p["tier"]]))),
                "markdown_path": p["markdown_path"],
                "in_registry": reg is not None,
                "axis": reg.get("axis") if reg else None,
                "has_handler": bool(reg and reg.get("axis") in real_handlers),
                "handler_file": real_handlers.get(reg["axis"]) if reg and reg.get("axis") in real_handlers else None,
                "registry_tier": reg.get("tier") if reg else None,
                "stage": stage,
            }
        )

    # Pass 2: registry entries WITHOUT a markdown (should be rare; flag it).
    known = set(by_name)
    for reg in registry:
        if reg["name"] not in known:
            stage = classify_stage(False, reg, real_handlers)
            records.append(
                {
                    "name": reg["name"],
                    "project": reg.get("project"),
                    "tier": reg.get("tier"),
                    "observed_tiers": [],
                    "markdown_path": None,
                    "in_registry": True,
                    "axis": reg.get("axis"),
                    "has_handler": reg.get("axis") in real_handlers,
                    "handler_file": real_handlers.get(reg.get("axis")),
                    "registry_tier": reg.get("tier"),
                    "stage": "REGISTRY_ORPHAN",  # in registry, no markdown
                }
            )

    return records


def summarise(records: list[dict], real_handlers: dict[int, str]) -> str:
    stages = Counter(r["stage"] for r in records)
    projects = Counter(r["project"] for r in records)
    tiers = Counter(r["tier"] for r in records)

    # Stubbed axes: registry has axis, no handler file exists.
    stub_rows = sorted(
        [r for r in records if r["stage"] == "HANDLER_STUB"],
        key=lambda r: r["axis"],
    )
    registered_no_axis = sorted(
        [r for r in records if r["stage"] == "REGISTERED"],
        key=lambda r: r["name"],
    )
    research_only = sorted(
        [r for r in records if r["stage"] == "RESEARCH"],
        key=lambda r: (r["project"], r["tier"], r["name"]),
    )
    real = sorted(
        [r for r in records if r["stage"] == "HANDLER_REAL"],
        key=lambda r: r["axis"],
    )
    orphans = [r for r in records if r["stage"] == "REGISTRY_ORPHAN"]

    now = datetime.now(timezone.utc).isoformat()
    lines: list[str] = []
    lines.append(f"# Library audit — {now}\n")
    lines.append(
        "Gap matrix for the two-phase trading model. Read top-to-bottom:\n"
        "more work needed at the top of the list, fewer at the bottom.\n"
    )

    lines.append("## Stage counts\n")
    stage_order = [
        "RESEARCH",
        "REGISTERED",
        "HANDLER_STUB",
        "HANDLER_REAL",
        "REGISTRY_ORPHAN",
        "UNKNOWN",
    ]
    lines.append("| stage | count | meaning |")
    lines.append("|---|---|---|")
    meanings = {
        "RESEARCH": "markdown only — not yet registry-promoted",
        "REGISTERED": "in registry but axis is null — not routable",
        "HANDLER_STUB": "axis assigned but no handler file — fires None",
        "HANDLER_REAL": "handler file exists — producing signals",
        "REGISTRY_ORPHAN": "in registry, no markdown — inverse-gap",
        "UNKNOWN": "neither — should never occur",
    }
    for s in stage_order:
        if stages[s]:
            lines.append(f"| {s} | {stages[s]} | {meanings[s]} |")
    lines.append("")

    lines.append("## Per-project split\n")
    lines.append("| project | count |")
    lines.append("|---|---|")
    for p, n in projects.most_common():
        lines.append(f"| {p or '(none)'} | {n} |")
    lines.append("")

    lines.append("## Per-tier split (canonical tier — highest observed)\n")
    lines.append("| tier | count |")
    lines.append("|---|---|")
    for t, n in tiers.most_common():
        lines.append(f"| {t or '(none)'} | {n} |")
    lines.append("")

    lines.append(f"## Real handlers ({len(real)})\n")
    lines.append("| axis | prim | tier | project |")
    lines.append("|---|---|---|---|")
    for r in real:
        lines.append(f"| {r['axis']} | {r['name']} | {r['tier']} | {r['project']} |")
    lines.append("")

    lines.append(f"## Stubbed axes needing handler implementation ({len(stub_rows)})\n")
    lines.append(
        "These are the next handlers to write. Registry row has the activation rule; "
        "copy shape from `axis_17_bollinger_squeeze_breakout.py`.\n"
    )
    lines.append("| axis | prim | tier | project |")
    lines.append("|---|---|---|---|")
    for r in stub_rows:
        lines.append(f"| {r['axis']} | {r['name']} | {r['tier']} | {r['project']} |")
    lines.append("")

    lines.append(f"## Registry entries without axis ({len(registered_no_axis)})\n")
    lines.append(
        "These are in the registry but axis is null — the router won't see them. "
        "Need axis numbers assigned.\n"
    )
    lines.append("| prim | project | tier |")
    lines.append("|---|---|---|")
    for r in registered_no_axis:
        lines.append(f"| {r['name']} | {r['project']} | {r['tier']} |")
    lines.append("")

    lines.append(f"## Research-only prims ({len(research_only)})\n")
    lines.append(
        "Not yet in registry. The research loop has characterised these in "
        "markdown but they haven't been promoted to the registry contract.\n"
    )
    # Group research-only by project + tier for scanability.
    grouped: dict[tuple[str, str], list[dict]] = {}
    for r in research_only:
        grouped.setdefault((r["project"], r["tier"]), []).append(r)
    for (proj, tier), rows in sorted(grouped.items()):
        lines.append(f"### {proj} / {tier} — {len(rows)}")
        for r in rows:
            lines.append(f"- `{r['name']}`")
        lines.append("")

    if orphans:
        lines.append(f"## Registry orphans ({len(orphans)})\n")
        lines.append("In registry, no matching markdown — should be investigated.\n")
        for r in orphans:
            lines.append(f"- `{r['name']}` (axis={r['axis']}, project={r['project']})")
        lines.append("")

    # Punch list — top 10 highest-leverage next actions.
    lines.append("## Punch list — next concrete moves\n")
    top_stubs = stub_rows[:10]
    lines.append(
        f"1. Implement {min(10, len(stub_rows))} stubbed handlers "
        f"(of {len(stub_rows)} total). Each fires None until its `check` is written. "
        "Start with:"
    )
    for r in top_stubs:
        lines.append(f"   - axis {r['axis']}: `{r['name']}` ({r['project']})")
    lines.append("")
    if registered_no_axis:
        lines.append(
            f"2. Assign axis numbers to the {len(registered_no_axis)} registry entries "
            "currently at `axis: null`. Pick next free integers."
        )
    if research_only:
        lines.append(
            f"3. Promote the {len(research_only)} research-only prims that have a "
            "complete 16-field schema fill. Candidates surface in audit.jsonl."
        )
    lines.append(
        "4. Fix `external_data.fetch_btc_dominance` (blocker for axis_1 and any "
        "sophisticated axis that gates on BTC dominance regime)."
    )

    return "\n".join(lines) + "\n"


def main() -> int:
    if not REGISTRY.exists():
        print(f"registry not found: {REGISTRY}", file=sys.stderr)
        return 1
    if not HANDLERS_DIR.is_dir():
        print(f"handlers dir not found: {HANDLERS_DIR}", file=sys.stderr)
        return 1

    records = build_records()
    real = handler_axes()

    LIBRARY.mkdir(parents=True, exist_ok=True)
    with AUDIT_JSONL.open("w") as f:
        for r in records:
            f.write(json.dumps(r, sort_keys=True) + "\n")

    summary = summarise(records, real)
    AUDIT_MD.write_text(summary)

    # Terse stdout so the script is CI/cron-friendly.
    stages = Counter(r["stage"] for r in records)
    print(f"audit: {len(records)} prims — " + " | ".join(
        f"{s}={stages[s]}" for s in sorted(stages)
    ))
    print(f"wrote {AUDIT_JSONL.relative_to(ROOT)}")
    print(f"wrote {AUDIT_MD.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
