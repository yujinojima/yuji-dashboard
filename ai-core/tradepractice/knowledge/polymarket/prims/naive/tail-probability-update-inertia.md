---
prim: tail-probability-update-inertia
level: naive
project: polymarket
axis: 52
parent: none (new axis 52 — probability-compression update-inertia layer; distinct from
  favourite-longshot-bias-fade which addresses static mispricing, and information-shock-overshoot-fade
  which addresses overshoot at moderate probabilities; this addresses dynamic under-reaction
  specifically at extreme probabilities)
updated: 2026-04-25
---

# Tail Probability Update Inertia

## Rule
When significant information arrives in a Polymarket market trading at extreme probability
(< 12% or > 88%), the initial 0–2h price move captures only ~40–60% of the full Bayesian
update. Follow the direction of the initial move with a position held 4–8h to capture the
lagged remainder.

## Mechanism
Three converging forces produce systematic under-reaction to information at extreme
probabilities:

**1. MM adverse-selection asymmetry (Glosten-Milgrom 1985)**
At extreme probabilities, a market maker's maximum loss per share is bounded by the
probability itself (at p=0.05, the MM loses at most $0.05/share if the event resolves YES).
Lower adverse-selection cost at extremes reduces urgency to update quotes. MMs at moderate
probabilities (p≈0.50) face maximum possible adverse selection — they update aggressively
to avoid being picked off. At extremes, the rational MM response to new information is
measured re-pricing, not immediate full convergence.

**2. Informed trader market selection**
Informed traders prefer markets where information has high price elasticity — i.e., where
a given unit of private information produces a large price move. At p=0.05 → p=0.10
(doubling), the absolute move is +5pp; at p=0.45 → p=0.55, it is +10pp. Informed traders
route to moderate-probability markets first. Extreme-probability markets receive informed
flow last, after the primary trade has been executed elsewhere or the information has
partially propagated.

**3. Prelec-Gonzalez probability weighting (Prelec 1998; Gonzalez & Wu 1999)**
Agents systematically under-weight probability updates at extremes relative to moderate
ranges. An update from p=0.05 to p=0.10 is perceived as "still very unlikely" — subjective
probability increases by less than the objective increment. This creates systematic
under-reaction to news at tail probabilities, with the full update trickling in as the
psychological recalibration catches up over hours.

Combined effect: ~40–60% of the warranted probability shift arrives in the initial 0–2h
post-news; the remaining 40–60% arrives over 4–12h. This update-lag is larger at extremes
than at moderate probabilities (30–70%), where full adjustment is faster due to higher
attention, higher information elasticity, and more aggressive MM re-pricing.

## Edges (charter §Exit Edge)
- entry_edge: price in extreme zone (< 0.12 or > 0.88) + identifiable information event
  in prior 2h + initial price move ≥ 2pp in single direction → enter in direction of move
- exit_edge: T+8h from entry OR price crosses 50% extreme boundary back toward 50% by
  > 3pp (reversal invalidation) OR T−2h before scheduled resolution
- risk_edge: if FM1 triggers (reversal > 3pp within 1h of entry), exit immediately; size at
  0.25× fractional Kelly (naive tier, no backtest)

## Conditions
- Works when: market in extreme zone (< 12% or > 88%); identifiable news/information event
  with timestamp; initial price move ≥ 2pp; market liquidity ≥ $5,000; resolution ≥ 12h away
- Fails when: FM1 (information is noise/retracted → reversal); FM2 (sophisticated arb bots
  already price update in < 1h → no lag to capture); FM3 (resolution < 4h away → MM
  adverse-selection cost at extreme is no longer bounded by p; all participants rush to
  resolve → fast convergence); FM4 (extreme probability reflects genuine Bayesian consensus
  with no new information → no update to lag); FM5 (market is illiquid — 1-2 MMs; spread
  cost > expected update capture); FM6 (correlated moderate-probability market has already
  propagated the full update via cross-market arb → extreme market already converged)
