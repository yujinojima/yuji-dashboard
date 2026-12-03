#!/bin/bash
# Project Millionaire — Configuration
# 7-step research-to-deploy loop across crypto (freqtrade) + polymarket

# Cron has a minimal PATH — ensure claude CLI is reachable from watchdog fires.
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

MILLIONAIRE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "$MILLIONAIRE_DIR/../.." && pwd)"
STATE_DIR="$MILLIONAIRE_DIR/state"
INBOX_DIR="$STATE_DIR/inbox"
LOG_FILE="$STATE_DIR/log.jsonl"
STATUS_FILE="$STATE_DIR/status.txt"
CYCLE_FILE="$STATE_DIR/cycle.txt"
BRIEF_FILE="$MILLIONAIRE_DIR/brief.md"
KNOWLEDGE_DIR="$MILLIONAIRE_DIR/knowledge"
DECISIONS_FILE="$STATE_DIR/millionaire-decisions.jsonl"

# Inbox sub-dirs (7-step pipeline)
SCOUT_RAW="$INBOX_DIR/scout/raw"
SCOUT_DONE="$INBOX_DIR/scout/done"
DISTILLER_PENDING="$INBOX_DIR/distiller/pending"
REGIME_PENDING="$INBOX_DIR/regime-detector/pending"
CONDUCTOR_APPROVED="$INBOX_DIR/conductor/approved"
CONDUCTOR_REJECTED="$INBOX_DIR/conductor/rejected"
IMPLEMENTER_SELECTION="$INBOX_DIR/implementer/selection.json"
VALIDATOR_PENDING="$INBOX_DIR/validator/pending"

# Target projects
FREQTRADE_DIR="$WORKSPACE_DIR/freqtrade"
POLYMARKET_DIR="$WORKSPACE_DIR/polymarket-bot"

# Loop settings
MAX_CYCLES="${MAX_CYCLES:-4}"
POLL_INTERVAL="${POLL_INTERVAL:-5}"
CLAUDE_BIN="${CLAUDE_BIN:-claude}"

# Models — overridden by smart-conductor.sh based on budget headroom
MODEL_SCOUT="${MODEL_SCOUT:-sonnet}"
MODEL_DISTILLER="${MODEL_DISTILLER:-sonnet}"
MODEL_REGIME="${MODEL_REGIME:-sonnet}"
MODEL_CONDUCTOR="${MODEL_CONDUCTOR:-sonnet}"
MODEL_IMPLEMENTER="${MODEL_IMPLEMENTER:-sonnet}"
MODEL_VALIDATOR="${MODEL_VALIDATOR:-sonnet}"
MODEL_POLYMARKET="${MODEL_POLYMARKET:-sonnet}"

# Token-saving: terse mode
TERSE_RULES="CRITICAL OUTPUT RULES:
- No preamble. No filler. No meta-commentary.
- Never say 'I will now...' or 'Let me...' — just do it.
- Output format only. Let code and data speak.
- Technical terms, code, paths, numbers: exact. Prose: minimal."
