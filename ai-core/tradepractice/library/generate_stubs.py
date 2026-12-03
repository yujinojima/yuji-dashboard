#!/usr/bin/env python3
"""Generate handler scaffolds for registry axes that don't yet have one.

Reads prim_registry.json, diffs against freqtrade/user_data/strategies/
swarm/handlers/axis_*.py, and writes a scaffolded handler file for every
missing axis into library/handler_stubs/.

Scaffolds land in library/handler_stubs/ — NOT directly into the live
freqtrade swarm module. Review + merge is a conscious step.

Each generated file contains:
  - module docstring with activation summary + tiers from registry
  - required indicators as a frozenset literal
  - required external data listed as comments
  - check() boilerplate mirroring axis_17_bollinger_squeeze_breakout.py
  - explicit TODO markers for the activation conditional logic
  - n_eff_correlations, failure modes, deployment gates as reference comments
"""
from __future__ import annotations

import json
import re
import sys
import textwrap
from pathlib import Path

ROOT = Path("/home/yuji/Desktop/Yuji Project")
REGISTRY = ROOT / "ai-core/tradepractice/tools/prim_registry.json"
HANDLERS_DIR = ROOT / "freqtrade/user_data/strategies/swarm/handlers"
OUT_DIR = ROOT / "ai-core/tradepractice/library/handler_stubs"

HANDLER_FILE_RE = re.compile(r"^axis_(\d+)_[a-z0-9_]+\.py$")
SLUG_RE = re.compile(r"[^a-z0-9]+")


def slugify(name: str) -> str:
    """Convert prim name to a python-module-safe slug (snake_case)."""
    s = SLUG_RE.sub("_", name.lower()).strip("_")
    return s


def existing_handler_axes() -> set[int]:
    if not HANDLERS_DIR.is_dir():
        return set()
    found: set[int] = set()
    for py in HANDLERS_DIR.glob("axis_*.py"):
        m = HANDLER_FILE_RE.match(py.name)
        if m:
            found.add(int(m.group(1)))
    return found


def load_registry() -> list[dict]:
    with REGISTRY.open() as f:
        return json.load(f)


def quote_block(text: str, width: int = 72) -> str:
    """Wrap text for use inside a Python docstring block."""
    if not text:
        return ""
    wrapped = textwrap.fill(text, width=width, break_long_words=False, break_on_hyphens=False)
    return wrapped


