# Play — orderflow-prim-research

**Started:** 2026-05-20
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex/research implementer
**Target:** Research orderflow primitives and define how they should interact with the existing market-state allocator, weighted scoring system, and implemented strategy families.

## Why

The current bot is becoming market-state aware using OHLCV-derived trend, volatility, relative-strength, reclaim/breakdown, and sweep/fakeout labels. Orderflow can become the execution-quality layer that confirms whether a state has real participation behind it.

Best-case upside:

```text
market-state allocator says: strategy eligible
orderflow layer asks: is participation confirming?
score layer asks: is this prim high quality?
→ only the best state + participation setups survive
```

## Optimistic thesis

Orderflow specialization can turn YujiStrategy from price-state aware into liquidity/participation aware.

Potential edge:

- confirm real breakouts vs thin fakeouts
- identify pullback absorption before continuation
- avoid late volatility expansion/chase entries
- detect crowded positioning before reversals
- improve exit timing when flow diverges from price

## Non-negotiables

- Research-only.
- No live/paper trading.
- No exchange/API key use.
- No paid-data assumptions unless clearly marked optional.
- No network backfills unless explicitly approved.
- Do not replace `data/primitive_scores.csv` / locked `final_score`; orderflow features should become candidate prims or modifiers feeding evidence/scoring.
- Freqtrade remains the validator; TradingView/orderflow/context data is not proof by itself.

## Research questions

1. Which orderflow primitives matter most for crypto?
2. Which are feasible with local/free/approved data?
3. How should each interact with current indicators:
   - trend/range
   - volatility compression/expansion
   - relative strength
   - reclaim/breakdown
   - liquidity sweep/fakeout proxy
   - PivotBreakout and Swarm strategy families
4. Which orderflow prims should be confirmation filters vs standalone strategy components?
5. What data schema is needed before backtesting?

## Candidate orderflow primitive families

- CVD / cumulative volume delta
- taker buy/sell imbalance
- open interest expansion/contraction
- funding-rate crowding
- liquidation cluster / liquidation sweep context
- order book imbalance and depth skew
- large trade / volume bubble impulse
- absorption at support/resistance
- delta divergence vs price
- OI + price regime combinations

## Stages

### Stage 1 — Orderflow primitive taxonomy
- **Owner:** Codex/research implementer
- **Action:** Research/order the major crypto orderflow primitives and define each in implementation-ready terms.
- **Output:** `ai-core/plays/notes/2026-05-20-orderflow-prim-taxonomy.md`
- **Acceptance:** For each prim: definition, required data, feasible source types, expected edge, failure mode, timeframe fit, and whether it is confirmation/filter/standalone.
- **Commit:** `docs(orderflow): define primitive taxonomy`

### Stage 2 — Interaction matrix with existing indicators
- **Owner:** Codex/research implementer
- **Action:** Map orderflow primitives against current market-state labels and strategy families.
- **Output:** `ai-core/plays/outputs/orderflow/orderflow-indicator-interaction-matrix.csv`, `ai-core/plays/notes/2026-05-20-orderflow-interaction-matrix.md`
- **Acceptance:** Shows best combinations, e.g. trend_up + normal_vol + rising CVD; breakout + OI expansion; expansion + funding crowding as danger.
- **Commit:** `docs(orderflow): map primitive interactions`

### Stage 3 — Data feasibility and schema
- **Owner:** Codex/research implementer
- **Action:** Identify what can be built now from local data, what requires approved external data, and define storage schemas.
- **Output:** `ai-core/plays/notes/2026-05-20-orderflow-data-feasibility.md`, `ai-core/plays/outputs/orderflow/orderflow_feature_schema.json`
- **Acceptance:** Separates local/free/manual/paid/API sources; no keys required; proposes minimal v0 schema.
- **Commit:** `docs(orderflow): define data feasibility and schema`

### Stage 4 — Scoring and allocator integration design
- **Owner:** Codex/research implementer
- **Action:** Design how orderflow prims should feed the existing scoring/allocator stack without replacing it.
- **Output:** `ai-core/plays/notes/2026-05-20-orderflow-scoring-allocator-design.md`
- **Acceptance:** Defines orderflow as confirmation/filter/quality multiplier; preserves final_score; includes evidence requirements before use.
- **Commit:** `docs(orderflow): design allocator integration`

### Stage 5 — Claude/OpenClaw checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Decide which orderflow prims to prototype first and whether to open an implementation play.
- **Output:** `ai-core/plays/notes/2026-05-20-orderflow-research-checkpoint.md`
- **Acceptance:** Clear recommendation with pros, current direction, next move, and approval boundaries.

## Status

- Stage 1 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 2 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 3 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 4 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 5 — ✅ accepted by Claude/OpenClaw on 2026-05-20
