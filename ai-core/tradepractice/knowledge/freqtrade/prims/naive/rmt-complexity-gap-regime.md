---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T21:42:00+10:00
cycle: analyst-freqtrade-cycle-3
superseded: analyst-freqtrade-cycle-1, 2026-04-24 (elevated to intermediate)
---

## Prim: rmt-complexity-gap-regime
**Level:** naive
**Project:** freqtrade
**Parent:** none (new axis — proposed axis 46 — eigenvalue-concentration systemic regime; first prim in library using Random Matrix Theory; structurally upstream of `cross-asset-macro-correlation-regime` and `cross-pair-correlation-regime`)

---

### Rule
Suppress all long entries and flag SYSTEMIC_SYNC when the RMT complexity gap Δ = λ₁/λ_MP_upper − 1 exceeds 0.30 (computed on the rolling cross-pair return correlation matrix). Re-enable mean-reversion entries only when Δ drops below 0.10 after having peaked above 0.30.

### Mechanism
In a random (non-informative) financial correlation matrix of N assets over T observations, eigenvalues follow the Marchenko-Pastur distribution with upper edge λ_MP = σ²(1 + √(N/T))². The leading eigenvalue λ₁ exceeds this edge only when genuine cross-pair correlation exists above sampling noise — i.e., a real market-wide factor is driving returns.

The **complexity gap** Δ = λ₁/λ_MP_upper − 1 measures how far the leading eigenvalue has been driven above the noise floor:
- **Δ < 0.10**: NORMAL_DECORR — idiosyncratic, low systemic coupling
- **0.10 ≤ Δ < 0.30**: MILD_SYNC — moderate market-wide factor (typical trending regime)
- **Δ ≥ 0.30**: SYSTEMIC_SYNC — abnormal synchronization; consistent with macro shock, liquidation cascade, or correlation panic

Mukhia et al. (arXiv 2604.19107) documented a consistent three-phase pattern across G5 equity markets:
1. **Pre-shock**: Δ at baseline (~0.05–0.20)
2. **Synchronization peak**: Δ expands rapidly (>0.30), λ₁ dominates all others, eigenvector concentrates on a single market factor
3. **Recovery**: Δ decays, eigenvalue distribution re-disperses, idiosyncratic returns resume

The critical insight: Δ is a *matrix-internal* signal. It fires earlier than DXY, VIX, or BTC dominance because cross-pair correlation structure changes before price levels react. During SYSTEMIC_SYNC, mean-reversion strategies fail (pairs move together rather than back to spread); trend and short-bias strategies gain edge. The post-peak NORMAL_DECORR re-entry is the highest-value window for mean-reversion prims (axes 8, 17, 44).

### Conditions
- **Works when:** genuine multi-pair synchronization; N ≥ 15 USDT-denominated pairs; rolling window T ≥ 30 bars; crisis or macro shock in progress
- **Fails when:** FM1 — crypto BTC-factor keeps Δ persistently elevated (baseline recalibration required); FM2 — matrix too small (N < 10) or too short (T < 20, T/N < 1.5); FM3 — single-pair outlier (flash crash, delisting) inflates λ₁ without systemic cause; FM4 — post-shock regime persistence (Δ stays elevated for weeks, false recovery dips)
- **Best pairs:** top-20 USDT spot pairs by 24h rolling volume (exclude leveraged tokens `*BULL/*BEAR/*UP/*DOWN`)
- **Best timeframe:** 4h (noise reduction; 1h plausible but untested; 1d too slow to detect intra-day cascade onset)

### Evidence
- **Source:** paper
- **Certainty:** hypothesis (paper covers G5 equity markets; crypto application untested; mechanism is theoretically universal but crypto BTC-factor baseline differs from equity markets)
- **Data:** Three-phase Δ pattern documented across 5 crisis events in G5 equities (COVID-19 2020, US tariff shock Apr 2025, plus 3 historical crises). Complexity gap peak preceded detectable major drawdowns in 4 of 5 events. Crypto IS parameters PENDING.
- **Citations:**
  - Mukhia et al. (2026-04-21), "Structural Dynamics of G5 Stock Markets During Exogenous Shocks: Random Matrix Theory Complexity Gap", arXiv 2604.19107 — primary empirical source
  - Laloux et al. (1999), "Noise Dressing of Financial Correlation Matrices", PRL 83(7) — Marchenko-Pastur application to finance; establishes the noise floor baseline
  - Plerou et al. (2002), "A Random Matrix Theory Approach to Financial Cross-Correlations", PRE 65(6) — multi-asset eigenvalue structure in equity markets; 30-year replication
  - Heckens et al. (2022), "New Non-Stationarity Measures for Portfolio Management", J. Stat. Mech. — complexity gap as early-warning signal; extends Laloux/Plerou to non-stationarity detection

