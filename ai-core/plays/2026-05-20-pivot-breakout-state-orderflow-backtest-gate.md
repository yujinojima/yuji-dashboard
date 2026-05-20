# Play — pivot-breakout-state-orderflow-backtest-gate

**Started:** 2026-05-20
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Run a research-only Freqtrade-native backtest experiment for `YujiPivotBreakoutStrategy` 4h using the state allocator and local orderflow proxy danger/confirmation evidence.

## Why

Replay evidence is now strong:

```text
Baseline PivotBreakout 4h:
  PF proxy 1.38, win rate 70.24%, drawdown proxy 24.32%

State allocator allowed/boosted:
  PF proxy 4.12, win rate 81.97%, drawdown proxy 9.03%

State allocator + local orderflow proxy confirmed:
  PF proxy 7.44, win rate 91.67%, drawdown proxy 5.69%
```

The next step is a true backtest-gate experiment, not paper/live. Replay attribution showed promise; Freqtrade-native backtests must test whether gating changes actual strategy results in a valid way.

## Best-case upside

PivotBreakout becomes the first strategy family with a validated three-layer quality path:

```text
strategy signal
→ state allocator filter
→ local orderflow proxy danger/confirmation layer
→ Freqtrade-native metric improvement
```

If this holds, it gives us a strong candidate for future paper-trade preparation.

## Non-negotiables

- Read `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.
- Research-only.
- Local data only.
- No exchange/API keys.
- No network backfills.
- No paper/live trading.
- No active bot config swaps.
- No live container starts/restarts.
- Use throwaway backtest runner only: `docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting`.
- Do not reconfigure a live container.
- Do not replace `data/primitive_scores.csv` or invent `final_score`.
- Local proxy features are not true orderflow; label them honestly.
- Every Codex stage ends with one Conventional Commit unless marked N/A.

## Inputs

- Strategy under test: `YujiPivotBreakoutStrategy`
- Timeframe: `4h`
- Pairs: BTC/USDT, ETH/USDT, SOL/USDT
- Config: `freqtrade/user_data/config-binance-usdt.json`
- State replay evidence:
  - `ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv`
- Local proxy replay evidence:
  - `ai-core/plays/outputs/orderflow/pivot-breakout-orderflow-proxy-replay.csv`
- Local proxy feature dataset:
  - `ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv`
- Market-state labels:
  - `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`

## Experiment variants

Do not jump straight to hard proxy confirmation. Replay showed non-confirmed allowed/boosted trades are still profitable.

Recommended variants:

1. `baseline` — original strategy unchanged.
2. `state_block_only` — block only `block_research_candidate` states.
3. `state_block_plus_proxy_danger` — block `block_research_candidate` plus local proxy danger flags.
4. `annotation_only` — keep all trades but tag state/proxy fields for attribution.

Do **not** hard-block all non-proxy-confirmed trades in v0.

## Validation Gate

This play succeeds only if:

- A safe experiment design exists with explicit off/annotation/gate modes.
- Any strategy wrapper/mixin defaults to inert/off.
- Backtests run via throwaway Freqtrade command only.
- Baseline and gated variants are compared with Freqtrade-native metrics where available.
- Results include avoided losers, rejected winners, trade count, profit, PF, drawdown, and monthly distribution if available.
- No paper/live or active bot changes occur.

## Stages

### Stage 1 — Backtest gate design and safe mode contract
- **Owner:** Codex
- **Action:** Design the backtest-only gate/wrapper approach, exact mode flags, and experiment commands before changing strategy code.
- **Output:** `ai-core/plays/notes/2026-05-20-pivot-backtest-gate-design.md`
- **Acceptance:** Clearly defines `off`, `annotation_only`, `state_block_only`, and `state_block_plus_proxy_danger`; includes safety guards and commands.
- **Commit:** `docs(backtest): design pivot state-orderflow gate`

### Stage 2 — Implement inert backtest gate wrapper
- **Owner:** Codex
- **Action:** Implement a research-only backtest wrapper/mixin or derived strategy class that can annotate/block entries using historical state/proxy artifacts, defaulting to off.
- **Output:** implementation file(s) under `freqtrade/user_data/strategies/` or `ai-core/tradepractice/tools/` as appropriate.
- **Acceptance:** Defaults to no behavior change; loads local CSV artifacts only; has explicit backtest-only guard; syntax checks pass.
- **Commit:** `feat(backtest): add pivot state-orderflow gate`

### Stage 3 — Run baseline and annotation-only comparison
- **Owner:** Codex
- **Action:** Run baseline unchanged and annotation-only variant across the selected PivotBreakout 4h windows.
- **Output:** `ai-core/plays/notes/2026-05-20-pivot-gate-baseline-annotation.md`
- **Acceptance:** Confirms annotation-only does not materially change entries/results; reports Freqtrade-native metrics.
- **Commit:** `test(backtest): compare pivot annotation baseline`

### Stage 4 — Run gated variants
- **Owner:** Codex
- **Action:** Run `state_block_only` and `state_block_plus_proxy_danger` variants across the same windows.
- **Output:** `ai-core/plays/notes/2026-05-20-pivot-gate-variant-results.md`
- **Acceptance:** Compares variants to baseline with Freqtrade-native metrics and rejected-winner/avoided-loser attribution.
- **Commit:** `test(backtest): evaluate pivot state-orderflow gate`

### Stage 5 — Claude/OpenClaw checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Decide whether evidence is strong enough for a paper-trade preparation play or whether more research/backtests are needed.
- **Output:** `ai-core/plays/notes/2026-05-20-pivot-gate-checkpoint.md`
- **Acceptance:** Clear recommendation with pros, current direction, recommended next move, and explicit approval boundary.

## Status

- Stage 1 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 2 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 3 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 4 — ✅ fixed/rerun by OpenClaw on 2026-05-20: env propagation and merge precedence patched; valid gated results documented
- Stage 5 — ✅ accepted by Claude/OpenClaw on 2026-05-20
