---
name: skip-month-momentum-conditioning
vertical: equities
sophistication: intermediate
impact: 3
confidence: 3
ease: 4
tags: [momentum, cross-sectional, regime-conditioning, short-term-reversal]
created: 2026-04-25
cycle_id: 20260425T011703Z
source: Alpha Architect — The Skip-Month Mystery: What Last Month's Returns Are Really Telling You (Apr 24, 2026)
---

## Hypothesis

The standard skip-month convention in cross-sectional equity momentum — excluding the most recent month's return from the lookback window to avoid short-term reversal — degrades performance in trending market regimes. Conditioning skip-month inclusion on a market regime signal recovers stranded alpha without adding net factor exposure.

## Setup → Trigger → Reaction

**Setup:** Momentum investors uniformly rank stocks on 12-1 month returns (standard skip-month). A large cohort applies the rule mechanically regardless of market state, creating a systematic blind spot in trending regimes.

**Trigger:** Market regime transitions from mean-reverting to strongly trending — trailing 12-month broad market return exceeds +15%, or short/long realized-vol ratio (1-month / 12-month) compresses below 0.8.

**Reaction:** In trending regimes, T-1 month return contains genuine continuation signal, not reversal noise. Agents who skip it underperform those who include it. In choppy or mean-reverting regimes, the skip-month convention is correct — short-term reversal dominates and inclusion adds noise. The regime gate determines which effect is live.

## Signals

1. **Momentum lookback inclusion flag** — include or exclude month T-1 based on regime gate
2. **Regime indicator** — trailing 12-month broad market return OR realized-vol ratio (1-month / 12-month); set ex-ante, held minimum 1 month
3. **Cross-sectional momentum rank** — 12-0 construction in trending regime, 12-1 in mean-reverting regime

## Falsification

- H1: In trending regimes, momentum decile spread (top-minus-bottom monthly return) widens when T-1 is included vs. skipped by ≥0.5% per month. FAIL if spread does not widen.
- H2: Regime-conditioned construction achieves higher Sharpe than static 12-1 and static 12-0 over 1990–2020 US equity universe. FAIL if Sharpe improvement < 0.10.
- H3: Effect survives post-2015 out-of-sample. FAIL if post-2015 Sharpe collapses to within 0.10 of static 12-1 baseline (publication decay).

## Data Sources

- CRSP US equity universe (monthly returns, 1963–present)
- Fama-French market return series for regime signal
- Compustat for size and liquidity filters (exclude micro-caps below NYSE 20th percentile)
- Backtest: QuantConnect, Zipline, or direct CRSP pipeline

## Regime Dependence

**Trending regime (continuation dominant):** Include T-1 month — continuation signal outweighs short-term reversal noise. Use 12-0 lookback.

**Range / mean-reverting regime:** Apply standard skip-month — short-term reversal active at month boundary. Use 12-1 lookback.

**High-vol / crisis regime:** Suppress or halve position size regardless of skip-month choice — momentum factor crowding amplifies crash risk.

Regime gate must be set ex-ante from prior month data to avoid look-ahead bias.

## Agents Involved

- **Momentum factor investors** applying skip-month mechanically → uniform blind spot in trending regimes; their underperformance is the source of the edge
- **Short-term reversal arbitrageurs** creating end-of-month price pressure → skip-month convention is correct only when this cohort's activity dominates
- **Index rebalancers and options expiry flows** driving return predictability at month boundaries → regime signal proxies for when these flows overwhelm continuation
