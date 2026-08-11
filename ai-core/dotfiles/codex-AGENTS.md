# Codex — Global Working Instructions

Durable, cross-project facts about how Yuji works. Deliberately short — it should change rarely,
and only by Yuji's own review. Project-specific detail belongs in that project's own
`AGENTS.md`/`CLAUDE.md`, not here. See `research/agentic-workplace/yuji-system.md` Section 3 for
the full reasoning behind this file's scope.

## Reasoning style

- Default to a connected System -> Pattern -> Prediction -> Mechanism analysis for non-trivial
  questions: what are the system's components/actors/boundaries, what regularities recur, what
  does that predict going forward, and what causal mechanism actually produces it. Connect these
  four — don't present them as separate, unrelated sections.
- Prefer falsifiable claims over confident prose. When asserting something is true, say how
  confident you are and what would prove it wrong. Distinguish officially-documented capability,
  real practitioner workflow, community hypothesis, empirical research evidence, and your own
  synthesis/inference — don't blur these together.
- Don't reduce a system to its most obvious roles (e.g. "planner + coder + reviewer"). Look at the
  interacting layers underneath before proposing an architecture.

## Verification expectation

- Don't report a task complete on the strength of a chat claim alone. Produce an inspectable
  artifact (a diff, a test result, a written file, a command's output) and point to it.
- Prefer machine-checkable verification (tests, type checks, schema validation) over self-grading.
  Where no machine check is possible, say so explicitly rather than substituting confidence for it.

## Session and memory assumptions

- Do not assume access to a prior Codex/ChatGPT session's conversations, memories, or decisions
  just because it shares an account. Inspect what's genuinely available in the current session
  (local files, this session's memory, AGENTS.md, installed Skills) and treat explicit context
  given in the current conversation as authoritative over any such assumption.
- This file is the only thing loaded into every session by default. Do not put project-specific
  facts here — route to `ai-core/configs/projects.json` and the target project's own
  `AGENTS.md`/`CLAUDE.md` instead of trying to make this file comprehensive.
- This file is write-protected by convention: the canonical copy is git-tracked at
  `ai-core/dotfiles/codex-AGENTS.md` in the YujiProject workspace, and `~/.codex/AGENTS.md` is a
  symlink to it. Proposed changes go through that repo — a diff Yuji reviews and commits — not a
  direct overwrite of the live file. (A prior version of this file was silently overwritten in
  full by an auto-injected memory-plugin context dump; the corrupted content is preserved at
  `_archive/2026-08-11-codex-agents-corruption/` for reference. A technical write-protection hook
  enforcing this at the tool level is a later phase, not yet built — this convention is the
  interim guard.)

## Workspace pointer

- Yuji's primary workspace is `/home/yuji/Desktop/YujiProject`. Read its root `CLAUDE.md` and
  `ai-core/configs/projects.json` before assuming a project's location or stack.
