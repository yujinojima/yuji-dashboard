# TradingView Live-Practice — Stages 1–2 (research-only)

- Play: `ai-core/plays/2026-05-20-tradingview-live-practice.md`
- Stages covered: 1 (input schema + manual practice log) and 2 (allocator-merge wiring)
- Mode: `research_only_no_trade` (offline; no exchange, network, container, or browser actions)
- Log: `ai-core/plays/outputs/tradingview-practice/practice-log.jsonl`
- Event count: 3 (allocator-merged: 2)

## Safety boundary

- No live trades.
- No paper trades without explicit Yuji approval (strategy class, config, dry-run/live mode, stake, kill-switch, container behaviour, notification routing).
- No exchange or wallet keys, no `.env` values, no API calls.
- No Freqtrade container restarts.
- No browser automation.
- Allocator-merge mode runs the offline `state_aware_allocator.py` as a subprocess against a synthetic single-row label CSV; no network, no live data fetch.

## Modes

- **Manual** (default): event is logged with `allocator.*` placeholders so allocator merge can happen later.
- **Allocator-merge** (`--allocator-merge`): the logger synthesizes a one-row label CSV from the TradingView input, invokes `state_aware_allocator.py` offline, and merges the matching `strategy_class + pair + timeframe` decision into the event. Optional `--strategy-class` narrows the merge.

## Allocator-decision fields

Each event carries an `allocator` block (placeholders in manual mode, populated in merge mode) and, in merge mode, an `allocator_merge` audit block:

- `strategy_candidate`
- `prim_proxy`
- `allocator_decision`
- `reason`
- `confidence`
- `no_trade_boundary`
- `execution_decision` (merge mode)
- `would_allow_research_gate` (merge mode)
- `state_match` / `caveats` / `low_n_caveats` (merge mode)

## Recent practice events

| Logged at (UTC) | TS | Symbol | Pair | TF | Trend | Vol | RS | Reclaim | Sweep | Decision | Mode |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-05-20T03:27:03Z | 2026-05-20T00:00:00Z | BINANCE:BTCUSDT | BTC/USDT | 4h | trend_up | normal_vol | outperform | none | upside_breakout | pending_merge | research_only_no_trade |
| 2026-05-20T04:03:58Z | 2026-05-20T00:00:00Z | BINANCE:BTCUSDT | BTC/USDT | 4h | trend_up | normal_vol | outperform | none | upside_breakout | eligible_boost_research_candidate | research_only_no_trade |
| 2026-05-20T05:09:11Z | 2026-05-20T04:00:00Z | BINANCE:BTCUSDT | BTC/USDT | 4h | range | normal_vol | inline | none | none | down_weight_research_candidate | research_only_no_trade |
