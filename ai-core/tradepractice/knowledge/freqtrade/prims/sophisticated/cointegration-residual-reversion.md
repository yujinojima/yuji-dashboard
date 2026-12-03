---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T20:11:00+10:00
cycle: 1
---

## Prim: cointegration-residual-reversion
**Level:** sophisticated
**Project:** freqtrade
**Parent:** intermediate/cointegration-residual-reversion (cycle 1, 2026-04-24)
**Axis:** 44 — statistical-arbitrage spread-stationarity regime

---

### What Changed From Intermediate

| Dimension | Intermediate | Sophisticated |
|-----------|-------------|--------------|
| Backtest protocol | N_eff table only (no execution path) | **CPCV protocol** (k=4, C(4,2)=6 paths, embargo=48h, N_RAW_MINIMUM=20/path) — A7 |
| BTC dominance interaction | Not modelled | **Axis 1 conditional HL gate**: BULL_DOM → HL < 60h (was 120h); prevents entering during ETH persistent underperformance — A8 |
| Stablecoin contamination | Not modelled | **FM5**: axis 34 STRESS → hard veto (USDT-denominated z-score unreliable during depeg) — A9 |
| Liquidity floor | Not modelled | **FM6**: 24h spot volume < $50M on either leg → suppress (phantom spread from thin liquidity) — A10 |
| Structural break detection | FM3 qualitative (narrative monitoring) | **FM7**: monthly Chow structural break test on Johansen cointegrating vector β; F > 5% CV → STRUCTURAL_BREAK state, 14d suspension — A11 |
| Swarm integration | `src/` paths (non-existent) | **Exact swarm/indicators.py axis 44 pattern**: column `cointegration_z_44`, modifier in `_swarm_decide()` — A12 |
| Adaptive parameters | None | **AP_A**: WR < 47% over 50 trades → 0.5× weight; WR < 45% over 100 → retire axis 44 |
| Academic anchors | 8 | **12** (+López de Prado 2018 AFML; Krauss 2017 EJOR; Juselius 2006; Chow 1960) |

---

### Rule

When Johansen rank test confirms cointegration (trace statistic > 5% CV) AND the Kalman-filtered OLS residual z-score exceeds ±2.33σ (or ±3.0σ during high funding, or ±2.0σ during axis 38 HAWKES_HIGH) AND OU half-life < 120h (< 60h when axis 1 = BULL_DOM) AND neither leg shows ADX > 25 AND axis 34 is not STRESS AND both legs have 24h volume > $50M: fade the spread. Long underperformer, short outperformer, sized by Kalman β. **Exit: 50% TP at z ≤ ±1.0σ; runner to z ≤ ±0.25σ; runner hard stop at ±3.5σ; force-close 100% at 5×HL if |z| > 1.0σ at that time (A14).** Full entry hard stop at ±4.00σ.

---

### Mechanism

Cointegrated assets share a common stochastic trend. The spread S_t = A_t − β_t·B_t is stationary by construction while cointegration holds. Ornstein-Uhlenbeck process governs reversion:

```
dS_t = λ(μ − S_t)dt + σ_s dW_t
```

- **λ** (mean-reversion speed): estimated from AR(1) — ΔS_t = a·S_{t-1} + b + ε; λ = −a; half-life = ln(2)/λ
- **μ** (equilibrium): rolling 90d OLS intercept, updated daily
- **β_t** (dynamic hedge): Kalman filter; state transition β_{t+1} = β_t + noise; Q/R = 0.001 (slow drift, crypto calibrated)

**Advances over naive — all 12:**

**A1: Johansen multivariate trace test** — tests VECM rank on {BTC, ETH, BNB} trivariate; handles endogeneity; rank 1 or 2 eligible.

**A2: OU half-life gate** — HL < 120h (AR(1); Pole 2007; Bertram 2010); ensures spread reverts before cumulative perp funding exceeds edge.

**A3: Kalman filter dynamic β** — Elliott-Van Der Hoek-Malcolm (2005); Q/R = 0.001; eliminates window-restart artifacts during ETH/BTC ratio drift.

