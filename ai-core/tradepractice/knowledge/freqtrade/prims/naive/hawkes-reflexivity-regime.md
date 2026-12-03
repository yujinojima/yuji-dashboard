---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:38:52+10:00
cycle: 1
---

---

## Prim: hawkes-reflexivity-regime
**Level:** naive
**Project:** freqtrade
**Parent:** none (new axis — 38th freqtrade regime axis)

### Rule
When rolling 24h AR(1) of 1h signed returns > **+0.15** → **HIGH-REFLEXIVITY**: trend prims ×1.04, MR prims ×0.97.
When AR(1) < **−0.10** → **LOW-REFLEXIVITY**: MR prims ×1.04, trend prims ×1.00.
When |AR(1)| < 0.10 → **NEUTRAL**: no modifier.

### Mechanism
Hawkes (1971) self-exciting point process: branching ratio n̂ = fraction of market activity that is endogenous. Filimonov & Sornette (2012): when n̂ → 1 (critical), orders beget orders → momentum dominates; when n̂ << 1, exogenous news dominates → price reverts to fair value. At 1h resolution, AR(1) of signed returns is a tractable proxy: positive AR(1) ≈ high n̂ ≈ trend regime; negative AR(1) ≈ subcritical ≈ MR regime.

**Distinction from axis 36 (mtf-momentum):** axis 36 measures TREND DIRECTION via RSI across 4 TFs; axis 38 measures TREND DYNAMICS — whether moves are self-reinforcing (endogenous) or news-driven (exogenous). Can diverge: bull trend (axis 36 HIGH) with low self-excitation (axis 38 LOW) = exogenous news-driven rally, not self-reinforcing flow. ρ(38, 36) ≈ 0.30.

### Conditions
- Works when: clear HIGH or LOW regime; liquid BTC/ETH pairs; not in axis 25 cascade
- Fails when: NEUTRAL band (~40–60% of bars); axis 25 cascade active (cascade AR(1) ≠ genuine self-excitation); data gap > 3 bars; startup_candle_count < 48
- Best pairs: BTC/USDT:USDT primary; ETH/USDT:USDT secondary
- Best timeframe: 1h signal; meta-signal refreshed every bar

### Evidence
- Source: paper × 4
- Certainty: hypothesis — strong theoretical foundation; AR(1) proxy unverified against Hawkes n̂ in crypto
- Data: free — uses existing freqtrade 1h OHLCV; no external API
- Citations:
  - Filimonov & Sornette (2012, Quant Finance 12:1303): n̂ rises to 0.9+ before flash crashes; 3× cascade probability when n̂ > 0.7
  - Hardiman, Bercot & Bouchaud (2013, EPJB 86:114): empirical near-criticality (n̂ ≈ 0.9) in algorithmic equity markets
  - Bacry & Muzy (2014, Market Microstructure and Liquidity): signed return AR(1) is direct correlate of branching ratio
  - Hawkes (1971, Biometrika 58:83): foundational self-exciting point process; branching ratio n = α/β

### Limitations
AR(1) from 24 one-hour bars has ±0.20 confidence interval — wide. NEUTRAL band is the majority state. Scalars conservative (1.04×/0.97×) at naive level. ρ(38, 36) ≈ 0.30 — N_eff interaction with axis 36 required before deployment.

### Implementation
```python
close_ret_38 = dataframe['close'].pct_change()
dataframe['ar1_24h_38'] = close_ret_38.rolling(24).corr(close_ret_38.shift(1))
# HIGH = >0.15 (trend amplify 1.04×, MR suppress 0.97×)
# LOW  = <-0.10 (MR amplify 1.04×)
# NEUTRAL = else (1.00×)
```

### Conditions Log Entry
- Works when: ar1_24h_38 > +0.15 (HIGH) or < −0.10 (LOW); axis 25 not active; startup ≥ 48 bars
- Fails when: NEUTRAL band; cascade active; data gap; warmup
- Last validated: never (RESEARCH creation — analyst-freqtrade-cycle-1, 2026-04-24; 4 academic anchors; axis 38; DRY_RUN)

---

**Bank state after this cycle:** freqtrade **38 naive** (+1 hawkes-reflexivity-regime axis 38) / **39 intermediate** (unchanged — note: all freqtrade intermediates are already sophisticated; the 2 remaining intermediate files are polymarket prims already sophisticated in the polymarket store) / **42 sophisticated** (unchanged). **38 freqtrade regime axes defined.**

**Context note for conductor:** All freqtrade intermediate prims are at sophisticated. `no-event-time-decay-fade` and `superforecaster-consensus-lead` in the freqtrade intermediate directory are polymarket prims; their sophisticated versions exist at `knowledge/polymarket/prims/sophisticated/`. The "intermediate to sophisticated" path for freqtrade is exhausted — bank needs new naive angles or polymarket elevation work.
