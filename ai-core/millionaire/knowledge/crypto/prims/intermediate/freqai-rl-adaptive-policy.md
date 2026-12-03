---
name: freqai-rl-adaptive-policy
vertical: crypto
sophistication: intermediate
tags: [reinforcement-learning, freqai, adaptive, policy-gradient, online-learning, retraining]
sources:
  - url: https://github.com/jerome-benoit/freqai-strategies
    type: implementation
    date_accessed: 2026-04-25
    conflict_of_interest: none
created: 2026-04-25
cycle_id: 20260425T011703Z
---

## Hypothesis

A reinforcement learning agent trained directly on a PnL-derived reward function can discover non-obvious entry/exit policies that outperform hand-crafted indicator strategies in medium-volatility regimes. The edge is that the policy adapts to the current reward landscape without requiring a predefined signal — it learns implicitly when standard indicators fail. Periodic retraining on a rolling window captures slow regime drift within the retraining lag.

## Setup → Trigger → Reaction

**Setup:** FreqAI ReforceXY model is trained on a rolling window of OHLCV + derived features (RSI, EMA spreads, volume ratios, ATR). Training is scheduled to rerun at fixed intervals (e.g., every 24h) incorporating recent market data.

**Trigger:** Trained RL policy outputs a buy/sell action at candle close with confidence above a minimum threshold. Low-confidence outputs (below threshold) are treated as hold.

**Reaction:** Strategy executes the policy action at market. The continuous retraining loop updates the policy as the reward landscape shifts, adapting to slow regime changes with a lag equal to the retraining interval.

## Signals

1. **RL policy action** — primary signal from ReforceXY model output (buy / sell / hold)
2. **Confidence gate** — minimum policy probability to enter; suppresses low-conviction actions
3. **Model freshness** — time since last retrain; stale models (>48h in fast-moving markets) trigger suppression

## Falsification

- If RL policy win rate does not exceed a naive RSI mean-reversion baseline (p > 0.05) on a held-out 3-month test set, no edge is demonstrated
- If varying retraining frequency (6h / 24h / 72h) produces no measurable Sharpe difference (ANOVA), the adaptive component is ineffective
- Test on BTC/ETH/SOL USDT perp, 2023–2025

## Data Sources

- OHLCV 5m candles (any major exchange)
- FreqAI standard feature pipeline (technical indicators as state space)
- No alternative data required at baseline

## Regime Dependence

- **Trending regime**: RL agent may overfit to trend-continuation; monitor drawdown at trend inflection points
- **High-volatility / black-swan regime**: policy degrades rapidly; retraining window insufficient to adapt; suppress
- **Low-volatility / sideways**: sparse reward signal leads to policy under-training; reduce position sizing or hold
