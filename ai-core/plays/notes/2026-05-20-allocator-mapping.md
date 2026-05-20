# Allocator strategy/prim mapping — Stage 1

Play: `ai-core/plays/2026-05-20-state-aware-allocator-prototype.md`  
Stage: 1 — Strategy/prim mapping contract  
Status: research-only mapping complete; no trading action, no network, no secrets.

## Output

- Mapping JSON: `ai-core/plays/outputs/allocator/strategy_prim_map.json`
- Score source: `data/primitive_scores.csv`
- State-performance source: `ai-core/plays/outputs/market-state-performance/prim-state-performance.csv`
- Context sources read first:
  - `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md`
  - `ai-core/plays/notes/2026-05-20-allocator-readiness-checkpoint.md`
  - `ai-core/plays/notes/2026-05-20-prim-state-performance-summary.md`

## Contract rules

- Freqtrade/backtest evidence remains the validator.
- `data/primitive_scores.csv` and locked `final_score` remain the ranking layer.
- If a score row is missing or has blank `final_score`, use `UNSCORED/TEST` and do **not** invent a score.
- Candidate boosters/filters are allocator research inputs only, not live/paper permissions.

## Strategy mappings

### `YujiPivotBreakoutStrategy`

- **Prim/proxy:** `structural-pivot-breakout`
- **Timeframe:** `4h`
- **Score-row status:** `MISSING` in `data/primitive_scores.csv`; mapped as `UNSCORED/TEST`; `final_score=null`.
- **Current evidence source:** `prim-state-performance.csv`, `stage2_pivot_breakout_4h`; 8 walk windows plus `ALL_WINDOWS` aggregate; 168 aggregate trades; 83.6255 aggregate profit %.

Candidate boosters:

- `trend_vs_range=trend_up` — 137 trades, 73.9192 profit %.
- `volatility_compression_expansion=normal_vol` — 92 trades, 94.3385 profit %.
- `liquidity_sweep_fakeout_proxy=upside_breakout` — 39 trades, 82.8347 profit %.
- `relative_strength_vs_btc_eth in {inline, outperform}` — positive buckets; `strong_underperform` was also positive in the matrix but should be treated cautiously.

Candidate filters / weight-downs:

- `volatility_compression_expansion in {compression, expansion}` — weak/negative buckets.
- `relative_strength_vs_btc_eth=underperform` — 16 trades, -9.1706 profit %.
- `liquidity_sweep_fakeout_proxy=none` — 70 trades, -20.5030 profit %; not a hard filter yet because interpretation needs review.

Caveats:

- No score row exists yet, so this cannot be ranked by `final_score` until a controlled row/mapping is created.
- Bucket rules are candidates; low-n and per-window slices should be confidence-penalized.
- Exit diagnostics remain incomplete/approximate.

### `YujiSwarmStrategy`

- **Prim/proxy:** composite `ema-pullback-dynamic-support + mtf-momentum-alignment`
- **Timeframe:** `1h`
- **Score-row status:** both proxy rows are present in `data/primitive_scores.csv`, but both are `UNSCORED/TEST` with blank `final_score`; no composite score invented.
- **Current evidence source:** `prim-state-performance.csv`, `stage3_one_hour_swarm`; timerange `20250101-20260409`; 37 aggregate trades; 9.1198 aggregate profit %.

Candidate boosters:

- `trend_vs_range=trend_up` — 28 trades, 18.7770 profit %.
- `volatility_compression_expansion=normal_vol` — 21 trades, 17.1696 profit %.
- `relative_strength_vs_btc_eth=outperform` — 16 trades, 7.1916 profit %.

Candidate filters / weight-downs:

- `trend_vs_range=range` — chop risk for EMA/momentum logic.
- `volatility_compression_expansion=expansion` — 13 trades, -12.3464 profit %.
- `relative_strength_vs_btc_eth=underperform` — 10 trades, -5.6982 profit %.
- `liquidity_sweep_fakeout_proxy=none` — 28 trades, -6.8769 profit %; use as confidence penalty rather than a hard kill initially.

Caveats:

- Evidence is promising but single-window and lower confidence than the 4h pivot-breakout mapping.
- No composite `final_score` should be synthesized from the two UNSCORED proxy rows.
- SOL 1h history is uneven before 2025 and exit diagnostics remain unavailable/approximate.

## Pros / current direction / recommended next move

- **Pros:** This gives the allocator a clean, explicit contract for implemented strategies without pretending score evidence exists where it does not.
- **Current direction:** Keep allocator work as an explainable research gate: quality layer × state-fit layer × confidence layer.
- **Recommended next move:** After review/acceptance, Stage 2 can build the offline allocator decision tool that reads this mapping, the latest state labels, state-performance matrix, and `primitive_scores.csv`.

## Approval boundary

This mapping does not approve paper trading, live trading, container restarts, config changes, pushes, or exchange interaction.
