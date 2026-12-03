---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:43:25+10:00
cycle: 5
---

---

## Prim: gamma-defined-resolution-date-basket
**Level:** Naive
**Project:** Polymarket
**Parent:** none (new prim class)

### Rule
Build a delta-neutral basket of ≥8 PM binary markets (mid ∈ [0.30, 0.70], days-to-resolution ∈ [1, 7], pairwise outcome-ρ < 0.20); weight long-YES and long-NO positions to minimize aggregate portfolio delta ≈ 0; hold all legs to resolution; collect E[|resolution − entry_mid|] − fees per position.

### Mechanism
PM binary markets near resolution carry embedded convexity — resolution moves price from ~0.5 to 0 or 1 (a ±50pp discrete jump). PM has no options layer, so gamma-equivalent exposure is only accessible via basket construction. A delta-neutral basket is long realized variance without directional exposure. Expected value per position = E[|X − entry_mid|] − fees ≈ 48–49pp gross per qualifying position, scaled to basket notional (3–8pp/week estimated).

Different crowds hold YES and NO on each market; no participant maintains a joint delta book across uncorrelated markets. The basket constructor is the sole participant with a portfolio-level convexity view.

### Conditions
- **Works when:** ≥8 qualifying uncorrelated markets simultaneously available; PM fees < convexity per position (~2pp threshold); outcome clusters genuinely independent
- **Fails when:** macro cascade correlation spike (FM1); fee breach (FM2); <8 qualifying markets (FM3); delta drift between rebalances (FM4)
- **Best market selection:** mix clusters — sports + geopolitics + science + crypto; never >3 from same event cluster
- **Best timeframe:** 1–7d hold; daily delta rebalance

### Evidence
- **Source:** paper analogy + research note
- **Certainty:** hypothesis
- **Data:** 35/50 polymarket-native research score (Edge 6, Cap 8, Evi 7, Impl 6, Moat 8); E[|X−0.5|] for Bernoulli(0.5) = 0.50 (exact); net estimated 3–8pp/week on basket notional
- **Citation:** Augenblick & Rabin (2021 JET) — PM belief volatility; Black-Scholes gamma analogy; `knowledge/raw-research/polymarket-native/2026-04-24.md` Candidate 6

### Limitations
No backtest. LP solver required. Correlation structure estimated, not empirical. Basket qualification frequency unknown. Delta is approximated as 2×mid − 1.

### Conditions Log Entry
- Works when: ≥8 uncorrelated PM binaries in [0.30, 0.70] × [1, 7d]; delta-neutral LP achievable; fees < 2pp/leg
- Fails when: macro cascade (FM1); fee breach (FM2); basket formation failure (FM3); delta drift (FM4)
- Last validated: never (analyst-polymarket-cycle-2, 2026-04-24; DRY_RUN)

---

**Bonus intra-sophisticated refinement:** `favourite-longshot-bias-fade` anchor #11 added — QuantPedia (2026-04-17) "Exploiting Mean-Reversion in Decentralized Prediction Markets: Evidence from Polymarket Binary Contracts" — its first direct PM-specific empirical study. Prior 10 anchors were all indirect structural analogies.

**Bank state:** polymarket 25N(+1) / 27I / 31S. Commit `0eb900e`.
