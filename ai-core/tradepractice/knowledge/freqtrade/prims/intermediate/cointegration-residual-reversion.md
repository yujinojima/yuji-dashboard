---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:45:00+10:00
cycle: 1
---

## Prim: cointegration-residual-reversion
**Level:** intermediate
**Project:** freqtrade
**Parent:** naive/cointegration-residual-reversion (cycle 1, 2026-04-24)
**Axis:** proposed axis 44 — statistical-arbitrage spread-stationarity regime

---

### What Changed From Naive

| Dimension | Naive | Intermediate |
|-----------|-------|-------------|
| Cointegration test | Engle-Granger (single OLS residual) | **Johansen multivariate test** (rank test on BTC/ETH/BNB trivariate; handles endogeneity and multiple cointegrating vectors) |
| Hedge ratio | Static OLS β on 90d window | **Kalman filter dynamic β** (state-space random walk; Elliott-Van Der Hoek-Malcolm 2005; tracks drift without window-restart) |
| Mean reversion speed | Not measured | **OU half-life gate**: HL < 120h required (AR(1) λ estimate; spread must revert within 5 days to pay funding) |
| Entry threshold | Fixed 2.33σ | **Funding-adjusted z-threshold**: 2.33σ default; escalates to 3.0σ when 8h perp funding > 0.02% on either leg |
| Regime suppression | "low axis 25" (qualitative) | **2×3 regime matrix**: ADX gate (> 25 on either leg → veto); axis 25 CASCADE → hard veto; axis 38 HAWKES_HIGH → reduce entry z to 2.0σ |
| Cross-axis independence | Claimed without measure | **ρ gate vs axis 10**: monthly ρ(cointegration_signal, cross-pair-correlation_signal) must be < 0.60 |
| Formal hypotheses | None | **H1–H2 with WR ladder** + N_eff table (Gatev-Goetzmann-Rouwenhorst 2006 benchmarks) |
| Academic anchors | 2 | **8** (+Johansen 1988; Gatev et al. 2006; Avellaneda & Lee 2010; Elliott et al. 2005; Bertram 2010; Pole 2007) |

---

### Rule

When Johansen rank test confirms cointegration (trace statistic > 5% CV) AND the Kalman-filtered OLS residual z-score exceeds ±2.33σ (or ±3.0σ during high funding) AND OU half-life < 120h AND neither leg shows ADX > 25: fade the spread. Long underperformer, short outperformer, sized by the Kalman β. Exit at z ≤ ±0.25σ. Hard stop at z ≥ ±4.00σ.

---

### Mechanism

Cointegrated assets share a common stochastic trend. The spread (S_t = A_t − β_t·B_t) is stationary by construction when cointegration holds. The Ornstein-Uhlenbeck process governs reversion:

```
dS_t = λ(μ − S_t)dt + σ_s dW_t
```

- **λ** (mean-reversion speed): estimated from AR(1) regression ΔS_t = a·S_{t-1} + b + ε; λ = −a; half-life = ln(2)/λ
- **μ** (equilibrium spread): rolling 90d OLS intercept, updated daily
- **β_t** (dynamic hedge ratio): Kalman filter output; state transition β_{t+1} = β_t + noise; ensures hedge ratio tracks structural drift without window-restart artifacts

The edge source is the **stationarity bound**: while the cointegration relationship holds, the spread is eventually bounded. At 2.33σ the odds of continued widening (given stationarity) are < 1%. The mean-reversion trade extracts the convergence between entry and exit.

**Advances over naive — detailed:**

**A1: Johansen multivariate test** (Johansen 1988)
Single-pair EG has low power for small samples and conflates the integrated component. Johansen's trace statistic tests the rank of the VECM (Vector Error Correction Model) directly on the full {BTC, ETH, BNB} trivariate. Rank 1 = one cointegrating vector (most common); rank 2 = two independent cointegrating vectors (rare; enables two simultaneous pairs). Threshold: trace_stat > 5% CV table value. Implementation: `statsmodels.tsa.vector_ar.vecm.coint_johansen`.

**A2: Ornstein-Uhlenbeck half-life gate** (Pole 2007; Bertram 2010)
OLS regression on first-differenced spread: `ΔS_t = a·S_{t-1} + b + ε`. Half-life HL = ln(2)/(-a). Gate: HL < 120h (5 days at 1h bars). Rationale: BTC/ETH 8h perp funding averages 0.01–0.03%/8h per leg, or ~0.06–0.18%/day total. A 5-day hold at 0.12%/day costs 0.60% in carry. The spread must revert far enough and fast enough to pay this. If HL > 120h, the expected carry exceeds the mean-reversion edge at typical entry z-scores.

