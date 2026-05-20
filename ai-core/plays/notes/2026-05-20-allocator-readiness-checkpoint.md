# Allocator readiness checkpoint — 2026-05-20

- Play: `ai-core/plays/2026-05-20-market-state-performance-matrix.md`
- Stage: 5 — Claude/OpenClaw checkpoint
- Status: allocator prototype is now justified, but only as a conservative dry-run/research gate. No live/paper trading approval is implied.

## Best-case upside

The current evidence supports the optimistic thesis that YujiStrategy can become a regime-aware selector rather than a static strategy:

```text
current market state
→ eligible prim/strategy map
→ state-fit evidence
→ weighted score / confidence
→ allow, block, or down-weight entries
→ log outcome back into learning/scoring
```

If this works, the bot stops asking “which single strategy is best?” and starts asking “which edge is best for this market state right now?” That is the path to a much stronger system.

## What has been built

### Data/state layer

- Binance `4h` labels for BTC/USDT, ETH/USDT, SOL/USDT.
- Binance `1h` labels for BTC/USDT, ETH/USDT, SOL/USDT.
- Labels are deterministic and local-data only:
  - `trend_vs_range`
  - `volatility_compression_expansion`
  - `relative_strength_vs_btc_eth`
  - `reclaim_breakdown`
  - `liquidity_sweep_fakeout_proxy`
  - `state_key`

### Performance layer

Consolidated matrix:

```text
ai-core/plays/outputs/market-state-performance/prim-state-performance.csv
```

Coverage:

| Strategy | TF | Aggregate trades | Aggregate profit % | Evidence status |
|---|---:|---:|---:|---|
| `YujiPivotBreakoutStrategy` | 4h | 168 | 83.6255 | Multi-window, stronger allocator candidate |
| `YujiSwarmStrategy` | 1h | 37 | 9.1198 | Single-window, promising but needs more confidence |

## Best state-fit evidence so far

### `YujiPivotBreakoutStrategy` / `structural-pivot-breakout`

Promising boost states:

| Dimension | Label | Trades | Why it matters |
|---|---|---:|---|
| `trend_vs_range` | `trend_up` | 137 | Breakout strategy wants directional structure. |
| `volatility_compression_expansion` | `normal_vol` | 92 | Best observed bucket; avoids already-overextended volatility. |
| `liquidity_sweep_fakeout_proxy` | `upside_breakout` | 39 | Strongest direct state match for breakout logic. |
| `relative_strength_vs_btc_eth` | `inline` / `outperform` | 39 / 39 | Works when not lagging BTC/ETH context. |

Candidate weight-down/filter states:

| Dimension | Label | Why |
|---|---|---|
| `volatility_compression_expansion` | `expansion` | Already-expanded moves underperformed; likely late entries. |
| `volatility_compression_expansion` | `compression` | Breakout may not have triggered yet or gets chopped. |
| `relative_strength_vs_btc_eth` | `underperform` | Weak relative strength damages breakout quality. |
| `liquidity_sweep_fakeout_proxy` | `none` | Surprisingly weak in aggregate; needs careful interpretation, not hard filter yet. |

### `YujiSwarmStrategy` / `ema-pullback-dynamic-support + mtf-momentum-alignment`

Promising boost states:

| Dimension | Label | Trades | Why it matters |
|---|---|---:|---|
| `trend_vs_range` | `trend_up` | 28 | Strong fit with EMA stack / momentum alignment. |
| `volatility_compression_expansion` | `normal_vol` | 21 | Good continuation environment without late expansion. |
| `relative_strength_vs_btc_eth` | `outperform` | 16 | Momentum works better when the asset is leading. |

Candidate weight-down/filter states:

| Dimension | Label | Why |
|---|---|---|
| `trend_vs_range` | `range` | Chops trend-following logic. |
| `volatility_compression_expansion` | `expansion` | Likely late/overextended. |
| `relative_strength_vs_btc_eth` | `underperform` | Momentum continuation thesis is weaker. |

## Allocator readiness verdict

**Verdict: ready for a conservative allocator/gate prototype, not ready for live/paper trading.**

Best next build: a research/dry-run allocator that can read current labels and output decisions like:

