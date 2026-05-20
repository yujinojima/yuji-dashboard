# PivotBreakout paper dry-run operator runbook and rollback — 2026-05-21

- Play: `ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md`
- Stage: 4 — Operator runbook and rollback
- Status: runbook design only; commands documented but not executed.

## Current approval boundary

This runbook is for a **later-approved** Freqtrade dry-run/paper launch only.

This stage did **not** execute any command in this runbook. It did not start, stop, restart, or inspect a live container.

Paper launch is still **not approved** until Stage 5 produces an approval packet and Yuji explicitly approves it.

Live launch is **not approved** under any part of this runbook.

## Approval must be separate from commands

Do not run the launch commands just because this runbook exists.

A later approval must explicitly name the exact scope, for example:

```text
I approve starting PivotBreakout paper dry-run only using YujiPivotBreakoutStrategy, 4h, BTC/USDT, ETH/USDT, SOL/USDT, config-pivot-paper-approved.local.json, 1000 USDT dry-run wallet, 50 USDT stake, max 3 open trades, no live trading.
```

The approval message is not itself a shell command. After approval, the operator may run the command blocks below exactly as reviewed.

## Dry-run scope

Approved-candidate scope for this runbook:

```text
strategy: YujiPivotBreakoutStrategy
timeframe: 4h
exchange mode: Binance spot dry-run/paper
pairs: BTC/USDT, ETH/USDT, SOL/USDT
dry_run: true
dry_run_wallet: 1000 USDT
stake_amount: 50 USDT
tradable_balance_ratio: 0.5
max_open_trades: 3
quality tiers: observation-only A+/A/B/C/D labels
live trading: prohibited
exchange/API keys: prohibited unless separately approved and never committed
```

## Files used by the runbook

Committed draft config:

```text
freqtrade/user_data/config-pivot-paper-draft.json
```

Later-approved local runtime config generated from the draft:

```text
freqtrade/user_data/config-pivot-paper-approved.local.json
```

The `.local.json` file is intentionally runtime-local and should not be committed if it ever contains operator-specific settings.

Runtime log candidate:

```text
freqtrade/user_data/logs/pivot-paper-draft.log
```

Dry-run database:

```text
freqtrade/user_data/tradesv3.pivot-paper-draft.sqlite
```

Observation outputs:

```text
ai-core/plays/outputs/paper/pivot-paper-signals.csv
ai-core/plays/outputs/paper/pivot-paper-trades.csv
ai-core/plays/outputs/paper/pivot-paper-quality-tier-summary.csv
ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl
ai-core/plays/outputs/paper/pivot-paper-review-YYYY-MM-DD.md
```

Container name:

```text
freqtrade-pivot-paper
```

## Preflight checks after approval

Run these only after Yuji approves paper launch.

### 1. Confirm repository and expected files

```bash
cd /home/yuji/Desktop/YujiProject
pwd
test -f freqtrade/user_data/config-pivot-paper-draft.json
test -f freqtrade/user_data/strategies/YujiResearchStrategies.py
test -f ai-core/plays/notes/2026-05-21-pivot-paper-requirements.md
test -f ai-core/plays/notes/2026-05-21-pivot-paper-config-plan.md
test -f ai-core/plays/notes/2026-05-21-pivot-paper-observation-logging.md
test -f ai-core/plays/notes/2026-05-21-pivot-paper-runbook.md
```

### 2. Validate the committed draft remains dry-run only

```bash
cd /home/yuji/Desktop/YujiProject
python3 - <<'PY'
import json
from pathlib import Path
p = Path('freqtrade/user_data/config-pivot-paper-draft.json')
d = json.loads(p.read_text())
assert d['dry_run'] is True, 'dry_run must be true'
assert d['strategy'] == 'YujiPivotBreakoutStrategy', 'unexpected strategy'
assert d['timeframe'] == '4h', 'unexpected timeframe'
assert d['trading_mode'] == 'spot', 'unexpected trading mode'
assert d['stake_currency'] == 'USDT', 'unexpected stake currency'
assert d['stake_amount'] == 50, 'unexpected stake amount'
assert d['dry_run_wallet'] == 1000, 'unexpected dry-run wallet'
assert d['max_open_trades'] == 3, 'unexpected max open trades'
assert d['tradable_balance_ratio'] == 0.5, 'unexpected tradable balance ratio'
assert d['exchange']['name'] == 'binance', 'unexpected exchange'
assert d['exchange']['pair_whitelist'] == ['BTC/USDT', 'ETH/USDT', 'SOL/USDT'], 'unexpected pair whitelist'
assert d['telegram']['enabled'] is False, 'telegram must be disabled'
assert d['api_server']['enabled'] is False, 'api server must be disabled'
assert d['exchange'].get('key', '') == '', 'exchange key must be empty'
assert d['exchange'].get('secret', '') == '', 'exchange secret must be empty'
text = p.read_text().lower()
for forbidden in ['jwt_secret_key', 'password', 'token']:
    assert forbidden not in text, f'forbidden secret-like field present: {forbidden}'
print('OK: draft config is dry-run only and contains no committed secrets')
PY
```

