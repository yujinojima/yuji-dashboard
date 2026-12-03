---
prim: information-shock-overshoot-fade
level: naive
project: polymarket
parent: none (new axis — post-shock reversion)
updated: 2026-04-25
---

## Prim: information-shock-overshoot-fade
**Level:** naive (DISCOVER — analyst-polymarket-cycle-4, 2026-04-25)
**Project:** polymarket
**Axis:** 47 (post-shock reversion — first counter-momentum axis in polymarket library)

### Rule

When |ΔP_2h| > 10pp in a Polymarket binary market, and the 4h post-shock bar shows no continuation (|ΔP_4h| < 3pp or reversion started), fade the shock direction. Hold 12-48h. α = 0.04 Kelly (naive tier). Exit at 48h, 5pp reversion, or if shock resumes >5pp.

### Mechanism

Binary prediction market participants overreact to information shocks via the representativeness heuristic. Sophisticated traders delay correction 12-48h due to thin liquidity. QuantPedia (2026-04-17) empirically documents this mean-reversion pattern specifically in Polymarket binary contracts.

### Edges
- entry_edge: 4h post-shock bar confirms no continuation
- exit_edge: 48h hard stop OR 5pp reversion target
- risk_edge: shock resumes >5pp in original direction within 12h → close

### Evidence
- Source: QuantPedia empirical (Polymarket-specific) + De Bondt & Thaler (1985), Jegadeesh & Titman (1993), Kahneman & Tversky (1974)
- Certainty: hypothesis
- Data: 0 trades (naive, no backtest)

### Failure Modes
FM1 (shock genuine → no reversion) | FM2 (fees consume reversion) | FM3 (thin liquidity → entry spread) | FM4 (10pp threshold miscalibrated) | FM5 (market resolves before reversion) | FM6 (sophisticated arb already corrected)

### Conditions Log Entry
- Works when: genuine overreaction; liquidity ≥ $5k; ≥72h to resolution
- Fails when: FM1–FM6 per taxonomy
- Last validated: never (naive DISCOVER — analyst-polymarket-cycle-4, 2026-04-25; DRY_RUN)

### Promotion Gate
3 PASS (failure modes documented, no lookahead via 4h confirmation, risk_edge defined) / 5 BLOCKING (≥100 trades, positive expectancy, ≥2 regimes, backtest evidence, exit behaviour — all resolve on data collection)
