# PivotBreakout local data refresh approval runbook — 2026-05-22

Status: approval/runbook only. No network backfill executed.

## Why this exists

The team strategy confluence check is useful, but current local Binance 4h candles are stale:

```text
BTC/USDT latest: 2026-04-08T16:00:00Z (~43.7d old at report time)
ETH/USDT latest: 2026-04-08T16:00:00Z (~43.7d old at report time)
SOL/USDT latest: 2026-04-21T04:00:00Z (~31.2d old at report time)
```

So any confluence result is historical/context research, not current-market evidence.

Best-case upside of a controlled refresh:

```text
fresh local Binance 4h OHLCV
→ regenerate local orderflow proxy features
→ rerun indicator confluence check
→ produce current paper-observation scouting context
→ decide whether paper launch is still attractive
```

## Approval boundary

This runbook does **not** approve or perform a refresh.

Still prohibited unless Yuji explicitly approves:

- network backfills/downloads
- paper/live launch
- exchange/API keys
- active config edits
- container start/stop/restart
- remote push

## Existing safe tooling

Scoped Binance 4h Pivot refresh wrapper:

```text
ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh
```

Broader backfill command planner:

```text
ai-core/tradepractice/tools/freqtrade_data_backfill.sh
```

Prefer the scoped wrapper for this Pivot refresh so Kraken data is not downloaded under a Binance-only approval.

Freshness report:

```text
ai-core/tradepractice/tools/freqtrade_data_report.py
```

Confluence check:

```text
ai-core/tradepractice/tools/pivot_indicator_confluence_check.py
```

Local proxy generator:

```text
ai-core/tradepractice/tools/local_orderflow_proxy_features.py
```

## Minimal refresh scope to request

Recommended first refresh scope:

```text
Exchange: Binance
Timeframe: 4h
Pairs: BTC/USDT, ETH/USDT, SOL/USDT
Timerange: 20220101-
Purpose: local research/current confluence check only
No paper/live launch
No exchange keys
No active config changes
No container operations
```

## Exact approval text Yuji can use

If Yuji wants this, approval should be explicit:

```text
I approve a network data refresh only for Binance BTC/USDT, ETH/USDT, SOL/USDT 4h OHLCV using the existing local Freqtrade download-data tooling, for research/confluence checks only. No paper/live launch, no exchange keys, no active config edits, no container start/stop/restart.
```

## Preflight commands — safe, local-only

Run before any approved refresh:

```bash
cd /home/yuji/Desktop/YujiProject
./ai-core/millionaire/agents/bot-lab/bin/doctor.sh
python3 ai-core/tradepractice/tools/freqtrade_data_report.py --output ai-core/plays/notes/2026-05-22-data-freshness-before-refresh.md
./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --dry-run
```

The dry-run prints the exact Binance-only command and does not download data.

## Candidate refresh command — only after approval

Use the scoped Binance-only wrapper, but **only after** Yuji approves the refresh scope above:

```bash
cd /home/yuji/Desktop/YujiProject
./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --execute
```

Do not use the broader `freqtrade_data_backfill.sh --execute` for this Pivot-only approval because that script also includes a Kraken 1h group.

## Post-refresh commands

After an approved refresh completes:

```bash
cd /home/yuji/Desktop/YujiProject
python3 ai-core/tradepractice/tools/freqtrade_data_report.py --output ai-core/plays/notes/2026-05-22-data-freshness-after-refresh.md
python3 ai-core/tradepractice/tools/local_orderflow_proxy_features.py --help
python3 ai-core/tradepractice/tools/pivot_indicator_confluence_check.py --stale-days 2
```

If the local proxy generator requires a specific command shape, inspect help first and run only the Binance 4h BTC/ETH/SOL local generation path.

## Vega risk notes

- Network download is an external mutable action; approval required.
- Freqtrade `download-data` does not start the trading bot, but it writes local data files.
- No exchange/API keys are needed for public OHLCV download.
- Do not run Docker Compose services as part of refresh.
- Do not touch active champion/challenger/live configs.
- Do not interpret refreshed confluence as trade approval.

## Recommended next move

Ask Yuji whether to approve the minimal Binance 4h data refresh. If approved, run preflight first, then refresh only the approved scope, regenerate local proxy features, and rerun the confluence report.
