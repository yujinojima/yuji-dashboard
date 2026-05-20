# Play — local-orderflow-proxy-features

**Started:** 2026-05-20
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Build local OHLCV-derived orderflow proxy features and test whether they improve the already-promising PivotBreakout 4h state-gated replay path.

## Why

Orderflow research concluded that true CVD/OI/funding/liquidation/orderbook features need explicit external-data approval later. But we can build local proxy features now from existing OHLCV and market-state labels.

Best-case upside:

```text
PivotBreakout state gate finds good regimes
+ local orderflow proxies confirm real participation/acceptance
→ fewer fake breakouts
→ stronger PF / drawdown / winner-retention profile
```

## Non-negotiables

- Read `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.
- Research-only.
- Local data only.
- No exchange/API keys.
- No network backfills.
- No paid data.
- No paper/live trading.
- No live container starts/restarts.
- No strategy behavior changes in active bots.
- Do not replace `data/primitive_scores.csv` / locked `final_score`.
- Label every feature honestly as local/proxy, not true orderflow.
- Every Codex stage ends with one Conventional Commit unless marked N/A.

## Inputs

Use existing local artifacts first:

- Local Freqtrade OHLCV data under `freqtrade/user_data/data`.
- Market-state labels:
  - `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`
- Pivot replay output:
  - `ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv`
- Orderflow schema/design:
  - `ai-core/plays/outputs/orderflow/orderflow_feature_schema.json`
  - `ai-core/plays/notes/2026-05-20-orderflow-research-checkpoint.md`
  - `ai-core/plays/notes/2026-05-20-orderflow-scoring-allocator-design.md`

## Target proxy features v0

- `volume_impulse_zscore`
- `close_location_value`
- `profile_acceptance`
- `profile_rejection`
- `distance_to_poc_pct`
- `value_area_position`
- `absorption_support_proxy`
- `absorption_resistance_proxy`
- `sweep_reclaim_volume_confirmed`
- `late_volume_climax_proxy`

## Validation Gate

This play succeeds only if:

- Feature generator runs offline on Binance 4h BTC/ETH/SOL local data.
- Feature outputs follow the orderflow schema where practical.
- Features join cleanly to PivotBreakout replay trades by pair/timeframe/open timestamp.
- Report compares allocator-only vs allocator+proxy-confirmed groups.
- No true orderflow claims are made for candle-derived proxies.

## Stages

### Stage 1 — Local data inventory and feature definitions
- **Owner:** Codex
- **Action:** Inventory available 4h OHLCV files and define exact formulas for each v0 proxy feature.
- **Output:** `ai-core/plays/notes/2026-05-20-local-orderflow-proxy-definitions.md`
- **Acceptance:** Includes formulas, required columns, lookbacks, interpretation, caveats, and join keys.
- **Commit:** `docs(orderflow): define local proxy formulas`

### Stage 2 — Build local proxy feature generator
- **Owner:** Codex
- **Action:** Implement an offline CLI that reads local OHLCV and writes orderflow proxy feature rows for Binance 4h BTC/ETH/SOL.
- **Output:** `ai-core/tradepractice/tools/local_orderflow_proxy_features.py`
- **Acceptance:** CLI supports pair/timeframe/input/output args, emits CSV, runs `python3 -m py_compile`, and does not use network/API/secrets.
- **Commit:** `feat(orderflow): generate local proxy features`

### Stage 3 — Generate Binance 4h proxy feature dataset
- **Owner:** Codex
- **Action:** Run the generator for BTC/ETH/SOL 4h and produce feature outputs plus summary.
- **Output:** `ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv`, `ai-core/plays/notes/2026-05-20-local-orderflow-proxy-generation.md`
- **Acceptance:** Reports row counts, pair coverage, date range, feature distributions, and caveats.
- **Commit:** `test(orderflow): generate local proxy features`

### Stage 4 — Join proxies to PivotBreakout replay
- **Owner:** Codex
- **Action:** Join generated proxy features to `replay-pivot-breakout-4h.csv` and compare allocator-only vs allocator+proxy-confirmed groups.
- **Output:** `ai-core/plays/outputs/orderflow/pivot-breakout-orderflow-proxy-replay.csv`, `ai-core/plays/notes/2026-05-20-pivot-breakout-orderflow-proxy-replay.md`
- **Acceptance:** Shows whether proxy confirmation improves PF proxy, drawdown proxy, win rate, trade count, and winner retention.
- **Commit:** `test(orderflow): replay pivot breakout proxies`

### Stage 5 — Claude/OpenClaw checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Review whether local proxy orderflow improves the PivotBreakout state-gate path and decide next build.
- **Output:** `ai-core/plays/notes/2026-05-20-local-orderflow-proxy-checkpoint.md`
- **Acceptance:** Clear recommendation with pros, current direction, next move, and approval boundary.

## Status

- Stage 1 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 2 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 3 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 4 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 5 — ✅ accepted by Claude/OpenClaw on 2026-05-20