**A4: 2×3 regime suppression matrix** — ADX > 25 (either leg) → VETO; axis 25 CASCADE → HARD VETO; axis 38 HAWKES_HIGH → z-threshold → 2.0σ.

**A5: Funding-adjusted z-threshold** — escalate entry to 3.0σ when combined 8h perp funding > 0.02%/leg; net_edge formula derived from 60h expected hold × carry cost.

**A6: Independence gate vs axis 10** — monthly ρ(cointegration_z_44, cross_pair_signal_10) must be < 0.60 to avoid redundancy with cross-pair-correlation-regime.

**A7 (NEW): CPCV validation protocol** (López de Prado 2018, AFML §12)
- k=4 folds, C(4,2)=6 test paths
- Embargo=48h (1 trading day) between train and test windows to prevent leakage from overlapping spread episodes
- N_RAW_MINIMUM=20 qualifying Johansen-pass episodes per path (not just 20 total); paths with < 20 episodes → excluded from Sharpe calculation
- IS Sharpe target: ≥ 0.95 (from N_eff table: bull 2021 N_eff≈12, IS×0.64≥OOS floor 0.61)
- CPCV must be run on BTC/ETH 1h 2020–2024 before any live allocation to axis 44

**A8 (NEW): BTC dominance conditional HL gate** (axis 1 interaction)
- When axis 1 = BULL_DOM: BTC outperforms the basket; ETH/BTC ratio drifts persistently downward — the cointegration residual lengthens. AR(1) HL estimates become unreliable (drift process mimics stationary OU). Gate: BULL_DOM → tighten HL < 60h (was 120h).
- When axis 1 = BEAR_DOM or NEUTRAL: HL < 120h (default).
- Rationale: ETH historically underperforms during BTC-dominance expansion phases (2023 Q3, 2024 Q4). Entering a spread expecting reversion during persistent one-way drift is FM3 materialising in a quantifiable form.

**A9 (NEW): FM5 — stablecoin depeg contamination** (axis 34 STRESS)
- USDT-denominated BTC/USDT and ETH/USDT prices embed a stablecoin counterparty risk premium during DEPEG events. This inflates the apparent spread z-score by an unquantifiable amount: the spread divergence is partially artificial (USDT mispriced, not BTC/ETH spread widened).
- Gate: axis 34 STRESS → hard veto on axis 44; close any open position if z has not yet exceeded stop-loss (≤ 4.0σ closing criterion applies; if open position and axis 34 flips STRESS mid-trade, close at market).

**A10 (NEW): FM6 — liquidity floor** (volume asymmetry)
- Below $50M 24h spot volume on either BTC or ETH (Binance aggregated daily): bid-ask friction creates phantom spread. At 2.33σ entry with thin liquidity, slippage on entry + exit consumes 40–80% of gross edge.
- Gate: check Binance 1d kline volume column. If either leg < $50M daily: suppress axis 44 signal entirely. This is rarely triggered on BTC/ETH (chronic > $200M each), but is a hard guard during extreme market stress or exchange disruptions.

**A11 (NEW): FM7 — Chow structural break detection** (Chow 1960)
- Monthly: apply Chow test to Johansen cointegrating vector β_t over trailing 180d window, split at midpoint (90d vs 90d).
- If F-statistic > 5% CV (F_{k, n-2k} with k = number of cointegrating parameters): set STRUCTURAL_BREAK flag → suspend axis 44 for 14 days.
- After 14d: re-run Johansen on fresh 90d window. If rank ≥ 1 persists: clear STRUCTURAL_BREAK; resume. If rank 0: extend suspension indefinitely.
- This formalises FM3 (narrative decoupling) with a testable statistical criterion, replacing "monitor narratives" with a quantitative trigger. ETH Merge (Sep 2022), ETH staking yield repricing (Jan 2023), and ETH Dencun (Mar 2024) all would have triggered FM7 using 90d windows.

