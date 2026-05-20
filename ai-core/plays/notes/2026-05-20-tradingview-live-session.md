# TradingView live-practice session — 2026-05-20

First end-to-end run of the AI-driven loop: TradingView Desktop → MCP read → state input → allocator merge → practice log → combined report. Research-only, no trades.

## What ran

1. **TradingView Desktop launched on Linux with CDP on `127.0.0.1:9222`** using the recipe in `2026-05-20-tradingview-launch-fix.md` (chmod 4755 on `chrome-sandbox`, apparmor profile loaded, env without `ELECTRON_RUN_AS_NODE`).
2. **Chart switched to `BINANCE:BTCUSDT` 4h** via `mcp__tradingview__chart_set_symbol` + `chart_set_timeframe 240`.
3. **Indicator stack** via `chart_manage_indicator add`:
   - `Volume` ✓ (already on the chart)
   - `Relative Strength Index` ✓ (already on the chart)
   - `VWAP` ✓ (added)
   - **Blocked at 3 indicators** by the TradingView free-plan modal (limit = 2 user-added studies). Subsequent adds (`MACD`, `Bollinger Bands`, `OBV`, `Chaikin Money Flow`, `Average Directional Index`, `Average True Range`, `Moving Average`) all returned `success: false` until the modal was dismissed, and the limit still capped us at the current set. See "Free-plan limitation" below.
4. **Modal dismissed** with `ui_keyboard Escape`.
5. **Live values read** via `data_get_study_values`:
   - Price 76,899.52 (last close on the open 4h bar)
   - VWAP (session, hlc3) = 76,745.00 — price ≈ +0.20% above VWAP
   - RSI(14) = 41.19, RSI-MA = 36.58 (RSI above its MA → short-term turning up but still <50)
   - Volume on the open bar = 441 BTC vs 120-bar avg 2,341 (early in the bar)
6. **OHLCV context** via `data_get_ohlcv` (120 4h bars): range 75,876 – 82,850, last close 76,899.52, change +0.97% over the window, last 5 4h bars `76,521 → 76,819 → 76,834 → 76,724 → 76,900` (mild bounce after a downleg).
7. **State input written** to `ai-core/plays/outputs/tradingview-practice/tradingview_state_input.live-2026-05-20T0400Z.json`.
8. **Logger run with `--allocator-merge`**: appended event to the JSONL log, refreshed the markdown summary.
9. **Allocator decision (research-only):**
   - `strategy_candidate`: `YujiPivotBreakoutStrategy`
   - `prim_proxy`: `structural-pivot-breakout`
   - `allocator_decision`: **`down_weight_research_candidate`**
   - `confidence`: `low_medium`
   - `would_allow_research_gate`: **false**
   - `reason`: "At least one current label matches a candidate filter/weight-down state."
   - State match: 2 boosts (`volatility_compression_expansion=normal_vol`, `relative_strength_vs_btc_eth=inline`) and 1 filter (`liquidity_sweep_fakeout_proxy=none` — historically a weak aggregate bucket for the pivot-breakout prim).
10. **`no_promotion_boundary`** stamped on the event: `places_trades=false`, `changes_containers=false`, `network_required=false`, `paper_or_live_trading_approved=false`, `promotion_decision=none_research_only`.

## Why the decision is sensible

The live chart shows BTCUSDT in a range with a recent down-leg, current bar bouncing modestly above VWAP, RSI weak but turning. The pivot-breakout prim wants a directional break (`trend_up` + `upside_breakout`), not a `range` + `none`-sweep state. The allocator's `down_weight_research_candidate` matches that read — and would have suppressed a hypothetical entry. That's exactly the brain we want: the state-aware allocator pushes back when the regime is hostile to the prim.

## Free-plan limitation

TradingView's free plan caps user-added indicators at 2 (Volume is "always-on" and doesn't count). For our 5-dimension state schema this means:

| Dimension | Read available on free plan? |
|---|---|
| `trend_vs_range` | partial — via VWAP slope + price location + RSI |
| `volatility_compression_expansion` | weak — need BB / ATR (blocked) |
| `relative_strength_vs_btc_eth` | n/a for BTC itself; for ETH/SOL would need a compare overlay |
| `reclaim_breakdown` | ok — VWAP cross is a useful proxy |
| `liquidity_sweep_fakeout_proxy` | partial — Volume spike + close direction |

To get the full order-flow stack (OBV, CMF, MFI, BB, ADX, Anchored VWAP, Volume Profile Visible Range), an upgrade to Plus/Premium would be required. The playbook in `2026-05-20-tradingview-order-flow-playbook.md` documents which indicators to add at that point.

## Artifacts produced

- `ai-core/plays/outputs/tradingview-practice/tradingview_state_input.live-2026-05-20T0400Z.json`
- `ai-core/plays/outputs/tradingview-practice/practice-log.jsonl` (3 events now: original example, first allocator-merge demo, this live read)
- `ai-core/plays/notes/2026-05-20-tradingview-live-practice.md` (auto-refreshed summary)
- TradingView screenshots in `/home/yuji/tradingview-mcp-jackson/screenshots/`

## Safety boundary (reaffirmed)

- No live trades. No paper trades. No exchange or wallet keys touched.
- No Freqtrade containers started or reconfigured.
- No browser automation outside the desktop TradingView app the user explicitly approved.
- All allocator output carries `promotion_decision=none_research_only` and `paper_or_live_trading_approved=false`.

## Next moves the operator can pick from

- **Repeat the live read on a higher timeframe or different pair** (ETH/USDT 1h to exercise `YujiSwarmStrategy`).
- **Annotate the chart with the allocator's filter reason** (`liquidity_sweep_fakeout_proxy=none`) using `draw_shape` so the human-read matches the AI read.
- **Upgrade plan** to unlock the rest of the order-flow stack and re-run with the full playbook (`Anchored VWAP`, `Volume Profile Visible Range`, `OBV`, `CMF`, `MFI`, `BB`, `ADX`).
- **Stage 4** — write the paper/live approval checkpoint (still pending and still requires explicit Yuji sign-off on strategy class, config, dry-run/live mode, stake, kill-switches, container behaviour, notifications).
