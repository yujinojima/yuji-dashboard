# PivotBreakout quality-tier contract — Stage 1

- Play: `ai-core/plays/2026-05-21-pivot-breakout-quality-tier-observation.md`
- Stage: 1 — Define quality-tier contract
- Scope: `YujiPivotBreakoutStrategy` / `4h` / Binance `BTC/USDT`, `ETH/USDT`, `SOL/USDT`
- Status: contract defined; implementation/reporting deferred to later stages

## Safety boundary

This contract is **research-only** and **non-blocking**.

It must not:

- place trades
- start paper trading
- start live trading
- swap active bot configs
- start/restart live containers
- use exchange/API keys
- backfill/download network data
- replace `data/primitive_scores.csv`
- invent or mutate the locked `final_score` formula

The tier is an observation label only. A `D` tier is still a historical/observed signal label, not an automated block instruction. An `A+` or `A` tier is still not paper/live approval.

## Inputs

The tier assigner should use one row per PivotBreakout trade after joining:

1. State allocator replay fields from:
   - `ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv`
2. Local OHLCV-derived proxy fields from:
   - `ai-core/plays/outputs/orderflow/pivot-breakout-orderflow-proxy-replay.csv`

Required row fields:

| Field | Meaning |
|---|---|
| `allocator_replay_decision` | State allocator decision for the entry candle. |
| `would_have_allowed` | Boolean/string flag from allocator replay. |
| `would_have_blocked` | Boolean/string flag from allocator replay. |
| `would_have_down_weighted` | Boolean/string flag from allocator replay. |
| `would_have_boosted` | Boolean/string flag from allocator replay. |
| `orderflow_proxy_confirmed` | Boolean/string local proxy confirmation flag. |
| `orderflow_proxy_filtered` | Boolean/string local proxy danger/filter flag. |
| `orderflow_proxy_conflicted` | Boolean/string local proxy conflict flag if present. |
| `orderflow_confirmation_count` | Number of confirming local proxy reason codes. |
| `orderflow_filter_count` | Number of danger/filter local proxy reason codes. |
| `orderflow_proxy_reason_codes` | Semicolon-delimited confirmation codes. |
| `orderflow_proxy_filter_codes` | Semicolon-delimited danger/filter codes. |
| `orderflow_proxy_join_ok` | Whether the local proxy row joined cleanly. |
| `final_score` / `score_status` / `score_bucket` | Read-only scoring context; never recomputed here. |

Boolean parsing must be deterministic and case-insensitive:

```text
true values  = true, 1, yes, y
false values = false, 0, no, n, empty
```

Unknown non-empty boolean values should fail closed to `False` for tier formulas and add a caveat reason code `field_parse_unknown:<field>`.

## Derived primitives

For each trade row derive:

```text
state_decision = allocator_replay_decision
state_boost    = would_have_boosted == true OR state_decision == eligible_boost_research_candidate
state_allow    = would_have_allowed == true OR state_decision == allow_research_candidate OR state_boost
state_down     = would_have_down_weighted == true OR state_decision == down_weight_research_candidate
state_block    = would_have_blocked == true OR state_decision == block_research_candidate

proxy_confirm_count = int(orderflow_confirmation_count or 0)
proxy_filter_count  = int(orderflow_filter_count or 0)
proxy_confirmed     = orderflow_proxy_confirmed == true OR proxy_confirm_count > 0
proxy_danger        = orderflow_proxy_filtered == true OR proxy_filter_count > 0
proxy_conflicted    = orderflow_proxy_conflicted == true OR (proxy_confirmed AND proxy_danger)
proxy_neutral       = NOT proxy_confirmed AND NOT proxy_danger
join_missing        = orderflow_proxy_join_ok is present AND orderflow_proxy_join_ok != true
```

State precedence for impossible/mixed rows:

```text
state_block > state_down > state_boost > state_allow > unknown
```

Proxy precedence:

```text
proxy_danger > proxy_conflicted > proxy_confirmed > proxy_neutral > unknown
```