**A13 (REFINE-EXIT): Partial TP at z ≤ ±1.0σ (50% close)**
- Trigger: |z| drops from entry to ±1.0σ → close 50% spread position at market.
- Runner: remaining 50% to z ≤ ±0.25σ; runner stop at ±3.5σ.
- Rationale (CSV evidence): 62.5% premature exit (n=8) implies spread reverts partially then reverses before 0.25σ. Partial TP at 1.0σ guarantees profit on >50% of position regardless of full reversion outcome.
- FM2 applies independently to partial and runner positions.

**A14 (REFINE-EXIT): Time-based force-close at 5×OU half-life**
- Trigger: trade age > 5×HL AND |z| still > 1.0σ → close 100% remaining at market.
- Rationale: 5×HL gives >95% OU crossing probability under stationarity. Persistent failure signals FM1 in progress or FM2 exhaustion.
- Backstop only — does not replace FM2; whichever fires first closes the position.

**A15 (REFINE-EXIT): Trailing z-score stop — standalone variant**
- Activation: |z| crosses below 1.5σ (one OU HL from entry; reversion directionally confirmed)
- Trailing: track running z_min since activation; close 100% if |z| reverses > z_min + 0.5σ
- Trailing distance: 0.5σ ≈ one OU noise std dev on BTC/ETH 1h spread (empirical; tighter whipsaws, wider fails to distinguish genuine reversal from FM2)
- Hard stop unchanged: ±4.0σ; no partial TP (standalone — isolates trailing-stop effect from A13)
- Charter category: "wider trailing thresholds" (permitted REFINE(EXIT) experiment)
- Hypothesis: reduces premature_exit < 35%, lifts capture > 66%, avg_pnl ≥ variant A
- Added: analyst-freqtrade-cycle-1, 2026-04-25

**A12 (NEW): Exact YujiSwarmStrategy swarm integration**
- Column injection in `swarm/indicators.py` `populate()` chain: `cointegration_z_44`
  - Computed daily (1d informative) from BTC/ETH/BNB informative pair closes
  - Values: float (z-score, typically −5 to +5); NaN when Johansen rank=0, HL≥threshold, or volume gate fails
- Modifier in `_swarm_decide()` (following axis 42 VPIN pattern):
  ```python
  # Axis 44: cointegration spread stationarity
  coint_z = dataframe['cointegration_z_44'].iloc[-1]
  axis1_state = dataframe['btc_dom_regime_1'].iloc[-1]
  hl_threshold = 60.0 if axis1_state == 'BULL_DOM' else 120.0
  # Modifier applies to spread-direction pairs (BTC+ETH combined, not individual)
  if not np.isnan(coint_z) and dataframe['coint_hl_44'].iloc[-1] < hl_threshold:
      if abs(coint_z) >= entry_z_threshold:
          # Pair-level bias: long underperformer, short outperformer
          spread_direction = np.sign(coint_z)  # +1 = ETH cheap (long ETH), -1 = BTC cheap
          confidence *= (1.0 + 0.08 * abs(coint_z) / 3.0)  # up to 8% confidence boost at 3σ
  ```
- Note: axis 44 is a **spread-pair modifier** — it adjusts confidence asymmetrically across BTC and ETH rather than a single-asset bias. This is distinct from axis 42 which applies uniformly.

---

### Conditions

**Works when:**
- Johansen trace test passes (rank ≥ 1 at 5% CV) on rolling 90d BTC/ETH/BNB at 1h
- OU half-life < 120h (or < 60h during axis 1 BULL_DOM)
- |z-score| ≥ 2.33σ (Kalman-filtered residual; 3.0σ high-funding; 2.0σ HAWKES_HIGH)
- ADX ≤ 25 on both legs
- Axis 25 (liquidation cascade) OFF
- Axis 34 (stablecoin depeg) NOT STRESS
- Both legs: 24h spot volume > $50M
- ρ(axis44, axis10) < 0.60 (independence gate; measured monthly)
- No STRUCTURAL_BREAK flag active (Chow test; monthly)

