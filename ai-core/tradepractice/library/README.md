# Library — Phase 1 artefacts

The **two-phase trading model** is:

1. **Research epistemic prims** — characterise market phenomena as prims. Each prim is documented in `knowledge/<project>/prims/<tier>/<name>.md`, then promoted to the registry as a schema-validated library entry.
2. **Live test of the library** — the freqtrade `swarm/` module runs the library as a parallel prim swarm with sophistication-gated activation, ensemble sizing via `N_eff`, reaction-gate classification, and attribution feedback.

This directory holds the Phase 1 operational tools.

## Files

| File | Purpose |
|---|---|
| `schema.json` | Canonical contract for a registry entry (16 fields, extracted from the existing 40 entries in `prim_registry.json`). |
| `validator.py` | Schema-validates every entry in `prim_registry.json`. Non-zero exit if any entry fails. |
| `audit.py` | Per-prim gap matrix across four stages: RESEARCH → REGISTERED → HANDLER_STUB → HANDLER_REAL. Writes `audit.jsonl` + `audit.md`. |
| `promote.py` | Promote a research markdown to the registry. Scaffold fragments, validate, assign axes, append. |
| `generate_stubs.py` | Generate scaffolded handler files for every registry axis that doesn't yet have a real handler. Output lands in `handler_stubs/`. |
| `handler_stubs/` | Pending handler scaffolds awaiting implementation. Review + merge is a conscious step. |
| `audit.md` | Most recent audit report (human-readable). |
| `audit.jsonl` | Most recent audit report (machine-readable; one record per prim). |

## Promotion workflow (research → registry)

```bash
# 1. Research phase produces knowledge/<project>/prims/<tier>/<name>.md.
#    Analyst writes the markdown as normal.

# 2. Scaffold an empty schema-shaped fragment alongside the markdown:
python3 ai-core/tradepractice/library/promote.py <name> --scaffold-fragment

# 3. Analyst fills in the fragment (signal_class, activation, etc.) so it
#    conforms to schema.json. See any existing registry entry for a model.

# 4. List everything with a ready fragment:
python3 ai-core/tradepractice/library/promote.py --list

# 5. Dry-run promote (validate + preview):
python3 ai-core/tradepractice/library/promote.py <name>

# 6. Actually promote (assign next free axis, append to registry host + container):
python3 ai-core/tradepractice/library/promote.py <name> --commit --assign-axis
```

## Handler scaffold workflow (registry → live swarm)

```bash
# 1. Regenerate stubs for any registry axes without a handler:
python3 ai-core/tradepractice/library/generate_stubs.py

# 2. Review stubs under handler_stubs/. Each stub has the activation rule
#    copied from the registry as docstring, REQUIRED_INDICATORS frozenset,
#    and a check() skeleton with TODO markers.

# 3. Implement the check() body for one stub:
#    - Translate activation.summary + tiers into pandas conditions.
#    - Compute confidence from CONFIDENCE_BASE.
#    - Return FiringPrim(axis, tier, confidence, direction, meta).

# 4. Move it into the live swarm module:
mv ai-core/tradepractice/library/handler_stubs/axis_N_<slug>.py \
   freqtrade/user_data/strategies/swarm/handlers/

# 5. Register in swarm/handlers/__init__.py — add import + HANDLERS entry.

# 6. Confirm stage shift:
python3 ai-core/tradepractice/library/audit.py
```

## Guardrails

- `audit.py` and `validator.py` are **read-only** against the source tree.
- `promote.py` writes only when `--commit` is passed. Dry-run is default.
- `generate_stubs.py` writes only under `handler_stubs/` — never directly into `freqtrade/user_data/strategies/swarm/handlers/`.
- `schema.json` is extracted from reality (100% of existing entries conform) — changes to the schema should be additive unless the whole registry is re-validated afterwards.

## What this is NOT

- NOT a strategy selector. There is no single "best strategy" concept here.
- NOT a tournament harness. Prims coexist in parallel; the composite layer ensembles them. Any standalone scoring is just for prim characterisation, never for selection.
- NOT an MVP subset. The library grows by addition. New prims are added at whatever tier they characterise; they're never deferred to "phase 2" of a reduced scope.
