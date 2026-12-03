# Regime → Execution wiring contract

**Status:** v0.2 — wiring closed 2026-04-30. Now also describes the evolution loop.
**Owner:** Director
**Audience:** anyone tracing the path from regime tick → allocator → live freqtrade entries.

---

## 2026-04-30 — gap closed

The structural gap from v0.1 ("freqtrade does not read allocator output") is now closed. End-to-end:

1. **Cron:** `regime_tick` (5 min) → appends to `state/regime-log.jsonl`. `allocator_tick` (5 min) → reads last approved tick, writes `state/allocator/{current,book_weights,active_prims}.json` with the **trust haircut applied** (see below).
2. **Freqtrade containers** mount `state/allocator → /allocator-state` and `state/learning → /learning-state`. Each strategy's `bot_loop_start` calls `AllocatorGate.refresh()` (or the swarm's internal `_refresh_allocator_gate`), which reads book_weights / active_prims, decides if the gate is open, and writes a heartbeat to `state/allocator/heartbeat.<book>.json`.
3. **`populate_entry_trend`** vetoes all entries when the gate is closed. No new orders, regardless of indicator signal.
4. **`confirm_trade_exit`** writes the trade outcome to `state/learning/trades.jsonl` (book, strategy, regime label at close, enter_tag, win/loss, PnL).
5. **`trust_scorer.py`** (cron, 15 min) reads the ledger, computes Beta(2 + W, 2 + L) posteriors per (book × regime × enter_tag) over a 30-day window, writes `state/learning/trust_scores.json`.
6. **`regime_allocator.py`** multiplies its matrix-derived book weight by the posterior mean (with a 0.1 exploration floor when there's data). Underperforming books get continuously down-weighted; new books with no history pass through at full weight.

This is the evolution loop: every closed trade feeds the trust scorer, which feeds the allocator, which feeds the gate, which feeds the next entry decision. The dashboard's `/api/strategies/live` reads each book's heartbeat and surfaces gate state alongside live trade metrics.

### Wired files (single source of truth)

| Role | Path |
|------|------|
| Shared gate helper | `freqtrade/user_data/strategies/allocator_gate.py` |
| Trade outcome ledger | `state/learning/trades.jsonl` |
| Trust scorer | `tools/trust_scorer.py` (cron `cron/trust_scorer.sh`) |
| Trust scores | `state/learning/trust_scores.json` |
| Allocator (with haircut) | `tools/regime_allocator.py` |
| Heartbeats (per book) | `state/allocator/heartbeat.<book>.json` |
| Keepalive cron | `cron/freqtrade_keepalive.sh` |

### What still gates execution today

The **persistence rule** (3 consecutive identical ticks → approved) means during regime transitions the last approved tick can age past the gate's 2h staleness limit, closing the gate even though the detector is fresh. This is intentional fail-closed behavior. To run during a transition window, either:

- raise `_STALENESS_LIMIT` in `allocator_gate.py` (tradeoff: stale regime intent),
- or lower `PERSISTENCE_REQUIRED` in `regime_classifier.py:193` (tradeoff: more false-confirms).

### Heartbeat schema (dashboard contract)

```json
{
  "book": "champion",
  "strategy": "YujiFluidStrategy",
  "ts": "2026-04-30T03:35:00+00:00",
  "gate_state": "open" | "closed",
  "reason": "open" | "allocator_stale:<sec>" | "book_idle:<book>" | "no_implementing_prim_active",
  "book_weight": 0.0..1.0,
  "implements_prims": ["..."],          // empty = book-level gate only
  "implementing_active": ["..."],
  "active_prims_count": 23,
  "allocator_ts": "..."
}
```

---

## What was wired before (v0.1, retained for context)

| Component | Path | Status |
|-----------|------|--------|
| Regime classifier (3-axis state machine) | `tools/regime_classifier.py` | ✅ Built, deterministic, tested |
| Regime backfill from OHLCV | `tools/regime_backfill.py` | ✅ Built, awaiting first run on real data |
| Regime log schema | `state/REGIME-LOG-SCHEMA.md` | ✅ Defined |
| Regime → prim matrix (policy) | `knowledge/equities/regime-strategy-matrix.md` | ✅ 28 prims mapped to 6 states |
| Allocator (reads matrix + latest tick → outputs `book_weights.json` + `active_prims.json`) | `tools/regime_allocator.py` | ✅ Built |
| Weekly synthesis (per-state attribution) | `tools/regime_weekly_synthesis.py` | ✅ Built |
| Dashboard (visualizes everything) | `money/dashboard/` | ✅ Live |

## What is NOT yet wired

The single missing piece: **freqtrade does not read `book_weights.json` or `active_prims.json`**. So even when the allocator says "challenger-a is idle in S1" or "hvn-mean-reversion is the only ✅ prim right now," freqtrade keeps running whatever strategy class it was started with.

Result: the regime allocator currently produces *advice*, not *control*. The dashboard shows it as if it were control. That's the gap the user (correctly) detected when asking "are these strategies running live?"

| Missing piece | Why it matters | Effort |
|---------------|----------------|--------|
| Freqtrade reads `book_weights.json` | Without this, idle-in-state means nothing — books keep trading | ~2h |
| Freqtrade reads `active_prims.json` | Without this, prim-level gating is theatre | ~3h |
| Per-strategy → prim mapping (`implements:` field) | A single freqtrade strategy may implement multiple prims; mapping must be many-to-many | ~2h |
| Live freqtrade actually running | The classifier and allocator are useful only when freqtrade is alive to act on them | ops decision |

---

## The contract that needs to exist

### Allocator output (today)

`money/dashboard/data/regime-log.jsonl` is the source of truth. The allocator writes (or will write) two files freqtrade can poll cheaply:

```
ai-core/millionaire/state/allocator/current.json
ai-core/millionaire/state/allocator/book_weights.json
ai-core/millionaire/state/allocator/active_prims.json
```

`book_weights.json`:
```json
{
  "ts": "2026-04-28T05:48:00Z",
  "book_weights": {
    "champion": 1.0,
    "challenger-a": 0.0,
    "challenger-b": 0.0
  }
}
```

`active_prims.json`:
```json
{
  "ts": "2026-04-28T05:48:00Z",
  "active_prims": ["hvn-mean-reversion", "earnings-anchored-stock-momentum", "factor-max-timing"]
}
```

### Freqtrade side (needs to be built)

A small custom plugin per book that:

1. **Reads `book_weights.json` once per minute** (or on each `bot_loop_start`)
2. **If `book_weights[book_name] == 0` → halts new entries**, lets existing positions exit per their own logic
3. **Reads `active_prims.json`** and consults the strategy's frontmatter `implements:` field — if the strategy's prim is not in the active list, also halts new entries
4. **Emits a heartbeat** to `state/allocator/heartbeat.<book>.jsonl` confirming the gate was respected

Freqtrade has two extension points well-suited to this:

- **PairList plugin** — replace pair list with empty when the gate is closed (cleanest, no new entries)
- **Protections plugin** — register a custom protection that triggers on `book_weights == 0` (keeps existing positions managed)

Recommendation: PairList plugin for hard gating, Protections for nuance.

---

## Strategy → prim mapping

Today, freqtrade strategies are Python classes (`YujiVWAPMeanReversionStrategy`) and prims are markdown files (`vwap-deviation`, `hvn-mean-reversion`). They're not connected.

Proposed: every freqtrade strategy class declares:

```python
class YujiVWAPMeanReversionStrategy(IStrategy):
    # ECC-style metadata for regime gating
    IMPLEMENTS_PRIMS = ["vwap-deviation", "hvn-mean-reversion"]
    DEFAULT_BOOK = "champion"
```

Then on each `bot_loop_start`:

```python
def bot_loop_start(self, **kwargs):
    weights = json.load(open("ai-core/millionaire/state/allocator/book_weights.json"))
    active  = json.load(open("ai-core/millionaire/state/allocator/active_prims.json"))
    book_idle = weights["book_weights"].get(self.DEFAULT_BOOK, 0.0) == 0.0
    none_active = not any(p in active["active_prims"] for p in self.IMPLEMENTS_PRIMS)
    self._gate_closed = book_idle or none_active
```

Then in `populate_entry_trend`, prepend:

```python
if self._gate_closed:
    dataframe["enter_long"] = 0
    dataframe["enter_short"] = 0
    return dataframe
```

Two-line change per strategy. Many-to-many mapping handled cleanly.

---

## What to build first

The **smallest demonstrable wire** is one strategy reading `book_weights.json`.

Sequence (each step ~30min – 2h, all reversible):

1. Pick one freqtrade strategy class to wire (suggest the most-traded: `YujiVWAPMeanReversionStrategy`)
2. Add the `IMPLEMENTS_PRIMS` and `DEFAULT_BOOK` class attrs
3. Add the `bot_loop_start` gate-read
4. Add the `populate_entry_trend` veto
5. Run dry-run mode for 24h with a deliberately-flipped allocator to verify gating works
6. Confirm in dashboard that the gate is being respected (heartbeat file appears)

After this, the same pattern applies to every strategy.

---

## Dashboard implications

Once the wire is real, the dashboard's Live Status panel can show:

- **Gate respected?** ✓/✗ — does the heartbeat file confirm freqtrade saw the latest allocator decision?
- **Allocator currency** — how stale is `book_weights.json` relative to live regime ticks?
- **Per-strategy gating reason** — when a strategy isn't trading, is it because the book is idle, the prim isn't active, or freqtrade is stopped?

These three indicators turn the Live Status panel from a "freqtrade up/down" check into a true control-loop dashboard.

---

## What this is NOT

- Not a bypass of Director sign-off. The regime-strategy-matrix remains the policy that gates trading. This wiring just makes the policy actually enforced.
- Not a replacement for human review. The wiring closes the *mechanical* gap. The *epistemic* gap (does the matrix encode the right policy?) is reviewed weekly via the synthesis script.
- Not a guarantee of better returns. Better gating makes the system more honest, not necessarily more profitable. Profit comes from the underlying prims being good; gating just stops them from running where they're known to bleed.

---

## TL;DR

| Question | Honest answer |
|----------|--------------|
| Are strategies running live right now? | **No.** All freqtrade SQLite DBs were last touched 30+ hours ago. No freqtrade processes running. |
| Is the regime detector controlling anything? | **Not yet.** It writes `book_weights.json`. Nothing reads that file. |
| What does the dashboard show then? | **Backtested historical data** from `data/all_trades_dataset.csv` plus the *policy* from the regime matrix. The Live Status panel now makes this distinction explicit. |
| What's the smallest fix to make this real? | Add `bot_loop_start` gate-read to one strategy class, run dry-run, verify. ~half a day. |