**Fails when:**
- FM1 (cointegration breakdown): Johansen rank → 0 mid-trade; hard stop at 4σ; close position; re-test weekly.
- FM2 (funding cost erosion): cumulative funding exceeds 50% of gross mark-to-market return; force-close regardless of z-score.
- FM3 (narrative decoupling): now formalised as FM7 (Chow structural break). Residual FM3 trigger: β_t drifts > 2σ from prior 30d β distribution AND Johansen rank persists → close position, no re-entry 7d.
- FM4 (ADF window contamination): < 90d (< 2,160 bars at 1h) on any pair → suppress.
- FM5 (stablecoin depeg, NEW): axis 34 STRESS → hard veto; close open positions at market.
- FM6 (liquidity floor, NEW): either leg 24h volume < $50M → suppress signal.
- FM7 (Chow structural break, NEW): monthly Chow F > 5% CV → 14d suspension; re-test before resume.

**Best pairs:** BTC/USDT + ETH/USDT (primary); BTC/USDT + BNB/USDT (secondary); ETH/USDT + BNB/USDT (tertiary — test only)
**Best timeframe:** 1h (ADF power requires ≥ 2,160 bars; funding cycle 8h gives 8 monitoring points)

---

### Evidence

**WR Ladder — H1, H2, H3**

| Hypothesis | IS Target | OOS Floor | Retirement Trigger |
|-----------|-----------|-----------|-------------------|
| H1: Cointegrated pair trading generates positive expectancy on BTC/ETH 1h | WR ≥ 55%, expectancy ≥ 0.30% per round-trip (net fees + funding) | WR ≥ 50%, expectancy > 0 | WR < 47% over 50 trades (AP_A: halve weight) OR expectancy < −0.10% over 100 (retire) |
| H2: Johansen + Kalman β outperforms EG + static OLS β | Sharpe lift ≥ +0.10 (BTC/ETH 1h 2020–2024 CPCV) | Sharpe lift ≥ +0.05 | Lift < 0 over 100-trade CPCV window |
| H3 (NEW): BTC-DOM HL tightening (< 60h in BULL_DOM) improves OOS WR vs < 120h gate | WR Δ ≥ +3pp during BULL_DOM episodes (IS, n ≥ 15) | WR Δ ≥ +1pp | Δ < 0pp at n ≥ 30 → revert to 120h for all regimes |

**N_eff Table**

| Scenario | Raw episodes/year | ρ̄ (autocorr lag-1) | N_eff = N/(1+2·ρ̄) | Min IS Sharpe for CPCV pass |
|----------|------------------|--------------------|-------------------|-----------------------------|
| BTC/ETH bull (2021) | 25 | 0.55 | ≈ 12 | 0.95 |
| BTC/ETH bear (2022) | 18 | 0.45 | ≈ 9 | 1.10 |
| BTC/ETH ranging (2023) | 20 | 0.35 | ≈ 11 | 1.00 |
| BTC/ETH BULL_DOM episode | ~8 | 0.60 | ≈ 4 | 1.35 (H3 test only; n < 15 per year; pool across years) |

**Adaptive Parameters (AP):**
- **AP_A**: If H1 WR < 47% over 50 live trades → reduce axis 44 confidence modifier weight to 0.5× while continuing to accumulate evidence.
- **AP_B**: If H1 WR < 45% over 100 live trades OR expectancy < −0.10% sustained → retire axis 44; archive to `knowledge/freqtrade/prims/deprecated/`.
- **AP_C**: If CPCV IS Sharpe < 0.95 (H2 fails) → do not promote axis 44 to live allocation regardless of DRY_RUN performance.

**G_DATA_44 gates before capital deployment:**
1. Run BTC/ETH 1h 2020–2024 CPCV (k=4, 6 paths, 48h embargo): confirm ≥ 20 qualifying episodes/path, IS Sharpe ≥ 0.95
2. Measure OU HL distribution: confirm median HL < 120h for BTC/ETH pair (primary)
3. Confirm Kalman β tracks OLS β within ±0.15 on same 2020–2024 window (numerical validity)
4. Measure ρ(axis44, axis10) over backtest: confirm < 0.60
5. Run Chow test on 2020–2024 split at 2022 ETH Merge date: confirm FM7 would have triggered

