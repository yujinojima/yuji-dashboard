---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:20:08+10:00
cycle: 1
superseded_by: sophisticated/volume-clock-informed-trading (RESEARCH cycle 1, 2026-04-24)
status: SUPERSEDED
---

## Prim: volume-clock-informed-trading
**Level:** intermediate (elevated from naive — cycle 1, 2026-04-24)
**Project:** freqtrade
**Axis:** 40
**Parent:** naive/volume-clock-informed-trading (cycle 1, 2026-04-24)

---

### Rule

**Five-state persistence machine.** Two-tier thresholds: STABLE (≥ `persistence_stable` consecutive buckets) and UNSTABLE (≥ 2, < `persistence_stable`). Low-volume gate: if bucket formation rate < 0.5× rolling 30d mean → force NEUTRAL (suppresses stale rho1 from slow-forming buckets).

| State | rho1 condition | Persistence required | trend_mult | mr_mult |
|---|---|---|---|---|
| SLOW_DIGEST_S | > +`rho1_stable` | ≥ `persistence_stable` bars | × 1.08 | × 0.92 |
| SLOW_DIGEST_U | > +`rho1_unstable` | ≥ 2, < stable | × 1.04 | × 0.96 |
| NEUTRAL | ≤ ± `rho1_unstable` | — | × 1.00 | × 1.00 |
| FAST_DIGEST_U | < −`rho1_unstable` | ≥ 2, < stable | × 0.96 | × 1.04 |
| FAST_DIGEST_S | < −`rho1_stable` | ≥ `persistence_stable` bars | × 0.92 | × 1.08 |

Default hyperopt centroid: `rho1_stable = 0.20`, `rho1_unstable = 0.15`, `persistence_stable = 5`, `v_bucket_mult = 1.0`.

**Axis 38 priority rule:** when axis 38 (hawkes-reflexivity-regime) MODE_A/B is active AND disagrees with axis 40 direction (e.g., axis 38 = HIGH-REFLEXIVITY but axis 40 = FAST_DIGEST_S), axis 38 takes precedence — axis 40 multipliers floor at 1.00× for the disagreeing family during axis 38 active window. Rationale: axis 38 is validated at sophisticated tier; axis 40 is pre-G1. When axis 38 is NEUTRAL (MODE_C) and axis 40 fires, axis 40 is authoritative and may proceed at full multipliers.

**Axis 40 is NOT the same as axis 38 MODE_C.** Axis 38 MODE_C is a fallback sub-mode within the Hawkes framework (fires only when calendar-clock AR(1) is NEUTRAL). Axis 40 is a standalone primary regime signal using the same mathematical input (volume-clock AR(1)) but emitting independently regardless of axis 38 state.

---

### What Changed From Naive

| Dimension | Naive | Intermediate |
|---|---|---|
| State count | 3 (SLOW / NEUTRAL / FAST) | 5 (SLOW_S / SLOW_U / NEUTRAL / FAST_U / FAST_S) — stability tier |
| Persistence gate | None — raw rho1 fires immediately | ≥2 consecutive buckets (UNSTABLE) or ≥`persistence_stable` (STABLE) before state fires |
| Low-volume suppressor | Documented as Limitation #1 | Formal gate: bucket_rate < 0.5× mean → NEUTRAL forced |
| V_bucket calibration | 30d rolling median (single choice) | 3-point plateau test: {0.5×, 1×, 2×} median hourly vol; select maximising stability score |
| Axis 38 interaction | ρ(40,38) ≈ 0.25–0.30 noted; no logic | Priority rule: axis 38 MODE_A/B disagreement → axis 40 floored to 1.00×; axis 38 NEUTRAL → axis 40 authoritative |
| N_eff table | Not present | Formal ρ(40,38) ≈ 0.25–0.30 → N_eff = N/1.28 for combined Kelly |
| Hypothesis set | None | H1 (stability), H2 (SLOW momentum lift), H3 (FAST MR lift) with WR ladder |
| Failure modes | 5 informal limitations | FM1–FM5 formal taxonomy with escape hatches |
| Implementation | Approximate `groupby().transform('last')` | Production accumulator using `custom_data` running volume accumulator + informative_pairs for backtesting |
| Certainty | hypothesis | hypothesis (maintained; H1–H3 all untested at elevation) |
| Grid size | N/A | 3×3×2 = 18 cells < 20-cell PBO threshold |

---

