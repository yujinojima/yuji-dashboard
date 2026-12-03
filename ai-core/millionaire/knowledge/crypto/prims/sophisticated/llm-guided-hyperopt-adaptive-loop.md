---
name: LLM-Guided Hyperopt Adaptive Parameter Loop
id: llm-guided-hyperopt-adaptive-loop
vertical: crypto
sophistication: sophisticated
tags: [LLM, hyperopt, adaptive, meta-strategy, sentiment, freqAI]
novelty: 2
evidence: 2
testability: 3
ice_score: 12
sources:
  - https://github.com/aria-tjr/llm-crypto-hyperopt
  - https://github.com/398494308/Quant-AI-Research
date_added: 2026-04-26
---

## Hypothesis

A feedback loop where LLM macro/sentiment analysis re-seeds Freqtrade hyperopt parameter search spaces on rolling 7-day performance windows produces adaptive parameter sets that outperform static-hyperopt baselines at regime transition points.

## Setup → Trigger → Reaction

**Setup:** Deploy base trend strategy (e.g., EMA crossover + RSI filter on BTC-USDT-SWAP perps) with static hyperopt parameters. Log live 7-day rolling Sharpe and win-rate continuously.

**Trigger:** Rolling 7-day Sharpe drops below 0.5 OR daily 200 EMA cross signals macro regime flip.

**Reaction:** LLM ingests last 7 days of performance log + current news sentiment → outputs revised parameter seed ranges as JSON → hyperopt re-runs on last 30 days of OHLCV → if out-of-sample loss improves by ≥5%, hot-deploy updated parameters without bot restart.

## Agents Involved

- **LLM oracle:** Translates macro sentiment context into parameter hypotheses (e.g., "bearish sentiment → tighten stop multiplier, reduce RSI overbought threshold")
- **Hyperopt engine:** Validates LLM-proposed seeds against in-sample data, acts as epistemic check on LLM intuition
- **Strategy executor:** Trades with current best-param set until next trigger fires

## Signals

| Signal | Source | Role |
|--------|--------|------|
| 7-day rolling Sharpe < 0.5 | Live performance log | Trigger |
| Daily 200 EMA cross | Local OHLCV | Regime trigger |
| LLM sentiment score (-1 to +1) | News API + LLM call | Parameter seed bias |
| Hyperopt loss improvement ≥5% | Hyperopt output | Deployment gate |

## Falsification

- REJECT if LLM-seeded hyperopt fails to improve out-of-sample Sharpe vs static parameters across 3 consecutive 30-day evaluation windows
- REJECT if LLM-proposed parameter seeds show no correlation with subsequent out-of-sample performance (null hypothesis: LLM is random seed generator)
- REJECT if re-hyperopt cycle exceeds 4h wall-clock time (deployment lag negates regime-responsiveness)

## Data Sources

- Freqtrade hyperopt engine (local compute)
- CryptoPanic or Santiment news sentiment API
- LLM API (Claude Haiku or GPT-4o-mini for cost efficiency)
- Local OHLCV (Bybit or OKX perpetuals, BTC/ETH primary)

## Regime Dependence

**Regime-transition periods only.** In stable regimes, static well-tuned parameters likely sufficient and the overhead (LLM API cost + hyperopt compute) is wasteful. Maximum value at structural breaks (bull→bear, low-vol→high-vol). Gate the re-trigger to fire at most once per 7 days to prevent overfitting churn.
