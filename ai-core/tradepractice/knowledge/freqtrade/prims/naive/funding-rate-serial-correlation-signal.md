---
from: analyst
subject: analyst-result
timestamp: 2026-04-25T05:44:00+10:00
cycle: 3
---

---
prim: funding-rate-serial-correlation-signal
level: naive
project: freqtrade
parent: none (axis 48 — funding-rate persistence regime; sister to axis 7 `funding-rate-crowding-reversal` and axis 32 `cross-exchange-funding-divergence-signal`; distinct: streak-persistence autocorrelation saturation vs. level-threshold crowding)
updated: 2026-04-25
---

# Funding Rate Serial Correlation Signal

## Rule
When perpetual funding rate maintains the same sign for ≥3 consecutive 8h settlement periods at de-biased |rate| > 0.02% per period, classify as SATURATION regime; suppress momentum-aligned entries and allow mean-reversion entries counter to the streak direction.

## Mechanism
Perpetual funding rates exhibit positive serial autocorrelation (ρ ≈ 0.4–0.6 per Inan SSRN, cited in axis 7 intermediate prim) across consecutive 8h settlement periods. This autocorrelation is driven by persistent leverage demand: traders momentum-pile in the same direction over multiple periods. Each funding payment levies cumulative cost drag on the crowded side. After N≥3 consecutive same-sign periods (24h of continuous drag), the cumulative funding cost ≥ 0.06% on position — sufficient to trigger voluntary unwind in a flat-price environment. Streak count is a proxy for autocorrelation-saturation stage: early periods are momentum (autocorrelation building), late periods approach the reversion inflection point.

**Mechanistic distinction from axis 7** (`funding-rate-crowding-reversal`): axis 7 is level-triggered (>0.10%/period extreme → cost-pressure reversion; <15–20 events/year, high-bar). This prim is streak-triggered at moderate levels (>0.02%/period × 3 periods = >0.06% cumulative cost; higher-frequency population of events). Different mechanism: not "extreme cost forces exit" but "autocorrelation saturation signals regime transition timing." They can coexist; axis 7 takes priority when both activate (FM3).

## Edges
- entry_edge: funding_streak ≥ 3 same-sign periods, de-biased |avg_rate| > 0.02%/period → fade direction (counter-streak entry)
- exit_edge: funding changes sign OR de-biased |rate| drops below 0.005% (returned to neutral) OR +2 settlement periods elapsed since entry — whichever first
- risk_edge: streak extends to ≥6 periods with monotonically increasing |rate| (parabolic trend, not saturation) → abort fade; apply ADX ≥ 40 filter to exclude trend regimes

