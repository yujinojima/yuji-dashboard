---
name: LLM-Filtered Semantic Network Cross-Stock Spillover
id: llm-semantic-network-cross-stock
vertical: equities
sophistication: intermediate
tags: [cross-stock, llm, network, 10-k, spillover, momentum]
sources: [SEC EDGAR 10-K, CRSP daily returns, LLM API]
created: 2026-04-22
cycle: 20260422T132120Z
novelty: 3
evidence: 3
testability: 3
---

## Hypothesis
Firms with LLM-validated economic network links (10-K embedding graph filtered for genuine supply-chain/customer/competitor relationships) exhibit cross-firm return spillovers within 1–5 days of a source-node event. Filtering out spurious textual edges improves Spearman IC vs raw embedding similarity networks.

## Setup → Trigger → Reaction
- **Setup:** Build sparse candidate graph via 10-K disclosure embedding cosine similarity (annual). Submit each candidate edge to an LLM classifier to verify genuine economic relationship. Retain only LLM-confirmed edges. Recompute quarterly as new 10-Ks file.
- **Trigger:** Abnormal return (>1.5 SD rolling z-score) in a source-node firm following earnings/news release.
- **Reaction:** Informed-trader spillover propagates to directly connected firms within 1–5 days. Long (short) connected firms in the same direction as source-node abnormal return, sized by edge weight and network degree of source node.

## Agents Involved
- **Informed traders** — initiate primary-firm position on fundamental catalyst
- **Arbitrageurs** — exploit cross-firm predictability once network topology is known
- **Index rebalancers** — mechanically amplify correlation in high-degree nodes during rebalance windows

## Signals
1. Source-node abnormal return magnitude and direction
2. LLM-validated edge weight between source and target firm
3. Network degree centrality of source node (higher → broader propagation)

## Falsification
- Null: LLM-filtered network generates no statistically significant IC vs random graph over 3-year OOS holdout. Testable via rank-IC t-test against permuted network.
- Spurious-predictability check: run same signal on synthetic zero-predictability data (permuted returns) — must not replicate.

## Data Sources
- SEC EDGAR 10-K annual filings (public)
- CRSP or Yahoo Finance daily returns
- Instruction-tuned LLM (GPT-4o or claude-sonnet) for edge classification

## Regime Dependence
Signal concentrates during earnings seasons and high cross-sectional dispersion regimes. Likely weakens in low-dispersion trending markets and post-LLM-adoption crowding. No explicit regime gate in source paper — add VIX/dispersion filter before live deployment.