### 3. Confirm no paper container is already running

```bash
docker ps --filter name=freqtrade-pivot-paper --format '{{.Names}} {{.Status}}'
```

Expected before launch:

```text
# no output
```

If a container is already present, do not launch another one. Use the status/log review section first.

### 4. Create the runtime-local approved config

The committed draft uses `initial_state: stopped` as a safety latch. After explicit approval, generate a local runtime config with `initial_state: running` so the paper process can actually observe dry-run entries. This file is non-active and Pivot-specific.

```bash
cd /home/yuji/Desktop/YujiProject
python3 - <<'PY'
import json
from pathlib import Path
src = Path('freqtrade/user_data/config-pivot-paper-draft.json')
dst = Path('freqtrade/user_data/config-pivot-paper-approved.local.json')
d = json.loads(src.read_text())
assert d['dry_run'] is True
assert d['strategy'] == 'YujiPivotBreakoutStrategy'
assert d['exchange']['pair_whitelist'] == ['BTC/USDT', 'ETH/USDT', 'SOL/USDT']
assert d['exchange'].get('key', '') == ''
assert d['exchange'].get('secret', '') == ''
d['bot_name'] = 'pivot-paper-approved-local'
d['initial_state'] = 'running'
d['dry_run'] = True
d['api_server']['enabled'] = False
d['telegram']['enabled'] = False
dst.write_text(json.dumps(d, indent=2) + '\n')
print(f'wrote {dst}')
PY
```

### 5. Validate the runtime-local approved config

```bash
cd /home/yuji/Desktop/YujiProject
python3 - <<'PY'
import json
from pathlib import Path
p = Path('freqtrade/user_data/config-pivot-paper-approved.local.json')
d = json.loads(p.read_text())
assert d['dry_run'] is True, 'dry_run must be true'
assert d['initial_state'] == 'running', 'approved paper runtime config should start running'
assert d['strategy'] == 'YujiPivotBreakoutStrategy'
assert d['timeframe'] == '4h'
assert d['exchange']['pair_whitelist'] == ['BTC/USDT', 'ETH/USDT', 'SOL/USDT']
assert d['api_server']['enabled'] is False
assert d['telegram']['enabled'] is False
assert d['exchange'].get('key', '') == ''
assert d['exchange'].get('secret', '') == ''
print('OK: runtime-local config is approved-scope dry-run only')
PY
```

## Start command — dry-run only, after approval

Do not run this command before explicit Yuji approval.

This uses `docker run` directly so it does not start/restart any existing Compose service.

```bash
cd /home/yuji/Desktop/YujiProject
mkdir -p ai-core/plays/outputs/paper freqtrade/user_data/logs
docker run -d \
  --name freqtrade-pivot-paper \
  --restart no \
  -v /home/yuji/Desktop/YujiProject/freqtrade/user_data:/freqtrade/user_data \
  -v /home/yuji/Desktop/YujiProject/ai-core/millionaire/state/allocator:/allocator-state \
  -v /home/yuji/Desktop/YujiProject/ai-core/millionaire/state/learning:/learning-state \
  freqtradeorg/freqtrade:stable \
  /bin/sh -c 'pip install -r /freqtrade/user_data/requirements.txt -q && freqtrade trade --logfile /freqtrade/user_data/logs/pivot-paper-draft.log --db-url sqlite:////freqtrade/user_data/tradesv3.pivot-paper-draft.sqlite --config /freqtrade/user_data/config-pivot-paper-approved.local.json --strategy YujiPivotBreakoutStrategy'
```