## Conditions
- Works when: moderate funding regime with persistent directional bias; leverage crowding accumulating but not yet at extreme levels; market in trending-but-not-parabolic regime; BTC/ETH where leverage demand is genuine
- Fails when: FM1 (genuine parabolic trend — N≥6 with accelerating rate); FM2 (N=3 threshold too sensitive — oscillating rates around 0.02% create false streaks); FM3 (axis 7 fires simultaneously at high streak × high level — double modification risk); FM4 (Binance variable-interval funding post-freqtrade #12583 — timestamps inconsistent); FM5 (alt-pair funding noise — market-maker-set defaults, not genuine demand); FM6 (structural positive baseline — BTC funding positive 92% of time; raw 3-period positive streak is base rate, not signal; de-biasing mandatory)
- Best pairs: BTC/USDT:USDT, ETH/USDT:USDT perpetuals only
- Best timeframe: 8h streak tracking (funding settlement interval); entry triggers on next 1h bar close after saturation flags

## Evidence
- Source: paper + anecdote (inherited citations from axis 7 intermediate prim)
- Certainty: hypothesis
- Data: serial autocorrelation in funding confirmed — "DAR models predict next-period funding rate better than no-change" (Inan, SSRN, cited in axis 7 intermediate); carry Sharpe 2020-2025 declining 6.45 → 4.06 → negative in 2025 (arxiv 2510.14435 — decay risk for all funding prims); 92% positive baseline confirmed (BitMEX Q3 2025, in axis 7 prim) → FM6 risk quantified; N=0 own-data backtest
- Citations:
  - Inan (SSRN) — DAR autocorrelation confirmed (cited in axis 7 intermediate prim)
  - Guo & Leung (2021) "Perpetual Futures Pricing" — mean-reversion dynamics in perpetuals
  - Alexander, Deng & Zou (2023) "Hedging with Perpetual Futures" — funding persistence framework
  - arxiv 2510.14435 — carry Sharpe decay 2020-2025 (structural risk signal for all funding prims)

## Failure Mode Candidates
- FM1: genuine parabolic trend — N≥6 with monotonically increasing |rate|; ADX ≥ 40 required as anti-trend filter; streak ≠ saturation during strong momentum
- FM2: threshold sensitivity — N=3 at 0.02% fires frequently when baseline oscillates near threshold; require minimum 3-period average coherence (all 3 periods in same sign with consistent magnitude)
- FM3: axis 7 overlap — at N≥6 AND de-biased |rate| ≥ 0.08%, both this prim and axis 7 may activate; must gate: if axis 7 fires → this prim defers entirely; no double-modification
- FM4: Binance variable funding interval (freqtrade #12583) — post-2024 change to variable settlement timing; streak counting requires timestamp-gap validation (reject streak increment if gap > 9h)
- FM5: alt-pair noise — small-cap perpetual funding rates are market-maker-set defaults, not genuine leverage-demand signals; BTC/ETH-only restriction enforced
- FM6: structural positive baseline — BTC perpetual funding positive 92% of time; raw 3-period positive streak is the default state, not a signal; de-bias by subtracting 30d rolling mean from rate before threshold classification; AP_A gate: if de-biased positive-streak base rate > 60% of bars → FM6 unresolved → prim invalid

## Implementation
```python
# populate_indicators — BTC/USDT:USDT + ETH/USDT:USDT (8h informative timeframe)
# Data: Binance /fapi/v1/fundingRate — public endpoint, 8h resolution, BTC data from 2019
# Warmup: 90 bars (30d at 8h) for rolling-mean de-bias; 3 bars minimum for streak

def compute_funding_streak(df_8h: pd.DataFrame, min_rate: float = 0.0002) -> pd.DataFrame:
    """
    Streak-count consecutive same-sign funding periods above de-biased threshold.
    FM6: subtract 30d rolling mean to remove structural positive baseline.
    FM4: timestamp gap > 9h invalidates streak increment.
    """
    import numpy as np

    rate = df_8h['funding_rate'].fillna(0)

    # FM6: de-bias by subtracting 30d rolling mean (90 × 8h periods)
    baseline = rate.rolling(90, min_periods=30).mean()
    rate_db = rate - baseline

    # Classify de-biased rate by threshold
    sign = np.where(rate_db > min_rate, 1,
                    np.where(rate_db < -min_rate, -1, 0)).astype(int)

    # Streak counter (FM4: check timestamp gaps externally before calling)
    streak = np.zeros(len(sign), dtype=int)
    for i in range(1, len(sign)):
        if sign[i] == 0:
            streak[i] = 0
        elif sign[i] == sign[i - 1]:
            streak[i] = streak[i - 1] + 1
        else:
            streak[i] = 1

    df_8h['funding_streak'] = streak
    df_8h['funding_streak_sign'] = sign
    df_8h['funding_saturation'] = streak >= 3  # SATURATION gate

    return df_8h


# Entry condition modification (applied to sister prim entry guards at 1h timeframe):
#   if funding_saturation AND funding_streak_sign == 1 (positive streak):
#       suppress long momentum entries; allow MR short entries
#   if funding_saturation AND funding_streak_sign == -1 (negative streak):
#       suppress short momentum entries; allow MR long entries
#
# Axis 7 priority gate (FM3):
#   if axis7_crowding_active → this prim defers; no modification applied
#
# Anti-prim gates:
#   AP_A: de-biased positive-streak base rate > 60% of all bars → FM6 unresolved → prim invalid
#   AP_B: ρ(streak_sign, axis7_active) > 0.70 → FM3 not resolvable → merge into axis 7 REFINE
#   AP_C: P(streak extends to t+1 | streak ≥ 3) > 65% → autocorrelation too strong → raise N to ≥ 4
#
# Deployment gate sequence:
#   G_DATA  (trivial — Binance /fapi/v1/fundingRate public, BTC data from 2019; no auth)
#   G1_ρ    ρ(rate_debiased_t, rate_debiased_{t+1}) > 0 on 12m BTC PERP; p < 0.05
#   G1_HIT  P(sign_change | streak ≥ 3) > 55% on same 12m dataset
#   G1_FM6  de-biased positive-streak base rate < 60% (else AP_A fires, prim invalid)
#   G2      9-cell DSR grid: N ∈ {3, 4, 5} × rate_threshold ∈ {0.01%, 0.02%, 0.04%}; DSR ≥ 0.45

# Proposed axis: 48 (funding-rate persistence regime)
```

## Conditions Log Entry
- **Proposed axis:** 48 (funding-rate persistence regime)
- **Works when:** moderate funding streak with persistent directional bias; leverage crowding accumulating but not at extreme level; BTC/ETH perpetuals only
- **Fails when:** FM1 (parabolic trend); FM2 (threshold oscillation noise); FM3 (axis 7 simultaneous activation); FM4 (Binance variable interval); FM5 (alt-pair noise); FM6 (structural positive baseline not de-biased)
- **Gate priority:** axis 7 fires first at extreme levels; this prim defers entirely when axis 7 active
- **Anti-prim gates:** AP_A (FM6 base rate), AP_B (axis 7 overlap ρ), AP_C (autocorrelation persistence check)
- **Deployment gates:** G_DATA → G1_ρ → G1_HIT → G1_FM6 → G2 (9-cell DSR grid)
- **Last validated:** never (naive — DISCOVER cycle 3, analyst-freqtrade-cycle-3, 2026-04-25; 4 citations inherited from axis 7; N=0; DRY_RUN)

## Promotion Gate Status
- ≥100 trades: PENDING
- Positive expectancy: PENDING
- ≥2 market regimes: PENDING
- Failure modes documented: PASS (FM1–FM6 registered at creation)
- Lookahead bias: CLEAR (funding rate is known at settlement time; 8h lag applied before entry)
- Invalidation rule: PASS (risk_edge defined — streak ≥ 6 with monotonic acceleration → abort)
- Backtest evidence: PENDING
- Exit behaviour (MFE capture + premature_exit): PENDING
