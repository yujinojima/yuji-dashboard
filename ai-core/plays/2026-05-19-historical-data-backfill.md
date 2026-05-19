# Play — historical-data-backfill

**Started:** 2026-05-19
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Build a reliable historical-data backfill + TradingView context pipeline so future Freqtrade strategy hypotheses can be tested on adequate data before promotion.

## Why

The previous `freqtrade-mcp-loop` completed Stages 1–4 but Stage 5 failed the validation gate: the `brief-rsi-reclaim-2026-05-19` primitive had Sharpe -3.81, CAGR -7.72%, and only 1/10 valid windows. Before generating more strategy primitives, the system needs better historical data coverage, auditable data freshness, and a repeatable way to pair Freqtrade backtests with TradingView market context.

## Validation Gate

This play succeeds only if all are true:

- Data inventory exists for configured Freqtrade pairs/timeframes and clearly marks missing coverage.
- The report reconciles the likely canonical data dir (`/home/yuji/Desktop/YujiProject/freqtrade/user_data/data`) against the duplicate/suspect dir (`/home/yuji/Desktop/YujiProject/YujiProject/freqtrade/user_data/data`) before recommending any new download.
- Backfill script can fetch/update missing historical data without reading or printing secrets.
- Data freshness report records pair, timeframe, first candle, last candle, candle count, and gap count.
- TradingView context capture can produce a market-context brief alongside the data report.
- Walk-forward harness can run after backfill without fewer valid windows than before.
- Promotion/ranking remains aligned to the existing TradePractice weighted score (`primitive_scores.csv` / locked `final_score` formula); hard metric thresholds are sanity guards only, not a competing promotion model.
- All changed scripts pass shell/python lint or dry-run checks available locally.
- No live trading containers are restarted or reconfigured without explicit user approval.

## Role Split

| Layer | Claude/OpenClaw | Codex |
|---|---|---|
| Plan / decomposition | ✅ | review/execute only |
| Code writing | review only | ✅ |
| Decision authority | ✅ | stops and asks |
| Commit author | Codex per stage | Codex per stage |
| Push to remote | only on explicit user ask | never |

## Stages

### Stage 1 — Inventory current data + config matrix
- **Owner:** Codex
- **Action:** Inspect Freqtrade configs and `user_data/data`; produce an inventory of configured pairs, exchanges, timeframes, date coverage, missing directories/files, and obvious config/data mismatches.
- **Output:** `ai-core/plays/notes/2026-05-19-data-inventory.md`
- **Acceptance:** Report names every relevant config under `freqtrade/user_data/config*.json`, lists pairs/timeframes found in configs, lists available data coverage, and recommends the minimum backfill set.
- **Commit:** `chore(data): inventory freqtrade historical coverage`

### Stage 2 — Backfill runner dry-run design
- **Owner:** Codex
- **Action:** Create a safe backfill runner that prints the exact `freqtrade download-data` commands needed, grouped by exchange/timeframe/pair, with a dry-run default and no secrets/env dumps.
- **Output:** `ai-core/tradepractice/tools/freqtrade_data_backfill.sh`
- **Acceptance:** `--dry-run` prints commands only; script refuses live execution unless `--execute` is passed; no live trading containers touched.
- **Commit:** `feat(data): add safe freqtrade backfill runner`

### Stage 3 — Data freshness report
- **Owner:** Codex
- **Action:** Add a report tool that scans downloaded OHLCV files and summarizes first candle, last candle, count, and gap warnings by pair/timeframe. It must also reconcile the canonical Freqtrade data dir against the duplicate/suspect `YujiProject/YujiProject/freqtrade/user_data/data` dir so existing 4-year local data is used before any download is proposed.
- **Output:** `ai-core/tradepractice/tools/freqtrade_data_report.py` and `ai-core/plays/notes/2026-05-19-data-freshness.md`
- **Acceptance:** Running the tool produces a deterministic markdown report without requiring network or secrets.
- **Commit:** `feat(data): report freqtrade historical freshness`

### Stage 4 — TradingView context coupling
- **Owner:** Codex
- **Action:** Extend or wrap `capture_morning_brief.sh` so the data freshness report links to the relevant TradingView market-context brief for configured pairs.
- **Output:** `ai-core/tradepractice/tools/capture_market_context.sh` and appended notes in `ai-core/plays/notes/2026-05-19-market-context.md`
- **Acceptance:** Tool can run in dry-run mode when MCP is unavailable and records what TradingView symbols/timeframes would be requested.
- **Commit:** `feat(tradeview): couple market context to data reports`

### Stage 5 — Backfill execution checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Review the dry-run commands and decide whether execution is safe. If execution needs network/container access, ask Yuji before running.
- **Output:** Updated status in this play and `ai-core/plays/notes/questions.md` if approval/input is needed.
- **Acceptance:** Either approved execution with exact commands, or documented blocker.
- **Commit:** N/A unless documentation changes.

### Stage 6 — Post-backfill walk-forward smoke
- **Owner:** Codex, only after Stage 5 approval or documented data already sufficient
- **Action:** Run one walk-forward smoke on existing champion/current strategy using the improved data coverage; record valid-window count and compare against previous failed run.
- **Output:** Appended `ai-core/plays/notes/2026-05-19-data-freshness.md` and/or current brief.
- **Acceptance:** Valid-window count is not worse than the previous Stage 5 failure baseline; failures are documented as data gaps, not hidden.
- **Commit:** `test(walk-forward): smoke after data backfill`

## Coordination Protocol

1. Codex works from this file. Each stage ends with a Conventional Commit unless marked N/A.
2. Codex never starts the next stage until Claude/OpenClaw marks the previous one accepted.
3. If Codex needs a decision that isn't in this file, it stops and writes a question into `ai-core/plays/notes/questions.md`.
4. Never push without explicit user ask. Each stage = one commit. Don't bundle.
5. Never print secrets, API keys, `.env`, exchange keys, wallet keys, or live trading credentials.
6. No live trading container restarts or config swaps without explicit user approval.

## Status

- Stage 1 — ✅ accepted by Claude/OpenClaw on 2026-05-19
- Stage 2 — ✅ accepted by Claude/OpenClaw on 2026-05-19
- Stage 3 — ✅ accepted by Claude/OpenClaw on 2026-05-19
- Stage 4 — ✅ accepted by Claude/OpenClaw on 2026-05-19
- Stage 5 — ✅ accepted by Claude/OpenClaw on 2026-05-19
- Stage 6 — ✅ accepted by Claude/OpenClaw on 2026-05-19
