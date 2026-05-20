# TradingView Live-Practice — Stage 1 (research-only)

- Play: `ai-core/plays/2026-05-20-tradingview-live-practice.md`
- Stage: 1 — input schema + practice logger
- Mode: `research_only_no_trade` (offline; no exchange, network, container, or browser actions)
- Log: `ai-core/plays/outputs/tradingview-practice/practice-log.jsonl`
- Event count: 1

## Safety boundary

- No live trades.
- No paper trades without explicit Yuji approval (strategy class, config, dry-run/live mode, stake, kill-switch, container behaviour, notification routing).
- No exchange or wallet keys, no `.env` values, no API calls.
- No Freqtrade container restarts.
- No browser automation.

## Allocator-decision placeholders

Each event carries placeholders so a later stage can merge state-aware allocator output without changing the schema:

- `strategy_candidate`
- `prim_proxy`
- `allocator_decision`
- `reason`
- `confidence`
- `no_trade_boundary`

## Recent practice events

| Logged at (UTC) | TS | Symbol | Pair | TF | Trend | Vol | RS | Reclaim | Sweep | Decision | Mode |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 2026-05-20T03:27:03Z | 2026-05-20T00:00:00Z | BINANCE:BTCUSDT | BTC/USDT | 4h | trend_up | normal_vol | outperform | none | upside_breakout | pending_merge | research_only_no_trade |
