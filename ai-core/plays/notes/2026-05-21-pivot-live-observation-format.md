# PivotBreakout TradingView/live observation format — Stage 4

- Play: `ai-core/plays/2026-05-21-pivot-breakout-quality-tier-observation.md`
- Stage: 4 — TradingView/live observation format
- Template JSON: `ai-core/plays/outputs/observation/pivot-live-observation-template.json`
- Scope: BTC/USDT, ETH/USDT, SOL/USDT on 4h
- Boundary: **research-only**, **non-blocking**, **no paper/live launch**.

## Safety and approval boundary

This format is for manual TradingView/current-chart observation logging only. It does not place trades, start paper trading, start live trading, use exchange/API keys, change active bot configs, start/restart containers, run network backfills, change position sizing, or authorize automated filtering/blocking.

Paper/live remains explicitly unapproved. Launch would require Yuji approval for exact strategy, config, stake/wallet, kill-switches, logging, notifications, and rollback.

## How to use the template

1. Open the BTC/ETH/SOL 4h TradingView chart manually.
2. If a PivotBreakout-style signal is observed, fill one `blank_manual_log_entry` from the JSON template.
3. Copy the current/manual market-state labels into the state fields.
4. Copy or manually estimate the local proxy confirmation/danger fields if available; otherwise mark the proxy join/context as missing and tier as `C` unless state block/danger implies `D`.
5. Assign the quality tier using the Stage 1 contract.
6. Save the entry as observation data only. Do not place, size, block, paper, or live trade from this label.

## Exact fields to log

```text
observed_at_utc
operator
pair
timeframe
tradingview_url_or_chart_id
candle_open_time_utc
candle_close_time_utc
pivot_breakout_signal_present
signal_source
breakout_level
current_price
candle_closed
trend_vs_range
volatility_compression_expansion
relative_strength_vs_btc_eth
reclaim_breakdown
liquidity_sweep_fakeout_proxy
allocator_decision
would_have_allowed
would_have_blocked
would_have_down_weighted
would_have_boosted
local_proxy_confirmation_count
local_proxy_filter_count
local_proxy_reason_codes
local_proxy_filter_codes
local_proxy_confirmed
local_proxy_filtered
local_proxy_conflicted
quality_tier
quality_tier_reason_codes
manual_notes
research_only
paper_or_live_approved
```

Required safety fields must stay:

```text
research_only = true
paper_or_live_approved = false
```

## Quality-tier mapping for manual observations

| Tier | Manual mapping |
|---|---|
| A+ | allocator eligible/boost + local proxy confirmed + no local proxy danger |
| A | allocator boost with proxy neutral OR allocator allow with proxy confirmation; no danger |
| B | allocator allow with proxy neutral OR down-weight state rescued by proxy confirmation; no danger |
| C | down-weight neutral, unknown/hold, missing join, or mixed/conflicted evidence; no danger/block |
| D | state block or local proxy danger; observation only, not an automated block instruction |

Tie-breaker order stays: `D → C → A+ → A → B → C fallback`.

## Current local context snapshot

This is the latest context available in local artifacts, not live exchange/TradingView data. Treat it as a stale-safe template seed until manually refreshed.

| Pair | State timestamp | Proxy timestamp | Allocator decision | Proxy confirms / danger | Template tier if Pivot signal now | Notes |
|---|---|---|---|---:|---|---|
| BTC/USDT | 2026-04-08 16:00:00+00:00 | 2026-04-08T16:00:00Z | `down_weight_research_candidate` | 1 / 0 | B | score=UNSCORED, no paper/live |
| ETH/USDT | 2026-04-08 16:00:00+00:00 | 2026-04-08T16:00:00Z | `block_research_candidate` | 1 / 0 | D | score=UNSCORED, no paper/live |
| SOL/USDT | 2026-04-21 04:00:00+00:00 | 2026-04-21T04:00:00Z | `research_only_hold` | 0 / 0 | C | score=UNSCORED, no paper/live |

### Current local state labels

**BTC/USDT**

```json
{
  "trend_vs_range": "range",
  "volatility_compression_expansion": "expansion",
  "relative_strength_vs_btc_eth": "underperform",
  "reclaim_breakdown": "none",
  "liquidity_sweep_fakeout_proxy": "none",
  "state_key": "range|expansion|underperform|none|none"
}
```

**ETH/USDT**

```json
{
  "trend_vs_range": "trend_up",
  "volatility_compression_expansion": "expansion",
  "relative_strength_vs_btc_eth": "outperform",
  "reclaim_breakdown": "none",
  "liquidity_sweep_fakeout_proxy": "none",
  "state_key": "trend_up|expansion|outperform|none|none"
}
```

**SOL/USDT**

```json
{
  "trend_vs_range": "range",
  "volatility_compression_expansion": "normal_vol",
  "relative_strength_vs_btc_eth": "unknown",
  "reclaim_breakdown": "ema50_reclaim",
  "liquidity_sweep_fakeout_proxy": "none",
  "state_key": "range|normal_vol|unknown|ema50_reclaim|none"
}
```

## Proxy fields to log honestly

Use `local proxy confirmation/danger`, not `true orderflow`. These fields are derived from local OHLCV features and may be stale:

- `local_proxy_confirmation_count`
- `local_proxy_filter_count`
- `local_proxy_reason_codes`
- `local_proxy_filter_codes`
- `local_proxy_confirmed`
- `local_proxy_filtered`
- `local_proxy_conflicted`

Known confirmation code examples:

- `profile_acceptance`
- `bullish_volume_impulse_clv`
- `above_value_area_nonbearish_close`

Known danger/filter code examples:

- `absorption_resistance_proxy`
- `bearish_profile_rejection`
- `risk_off_late_volume_climax`
- `bearish_volume_impulse_clv`

## Manual examples

| Scenario | Tier | Why |
|---|---|---|
| Pivot signal + allocator boost + local proxy confirmation + no danger | A+ | Strongest observation bucket. Still not a trade approval. |
| Pivot signal + allocator boost + proxy neutral + no danger | A | Strong state, neutral proxy. |
| Pivot signal + allocator down-weight + proxy confirmation + no danger | B | Weak state partially rescued by proxy confirmation. |
| Pivot signal + allocator hold/unknown or missing proxy context | C | Caution/manual review bucket. |
| Pivot signal + allocator block or any local proxy danger | D | Weakest observation bucket; not an automated block command. |

## Final-score boundary

This format does not recompute, replace, or blend into `final_score`. The locked TradePractice weighted score remains the promotion/ranking authority. Quality tiers are categorical observation labels only.

## Caveats

- Latest context is from local artifacts only and may be stale versus real TradingView charts.
- Local proxy features are OHLCV-derived approximations, not true orderflow.
- Quality tier labels do not recompute or replace final_score.
- A+ or A does not approve paper/live trading; D does not authorize automated blocking.

## Acceptance mapping

- Shows how current TradingView/manual observations map into quality tiers: yes.
- No trade/paper launch: yes.
- Includes exact fields to log: yes.
- Includes approval boundary: yes.
