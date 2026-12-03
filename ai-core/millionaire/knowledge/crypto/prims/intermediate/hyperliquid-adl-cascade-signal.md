---
name: Hyperliquid ADL Cascade Signal
vertical: crypto
sophistication: intermediate
version: 1.0.0
source: github/titouannwtt/freqtrade-fork
date: 2026-04-24
tags: [hyperliquid, perpetuals, liquidation, adl, cascade, forced-unwinding]
impact: 4
confidence: 2
ease: 2
---

## Hypothesis

On Hyperliquid perpetual futures, when large positions approach the Auto-Deleveraging (ADL) threshold, the forced unwind creates a predictable 1–5 minute directional impulse opposite to the unwound position's direction. Detecting ADL risk markers early — via ADL queue rank, funding rate extreme, and basis blow-out — allows a counter-position entry before the cascade completes.

## Setup → Trigger → Reaction

- **Setup**: Monitor Hyperliquid on-chain position data for accounts with large open interest near liquidation/ADL threshold. Pre-condition: funding rate extreme (> |0.05%/8h|) confirms crowded one-sided positioning. Mark-to-index basis > 0.2% signals mechanical stress on the dominant side.
- **Trigger**: ADL queue rank for a major position crosses the top-decile threshold, or a liquidation event activates ADL on a large account (visible via liquidation WebSocket feed).
- **Reaction**: Forced partial or full unwind at market price → directional impulse opposite to the unwound position's direction. Scalpers and arbitrageurs amplify the move. Typically exhausts within 1–5 minutes; mean-reversion agents fade within 15 minutes.

## Agents Involved

- Over-leveraged directional traders: forced out at ADL activation → involuntary market-order flow sets the direction
- Scalpers and arbitrageurs: monitor ADL queue in real-time → front-run the unwind for the initial impulse
- Market makers: widen spreads during the ADL event → reduces available liquidity, amplifies price move

## Signals

1. Hyperliquid ADL queue rank per asset — primary trigger; top-decile rank = danger zone
2. Funding rate extreme (> |0.05%/8h|) — pre-condition confirming crowded directional positioning
3. Mark-to-index basis blow-out (> 0.2%) — leading indicator of imminent mechanical forced unwind

## Falsification

- Prim fails if post-ADL price move is not directionally consistent (opposite to unwound position) in > 55% of historical events
- Prim fails if average directional move is < 0.15% within 5 minutes of ADL trigger
- Prim fails if ADL queue rank is not reliably and consistently observable via Hyperliquid public API endpoints

## Data Sources

- Hyperliquid public REST API: `/info` endpoint (clearinghouse state, ADL queue rank per asset)
- Hyperliquid WebSocket: real-time liquidation event and position change feed
- Historical liquidation data: Hyperliquid explorer, Parsec Finance

## Regime Dependence

**Regime-gated — required for intermediate classification**: ADL cascades are material only in high-leverage trending regimes where large directional bets have accumulated. Pre-filter: funding rate > 0.05%/8h (long-crowded) or < -0.05%/8h (short-crowded). In low-volatility ranging regimes, ADL events are rare and resulting moves are sub-threshold. Do not trade this prim without funding rate pre-filter active.
