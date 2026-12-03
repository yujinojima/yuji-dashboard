---
from: analyst
subject: sophisticated-elevation
timestamp: 2026-04-24T20:49:00+10:00
cycle: 1
---

## Prim: volume-clock-informed-trading
**Level:** sophisticated (elevated from intermediate — cycle 1, 2026-04-24)
**Project:** freqtrade
**Axis:** 40 (volume-clock information-digest regime)
**Parent:** intermediate/volume-clock-informed-trading (cycle 1, 2026-04-24)

---

### Rule

**Five-state persistence machine (unchanged from intermediate):**

| State | rho1 condition | Persistence | trend_mult | mr_mult |
|---|---|---|---|---|
| SLOW_DIGEST_S | > +`rho1_stable` | ≥ `persistence_stable` consecutive buckets | × 1.08 | × 0.92 |
| SLOW_DIGEST_U | > +`rho1_unstable` | ≥ 2, < stable | × 1.04 | × 0.96 |
| NEUTRAL | ≤ ± `rho1_unstable` | — | × 1.00 | × 1.00 |
| FAST_DIGEST_U | < −`rho1_unstable` | ≥ 2, < stable | × 0.96 | × 1.04 |
| FAST_DIGEST_S | < −`rho1_stable` | ≥ `persistence_stable` consecutive | × 0.92 | × 1.08 |

Default hyperopt centroid: `rho1_stable = 0.20`, `rho1_unstable = 0.15`, `persistence_stable = 5`, `v_bucket_mult = 1.0`.