Dry-run safety expectations:

- Config path is `/freqtrade/user_data/config-pivot-paper-approved.local.json`.
- `dry_run` is true in that config.
- Exchange key and secret are empty.
- API server is disabled.
- Telegram is disabled.
- Pairlist is static and limited to BTC/USDT, ETH/USDT, SOL/USDT.
- Database is separate from champion/challenger/live databases.
- Container restart policy is `no`.

## Immediate post-start status checks

Run after the start command if approval was granted and launch was performed.

```bash
docker ps --filter name=freqtrade-pivot-paper --format 'table {{.Names}}\t{{.Status}}\t{{.Image}}'
```

```bash
docker logs --tail 120 freqtrade-pivot-paper
```

```bash
cd /home/yuji/Desktop/YujiProject
ls -lh freqtrade/user_data/logs/pivot-paper-draft.log freqtrade/user_data/tradesv3.pivot-paper-draft.sqlite 2>/dev/null || true
```

```bash
cd /home/yuji/Desktop/YujiProject
python3 - <<'PY'
import json
from pathlib import Path
p = Path('freqtrade/user_data/config-pivot-paper-approved.local.json')
d = json.loads(p.read_text())
print('dry_run=', d.get('dry_run'))
print('strategy=', d.get('strategy'))
print('timeframe=', d.get('timeframe'))
print('pairs=', d.get('exchange', {}).get('pair_whitelist'))
print('api_server_enabled=', d.get('api_server', {}).get('enabled'))
print('telegram_enabled=', d.get('telegram', {}).get('enabled'))
print('exchange_credentials_empty=', d.get('exchange', {}).get('key', '') == '' and d.get('exchange', {}).get('secret', '') == '')
PY
```

Stop immediately if any check contradicts the approved scope.

## Routine status review commands

### Container status

```bash
docker ps --filter name=freqtrade-pivot-paper --format 'table {{.Names}}\t{{.Status}}\t{{.RunningFor}}\t{{.Image}}'
```

### Runtime logs

```bash
docker logs --tail 200 freqtrade-pivot-paper
```

```bash
cd /home/yuji/Desktop/YujiProject
tail -n 200 freqtrade/user_data/logs/pivot-paper-draft.log
```

### Dry-run database file check

```bash
cd /home/yuji/Desktop/YujiProject
ls -lh freqtrade/user_data/tradesv3.pivot-paper-draft.sqlite*
```

### Approved pair/config check

```bash
cd /home/yuji/Desktop/YujiProject
python3 - <<'PY'
import json
from pathlib import Path
p = Path('freqtrade/user_data/config-pivot-paper-approved.local.json')
d = json.loads(p.read_text())
checks = {
    'dry_run_true': d.get('dry_run') is True,
    'strategy_ok': d.get('strategy') == 'YujiPivotBreakoutStrategy',
    'timeframe_ok': d.get('timeframe') == '4h',
    'pairs_ok': d.get('exchange', {}).get('pair_whitelist') == ['BTC/USDT', 'ETH/USDT', 'SOL/USDT'],
    'max_open_trades_ok': d.get('max_open_trades') == 3,
    'api_server_disabled': d.get('api_server', {}).get('enabled') is False,
    'telegram_disabled': d.get('telegram', {}).get('enabled') is False,
    'exchange_credentials_empty': d.get('exchange', {}).get('key', '') == '' and d.get('exchange', {}).get('secret', '') == '',
}
for k, v in checks.items():
    print(f'{k}: {v}')
if not all(checks.values()):
    raise SystemExit('CONFIG CHECK FAILED: stop paper container')
PY
```

## Observation/log review cadence

Use the Stage 3 logging plan for output files and fields.

Minimum cadence:

- First review: after first detected signal or first 24 hours, whichever comes first.
- Daily lightweight review while running.
- Weekly evidence review every 7 calendar days or after at least 10 closed paper trades, whichever comes later.
- No tier-based filtering/sizing review before at least 30 calendar days and meaningful closed-trade sample.

Daily review should check:

```text
- dry_run remains true
- live trading absent
- approved pairlist only
- strategy/timeframe unchanged
- active configs untouched
- logs/database being written
- quality tiers populated or missing-tier caveats explicit
- TradingView/manual observations linked where available
- kill-switch warnings absent
```

## Stop command