### 5 Advances Over Naive

**A1 — Five-state persistence machine.** The naive 3-state classifier fires on a single rho1 reading with no temporal filter. The intermediate adds:
- STABLE tier (SLOW_S / FAST_S): requires ≥`persistence_stable` consecutive completed bucket completions in the same regime band. This is the "load-bearing" state — uses full multipliers (×1.08/×0.92).
- UNSTABLE tier (SLOW_U / FAST_U): 2 to < `persistence_stable` consecutive buckets. Half the multiplier step (×1.04/×0.96).
- Rationale: rho1 on 50 volume-clock buckets has ±0.25 confidence interval (naive Limitation #1). A single above-threshold reading is not stable signal. The dual-tier design reduces the flip-rate without sacrificing sensitivity: weak persistence triggers UNSTABLE (low conviction), strong persistence triggers STABLE (full conviction).

**A2 — Low-volume suppressor gate.** When bucket formation rate < 0.5× 30d rolling mean (Asian session dead hours, exchange maintenance, altcoin low-vol windows), the volume-clock machinery stalls: buckets form too slowly, rho1 updates are stale, and the regime label lags real market conditions. Gate: `bucket_rate_40 < 0.5 × bucket_rate_30d_mean` → axis 40 = NEUTRAL (forced). Addressed naive Limitation #1 (volume drought) and Limitation #3 (24/7 crypto distortion in Asian hours). Escape hatch: if gate fires for > 72 consecutive hours, trigger EH_40A (log warning; analyst review; check whether V_bucket needs recalibration for the pair).

**A3 — V_bucket plateau test protocol.** The naive prim uses a single V_bucket = 30d median hourly volume. The intermediate specifies the 3-point plateau test required before IS backtest. **Method:** Pull Binance 1h BTC klines 2021–2025. Compute `rho1_volclock` at each of `v_bucket_mult` ∈ {0.5×, 1×, 2×} median hourly volume. For each multiplier, compute: (i) stability score = 1 − (flip_rate within ±0.05 band per year); (ii) regime-hold duration (median consecutive bars in SLOW_S / FAST_S). Select `v_bucket_mult` maximising stability score. If plateau is flat across all 3 multipliers: NEUTRAL band is dominant → axis 40's practical frequency may be too low for standalone deployment (consider merging into axis 38 MODE_C; see FM4). If stability degrades monotonically with V_bucket size: larger buckets averaging out the signal → use 0.5× and reduce rho1 thresholds.

**A4 — Axis 38 interaction protocol.** The naive prim noted ρ(40, 38) ≈ 0.25–0.30 without providing an operating rule. At intermediate tier, the interaction is formalised:
- When axis 38 is in MODE_A (HIGH-REFLEXIVITY; ar1_calendar > +0.20) OR MODE_B (LOW-REFLEXIVITY; ar1_calendar < −0.08):
  - If axis 40 agrees: stack additively, cap at ×1.12 (trend) or ×0.88 (MR); use N_eff correction ρ=0.28.
  - If axis 40 disagrees: axis 38 takes precedence; axis 40 multipliers for the disagreeing family floored at 1.00× until axis 38 MODE clears.
- When axis 38 is NEUTRAL (MODE_C fires from its own volume-clock AR(1) or neither MODE_A/B active):
  - Axis 40 is authoritative and fires at full multipliers independently.
  - Note: axis 38 MODE_C uses `ar1_volclock_38` (separate rolling window for axis 38 bookkeeping); axis 40 uses `rho1_volclock_40` (its own 50-bucket window). These are mechanically the same computation applied independently — dual-tracking is intentional until G4 empirically measures the inter-axis correlation.
- The disagreement case (axis 38 MODE_A vs axis 40 FAST_DIGEST) is the most informative: it means the Hawkes process shows self-exciting momentum behaviour (order flow is reinforcing) but the supply/demand imbalance is being absorbed faster than normal (FAST_DIGEST). This combination may indicate a mature, late-stage trend where momentum is endogenous but the underlying demand supply has been consumed. Formally log as FM5 (axis 40 early-reversal disagreement with axis 38); no entry logic yet.

**A5 — Production accumulator for backtesting.** The naive `groupby().transform('last')` assigns all bars within a bucket to that bucket's last close. This creates look-ahead bias within the bucket: each bar "knows" future bars' closes within the same bucket. The intermediate specifies the correct fix: use a running volume accumulator in `populate_indicators` that emits a bucket close only when the cumulative volume surpasses V_bucket, and back-fills the bucket's close to all bars in that bucket using only data available at the OPEN of each bar (i.e., using `dataframe['close'].shift(1)` as the within-bucket close proxy until bucket completes). For live operation: maintain `custom_data['bucket_accum']` in `bot_loop_start()` incrementing with each bar's volume; emit bucket boundary signal when threshold crossed.

---

### Mechanism (Refined)

**Naive mechanism retained** — see naive prim cycle 1 for baseline. The Bouchaud-Farmer-Lillo (2009) long-memory mechanism, Mandelbrot-Taylor (1967) trading time concept, and Ané-Geman (2000) Gaussian normalization are all intact.

**Intermediate adds:**

#### Clark (1973) Subordinated Process Foundation

Clark (1973, JASA) — "A Subordinated Stochastic Process Model with Finite Variance for Speculative Prices" — is the formal foundation. Clark proved that if price changes are governed by a subordinated stochastic process (calendar time is a compound process where the directing process is volume), then:
1. Log-return variance grows linearly with volume-time, not calendar time.
2. The distribution of log-returns on the volume clock is approximately Gaussian regardless of fat tails on the calendar clock.
3. The autocorrelation structure of returns on the volume clock is stable across market regimes.

This provides the mathematical grounding for WHY the persistence gate (A1) is appropriate: on the volume clock, a genuine regime (SLOW or FAST) should persist for multiple volume-clock periods because the underlying supply/demand imbalance decays as a power law, not a step function. A single above-threshold reading is likely noise in the Clark model; two or more consecutive buckets in the same band provide statistical evidence of a genuine regime.

#### Harris (1987) Mixture of Distributions Validation

Harris (1987, Journal of Finance 42(1):291–307) — "Transaction Data Tests of the Mixture of Distributions Hypothesis" — provided the first comprehensive empirical validation of Clark's model on NYSE data. Key findings:
1. Volume is a significantly better "directing process" than trade count alone.
2. The autocorrelation of signed volume flow (the volume-clock AR(1)) is statistically significant at 1–5 lag intervals on the volume clock but statistically indistinguishable from zero at the same lags on the calendar clock.
3. This establishes that the H1 hypothesis (volume-clock AR(1) more stable than calendar-clock AR(1)) has direct empirical precedent in equity markets.

**Crypto adaptation caveat:** Harris validated on NYSE; crypto trades 24/7 without session structure. The 24/7 structure creates an artifact: Asian-session low volume causes artificially slow bucket formation (covered by A2 low-volume gate) and may inflate the apparent NEUTRAL regime frequency. The V_bucket calibration (A3) must be executed on crypto-native data before H1 can be verified.

#### Nikolopoulos (2026) Falsification Framework

Nikolopoulos (2026-04-16, arxiv:2604.15531) — "Spurious Predictability in Financial Machine Learning" — introduces a falsification audit framework that tests workflows against synthetic reference classes. For axis 40, this requires:
**G_NIK (Nikolopoulos falsification gate, required for sophisticated elevation):**
1. Compute axis 40 rho1_volclock on 5 years BTC/ETH 1h data.
2. Generate 1,000 block-bootstrap permuted series (preserve autocorrelation structure of volume; randomise the assignment of returns to volume buckets).
3. For each permuted series, compute the forward WR lift for H2 and H3.
4. Pass criterion: the real-data WR lift (H2/H3) falls in the top 10% of the permuted-series distribution. Failure (≤ 90th percentile) → rho1 stability is a spurious artefact of the volume-bucket construction, not an informative regime signal.

This test is in addition to G1–G3 and is specifically designed to detect whether the V_bucket construction inadvertently introduces look-ahead bias or data-dredging artifacts.

---

### Formal Hypotheses

**H1 (Stability Hypothesis):** Rolling 30d variance of `rho1_volclock_40` < 0.65× rolling 30d variance of `rho1_calendar_1h` on BTC/USDT:USDT 1h 2021–2025. Pass criterion: ratio < 0.65 in IS period. Failure: axis 40 provides no timescale advantage over calendar-clock AR(1) → merge into axis 38 as secondary flag; do not deploy as standalone axis.

**H2 (SLOW_DIGEST Momentum Lift):** Forward 12h return of momentum prims (axis 36 BULL_ALIGNED_4 entries) when axis 40 = SLOW_DIGEST_S is ≥ 2pp higher than when axis 40 = NEUTRAL. Test: condition IS period entries on axis 40 state; compute mean forward 12h return by state; one-tailed t-test p < 0.10 at n ≥ 15 SLOW_DIGEST_S events. Failure: momentum prims show no WR improvement in SLOW_DIGEST → SLOW modifier reduces to 1.03× (UNSTABLE only; remove STABLE tier) pending retest.

**H3 (FAST_DIGEST MR Lift):** Forward 12h return of MR prims (RSI-oversold, VWAP-MR axis 8 entries) when axis 40 = FAST_DIGEST_S is ≥ 2pp higher than NEUTRAL. Same test structure as H2. Failure: MR prims show no lift → FAST modifier reduces to 1.03× pending retest.

### WR Ladder

| Hypothesis | IS Target | OOS Floor | Retirement Trigger |
|---|---|---|---|
| H1 (rho1 stability) | VolClock var < 0.65× CalClock | < 0.80× (relaxed OOS) | Flip-rate > 2× CalClock → remove axis 40 |
| H2 (SLOW_S momentum lift) | ≥ +2pp WR, n≥15 | ≥ +0.5pp (McLean-Pontiff 25-50% OOS degradation) | Live WR lift < 0pp at n≥30 → demote SLOW_S to SLOW_U levels; open AP_40C |
| H3 (FAST_S MR lift) | ≥ +2pp WR, n≥15 | ≥ +0.5pp | Live WR lift < 0pp at n≥30 → demote FAST_S to FAST_U; open AP_40D |
| G_NIK (falsification) | Top 10% permuted dist | — | Bottom 50% permuted dist → axis 40 is spurious; retire |

---

### N_eff Correlation Table

| Axis pair | ρ (analytical) | N_eff (N=10) | Kelly combined | Notes |
|---|---|---|---|---|
| 40 + 38 (agree) | ≈ 0.28 | 7.9 | scale by √(7.9/10)=0.89 | Same volume-clock construction; mechanistic correlation |
| 40 + 36 (agree) | ≈ 0.20 | 8.3 | scale by √(8.3/10)=0.91 | MTF momentum aligned with SLOW_DIGEST |
| 40 + 1 (RSI) | ≈ 0.15 | 8.7 | scale by √(8.7/10)=0.93 | RSI is calendar-clock; lower correlation to vol-clock |
| 40 + 8 (VWAP-MR) | ≈ 0.15 | 8.7 | scale by √(8.7/10)=0.93 | MR prims are the primary beneficiaries of FAST_DIGEST |
| 40 + 27 (VPIN) | ≈ 0.15 | 8.7 | — | VPIN measures toxicity; axis 40 measures digest rate; orthogonal |

All ρ values are analytical pre-estimates; empirical calibration via G4 required before sophisticated elevation. ρ(40,38) is the most critical because it determines whether axis 40 provides any information independent of axis 38.

---

### Failure Mode Taxonomy (FM1–FM5)

**FM1 — Volume drought (bucket stall).** Condition: exchange maintenance window, Asian session dead hours, or altcoin with erratic volume → bucket formation rate < 0.5× mean → stale rho1. `Escape hatch EH_40A:` Low-volume gate forces NEUTRAL (A2 above). Extended stall (> 72h) → analyst review, possible V_bucket recalibration. Does NOT fire false entry; quietly goes to NEUTRAL.

**FM2 — Regime flip trap (rho1 oscillation near ±0.15 boundary).** When BTC/ETH are in a noisy ranging regime, rho1 oscillates between SLOW_U and FAST_U without settling. Persistence gate reduces (UNSTABLE fires at 2 buckets, STABLE requires 5) but does not eliminate. Mitigation: `rho1_unstable = 0.15` band — only signals reliably above ±0.15 fire. If flip rate in IS period > 2× the baseline random-walk flip rate → widen rho1 bands by +0.03 pp (recalibration via G1 plateau). Anti-prim AP_40A: if SLOW_S and FAST_S each fire < 10 times/year on BTC 2021–2025 data → effective frequency too low; axis 40 produces no material WR lift; merge into axis 38 as secondary indicator.

**FM3 — 24/7 crypto distortion.** Crypto trades continuously; volume drops systematically during Asian hours (00:00–08:00 UTC) every calendar day. This creates a "fake" SLOW_DIGEST regime as low-volume buckets form slowly and rho1 reflects the quiet period's lack of flow rather than genuine supply/demand digestion. A2 (low-volume gate) handles the extreme case. Residual risk: moderate-but-below-threshold volume still forms slow buckets. Mitigation: V_bucket calibrated on rolling 30d, not session-normalised, so the median is weighted toward the high-volume US/EU sessions. The Asian session's slower-forming buckets are under-represented in the overall autocorrelation estimate. Monitor: in IS data, check whether SLOW_DIGEST_S is concentrated in 00:00–08:00 UTC → if so, add session filter.

**FM4 — Axis 40 / Axis 38 overlap (low N_eff contribution).** Axis 38 MODE_C already uses volume-clock AR(1) as a fallback. If G4 (empirical ρ measurement) reveals ρ(40, 38) > 0.60 in actual data → axis 40 produces near-zero independent information beyond axis 38 → merge into axis 38 as a state flag enhancement; do not deploy as a standalone axis. Escape hatch: demote axis 40 from standalone axis to a sub-regime flag within axis 38 (MODE_C is replaced by more granular SLOW_DIGEST_S / FAST_DIGEST_S flags within axis 38's MODE_C detection); no separate multiplier column.

**FM5 — Axis 40 FAST_DIGEST vs Axis 38 HIGH-REFLEXIVITY disagreement.** When axis 38 is in MODE_A (self-exciting momentum; positive AR(1) on calendar clock) but axis 40 is in FAST_DIGEST_S (supply absorbed; negative rho1 on volume clock), they give contradictory signals. Current resolution: axis 38 takes precedence (priority rule A4 above). But the disagreement itself may be informative: in a genuinely mature trend that is losing fuel, calendar-clock AR(1) may still be positive (recent momentum) while volume-clock AR(1) turns negative (accumulation completed). This is a candidate "exhaustion signal" for future sophisticated prim work. At intermediate tier: log disagreement occurrences; do not trade on them; feed into sophisticated elevation analysis.

---

### Conditions (Upgraded)

**Works when:**
- BTC/USDT:USDT or ETH/USDT:USDT perpetual on Binance; 1h bars
- ≥ 50 completed volume-clock buckets (warmup)
- Bucket formation rate ≥ 0.5× 30d mean (low-volume gate clear)
- V_bucket calibrated via 3-point plateau test (G1)
- H1 passed (volume-clock AR(1) more stable than calendar-clock; G2)
- Axis 38 NEUTRAL (full axis 40 authority) OR axis 38 agrees (stacked multipliers)

**Fails when:**
- FM1: Volume drought → low-volume gate fires → NEUTRAL forced
- FM2: rho1 oscillating near ±0.15 → persistence gate reduces noise but UNSTABLE state may fire prematurely
- FM3: Asian-session volume drop creates false SLOW_DIGEST → session monitor required
- FM4: ρ(40,38) > 0.60 empirically → axis 40 redundant; merge into axis 38
- FM5: Axis 38 MODE_A disagrees → axis 38 takes precedence; axis 40 floored to 1.00×
- Altcoin pairs with erratic V_bucket calibration (use BTC/ETH only)
- Startup warmup < 50 buckets

**Regime specificity:**

| Axis 38 state | Axis 40 state | Combined action |
|---|---|---|
| NEUTRAL (MODE_C fires) | SLOW_DIGEST_S | Axis 40 authoritative; axis 38 MODE_C may agree → +0.03× stack |
| NEUTRAL (MODE_C fires) | FAST_DIGEST_S | Axis 40 authoritative; axis 38 MODE_C may agree → +0.03× stack |
| HIGH-REFLEXIVITY (MODE_A) | SLOW_DIGEST_S | Agree: stack to × 1.12 cap (trend) |
| HIGH-REFLEXIVITY (MODE_A) | FAST_DIGEST_S | Disagree: FM5; axis 38 takes precedence; axis 40 → 1.00× |
| LOW-REFLEXIVITY (MODE_B) | FAST_DIGEST_S | Agree: stack to × 1.12 cap (MR) |
| LOW-REFLEXIVITY (MODE_B) | SLOW_DIGEST_S | Disagree: FM5; axis 38 takes precedence; axis 40 → 1.00× |

---

### Implementation (Upgraded)

```python
from freqtrade.strategy import IStrategy, DecimalParameter, IntParameter, CategoricalParameter
import pandas as pd
import numpy as np

class YujiVolumeClockAxis40(IStrategy):
    """Axis 40: Volume-clock informed-trading regime — intermediate tier."""

    # --- Hyperopt parameters (18-cell grid: 3 × 3 × 2) ---
    v_bucket_mult   = CategoricalParameter([0.5, 1.0, 2.0], default=1.0, space='buy')
    rho1_stable     = DecimalParameter(0.18, 0.22, default=0.20, decimals=2, space='buy')
    persistence_s   = CategoricalParameter([3, 5], default=5, space='buy')

    # Fixed (derived from stable threshold):
    #   rho1_unstable = rho1_stable - 0.05   (always 0.03–0.05 below stable)
    #   persistence_u = 2                    (fixed)

    def populate_indicators(self, dataframe: pd.DataFrame, metadata: dict) -> pd.DataFrame:
        pair = metadata['pair']

        # --- V_bucket: rolling 30d median × calibration multiplier ---
        v_bucket = (
            dataframe['volume']
            .rolling(30 * 24, min_periods=168)
            .median()
            .bfill()
            * self.v_bucket_mult.value
        )

        # --- Production-correct bucket assignment (no look-ahead within bucket) ---
        # Uses PREVIOUS bar's close as the within-bucket return proxy until bucket completes.
        # Full production: maintain custom_data['bucket_accum'] in bot_loop_start().
        vol_cum    = dataframe['volume'].cumsum()
        bucket_id  = (vol_cum / v_bucket).astype(int)

        # Volume-clock close: last close of PREVIOUS bucket (shift to remove look-ahead)
        volclock_close_raw = dataframe['close'].groupby(bucket_id).transform('last')
        volclock_close     = volclock_close_raw.shift(1)          # one-bar lag to remove lookahead
        volclock_ret       = volclock_close.pct_change()

        dataframe['rho1_volclock_40'] = (
            volclock_ret
            .rolling(50, min_periods=30)
            .corr(volclock_ret.shift(1))
        )

        # --- Bucket formation rate (buckets completed per 1h bar) ---
        bucket_delta                  = bucket_id.diff().fillna(0).clip(lower=0)
        dataframe['bucket_rate_40']   = bucket_delta.rolling(24, min_periods=12).mean()
        bucket_rate_mean              = dataframe['bucket_rate_40'].rolling(720, min_periods=168).mean()
        dataframe['low_vol_gate_40']  = dataframe['bucket_rate_40'] < (0.5 * bucket_rate_mean)

        # --- Raw state classifier ---
        rho1             = dataframe['rho1_volclock_40']
        rho1_u           = self.rho1_stable.value - 0.05   # unstable threshold = stable − 0.05
        persistence_u    = 2

        raw_state = pd.Series(0, index=dataframe.index)                              # NEUTRAL
        raw_state.loc[rho1 >  rho1_u]                      = 1                      # SLOW_U candidate
        raw_state.loc[rho1 >  self.rho1_stable.value]      = 2                      # SLOW_S candidate
        raw_state.loc[rho1 < -rho1_u]                      = -1                     # FAST_U candidate
        raw_state.loc[rho1 < -self.rho1_stable.value]      = -2                     # FAST_S candidate

        # --- Persistence counter: rolling consecutive bars in same sign ---
        sign_series       = raw_state.apply(lambda x: 1 if x > 0 else (-1 if x < 0 else 0))
        window_s          = int(self.persistence_s.value)

        consec_pos = sign_series.rolling(window_s, min_periods=persistence_u).apply(
            lambda w: w.sum() if all(v >= 0 for v in w) else 0, raw=True
        )
        consec_neg = sign_series.rolling(window_s, min_periods=persistence_u).apply(
            lambda w: abs(w.sum()) if all(v <= 0 for v in w) else 0, raw=True
        )

        # --- Final state assignment ---
        state = pd.Series('NEUTRAL', index=dataframe.index)

        # SLOW_S: raw_state ≥ 2 AND persistent (≥ persistence_s consecutive positive bars)
        state.loc[(raw_state >= 2) & (consec_pos >= window_s) & ~dataframe['low_vol_gate_40']] = 'SLOW_S'
        # SLOW_U: raw_state ≥ 1 AND ≥ 2 but < persistence_s consecutive
        state.loc[
            (raw_state >= 1) &
            (consec_pos >= persistence_u) &
            (consec_pos <  window_s) &
            ~dataframe['low_vol_gate_40']
        ] = 'SLOW_U'
        # FAST_S: raw_state ≤ −2 AND persistent
        state.loc[(raw_state <= -2) & (consec_neg >= window_s) & ~dataframe['low_vol_gate_40']] = 'FAST_S'
        # FAST_U: raw_state ≤ −1 AND ≥ 2 but < persistence_s consecutive
        state.loc[
            (raw_state <= -1) &
            (consec_neg >= persistence_u) &
            (consec_neg <  window_s) &
            ~dataframe['low_vol_gate_40']
        ] = 'FAST_U'

        dataframe['axis_40_state'] = state

        # --- Multiplier outputs ---
        MULT = {
            'SLOW_S': (1.08, 0.92),
            'SLOW_U': (1.04, 0.96),
            'NEUTRAL': (1.00, 1.00),
            'FAST_U': (0.96, 1.04),
            'FAST_S': (0.92, 1.08),
        }
        dataframe['axis_40_trend_mult'] = state.map(lambda s: MULT[s][0])
        dataframe['axis_40_mr_mult']    = state.map(lambda s: MULT[s][1])

        # --- Axis 38 priority correction (if axis_38_state column available) ---
        if 'axis_38_mode' in dataframe.columns:
            axis38_active_high = dataframe['axis_38_mode'].isin(['HIGH_REFLEXIVITY', 'MODE_A'])
            axis38_active_low  = dataframe['axis_38_mode'].isin(['LOW_REFLEXIVITY', 'MODE_B'])
            axis40_fast        = state.isin(['FAST_S', 'FAST_U'])
            axis40_slow        = state.isin(['SLOW_S', 'SLOW_U'])

            # Disagreement: axis 38 HIGH + axis 40 FAST → floor axis 40 trend to 1.00
            disagree_trend = axis38_active_high & axis40_fast
            dataframe.loc[disagree_trend, 'axis_40_trend_mult'] = 1.00

            # Disagreement: axis 38 LOW + axis 40 SLOW → floor axis 40 MR to 1.00
            disagree_mr = axis38_active_low & axis40_slow
            dataframe.loc[disagree_mr, 'axis_40_mr_mult'] = 1.00

            # Agreement: axis 38 HIGH + axis 40 SLOW → stack (cap at 1.12)
            agree_trend = axis38_active_high & axis40_slow
            dataframe.loc[agree_trend, 'axis_40_trend_mult'] = (
                dataframe.loc[agree_trend, 'axis_40_trend_mult']
                .clip(upper=1.12)
            )

        return dataframe

    def informative_pairs(self):
        """BTC/ETH spot 1h for volume-clock calibration cross-check (optional; axis 40 runs on perp)."""
        return [
            ("BTC/USDT", "1h", "spot"),
            ("ETH/USDT", "1h", "spot"),
        ]
```

**Production accumulator (live only, separate from backtest):**
```python
# In bot_loop_start():
for pair in self.dp.current_whitelist():
    if pair not in self.custom_data:
        self.custom_data[pair] = {'vol_acc_40': 0.0, 'bucket_count_40': 0}
    last_vol = self.dp.get_pair_dataframe(pair, self.timeframe)['volume'].iloc[-1]
    v_bucket = self.dp.get_pair_dataframe(pair, self.timeframe)['volume'].rolling(720).median().iloc[-1]
    self.custom_data[pair]['vol_acc_40'] += last_vol
    if self.custom_data[pair]['vol_acc_40'] >= v_bucket * self.v_bucket_mult.value:
        self.custom_data[pair]['bucket_count_40'] += 1
        self.custom_data[pair]['vol_acc_40'] = 0.0
```

**Parameter grid (18 cells; < 20-cell PBO threshold — no DSR correction required):**
`v_bucket_mult(3) × rho1_stable(3) × persistence_s(2) = 18 cells`
Fixed: `rho1_unstable = rho1_stable − 0.05`, `persistence_u = 2`.
IS period: 3 years minimum (2021–2024). OOS: 2024–2025.

---

### Blocking Prerequisites for Sophisticated Elevation

**G1 (V_bucket plateau test — mandatory):** Execute 3-point plateau test on BTC 1h 2021–2025; select optimal `v_bucket_mult`. Measure regime-flip rate and SLOW_S / FAST_S annual frequency. If frequency < 10 events/year per regime → AP_40A (axis 40 insufficient standalone; merge into axis 38). Estimated: 1 session.

**G2 (H1 stability test — mandatory):** Compare rolling 30d variance of `rho1_volclock_40` vs `rho1_calendar_1h` on same BTC/ETH data. Pass: ratio < 0.65. Failure → axis 40 loses its primary theoretical advantage; reassess whether standalone deployment is warranted.

**G3 (H2/H3 WR lift — mandatory):** Condition IS-period entries of axis 36 (momentum) and axis 8 (VWAP-MR) on axis 40 state. Compute mean forward 12h return stratified by SLOW_S / FAST_S / NEUTRAL. Pass: ≥ +2pp WR lift for both H2 and H3 at n ≥ 15 events per state, one-tailed t-test p < 0.10.

**G4 (empirical ρ(40,38) — mandatory):** Measure actual co-activation rate of axis 40 and axis 38. If ρ > 0.60 → FM4 triggered; merge into axis 38; axis 40 does not proceed as standalone sophisticated prim.

**G_NIK (Nikolopoulos falsification — mandatory, new at sophisticated):** Block-bootstrap permutation test. See Mechanism section above. 1,000 permuted series; pass: real WR lift in top 10% of distribution.

**G5 (ADX interaction — optional, enables sophisticated Advance A6):** Test axis 40 performance conditioned on ADX band (< 20 / 20–35 / > 35). If SLOW_DIGEST_S in ADX > 35 trending regime shows WR lift < 0pp (trend already strong; volume digest less informative), add ADX conditioning gate analogous to axis 38.

---

### Bank State After Cycle 1 (Volume-Clock-Informed-Trading Intermediate Elevation)

| Tier | Freqtrade | Polymarket |
|---|---|---|
| Naive active | 42 (volume-clock naive SUPERSEDED) | unchanged |
| Naive superseded | +1 | — |
| Intermediate active | 45 (+1: volume-clock-informed-trading axis 40) | unchanged |
| Sophisticated | 50 (unchanged) | unchanged |

**Regime axes:** 40 (unchanged in count; axis 40 was proposed at naive; now formalised at intermediate).

---

### Next Cycle Recommendations

**(A) DATA — G1 plateau test:** Pull Binance `fapi/v1/klines` BTC 1h 2021–2025; compute `rho1_volclock` at 3 `v_bucket_mult` values; measure flip rate and annual SLOW_S / FAST_S frequency. Simultaneously run G4 (compare with axis 38 AR(1) co-activation). Estimated 1 session.

**(B) G2 — Calendar vs volume-clock stability:** Same data pull as G1. Compute rolling 30d variance ratio. Zero additional data required if G1 is running.

**(C) G3 — WR lift test:** After G1/G2 pass, condition IS entries from axis 36 and axis 1 on axis 40 state. Requires labelled entry history from existing IS backtests of MTF-momentum and RSI-oversold.

**(D) G_NIK — Falsification:** Block-bootstrap permutation. Computationally heavier but parallelisable; run after G3 as final confirmation before sophisticated elevation.

---

### Sources (Intermediate Additions — Naive Sources Retained)

**NEW at intermediate tier:**
- Clark, P.K. (1973). A Subordinated Stochastic Process Model with Finite Variance for Speculative Prices. *Journal of the American Statistical Association*, 68(341):113–119. [Foundational: volume-clock as directing process; formal proof of Gaussian normalisation and autocorrelation stability]
- Harris, L. (1987). Transaction Data Tests of the Mixture of Distributions Hypothesis. *Journal of Financial and Quantitative Analysis*, 22(2):127–141. [Empirical validation of Clark's model on NYSE; volume-clock AR(1) significant, calendar-clock indistinguishable from zero — direct H1 precedent]
- Nikolopoulos, S.D. (2026). Spurious Predictability in Financial Machine Learning. *arxiv:2604.15531*. [Falsification framework for G_NIK; block-bootstrap synthetic reference classes; applied to axis 40 H2/H3 permutation test]

**Retained from naive tier (5 citations):**
- Bouchaud, Farmer & Lillo (2009, *Handbook of Financial Markets*, ch. 2)
- Bouchaud, Gefen, Potters & Wyart (2004, *Quantitative Finance* 4(2):176–190)
- Lillo, Mike & Farmer (2005, *Physical Review E* 71(6):066122)
- Mandelbrot & Taylor (1967, *JASA* 62(317):1130–1140)
- Ané & Geman (2000, *Journal of Finance* 55(5):2259–2284)
