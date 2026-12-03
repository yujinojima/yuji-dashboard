#!/usr/bin/env bash
# openclaw-handoff.sh — Emit a handoff briefing for the freqtrade+MCP loop.
#
# Usage:
#   ./openclaw-handoff.sh                          # print briefing to stdout
#   ./openclaw-handoff.sh --save                   # also write to ai-core/plays/handoffs/HANDOFF-<ts>.md
#   ./openclaw-handoff.sh --new-play <slug>        # scaffold next play file from template
#   ./openclaw-handoff.sh --save --new-play <slug> # both
#
# A handoff briefing is what you paste into a new Claude/Codex session to pick up
# exactly where the previous loop stopped. It is deliberately self-contained:
# no assumed prior context.

set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAYS_DIR="$WORKSPACE/ai-core/plays"
NOTES_DIR="$PLAYS_DIR/notes"
HANDOFFS_DIR="$PLAYS_DIR/handoffs"
QUESTIONS_FILE="$NOTES_DIR/questions.md"

cd "$WORKSPACE"

SAVE=false
NEW_PLAY_SLUG=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --save) SAVE=true; shift ;;
    --new-play) NEW_PLAY_SLUG="${2:-}"; shift 2 ;;
    -h|--help)
      grep -E '^#' "$0" | sed 's/^# \{0,1\}//' | head -15
      exit 0
      ;;
    *) echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

latest_play() {
  ls -1t "$PLAYS_DIR"/*.md 2>/dev/null | grep -v handoffs | head -1 || true
}

current_play="$(latest_play)"
play_name="$(basename "${current_play:-none}")"
today="$(date +%Y-%m-%d)"
ts="$(date +%Y-%m-%d-%H%M)"
branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo 'unknown')"

emit_briefing() {
  cat <<HEADER
# Handoff briefing — $ts

**Workspace:** $WORKSPACE
**Branch:** $branch
**Current play:** $play_name

---

## Where we are

HEADER

  if [[ -n "$current_play" ]]; then
    awk '/^## Status/{flag=1; print; next} flag && /^## /{flag=0} flag' "$current_play"
  else
    echo "_No play file found in $PLAYS_DIR_"
  fi

  cat <<'GIT'

---

## Recent commits (last 10)

```
GIT
  git log --oneline -10 2>/dev/null || echo "(git unavailable)"
  echo '```'

  cat <<'OPEN'

---

## Open questions

OPEN
  if [[ -s "$QUESTIONS_FILE" ]]; then
    cat "$QUESTIONS_FILE"
  else
    echo "_None recorded._"
  fi

  cat <<'TOOLS'

---

## Tools wired up

- **OpenClaw CLI** (main agent → Codex-backed) — `openclaw agent --agent main --session-id <id> --message "<prompt>"`
- **Loop driver** — `./ai-core/scripts/openclaw-freqtrade-loop.sh {status|run|accept|reject}`
- **Brief capture** — `./ai-core/tradepractice/tools/capture_morning_brief.sh`
- **Walk-forward** — `./ai-core/tradepractice/tools/walk_forward.sh <StrategyName>`
- **Freqtrade health** — `./ai-core/tradepractice/tools/freqtrade_mcp_health.sh`
- **TradingView MCP** — `mcp__tradingview__*` tools (chart, quote, draw, brief)

## Resume in a fresh session

Paste these lines into the new session:

```bash
cd /home/yuji/Desktop/YujiProject
./ai-core/scripts/openclaw-freqtrade-loop.sh status

# If a stage is pending and Codex needs to run it:
./ai-core/scripts/openclaw-freqtrade-loop.sh run

# If Stage 5 (Claude gate decision) is pending — read the walk-forward
# results from the most recent brief and update prim_registry.json
# accordingly. Stage 5 never goes to Codex.
```

## The validation gate (cheat sheet)

A strategy promotes only if walk-forward meets ALL:

- ≥ 6 valid OOS windows
- Mean Sharpe > 1.0
- Mean CAGR > 5%
- Mean trades per window ≥ 15
- Max single-window drawdown < 8%
- Beats current champion by ≥ 15%

Anything below = anti-prim. Recorded, not promoted.

---
TOOLS
}

scaffold_new_play() {
  local slug="$1"
  local new_play="$PLAYS_DIR/$today-$slug.md"
  if [[ -e "$new_play" ]]; then
    echo "Play already exists: $new_play" >&2
    return 1
  fi
  cat > "$new_play" <<EOF
# Play — $slug

**Started:** $today
**Owner pair:** Claude (planner/reviewer) + Codex (implementer)
**Target:** <one sentence — what does "done" look like>

## Why

<context — why is this play running, what does the previous play's state make this the right next step>

## Validation Gate

<what objective criteria mean this play succeeded — borrow from the freqtrade gate if relevant>

## Role Split

| Layer | Claude | Codex |
|---|---|---|
| Plan / decomposition | ✅ | — |
| Code writing | review only | ✅ |
| Decision authority | ✅ | — |
| Commit author | each stage | — |
| Push to remote | never without explicit user ask | never |

## Stages

### Stage 1 — <name>
- **Owner:** Codex
- **Action:** <one sentence>
- **Output:** <file or artifact>
- **Acceptance:** <how Claude checks>
- **Commit:** \`<type>(<scope>): <description>\`

## Coordination Protocol

1. Codex works from this file. Each stage ends with a Conventional Commit.
2. Codex never starts the next stage until Claude marks the previous one accepted.
3. If Codex needs a decision that isn't in this file, it stops and writes a question into \`ai-core/plays/notes/questions.md\`.
4. Never push without explicit user ask. Each stage = one commit. Don't bundle.

## Status

- Stage 1 — pending
EOF
  echo "Scaffolded: $new_play"
}

# ── main ────────────────────────────────────────────────────────────────
briefing="$(emit_briefing)"
echo "$briefing"

if [[ "$SAVE" == "true" ]]; then
  mkdir -p "$HANDOFFS_DIR"
  out="$HANDOFFS_DIR/HANDOFF-$ts.md"
  echo "$briefing" > "$out"
  echo
  echo "→ Saved to: $out" >&2
fi

if [[ -n "$NEW_PLAY_SLUG" ]]; then
  echo
  scaffold_new_play "$NEW_PLAY_SLUG"
fi
