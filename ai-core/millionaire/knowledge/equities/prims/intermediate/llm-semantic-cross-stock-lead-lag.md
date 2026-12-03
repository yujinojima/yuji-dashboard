---
name: LLM-Filtered Semantic Cross-Stock Lead-Lag
id: llm-semantic-cross-stock-lead-lag
vertical: equities
sophistication: intermediate
impact: 3
confidence: 3
ease: 2
source: "Huang, Fan, Hu, Ye (2026) arXiv:2604.19476"
date_added: "2026-04-26"
---

## Hypothesis
Raw 10-K embedding similarity generates spurious cross-stock edges because textual proximity ≠ economic connection. LLM filtering of the candidate graph by economic relationship type (supplier/customer/competitor/peer) isolates genuine lead-lag linkages. Hub stocks in the validated semantic network exhibit measurable 1–5 day return predictability for their economically-linked satellites, direction dependent on relationship type.

## Setup → Trigger → Reaction
- **Setup**: Sparse candidate network built from 10-K embedding cosine similarity (top-K edges per node); each candidate edge classified by LLM as {SUPPLIER, CUSTOMER, COMPETITOR, PEER, SPURIOUS}. Only non-SPURIOUS edges retained.
- **Trigger**: Hub node (high-degree stock in validated network) experiences 1-day return exceeding ±1.5σ on volume confirmation.
- **Reaction**: Satellite stocks with LLM-validated economic links to the hub exhibit predictable directional follow-through within 1–5 trading days. SUPPLIER/CUSTOMER edges: directional (hub up → satellite up). COMPETITOR edges: inverse (hub up → satellite underperforms).

## Agents Involved
- **Informed analysts**: cross-stock research linking hub catalyst to satellite fundamentals; delayed by sell-side coverage lag
- **Passive/index funds**: sector rebalancing creates correlated flows that confirm but lag the signal
- **Quants**: standard sector-neutral models miss inter-sector supply-chain links captured here

## Signals
1. LLM-validated economic edge exists between hub and satellite stocks
2. Hub 1-day return magnitude > 1.5σ (trailing 20-day realized vol)
3. Hub move confirmed by volume (>1.2× 20-day avg)
4. Edge type determines trade direction: SUPPLIER/CUSTOMER = follow; COMPETITOR = fade
5. Satellite has not already moved > 0.5σ on same day (early movers excluded)

## Falsification
- If LLM-filtered edges show IC ≤ raw embedding-similarity edges, LLM filtering adds no value
- If satellite IC is fully explained by sector/industry ETF factor loading, signal is a sector-rotation proxy
- Out-of-sample Spearman IC < 0.05 after transaction costs = invalidated
- If edge classification degrades for 10-K filings > 2 years old (stale supply chains), requires annual network rebuild

## Data Sources
- SEC EDGAR 10-K filings (annual, 2015–present)
- LLM API for edge classification (Claude Sonnet 4.6 or equivalent)
- Daily OHLCV for S&P 500 / Russell 1000 constituents
- Sector/industry classification (GICS) for factor neutralization

## Regime Dependence
- Strongest in low-VIX, high-cross-sectional-dispersion regimes (idiosyncratic moves dominate)
- Degrades in systemic risk-off (cross-asset correlations → 1, all edges collapse to market factor)
- Supply-chain edges more predictive during earnings season; competitive edges during macro sector rotations
- Network must be rebuilt annually as 10-K filings update; stale edges reduce IC