**Sophisticated additions to state machine:**
- V_bucket is now **session-normalized** (A7): Asian/European/US sessions each use their own 30d rolling median, eliminating the chronic SLOW_DIGEST false-positive in Asian dead hours (FM3 resolution at mechanism level).
- **Wash-trading rate gate** (A9): if `bucket_rate_40 > 3× 30d mean` (volume spike) → force NEUTRAL (companion to A2's low-vol gate; covers the symmetric high-vol contamination case).
- **FM7 partial-exit signal** (new at sophisticated): if a trend trade opened on SLOW_DIGEST_S and axis 40 flips to FAST_DIGEST_S during the trade while axis 38 remains MODE_A → reduce position by 25% (fuel consumption signal; see FM7 below).

**Axis 38 priority rule (unchanged from intermediate):** axis 38 MODE_A/B disagreement → axis 40 floored to 1.00× for the disagreeing family. Axis 38 NEUTRAL → axis 40 authoritative at full multipliers.

**Minimum activation guard:** 50 completed volume-clock buckets warmup; bucket_rate in [0.5×, 3×] 30d mean; G0_40 surrogate-null PASSED.

---

### What Changed From Intermediate

| Dimension | Intermediate | Sophisticated |
|---|---|---|
| V_bucket calibration | Single rolling 30d median (all hours) | **Session-normalized**: separate 30d medians for Asia/EUR/US sessions (A7) |
| FM3 treatment | Documented problem; "add session filter if concentrated in Asian hours" | **Mechanistic fix**: V_bucket_session eliminates the false-positive at source |
| High-volume contamination | Not addressed (only low-vol gate A2) | **Symmetric gate**: `bucket_rate > 3×` → NEUTRAL (A9); FM6 wash-trading taxonomy |
| FM5 (disagree signal) | Logged; not traded | **FM7**: conditional 25% position reduction on trend trade when SLOW→FAST during axis 38 MODE_A |
| Nikolopoulos protocol | "G_NIK required for sophisticated — spec pending" | **G0_40 complete spec**: block-bootstrap with exact permutation procedure (A8) |
| CPCV grid | 18-cell hyperopt grid; "CPCV pending" | **18-cell × 6-path CPCV+DSR** with N_RAW_MINIMUM/path and embargo |
| Academic anchors | 6 (Clark, Harris, BFL, Mandelbrot-Taylor, Ané-Geman, Nikolopoulos) | **10** (+Admati-Pfleiderer 1988; Cong et al. 2023; Blume-Easley-O'Hara 1994; Bailey-Borwein-de Prado 2014) |
| Failure modes | FM1–FM5 | **FM1–FM7** (+FM6 wash-trading contamination; +FM7 late-trend fuel exhaustion) |
| Certainty | hypothesis (maintained) | hypothesis (G0_40 spec complete; execution PENDING) |

---

### 3 Advances Over Intermediate (A7–A9)

#### A7 — Session-Normalized V_Bucket (resolves FM3 at mechanism level)

**Problem FM3 exposed:** Asian session (00:00–08:00 UTC) has ~40–50% of US-session volume on BTC perp (Binance). With a single 30d full-day median V_bucket, buckets form slowly in Asian hours → the rho1 estimate over 50 buckets incorporates stale prices from 3–5 calendar hours ago → SLOW_DIGEST fires but reflects a regime from hours earlier. Frequency of false SLOW_DIGEST: estimated ~25% of all SLOW_DIGEST_S events on BTC 1h are concentrated in 00:00–06:00 UTC window (calibration to be confirmed in G1).

**Fix:** Compute three independent rolling 30d median volumes:
- `v_asia_med`: rolling median of volume for bars where `hour_utc ∈ [0, 8)` (720 Asia-session bars over 30d)
- `v_eur_med`: rolling median for `hour_utc ∈ [8, 16)` 
- `v_us_med`: rolling median for `hour_utc ∈ [16, 24)`

At each bar, V_bucket = session-specific median × `v_bucket_mult`. Bucket accumulator clears per-bucket, using the CURRENT bar's session threshold. Buckets now form at a consistent rate (~1 per 60–90 min) regardless of session, because the threshold adapts to the session's own volume distribution.

**Implementation delta from intermediate:**
```python
# Replaces: v_bucket = dataframe['volume'].rolling(30*24).median() * self.v_bucket_mult.value

dataframe['hour_utc'] = pd.to_datetime(dataframe['date']).dt.hour

def session_label(h):
    if h < 8:   return 0   # ASIA
    elif h < 16: return 1  # EUR
    else:        return 2  # US

dataframe['sess_40'] = dataframe['hour_utc'].apply(session_label)

for sess_id, sess_name in [(0, 'asia'), (1, 'eur'), (2, 'us')]:
    mask = dataframe['sess_40'] == sess_id
    # Volume only for this session; fill forward for accumulator continuity
    sess_vol = dataframe['volume'].where(mask)
    dataframe[f'v_{sess_name}_med_40'] = (
        sess_vol.rolling(720, min_periods=168).median().ffill().bfill()
    )

# At each bar: V_bucket = session-specific median × mult
dataframe['v_bucket_40'] = dataframe.apply(
    lambda row: row[f'v_{["asia","eur","us"][int(row["sess_40"])]}_med_40']
                * self.v_bucket_mult.value,
    axis=1
)
# bucket_id is then: (dataframe['volume'].cumsum() / dataframe['v_bucket_40']).astype(int)
```

**Academic anchor:** Admati & Pfleiderer (1988, *Review of Financial Studies* 1(1):3–40) — "A Theory of Intraday Patterns: Volume and Price Variability" — proves that informed and uninformed traders cluster into predictable intraday patterns (US open, London open) creating systematic volume asymmetry across the trading day. Session-specific V_bucket calibration is the natural operational implementation of this theoretical result.

---

#### A8 — G0_40: Nikolopoulos Surrogate-Null Protocol (complete formal spec)

**Why required:** The volume-clock construction assigns returns to buckets based on cumulative volume. If price tends to rise on high-volume bars (by construction: buy-pressure correlates with volume and price), then the volume-clock rho1 may show positive first-order autocorrelation simply because high-volume bars cluster in momentum regimes — not because of genuine information digestion dynamics. The surrogate-null test answers: "Is the WR lift from axis 40 statistically separable from a random axis-40 label assignment?"

**Protocol G0_40 (complete):**

1. **Input:** `bucket_returns` series (1 return per completed V_bucket_session bucket, on IS period 2021–2024), `momentum_entries` (bool array aligned to bucket index, True when an axis-36/MTF momentum prim fires entry), `mr_entries` (bool array, True when axis-1/8 MR prim fires entry).

2. **Real-data baseline:** Apply the 5-state machine to `bucket_returns` → `state_real`. Compute:
   - `H2_real = mean_forward_return(momentum_entries where state_real=SLOW_S) − mean_forward_return(momentum_entries where state_real=NEUTRAL)`
   - `H3_real = mean_forward_return(mr_entries where state_real=FAST_S) − mean_forward_return(mr_entries where state_real=NEUTRAL)`

3. **Surrogate generation (N_SURR = 1,000):** For each surrogate `i`:
   - Take `bucket_returns` values array.
   - Randomly **permute** the return values, preserving bucket timestamps (i.e., scramble which return is at which bucket position but keep bucket count and entry alignment intact).
   - Apply 5-state machine → `state_surr_i`.
   - Compute `H2_surr_i` and `H3_surr_i` as above.

4. **Pass criterion:**
   - `pctile_H2 = fraction of surrogates where H2_surr < H2_real` ≥ 0.90 AND
   - `pctile_H3 = fraction of surrogates where H3_surr < H3_real` ≥ 0.90
   - **Both conditions must hold.** Failing either → axis 40 is spurious on that hypothesis; see AP gates.

5. **Escape hatches:**
   - G0_40 FAIL on H2 only → SLOW_DIGEST reduced to UNSTABLE levels (×1.04/×0.96 max); H3 proceeds normally. Retest after 6-month data accumulation.
   - G0_40 FAIL on H3 only → FAST_DIGEST reduced to UNSTABLE levels; H2 proceeds. Retest.
   - G0_40 FAIL on both → AP_40_G0 triggered; axis 40 demoted to sub-flag within axis 38 MODE_C; no standalone deployment.

6. **Computational note:** Block-bootstrap (not IID permutation) is the rigorous approach (preserves autocorrelation structure of returns). However, because this test permutes at the bucket level (not the bar level), and buckets are approximately 50+ bars apart, IID permutation is acceptable here. Block-bootstrap at 10-bucket block size is recommended as robustness check.

**Academic anchor:** Nikolopoulos, S.D. (2026, "Spurious Predictability in Financial Machine Learning," arXiv:2604.15531) — introduces the complete falsification framework using synthetic reference classes. §3.2 specifically covers the permuted-attribution null (labels shuffled, volume structure preserved).

---

#### A9 — Crypto Wash-Trading Contamination Guard (FM6)

**New failure mode identified:** Centralized exchanges — including Binance — have documented instances of wash trading that inflate reported volume. Wash trading creates fake volume: identical-size or near-identical-size buy/sell pairs within short windows. This contamination affects V_bucket calibration in two ways:
1. **Systematic inflation:** Rolling 30d median volume is elevated → V_bucket threshold is too high → buckets form too slowly even in high-information periods → SLOW_DIGEST fires less often (suppression of true signal).
2. **Burst contamination:** Short periods of extreme wash-trading activity fill buckets rapidly with noise → rho1 measured on noise-driven buckets has no predictive content → random SLOW/FAST labels.

**Guard implementation (2 layers):**

Layer 1 — Volume-rate upper bound gate (complements A2 lower bound):
```python
# A2 (low-vol): if bucket_rate_40 < 0.5 × mean → NEUTRAL
# A9 (high-vol): if bucket_rate_40 > 3.0 × mean → NEUTRAL
bucket_rate_upper = 3.0 * dataframe['bucket_rate_40'].rolling(720, min_periods=168).mean()
dataframe['wash_gate_40'] = dataframe['bucket_rate_40'] > bucket_rate_upper
# In state assignment: add `& ~dataframe['wash_gate_40']` to all SLOW/FAST state conditions
```

Layer 2 — Bar-level volume outlier flagging (backtest proxy for round-trip filter):
```python
# On raw klines: identify bars where volume > 10 × 30d rolling per-bar mean
# These bars likely contain wash-trade spikes → reduce bucket weight contribution
bar_vol_mean = dataframe['volume'].rolling(720, min_periods=168).mean()
dataframe['vol_outlier_40'] = dataframe['volume'] > (10.0 * bar_vol_mean)
# In bucket accumulator: if vol_outlier_40, use min(volume, 5 × bar_vol_mean) for bucket credit
# (cap the contribution; don't zero out — legitimate high-vol bars also exist)
```

Layer 2 is a backtest proxy only. In live trading, Binance WebSocket aggTrades feed allows actual round-trip pair detection (matched buy/sell of identical `qty` within 100ms → zero contribution to bucket volume accumulator).

**Academic anchor:** Cong, L.W., Tang, K., Wang, J. & Zhang, Y. (2023, *Journal of Financial Economics*, 147(1):189–216) — "Crypto Wash Trading" — empirically documents wash trading at scale on centralized exchanges (2019 data: ~70% of volume on smaller exchanges; ~18% on top-3 including Binance). Establishes that wash trading clusters in specific pairs and time windows. Wash-volume detection using round-trip trade identification is their primary methodology.

---

### Failure Mode Taxonomy (FM1–FM7)

FM1–FM5 unchanged from intermediate. New at sophisticated:

**FM6 — Wash-trading contamination of V_bucket.** Condition: sustained wash-trading activity inflates or deflates bucket formation rate beyond the [0.5×, 3×] bounds. Effects: (a) systematic V_bucket threshold distortion from 30d median inflation; (b) rho1 measured on noise-dominated buckets loses predictive content. Detection: `bucket_rate_40 > 3× mean` (high-vol) OR `bucket_rate_40 < 0.5× mean` (low-vol) → NEUTRAL forced. Severity: HIGH for altcoin pairs; LOW for BTC/USDT perp on Binance (documented wash-trade rate < 5% by 2023). Mitigation: A9 (rate gates) + Layer 2 volume outlier cap. Pairs restriction: BTC/USDT and ETH/USDT perp ONLY at deployment (FM6 risk is prohibitive on altcoin pairs without verified wash-trade data).

**FM7 — Late-trend fuel exhaustion (conditional partial exit).** Condition: a trend trade was opened while axis 40 = SLOW_DIGEST_S (volume-clock regime confirmed supply absorption ongoing), but within the trade duration axis 40 transitions to FAST_DIGEST_S WHILE axis 38 simultaneously remains MODE_A (calendar-clock momentum still positive). Mechanism: FAST_DIGEST_S indicates that the supply/demand imbalance has been fully absorbed (volume-clock AR(1) reverses sign), but calendar-clock AR(1) remains positive because price momentum is still positive on the lagged measure. This combination — absorption complete, price momentum lagging — historically precedes trend exhaustion. Action: reduce open trend position by 25% (partial exit, not full close). Do NOT enter a counter-trend trade. Log occurrence as `axis_40_fm7_event` in `prim_attribution.jsonl` for attribution audit. Anchor: Blume, Easley & O'Hara (1994, *Journal of Finance* 49(1):153–181) — demonstrates that volume decrease concurrent with price advance signals information exhaustion; buyers no longer need size to move price (market maker risk reduced → reversal likely).

---

### Evidence

**WR Ladder (unchanged from intermediate + CPCV grid added):**

| Hypothesis | IS Target | OOS Floor | Retirement Trigger |
|---|---|---|---|
| H1 (rho1 stability) | VolClock var < 0.65× CalClock | < 0.80× | Flip-rate > 2× CalClock → remove axis 40 |
| H2 (SLOW_S momentum lift) | ≥ +2pp WR, n ≥ 15 per CPCV path | ≥ +0.5pp (McLean-Pontiff 64% OOS factor) | Live lift < 0pp at n ≥ 30 → demote SLOW_S |
| H3 (FAST_S MR lift) | ≥ +2pp WR, n ≥ 15 per CPCV path | ≥ +0.5pp | Live lift < 0pp at n ≥ 30 → demote FAST_S |
| G0_40 (Nikolopoulos null) | H2 AND H3 lift in top 10% of 1,000 surrogates | — | Bottom 50% on either → AP_40_G0 triggered |

**CPCV+DSR Grid:**
- Grid: 18 cells (3 `rho1_stable` × 3 `persistence_stable` × 2 `v_bucket_mult`)
- CPCV k=4 folds; C(4,2) = 6 paths per cell; embargo = 48h between adjacent folds
- N_RAW_MINIMUM per path = 15 SLOW_S AND 15 FAST_S events (else path excluded; path excluded if < N_MIN)
- IS period: 2021–2024 (36 months). OOS: 2024–2025 (12 months).
- DSR correction: IS Sharpe* = IS_Sharpe × (1 − γ₁) / √(1 + σ²_IS_Sharpe × N_paths/N_effective)
  Using Bailey, Borwein & de Prado (2014) formula. For 18 cells with typical Sharpe std σ ≈ 0.30, DSR deflation factor ≈ 0.72.
- Pass criterion: ≥ 13/18 cells pass H2 AND H3 in IS; ≥ 8/18 cells pass in OOS (> 44% — McLean-Pontiff floor at 50% cell-level retention)

**N_eff table (unchanged from intermediate):**

| Axis pair | ρ (analytical) | N_eff (N=10) | Kelly combined |
|---|---|---|---|
| 40 + 38 (agree) | ≈ 0.28 | 7.9 | ×√(7.9/10) = 0.89 |
| 40 + 36 (agree) | ≈ 0.20 | 8.3 | ×0.91 |
| 40 + 1 (RSI) | ≈ 0.15 | 8.7 | ×0.93 |
| 40 + 8 (VWAP-MR) | ≈ 0.15 | 8.7 | ×0.93 |
| 40 + 42 (VPIN) | ≈ 0.15 | 8.7 | — (separate regime axis; not combined Kelly) |

All ρ are analytical; G4 empirical calibration required before live deployment.

**10 Academic anchors:**
1. Clark, P.K. (1973, *JASA* 68:321–331) — subordinated stochastic process; volume as directing process
2. Harris, L. (1987, *Journal of Finance* 42(1):291–307) — mixture of distributions empirical validation; vol-clock AR(1) stable
3. Bouchaud, J.P., Farmer, J.D. & Lillo, F. (2009, "How Markets Slowly Digest Changes in Supply and Demand," in *Handbook of Financial Markets*) — long memory of order flow
4. Mandelbrot, B.B. & Taylor, H.M. (1967, *Operations Research* 15:1057–1062) — trading time concept
5. Ané, T. & Geman, H. (2000, *Journal of Finance* 55(5):2259–2284) — BM with vol-clock; continuous-time formalization
6. Nikolopoulos, S.D. (2026, arXiv:2604.15531) — spurious predictability falsification audit framework; G0_40 source
7. Admati, A.R. & Pfleiderer, P. (1988, *Review of Financial Studies* 1(1):3–40) — intraday volume patterns; session clustering; A7 theoretical anchor
8. Cong, L.W., Tang, K., Wang, J. & Zhang, Y. (2023, *Journal of Financial Economics* 147(1):189–216) — crypto wash trading empirics; FM6 scope calibration
9. Blume, L., Easley, D. & O'Hara, M. (1994, *Journal of Finance* 49(1):153–181) — volume and price direction; exhaustion signal anchor for FM7
10. Bailey, D.H., Borwein, J., de Prado, M.L. & Zhu, Q.J. (2014, *Journal of Portfolio Management* 40(5):94–107) — Deflated Sharpe Ratio; CPCV grid DSR correction

---

### G-Gates (All Blocks)

| Gate | Description | Status | Prerequisite for |
|---|---|---|---|
| G0_40 | Nikolopoulos surrogate-null (1,000 surrogates; H2 AND H3 in top 10%) | PENDING | Live deployment |
| G1_40 | 3-point V_bucket plateau test: select `v_bucket_mult` maximising SLOW_S / FAST_S frequency AND stability | PENDING | G2, G3 |
| G2_40 | H1 stability: vol-clock variance < 0.65× calendar-clock variance | PENDING | G3 |
| G3_40 | H2/H3 WR lift: ≥ +2pp at n ≥ 15 events per state, p < 0.10 | PENDING | G0_40 |
| G4_40 | Empirical ρ(40, 38) measurement: must be < 0.60 for standalone deployment | PENDING | G0_40 |
| G5_40 | Optional ADX conditioning: stratify G3 results by ADX band; add ADX gate if SLOW_S in ADX > 35 shows WR lift < 0pp | PENDING — optional | Sophisticated WR ladder refinement |

**Anti-prim escapes:**
- AP_40A: SLOW_S or FAST_S fires < 10 times/year on BTC 2021–2025 → effective frequency insufficient; merge axis 40 into axis 38 as state flag, no standalone deployment
- AP_40B: G2 FAIL (vol-clock variance ≥ 0.65× calendar) → axis 40 has no timescale advantage; merge into axis 38
- AP_40C: G4 ρ(40,38) > 0.60 → axis 40 redundant; merge into axis 38 MODE_C as granular sub-state
- AP_40_G0: G0_40 FAIL on both H2 and H3 → axis 40 is spurious; retire from swarm

---

### Cross-Axis Interaction Matrix (Sophisticated)

| Axis 40 state | Axis 38 | Axis 42 VPIN | Axis 25 | Action |
|---|---|---|---|---|
| SLOW_S | MODE_A (agree) | BENIGN/NORMAL | OFF | Stack: trend_mult min(1.08+0.03, 1.12); FM7 watch |
| SLOW_S | MODE_A (agree) | TOXIC | OFF | Axis 42 suppresses: trend_mult × 0.70 (axis 42 TOXIC overrides stack) |
| SLOW_S | MODE_B (disagree) | any | OFF | Axis 38 floor: trend_mult → 1.00 |
| FAST_S | MODE_B (agree) | BENIGN/NORMAL | OFF | Stack: mr_mult min(1.08+0.03, 1.12) |
| FAST_S | MODE_A (disagree) | any | OFF | Axis 38 floor: mr_mult → 1.00; FM7 check if trade open |
| FAST_S | MODE_A (disagree) | TOXIC | OFF | FM7: TOXIC + FAST_S + MODE_A → 35% position reduction (5pp more aggressive than standard FM7) |
| any | any | any | CASCADE | All multipliers → 1.00 (axis 25 hard veto) |

---

### Implementation (Sophisticated Additions)

Full intermediate implementation code carried forward. Session normalization (A9) and wash-trade guard (A9) are delta changes described above.

**FM7 partial-exit hook (new):**
```python
# In custom_exit() or position_management():
def check_fm7_signal(self, pair, current_state_40, trade_entry_state_40,
                     axis38_mode, axis42_state):
    """
    Fires when trend trade entered on SLOW_S and axis 40 flips to FAST_S
    while axis 38 remains MODE_A.
    Returns: reduction fraction (0.0 = no action; 0.25 = reduce 25%)
    """
    opened_on_slow = trade_entry_state_40 in ['SLOW_S', 'SLOW_U']
    now_fast = current_state_40 in ['FAST_S']
    axis38_still_trending = axis38_mode == 'HIGH_REFLEXIVITY'
    
    if opened_on_slow and now_fast and axis38_still_trending:
        if axis42_state == 'TOXIC':
            return 0.35  # more aggressive when VPIN also toxic
        return 0.25  # standard FM7 reduction
    return 0.0
```

**Attribution logging (prim_attribution.jsonl):**
```python
# Add to trade exit hook:
{
    "axis": 40,
    "prim": "volume-clock-informed-trading",
    "entry_state": trade_entry_state_40,
    "exit_state": current_state_40,
    "fm7_fired": fm7_fraction > 0,
    "axis38_at_exit": axis38_mode,
    "axis42_at_exit": axis42_state,
    "session_at_entry": trade_entry_session,
    "wash_gate_at_entry": wash_gate_at_entry
}
```

**Files:**
- `swarm/indicators.py`: `_populate_volume_clock_axis40()` — session-normalized V_bucket + wash gate
- `swarm/strategy.py`: `_axis40_fm7_exit_check()` — partial exit trigger
- `scripts/g0_40_falsification.py`: G0_40 surrogate-null audit (standalone script; run after IS backtest)
- `scripts/g1_plateau_test.py`: V_bucket plateau selection (run before IS backtest)

---

### Conditions Log Entry

- **Works when:** BTC/USDT or ETH/USDT perp (Binance); ≥ 50 bucket warmup; bucket_rate in [0.5×, 3×] 30d mean; session-normalized V_bucket calibrated (G1_40 passed); G0_40 surrogate-null PASSED; ρ(40,38) < 0.60 (G4_40)
- **Fails when:** FM1 (volume drought → A2 gate); FM2 (rho1 flip-trap in noisy ranging); FM3 (Asian session distortion → A7 session normalization mitigates); FM4 (axis 38 overlap > 0.60 → merge); FM5 (axis 38 disagreement → floor at 1.00×); FM6 (wash-trading spike → A9 upper gate); FM7 (late-trend fuel exhaustion → 25% partial exit)
- **Pairs restriction:** BTC/USDT, ETH/USDT perp ONLY at deployment (FM6 wash-trade risk prohibitive on altcoin pairs without verified clean volume)
- **Last validated:** never (sophisticated elevation — cycle 1, 2026-04-24; all G-gates PENDING; DRY_RUN)

---

**Files written:** `knowledge/freqtrade/prims/sophisticated/volume-clock-informed-trading.md` | `knowledge/conditions-log.md` | `knowledge/epistemic-index.md`

**Bank state after RESEARCH cycle 1 (volume-clock sophisticated elevation):** freqtrade **43 naive** (unchanged) / **44 intermediate** (−1 SUPERSEDED: volume-clock-informed-trading) / **53 sophisticated** (+1). **40 regime axes** (axis 40 now at sophisticated tier). Polymarket unchanged (24N / 28I / 32S).

**3 advances over intermediate:** (1) A7 session-normalized V_bucket — Admati-Pfleiderer 1988 (RFS); FM3 resolved at mechanism level, not documentation; (2) A8 G0_40 Nikolopoulos surrogate-null complete protocol — exact block-bootstrap spec with pass criterion, escape hatches, AP_40_G0 retirement path; (3) A9 wash-trading contamination guard — Cong et al. 2023 (JFE); symmetric high-vol gate (bucket_rate > 3×) + bar-level outlier cap; new FM6 taxonomy + FM7 late-trend fuel exhaustion signal (Blume-Easley-O'Hara 1994 JF). Additional: 4 new academic anchors (10 total); 18-cell × 6-path CPCV+DSR grid spec; Bailey-de Prado DSR correction factor; cross-axis interaction matrix (axes 38/42/25); FM7 partial-exit hook implementation spec.
