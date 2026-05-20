# State-aware allocator decisions — research-only

Generated UTC: `2026-05-20T03:31:08+00:00`

This is an offline research gate. It does **not** place trades, approve paper/live trading, change containers, or require network access.

## Inputs

- `mapping_json` → `ai-core/plays/outputs/allocator/strategy_prim_map.json`
- `performance_csv` → `ai-core/plays/outputs/market-state-performance/prim-state-performance.csv`
- `score_csv` → `data/primitive_scores.csv`
- `label_sources`:
  - `4h` → `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`
  - `1h` → `ai-core/plays/outputs/market-state/market-state-binance-1h.csv`


## Recommendation coverage summary

Current/latest Binance 4h and 1h labels produced these research-only recommendations:

- `eligible_boost_research_candidate` / boost: 0 current matches.
- `allow_research_candidate` / allow: 0 current matches.
- `down_weight_research_candidate` / down-weight: 2 current matches.
- `block_research_candidate` / block: 2 current matches.
- `research_only_hold`: 2 current matches, caused by incomplete/unknown current labels.
- `research_only_neutral`: 0 current matches.

No allow/boost recommendation is promoted to paper/live trading. A zero count means the current/latest labels did not satisfy that recommendation type in this run; the decision vocabulary is still present in the JSON legend for downstream use.

## Decisions

### `YujiPivotBreakoutStrategy` / `BTC/USDT` / `4h`

- **Prim/proxy:** `structural-pivot-breakout`
- **Label timestamp:** `2026-04-08 16:00:00+00:00`
- **Allocator decision:** `down_weight_research_candidate`
- **Execution decision:** `research_only_no_trade`
- **Confidence:** `low`
- **Score status:** `UNSCORED/TEST`
- **Reason:** At least one current label matches a candidate filter/weight-down state.
- **Current state:** `trend_vs_range=range`, `volatility_compression_expansion=expansion`, `relative_strength_vs_btc_eth=underperform`, `reclaim_breakdown=none`, `liquidity_sweep_fakeout_proxy=none`
- **Boost matches:** 0
- **Filter/weight-down matches:** 3
- **No-promotion boundary:** `none_research_only`; paper/live approved = `false`; places trades = `false`.
- **Low-n caveats:** low-n caveat: volatility_compression_expansion=expansion; low-n caveat: relative_strength_vs_btc_eth=underperform
- **Caveats:**
  - research_only_no_promotion_boundary
  - no_live_or_paper_trading_approval
  - UNSCORED/TEST score layer; final_score unavailable or not usable
  - low-n caveat: volatility_compression_expansion=expansion
  - exit diagnostics incomplete for volatility_compression_expansion=expansion
  - low-n caveat: relative_strength_vs_btc_eth=underperform
  - exit diagnostics incomplete for relative_strength_vs_btc_eth=underperform
  - exit diagnostics incomplete for liquidity_sweep_fakeout_proxy=none

### `YujiPivotBreakoutStrategy` / `ETH/USDT` / `4h`

- **Prim/proxy:** `structural-pivot-breakout`
- **Label timestamp:** `2026-04-08 16:00:00+00:00`
- **Allocator decision:** `block_research_candidate`
- **Execution decision:** `research_only_no_trade`
- **Confidence:** `low`
- **Score status:** `UNSCORED/TEST`
- **Reason:** Multiple current labels match historically weak/negative filter buckets.
- **Current state:** `trend_vs_range=trend_up`, `volatility_compression_expansion=expansion`, `relative_strength_vs_btc_eth=outperform`, `reclaim_breakdown=none`, `liquidity_sweep_fakeout_proxy=none`
- **Boost matches:** 2
- **Filter/weight-down matches:** 2
- **No-promotion boundary:** `none_research_only`; paper/live approved = `false`; places trades = `false`.
- **Low-n caveats:** low-n caveat: volatility_compression_expansion=expansion
- **Caveats:**
  - research_only_no_promotion_boundary
  - no_live_or_paper_trading_approval
  - UNSCORED/TEST score layer; final_score unavailable or not usable
  - exit diagnostics incomplete for trend_vs_range=trend_up
  - exit diagnostics incomplete for relative_strength_vs_btc_eth=outperform
  - low-n caveat: volatility_compression_expansion=expansion
  - exit diagnostics incomplete for volatility_compression_expansion=expansion
  - exit diagnostics incomplete for liquidity_sweep_fakeout_proxy=none

### `YujiPivotBreakoutStrategy` / `SOL/USDT` / `4h`

- **Prim/proxy:** `structural-pivot-breakout`
- **Label timestamp:** `2026-04-21 04:00:00+00:00`
- **Allocator decision:** `research_only_hold`
- **Execution decision:** `research_only_no_trade`
- **Confidence:** `low`
- **Score status:** `UNSCORED/TEST`
- **Reason:** Current state includes unknown labels; hold as research-only until labels are complete.
- **Current state:** `trend_vs_range=range`, `volatility_compression_expansion=normal_vol`, `relative_strength_vs_btc_eth=unknown`, `reclaim_breakdown=ema50_reclaim`, `liquidity_sweep_fakeout_proxy=none`
- **Boost matches:** 1
- **Filter/weight-down matches:** 1
- **No-promotion boundary:** `none_research_only`; paper/live approved = `false`; places trades = `false`.
- **Caveats:**
  - research_only_no_promotion_boundary
  - no_live_or_paper_trading_approval
  - UNSCORED/TEST score layer; final_score unavailable or not usable
  - current state contains unknown labels
  - exit diagnostics incomplete for volatility_compression_expansion=normal_vol
  - exit diagnostics incomplete for liquidity_sweep_fakeout_proxy=none
  - Research-only mapping; no promotion or execution approval.
  - Score row is missing, so allocator must not use or invent final_score.

