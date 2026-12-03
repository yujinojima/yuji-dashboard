---
prim: realized-skewness-regime-signal
level: naive
project: freqtrade
parent: none (new axis — proposed axis 50 — realized return distribution asymmetry regime; first higher-moment distribution signal in the library; orthogonal to axis 15 options-iv-skew-regime-signal and axis 20 volatility-risk-premium-regime-signal)
updated: 2026-04-25
---

# Realized Skewness Regime Signal

## Rule
Enter long only when rolling 96-bar realized skewness of 15m log-returns is ≥ −0.3 (not in downside-tail regime); use skewness reverting from < −0.5 back through 0 as a positive qualifier for mean-reversion entries.

## Mechanism
Realized skewness of the local return distribution captures whether recent returns have been asymmetrically negative (fat left tail: cascades, stop runs) or positive. Strongly negative skewness (< −0.5) signals a tail-risk event that suppresses recovery probability. Skewness recovery through zero signals exhaustion of the tail-risk event.

Distinct from:
- `options-iv-skew-regime-signal` (axis 15): IV skew from options surface — requires options data, captures *expected* tail risk
- `realized-volatility-term-structure`: RV level and term structure — measures variance magnitude, not distributional asymmetry
- `volatility-risk-premium-regime-signal`: IV-RV spread — not distribution shape

## Edges
- entry_edge: Filter long entries when skewness < −0.3; use skewness reversal as positive qualifier
- exit_edge: Exit when skewness re-enters negative regime after entry (hypothesis only — naive)
- risk_edge: Skewness < −0.7 → invalidation

## Conditions
- Works when: Local tail-risk event completing; 15m timeframe; BTC/ETH/SOL
- Fails when: Prolonged bear market baseline; single outlier spike; FM1–FM5 active
- Best pairs: BTC/USDT, ETH/USDT, SOL/USDT
- Best timeframe: 15m (96-bar = 24h lookback)

## Evidence
- Source: paper
- Certainty: hypothesis
- Data: none (no backtest)
- Citation: Conrad et al. (2013 JF); Boyer et al. (2010 RFS); Harvey & Siddique (2000 JF); Rubinstein (1994 JF)

## Failure Mode Candidates
- FM1: Skewness AR(1) ≈ 0 → no persistence → noise
- FM2: Single candle spike artifact (require N≥3 consecutive bars below threshold)
- FM3: Persistent negative skewness in bear markets suppresses all longs (documented regime risk)
- FM4: After fees, filter adds < 0.1pp (economically insignificant)
- FM5: Leptokurtosis conflates with skewness regime (test: add kurtosis gate)

## Implementation
```python
df['log_return'] = np.log(df['close'] / df['close'].shift(1))
df['skewness_96'] = df['log_return'].rolling(96).apply(
    lambda x: stats.skew(x, nan_policy='omit'), raw=True
)
df['skewness_regime_negative'] = df['skewness_96'] < -0.3
df['skewness_regime_severe']   = df['skewness_96'] < -0.5
df['skewness_recovery'] = (df['skewness_96'] >= 0) & (df['skewness_96'].shift(1) < -0.5)
```
File: `YujiMultiSignalStrategy.py`
Hyperopt: `skewness_window` (48–192), `skewness_threshold` (−0.8 to −0.2)
