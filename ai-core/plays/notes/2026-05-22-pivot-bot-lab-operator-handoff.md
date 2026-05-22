# Pivot Bot Lab operator handoff — 2026-05-22

Status: local trading-bot improvement loop is healthy, but **current-market paper readiness is blocked by stale local data**.

## Current direction

Continue improving the local PivotBreakout/Freqtrade bot here on Linux. Windows/project-millionaire path is paused.

The best current path is:

```text
approve scoped Binance 4h data refresh
→ regenerate local proxy + confluence reports
→ rerun doctor/readiness gate
→ only then reconsider paper dry-run launch approval
```

## Current system pieces

Bot Lab agent cast:

```text
Kairo — conductor / product owner
Mika — strategy engineer
Rook — backtest scientist
Vega — risk guardian
Iris — paper observer
```

Main status commands:

```bash
./ai-core/millionaire/agents/bot-lab/bin/doctor.sh
./ai-core/millionaire/agents/bot-lab/bin/status-board.sh
./ai-core/millionaire/agents/bot-lab/bin/open-dashboard.sh --print
./ai-core/millionaire/agents/bot-lab/bin/paper-readiness-gate.sh
```

Dashboard:

```text
ai-core/plays/outputs/status/pivot-bot-lab-status.html
```

## Latest evidence

Status board says:

```text
Doctor passes ✅
Paper-readiness gate blocked 🛑
Bot Lab tmux running ✅
HTML dashboard rendered ✅
```

Paper-readiness gate result:

```text
Result: blocked (pass=6 warn=1 block=1)
Blocker: confluence data is stale; refresh approval/runbook required before current-market paper readiness
```

Current confluence snapshot from stale local data:

| Pair | Candle UTC | Age | Class | Score | Caution |
|---|---|---:|---|---:|---:|
| BTC/USDT | 2026-04-08T16:00:00Z | ~43.7d | C_mixed | 6 | 3 |
| ETH/USDT | 2026-04-08T16:00:00Z | ~43.7d | B_watch | 8 | 1 |
| SOL/USDT | 2026-04-21T04:00:00Z | ~31.2d | C_mixed | 5 | 4 |

Interpretation: useful historical/context research only; not current-market evidence.

## Recent commits

```text
d9e68d9b feat(agents): add pivot dashboard launcher
4709dc69 feat(agents): integrate pivot dashboard status
42a5ff97 feat(agents): render pivot status dashboard
24165a0f feat(agents): add pivot status board
9c75e4da feat(data): add pivot post-refresh pipeline
95cdff8f feat(agents): add pivot paper readiness gate
1d67b3b1 feat(agents): verify scoped refresh in doctor
1224b36e feat(data): add scoped pivot refresh wrapper
172cfae1 docs(data): prepare pivot refresh approval
db8cd87c feat(strategy): flag stale confluence data
52c94614 feat(strategy): add pivot confluence check
cbf1e9e5 feat(agents): add pivot bot lab doctor
```

## Safe refresh path prepared

Scoped refresh wrapper:

```bash
./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --dry-run
```

Executes only after explicit approval:

```bash
./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --execute
```

Scope:

```text
Binance
4h
BTC/USDT, ETH/USDT, SOL/USDT
public OHLCV download only
```

Post-refresh local-only pipeline:

```bash
./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --dry-run
./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --execute
```

The post-refresh pipeline does not download data. It regenerates:

1. data freshness report
2. local OHLCV-derived proxy features
3. indicator + proxy confluence report
4. Bot Lab doctor
5. paper-readiness gate

## Exact approval text for data refresh

If Yuji wants to proceed, ask for/accept this explicit approval:

```text
I approve a network data refresh only for Binance BTC/USDT, ETH/USDT, SOL/USDT 4h OHLCV using the scoped Pivot refresh wrapper, for research/confluence checks only. No paper/live launch, no exchange keys, no active config edits, no container start/stop/restart.
```

After that approval, run:

```bash
cd /home/yuji/Desktop/YujiProject
./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --execute
./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --execute
```

## Safety boundary

Still not approved:

- paper/dry-run launch
- live trading
- exchange/API key use
- active config swaps
- container start/stop/restart
- remote push
- paid data

Quality tiers remain observation labels only. Local orderflow proxy is OHLCV-derived and must not be described as true orderflow.

## Recommended next move

Recommended: ask Yuji to approve the scoped Binance 4h data refresh. This is the smallest step that converts the current stale-but-useful research into current-market evidence for the next paper-readiness decision.