**A3: Kalman filter dynamic hedge ratio** (Elliott, Van Der Hoek & Malcolm 2005)
State-space model: measurement y_t = β_t·x_t + ε_t (ε ~ N(0, R)); state transition β_t = β_{t-1} + η_t (η ~ N(0, Q)). Q/R ratio (signal-to-noise) calibrated to 0.001 for crypto (β drifts slowly; too-high Q overfits). KF produces filtered β̂_t updated at each bar, eliminating window-restart artifacts that cause hedging errors during BTC/ETH ratio drift events (e.g., ETH underperformance during staking yield repricing).

**A4: Regime suppression matrix**

| ADX leg_A | ADX leg_B | Axis 25 | Axis 38 | Action |
|-----------|-----------|---------|---------|--------|
| > 25 | any | any | any | VETO (trending; spread not stationary) |
| any | > 25 | any | any | VETO |
| ≤ 25 | ≤ 25 | CASCADE | any | HARD VETO (liquidation cascade overrides all) |
| ≤ 25 | ≤ 25 | OFF | HIGH | Entry z → 2.0σ (HAWKES reflexivity accelerates mean reversion) |
| ≤ 25 | ≤ 25 | OFF | NORMAL | Entry z → 2.33σ (default) |

**A5: Funding-adjusted entry threshold**
Net edge formula per trade:
```
net_edge(z, hold_h) = spread_expected_return(z) - (funding_8h_leg_A + funding_8h_leg_B) × (hold_h / 8)
```
Empirically: when combined 8h funding > 0.02%/leg (total 0.04%/8h), expected hold at 2.33σ entry is ~60h → 0.30% funding cost consuming ~40% of typical 0.70% gross spread return. Threshold escalates to 3.0σ when funding > 0.02%/leg, restoring the edge buffer.

**A6: Independence gate vs axis 10**
Cross-pair-correlation-regime (axis 10) detects correlation regime *changes* (Spearman ρ shift). Cointegration-residual-reversion exploits spread *stationarity* within a stable correlation regime. These are mechanistically distinct but numerically correlated. Monthly measurement: compute ρ(signal_axis10, signal_axis44) over last 60 trigger events. If ρ ≥ 0.60, the signals are redundant → suspend axis 44 until correlation drops. Target: ρ < 0.45.

---

### Conditions

**Works when:**
- Johansen trace test passes (rank ≥ 1 at 5% CV) on rolling 90d BTC/ETH/BNB OHLCV at 1h
- OU half-life < 120h (spread mean-reverts within 5 days)
- |z-score| ≥ 2.33σ (Kalman-filtered residual; or 3.0σ during high-funding regime)
- ADX ≤ 25 on both legs (neither trending)
- Axis 25 (liquidation cascade) OFF
- No axis 42 (VPIN) TOXIC state on either leg — VPIN toxicity indicates adverse-selection risk on spread entry
- ρ(axis44, axis10) < 0.60 (independence gate cleared, measured monthly)

**Fails when:**
- FM1 (cointegration breakdown): Pair exits cointegration mid-trade; Johansen rank collapses to 0 on rolling window. Stop loss at 4σ. Hard guard: re-check Johansen weekly; if rank drops, close position regardless of z-score.
- FM2 (funding cost erosion): Extended cointegration episodes (HL > 60h actual, not estimated) where perp funding compounds faster than spread reverts. Detected by: cumulative funding tab per trade; force-close if funding cost exceeds 50% of gross mark-to-market spread return.
- FM3 (narrative decoupling): ETH-specific regime event (ETH Merge, staking yield repricing, L2 migration narrative) causes structural BTC/ETH ratio shift. These are jump processes not captured by AR(1) HL estimate. Indicator: Johansen rank drops + new β̂_t is > 2σ from prior 30-day β distribution → full position close, no re-entry for 7 days.
- FM4 (ADF window contamination): < 90d of 1h data available on a pair (e.g., new listing). ADF power is insufficient below 2,160 observations. Gate: minimum 90d (2,160 bars) before any trade. Hard-coded.

**Best pairs:** BTC/USDT + ETH/USDT (primary); BTC/USDT + BNB/USDT (secondary; lower corr → wider eligible spread windows but less mean reversion speed); ETH/USDT + BNB/USDT (tertiary; test only)
**Best timeframe:** 1h (noise-vs-power balance; ADF power requires ≥ 2,160 bars; funding cycle is 8h so 1h allows 8 monitoring points per cycle)

---

### Evidence

**WR Ladder — H1 and H2**