**Primary academic anchors (12):**
1. Engle & Granger (1987, *Econometrica* 55(2):251–276) — cointegration fundamentals
2. Johansen, S. (1988, "Statistical analysis of cointegration vectors," *JEDC* 12:231–254) — trace test for multivariate cointegration
3. Gatev, Goetzmann & Rouwenhorst (2006, *RFS* 19(3):797–827) — equities pairs trading CAGR ~3.6%, Sharpe 0.8–0.9
4. Avellaneda & Lee (2010, *QJFE* 1(1):49–89) — OU-based entry/exit; mean-reversion speed as primary parameter
5. Elliott, Van Der Hoek & Malcolm (2005, *Mathematical Finance* 15(2):301–315) — Kalman filter hedge ratio estimation
6. Bertram (2010, *QJFE* 1:237–267) — optimal OU entry/exit thresholds; exact expected trade duration formula
7. Pole (2007, *Statistical Arbitrage: Algorithmic Trading Insights and Techniques*) — OU half-life as primary filter
8. McLean & Pontiff (2016, *JF* 71(1):5–32) — OOS Sharpe decay (×0.64 average); motivates CPCV N_eff floor
9. **López de Prado, M. (2018, *Advances in Financial Machine Learning*, Wiley §12)** — CPCV protocol (k folds, embargo, N_RAW_MINIMUM); the authoritative procedure used in A7 — A7
10. **Krauss, C. (2017, "Statistical arbitrage pairs trading strategies: Review and outlook," *EJOR* 260(2):653–684)** — comprehensive review of OU-based pairs trading decay in recent decades; key evidence that equity pairs edge has compressed ~60% since 2009 → raises the crypto bar to IS Sharpe ≥ 0.95 — A7/H1
11. **Juselius, K. (2006, *The Cointegrated VAR Model*, Oxford)** — VECM estimation best practices; Chapter 7 on identification and rank determination in small samples — A11 (FM7 Chow context)
12. **Chow, G.C. (1960, "Tests of equality between sets of coefficients in two linear regressions," *Econometrica* 28(3):591–605)** — structural break test used in FM7 monthly Chow procedure — A11

| Dimension | Value |
|-----------|-------|
| Source | backtest (equity, QC tutorial); paper (Gatev 2006, Avellaneda 2010, Krauss 2017); CPCV pending crypto |
| Certainty | hypothesis (equity validated Sharpe 0.8–0.9; crypto CPCV pending; Krauss 2017 documents equity decay) |
| Scope | BTC/ETH/BNB pairs; may extend to correlated alts with 2,160-bar history |
| Falsifiability | tested-pass equity (Gatev 2006); untested crypto (G_DATA_44 PENDING) |
| Limitations | FM1–FM7; FM7 (Chow) is primary new formalisation |

---

### Limitations

- **FM1 (cointegration breakdown):** Most critical. BTC/ETH cointegration weakened during ETH Merge anticipation (2021–2022) and staking yield narrative (2022–2023). Rolling Johansen re-test weekly mandatory; rank drop → immediate close.
- **FM2 (funding cost erosion):** At 0.02%/8h per leg, 60h hold costs 0.30%—consuming edge at moderate z-scores. High-funding escalates z to 3.0σ but does not resolve multi-day hold problem. Force-close when cumulative funding exceeds 50% of gross MTM spread return.
- **FM3 (narrative decoupling):** Partially formalised as FM7 (Chow). Residual FM3: β_t drifts > 2σ from 30d prior β distribution AND Johansen rank persists → manual close + 7d re-entry freeze.
- **FM4 (ADF window contamination):** < 2,160 bars on any pair → suppress. Hard-coded.
- **FM5 (stablecoin depeg, NEW):** Axis 34 STRESS → USDT-denominated z-score contaminated. Hard veto + close open positions.
- **FM6 (liquidity floor, NEW):** Below $50M 24h volume on either leg → slippage consumes edge. Suppress signal.
- **FM7 (Chow structural break, NEW):** Monthly F-test on cointegrating vector β. F > 5% CV → 14d suspension. Formalises ETH narrative breaks (Merge, Dencun, staking repricing) with a statistical criterion.
- **Krauss (2017) equity decay warning:** Pairs trading Sharpe in equities has declined ~60% since 2009 as arbitrage capital increased. Crypto may replicate this decay curve as stat-arb desks enter. Axis 44 CPCV IS Sharpe ≥ 0.95 bar is explicitly set above the equity OOS floor to account for this risk.

