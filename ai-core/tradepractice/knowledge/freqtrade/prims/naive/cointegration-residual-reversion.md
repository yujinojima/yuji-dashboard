---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:04:47+10:00
cycle: 1
---

---

## Prim: cointegration-residual-reversion
**Level:** naive
**Project:** freqtrade
**Parent:** none (new mechanism class — 41st freqtrade naive prim)

### Rule
When BTC/ETH (or BTC/BNB, ETH/BNB) OLS residual z-score diverges beyond ±2.33σ AND Engle-Granger cointegration test passes (p ≤ 0.05, rolling 90-day window): fade the divergence. Long underperformer, short outperformer. Exit at |z| ≤ 0.50σ. Stop at |z| ≥ 4.00σ.

### Mechanism
Cointegrated assets share a stationary long-run equilibrium. When the OLS residual (spread) deviates from that equilibrium, mean reversion is statistically expected. ADF p ≤ 0.05 is a falsifiable entry criterion — if the residual is non-stationary, the pair has structurally drifted and the trade is suppressed. The 2.33σ entry threshold exploits only extreme dislocations (99th-percentile z).

**Gap filled:** Library has correlation-based (`cross-pair-correlation-regime`), semantic-embedding (`semantic-correlation-pair-trade`), and OU-optimal-stopping candidates — but **zero prims using Engle-Granger statistical stationarity**. This is a mechanistically distinct edge: the pair is *bound* by a long-run equilibrium rather than merely correlated.

### Conditions
- Works when: BTC/ETH; cointegration p ≤ 0.05 on rolling 90d; |z| > 2.33; axis 25 OFF; funding not extreme
- Fails when: cointegration breakdown (p > 0.05 → no trade); trending narrative decoupling; ETH/BTC structural divergence during halving cycles; extreme perp funding consumes spread edge
- Best pairs: BTC/USDT + ETH/USDT (historically cointegrated 2019–2024); BTC/BNB secondary
- Best timeframe: 1h–4h (equity source uses 10-min; crypto needs higher TF to suppress microstructure noise on ADF test)

### Evidence
- **Source:** backtest (QuantConnect community tutorial, staff-curated / Quantpedia-backed)
- **Certainty:** hypothesis (equity backtest only; no crypto replication)
- **Data:** Jan 2013–Dec 2016, 20 US banking stocks, 190 pairs: CAGR 26.9%, **Sharpe 3.01**, Beta 0.232
- **Citation:** https://www.quantconnect.com/tutorials/strategy-library/intraday-dynamic-pairs-trading-using-correlation-and-cointegration-approach
- **Academic anchor:** Engle & Granger (1987, *Econometrica* 55(2):251–276)

### Limitations
1. Equity backtest (US banking 2013–2016) → crypto transfer unvalidated; BTC/ETH cointegration breaks during narrative decoupling events
2. Funding cost on two perp legs may consume spread edge in long cointegration episodes
3. Cointegration is regime-dependent — rolling 90d window detects yesterday's pair; must re-validate weekly
4. Stop at 4σ bounds maximum loss ≈ 1.67× entry deviation; extreme crypto dislocations can blow past before reverting

### Implementation
```python
from statsmodels.tsa.stattools import coint
from scipy import stats

def compute_cointegration_zscore(close_a, close_b, lookback=90*24):
    _, pvalue, _ = coint(close_a[-lookback:], close_b[-lookback:])
    if pvalue > 0.05:
        return 0.0, pvalue, 1.0  # suppress — not cointegrated
    slope, intercept, *_ = stats.linregress(close_b[-lookback:], close_a[-lookback:])
    residuals = close_a[-lookback:] - (slope * close_b[-lookback:] + intercept)
    z = (residuals.iloc[-1] - residuals.mean()) / residuals.std()
    return z, pvalue, slope

# Entry: z < -2.33 → long A/short B; z > +2.33 → short A/long B
# Exit:  |z| < 0.50
# Stop:  |z| > 4.00
```
File: new strategy or `informative_pairs` extension. Use `informative_pairs` to inject second asset's 1h OHLCV. Hedge ratio β determines relative position sizing.

### Conditions Log Entry
- Works when: BTC/ETH or BTC/BNB; p ≤ 0.05 on rolling 90d; |z| > 2.33; axis 25 OFF
- Fails when: cointegration breakdown; narrative decoupling; extreme funding
- Last validated: never (naive — cycle 1, 2026-04-24; QC equity Sharpe 3.01; DRY_RUN; pending crypto ADF backtest on BTC/ETH 1h 2020–2024)

---

**Bank state after cycle 1:** freqtrade **41 naive** (+1: cointegration-residual-reversion) / **43 intermediate** / **48 sophisticated** (including `lopez-de-prado-meta-labelling` elevated to sophisticated earlier in cycle 1). **39 regime axes** (unchanged).

**Note on cycle 1 complete arc:** `lopez-de-prado-meta-labelling` was elevated naive → intermediate → sophisticated in cycle 1 sub-tasks (timestamps 18:30–18:32); all files, conditions log entries, and epistemic index updates exist on disk. Conductor's opening "47 sophisticated" count was pre-cycle.