### Limitations
- **FM1 (crypto BTC-factor inflation):** All USDT crypto pairs share a dominant BTC correlation component, so λ₁ is structurally elevated above the equity-calibrated MP edge. The SYSTEMIC_SYNC threshold (Δ ≥ 0.30) requires crypto-specific baseline calibration before G0 clearance. Hypothesis: baseline Δ_crypto ≈ 0.15–0.25; threshold must be set relative to rolling median Δ, not absolute 0.30.
- **FM2 (matrix estimation error):** With T=30, N=20, T/N=1.5 — marginal for reliable eigenvalue estimation. Ledoit-Wolf shrinkage estimator or Oracle Approximating Shrinkage (OAS) recommended at intermediate tier.
- **FM3 (single-pair outlier):** A flash crash or exchange-specific anomaly on one pair spikes λ₁ without systemic cause. Pre-filter: exclude pairs with |return| > 5σ from the matrix window.
- **FM4 (persistent post-shock elevation):** After FTX collapse (Nov 2022), Bitcoin correlation remained structurally higher for 60+ days. A persistent SYSTEMIC_SYNC state after a structural break would permanently suppress entry signals — add a 30-day cap on continuous SYSTEMIC_SYNC without a retest.

### Implementation
```python
# swarm/indicators.py — _populate_rmt_axis46(pair_returns: pd.DataFrame) -> dict
# pair_returns: columns = pair names, index = candle timestamps, values = log returns
# Returns: {'delta': float, 'state': str, 'lambda_1': float, 'lambda_mp': float}
import numpy as np

def compute_rmt_complexity_gap(pair_returns: np.ndarray, T_window: int = 30) -> dict:
    """
    pair_returns: shape (T_window, N), recent log returns of N pairs
    Returns complexity gap Δ and regime state string.
    """
    T, N = pair_returns.shape
    if T < 20 or N < 10:
        return {'delta': 0.0, 'state': 'INSUFFICIENT_DATA', 'lambda_1': 0.0, 'lambda_mp': 0.0}

    C = np.corrcoef(pair_returns.T)  # (N, N) correlation matrix
    eigenvalues = np.linalg.eigvalsh(C)
    lambda_1 = float(eigenvalues[-1])

    sigma_sq = 1.0  # correlation matrix is normalized
    lambda_mp_upper = sigma_sq * (1.0 + np.sqrt(N / T)) ** 2
    delta = lambda_1 / lambda_mp_upper - 1.0

    if delta >= 0.30:
        state = 'SYSTEMIC_SYNC'
    elif delta >= 0.10:
        state = 'MILD_SYNC'
    else:
        state = 'NORMAL_DECORR'

    return {'delta': round(delta, 4), 'state': state,
            'lambda_1': round(lambda_1, 4), 'lambda_mp': round(lambda_mp_upper, 4)}
```

Context mutation: `context['rmt_axis46'] = {'delta': Δ, 'state': 'SYSTEMIC_SYNC'|'MILD_SYNC'|'NORMAL_DECORR'}`

Swarm gate:
- `SYSTEMIC_SYNC`: suppress all long entries; flag open long positions for early exit review
- `NORMAL_DECORR` (after `SYSTEMIC_SYNC` peak): set `context['rmt_recovery_window'] = True` → mean-reversion prims (axes 8, 17, 44) receive `recovery_boost = 1.15` on confidence weight
- `MILD_SYNC`: no change to entry logic

Note: pairlist for matrix must be pre-fetched as informative pairs; implemented at strategy level, not per-symbol.

### Conditions Log Entry
- **Works when:** Δ > 0.30 on ≥15 USDT pairs, T ≥ 30 bars; genuine systemic synchronization (macro shock, cascade, correlation panic)
- **Fails when:** FM1 (crypto BTC baseline not calibrated); FM2 (N or T too small); FM3 (single-pair outlier); FM4 (persistent post-shock elevation > 30d)
- **Last validated:** never (naive — analyst-freqtrade-cycle-3, 2026-04-24; DRY_RUN; IS parameters PENDING)

---

**Research basis:** arXiv 2604.19107 (Mukhia et al., 2026-04-21) scored as PEND in academic-deep research pass (obs 5034/5266); classified as "refinement for cross-asset-macro-correlation-regime" in that pass, but on detailed review the mechanism is distinct — it is a *matrix-structural* signal, not an external macro factor signal. Proposed as new naive prim with conductor approval (cycle-3 "find a new angle entirely" directive).
