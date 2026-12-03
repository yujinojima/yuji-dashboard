---
prim: pre-resolution-spread-compression-signal
level: naive
project: polymarket
axis: 49
parent: none (new axis — CLOB microstructure informed-certainty layer; orthogonal to
  obi-informed-directional which tracks directional order imbalance, not spread compression rate)
updated: 2026-04-25
---

# Pre-Resolution Spread Compression Signal

## Rule
In the 4–8h window before resolution, the rate of bid-ask spread compression on
Polymarket's CLOB encodes MM adverse-selection exposure: fast compression (≥50%) signals
informed consensus → price is likely correct; slow/absent compression (≤20%) signals MMs
widening defensively against informed contradictory flow → current price is likely wrong.

## Mechanism
Glosten-Milgrom (1985): equilibrium bid-ask spread = 2 × P(informed) × |V_true − mid|.
As resolution approaches, V_true converges to 0 or 1 for binary markets. IF no informed
trader has private contradictory information, MMs see no adverse selection pressure → they
allow quotes to compress naturally (spread narrows). IF informed traders are placing large
directional bets that contradict current price, MMs observe heavy adverse selection → they
widen quotes defensively to preserve profitability.

The signal is a second derivative:
- Spread compression ≥50% in 4h = natural convergence = no adverse-selection pressure =
  informed traders AGREE with current price
- Spread compression ≤20% (or expansion) = MM defensive widening = informed traders
  DISAGREE with current price

This is orthogonal to OBI (axis: obi-informed-directional), which measures direction of
order flow. Spread compression measures whether MMs are defending, regardless of direction.

## Edges (charter §Exit Edge)
- entry_edge: enter after spread compression rate is computed at T−4h (2h after window opens)
- exit_edge: 30 min before scheduled resolution OR price crosses 50% threshold (reversal case)
- risk_edge: stop if FM2 triggers (late-breaking news event widens spread legitimately)

## Conditions
- Works when: resolution ≥ 4h away; liquidity ≥ $5,000; price between 20–80%; stable
  information environment (no breaking news in T−8h window); ≥3 CLOB quote updates per hour
- Fails when: FM1 (thin market — 1-2 MMs controlling all quotes; spread reflects inventory
  not adverse selection); FM2 (late-breaking news changes fundamentals during the 4h window);
  FM3 (adjacent batch settlement drains liquidity across all open markets simultaneously);
  FM4 (4h window miscalibrated — some market types need 12h, others 1h);
  FM5 (automated MM bots maintain fixed spreads regardless of adverse selection)
- Best pairs: high-liquidity political and macro outcome markets ($50k+); well-established
  resolution criteria (no oracle ambiguity risk)
- Best timeframe: T−8h to T−4h observation window; T−4h entry; T−30min close

## Evidence
- Source: theoretical (Glosten-Milgrom 1985 equilibrium spread model)
- Certainty: guess (no empirical validation; mechanism is theoretically grounded but
  untested on binary prediction markets)
- Data: N=0; no backtest; DRY_RUN only
- Citation:
  - Glosten, L.R. & Milgrom, P.R. (1985). Bid, ask and transaction prices in a specialist
    market with heterogeneously informed traders. Journal of Financial Economics, 14(1), 71–100.
  - Kyle, A.S. (1985). Continuous auctions and insider trading. Econometrica, 53(6), 1315–1335.
    (corroborates: informed trading volume predicts price movement even without directional OBI)

## Failure Mode Candidates (charter §Falsification)
- FM1: Thin market (≤2 active MMs) — spread dynamics reflect LP inventory, not adverse selection
- FM2: Late-breaking news within T−8h window (legitimate spread widening, not defensive)
- FM3: Polymarket batch settlement in adjacent markets drains shared LP capital, widens all spreads
- FM4: Window calibration error — 4h is not the right window for all market types
- FM5: Automated MM bots maintain constant or near-constant spreads (no adverse-selection response)
- FM6: Resolution criteria ambiguity causes spread widening that mimics FM signal (false doubt)

## Implementation
- Data: Polymarket CLOB API (gamma.polymarket.com or direct CLOB endpoint) — bid/ask at
  discrete timestamps T−8h, T−6h, T−4h, T−2h
- Indicator: spread_compression_rate = (spread_T-8h − spread_T-4h) / spread_T-8h
- Confirmation signal: spread_compression_rate ≥ 0.50 AND price ≥ 0.70 → momentum_conf = 1
- Doubt signal: spread_compression_rate ≤ 0.20 AND price ≥ 0.70 → doubt_flag = 1
  (symmetric for price ≤ 0.30: compression → momentum, no compression → doubt)
- Hyperopt space: compression_threshold_high ∈ [0.40, 0.70]; compression_threshold_low ∈ [0.10, 0.30];
  window_start ∈ [6h, 12h]; window_end ∈ [3h, 6h]

## Promotion Gate Status
- G1 (n≥50 resolved markets with CLOB data): PENDING
- G2 (AUC > price-only baseline): PENDING
- G3 (logistic regression p < 0.05 for spread_compression_rate coefficient): PENDING
- G4 (FM1–FM6 tested in held-out sample): PENDING
- All clauses BLOCKING — naive tier only
