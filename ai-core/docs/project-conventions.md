# Per-Project Directory Conventions

Phase 0 of the agentic-workplace architecture — see
`research/agentic-workplace/implementation-roadmap.md`. Generalizes the pattern
`research/agentic-workplace/` itself already demonstrates.

## Convention

Any project or long-running body of work in this workspace should have, as needed (not all three
speculatively from day one — add a directory when its first file exists):

- **`tasks/`** — one file per resumable unit of work, copied from
  `ai-core/templates/task-template.md`. Archive completed tasks into `tasks/archive/` rather than
  deleting them — the history is worth keeping.
- **`docs/decisions/`** — one file per non-obvious architectural or scope decision, dated, with the
  reasoning behind it. Doesn't need a heavy ADR format; a short "what we decided and why" is
  enough to stop the same decision being silently re-litigated later.
- **`research/`** — durable research artifacts when a project does substantial investigation. See
  `research/agentic-workplace/` for the full shape: `sources.md`, `evidence-matrix.md`, synthesis
  files, an applied-architecture file, a roadmap, and a `README.md` indexing all of it.

## Handoffs

Use `ai-core/templates/handoff-template.md` at the end of any multi-step task or session where
work will resume later, especially across a session boundary. This is what lets a cold session —
no chat history — pick up correctly. See `research/agentic-workplace/failure-modes.md` for why
this matters: state that only lives in chat is a repeatedly observed failure mode across the
practitioner evidence this research project gathered.

## Why

See `research/agentic-workplace/mechanisms.md` (Context Externalization, Environmental Feedback)
and `research/agentic-workplace/yuji-system.md` Section 3 (Information Placement Theory) for the
full reasoning. Short version: an inspectable artifact survives a session boundary; a chat claim
does not.
