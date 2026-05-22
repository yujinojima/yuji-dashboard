#!/usr/bin/env bash
# Static safety audit for Pivot Bot Lab helper scripts.
# Local grep/static inspection only; executes no trading/network/container actions.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
cd "$ROOT"

TARGET_FILES=(
  ai-core/millionaire/agents/bot-lab/bin/*.sh
  ai-core/millionaire/agents/bot-lab/bin/*.py
  ai-core/tradepractice/tools/pivot_*.sh
  ai-core/tradepractice/tools/pivot_*.py
)

# Files that are allowed to mention approval-gated execution/network commands
# because their purpose is to print or guard those commands.
ALLOW_RISK_RE='(pivot_binance_4h_data_refresh\.sh|refresh-approval-preflight\.sh|approval-packet\.sh|handoff\.sh|commands\.sh|status-board\.sh|render-status-html\.py|pivot_post_refresh_pipeline\.sh|audit-scripts\.sh|doctor\.sh)'

# Operationally risky command tokens. Avoid generic words like "secret" in
# comments/negative safety text; those are checked separately by reviewers.
RISK_RE='(--execute|download-data|freqtrade trade|docker compose|docker-compose|docker exec|docker inspect|docker ps|rm -rf|git push|curl |wget )'

unexpected=0
expected=0

printf 'Pivot Bot Lab script safety audit\n'
printf 'Boundary: static local scan only; no commands executed.\n\n'

while IFS= read -r -d '' file; do
  # Skip binary/cache/noisy files.
  case "$file" in
    *__pycache__*|*.pyc|*.sqlite|*.feather|*.csv|*.html) continue ;;
  esac
  if grep -EIn "$RISK_RE" "$file" >/tmp/pivot-audit-matches.txt 2>/dev/null; then
    if [[ "$file" =~ $ALLOW_RISK_RE ]]; then
      printf '⚠️ expected guarded risk mentions: %s\n' "$file"
      sed 's/^/   /' /tmp/pivot-audit-matches.txt | sed -n '1,12p'
      expected=$((expected+1))
    else
      printf '🛑 unexpected risky token(s): %s\n' "$file"
      sed 's/^/   /' /tmp/pivot-audit-matches.txt | sed -n '1,20p'
      unexpected=$((unexpected+1))
    fi
  fi
  rm -f /tmp/pivot-audit-matches.txt
done < <(printf '%s\0' ${TARGET_FILES[@]})

printf '\nSummary: expected_guarded=%d unexpected=%d\n' "$expected" "$unexpected"

if [ "$unexpected" -gt 0 ]; then
  cat <<'EOF'

Verdict: BLOCK / Vega review required.
Unexpected risky tokens appeared outside known guarded scripts.
EOF
  exit 1
fi

cat <<'EOF'

Verdict: PASS.
Only known guarded scripts mention approval-gated/network/operational tokens.
EOF
