#!/usr/bin/env python3
"""Promote a research prim to the registry.

Pipeline:
    1. Research phase produces knowledge/<project>/prims/<tier>/<name>.md
    2. Analyst writes sibling <name>.registry.json fragment conforming to
       library/schema.json.
    3. This tool schema-validates the fragment and appends it to
       prim_registry.json (host + container copies).
    4. If fragment has no axis assigned, tool proposes the next free
       integer. User opts in with --assign-axis or sets axis explicitly.

Usage:
    # List all unpromoted prims with a ready fragment
    python3 library/promote.py --list

    # Dry-run — validate + show what would be promoted
    python3 library/promote.py bollinger-squeeze-breakout --dry-run

    # Actually promote (append to registry)
    python3 library/promote.py bollinger-squeeze-breakout --commit

    # Promote all ready fragments
    python3 library/promote.py --all --commit

    # Create an empty fragment template alongside a markdown so the
    # analyst has a starting file
    python3 library/promote.py bollinger-squeeze-breakout --scaffold-fragment
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path("/home/yuji/Desktop/Yuji Project")
KNOWLEDGE = ROOT / "ai-core/tradepractice/knowledge"
REGISTRY_HOST = ROOT / "ai-core/tradepractice/tools/prim_registry.json"
REGISTRY_CONTAINER = ROOT / "freqtrade/user_data/prim_registry.json"
SCHEMA = ROOT / "ai-core/tradepractice/library/schema.json"


def load_json(p: Path):
    with p.open() as f:
        return json.load(f)


def dump_json(p: Path, data, sort_keys: bool = False):
    with p.open("w") as f:
        json.dump(data, f, indent=2, sort_keys=sort_keys, ensure_ascii=False)
        f.write("\n")


def find_markdown(name: str) -> Path | None:
    """Find the canonical markdown for a prim — prefer sophisticated tier."""
    for tier in ("sophisticated", "intermediate", "naive"):
        for project_dir in KNOWLEDGE.iterdir():
            if not project_dir.is_dir():
                continue
            candidate = project_dir / "prims" / tier / f"{name}.md"
            if candidate.exists():
                return candidate
    return None


def fragment_path(md: Path) -> Path:
    return md.with_suffix(".registry.json")


def next_free_axis(registry: list[dict]) -> int:
    used = {e["axis"] for e in registry if e.get("axis") is not None}
    n = 1
    while n in used:
        n += 1
    return n


def validate_fragment(fragment: dict) -> list[str]:
    """Return list of error strings. Empty list = valid."""
    schema = load_json(SCHEMA)
    try:
        from jsonschema import Draft7Validator
        errs = list(Draft7Validator(schema).iter_errors(fragment))
        return [f"{'.'.join(str(p) for p in e.absolute_path) or '<root>'}: {e.message}" for e in errs]
    except ImportError:
        # Minimal fallback — required fields + enum values only.
        errors: list[str] = []
        for req in schema.get("required", []):
            if req not in fragment:
                errors.append(f"missing required field: {req}")
        for k, spec in schema.get("properties", {}).items():
            if k not in fragment:
                continue
            if "enum" in spec and fragment[k] not in spec["enum"] and fragment[k] is not None:
                errors.append(f"{k}={fragment[k]!r} not in {spec['enum']}")
        return errors


def scaffold_fragment(md: Path, project: str, tier: str, name: str) -> Path:
    """Create an empty schema-shaped fragment for the analyst to fill in."""
    rel = str(md.relative_to(KNOWLEDGE))
    fragment = {
        "name": name,
        "axis": None,
        "file_path": rel,
        "project": project,
        "tier": tier,
        "signal_class": "<TODO: short mechanism tag>",
        "timeframes": None,
        "pairs": None,
        "activation": {
            "summary": "<TODO: one-paragraph activation description>",
            "required_indicators": [],
            "required_external_data": [],
            "tiers": [],
            "regime_filters": []
        },
        "n_eff_correlations": None,
        "failure_modes": [],
        "escape_hatches": None,
        "deployment_gates": None,
        "wr_targets_by_tier": None,
        "confidence_base": None,
        "notes": "<TODO: analyst commentary>"
    }
    out = fragment_path(md)
    if out.exists():
        print(f"fragment already exists: {out.relative_to(ROOT)}", file=sys.stderr)
        return out
    dump_json(out, fragment)
    print(f"scaffolded fragment: {out.relative_to(ROOT)}")
    return out


def list_ready() -> list[tuple[str, Path, Path]]:
    """Find all (name, md, fragment) triples where fragment exists."""
    results: list[tuple[str, Path, Path]] = []
    for md in KNOWLEDGE.glob("*/prims/*/*.md"):
        frag = fragment_path(md)
        if frag.exists():
            results.append((md.stem, md, frag))
    return results


def promote_one(name: str, dry_run: bool, assign_axis: bool) -> int:
    md = find_markdown(name)
    if md is None:
        print(f"no markdown found for {name!r} under {KNOWLEDGE.relative_to(ROOT)}", file=sys.stderr)
        return 2

    frag_p = fragment_path(md)
    if not frag_p.exists():
        print(f"no fragment at {frag_p.relative_to(ROOT)} — run with --scaffold-fragment to create one", file=sys.stderr)
        return 2

    fragment = load_json(frag_p)
    errors = validate_fragment(fragment)
    if errors:
        print(f"VALIDATION FAIL for {name}:")
        for e in errors:
            print(f"  {e}")
        return 3

    registry = load_json(REGISTRY_HOST)
    existing_names = {e["name"] for e in registry}
    if fragment["name"] in existing_names:
        print(f"{fragment['name']}: already in registry — skipping")
        return 0

    if fragment.get("axis") is None and assign_axis:
        fragment["axis"] = next_free_axis(registry)
        print(f"{fragment['name']}: assigned axis {fragment['axis']}")

    print(f"{name}: ready to promote — axis={fragment.get('axis')}, tier={fragment['tier']}")
    if dry_run:
        print("  (dry-run — no write)")
        return 0

    # Append + persist to both copies (host + container).
    registry.append(fragment)
    dump_json(REGISTRY_HOST, registry)
    dump_json(REGISTRY_CONTAINER, registry)
    # Also save the fragment back if we assigned an axis.
    if assign_axis:
        dump_json(frag_p, fragment)
    print(f"  wrote {REGISTRY_HOST.relative_to(ROOT)} (+{REGISTRY_CONTAINER.relative_to(ROOT)})")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("name", nargs="?", help="prim name (kebab-case); omit with --list or --all")
    ap.add_argument("--list", action="store_true", help="list all prims with ready fragments")
    ap.add_argument("--all", action="store_true", help="promote every ready fragment")
    ap.add_argument("--commit", action="store_true", help="actually write (default: dry-run)")
    ap.add_argument("--assign-axis", action="store_true", help="assign next free axis if fragment has axis=null")
    ap.add_argument("--scaffold-fragment", action="store_true", help="create an empty fragment template alongside the markdown")
    args = ap.parse_args()

    if args.list:
        ready = list_ready()
        print(f"{len(ready)} prim(s) with ready fragments:")
        for name, md, frag in ready:
            print(f"  {name}")
            print(f"    md:       {md.relative_to(ROOT)}")
            print(f"    fragment: {frag.relative_to(ROOT)}")
        return 0

    if args.scaffold_fragment:
        if not args.name:
            print("--scaffold-fragment requires a prim name", file=sys.stderr)
            return 2
        md = find_markdown(args.name)
        if md is None:
            print(f"no markdown for {args.name}", file=sys.stderr)
            return 2
        parts = md.relative_to(KNOWLEDGE).parts  # (project, 'prims', tier, 'name.md')
        scaffold_fragment(md, parts[0], parts[2], args.name)
        return 0

    if args.all:
        ready = list_ready()
        if not ready:
            print("no ready fragments — nothing to promote")
            return 0
        rc = 0
        for name, _, _ in ready:
            rc |= promote_one(name, dry_run=not args.commit, assign_axis=args.assign_axis)
        return rc

    if not args.name:
        ap.print_help()
        return 2

    return promote_one(args.name, dry_run=not args.commit, assign_axis=args.assign_axis)


if __name__ == "__main__":
    raise SystemExit(main())
