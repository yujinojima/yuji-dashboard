# Pivot Bot Lab handoff

Generated UTC: 2026-05-22T12:04:31Z
Git HEAD: f6fc9871

## Current state

- status: `blocked`
- blockers: `stale_local_ohlcv_confluence`
- warnings: `git_maintenance_warn`
- next action: Run refresh approval preflight; if Yuji approves, refresh Binance 4h BTC/ETH/SOL and run post-refresh pipeline.
- doctor: `pass`
- script audit: `pass`
- git health: `warn`
- paper readiness: `fail`

## Confluence snapshot

- BTC/USDT: candle=2026-04-08T16:00:00Z age_days=43.74967725788195 stale=True class=C_mixed score=6 caution=3
- ETH/USDT: candle=2026-04-08T16:00:00Z age_days=43.74967740668981 stale=True class=B_watch score=8 caution=1
- SOL/USDT: candle=2026-04-21T04:00:00Z age_days=31.249677555914353 stale=True class=C_mixed score=5 caution=4

## Start here

```bash
./ai-core/millionaire/agents/bot-lab/bin/briefing.sh
./ai-core/millionaire/agents/bot-lab/bin/smoke.sh
./ai-core/millionaire/agents/bot-lab/bin/status-board.sh
./ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh
```

## Approval-gated next action

Do not run refresh unless Yuji explicitly approves this exact scope:

```text
I approve a network data refresh only for Binance BTC/USDT, ETH/USDT, SOL/USDT 4h OHLCV using the scoped Pivot refresh wrapper, for research/confluence checks only. No paper/live launch, no exchange keys, no active config edits, no container start/stop/restart.
```

After approval only:

```bash
cd /home/yuji/Desktop/YujiProject
./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --execute
./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --execute
```

## Hard boundaries

- no paper/live launch without explicit Yuji approval
- no exchange/API keys
- no active config swaps
- no container start/stop/restart
- no network refresh/backfill without explicit approval
- no remote push
- local orderflow proxy is OHLCV-derived, not true orderflow
- quality tiers are observation/context labels only

## Artifacts

- status JSON: `ai-core/millionaire/state/bot-lab/status.json`
- dashboard: `ai-core/plays/outputs/status/pivot-bot-lab-status.html`
- snapshot index: `ai-core/plays/outputs/status/snapshots/index.md`
- latest snapshot JSON: `ai-core/plays/outputs/status/snapshots/latest.json`
- latest snapshot Markdown: `ai-core/plays/outputs/status/snapshots/latest.md`
- approval runbook: `ai-core/plays/notes/2026-05-22-pivot-data-refresh-approval-runbook.md`