Use this for normal stop, kill-switch stop, or rollback start.

```bash
docker stop --time 60 freqtrade-pivot-paper
```

If the container does not stop after 60 seconds, use:

```bash
docker kill freqtrade-pivot-paper
```

Then confirm it is stopped:

```bash
docker ps --filter name=freqtrade-pivot-paper --format '{{.Names}} {{.Status}}'
docker ps -a --filter name=freqtrade-pivot-paper --format '{{.Names}} {{.Status}}'
```

Expected after stop:

```text
freqtrade-pivot-paper Exited ...
```

## Rollback / archive plan

Rollback should preserve evidence first, then remove the runtime container.

### 1. Stop the container

```bash
docker stop --time 60 freqtrade-pivot-paper
```

### 2. Create an evidence archive directory

```bash
cd /home/yuji/Desktop/YujiProject
RUN_TS=$(date -u +%Y%m%dT%H%M%SZ)
ARCHIVE_DIR="ai-core/plays/outputs/paper/archive/pivot-paper-${RUN_TS}"
mkdir -p "$ARCHIVE_DIR"
printf '%s\n' "$ARCHIVE_DIR"
```

### 3. Copy logs/config/database/observations into archive

```bash
cd /home/yuji/Desktop/YujiProject
cp -v freqtrade/user_data/config-pivot-paper-approved.local.json "$ARCHIVE_DIR/" 2>/dev/null || true
cp -v freqtrade/user_data/logs/pivot-paper-draft.log "$ARCHIVE_DIR/" 2>/dev/null || true
cp -v freqtrade/user_data/tradesv3.pivot-paper-draft.sqlite* "$ARCHIVE_DIR/" 2>/dev/null || true
cp -v ai-core/plays/outputs/paper/pivot-paper-signals.csv "$ARCHIVE_DIR/" 2>/dev/null || true
cp -v ai-core/plays/outputs/paper/pivot-paper-trades.csv "$ARCHIVE_DIR/" 2>/dev/null || true
cp -v ai-core/plays/outputs/paper/pivot-paper-quality-tier-summary.csv "$ARCHIVE_DIR/" 2>/dev/null || true
cp -v ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl "$ARCHIVE_DIR/" 2>/dev/null || true
```

### 4. Remove stopped runtime container

```bash
docker rm freqtrade-pivot-paper
```

### 5. Preserve the local runtime config instead of deleting it

```bash
cd /home/yuji/Desktop/YujiProject
RUN_TS=$(date -u +%Y%m%dT%H%M%SZ)
mv -v freqtrade/user_data/config-pivot-paper-approved.local.json "freqtrade/user_data/config-pivot-paper-approved.local.${RUN_TS}.stopped.json" 2>/dev/null || true
```

### 6. Confirm no runtime container remains

```bash
docker ps -a --filter name=freqtrade-pivot-paper --format '{{.Names}} {{.Status}}'
```

Expected after rollback:

```text
# no output
```

## Kill-switch rules

If any kill-switch fires, stop first, then archive/rollback.

### Performance kill-switches

Stop paper if any of these occur:

- Paper closed-trade drawdown proxy reaches or exceeds **8%** of the 1000 USDT dry-run wallet.
- Paper realized loss reaches or exceeds **50 USDT in one UTC day**.
- Paper realized loss reaches or exceeds **100 USDT in one rolling 7-day period**.
- Consecutive closed paper losses reach **4 trades**.
- Any single paper trade loses more than **5.5%**, matching or exceeding the strategy stoploss boundary.

### Behavior kill-switches

Stop paper if any of these occur:

- More than **3 open trades** appear.
- Any pair outside `BTC/USDT`, `ETH/USDT`, `SOL/USDT` appears.
- Any timeframe other than `4h` appears in signal/tier logs.
- More than **6 new entries in 24 hours** occur across all pairs, which is suspicious for a 4h structural breakout strategy.
- Entry behavior indicates quality tiers are filtering, blocking, or sizing trades without explicit later approval.

### Data integrity kill-switches

Stop paper if any of these occur:

- OHLCV/state/proxy context is stale or missing for more than **2 consecutive closed 4h candles**.
- More than **20% of new signal rows in a day** have missing quality tier assignment.
- Signal/trade/tier joins fail for more than **2 consecutive closed trades**.
- Timestamps, pair names, or trade IDs cannot be reconciled across Freqtrade logs and observation files.
- Local proxy fields are presented as true orderflow instead of OHLCV-derived proxy context.