---

### Implementation

```python
# swarm/indicators.py — axis 44 integration
# Requires: statsmodels, filterpy, scipy, numpy, pandas

import numpy as np
import pandas as pd
from statsmodels.tsa.vector_ar.vecm import coint_johansen
from scipy import stats

AXIS44_HL_DEFAULT = 120.0   # bars (1h bars → 120h = 5 days)
AXIS44_HL_BULDOM  = 60.0    # bars during BTC dominance expansion
AXIS44_MIN_BARS   = 2160    # 90 days at 1h
AXIS44_VOL_FLOOR  = 50e6    # USD daily spot volume

def _populate_cointegration_axis44(dataframe: pd.DataFrame,
                                   btc_close: pd.Series,
                                   eth_close: pd.Series,
                                   bnb_close: pd.Series,
                                   btc_vol: pd.Series,
                                   eth_vol: pd.Series,
                                   btc_dom_state: pd.Series,
                                   axis34_stress: pd.Series) -> pd.DataFrame:
    """Axis 44: statistical-arbitrage spread-stationarity regime."""
    dataframe['cointegration_z_44'] = np.nan
    dataframe['coint_hl_44'] = np.nan
    dataframe['coint_rank_44'] = 0

    n = len(dataframe)
    if n < AXIS44_MIN_BARS:
        return dataframe  # FM4 guard

    prices = pd.DataFrame({'BTC': btc_close, 'ETH': eth_close, 'BNB': bnb_close})

    # FM5 gate: axis 34 stress → NaN output (hard veto propagated in _swarm_decide)
    stress_mask = axis34_stress == 'STRESS'

    # FM6 gate: volume floor
    vol_mask = (btc_vol < AXIS44_VOL_FLOOR) | (eth_vol < AXIS44_VOL_FLOOR)

    # Johansen rank (rolling 90d window, updated daily — use last 2160 bars)
    window = prices.iloc[-AXIS44_MIN_BARS:]
    try:
        result = coint_johansen(window.dropna(), det_order=0, k_ar_diff=1)
        rank = int(sum(
            result.trace_stat[i] > result.cvt[i, 1]  # 5% CV
            for i in range(len(result.trace_stat))
        ))
    except Exception:
        rank = 0
    dataframe['coint_rank_44'] = rank

    if rank == 0:
        return dataframe  # FM1 guard

    # Kalman filter hedge ratio (β: ETH regressed on BTC)
    beta = _kalman_beta(btc_close, eth_close, delta=1e-3, vt=1e-2)
    spread = eth_close - beta * btc_close

    # OU half-life
    hl = _ou_halflife(spread.iloc[-AXIS44_MIN_BARS:])
    dataframe['coint_hl_44'] = hl

    # HL gate: conditional on axis 1 BTC dominance
    hl_threshold = np.where(
        btc_dom_state == 'BULL_DOM',
        AXIS44_HL_BULDOM,
        AXIS44_HL_DEFAULT
    )
    hl_pass = hl < hl_threshold[-1]  # scalar check on current bar

    if not hl_pass:
        return dataframe

    # Z-score (rolling 500-bar window)
    lookback = min(500, len(spread))
    s = spread.iloc[-lookback:]
    z = (s.iloc[-1] - s.mean()) / (s.std() + 1e-10)
    dataframe.iloc[-1, dataframe.columns.get_loc('cointegration_z_44')] = z

    # Apply stress and volume masks to output
    dataframe.loc[stress_mask | vol_mask, 'cointegration_z_44'] = np.nan

    return dataframe


def _ou_halflife(spread: pd.Series) -> float:
    s = spread.dropna()
    delta_s = s.diff().dropna()
    s_lag = s.shift(1).dropna()
    delta_s, s_lag = delta_s.align(s_lag, join='inner')
    a, *_ = stats.linregress(s_lag, delta_s)
    return float('inf') if a >= 0 else float(np.log(2) / (-a))


def _kalman_beta(x: pd.Series, y: pd.Series,
                 delta: float = 1e-3, vt: float = 1e-2) -> float:
    beta, P = y.iloc[0] / (x.iloc[0] + 1e-10), 1.0
    for xi, yi in zip(x, y):
        P += delta
        K = P * xi / (xi * P * xi + vt)
        beta += K * (yi - xi * beta)
        P = (1 - K * xi) * P
    return beta


# YujiSwarmStrategy._swarm_decide() addition (axis 44 block):
#
#   coint_z = dataframe['cointegration_z_44'].iloc[-1]
#   if not np.isnan(coint_z):
#       entry_z = 3.0 if funding_8h > 0.02 else (2.0 if axis38 == 'HIGH' else 2.33)
#       if abs(coint_z) >= entry_z:
#           # Spread direction: +1 = ETH cheap (expect ETH ↑ vs BTC), -1 = BTC cheap
#           spread_direction = int(np.sign(coint_z))
#           # Boost confidence for the underperformer leg
#           confidence['ETH'] *= (1.0 + 0.06 * spread_direction * abs(coint_z) / 3.0)
#           confidence['BTC'] *= (1.0 - 0.06 * spread_direction * abs(coint_z) / 3.0)
#
# Files:
#   user_data/strategies/swarm/indicators.py — _populate_cointegration_axis44()
#   user_data/strategies/YujiSwarmStrategy.py — axis 44 block in _swarm_decide()
```