This intentionally makes danger stronger than confirmation. The hard-gate experiment showed danger may reduce drawdown, while hard blocking also rejected too many winners. Therefore danger should downgrade the observation tier, not suppress entries.

## Tier formula

Assign exactly one quality tier per trade.

### A+

```text
IF state_boost
AND proxy_confirmed
AND NOT proxy_danger
AND NOT proxy_conflicted
AND NOT join_missing
THEN A+
```

Interpretation: best research-observation bucket — allocator boost plus local proxy confirmation and no local proxy danger.

### A

```text
IF (
     (state_boost AND proxy_neutral)
  OR (state_allow AND proxy_confirmed AND NOT state_boost)
)
AND NOT proxy_danger
AND NOT proxy_conflicted
AND NOT join_missing
THEN A
```

Interpretation: strong but not top bucket — either allocator boost without proxy confirmation, or allocator allow with proxy confirmation.

### B

```text
IF (
     (state_allow AND proxy_neutral AND NOT state_boost)
  OR (state_down AND proxy_confirmed)
)
AND NOT proxy_danger
AND NOT proxy_conflicted
AND NOT join_missing
THEN B
```

Interpretation: normal observation bucket — acceptable state with neutral proxy, or down-weighted state partially rescued by confirmation.

### C

```text
IF (
     (state_down AND proxy_neutral)
  OR (state_allow AND proxy_conflicted)
  OR (state_boost AND proxy_conflicted)
  OR join_missing
  OR state_decision is unknown/unrecognized
)
AND NOT state_block
AND NOT proxy_danger
THEN C
```

Interpretation: caution bucket — mixed/weak evidence, incomplete local proxy join, or state uncertainty. These are not rejected; they are tagged for review.

### D

```text
IF state_block
OR proxy_danger
THEN D
```

Interpretation: weakest observation bucket — state block candidate or local proxy danger/filter present. This is still research-only. Do not convert this label into a trade block without a later approved play and stronger forward evidence.

## Tie-breakers

Apply tiers in this exact order:

```text
D → C → A+ → A → B → C fallback
```

Rationale:

1. `D` first preserves danger/block visibility.
2. `C` before high tiers catches missing joins, conflicts, and unknown state fields.
3. `A+`, `A`, and `B` then separate positive-quality rows.
4. Any otherwise unmatched row becomes `C` with `tier_fallback_unmatched`.

Examples of deterministic tie-breaks:

- `state_boost + proxy_confirmed + proxy_danger` = `D`, not `A+`.
- `state_allow + proxy_confirmed + proxy_conflicted` = `C`, not `A`.
- `state_down + proxy_confirmed + no danger` = `B`, not `C`.
- `state_block + proxy_confirmed` = `D`, not `B`.
- Missing/failed local proxy join with no state block/danger = `C`.

## Reason codes

Each assigned row should emit semicolon-delimited reason codes in deterministic order.

### Base tier reason code

Exactly one:

| Tier | Base reason code |
|---|---|
| A+ | `tier_a_plus_state_boost_proxy_confirmed_no_danger` |
| A | `tier_a_state_positive_proxy_ok` |
| B | `tier_b_normal_or_rescued_by_proxy_confirmation` |
| C | `tier_c_mixed_incomplete_or_uncertain` |
| D | `tier_d_state_block_or_proxy_danger` |

### State reason codes

Append all that apply in this order:

```text
state_block
state_down_weight
state_boost
state_allow
state_unknown
```

Use `state_decision:<allocator_replay_decision>` after the state class code.

### Proxy reason codes

Append all that apply in this order:

```text
proxy_danger
proxy_conflicted
proxy_confirmed
proxy_neutral
proxy_join_missing
```

Then append source codes:

```text
proxy_confirm_codes:<orderflow_proxy_reason_codes>
proxy_filter_codes:<orderflow_proxy_filter_codes>
```

Omit empty source-code suffixes.

### Caveat reason codes

Append after state/proxy codes:

```text
research_only
non_blocking_observation
local_proxy_not_true_orderflow
final_score_not_recomputed
no_paper_live_approval
```

Additional conditional caveats:

```text
score_status:<score_status>          # e.g. score_status:UNSCORED
score_bucket:<score_bucket>          # if present
final_score_present_read_only        # if final_score is non-empty
final_score_missing                  # if final_score is empty
field_parse_unknown:<field>          # if boolean parsing found unexpected text
join_missing                         # if local proxy join failed/missing
```

## Final-score boundary

This contract **does not define a new promotion score**.

The locked TradePractice ranking formula remains the only `final_score` formula:

```text
final_score =  0.55 * profit_n
             + 0.15 * ddq_n
             + 0.10 * sharpe_n
             + 0.10 * profit_factor_n
             + 0.10 * trades_per_month_n
```

Tier labels are categorical observations derived from market state and local proxy fields only. They must not be blended into `final_score`, and `final_score` must not be recomputed by the tier tool.

If a row has `score_status=UNSCORED` or blank `final_score`, the tier can still be assigned because the tier is not a promotion/ranking metric. The output must include `final_score_missing` or `score_status:UNSCORED` so later readers do not confuse tier quality with score promotion.

## Local proxy caveats

Local proxy fields are OHLCV-derived approximations. They are **not true exchange orderflow** and do not include order book depth, prints, liquidation feed, CVD, or hidden liquidity.

Use honest labels:

- say `local proxy confirmation`, not `confirmed orderflow`
- say `local proxy danger/filter`, not `real orderflow rejection`
- say `PF proxy` when measuring replay-derived profit-factor-like attribution outside Freqtrade-native reports

The previous replay evidence was promising, especially allocator + proxy confirmation, but the Freqtrade-native hard gate reduced aggregate profit versus baseline. Therefore this contract observes quality separation only.

## Examples

| allocator decision | state flags | proxy flags/counts | Tier | Main reason |
|---|---|---|---|---|
| `eligible_boost_research_candidate` | boosted/allowed | confirmed=1, filters=0 | A+ | Boost state plus proxy confirmation, no danger. |
| `eligible_boost_research_candidate` | boosted/allowed | confirmed=0, filters=0 | A | Boost state, proxy neutral. |
| `allow_research_candidate` | allowed | confirmed=1, filters=0 | A | Allow state improved by proxy confirmation. |
| `allow_research_candidate` | allowed | confirmed=0, filters=0 | B | Allow state, neutral proxy. |
| `down_weight_research_candidate` | down-weighted | confirmed=1, filters=0 | B | Weak state partially rescued by proxy confirmation. |
| `down_weight_research_candidate` | down-weighted | confirmed=0, filters=0 | C | Caution/down-weighted state, no proxy rescue. |
| `eligible_boost_research_candidate` | boosted/allowed | confirmed=1, filters=1 | D | Danger overrides boost and confirmation. |
| `block_research_candidate` | blocked | confirmed=1, filters=0 | D | State block overrides confirmation. |
| any non-block state | any | join missing, no danger | C | Incomplete local proxy context. |
| unrecognized/blank | unknown | confirmed=0, filters=0 | C | Unknown state; caution fallback. |

## Output columns expected from later implementation

Stage 2 should emit at least:

```text
quality_tier
quality_tier_rank        # A+=5, A=4, B=3, C=2, D=1 for sorting only
quality_tier_reason_codes
quality_tier_caveats
state_quality_component
proxy_quality_component
```

`quality_tier_rank` is only an ordering helper for reports. It is not a trading score and must not be merged into `final_score`.

## Acceptance mapping

- Defines `A+`, `A`, `B`, `C`, `D`: yes.
- Deterministic formula: yes.
- Reason codes: yes.
- Tie-breakers: yes.
- Caveats: yes.
- Examples: yes.
- Explicitly non-blocking / research-only / no paper-live: yes.
- Preserves locked `final_score` boundary: yes.
- Preserves local-proxy caveats: yes.