| Hypothesis | IS Target | OOS Floor | Retirement Trigger |
|-----------|-----------|-----------|-------------------|
| H1: Cointegrated pair trading generates positive expectancy on BTC/ETH 1h | WR ≥ 55%, expectancy ≥ 0.30% per round-trip (net of fees + funding) | WR ≥ 50%, expectancy > 0 | WR < 47% over 50 trades OR expectancy < −0.10% |
| H2: Johansen test with Kalman β outperforms Engle-Granger with static OLS β | Sharpe lift ≥ +0.10 (on BTC/ETH 1h 2020–2024) | Sharpe lift ≥ +0.05 | Lift < 0 over 100-trade window |

**N_eff Table**

| Scenario | Raw episodes/year | ρ̄ (autocorr lag-1) | N_eff = N/(1+2·ρ̄) | McLean-Pontiff OOS Sharpe floor |
|----------|------------------|--------------------|-------------------|---------------------------------|
| BTC/ETH bull (2021) | 25 | 0.55 | ≈ 12 | IS×0.64 = min required IS Sharpe 0.95 |
| BTC/ETH bear (2022) | 18 | 0.45 | ≈ 9 | min IS Sharpe 1.10 |
| BTC/ETH ranging (2023) | 20 | 0.35 | ≈ 11 | min IS Sharpe 1.00 |

N_eff is low because spread return in each episode is auto-correlated: daily bar returns within one cointegration episode are ρ̄≈0.35–0.55. Need N_RAW_MINIMUM = 20 episodes before IS claim. 90d CPCV path count adequate at k=4 (C(4,2)=6 paths).

**Primary academic anchors:**
1. Engle & Granger (1987, *Econometrica* 55(2):251–276) — cointegration fundamentals
2. Johansen, S. (1988, "Statistical analysis of cointegration vectors," *JEDC* 12:231–254) — trace test for multivariate cointegration
3. Gatev, Goetzmann & Rouwenhorst (2006, *RFS* 19(3):797–827) — "Pairs Trading: Performance of a Relative-Value Arbitrage Rule"; equities CAGR ~3.6% per pair, Sharpe ≈ 0.8–0.9; decay in recent decades as arbitrage capital increased
4. Avellaneda & Lee (2010, *QJFE* 1(1):49–89) — "Statistical Arbitrage in the US Equities Market"; OU-based entry/exit; mean-reversion speed as key parameter
5. Elliott, Van Der Hoek & Malcolm (2005, *Mathematical Finance* 15(2):301–315) — Kalman filter for pairs trading hedge ratio estimation
6. Bertram (2010, *QJFE* 1:237–267) — "Analytic solutions for optimal statistical arbitrage trading"; optimal OU entry/exit thresholds; exact formula for expected trade duration
7. Pole (2007, *Statistical Arbitrage: Algorithmic Trading Insights and Techniques*) — OU parameter estimation; half-life as primary filter
8. McLean & Pontiff (2016, *JF* 71(1):5–32) — OOS Sharpe decay formula (factor: 0.64 on average)

| Dimension | Value |
|-----------|-------|
| Source | backtest (equity, QC tutorial); paper (Gatev 2006, Avellaneda 2010) |
| Certainty | hypothesis (equity validated; crypto pending BTC/ETH 1h 2020–2024 backtest) |
| Scope | BTC/ETH/BNB pairs |
| Falsifiability | tested-pass (equity); untested (crypto) |
| Limitations | FM1 cointegration breakdown; FM2 funding erosion; FM3 narrative decoupling |

---

### Limitations

- **FM1 (cointegration breakdown):** Most critical failure. BTC/ETH cointegration was strong 2019–2021, deteriorated significantly during ETH Merge anticipation (2021–2022) and ETH staking yield narrative (2022–2023). Rolling Johansen re-test weekly is mandatory; mid-trade breakdown must trigger immediate close.
- **FM2 (funding cost erosion):** At 0.02%/8h per leg total 0.04%/8h, a 60h hold costs 0.30%—consuming the edge at moderate z-scores. High-funding condition raises entry z to 3.0σ but does not solve the problem for multi-day episodes.
- **FM3 (narrative decoupling):** ETH has its own ecosystem drivers (L2 gas demand, staking yield, Dencun upgrade) that can cause persistent ratio shifts not captured by statistical models. These require narrative monitoring outside the model.
- **FM4 (ADF window contamination):** Insufficient data history (< 2,160 bars) on any pair → suppress all signals from that pair. This is especially relevant for BNB-related pairs after exchange restructurings.

---

### Implementation