### `YujiSwarmStrategy` / `BTC/USDT` / `1h`

- **Prim/proxy:** `ema-pullback-dynamic-support + mtf-momentum-alignment`
- **Label timestamp:** `2026-04-09 10:00:00+00:00`
- **Allocator decision:** `block_research_candidate`
- **Execution decision:** `research_only_no_trade`
- **Confidence:** `low`
- **Score status:** `UNSCORED/TEST`
- **Reason:** Multiple current labels match historically weak/negative filter buckets.
- **Current state:** `trend_vs_range=range`, `volatility_compression_expansion=normal_vol`, `relative_strength_vs_btc_eth=inline`, `reclaim_breakdown=none`, `liquidity_sweep_fakeout_proxy=none`
- **Boost matches:** 1
- **Filter/weight-down matches:** 2
- **No-promotion boundary:** `none_research_only`; paper/live approved = `false`; places trades = `false`.
- **Low-n caveats:** low-n caveat: volatility_compression_expansion=normal_vol; low-n caveat: trend_vs_range=range
- **Caveats:**
  - research_only_no_promotion_boundary
  - no_live_or_paper_trading_approval
  - UNSCORED/TEST score layer; final_score unavailable or not usable
  - single-window evidence; needs more validation
  - low-n caveat: volatility_compression_expansion=normal_vol
  - exit diagnostics incomplete for volatility_compression_expansion=normal_vol
  - low-n caveat: trend_vs_range=range
  - exit diagnostics incomplete for trend_vs_range=range

### `YujiSwarmStrategy` / `ETH/USDT` / `1h`

- **Prim/proxy:** `ema-pullback-dynamic-support + mtf-momentum-alignment`
- **Label timestamp:** `2026-04-09 10:00:00+00:00`
- **Allocator decision:** `down_weight_research_candidate`
- **Execution decision:** `research_only_no_trade`
- **Confidence:** `low`
- **Score status:** `UNSCORED/TEST`
- **Reason:** At least one current label matches a candidate filter/weight-down state.
- **Current state:** `trend_vs_range=trend_up`, `volatility_compression_expansion=normal_vol`, `relative_strength_vs_btc_eth=inline`, `reclaim_breakdown=none`, `liquidity_sweep_fakeout_proxy=none`
- **Boost matches:** 2
- **Filter/weight-down matches:** 1
- **No-promotion boundary:** `none_research_only`; paper/live approved = `false`; places trades = `false`.
- **Low-n caveats:** low-n caveat: volatility_compression_expansion=normal_vol
- **Caveats:**
  - research_only_no_promotion_boundary
  - no_live_or_paper_trading_approval
  - UNSCORED/TEST score layer; final_score unavailable or not usable
  - single-window evidence; needs more validation
  - exit diagnostics incomplete for trend_vs_range=trend_up
  - low-n caveat: volatility_compression_expansion=normal_vol
  - exit diagnostics incomplete for volatility_compression_expansion=normal_vol
  - exit diagnostics incomplete for liquidity_sweep_fakeout_proxy=none

### `YujiSwarmStrategy` / `SOL/USDT` / `1h`

- **Prim/proxy:** `ema-pullback-dynamic-support + mtf-momentum-alignment`
- **Label timestamp:** `2026-04-21 10:00:00+00:00`
- **Allocator decision:** `research_only_hold`
- **Execution decision:** `research_only_no_trade`
- **Confidence:** `low`
- **Score status:** `UNSCORED/TEST`
- **Reason:** Current state includes unknown labels; hold as research-only until labels are complete.
- **Current state:** `trend_vs_range=trend_up`, `volatility_compression_expansion=compression`, `relative_strength_vs_btc_eth=unknown`, `reclaim_breakdown=none`, `liquidity_sweep_fakeout_proxy=none`
- **Boost matches:** 1
- **Filter/weight-down matches:** 1
- **No-promotion boundary:** `none_research_only`; paper/live approved = `false`; places trades = `false`.
- **Low-n caveats:** low-n caveat: trend_vs_range=trend_up; low-n caveat: liquidity_sweep_fakeout_proxy=none
- **Caveats:**
  - research_only_no_promotion_boundary
  - no_live_or_paper_trading_approval
  - UNSCORED/TEST score layer; final_score unavailable or not usable
  - single-window evidence; needs more validation
  - current state contains unknown labels
  - low-n caveat: trend_vs_range=trend_up
  - exit diagnostics incomplete for trend_vs_range=trend_up
  - low-n caveat: liquidity_sweep_fakeout_proxy=none