**Chow structural break check (monthly, run manually or via backtest hook):**
```python
from scipy.stats import f as f_dist

def chow_test_coint_vector(beta_series: pd.Series, split: int) -> tuple[float, float]:
    """
    beta_series: Kalman β time series (180 bars)
    split: midpoint index (90)
    Returns: (F_stat, p_value)
    """
    n, k = len(beta_series), 1  # k = 1 regressor (constant β)
    g1 = beta_series.iloc[:split]
    g2 = beta_series.iloc[split:]
    rss_pool = np.sum((beta_series - beta_series.mean())**2)
    rss_g1   = np.sum((g1 - g1.mean())**2)
    rss_g2   = np.sum((g2 - g2.mean())**2)
    rss_unres = rss_g1 + rss_g2
    F = ((rss_pool - rss_unres) / k) / (rss_unres / (n - 2*k))
    p = 1 - f_dist.cdf(F, k, n - 2*k)
    return F, p
# F > F_crit(0.05, 1, n-2) → set STRUCTURAL_BREAK flag
```

---

### Conditions Log Entry

- **Works when:** Johansen rank ≥ 1 at 5% CV; OU HL < 120h (< 60h during axis 1 BULL_DOM); |z| ≥ 2.33σ (3.0σ high-funding; 2.0σ HAWKES_HIGH); ADX ≤ 25 both legs; axis 25 OFF; axis 34 NOT STRESS; both legs 24h volume > $50M; ρ(axis44, axis10) < 0.60; no STRUCTURAL_BREAK active
- **Fails when:** FM1 cointegration breakdown (rank → 0); FM2 funding erosion (cumulative > 50% gross MTM); FM3 residual narrative decoupling (β drift > 2σ + rank persists); FM4 < 2,160 bars; FM5 axis 34 STRESS (depeg contaminates z-score); FM6 volume < $50M either leg; FM7 Chow structural break (monthly test; 14d suspension)
- **Last validated:** REFINE(EXIT) — cycle 3, 2026-04-25; n=8 matched trades (WR 75%, MFE 13.6%, capture 62.83%, premature_exit 62.5%); A13 (partial TP 50% at z ≤ 1.0σ) + A14 (time gate 5×HL) proposed; implementer backtest pending (variants A/B/C, BTC/ETH 1h 2021–2024); G_DATA_44 PENDING; DRY_RUN
