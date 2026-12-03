# P-Prim Bank

**Fine-grained epistemic resources for workspace agents.** Each file is one phenomenological primitive (p-prim) — a small, specific, context-activated pattern that replaces blank-slate rediscovery.

Grounded in Yuji's epistemic cognition paper (`ai-core/Epistemic cognition.pdf`): naive resources deactivate and sophisticated ones activate through contextual triggers, not through universal rules.

## Layout

```
ai-core/patterns/
├── <agent-name>/              # Domain-specific — activates for one agent
│   └── <project-slug>/
│       └── <pattern-name>.md
└── shared/                    # Domain-general — activates across agents (future)
```

Examples:
- `frontend-builder/allok8r/modal-contract.md` — activates when frontend-builder touches ALLOK8R modals
- `backend-builder/allok8r/serialization.md` — activates for any service-layer code
- `frontend-builder/tle/week-navigation.md` — activates for any TLE week-scoped view

## File format

```yaml
---
pattern: short-identifier
agent: agent-name
project: project-slug              # or "shared"
activates_when:                    # any match triggers injection
  paths: ["src/lib/**/*.service.ts", "src/app/api/**/route.ts"]
  symbols: ["serializeEvent", "createServerClient"]
  keywords: ["supabase", "serialization"]
severity: critical | high | medium | low
source: progress.txt | commit:<sha> | incident:<date>
---

## Context
One paragraph: when does this p-prim apply? What question is the agent asking?

## Naive resource (what fails)
The default / training-prior pattern. Quote code if helpful. Name the failure mode.

## Sophisticated resource (what works)
The codebase-specific pattern that should activate instead. Quote the canonical implementation.

## Plausibility check
Two questions the agent should answer before writing code, to force cognitive dissonance (Second Wave) if the naive pattern is activating.

## Defusion trigger
If this p-prim fires ≥3 times in a week without activating, Behaviour Manager surfaces it. Name the recurring symptom.
```

## How agents use the bank

1. **Router (Tron)** classifies an incoming request and identifies the agent + context.
2. **Activation hook** reads `activates_when:` predicates across the bank, matches against current file paths / symbols / keywords, selects the top-N most relevant p-prims.
3. **Injected into agent prompt** at invocation — the agent reads them before generating code.
4. **Plausibility gate**: code-producing agents answer the `## Plausibility check` questions before writing. Forces Second-Wave cognitive dissonance.
5. **Defusion**: if a naive pattern recurs in commits, Behaviour Manager emits a Third-Wave defusion prompt referencing this file.

## Adding a p-prim

Triggers:
- A `progress.txt` learning keeps getting rediscovered → promote.
- A bug class recurs 3+ times in `commits.jsonl` → promote with defusion trigger.
- A code review catches a naive pattern that the codebase already has a sophisticated solution for → promote.

Rules of thumb:
- **Small.** One p-prim per file. If you're describing two rules, it's two files.
- **Specific.** Name actual functions, files, symbols. Generic rules belong in `rules/` or agent personas, not here.
- **Sourced.** Every p-prim cites where it came from (progress.txt line, commit SHA, or incident date).
- **Activatable.** If you can't write an `activates_when:` predicate, the pattern is too abstract to be a p-prim.

## Relationship to other files

- **`rules/`** — coarse-grained universal principles (e.g. "no hardcoded secrets"). Stage-level, not context-level.
- **Agent personas in `agents/`** — role, responsibilities, working style. Never contains domain-specific code patterns anymore; those live here.
- **`progress.txt` in each project** — raw pool. Patterns graduate from the pool into this bank.
