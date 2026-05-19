# Crypto Millionaire / Freqtrade Project Memory

Last updated: 2026-05-19

## Strategic relationship

- **Crypto Millionaire is the higher-level research/portfolio orchestration layer.**
- **Freqtrade is the crypto execution, backtest, walk-forward, and validation engine inside that system.**
- Continuing Freqtrade work is not abandoning Crypto Millionaire; it repairs the evidence engine Crypto Millionaire depends on.
- TradePractice remains the scoring/research-loop source for crypto primitives unless a newer Millionaire-specific charter explicitly supersedes it.

## Current direction

Before generating more strategy primitives, finish the historical-data + TradingView context pipeline:

1. Inventory available Freqtrade data/configs.
2. Produce deterministic freshness reports for local OHLCV data.
3. Reconcile duplicate data directories before downloading more data.
4. Use TradingView/Pine primarily for market-state scouting and hypothesis generation.
5. Use Freqtrade/walk-forward as the final validation engine.
6. Use `primitive_scores.csv` / the locked weighted score as the promotion/ranking layer.

## Why this direction is good

- Avoids wasting agent/Codex cycles on strategies validated against stale or incomplete data.
- Prevents TradingView context from becoming blind authority; it becomes a scout, not the judge.
- Keeps Crypto Millionaire decisions grounded in actual Freqtrade results and weighted scoring.
- Reduces false confidence from low-sample Sharpe spikes and cherry-picked windows.

## Weighted scoring system is primary

Use the TradePractice locked score formula as the main strategy quality/ranking layer:

```text
final_score =  0.55 * profit_n
             + 0.15 * ddq_n
             + 0.10 * sharpe_n
             + 0.10 * profit_factor_n
             + 0.10 * trades_per_month_n
```

Rules:

- `final_score` is the main promotion/ranking metric.
- Hard thresholds are only sanity/data-quality guards, not the promotion model.
- Exit diagnostics (`mfe_capture_pct`, `premature_exit_pct`, `missed_continuation_pct`, `mfe_pct`, `force_exit_refine`) stay separate and must not be blended into `final_score`.
- If `force_exit_refine` is true, prioritize exit-refinement work before inventing new entry signals.

## TradingView role

TradingView should be used for market-state scanning and hypothesis generation:

- trend vs range
- volatility squeeze / expansion
- liquidity sweep / fakeout
- relative strength vs BTC/ETH
- BTC dominance / correlation regime
- volume anomalies
- reclaim / breakdown states

TradingView/Pine backtests are useful for quick visual filtering, but Freqtrade/walk-forward remains the final validator.

## Local historical data memory

Yuji recalls downloading roughly 4 years of crypto data locally. Current likely canonical directory:

```text
/home/yuji/Desktop/YujiProject/freqtrade/user_data/data
```

Possible duplicate/suspect directory:

```text
/home/yuji/Desktop/YujiProject/YujiProject/freqtrade/user_data/data
```

Before any new backfill/download:

1. Compare canonical vs duplicate data dirs.
2. Report which is newer/larger and whether files diverge.
3. Prefer existing Binance USDT history when suitable.
4. Only download missing/stale slices after Yuji/operator approval.

## Current play

Active play:

```text
ai-core/plays/2026-05-19-historical-data-backfill.md
```

Status as of 2026-05-19:

- Stage 1 accepted: inventory current data/config matrix.
- Stage 2 accepted: safe dry-run backfill runner.
- Stage 3 next: deterministic data freshness report and data-dir reconciliation.

## Communication preference

Yuji wants proactive management updates that explicitly state:

- pros of decisions made
- current direction
- recommended next move

Agents should not make Yuji repeatedly restate this context.
