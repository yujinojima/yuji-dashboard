# PivotBreakout quality-tier historical report — Stage 3

- Play: `ai-core/plays/2026-05-21-pivot-breakout-quality-tier-observation.md`
- Stage: 3 — Generate historical tier performance report
- Source CSV: `ai-core/plays/outputs/observation/pivot-quality-tier-history.csv`
- Scope: `YujiPivotBreakoutStrategy` / `4h` / Binance `BTC/USDT`, `ETH/USDT`, `SOL/USDT`
- Boundary: **research-only**, **non-blocking**, no paper/live approval.

## Safety boundary

This report is an offline replay/observation artifact only. It does not place trades, start paper trading, start live trading, change active bot configs, start/restart containers, use exchange/API keys, download/backfill network data, or approve any paper/live deployment.

Quality tiers are labels for historical analysis. `A+`/`A` are not trade approvals; `D` is not an automated block instruction.

## Method

Stage 3 ran the Stage 2 offline CLI over the PivotBreakout allocator replay and local proxy replay artifacts:

```bash
python3 ai-core/tradepractice/tools/pivot_quality_tiers.py \
  --csv-out ai-core/plays/outputs/observation/pivot-quality-tier-history.csv \
  --stdout-format summary
```

The CLI assigned deterministic `A+`, `A`, `B`, `C`, and `D` tiers using the Stage 1 contract. Local proxy fields are OHLCV-derived approximations only; they are not true orderflow, CVD, liquidations, taker imbalance, open interest, funding, or order-book data.

## Metric definitions

- `Profit % sum`: sum of replay `profit_pct` for trades in the tier.
- `Profit USDT`: sum of replay `profit_abs` for trades in the tier.
- `PF proxy`: gross positive `profit_pct` divided by absolute gross negative `profit_pct`.
- `Win rate`: percent of trades with `profit_pct > 0`.
- `Drawdown proxy`: max peak-to-trough drawdown of cumulative `profit_pct`, ordered by `open_date` within the tier.
- `Winner retention vs baseline`: tier winners divided by all baseline replay winners.

These are trade-sequence proxy metrics, not Freqtrade-native backtest statistics.

## Baseline replay reference

| Trades | Winners | Profit % sum | Profit USDT | PF proxy | Drawdown proxy |
|---:|---:|---:|---:|---:|---:|
| 168 | 118 | 83.63% | 41.800 | 1.38 | 24.32% |

## Quality-tier comparison

| Tier | Trades | Profit % sum | Profit USDT | PF proxy | Win rate | Drawdown proxy | Winners | Winner retention vs baseline |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| A+ | 22 | 60.61% | 30.242 | 7.19 | 90.91% | 5.69% | 20 | 16.95% |
| A | 32 | 36.46% | 18.199 | 2.45 | 75.00% | 5.69% | 24 | 20.34% |
| B | 25 | 24.31% | 12.159 | 2.10 | 80.00% | 10.18% | 20 | 16.95% |
| C | 59 | -0.69% | -0.299 | 0.99 | 66.10% | 25.58% | 39 | 33.05% |
| D | 30 | -37.06% | -18.502 | 0.52 | 50.00% | 47.27% | 15 | 12.71% |

## Monthly distribution

Each cell is `trades / profit % sum` for that tier in the month.

