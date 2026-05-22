#!/usr/bin/env bash
# Print and verify the exact scoped Pivot data-refresh approval request.
# Local-only preflight: no network, no trading, no keys, no containers.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
REFRESH="$ROOT/ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh"
DOCTOR="$ROOT/ai-core/millionaire/agents/bot-lab/bin/doctor.sh"
GATE="$ROOT/ai-core/millionaire/agents/bot-lab/bin/paper-readiness-gate.sh"
RUNBOOK="$ROOT/ai-core/plays/notes/2026-05-22-pivot-data-refresh-approval-runbook.md"

printf '# Pivot scoped data-refresh approval preflight\n\n'
printf 'Boundary: local preflight only; no network refresh, no trading, no keys, no containers.\n\n'

printf '## 1. Doctor\n\n'
if "$DOCTOR" >/tmp/pivot-refresh-preflight-doctor.log 2>&1; then
  printf '✅ doctor passed local checks\n'
else
  printf '🛑 doctor failed; inspect /tmp/pivot-refresh-preflight-doctor.log\n'
  exit 1
fi

printf '\n## 2. Current paper-readiness gate\n\n'
set +e
"$GATE" >/tmp/pivot-refresh-preflight-gate.log 2>&1
GATE_RC=$?
set -e
if [ "$GATE_RC" -eq 0 ]; then
  printf '✅ readiness gate currently passes; refresh may not be necessary.\n'
else
  printf '⚠️ readiness gate currently blocks, expected while data is stale.\n'
  grep -E 'Result:|confluence data is stale|Recommended next move' /tmp/pivot-refresh-preflight-gate.log || true
fi

printf '\n## 3. Scoped refresh dry-run command\n\n```bash\n'
"$REFRESH" --dry-run | tee /tmp/pivot-refresh-preflight-dryrun.txt
printf '```\n'

if grep -q -- '--exchange binance' /tmp/pivot-refresh-preflight-dryrun.txt \
  && grep -q -- '--timeframes 4h' /tmp/pivot-refresh-preflight-dryrun.txt \
  && grep -q 'BTC/USDT' /tmp/pivot-refresh-preflight-dryrun.txt \
  && grep -q 'ETH/USDT' /tmp/pivot-refresh-preflight-dryrun.txt \
  && grep -q 'SOL/USDT' /tmp/pivot-refresh-preflight-dryrun.txt \
  && ! grep -qi 'kraken' /tmp/pivot-refresh-preflight-dryrun.txt; then
  printf '\n✅ dry-run scope verified: Binance 4h BTC/ETH/SOL only; no Kraken.\n'
else
  printf '\n🛑 dry-run scope check failed. Do not request approval until fixed.\n'
  exit 1
fi

cat <<'EOF'

## 4. Exact approval text

If Yuji wants to proceed, approve exactly this scope:

```text
I approve a network data refresh only for Binance BTC/USDT, ETH/USDT, SOL/USDT 4h OHLCV using the scoped Pivot refresh wrapper, for research/confluence checks only. No paper/live launch, no exchange keys, no active config edits, no container start/stop/restart.
```

After approval only, run:

```bash
cd /home/yuji/Desktop/YujiProject
./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --execute
./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --execute
```
EOF

printf '\nRunbook:\n\ntxt: %s\n\n' "${RUNBOOK#$ROOT/}"
