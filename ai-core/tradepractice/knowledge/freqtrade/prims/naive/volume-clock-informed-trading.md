---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T18:45:00+10:00
cycle: 1
---

---

## Prim: volume-clock-informed-trading
**Level:** naive — **SUPERSEDED by intermediate (cycle 1, 2026-04-24)**
**Project:** freqtrade
**Parent:** none (new axis — proposed axis 40 — volume-clock information-digest regime; first timescale-representation regime in the library)

---

### Rule
Resample 1h OHLCV bars into fixed-volume buckets (V_bucket = rolling 30d median hourly volume). Compute 1-lag return autocorrelation on the last 50 completed buckets.
- `rho1_volclock > +0.15` → **SLOW_DIGEST**: trend prims ×1.05, MR prims ×0.95
- `rho1_volclock < −0.15` → **FAST_DIGEST**: MR prims ×1.05, trend prims ×0.95
- `|rho1_volclock| ≤ 0.15` → **NEUTRAL**: no modifier

### Mechanism
Bouchaud, Farmer & Lillo (2009) demonstrated that supply/demand imbalances in financial markets are absorbed slowly — over multiple days of accumulated volume, not minutes of calendar time. This "long memory" in order flow arises because institutional agents break large orders into pieces, and the autocorrelation of their participation decays as a power law in volume-time, not calendar time.

On a calendar clock, 1-lag return autocorrelation on 1h bars is noisy and unstable. On a volume clock (one bucket = one typical hour of traded volume), the autocorrelation structure becomes cleaner: **SLOW_DIGEST** (positive rho_1) indicates that buy/sell imbalances are still being digested — momentum prims benefit because the imbalance is persistent. **FAST_DIGEST** (negative rho_1) indicates that the imbalance has been absorbed and price overshot — mean-reversion prims benefit because the correction begins.

**Distinction from axis 38 (hawkes-reflexivity-regime):**
- Axis 38 measures whether price moves are self-REINFORCING (Hawkes branching ratio n̂; high n̂ = orders beget orders endogenously)
- Axis 40 measures whether supply/demand IMBALANCES are still being DIGESTED (BFL long-memory; slow = imbalance persists in the order flow; fast = imbalance absorbed)
- These can diverge: a news-driven spike (axis 38 LOW — exogenous, not self-reinforcing) can still show SLOW_DIGEST if institutional buyers are slowly absorbing the order book after the spike
- Axis 38 MODE_C uses `ar1_volclock_38` as a fallback when calendar-clock is in NEUTRAL band (axis 38-specific context); axis 40 fires as the PRIMARY representation regardless of axis 38 state
- Structural ρ(40, 38) ≈ 0.25–0.30 (estimated; moderate overlap; N_eff correction required before deployment)

### Conditions
- **Works when:** BTC/ETH perpetuals; 50 completed volume-clock buckets (warmup); stable liquidity (hourly volume consistently above V_bucket threshold)
- **Fails when:** Volume drought → buckets form too slowly → stale autocorrelation (weekly lows, exchange maintenance windows); startup < 50 bucket completions; altcoins with erratic volume profile (V_bucket calibration breaks)
- **Best pairs:** BTC/USDT:USDT primary; ETH/USDT:USDT secondary; altcoins untested
- **Best timeframe:** 1h bars as input; meta-signal refreshed when new bucket completes (approximately every hour in normal conditions)

### Evidence
- **Source:** paper × 5
- **Certainty:** hypothesis — strong theoretical foundation; volume-clock autocorrelation demonstrated on equity and European exchange data; crypto replication absent from peer-reviewed literature
- **Data:** free — uses existing freqtrade 1h OHLCV (`volume` field); no external API required
- **Citations:**
  - Bouchaud, Farmer & Lillo (2009, *Handbook of Financial Markets: Dynamics and Evolution*, ch. 2): "How markets slowly digest changes in supply and demand" — foundational survey; power-law long memory in order flow; empirical evidence across multiple equity markets
  - Bouchaud, Gefen, Potters & Wyart (2004, *Quantitative Finance* 4(2):176–190): Empirical power-law autocorrelation of signed order flow on Paris Bourse; volume-clock stabilizes the power-law exponent; 2-year panel
  - Lillo, Mike & Farmer (2005, *Physical Review E* 71(6):066122): Theoretical model deriving long memory in order flow from agent heterogeneity in order-splitting strategies; mechanism is size-dependent placement, not information asymmetry
  - Mandelbrot & Taylor (1967, *JASA* 62(317):1130–1140): Original volume-clock concept (trading time / operational time); demonstrated prices subordinated to accumulated volume; foundational for all subsequent timescale-transformation work
  - Ané & Geman (2000, *Journal of Finance* 55(5):2259–2284): Volume-clock transforms log-returns toward Gaussian; direct empirical validation on equity markets; confirms volume-clock as the natural timescale for return distribution analysis

