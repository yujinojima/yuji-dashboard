---
name: LLM-Filtered Semantic Cross-Stock Momentum
id: llm-filtered-semantic-cross-stock-momentum
vertical: equities
sophistication: intermediate
impact: 3
confidence: 3
ease: 2
source: "Huang et al. (2026) arxiv:2604.19476 — LLM-augmented 10-K semantic networks"
date_added: 2026-04-23
status: active
---

## Hypothesis

Cross-stock return predictability flows through genuine economic linkages (supply chain, customer, competitor). Filtering 10-K embedding similarity graphs via LLM economic plausibility classification removes spurious textual proximity edges. Stocks connected by LLM-validated edges exhibit stronger lead-lag return predictability than unfiltered networks at equivalent edge density.

## Setup → Trigger → Reaction

- **Setup:** Annual 10-K filings → sentence embeddings → cosine-similarity candidate graph; LLM (GPT-4 class) classifies each edge as economically real (supply chain, customer, competitor) or spurious textual overlap.
- **Trigger:** Anchor node has a significant return event (±2σ daily move).
- **Reaction:** LLM-validated network neighbors reprice with 1–5 day lag as genuine economic linkage information propagates; spurious neighbors show no systematic drift — this spread is the alpha.

## Agents Involved

- **Supply-chain arbitrageurs:** slow to process all network implications of a single anchor event
- **Index rebalancers:** indiscriminate selling amplifies anchor move, creating neighbor mispricing
- **Fundamental analysts:** mid-cap coverage gaps extend lag window for validated neighbors

## Signals

1. **LLM edge validity score:** classification confidence that link is economically real
2. **Anchor return signal:** anchor t-1 signed return × edge strength
3. **Propagation window:** 1–5 trading days post-anchor event

## Falsification

- LLM-filtered network shows no predictability advantage over random same-density graph
- Out-of-sample IC ≤ 0 for LLM-validated edges on post-2023 10-K filings
- Unfiltered similarity network at same density matches LLM-filtered IC within 5%

## Data Sources

- SEC EDGAR full-text 10-K filings
- Embedding model: text-embedding-3-large or equivalent
- LLM classifier: GPT-4o / Claude for edge validation
- Returns: CRSP daily

## Regime Dependence

- Stronger in low-liquidity / low-coverage periods where information travels slowly
- Network stales between annual filing cycles; signal freshest in March–May post-10-K season
- Supply-chain disruption events (tariff shocks, logistics crises) amplify signal magnitude but widen prediction intervals