- Best pairs: political/macro prediction markets with active MM quoting; markets with
  established resolution criteria (low oracle-ambiguity score); markets with ≥3 active MMs
- Best timeframe: 4–8h holding window post-news; initial move measurement in 0–2h window

## Evidence
- Source: paper (4 theoretical anchors + 1 empirical prediction market study)
- Certainty: guess (no Polymarket-specific validation; mechanism is theoretically grounded
  and empirically supported in adjacent domains but untested on binary prediction markets)
- Data: N=0; no backtest; DRY_RUN only
- Citations:
  - Glosten, L.R. & Milgrom, P.R. (1985). Bid, ask and transaction prices in a specialist
    market with heterogeneously informed traders. Journal of Financial Economics, 14(1), 71–100.
    [MM spread bounded by max adverse-selection loss; loss is p-bounded at extremes]
  - Prelec, D. (1998). The probability weighting function. Econometrica, 66(3), 497–527.
    [S-shaped weighting; under-movement at probability extremes]
  - Gonzalez, R. & Wu, G. (1999). On the shape of the probability weighting function.
    Cognitive Psychology, 38(1), 129–166.
    [Empirical validation of Prelec curve; under-reaction at extremes confirmed]
  - Wolfers, J. & Zitzewitz, E. (2006). Interpreting prediction market prices as
    probabilities. NBER WP 12200. [Documents systematic biases in prediction market pricing
    at extremes; favourite-longshot bias is static; this adds dynamic update component]
  - Tetlock, P. (2005). Expert Political Judgment. Princeton UP.
    [Expert forecaster calibration degrades at extreme probabilities; parallel to
    market-participant under-reaction at extremes]

## Failure Mode Candidates (charter §Falsification)
- FM1 — Noise-driven initial move: many 2pp moves in extreme markets are noise, not
  information → continuation rate not better than chance
- FM2 — Sub-hour arbitrage: professional bot arbitrageurs fully price updates within minutes
  → no 4–12h lag remains for retail to capture
- FM3 — Short time-to-resolution collapses the lag: if resolution < 4h, all parties race
  to converge → normal update-inertia pattern doesn't apply
- FM4 — Extreme probabilities are already efficient: thin markets at < 12% / > 88% are
  dominated by 1–2 informed MMs who ARE updating efficiently → no systematic lag
- FM5 — Cross-market propagation closes the gap: correlated moderate-probability markets
  are traded by same informed participants who also update the extreme market → lag is
  negligible in practice
- FM6 — Favourite-longshot bias confounds: the systematic static mispricing (FL-bias) and
  the dynamic update-inertia are hard to separate; IS backtest must control for static price
  level before measuring continuation vs reversal rate

## Implementation
- Polymarket CLOB WebSocket: track price series per market; flag markets in extreme zone
  (price < 0.12 or > 0.88)
- News detection: news-velocity-informed-directional (axis: news-velocity) or external feed;
  require ΔPrice ≥ 0.02 in 0–2h window as entry confirmation
- Entry: if market in extreme zone AND news event detected AND ΔPrice_0_2h ≥ +0.02 (long)
  or ≤ −0.02 (short relative to YES) → enter
- Exit: T+8h OR |ΔPrice from entry| > 0.03 adverse OR T−2h resolution
- Position: 0.25× fractional Kelly at naive tier; size floor $25, cap $200

## Promotion Gate Status
- ≥100 trades: FAIL — no backtest; axis 52, naive tier
- Positive expectancy: FAIL — not tested
- ≥2 market regimes: FAIL — not tested
- Failure modes documented: PASS — FM1–FM6 defined
- No lookahead bias: CONDITIONAL — news timestamp must precede entry; requires careful
  identification of information arrival time vs market move time
- Clear invalidation rule (risk_edge): PASS — defined above
- Backtest evidence attached: FAIL — pending TEST cycle
- Exit behaviour understood: FAIL — MFE/premature_exit not measured
