---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T18:51:35+10:00
cycle: 1
---

---

## Prim: volume-clock-informed-trading
**Level:** naive
**Project:** freqtrade
**Parent:** none (proposed axis 40 — volume-clock information-digest regime)

---

### Rule
Resample 1h OHLCV bars into fixed-volume buckets (V_bucket = 30d rolling median hourly volume). Compute 1-lag return autocorrelation on last 50 completed buckets.
- `rho1_volclock > +0.15` → **SLOW_DIGEST**: trend prims ×1.05, MR prims ×0.95
- `rho1_volclock < −0.15` → **FAST_DIGEST**: MR prims ×1.05, trend prims ×0.95
- `|rho1_volclock| ≤ 0.15` → **NEUTRAL**: no modifier

### Mechanism
Bouchaud-Farmer-Lillo (2009): supply/demand imbalances are absorbed over days of accumulated volume, not minutes of calendar time. Institutional agents split large orders; their participation autocorrelates as a power law in volume-time. On a calendar clock, 1-lag autocorrelation on 1h bars is noisy. On the volume clock, the structure is clean: **SLOW_DIGEST** = imbalance still being digested → momentum prims have edge. **FAST_DIGEST** = imbalance absorbed, price overshot → MR prims have edge.

**Distinction from axis 38 (hawkes-reflexivity-regime):**
- Axis 38 measures whether moves are self-REINFORCING (Hawkes endogenous branching ratio n̂)
- Axis 40 measures whether supply/demand imbalances are still being DIGESTED (BFL long-memory)
- These diverge: a news spike (axis 38 LOW — exogenous) can still show SLOW_DIGEST if institutions are slowly absorbing the book after the spike
- Axis 38 MODE_C uses `ar1_volclock_38` as a fallback when calendar-clock is in NEUTRAL band (axis 38 scoped context only); axis 40 fires as PRIMARY representation regardless of axis 38 state
- Structural ρ(40,38) ≈ 0.25–0.30 (estimated); INDEP_40 gate required before combined deployment

### Conditions
- **Works when:** BTC/ETH perpetuals; 50 completed volume-clock buckets (warmup); stable hourly liquidity
- **Fails when:** NEUTRAL band (majority state; CI ≈ ±0.25 on 50 buckets); volume drought → slow bucket formation; startup warmup < 50 buckets; altcoins with erratic volume
- **Best pairs:** BTC/USDT:USDT primary; ETH/USDT:USDT secondary
- **Best timeframe:** 1h bars input; meta-signal refreshed when new bucket completes (~1h normal conditions)

### Evidence
- **Source:** paper × 5
- **Certainty:** hypothesis — strong theoretical foundation; validated on equity/European exchange data; crypto replication absent from peer-reviewed literature
- **Data:** free — uses existing freqtrade 1h OHLCV volume field; no external API
- **Citations:**
  - Bouchaud, Farmer & Lillo (2009, *Handbook of Financial Markets: Dynamics and Evolution*, ch. 2) — foundational survey; power-law long memory in order flow
  - Bouchaud, Gefen, Potters & Wyart (2004, *Quantitative Finance* 4(2)) — empirical power-law autocorrelation Paris Bourse; 2-year panel
  - Lillo, Mike & Farmer (2005, *Physical Review E* 71(6):066122) — theoretical model; long memory from agent order-splitting heterogeneity
  - Mandelbrot & Taylor (1967, *JASA* 62(317)) — original volume-clock concept (trading time / operational time)
  - Ané & Geman (2000, *Journal of Finance* 55(5)) — volume-clock Gaussianizes log-returns; direct empirical validation

### Limitations
- rho_1 CI ≈ ±0.25 on 50 buckets; NEUTRAL is the majority state; scalars conservative at naive tier
- V_bucket calibration required per pair; 30d rolling median insufficient for altcoins with erratic volume
- All citations are equity/European exchange datasets; no crypto peer-reviewed replication
- Partial overlap with axis 38 MODE_C (non-redundant — different scope and trigger condition); empirical ρ(40,38) required before combined deployment

### Implementation
```python
V_bucket = dataframe['volume'].rolling(30 * 24, min_periods=168).median()
vol_cum = dataframe['volume'].cumsum()
bucket_id_40 = (vol_cum / V_bucket.fillna(method='ffill')).astype(int)
volclock_close_40 = dataframe['close'].groupby(bucket_id_40).transform('last')
volclock_ret_40 = volclock_close_40.pct_change()
dataframe['rho1_volclock_40'] = (
    volclock_ret_40
    .rolling(50, min_periods=30)
    .corr(volclock_ret_40.shift(1))
)
# SLOW_DIGEST > +0.15 → trend ×1.05, MR ×0.95
# FAST_DIGEST < −0.15 → MR ×1.05, trend ×0.95
# NEUTRAL → 1.00×
```
Production note: `groupby().transform('last')` is an approximation. Implement a running volume accumulator in `custom_data` for clean bucket boundaries. V_bucket plateau test: ∈ {0.5×, 1×, 2×} median hourly volume.

### Conditions Log Entry
- Works when: rho1_volclock_40 > +0.15 (SLOW_DIGEST) or < −0.15 (FAST_DIGEST); 50 completed buckets; BTC/ETH; stable liquidity
- Fails when: NEUTRAL band; volume drought; warmup < 50 buckets
- Last validated: never (RESEARCH creation — analyst-freqtrade-cycle-1, 2026-04-24; 5 academic anchors; axis 40 proposed; G_DATA_40 PENDING; DRY_RUN)

---

**Research source:** microstructure/2026-04-24.md candidate 6 (38/50 synthesis score; 9/10 evidence; 9/10 orthogonality)

**Files written:** `knowledge/freqtrade/prims/naive/volume-clock-informed-trading.md` | `knowledge/conditions-log.md` | `knowledge/epistemic-index.md`

**Bank state after cycle 1 (volume-clock new naive):** freqtrade **39 naive** (+1) / **43 intermediate** (unchanged) / **47 sophisticated** (unchanged) — **39 regime axes** (axis 40 proposed; G_DATA_40 PENDING). Polymarket unchanged (29 sophisticated).

**Selection rationale:** All 42 freqtrade intermediate prims have sophisticated counterparts as of this cycle (hawkes/ethena/cdd elevated earlier, lopez-de-prado elevated to intermediate same cycle). The only viable path was a new angle. Volume-clock-informed-trading was chosen over `hlp-vault-counter-flow-regime` (42/50) because: (1) canonical academic grounding — BFL/Ané-Geman/Mandelbrot are foundational microstructure theorists, not vendor write-ups; (2) highest orthogonality score (9/10) to all existing axes by timescale representation; (3) fills a unique orchestration gap — no prim in the library routes the momentum/MR balance using volume-time dynamics as the primary signal; (4) uses only existing freqtrade OHLCV, no new API dependency.