def render_stub(entry: dict) -> str:
    axis = entry["axis"]
    name = entry["name"]
    slug = slugify(name)
    activation = entry.get("activation") or {}
    summary = activation.get("summary") or "(no summary in registry)"
    indicators = activation.get("required_indicators") or []
    ext_data = activation.get("required_external_data") or []
    tiers = activation.get("tiers") or []
    regime_filters = activation.get("regime_filters") or []
    n_eff = entry.get("n_eff_correlations") or {}
    failure_modes = entry.get("failure_modes") or []
    deployment_gates = entry.get("deployment_gates") or {}
    signal_class = entry.get("signal_class", "")
    timeframes = entry.get("timeframes") or []
    pairs = entry.get("pairs") or []
    confidence_base = entry.get("confidence_base")

    tier_lines: list[str] = []
    for t in tiers:
        tname = t.get("name", "?")
        cond = t.get("condition_text", "")
        direction = t.get("direction", "")
        tier_lines.append(f"  * {tname}: {cond} -> direction: {direction}")

    regime_lines = [f"  - {r}" for r in regime_filters]
    ext_lines = [f"  - {d}" for d in ext_data]
    failure_lines = [
        f"  - {fm.get('code', '?')}: {fm.get('description', '')}"
        + (f" (mitigation: {fm['mitigation']})" if fm.get("mitigation") else "")
        for fm in failure_modes
    ]
    n_eff_lines = [
        f"  - {k}: rho={v.get('rho')}, penalty={v.get('position_penalty')}"
        for k, v in n_eff.items()
    ]

    indicators_literal = ", ".join(f'"{i}"' for i in indicators)

    body = f'''"""Axis {axis} — {name} ({entry.get("tier", "?")}).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: {signal_class}
Timeframes: {", ".join(timeframes) if timeframes else "(any)"}
Pairs: {", ".join(pairs) if pairs else "(any)"}

Activation summary (from registry):
{quote_block(summary)}

Tiers:
{chr(10).join(tier_lines) if tier_lines else "  (none defined)"}

Regime filters:
{chr(10).join(regime_lines) if regime_lines else "  (none defined)"}

Required external data:
{chr(10).join(ext_lines) if ext_lines else "  (none listed)"}

Failure modes (from registry):
{chr(10).join(failure_lines) if failure_lines else "  (none listed)"}

N_eff correlations (used by composite for ensemble sizing):
{chr(10).join(n_eff_lines) if n_eff_lines else "  (none declared)"}

To promote this stub to a real handler:
  1. Implement the conditional logic in check() per activation summary + tiers.
  2. Ensure the required indicators are populated upstream (indicators.py).
  3. Wire any missing external data in external_data.py.
  4. Move this file into freqtrade/user_data/strategies/swarm/handlers/.
  5. Import it in handlers/__init__.py and add to HANDLERS dict.
  6. Re-run ai-core/tradepractice/library/audit.py to confirm stage shift
     from HANDLER_STUB to HANDLER_REAL.
"""
from __future__ import annotations

import logging

from ..types import FiringPrim

logger = logging.getLogger(__name__)

AXIS = {axis}
NAME = "{name}"
REQUIRED_INDICATORS = frozenset({{{indicators_literal}}})
CONFIDENCE_BASE = {confidence_base if confidence_base is not None else "None  # set per registry"}


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis {axis}.

    Contract matches the rest of swarm/handlers/*.py:
      - Return None when this axis is NOT firing on the current bar.
      - Return a FiringPrim(axis, tier, confidence, direction, meta) when
        the activation conditions are met.

    TODO: implement the conditional logic. This stub currently returns
    None (no signal) so the router stays safe while the real logic is
    written.
    """
    entry = context.get("registry_entry") or {{}}
    params = entry.get("params") or {{}}

    if len(dataframe) < 2:
        return None

    if not REQUIRED_INDICATORS.issubset(dataframe.columns):
        # One-shot log so missing-indicator is visible during development.
        logger.debug(
            "axis %d (%s) skipping — missing indicators: %s",
            AXIS, NAME, REQUIRED_INDICATORS - set(dataframe.columns),
        )
        return None

    # TODO: translate activation summary into a pandas check against
    # dataframe.iloc[-1] (and earlier bars as needed).
    #
    # Template:
    #   curr = dataframe.iloc[-1]
    #   prior = dataframe.iloc[-2]
    #   if not (<tier A condition>): return None
    #   confidence = clamp_unit(CONFIDENCE_BASE + <factor adjustments>)
    #   return FiringPrim(
    #       axis=AXIS,
    #       tier="A",  # or "B" / "C" / "D" per registry tiers
    #       confidence=confidence,
    #       direction="long",  # or "short"
    #       meta={{"<handler-specific attribution keys>": ...}},
    #   )

    return None
'''
    return body


def main() -> int:
    if not REGISTRY.exists():
        print(f"registry not found: {REGISTRY}", file=sys.stderr)
        return 1

    registry = load_registry()
    have = existing_handler_axes()
    need: list[dict] = [
        e for e in registry
        if e.get("axis") is not None and e["axis"] not in have
    ]
    if not need:
        print("no stubs to generate — every registry axis already has a handler file")
        return 0

    OUT_DIR.mkdir(parents=True, exist_ok=True)

    generated: list[str] = []
    for entry in sorted(need, key=lambda e: e["axis"]):
        axis = entry["axis"]
        slug = slugify(entry["name"])
        out = OUT_DIR / f"axis_{axis}_{slug}.py"
        out.write_text(render_stub(entry))
        generated.append(out.name)

    # Index file listing what was generated, with the merge instructions.
    index = OUT_DIR / "README.md"
    lines = [
        "# Handler stubs — pending review",
        "",
        f"Generated {len(generated)} handler scaffolds for registry axes",
        "that don't yet have an implementation in",
        "`freqtrade/user_data/strategies/swarm/handlers/`.",
        "",
        "Each stub is already ~70% of a real handler:",
        "- Module docstring with activation summary + tiers from the registry",
        "- `REQUIRED_INDICATORS` frozenset",
        "- `check()` boilerplate with the same signature as live handlers",
        "- Clear `TODO` markers for the conditional logic",
        "",
        "## Merge workflow",
        "",
        "1. Pick a stub that has known-working required indicators upstream.",
        "2. Translate the activation summary + tiers into the `check()` body.",
        "3. `mv ai-core/tradepractice/library/handler_stubs/axis_N_*.py \\",
        "     freqtrade/user_data/strategies/swarm/handlers/`",
        "4. Register it in `handlers/__init__.py` (add import + HANDLERS entry).",
        "5. Re-run `python3 ai-core/tradepractice/library/audit.py` — the axis",
        "   should shift from `HANDLER_STUB` to `HANDLER_REAL`.",
        "",
        "## Generated stubs",
        "",
    ]
    for name in generated:
        lines.append(f"- `{name}`")
    lines.append("")
    index.write_text("\n".join(lines))

    print(f"generated {len(generated)} stub(s) under {OUT_DIR.relative_to(ROOT)}")
    for name in generated:
        print(f"  {name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
