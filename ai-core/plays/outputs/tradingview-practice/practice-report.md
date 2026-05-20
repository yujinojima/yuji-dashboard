# TradingView practice ↔ allocator combined report

- Play: `ai-core/plays/2026-05-20-tradingview-live-practice.md`
- Stage: 3 — combined practice ↔ allocator report
- Schema: `tradingview_practice_report.v1`
- Generated (UTC): `2026-05-20T05:11:17+00:00`
- Mode: `research_only_no_trade`
- Events: 3 (pre-existing merges: 2, enriched this run: 0)

## Safety boundary

- No live trades. No paper trades. No exchange or wallet keys.
- No Freqtrade container restarts. No browser automation. No network calls.
- Allocator joins are produced by the offline `state_aware_allocator.py` subprocess against a synthetic single-row label CSV.

## Event ↔ decision rows

| Logged at | TS | Pair | TF | Trend | Vol | RS | Reclaim | Sweep | Strategy | Decision | Conf | Boost / Filter | Source |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-05-20T03:27:03Z | 2026-05-20T00:00:00Z | BTC/USDT | 4h | trend_up | normal_vol | outperform | none | upside_breakout |  | pending_merge |  | - / - | manual_placeholder |
| 2026-05-20T04:03:58Z | 2026-05-20T00:00:00Z | BTC/USDT | 4h | trend_up | normal_vol | outperform | none | upside_breakout | YujiPivotBreakoutStrategy | eligible_boost_research_candidate | low_medium | 4 / 0 | allocator_merge |
| 2026-05-20T05:09:11Z | 2026-05-20T04:00:00Z | BTC/USDT | 4h | range | normal_vol | inline | none | none | YujiPivotBreakoutStrategy | down_weight_research_candidate | low_medium | 2 / 1 | allocator_merge |

## No-trade boundary reminder

Every row remains research-only. Paper or live trading is **not** approved and requires explicit Yuji sign-off on strategy class, config, dry-run/live mode, stake/wallet size, kill-switch rules, container behaviour, and notification routing.

## Decision reasons

- `2026-05-20T04:03:58Z` BTC/USDT 4h YujiPivotBreakoutStrategy → **eligible_boost_research_candidate** — Current state matches multiple candidate booster buckets. Score layer remains UNSCORED/TEST, so this is not a promotion.
- `2026-05-20T05:09:11Z` BTC/USDT 4h YujiPivotBreakoutStrategy → **down_weight_research_candidate** — At least one current label matches a candidate filter/weight-down state.

## Caveats (deduplicated across events)

- research_only_no_promotion_boundary
- no_live_or_paper_trading_approval
- UNSCORED/TEST score layer; final_score unavailable or not usable
- exit diagnostics incomplete for trend_vs_range=trend_up
- exit diagnostics incomplete for volatility_compression_expansion=normal_vol
- exit diagnostics incomplete for liquidity_sweep_fakeout_proxy=upside_breakout
- exit diagnostics incomplete for relative_strength_vs_btc_eth=outperform
- Research-only mapping; no promotion or execution approval.
- Score row is missing, so allocator must not use or invent final_score.
- State buckets are candidates, not hard rules; low-n rows and per-window diagnostics should be confidence-penalized.
- Exit-path diagnostics remain incomplete and MFE/MAE fields are approximate in grouped artifacts.
- exit diagnostics incomplete for relative_strength_vs_btc_eth=inline
- exit diagnostics incomplete for liquidity_sweep_fakeout_proxy=none
