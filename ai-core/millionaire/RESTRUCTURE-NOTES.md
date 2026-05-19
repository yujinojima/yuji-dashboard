# Crypto Millionaire Restructure Notes

Date: 2026-05-19

## Problem

Yuji has had to repeatedly remind agents that:

- Crypto Millionaire supersedes/coordinates the broader money-making loop.
- Freqtrade is still required as the crypto backtest/walk-forward/execution engine.
- TradingView is for market-state scouting, not final proof.
- The existing TradePractice weighted score is the primary crypto strategy ranking/promote layer.
- Local multi-year crypto data likely already exists and must be used before new downloads.

## Restructure decision

Make `knowledge/crypto/PROJECT-MEMORY.md` the durable context file for crypto/Freqtrade decisions and wire all relevant Millionaire prompts to read it.

## Files wired

- `brief.md` — Non-negotiable added: read `knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.
- `prompts/scout.md` — crypto scouting must prioritize testable market-state hypotheses.
- `prompts/distiller.md` — crypto prims must include market-state labels and data needs.
- `prompts/regime-detector.md` — TradingView market-state labels are scout context; Freqtrade validates.
- `prompts/conductor.md` — conductor must use `primitive_scores.csv`/`final_score` for crypto ranking when evidence exists.
- `prompts/implementer.md` — crypto implementations must produce measured fields for the score builder and use local data first.
- `prompts/validator.md` — hard thresholds are sanity guards only; weighted scoring is the promotion/ranking layer.
- `../scripts/openclaw-historical-data-loop.sh` — Stage 3/4 Codex prompts now require project memory, local data reconciliation, and TradingView-as-scout framing.
- `../plays/2026-05-19-historical-data-backfill.md` — validation gate updated to require data-dir reconciliation and weighted-score alignment.

## Operating model after restructure

```text
Crypto Millionaire orchestrates
  → TradingView scouts market states / hidden-gem hypotheses
  → Freqtrade tests with local historical OHLCV and walk-forward
  → primitive_scores.csv computes weighted final_score
  → Conductor chooses TEST / REFINE / FALSIFY / PROMOTE based on score bucket and project memory
```

## Pros

- Reduces repeated context loss between agents.
- Prevents accidental replacement of Yuji's weighted scoring system.
- Avoids unnecessary downloads when local 4-year data exists.
- Keeps Crypto Millionaire strategic while repairing the Freqtrade evidence engine.
- Makes future Codex/OpenClaw prompts less likely to drift into ad-hoc validation rules.

## Recommended next move

Run Stage 3 of `historical-data-backfill` once Codex is available:

```bash
cd /home/yuji/Desktop/YujiProject
./ai-core/scripts/openclaw-historical-data-loop.sh run 3
```

Review for:

- data-dir reconciliation correctness
- 4-year Binance coverage detection
- deterministic freshness report
- no network/secrets/container actions
