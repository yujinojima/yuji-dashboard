# Mission Control — Unified Agentic Workspace Dashboard — Design

Date: 2026-08-07
Status: Approved (architecture) — implementation scoped to Phase 1+2 for now

## Problem

The workspace has four systems that each track "progress" in an incompatible way, with
no shared view across them:

- **parallax-studios** — Nuxt 3/Vue 3 + Neon Postgres app, own git repo, actively
  developed (`feat/v5-rebuild`). Has a real dependency-graph task view
  (`components/parallax/TaskGraph.vue`) and an SVG progress-ring pattern
  (`components/admin/ComplianceRing.vue`). Personal Life OS + a SaaS product in
  progress (Stripe billing sprint underway).
- **monash-research** — markdown + agent pipeline for a specific Monash EDF5614
  assignment, own git repo. No UI. Already emits its own progress artifacts
  (`scripts/progress_checkpoint.py`, `.state/latest-progress-checkpoint.md`,
  `agents/RESEARCH_QUEUE.md`) via a running `progress_loop.sh`.
- **ai-core** — shared agent infrastructure (Director/Tron/domain agents), tracked in
  the root repo. No UI. Emits status as markdown/JSONL
  (`state/BREADTH_DASHBOARD.md`, `state/swarm_metrics.jsonl`,
  `millionaire/state/bot-lab/status.json`).
- **yujidashboard** — vanilla Node/HTML personal ops dashboard (todos, habits,
  priorities-by-team, project-goals, day-planner, timers), tracked in the root repo.
  Single 8,421-line HTML file, stale since 2026-06-13, not currently running. Its
  `priorities.json` groups map directly onto ai-core's agent-team structure
  (Executives/Research/Fitness & Coaching/Tech Team/Content Team), and its
  `todos.json`/`project-goals.json` are cross-project engineering todos with agent
  commentary attached — this is workspace mission-control, not a personal habit app
  (habits.json is the one genuinely personal-life piece of it).

