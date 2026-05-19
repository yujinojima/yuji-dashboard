# Project Millionaire — North Star

**Goal:** autonomous research-to-deploy pipeline that ships profitable trading signals across two verticals (crypto via freqtrade, polymarket prediction contracts) with human-in-the-loop go-live.

**Revenue tag:** REVENUE-DIRECT / 90d+.

## The 7-step loop

```
[1] SCRAPE          strategy-scout          state/inbox/scout/raw/
[2] DISTILL         strategy-distiller      knowledge/<vertical>/prims/
[3] REGIME STAMP    crypto-regime-detector  regime-context.md + approved/rejected
[4] SELECTION GATE  portfolio-conductor     implementer/selection.json (1 crypto + 1 polymarket)
[5] IMPLEMENT       strategy-implementer    freqtrade or polymarket-bot + validator/pending
[6] VALIDATE        strategy-validator      walk-forward + MC; pass → approved, fail → loop back to [4]
[7] DEPLOY SIGNAL   portfolio-conductor     millionaire-decisions.jsonl + operator notify
```

## Verticals

- **Crypto (freqtrade):** leverages the existing swarm strategy pattern, ~30+ prims in knowledge base.
- **Polymarket:** structural moat — US-restricted competitors locked out, faster news ingestion beats manual traders.

## Agent roster

| Agent | Step | Model default | Source |
|---|---|---|---|
| strategy-scout | 1 | sonnet | researcher + scrape-*.sh |
| strategy-distiller | 2 | sonnet | analyst.md |
| crypto-regime-detector | 3 | sonnet | epistem |
| strategy-implementer | 5 | sonnet | implementer.md |
| strategy-validator | 6 | sonnet | reviewer + walk_forward.sh |
| polymarket-edge-finder | B | sonnet | researcher |
| portfolio-conductor | 4 + 7 | sonnet→opus on budget | smart-conductor.sh |

## Non-negotiables

- **Read `knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.** It records the current direction: Crypto Millionaire is the orchestration layer, Freqtrade is the crypto validation/execution engine, TradingView is the market-state scout, and TradePractice weighted scoring remains the primary promotion/ranking layer.
- **One in, one out** at the selection gate. Concentration of attention beats scattershot.
- **Kill-switch every decision** in `millionaire-decisions.jsonl`.
- **No auto-deploy to live capital** — every first activation requires explicit human approval.
- **The reaction is the trade.** Every prim records setup → trigger → reaction chain with named agents.
- **Regime-honest.** No "works in all regimes" claims without evidence.

## Directory layout

```
ai-core/millionaire/
├── config.sh                    # all env vars + TERSE_RULES
├── brief.md                     # this file
├── launch.sh                    # foreground runner
├── scout-loop.sh                # research ralph loop (step 1)
├── agents/                      # conductor.sh, worker.sh, smart-conductor.sh
├── prompts/                     # the 7 agent .md prompts
├── lib/                         # budget.sh, queue.sh (ported verbatim)
├── research/                    # scrape-*.sh + pro-trader-sources.txt
├── tools/                       # walk_forward.sh + prim_registry
├── knowledge/                   # prims + raw-research + regime-context
└── state/
    ├── inbox/                   # message-passing between steps
    ├── log.jsonl                # all events
    └── millionaire-decisions.jsonl
```

## First-cycle success criteria

1. `./scout-loop.sh` runs and deposits ≥1 pointer in `state/inbox/scout/raw/`.
2. `./launch.sh` runs end-to-end and prints non-empty status.
3. A prim gets distilled, regime-stamped, and reaches the selection gate.
4. No step emits noise to stderr without logging to `state/log.jsonl`.

## Per-step I/O contract

Each step-script is swappable as long as it honours these contracts. (Director mandate — PR description requirement.)

| # | Step | Script | Inbox IN | Inbox OUT | Pass criteria | Retry policy |
|---|------|--------|----------|-----------|---------------|--------------|
| 1 | SCRAPE | `scout-loop.sh` | RSS/web | `state/inbox/scout/raw/<date>-<src>.json` | ≥1 pointer written, stderr clean | 0 retries; scraper failures are per-source, logged |
| 2 | DISTILL | `agents/steps/distill.sh` | `scout/raw/*.json` | `regime-detector/pending/<prim>.json` + `knowledge/<vertical>/prims/<level>/<name>.md` | non-empty prim md + pointer | 2 retries, 10s backoff |
| 3 | REGIME STAMP | `agents/steps/regime-stamp.sh` | `regime-detector/pending/*.json` | `conductor/approved/*.json` (match≥3) or `conductor/rejected/*.json` | valid route field | 2 retries, 5s backoff |
| 4 | SELECTION GATE | `agents/steps/select.sh` | `conductor/approved/*.json` | `implementer/selection.json` | one crypto + one polymarket chosen by ICE | 0 retries |
| 5 | IMPLEMENT | `agents/steps/implement.sh` | `implementer/selection.json` | `validator/pending/<prim>.json` + code in target project | non-empty handoff | 0 retries (fail loud) |
| 6 | VALIDATE | `agents/steps/validate.sh` | `validator/pending/*.json` | `conductor/approved/validated-*.json` (pass) or `conductor/rejected/validated-*.json` (fail) | WF Sharpe≥1.0, MC pass≥80%, DD≤25%, trades≥30 | 0 retries; fail verdict is signal |
| 7 | DEPLOY SIGNAL | `agents/steps/deploy.sh` | `conductor/approved/validated-*.json` | `state/millionaire-decisions.jsonl` | decision record appended, archived | 0 retries |

## ICE formula (selection gate)

```
ICE = Impact × Confidence × Ease × moat_multiplier
  moat_multiplier(polymarket) = 1.75
  moat_multiplier(crypto)     = 1.0
```

Rationale: US-restricted competitor lockout is the structural moat. Pricing it into the formula (not into a roadmap doc) ensures polymarket prims aren't starved by raw-EV-optimal crypto candidates. (Money Maker mandate.)

## Failure handling

- **Two-phase writes:** every step-script writes to `<target>.lock` then atomic-renames. Crashed steps leave `.lock` files.
- **Reaper sweep:** each cycle, any `.lock` older than `2× STEP_EXPECTED_S` is removed and logged. Default expected runtime 300s (tunable per step).
- **[6]→[4] failure loop:** validator `rejected` verdicts land in `conductor/rejected/`. Next cycle's `select.sh` sees them and picks the next-best ICE candidate. No shared-state surgery needed.
- **Step-script rc convention:** `0` = ok; `1` = soft fail (inbox has partial work, retry next cycle); `2` = hard error (missing tool, bad config) — still continues to next step since inbox work from prior cycles may still progress.

## Legacy files

- `agents/conductor.sh.tradepractice-legacy` — the pre-rewrite alternating-project conductor. Kept for reference until v0.2 ships clean.
- `agents/smart-conductor.sh.tradepractice-legacy` — old budget wrapper with hard-coded enqueue flow.
