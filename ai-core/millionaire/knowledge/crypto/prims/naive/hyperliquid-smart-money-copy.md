---
name: hyperliquid-smart-money-copy
vertical: crypto
sophistication: naive
impact: 3
confidence: 2
ease: 3
sources:
  - djienne/COPY_WALLET_HYPERLIQUID (GitHub, 28 stars, active 2026-04-19)
tags: [copy-trading, hyperliquid, on-chain, smart-money, freqtrade]
---

## Hypothesis

Hyperliquid's public on-chain position API makes every wallet's perpetual futures positions readable without authentication. A follower bot that polls a target high-performing wallet, scales position deltas by account-value ratio, and applies missed-trade recovery can systematically capture the target's alpha at smaller account size — net of latency slippage and fees.

## Setup → Trigger → Reaction

**Setup**: Select a target Hyperliquid wallet with verified positive P&L over ≥30 days (via Hyperliquid leaderboard or manual audit). Compute `size_scalar = follower_account_value / target_account_value`. Set polling interval 30–60 s.

**Trigger**: Position delta detected on target wallet — open, increase, decrease, or close — via Hyperliquid public position API diff against prior snapshot.

**Reaction**: Mirror the delta on follower account using `size_scalar`, capped by `max_position_pct` per pair. Long-only filter active: skip all short opens. On reconnect or startup, recovery agent diffs follower live positions vs target snapshot and fills gaps.

## Agents Involved

- **Watcher**: Polls Hyperliquid public REST position endpoint, diffs current vs prior snapshot, emits typed change events (OPEN / CLOSE / RESIZE).
- **Sizer**: Applies `size_scalar`; enforces per-position cap to bound single-exposure risk.
- **Recovery**: Detects and corrects position gaps caused by polling misses or restarts; prevents runaway divergence between follower and target state.

## Signals

| Signal | Source | Role |
|--------|--------|------|
| Target wallet position delta | Hyperliquid public REST API (no auth) | Primary entry/exit driver |
| Account value ratio | Follower equity / target equity | Position size scalar |
| Position history CSV | Local persistence layer | Missed-trade detection baseline |

## Falsification

- Follower 90-day Sharpe ≤ 0 after fees → target alpha is illusory or fully consumed by latency slippage.
- Mean entry slippage > 0.15% on average → polling lag degrades edge below fee drag threshold.
- Target wallet P&L degrades once follower AUM exceeds ~20% of target AUM → crowding destroys signal.
- Missed-trade recovery triggers > 3×/week → polling interval too coarse; strategy operationally unreliable.

## Data Sources

- Hyperliquid public REST API — position endpoint (unauthenticated read for any wallet address)
- Hyperliquid leaderboard — target wallet discovery and pre-selection screening
- Freqtrade trade log — follower performance audit and slippage measurement

## Regime Dependence

Naive prim: no explicit regime gate. The follower implicitly inherits the target wallet's regime decisions, including drawdown exposure during stress events. Elevation path to intermediate: add a crypto-stress gate (e.g., BTC 7-day drawdown > 20%) that pauses following to avoid blindly replicating into a capitulation event. Further elevation to sophisticated: multi-wallet ensemble with dynamic allocation weighted by recent per-wallet Sharpe.