| Month | A+ | A | B | C | D |
|---|---:|---:|---:|---:|---:|
| 2022-02 | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 1 / 1.20% | 0 / 0.00% |
| 2022-03 | 1 / 3.50% | 2 / 2.40% | 1 / 1.20% | 1 / 1.20% | 1 / 3.50% |
| 2022-04 | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 1 / 1.20% | 0 / 0.00% |
| 2022-07 | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 2 / -3.39% |
| 2022-08 | 0 / 0.00% | 1 / 1.20% | 1 / 1.20% | 3 / -0.99% | 0 / 0.00% |
| 2022-10 | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 2 / -11.37% |
| 2022-11 | 0 / 0.00% | 0 / 0.00% | 2 / 5.13% | 0 / 0.00% | 0 / 0.00% |
| 2023-01 | 2 / 11.48% | 0 / 0.00% | 1 / 3.64% | 1 / 4.40% | 0 / 0.00% |
| 2023-02 | 0 / 0.00% | 0 / 0.00% | 2 / 4.70% | 4 / -1.98% | 1 / -3.79% |
| 2023-03 | 1 / -5.69% | 2 / 2.40% | 1 / -5.69% | 1 / 0.82% | 0 / 0.00% |
| 2023-04 | 1 / 3.50% | 2 / -0.04% | 2 / 0.87% | 4 / 2.54% | 1 / -2.79% |
| 2023-05 | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 1 / 1.20% | 1 / -3.19% |
| 2023-06 | 0 / 0.00% | 0 / 0.00% | 1 / 1.20% | 1 / 1.20% | 0 / 0.00% |
| 2023-07 | 1 / 3.03% | 0 / 0.00% | 0 / 0.00% | 2 / -4.48% | 3 / 5.83% |
| 2023-08 | 1 / 3.50% | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% |
| 2023-10 | 0 / 0.00% | 1 / 1.20% | 0 / 0.00% | 1 / 1.20% | 3 / -7.84% |
| 2023-11 | 0 / 0.00% | 8 / 7.12% | 1 / -4.88% | 1 / 1.20% | 0 / 0.00% |
| 2023-12 | 1 / 1.20% | 1 / 1.20% | 2 / 3.48% | 3 / -0.12% | 2 / 2.67% |
| 2024-01 | 1 / 3.00% | 0 / 0.00% | 0 / 0.00% | 3 / -0.18% | 1 / 3.50% |
| 2024-02 | 1 / 3.78% | 1 / 3.50% | 1 / 3.50% | 1 / 3.50% | 1 / -5.68% |
| 2024-03 | 2 / 5.71% | 0 / 0.00% | 0 / 0.00% | 5 / 6.69% | 2 / 4.97% |
| 2024-04 | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 1 / 1.20% | 0 / 0.00% |
| 2024-05 | 0 / 0.00% | 0 / 0.00% | 1 / 2.94% | 1 / -3.49% | 1 / -5.69% |
| 2024-06 | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 2 / 1.02% | 1 / -5.69% |
| 2024-07 | 1 / 3.50% | 0 / 0.00% | 0 / 0.00% | 2 / -3.19% | 1 / -4.73% |
| 2024-09 | 0 / 0.00% | 1 / -1.23% | 0 / 0.00% | 1 / -1.81% | 1 / 1.20% |
| 2024-10 | 0 / 0.00% | 4 / 1.89% | 1 / 1.20% | 0 / 0.00% | 2 / -4.49% |
| 2024-11 | 1 / 3.50% | 5 / 13.98% | 0 / 0.00% | 1 / 1.44% | 1 / 1.20% |
| 2024-12 | 1 / 2.30% | 0 / 0.00% | 1 / 2.67% | 2 / -11.37% | 0 / 0.00% |
| 2025-01 | 0 / 0.00% | 0 / 0.00% | 1 / -5.69% | 2 / -2.66% | 0 / 0.00% |
| 2025-04 | 0 / 0.00% | 1 / 1.20% | 1 / 1.20% | 1 / 3.50% | 0 / 0.00% |
| 2025-05 | 2 / 9.20% | 1 / 5.24% | 1 / -5.69% | 3 / 5.90% | 1 / -5.69% |
| 2025-06 | 0 / 0.00% | 0 / 0.00% | 1 / 2.82% | 3 / -4.15% | 0 / 0.00% |
| 2025-07 | 1 / 3.50% | 0 / 0.00% | 2 / 7.00% | 3 / -1.10% | 0 / 0.00% |
| 2025-08 | 4 / 5.60% | 1 / 1.33% | 1 / 3.50% | 1 / -5.68% | 0 / 0.00% |
| 2025-09 | 0 / 0.00% | 1 / -4.93% | 0 / 0.00% | 2 / 1.09% | 1 / 2.08% |
| 2025-10 | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 0 / 0.00% | 1 / 2.33% |

## Tier read

- Highest PF proxy tier: `A+` at `7.19` across `22` trades.
- Highest profit-sum tier: `A+` at `60.61%`.
- Weakest profit-sum tier: `D` at `-37.06%`.
- Use this as quality separation evidence only. It does not authorize filtering, sizing, paper trading, or live trading.

## Caveats

- This is a replay over exported historical trades, not a fresh Freqtrade-native gated backtest.
- Tier assignment is categorical and must not be blended into or substituted for the locked `final_score` formula.
- Local proxy confirmation/danger labels are OHLCV-derived approximations, not true exchange orderflow.
- Small tier samples can make PF proxy and drawdown proxy fragile.
- Monthly distribution is descriptive only and should not be read as forward-stable seasonality.
- No paper/live trading, exchange interaction, active config changes, network backfills, or container lifecycle changes are authorized by this report.

## Acceptance mapping

- A+/A/B/C/D trade count comparison: yes.
- Profit comparison: yes (`profit_pct` and `profit_abs`).
- PF proxy comparison: yes.
- Win-rate comparison: yes.
- Drawdown proxy comparison: yes.
- Winner retention comparison: yes.
- Monthly distribution: yes.
- Explicit research-only and non-blocking boundary: yes.