```json
{
  "strategy": "YujiPivotBreakoutStrategy",
  "pair": "BTC/USDT",
  "timeframe": "4h",
  "current_state": {
    "trend_vs_range": "trend_up",
    "volatility_compression_expansion": "normal_vol",
    "relative_strength_vs_btc_eth": "outperform",
    "reclaim_breakdown": "none",
    "liquidity_sweep_fakeout_proxy": "upside_breakout"
  },
  "decision": "eligible_boost",
  "reason": "matches historically positive state buckets; research-only",
  "confidence": "medium",
  "promotion_decision": "none_research_only"
}
```

The first version should **not** place trades. It should produce an allocator decision log and optionally gate backtest/dry-run entries after review.

## Philosophy for the next build

Optimistic goal:

> Build a market-state aware trading brain that routes the right primitive to the right regime and suppresses trades when the state is historically hostile.

Do not overfit individual buckets. Start with broad, intuitive, repeated patterns:

- trend-following/breakout strategies prefer `trend_up` and `normal_vol`.
- momentum strategies prefer `trend_up` and `outperform`.
- both dislike `underperform` and late `expansion`.

## Recommended allocator rule v0

Use three layers:

```text
strategy_quality_layer × state_fit_layer × confidence_layer
```

### 1. Strategy quality layer

Source: `data/primitive_scores.csv` / locked `final_score`.

If a strategy/prim has no score row yet, mark:

```text
score_bucket = UNSCORED
mode = TEST
```

Do not promote unsafely. But do allow research/dry-run evidence collection.

### 2. State fit layer

Initial candidate rules:

#### PivotBreakout 4h

Boost when:

- `trend_vs_range = trend_up`
- `volatility_compression_expansion = normal_vol`
- `liquidity_sweep_fakeout_proxy = upside_breakout`
- `relative_strength_vs_btc_eth in {inline, outperform, strong_underperform}` with caution on the last

Weight down when:

- `volatility_compression_expansion in {compression, expansion}`
- `relative_strength_vs_btc_eth = underperform`

#### Swarm 1h

Boost when:

- `trend_vs_range = trend_up`
- `volatility_compression_expansion = normal_vol`
- `relative_strength_vs_btc_eth = outperform`

Weight down when:

- `trend_vs_range = range`
- `volatility_compression_expansion = expansion`
- `relative_strength_vs_btc_eth = underperform`

### 3. Confidence layer

Penalize:

- low-n buckets (`trades < 10`)
- single-window evidence
- approximated Sharpe/drawdown
- unavailable exit diagnostics
- stale data tail

## Gaps before paper/live

To reach the best-case profitable setup, the main remaining gaps are:

1. **Score mapping** — map current implemented strategies to prim rows or create controlled TEST rows so `final_score` can govern them.
2. **Allocator code** — read latest state labels, state-performance matrix, and score CSV; emit allow/block/weight decisions.
3. **Decision log** — every decision must explain state, score, confidence, and reason.
4. **Dry-run/paper checkpoint** — only after the allocator is observable and stable.
5. **Exit diagnostics** — improve MFE/MAE/capture reporting so exit refinement can become first-class.

## Recommended next play

Open a follow-up play: `state-aware-allocator-prototype`.

Suggested stages:

1. Strategy/prim mapping file:
   - map `YujiPivotBreakoutStrategy` → `structural-pivot-breakout`
   - map `YujiSwarmStrategy` → `ema-pullback-dynamic-support` / `mtf-momentum-alignment`
2. Allocator decision tool:
   - reads latest market-state CSV
   - reads `prim-state-performance.csv`
   - reads `data/primitive_scores.csv`
   - emits research-only decision JSON/markdown
3. Backtest/dry-run gate wrapper design:
   - does not trade live
   - records hypothetical allow/block decisions
4. Operator checkpoint:
   - decide whether to integrate into Freqtrade strategy code or keep external for another round.

## Pros of moving to allocator prototype now

- The core concept has crossed from theory into measured evidence.
- The state labels and performance matrix are reusable assets.
- The next prototype can be non-invasive and research-only.
- It will make future paper/live decisions more explainable.

## Current direction

Move from evidence collection to **decision tooling**, while keeping all execution research-only until Yuji approves paper/live terms.

## Recommended next move

Start `state-aware-allocator-prototype` and build the allocator as a reporting/gating brain first — not as a live trader.

## Approval boundary

Do not start paper or live trading without explicit Yuji approval for:

- exact strategy class(es)
- exact config(s)
- dry-run vs live mode
- stake/wallet size
- kill-switch rules
- whether containers may be started/restarted
- where notifications/logs should go
