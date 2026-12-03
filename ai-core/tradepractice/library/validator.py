#!/usr/bin/env python3
"""Schema-validate every entry in prim_registry.json against schema.json.

Prints per-entry validation result; non-zero exit if any entry fails.
Use to gate promotions and catch drift between the schema and the
registry.

Usage:
    python3 ai-core/tradepractice/library/validator.py
    python3 ai-core/tradepractice/library/validator.py --quiet   # only print failures

Dependencies: `jsonschema` (pip install jsonschema). Falls back to a
minimal in-house checker if jsonschema is unavailable so the validator
still runs in bare-bones environments.
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path("/home/yuji/Desktop/Yuji Project")
REGISTRY = ROOT / "ai-core/tradepractice/tools/prim_registry.json"
SCHEMA = ROOT / "ai-core/tradepractice/library/schema.json"


def load(p: Path):
    with p.open() as f:
        return json.load(f)


def validate_with_jsonschema(schema, entries) -> list[tuple[str, str]]:
    """Return list of (name, error_message) — empty list means all pass."""
    try:
        from jsonschema import Draft7Validator
    except ImportError:
        return validate_minimal(schema, entries)

    validator = Draft7Validator(schema)
    failures: list[tuple[str, str]] = []
    for e in entries:
        errs = sorted(validator.iter_errors(e), key=lambda x: x.path)
        if errs:
            msgs = "; ".join(f"{'.'.join(str(p) for p in err.absolute_path) or '<root>'}: {err.message}" for err in errs)
            failures.append((e.get("name", "<unnamed>"), msgs))
    return failures


def validate_minimal(schema, entries) -> list[tuple[str, str]]:
    """Fallback: check required top-level fields only (no deep shape)."""
    required = schema.get("required", [])
    props = schema.get("properties", {})
    failures: list[tuple[str, str]] = []
    for e in entries:
        missing = [r for r in required if r not in e]
        bad_enum: list[str] = []
        for k, spec in props.items():
            if k not in e:
                continue
            if "enum" in spec and e[k] not in spec["enum"] and e[k] is not None:
                bad_enum.append(f"{k}={e[k]!r} not in {spec['enum']}")
        parts = []
        if missing:
            parts.append(f"missing required: {missing}")
        if bad_enum:
            parts.append("; ".join(bad_enum))
        if parts:
            failures.append((e.get("name", "<unnamed>"), " | ".join(parts)))
    return failures


def check_axis_uniqueness(entries) -> list[tuple[str, str]]:
    """Every non-null axis number must be unique across the registry."""
    seen: dict[int, str] = {}
    failures: list[tuple[str, str]] = []
    for e in entries:
        axis = e.get("axis")
        if axis is None:
            continue
        name = e.get("name", "<unnamed>")
        if axis in seen:
            failures.append(
                (name, f"axis {axis} collides with {seen[axis]!r} (axis numbers must be unique)")
            )
        else:
            seen[axis] = name
    return failures


def check_name_uniqueness(entries) -> list[tuple[str, str]]:
    """Prim names must be unique — prevents silent duplication on promote."""
    seen: set[str] = set()
    dupes: list[tuple[str, str]] = []
    for e in entries:
        name = e.get("name")
        if not name:
            continue
        if name in seen:
            dupes.append((name, "prim name duplicated in registry"))
        else:
            seen.add(name)
    return dupes


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--quiet", action="store_true")
    args = ap.parse_args()

    schema = load(SCHEMA)
    entries = load(REGISTRY)

    failures = validate_with_jsonschema(schema, entries)
    failures += check_axis_uniqueness(entries)
    failures += check_name_uniqueness(entries)

    if not args.quiet:
        print(f"validated {len(entries)} entries against {SCHEMA.relative_to(ROOT)}")
    if failures:
        print(f"FAIL — {len(failures)} validation error(s):")
        for name, msg in failures:
            print(f"  {name}: {msg}")
        return 1
    if not args.quiet:
        print("OK — all entries valid (schema + axis uniqueness + name uniqueness)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
