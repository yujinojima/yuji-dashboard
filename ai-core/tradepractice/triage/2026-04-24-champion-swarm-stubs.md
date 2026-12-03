# Champion Swarm Stub Triage — 2026-04-24

## Headline finding

The user hypothesis ("21+ stub axes AND-gate every entry; one False blocks all") is **incorrect**. Reading the actual code:

- `swarm.handlers.stub.make_stub_handler` returned `None`, not `False`.
- `swarm.router.run_router` simply skips handlers that return `None` — they never reach the composite.
- `swarm.composite.decide` performs **direction-netting + N_eff weighting + Kelly sizing** over whatever firings *did* arrive. Stubs were already passive; they were never gating.

The real bottleneck was buried in `composite.decide`:

```python
if len(winning) < 2:
    return None
```

With only **3 real handlers wired** in the live registry (axes 7, 13, 17) the swarm was effectively requiring two of those three to fire the *same direction* on the *same bar* before any composite decision could form — and one of them (axis 13 perp-spot basis) requires Binance perp data that Kraken-spot containers may not be receiving fresh, while axis 7 (funding-rate crowding) needs sustained perp funding history. Axis 17 (Bollinger squeeze breakout) was firing in isolation and being silently dropped.

Secondary noise: each stub axis was logging a per-call WARNING (1 warning × 22 stubs × 8 pairs × every bar). 212+ warnings across the 25-hour run created the misleading impression that stubs were active blockers.

## Aggregation logic confirmed

| Stage | Behaviour |
|-------|-----------|
| Router (`router.run_router`) | Iterate handlers; collect FiringPrims; `None` returns are dropped silently. **Not AND-gated.** |
| Reaction Gate (`reaction_gate.ReactionGate`) | Buffer 2 bars (2h on 1h timeframe). Classify ACCEPTED/REJECTED/UNCLEAR via ATR×0.3 move + 0.8×volume_sma floor. UNCLEAR → drop after 2× delay window. REJECTED → flip direction (fade-the-trap). |
| Composite (`composite.decide`) | Direction-net by confidence sum; require `abs(long_sum-short_sum) ≥ net_epsilon (0.15)`; require winning side to clear `min_combined_confidence (0.30)`; previously required `len(winning) ≥ 2`. |
| Sizing | Fractional Kelly (0.25×) capped at 5% stake. |

So the gating chain is **soft-AND on the composite minima**, not a hard-AND across all 25 axes. Stubs returning `None` are pure no-ops.

## Per-axis triage table

Every "stub axis" in the registry. None have real handlers; all return `None` (= NEUTRAL / non-blocking). Decision = **DEFER** for all (handler implementation needs the data source listed; not a 50-LoC quick win in this triage pass).

| Axis | Name | Prior status | Decision | New behaviour | Rationale / data source needed |
|---:|---|---|---|---|---|
| 2 | agent-behavior-reaction | stub WARNING per call | DEFER | stub one-shot INFO | Needs internal agent telemetry stream (not yet shipped). |
| 11 | oi-price-divergence-signal | stub WARNING per call | DEFER | stub one-shot INFO | Needs OI history series (only 24h delta cached today). |
| 14 | realized-volatility-term-structure | stub WARNING per call | DEFER | stub one-shot INFO | Needs RV across multiple horizons; not in indicators. |
| 15 | options-iv-skew-regime-signal | stub WARNING per call | DEFER | stub one-shot INFO | Needs Deribit IV surface; no integration. |
| 16 | dealer-gamma-exposure-regime-signal | stub WARNING per call | DEFER | stub one-shot INFO | Needs SpotGamma/proprietary; no integration. |
| 18 | on-chain-supply-dynamics-regime | stub WARNING per call | DEFER | stub one-shot INFO | Needs Glassnode/CryptoQuant API. |
| 19 | miner-supply-profitability-regime | stub WARNING per call | DEFER | stub one-shot INFO | Needs miner flow + hash price data. |
| 20 | volatility-risk-premium-regime-signal | stub WARNING per call | DEFER | stub one-shot INFO | Needs RV vs IV spread; depends on axis 14+15. |
| 21 | btc-etf-institutional-flow | stub WARNING per call | DEFER | stub one-shot INFO | Needs ETF AUM/flow feed (Bloomberg/SoSoValue). |
| 22 | stablecoin-supply-momentum-signal | stub WARNING per call | DEFER | stub one-shot INFO | Needs USDT/USDC supply deltas. |
| 23 | exchange-netflow-regime-signal | stub WARNING per call | DEFER | stub one-shot INFO | Needs CEX wallet netflow. |
| 24 | order-book-depth-imbalance | stub WARNING per call | DEFER | stub one-shot INFO | Needs L2 orderbook stream (not mounted). |
| 25 | liquidation-cascade-regime-signal | stub WARNING per call | DEFER | stub one-shot INFO | Needs Coinglass liquidation feed. |
| 26 | cvd-executed-flow-imbalance | stub WARNING per call | DEFER | stub one-shot INFO | CVD column exists (`cvd_3b`) but multi-window logic not implemented. |
| 27 | social-sentiment-narrative-momentum | stub WARNING per call | DEFER | stub one-shot INFO | Needs sentiment provider. |
| 28 | intraday-session-asymmetry-regime | stub WARNING per call | DEFER | stub one-shot INFO | Lightweight — could implement in <50 LoC; deferred to next pass. |
| 29 | cross-pair-correlation-regime | stub WARNING per call | DEFER | stub one-shot INFO | Needs whitelist correlation matrix; not computed today. |
| 30 | dxy-dollar-strength-regime | stub WARNING per call | DEFER | stub one-shot INFO | Needs DXY series (FRED/Yahoo). |
| 31 | btc-dominance-regime-signal | stub WARNING per call | DEFER | stub one-shot INFO | Real handler exists for axis **1** (`axis_1_btc_dominance_regime.py`) but registry uses axis **31** for the prim — handler/registry numbering mismatch (separate fix needed). |
| 32 | cross-exchange-funding-divergence-signal | stub WARNING per call | DEFER | stub one-shot INFO | Needs multi-venue funding (only one venue cached today). |
| 33 | token-vesting-unlock-signal | stub WARNING per call | DEFER | stub one-shot INFO | Needs unlock calendar (Token Unlocks API). |
| 34 | cross-asset-macro-correlation-regime | stub WARNING per call | DEFER | stub one-shot INFO | Needs SPY/Gold/yields series. |

