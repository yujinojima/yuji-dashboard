---
name: Hyperliquid Wallet Alpha Mirroring
id: hyperliquid-wallet-alpha-mirroring
vertical: crypto
sophistication: sophisticated
tags: [copy-trading, behavioral, on-chain, hyperliquid, agent-behavior]
novelty: 3
evidence: 3
testability: 4
ice_score: 36
sources:
  - https://github.com/djienne/COPY_WALLET_HYPERLIQUID
date_added: 2026-04-26
---

## Hypothesis

High-PnL Hyperliquid wallets exhibit persistent alpha over 30-day rolling windows. Mirroring their position opens/increases (long-only) with account-value scaling delivers positive expectancy in trending crypto regimes.

## Setup → Trigger → Reaction

**Setup:** Identify top-decile Hyperliquid wallets by 30-day realised PnL. Monitor via Hyperliquid public REST API (`/info` endpoint: userFills, userState). Maintain a watchlist of 5–10 persistent performers.

**Trigger:** Target wallet opens a new long or increases an existing position by ≥20% of their account notional within a single 1-minute polling window.

**Reaction:** Open proportional long on the same asset in Freqtrade (Hyperliquid connector). Size = `(our_account_value / target_account_value) × target_position_notional`. Exit on target wallet close signal OR own hard stop at 2× ATR(14, 1h) below entry.

## Agents Involved

- **Lead agents:** High-PnL Hyperliquid traders — regime-aware, informed directional bets
- **Follower agents:** Copy-trading bots with 2–30s detection lag providing execution noise
- **Counter-agents:** Market makers widening spreads on assets with detected copy-flow

## Signals

| Signal | Source | Role |
|--------|--------|------|
| Wallet 30-day PnL rank (top decile) | Hyperliquid API | Gate |
| Position notional delta ≥20% | Hyperliquid API | Trigger |
| Asset in top-50 by market cap | remotepairlist.com | Filter |
| ADX > 25 (1h) | Local OHLCV | Regime gate |
| Funding rate > 0.01% | Exchange feed | Directional confirmation |

## Falsification

- REJECT if mirrored positions fail to beat equal-weight random entry over any rolling 30-day window with n ≥ 20 trades
- REJECT if median lag from wallet open to own fill exceeds 30s (execution risk dominates alpha)
- REJECT if top-decile wallet composition churns >80% week-over-week (no persistence in who's alpha)

## Data Sources

- Hyperliquid public API (unauthenticated read for wallet state)
- Freqtrade Hyperliquid connector
- Local OHLCV (ADX filter)
- Exchange funding rate feed

## Regime Dependence

**Trending markets only.** Copy-trading alpha degrades in mean-reverting regimes — follower entries arrive at local exhaustion. Activate when ADX(1h) > 25 OR funding rate persistently positive. Suspend when ADX < 20 for 3+ consecutive hours.