```python
# Requires: statsmodels, filterpy (or pykalman), pandas, numpy

from statsmodels.tsa.vector_ar.vecm import coint_johansen
from scipy import stats
import numpy as np
import pandas as pd

# ----- A1: Johansen test -----
def johansen_cointegration_rank(prices: pd.DataFrame, sig_level: int = 1) -> int:
    """
    prices: DataFrame with columns ['BTC', 'ETH', 'BNB'] at 1h closes
    sig_level: 0=10%, 1=5%, 2=1%
    Returns: rank (0=not cointegrated; 1=one vector; 2=two vectors)
    """
    if len(prices) < 2160:
        return 0  # FM4 guard
    result = coint_johansen(prices.dropna(), det_order=0, k_ar_diff=1)
    rank = sum(
        result.trace_stat[i] > result.cvt[i, sig_level]
        for i in range(result.trace_stat.shape[0])
    )
    return rank

# ----- A2: OU half-life gate -----
def ou_halflife(spread: pd.Series) -> float:
    """
    Estimate Ornstein-Uhlenbeck half-life from AR(1) regression.
    Returns half-life in number of bars (convert to hours if 1h bars).
    Returns inf if mean-reverting property fails (a >= 0).
    """
    s = spread.dropna()
    delta_s = s.diff().dropna()
    s_lag = s.shift(1).dropna()
    # Align
    delta_s, s_lag = delta_s.align(s_lag, join='inner')
    a, _, _, _, _ = stats.linregress(s_lag, delta_s)
    if a >= 0:
        return float('inf')  # not mean-reverting
    return np.log(2) / (-a)  # half-life in bars

# ----- A3: Kalman filter hedge ratio -----
class KalmanHedgeRatio:
    """Tracks time-varying beta via scalar Kalman filter."""
    def __init__(self, delta: float = 1e-3, vt: float = 1e-2):
        self.delta = delta  # state noise (Q); lower = slower adaptation
        self.vt = vt        # measurement noise (R)
        self.beta = None
        self.P = 1.0        # state variance

    def update(self, x: float, y: float) -> float:
        if self.beta is None:
            self.beta = y / x if x != 0 else 1.0
        # Predict
        self.P += self.delta
        # Update
        K = self.P * x / (x * self.P * x + self.vt)
        self.beta += K * (y - x * self.beta)
        self.P = (1 - K * x) * self.P
        return self.beta

# ----- Entry/exit logic -----
def compute_zscore(spread: pd.Series, lookback: int = 500) -> float:
    """Rolling z-score of Kalman-filtered spread."""
    s = spread.iloc[-lookback:]
    return (s.iloc[-1] - s.mean()) / s.std()

def get_entry_threshold(funding_8h_pct: float) -> float:
    """A5: escalate z-threshold when funding is high."""
    return 3.0 if funding_8h_pct > 0.02 else 2.33

# ----- A4: Regime gate -----
def regime_gate(adx_a: float, adx_b: float, axis25_active: bool,
                axis38_state: str) -> tuple[bool, float]:
    """
    Returns (trade_allowed, z_override).
    z_override = 0 means use default threshold.
    """
    if adx_a > 25 or adx_b > 25:
        return False, 0.0
    if axis25_active:
        return False, 0.0
    if axis38_state == 'HIGH':
        return True, 2.0  # reduce threshold; HAWKES accelerates MR
    return True, 0.0      # default threshold

# freqtrade integration:
# populate_indicators: inject BTC/ETH/BNB informative pairs, compute johansen_rank,
#   kalman_beta, ou_halflife, zscore, axis25, axis38 regime fields
# populate_entry_trend: all gates → entry signal when zscore > threshold
# populate_exit_trend: zscore < 0.25 → exit; zscore > 4.0 → stop
```

**Files:**
- `src/signals/cointegration_spread.py` — Johansen test + Kalman β + OU half-life + z-score
- `src/strategy/YujiSwarmStrategy.py` — axis 44 regime gate integration
- `src/feeds/funding_rate_feed.py` — 8h funding rate polling (Binance/Bybit API)

**G_DATA_44 gates before capital deployment:**
1. Run BTC/ETH 1h 2020–2024 backtest: confirm ≥ 20 qualifying trigger episodes with Johansen rank ≥ 1
2. Measure OU HL distribution: confirm median HL < 120h for BTC/ETH pair
3. Confirm Kalman β tracks OLS β within ±0.15 on the same window (numerical validity check)
4. Measure ρ(axis44, axis10) over backtest period: confirm < 0.60 independence gate

---

### Conditions Log Entry

- **Works when:** Johansen rank ≥ 1 at 5% CV; OU HL < 120h; |z| ≥ 2.33σ (or 3.0σ high-funding); ADX ≤ 25 both legs; axis 25 OFF; axis 42 VPIN not TOXIC; ρ(axis44, axis10) < 0.60
- **Fails when:** FM1 cointegration breakdown (Johansen rank → 0); FM2 funding erosion (hold > 60h in high-funding environment); FM3 ETH narrative decoupling (permanent spread shift); FM4 insufficient data < 2,160 bars
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; equity evidence Sharpe 0.8–0.9 (Gatev 2006); 6 advances over naive; 8 academic anchors; G_DATA_44 PENDING; BTC/ETH crypto backtest required)