There is no single place to see "what's the state of everything I'm running" across
these four, and no shared visual language for progress even where a system does have
one (parallax's ring/graph patterns exist only inside parallax).

This follows on from `2026-08-07-filesystem-cleanup-design.md`, which explicitly
deferred "physically regrouping active projects" and "redesigning how the agent
system coordinates" to a future spec — this is that spec.

## Scope

In scope:
1. Extract parallax-studios' ring + node-graph components into a shared, reusable
   Nuxt Layer so they stop being parallax-only.
2. Design (and, for Phase 1+2, build) a new umbrella app, **mission-control**, that
   becomes the read-write successor to yujidashboard — todos, habits,
   priorities-by-team, project-goals, day-planner, timers — plus a status view
   rolling up progress from parallax-studios, monash-research, and ai-core.
3. Define the data-flow architecture for getting status out of all three source
   systems into mission-control, including the push-vs-pull split forced by
   mission-control needing remote/mobile access.
4. Define a visual-primitive rule so ring/graph/stat-tile stay meaningful rather than
   becoming decoration.
5. Design the system to have headroom: adding a fifth source later (a new project, a
   new agent subsystem) should mean "write one new adapter," not "touch the schema
   or the UI."

Out of scope (deferred to follow-up specs per phase, see Rollout):
- Building the parallax status API, and the monash-research/ai-core push scripts
  (Phase 3–4) — designed here, implemented in later specs.
- Retiring old yujidashboard and repointing `start.sh` (Phase 5).
- Any redesign of parallax-studios' own task graph / routines / finances features —
  mission-control consumes parallax's progress, it does not change how parallax
  itself works.
- Multi-user auth, teams, or sharing — this is single-user (Yuji) infra.

## Decisions

These were resolved during brainstorming and are locked in for this design:

- **Target shape**: one umbrella dashboard (mission-control), not a shared library
  with no central app, and not full consolidation into parallax-studios.
- **Foundation**: a new Nuxt/Vue app that reuses parallax's actual components via a
  shared Nuxt Layer — not a copy, not a rewrite in a different stack.
- **Read/write scope**: mission-control keeps yujidashboard's current read-write
  ops-hub role (todos/habits/priorities/timers/project-goals) in addition to
  displaying rollup status from the other three systems.
- **Access model**: needs remote/mobile access, not localhost-only. This is the
  deciding factor behind the push/pull split below and the choice of Postgres over
  SQLite for mission-control's own data.

## Architecture

### 1. Shared visual layer — `progress-ui/` (new Nuxt Layer, workspace root)

Extract `ComplianceRing.vue`, `TaskGraph.vue`, and `AppLoadingState.vue` out of
`parallax-studios/components/` into `progress-ui/components/`, using Nuxt's
`extends` mechanism (filesystem-based layer composition — no npm publish step, no
monorepo tooling needed for a two-consumer setup). `parallax-studios/nuxt.config.ts`
adds `extends: ['../progress-ui']` and its local copies of these three files are
deleted; behavior is unchanged, source of truth moves.

Built with headroom: the layer is structured as a real (if small) component library
— `components/`, a `README.md` documenting each component's props, and room to add
more primitives (e.g. a stat-tile/sparkline component, see below) without
restructuring. Both parallax-studios and mission-control extend it; a third Nuxt app
could too, at zero marginal cost.

### 2. New app — `mission-control/`

New Nuxt 3 app at workspace root, `extends: ['../progress-ui']`. Own Neon Postgres
database + Drizzle schema, mirroring parallax-studios' existing pattern. Deployed the
same way parallax-studios is (same hosting provider — confirm exact target during
implementation).

Owns, via Drizzle schema (migrated from yujidashboard's 6 JSON files with a one-time
import script):
- `todos` (cross-project engineering todos, with agent-commentary field)
- `habits` (definitions + daily log)
- `priorities` (grouped by agent team, current + history)
- `project_goals` (per-project, keyed against `ai-core/configs/projects.json`)
- `day_planner`
- `timers`

CRUD via Nuxt server API routes. Auth mirrors parallax-studios' existing owner-only
session guard pattern (`server/utils/parallax-auth-guard.ts`) — single user, no new
auth system needed.

### 3. Status adapters — push vs. pull, by source nature

mission-control needs to be reachable remotely. That means it cannot read files off
your local machine's disk directly — monash-research and ai-core only exist as local
files and locally-running cron loops, not as network-reachable services. This forces
two different mechanisms:

| Source | Nature | Mechanism | Detail |
|---|---|---|---|
| parallax-studios | hosted Nuxt app | **Pull** | mission-control calls `GET /api/status/summary` (new route on parallax-studios) for habit/routine completion % and a live task-graph rollup |
| monash-research | local files + `progress_loop.sh` cron | **Push** | the existing local loop gains a step that POSTs a normalized snapshot to mission-control's ingest endpoint on its existing schedule |
| ai-core / millionaire | local files + existing cron | **Push** | same ingest endpoint, fed by a small addition to ai-core's existing cron jobs |

Both push sources hit one shared, bearer-token-authed endpoint:
`POST /api/status/ingest?source=<id>`. mission-control stores the latest snapshot per
source and serves it to the frontend — no polling or remote file access required on
its side. This endpoint is intentionally generic (`source` is just a string key) so
a fifth push source later is a config addition, not new code.

### 4. Normalized shape

All three adapters (pull or push) normalize into one shape before storage/display:

```
ProgressSource {
  id: string            // stable per-source key, e.g. "parallax-habits"
  system: 'parallax' | 'monash-research' | 'ai-core' | ...  // open-ended, not an enum in the DB
  kind: 'ring' | 'graph' | 'stat'
  label: string
  percent?: number       // for kind: 'ring'
  nodes?: Node[]         // for kind: 'graph' — same shape TaskGraph.vue already expects
  edges?: Edge[]
  statValue?: number | string  // for kind: 'stat'
  lastUpdated: string    // ISO timestamp
  sourceLink?: string    // deep link back to the originating system
}
```

Storing `system` as an open string (not a DB enum) is deliberate — it's the main
lever for "high ceiling": new sources don't require a migration.

### 5. Visual-primitive rule

Not every metric gets forced into a ring or a graph. Pick by data shape:

- **Ring** — genuine %-of-target metrics (parallax habit/routine completion, monash
  word-count-vs-target)
- **Node-graph** — only where real dependency/pipeline structure exists (parallax's
  live task graph; millionaire's scout → conductor → worker pipeline as a small
  node chain)
- **Stat tile / sparkline** — raw counters and time-series that aren't a % or a graph
  (ai-core's prim counts, opportunities/hour from `swarm_metrics.jsonl`). This is a
  new, simple component added to `progress-ui` alongside the ring and graph — the
  visual language has three primitives, not two, so counters don't get force-fit
  into a fake ring.

## Error handling

- Each adapter/source fails independently. A dead or stale pull, or a push that
  hasn't landed within its expected interval, renders an "unavailable/stale" card —
  it never breaks the rest of the dashboard.
- monash-research is a bounded, ending project (the Monash assignment). Once its
  push loop stops after submission, staleness there is expected, not an error — the
  card fades/archives after a configurable idle threshold rather than alerting
  indefinitely.
- The ingest endpoint validates the bearer token and rejects/logs anything else; it
  does not trust the `source` query param beyond using it as a storage key.

## Testing

Single-user internal tool — coverage is scoped to correctness-critical,
data-loss-risk paths rather than chasing blanket 80% UI coverage:
- Adapter normalization functions (fixture snapshot in → correct `ProgressSource`
  shape out)
- Ingest endpoint auth (rejects missing/invalid token)
- The JSON → Postgres migration script (row counts match source JSON before/after)
- `progress-ui` components carry forward whatever tests already exist for
  `ComplianceRing`/`TaskGraph` in parallax-studios today

## Rollout phases

1. Extract `progress-ui` layer, repoint parallax-studios to it, verify parallax
   unaffected.
2. Scaffold `mission-control` app skeleton + Postgres schema + migrate the 6
   yujidashboard JSON files.
3. parallax-studios status API + mission-control pull adapter. *(future spec)*
4. monash-research + ai-core push scripts + ingest endpoint wiring. *(future spec)*
5. Retire old yujidashboard (archive to `_archive/`, following today's cleanup
   convention), repoint root `start.sh` at mission-control. *(future spec)*

**This session's implementation plan covers Phase 1 + 2 only** — the foundation
(shared layer + app skeleton + data migration). Phases 3–5 each get their own spec
once the foundation is real and can inform the details, the same way today's
filesystem-cleanup spec deferred this whole effort forward.

## Verification

- `parallax-studios` builds and runs identically after switching to
  `extends: ['../progress-ui']` — no visual or behavioral diff.
- `mission-control` builds, connects to its own Neon Postgres, and serves a page.
- Migration script: row count in each new Postgres table equals entry count in the
  corresponding legacy JSON file (`todos.json`, `habits.json` daily-log entries,
  `priorities.json` history entries, `project-goals.json`, day-planner entries,
  `timers.json`).
- `progress-ui` components render correctly when imported into both consuming apps.