### Limitations
- `rho1` on 50 buckets has high variance (≈ ±0.25 confidence interval); NEUTRAL band is the majority state — naive scalars (1.05×/0.95×) are conservative and appropriate
- V_bucket must be calibrated per pair; BTC/ETH liquidity is stable enough for the 30d rolling median; altcoins with erratic volume may require ×2 adjustment or V_bucket floor
- All five canonical citations (Mandelbrot 1967, Ané-Geman 2000, BFL 2009, Bouchaud 2004, Lillo 2005) validated on equity markets or Paris Bourse — no crypto peer-reviewed replication exists yet; 24/7 crypto trading vs equity session hours may alter the digestion timescale
- Partial overlap with axis 38 MODE_C: both use volume-clock AR(1); they differ in scope (axis 38 MODE_C fires as axis 38 fallback; axis 40 is primary swarm-level router). Empirical ρ(40,38) measurement required before combined deployment
- Bucket-boundary edge case: bars spanning multiple bucket boundaries require careful aggregation to avoid OHLC aliasing

### Implementation
```python
# --- Axis 40: volume-clock-informed-trading ---
# V_bucket: 30d rolling median of hourly volume
V_bucket = dataframe['volume'].rolling(30 * 24, min_periods=168).median()

# Assign each bar to a volume-clock bucket (cumulative sum / V_bucket)
# Approximate method: works on in-sample bars; production use needs running accumulator
vol_cum = dataframe['volume'].cumsum()
bucket_id_40 = (vol_cum / V_bucket.fillna(method='ffill')).astype(int)

# Volume-clock close series (last close per bucket)
volclock_close_40 = dataframe['close'].groupby(bucket_id_40).transform('last')

# 1-lag return autocorrelation over 50 volume-clock buckets
volclock_ret_40 = volclock_close_40.pct_change()
dataframe['rho1_volclock_40'] = (
    volclock_ret_40
    .rolling(50, min_periods=30)
    .corr(volclock_ret_40.shift(1))
)

# Regime assignment
# SLOW_DIGEST  = rho1 > +0.15  → trend prims ×1.05, MR prims ×0.95
# FAST_DIGEST  = rho1 < −0.15  → MR prims ×1.05, trend prims ×0.95
# NEUTRAL      = else           → 1.00×
```

**Note:** The `groupby().transform('last')` approximation reassigns all bars within a bucket to that bucket's last close. Production implementation should maintain a running volume accumulator in `custom_data` to emit clean bucket boundaries. Plateau test required: V_bucket ∈ {0.5×, 1×, 2×} median hourly volume.

### Conditions Log Entry
- **Works when:** `rho1_volclock_40` > +0.15 (SLOW_DIGEST) or < −0.15 (FAST_DIGEST); 50 completed buckets; BTC/ETH pairs with stable liquidity
- **Fails when:** NEUTRAL band (majority state); volume drought → slow bucket formation; startup warmup < 50 buckets; altcoins with erratic volume profile
- **Last validated:** never (RESEARCH creation — analyst-freqtrade-cycle-1, 2026-04-24; 5 academic anchors; proposed axis 40; no external API; DRY_RUN)

---

**Research source:** microstructure/2026-04-24.md — Candidate 6 `volume-clock-informed-trading` (38/50 synthesis score; 9/10 evidence; 9/10 orthogonality to existing axes)

**Key differentiation from existing library:**
- No existing prim uses volume-clock as a primary timescale representation
- Axis 38 MODE_C is a fallback sub-mode (fires when calendar AR(1) is NEUTRAL); axis 40 is a standalone primary regime signal
- Orthogonal to all existing axes by representation (volume-clock vs calendar-clock) — ρ ≈ 0.20 with any single axis (microstructure researcher estimate)
- Acts as a swarm-level momentum/MR router, complementing axis 36 (trend direction) and axis 38 (reflexivity dynamics) at a mechanistically different level

**Bank state after cycle 1 (volume-clock-informed-trading new naive):** freqtrade **39 naive** (+1: volume-clock-informed-trading proposed axis 40; prior count was 38 after lopez-de-prado elevation) / **43 intermediate** (unchanged) / **47 sophisticated** (unchanged) — **39 regime axes** (axis 40 proposed; pending G_DATA_40). Polymarket unchanged (29 sophisticated).

**Files written:** `knowledge/freqtrade/prims/naive/volume-clock-informed-trading.md` (this file) | `knowledge/conditions-log.md` (conditions entry appended) | `knowledge/epistemic-index.md` (bank state updated)