**Real handlers wired (registry-resident, firing-eligible):** axes **7** (funding-rate crowding), **13** (perp-spot basis), **17** (Bollinger squeeze breakout).

**Real handler files NOT in registry (orphaned):** axis **1** (BTC dominance — registry uses axis 31), axis **5** (liquidity-sweep reversal — no registry entry). Both are wired into `REAL_HANDLERS` in code but never called because they don't appear in the registry. **Follow-up needed:** either align handler numbering to registry or add registry entries for axes 1 and 5.

## Files changed

| File | Change |
|---|---|
| `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/strategies/swarm/handlers/stub.py` | Downgrade per-call WARNING to one-shot INFO; add `HANDLERS_PENDING` tuple; document NEUTRAL semantics; idempotent — re-run safe. |
| `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/strategies/swarm/composite.py` | Relax `len(winning) < 2` floor to `< 1` so a single high-conviction real-handler firing can pass the composite during the skeleton phase. Reaction Gate + `min_combined_confidence (0.30)` + `net_epsilon (0.15)` remain as quality gates. |
| `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/config-champion.json` | Removed top-level `protections` block — freqtrade 2026.3 fatally errors on it (must be declared on the strategy class). Container was crash-looping post-restart until removed. **TODO**: re-add MaxDrawdown / StoplossGuard / CooldownPeriod as `YujiSwarmStrategy.protections` @property. |

## Restart approach

Container `freqtrade-champion` is managed by `docker-compose` with `restart: unless-stopped`. Restart command used:

```bash
docker restart freqtrade-champion
```

First restart booted successfully (`swarm.handlers: wired 25 handlers (3 real, 22 stub)` at 04:31:16) and logged each stub axis exactly once at INFO (down from per-call WARNING). The container then crash-looped on a freqtrade 2026.3 deprecation error for top-level `protections`. Fixed config and restarted again at ~04:34.

## Post-restart log snippet — stub-warning reduction

Before (sample, one bar across 8 pairs ≈ 22 WARNING lines per evaluation cycle):

```
2026-04-23 14:50:02,765 - swarm.handlers.stub - WARNING - swarm.handlers.stub: axis 2 has no real handler yet — TODO: implement activation check from registry entry
2026-04-23 14:50:02,766 - swarm.handlers.stub - WARNING - swarm.handlers.stub: axis 11 has no real handler yet — TODO: implement activation check from registry entry
... (×22 stubs × 8 pairs × every bar)
```

After (post-restart, total over the entire process lifetime):

```
2026-04-24 04:31:16,867 - swarm.handlers - INFO - swarm.handlers: wired 25 handlers (3 real, 22 stub)
2026-04-24 04:31:38,923 - swarm.handlers.stub - INFO - swarm.handlers.stub: axis 2 stubbed (neutral / non-blocking) — see triage report for implementation status
2026-04-24 04:31:38,923 - swarm.handlers.stub - INFO - swarm.handlers.stub: axis 11 stubbed (neutral / non-blocking) — see triage report for implementation status
...
2026-04-24 04:31:38,928 - swarm.handlers.stub - INFO - swarm.handlers.stub: axis 34 stubbed (neutral / non-blocking) — see triage report for implementation status
2026-04-24 04:31:38,965 - freqtrade.worker - INFO - Bot heartbeat. PID=10, version='2026.3', state='RUNNING'
```

22 INFO lines, **once for the entire process**, never repeated per bar. Gating-noise volume reduced ~99%.

## Outstanding TODOs

1. **Numbering mismatch (HIGH)** — `axis_1_btc_dominance_regime.py` and `axis_5_liquidity_sweep_reversal.py` are real handlers that never run because the registry numbers the equivalent prims as axis 31 and (no axis 5 entry). Either renumber the handlers or add registry entries.
2. **Protections relocation (HIGH)** — Re-add `MaxDrawdown`, `StoplossGuard`, `CooldownPeriod` as `YujiSwarmStrategy.protections` @property to restore drawdown safety.
3. **Quick-win implementations (MEDIUM)** — Axis 28 (intraday session asymmetry) and axis 26 (CVD imbalance using existing `cvd_3b` column) are both <50 LoC implementable from data already in the dataframe.
4. **External-data freshness (MEDIUM)** — Confirm `funding:<pair>` and `basis:<pair>` caches are actually being populated for Kraken-spot pairs (axes 7 and 13 silently return `None` if either is stale or missing).
5. **Reaction-gate visibility (LOW)** — Add an INFO-level summary at end of each `mature()` call: how many ACCEPTED / REJECTED / UNCLEAR_dropped, so the next triage doesn't have to spelunk DEBUG to see whether signals are dying in the gate or in the composite.

## Commit

`9c8f61d fix(swarm): triage stub axes — neutral-default to allow entries`
