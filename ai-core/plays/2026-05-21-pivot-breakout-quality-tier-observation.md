# Play — pivot-breakout-quality-tier-observation

**Started:** 2026-05-21
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Replace blunt hard-block gating with a research-only quality-tier observation layer for `YujiPivotBreakoutStrategy` 4h using market-state + local orderflow proxy features.

## Why

The hard gate experiment proved the wrapper can block entries, but hard blocking reduced total profit versus baseline:

```text
baseline: 41.800 USDT, PF 1.381, max DD 0.960%
state_block_plus_proxy_danger: 33.515 USDT, PF 1.358, max DD 0.747%
```

The right next improvement is not broader blocking. It is quality-tier observation:

```text
trade signal
→ state quality
→ proxy confirmation/danger
→ A/B/C/D tier
→ observe outcomes without suppressing winners too early
```

## Best-case upside

If quality tiers separate strong from weak trades without hard blocking, they become the safer bridge to paper trading:

- A+ / A trades become paper-candidate focus.
- B trades remain normal observation.
- C/D trades become caution/manual-review buckets.
- Later sizing/gating can be based on forward evidence, not a blunt backtest filter.

## Non-negotiables

- Read `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.
- Research-only.
- Local data only.
- No exchange/API keys.
- No network backfills.
- No paper/live trading.
- No active bot config swaps.
- No live container starts/restarts.
- Do not replace `data/primitive_scores.csv` or invent `final_score`.
- Local proxy features are not true orderflow; label them honestly.
- Every Codex stage ends with one Conventional Commit unless marked N/A.

## Inputs

- Baseline + gate evidence:
  - `ai-core/plays/notes/2026-05-20-pivot-gate-checkpoint.md`
  - `ai-core/plays/notes/2026-05-20-pivot-gate-variant-results.md`
- Pivot replay and proxy replay:
  - `ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv`
  - `ai-core/plays/outputs/orderflow/pivot-breakout-orderflow-proxy-replay.csv`
- Local feature dataset:
  - `ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv`
- State labels:
  - `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`
- Strategy wrapper:
  - `freqtrade/user_data/strategies/YujiPivotBacktestGateStrategy.py`

## Proposed quality tiers

Initial v0 idea, to be refined in Stage 1:

```text
A+ = allocator eligible/boost + proxy confirmed + no proxy danger
A  = allocator eligible/boost + proxy neutral + no proxy danger
B  = allocator allow/down-weight but no strong danger
C  = down-weight or mixed evidence
D  = state block or proxy danger, observation only
```

Important: tiers do not suppress trades in this play. They tag and evaluate.

## Validation Gate

This play succeeds only if:

- Quality-tier formula is explicit and replayable.
- Tiers can be assigned to historical PivotBreakout trades.
- Tier performance is compared using profit, PF proxy, win rate, drawdown proxy, trade count, and monthly distribution.
- A live/TradingView observation format is produced for current BTC/ETH/SOL 4h.
- No paper/live execution is started.

## Stages

### Stage 1 — Define quality-tier contract
- **Owner:** Codex
- **Action:** Define exact tier rules from state allocator decision + local proxy confirmation/danger fields.
- **Output:** `ai-core/plays/notes/2026-05-21-pivot-quality-tier-contract.md`
- **Acceptance:** Rules are deterministic, non-blocking, explainable, and preserve caveats.
- **Commit:** `docs(observation): define pivot quality tiers`

### Stage 2 — Build tier assignment tool
- **Owner:** Codex
- **Action:** Implement offline CLI to join PivotBreakout trades/state/proxy artifacts and assign quality tiers.
- **Output:** `ai-core/tradepractice/tools/pivot_quality_tiers.py`
- **Acceptance:** Outputs CSV/JSON/markdown; no network/trading; syntax and help checks pass.
- **Commit:** `feat(observation): add pivot quality tier tool`

### Stage 3 — Generate historical tier performance report
- **Owner:** Codex
- **Action:** Run the tier tool over PivotBreakout historical trades/replay artifacts.
- **Output:** `ai-core/plays/outputs/observation/pivot-quality-tier-history.csv`, `ai-core/plays/notes/2026-05-21-pivot-quality-tier-history.md`
- **Acceptance:** Compares A+/A/B/C/D tiers by trade count, profit, PF proxy, win rate, drawdown proxy, winner retention, and monthly distribution.
- **Commit:** `test(observation): report pivot quality tiers`

### Stage 4 — TradingView/live observation format
- **Owner:** Codex
- **Action:** Produce a research-only live observation template/report for BTC/ETH/SOL 4h using latest state/proxy context.
- **Output:** `ai-core/plays/outputs/observation/pivot-live-observation-template.json`, `ai-core/plays/notes/2026-05-21-pivot-live-observation-format.md`
- **Acceptance:** Shows how to log current TradingView/manual observations into quality tiers; explicitly no trade/paper launch.
- **Commit:** `docs(observation): define pivot live observation format`

### Stage 5 — Claude/OpenClaw checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Decide whether quality tiers justify a paper-trade preparation play or more research.
- **Output:** `ai-core/plays/notes/2026-05-21-pivot-quality-tier-checkpoint.md`
- **Acceptance:** Clear recommendation with pros, current direction, recommended next move, and explicit approval boundary.

## Status

- Stage 1 — ✅ accepted by Claude/OpenClaw on 2026-05-21
- Stage 2 — ✅ accepted by Claude/OpenClaw on 2026-05-21
- Stage 3 — ✅ accepted by Claude/OpenClaw on 2026-05-21
- Stage 4 — ✅ accepted by Claude/OpenClaw on 2026-05-21
- Stage 5 — ✅ accepted by Claude/OpenClaw on 2026-05-21