### Configuration kill-switches

Stop paper immediately if any of these occur:

- `dry_run` is not true.
- Strategy is not `YujiPivotBreakoutStrategy`.
- Timeframe is not `4h`.
- Trading mode is not spot.
- Pair whitelist differs from `BTC/USDT`, `ETH/USDT`, `SOL/USDT`.
- `stake_amount`, `dry_run_wallet`, `tradable_balance_ratio`, or `max_open_trades` differs from approved values.
- API server becomes enabled without separate explicit approval.
- Telegram becomes enabled without separate explicit approval.
- Exchange key/secret fields are non-empty in committed or runtime config.
- Any active champion/challenger/live config is modified as part of paper operation.

### Operational kill-switches

Stop paper if any of these occur:

- Container exits/restarts unexpectedly.
- Runtime log is not being written.
- Dry-run database is not being written after expected activity.
- Status/log commands fail and the operator cannot confirm dry-run-only state.
- Disk space, permissions, or dependency installation failures prevent reliable observation.

### Scope kill-switches

Stop and ask Yuji before continuing if any request appears to:

- switch from dry-run to live
- add pairs
- change timeframe
- use exchange/API keys
- change stake/wallet/open-trade limits
- enable Telegram/API server
- start/restart existing champion/challenger/live containers
- convert quality tiers into automatic filters or sizing rules
- push paper artifacts remotely before review

## Kill-switch stop-and-archive command block

Use this when a kill-switch fires.

```bash
cd /home/yuji/Desktop/YujiProject
docker stop --time 60 freqtrade-pivot-paper || docker kill freqtrade-pivot-paper
RUN_TS=$(date -u +%Y%m%dT%H%M%SZ)
ARCHIVE_DIR="ai-core/plays/outputs/paper/archive/kill-switch-${RUN_TS}"
mkdir -p "$ARCHIVE_DIR"
docker logs freqtrade-pivot-paper > "$ARCHIVE_DIR/docker-logs.txt" 2>&1 || true
cp -v freqtrade/user_data/config-pivot-paper-approved.local.json "$ARCHIVE_DIR/" 2>/dev/null || true
cp -v freqtrade/user_data/logs/pivot-paper-draft.log "$ARCHIVE_DIR/" 2>/dev/null || true
cp -v freqtrade/user_data/tradesv3.pivot-paper-draft.sqlite* "$ARCHIVE_DIR/" 2>/dev/null || true
cp -v ai-core/plays/outputs/paper/pivot-paper-*.csv "$ARCHIVE_DIR/" 2>/dev/null || true
cp -v ai-core/plays/outputs/paper/pivot-paper-*.jsonl "$ARCHIVE_DIR/" 2>/dev/null || true
docker rm freqtrade-pivot-paper
printf 'Archived kill-switch evidence to %s\n' "$ARCHIVE_DIR"
```

## Actions explicitly prohibited by this runbook

Even after paper approval, this runbook does not permit:

- live trading
- real orders
- exchange/API key use unless separately approved and never committed
- editing active champion/challenger/live configs
- starting/restarting existing champion/challenger/live containers
- network backfills/downloads
- changing `data/primitive_scores.csv`
- changing the locked `final_score` formula
- tier-based auto-blocking
- tier-based sizing boosts/reductions
- remote push

## Acceptance mapping

- Explicit commands: yes — preflight, runtime-local config creation, start, status/log review, stop, rollback, kill-switch archive.
- Reversible: yes — stop, archive, remove runtime container, preserve local runtime config with `.stopped` suffix.
- Dry-run only: yes — validates and uses `dry_run: true`; live trading prohibited.
- Commands separated from approval: yes — approval phrase is documented separately and is not a command.
- Includes status/log review: yes.
- Includes stop/rollback: yes.
- Includes kill-switch rules: yes.
- Did not execute start/stop commands in this stage: yes.

## Stage 4 verdict

Stage 4 is complete as a design artifact.

Paper launch is **not approved**.
Live launch is **not approved**.

Recommended next move, only if requested: proceed to Stage 5 for Claude/OpenClaw approval packet checkpoint and a final yes/no recommendation to ask Yuji for paper launch approval.
