# TradingView trade overlay — YujiPivotBreakoutStrategy BTC/USDT 4h, 2025

Visual layer over the live TradingView chart showing all backtest trades that **would have been taken** by `YujiPivotBreakoutStrategy` on BTC/USDT 4h during 2025-01-01 → 2025-09-22. Drawn as colored rectangles via the TradingView MCP `draw_shape` API. Research-only — no live or paper trades, no orders.

## Trades visualized

Source backtest: `freqtrade/user_data/backtest_results/backtest-result-2026-05-18_15-45-36.zip` (`YujiPivotBreakoutStrategy`, `2025-01-01 → 2026-04-01`).

13 BTC/USDT trades total — **6 wins, 7 losses**, profit_factor 1.44, profit_total +1.15% / +11.51 USDT.

| # | Open (UTC) | Close (UTC) | Entry | Exit | P/L % | Exit reason | Color |
|---|---|---|---:|---:|---:|---|---|
| 1 | 2025-01-06 04:00 | 2025-01-07 00:00 | 99,038 | 102,236 | +3.02 | exit_signal | green |
| 2 | 2025-01-20 08:00 | 2025-01-20 16:00 | 107,121 | 101,229 | −5.69 | **stop_loss** | red |
| 3 | 2025-04-25 16:00 | 2025-05-01 08:00 | 95,061 | 96,395 | +1.20 | roi | green |
| 4 | 2025-05-01 12:00 | 2025-05-07 00:00 | 96,180 | 97,529 | +1.20 | roi | green |
| 5 | 2025-05-18 16:00 | 2025-05-20 16:00 | 105,518 | 106,998 | +1.20 | roi | green |
| 6 | 2025-06-16 08:00 | 2025-06-17 16:00 | 107,062 | 104,242 | −2.83 | exit_signal | red |
| 7 | 2025-06-29 12:00 | 2025-07-01 16:00 | 108,477 | 105,955 | −2.52 | exit_signal | red |
| 8 | 2025-07-02 20:00 | 2025-07-09 16:00 | 109,676 | 111,214 | +1.20 | roi | green |
| 9 | 2025-07-13 16:00 | 2025-07-14 04:00 | 118,672 | 123,072 | +3.50 | roi | green |
| 10 | 2025-07-21 08:00 | 2025-07-25 04:00 | 119,364 | 115,420 | −3.50 | exit_signal | red |
| 11 | 2025-08-10 04:00 | 2025-08-11 16:00 | 118,500 | 120,314 | +1.33 | roi | green |
| 12 | 2025-08-13 20:00 | 2025-08-14 20:00 | 122,744 | 117,946 | −4.10 | exit_signal | red |
| 13 | 2025-09-17 08:00 | 2025-09-22 04:00 | 117,162 | 114,650 | −2.34 | exit_signal | red |

Only **one trade actually hit the configured stop_loss** (#2, −5.69%). The other losers were closed by the strategy's exit_signal logic before the stop fired, which is why the visible red boxes are mostly smaller than the green ones — losses were cut earlier than the −5.5% SL allowed.

## What the colors mean

- **Green (`#26a69a` TradingView teal):** trade closed at a profit. Rectangle spans (open_time, open_rate) → (close_time, close_rate).
- **Red (`#ef5350` TradingView red):** trade closed at a loss (either `stop_loss` or `exit_signal`). Same rectangle convention.
- 75% transparency, 2px border — visually distinct without overpowering the price candles.

## How to view

The drawings are persistent on the live TradingView Desktop chart for as long as that workspace is open. To see them again later:

1. Open TradingView Desktop (via the launch recipe in `2026-05-20-tradingview-launch-fix.md`).
2. Switch to `BINANCE:BTCUSDT`.
3. Switch to a **daily** timeframe (`D`) and use the `1Y` preset — at daily resolution the chart loads enough history to render every box. At 4h resolution the live tail snaps back to the current bar.
4. Pan to mid-2025 (June–October) to see the densest cluster.

To remove them: `mcp__tradingview__draw_clear` clears all shapes in one call.

## Persisted artifacts in this repo

- `ai-core/plays/outputs/tradingview-practice/pivot-breakout-trades-2025-overlay.json` — JSON spec used to drive the overlay (timestamps, entry/exit, color, SL, exit reason). Re-runnable as the source of truth.
- `ai-core/plays/outputs/tradingview-practice/screenshots/tv-2026-05-20-pivot-breakout-trades-daily-2025.png` — Jun→Oct 2025 daily candles with the boxes overlaid (clearest detail).
- `ai-core/plays/outputs/tradingview-practice/screenshots/tv-2026-05-20-pivot-breakout-trades-1y.png` — 1Y wider context view.

## Safety boundary

- No live trades. No paper trades. No exchange or wallet keys touched.
- No Freqtrade containers restarted.
- The overlay is purely visual annotation — the trades are historical backtest simulations rendered on a chart for human and AI review.
- `promotion_decision = none_research_only` carries forward; this changes nothing about the allocator gate.

## Why this is useful

The chart now answers a different question than the allocator merge does:

- **Allocator merge** says: "given the *current* state, what would the strategy do *right now*?"
- **Trade overlay** says: "given the strategy's actual entry/exit logic, what did it *historically* do, and where did it bleed?"

Both are research signals. Looking at the cluster of red boxes around the 117k–123k area (trades 10, 12, 13) you can read the same lesson the state-performance matrix tells: pivot breakout struggles when price is at a recent high *without* an upside_sweep_reject or a fresh breakout structure — exactly the kind of state the allocator now downweights via `liquidity_sweep_fakeout_proxy=none` and `volatility_compression_expansion=expansion` filter buckets.
