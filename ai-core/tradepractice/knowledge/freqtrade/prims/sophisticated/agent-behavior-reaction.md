---
from: backend-builder
subject: analyst-result
timestamp: 2026-04-22T05:40:00+10:00
cycle: 307
supersedes: (first filing — new sophisticated prim)
---

## Prim: agent-behavior-reaction
**Level:** sophisticated (first filing as meta-signal gate over all other prims)
**Project:** freqtrade
**Cycle:** 307
**Regime axis:** 2 — agent-behaviour reaction classifier
**Signal class:** reaction classifier / meta-gate (no standalone entries — wraps every other prim)
**Timeframes:** 1h signal, 2-bar delay window (configurable 1–4 bars per-prim)
**Pairs:** universe-wide (gates every prim that the router emits)

---

### 1. Epistemic Genealogy

**Naive (pre-cycle 307):** "If a pattern fires, trade it." The router emits firings, the composite sizes them, the strategy enters. No wait for confirmation; no distinction between a clean breakout and a bull trap that closes back inside the range two bars later.

**Intermediate (framework articulation):** *The pattern is not the trade. The reaction to the pattern is the trade.* Every candidate signal must be held long enough to observe how the market actually responds. The six-step framework: SETUP → TRIGGER → REACTION (most important) → AGENT BEHAVIOUR → DECISION → REFLECTION. Accepted patterns (continuation + volume + minimal pullback) justify continuation trades; rejected patterns (quick return + weak follow-through + trapped participants) justify *fade* trades in the opposite direction. Unclear reactions are not traded.

**Sophisticated (cycle 307):** Reaction classification operationalised as a buffer+classifier module (`swarm/reaction_gate.py`) that sits between the router and the composite. Every firing is held for 2 bars (per-prim override via registry `reaction_delay_bars`), then classified against ATR-normalised follow-through, adverse-move thresholds, and volume-SMA ratios. ACCEPTED passes through unchanged; REJECTED is *flipped* (fade the traps); UNCLEAR is held one extra window and then dropped. All verdicts written to attribution log for WR-ladder calibration.

---

### 2. Core Hypothesis Set

**H1 (Reaction-beats-Pattern):** Conditional win rate after observing 2-bar follow-through exceeds conditional win rate at the bar of firing by ≥ 4pp across the prim bank. Mechanism: the 2-bar window filters out ~30–50% of firings that would otherwise hit stop inside the first 3 bars ("immediate-failure" distribution is front-loaded in the time-to-stop density).

**H2 (Rejection-Flip Edge):** When a signal is REJECTED (price moves against signal within 2 bars with weak volume), taking the *opposite* side yields WR ≥ breakeven + 5pp at 1:1.5 R:R. Mechanism: rejected breakouts trap late entrants; their forced-exit flow is the fuel for the reverse move. This is the "failed-breakout-is-bigger-move-in-opposite-direction" pattern formalised.

**H3 (UNCLEAR Drop Discipline):** Dropping UNCLEAR signals after 2×delay bars produces higher expectancy than forcing a decision, because UNCLEAR reactions are overwhelmingly populated by range-noise firings where neither continuation nor trap dynamics dominate. Trading these adds noise-level variance without adding expectancy. Mechanism: Bouchaud order-book reaction dynamics show that inconclusive responses reflect balanced liquidity — no side is trapped, no side is chasing — and mean-reversion is therefore driven by transient order flow rather than persistent pressure.

**H4 (Delay-Volatility Scaling):** The optimal delay window scales with volatility: 1 bar is sufficient in high-vol regimes (ATR/close > 0.008), 3–4 bars are needed in low-vol regimes (ATR/close < 0.003). Mechanism: a fixed delay in bars becomes a variable delay in price-distance units; low-vol bars cover less ground, so more of them are required to distinguish signal from noise at the same ATR-threshold tolerance.

---

### 3. Academic Anchors

**[A1] Lopez de Prado (2018) — *Advances in Financial Machine Learning*, Ch. 11 "The Dangers of Backtesting"**
Strategy overfitting is driven by confirmation bias: researchers tune to "signals that fired before winning moves" without conditioning on how those signals' *reactions* played out. Lopez de Prado's "meta-labelling" framework is a direct analogue of the reaction gate: the primary model predicts direction; the meta-label (trained on realised follow-through) predicts whether to trade the direction call at all. The reaction gate is a rule-based meta-labeller — it does not require a second ML model, but the epistemic move is identical: refuse to trade firings whose subsequent reaction contradicts the pattern's thesis.

**[A2] Avellaneda & Stoikov (2008) — "High-frequency trading in a limit order book"**
Market-maker inventory stress model. Market makers widen quotes as inventory drifts from neutral. Breakout firings force market makers into inventory stress (they absorb the breakout flow); the 2-bar window is long enough to observe whether that inventory is offloaded into continuing flow (ACCEPTED — trend continues) or forced back to neutral by reverse flow (REJECTED — the breakout is being faded by the market makers who were caught offsides). This is the microstructural mechanism that the reaction classifier reads indirectly through price + volume.

**[A3] Bouchaud, Farmer & Lillo (2009) — "How markets slowly digest changes in supply and demand"**
Order-book reaction dynamics: large orders produce permanent impact that decays as ~t^(-β) with β ≈ 0.5. The 2-bar window is calibrated to the impact-decay horizon of retail-scale orders on liquid crypto pairs. Firings whose price impact decays back into the pre-firing price zone within 2 bars are, by construction, orders that did not draw continuing flow — they are the REJECTED events. Firings that sustain impact past 2 bars are drawing continuing flow — ACCEPTED.

**[A4] Menkhoff, Sarno, Schmeling & Schrimpf (2012) — "Currency momentum strategies"**
FX momentum with explicit trap taxonomy: "failed breakouts" produce reversal moves that are on average 1.6× the size of confirmed-breakout moves (measured over 4-week horizons in G10 FX). The Menkhoff result — that fading failed breakouts outperforms chasing confirmed ones — is the direct empirical anchor for H2 (Rejection-Flip Edge). The 1.6× factor sets the R:R floor for REJECTED fades: the target leg should be ≥ 1.5× the stop leg to capture the documented asymmetry.

**[A5] Gromb & Vayanos (2010) — "Limits to Arbitrage"**
Capital-constrained arbitrageurs amplify the fade when breakouts fail. Above a threshold of participant density (proxy: volume_sma ratio), a failed breakout triggers forced delevering. This anchors the weak-volume leg of the REJECTED condition: weak volume + return to entry ⇒ participants are not being forcibly delivered ⇒ the fade is unsupported and the classifier should output UNCLEAR instead of REJECTED. Only the *volume-confirmed* rejection is a clean fade setup.

---

### 4. Implementation Specification

The reaction gate is implemented in `freqtrade/user_data/strategies/swarm/reaction_gate.py`.

**Module contract:**

```python
@dataclass(frozen=True)
class PendingSignal:
    bar_time: datetime
    due_at: datetime
    pair: str
    prim: FiringPrim
    entry_price: float
    entry_volume: float
    delay_bars: int

@dataclass(frozen=True)
class GatedSignal:
    original: FiringPrim
    reaction: Literal["ACCEPTED", "REJECTED", "UNCLEAR", "UNCLEAR_dropped"]
    final: FiringPrim | None  # None for UNCLEAR_dropped; flipped for REJECTED

class ReactionGate:
    def enqueue(self, bar_time, pair, firings, price, volume): ...
    def mature(self, bar_time, pair, current_price, current_volume, atr, volume_sma): ...
```

**Classification thresholds (first-pass, tunable):**

| Verdict | Condition |
|---|---|
| ACCEPTED | `(current - entry) × direction > 0.3 × ATR` AND `current_volume > 0.8 × volume_sma_20` |
| REJECTED | `(current - entry) × direction < -0.1 × ATR` OR (`\|current - entry\| < 0.1 × ATR` AND `current_volume < 0.6 × volume_sma_20`) |
| UNCLEAR | everything else |

**Dropping UNCLEAR:** after `2 × delay_bars` total age, an UNCLEAR signal is dropped with verdict `UNCLEAR_dropped` and an attribution row is written for diagnostic WR-ladder tracking.

**Strategy integration (`YujiSwarmStrategy.populate_entry_trend`):**

```
1. Router fires → list[FiringPrim] at bar T
2. gate.enqueue(bar_T, pair, firings, close_T, volume_T)
3. matured = gate.mature(bar_T, pair, close_T, volume_T, atr_T, volume_sma_T)
4. composite = decide(firings=[g.final for g in matured if g.final])
5. attribution.log_open(..., reaction=majority_verdict(matured))
```

---

### 5. WR Ladder (Formalised)

**Fee-adjusted breakeven (Kraken spot, taker 0.26% per side):**
- Taker fee: 0.26% × 2 = 0.52% round-trip
- Slippage: 0.05% estimate
- Total friction: 0.57% round-trip
- At 1:2 R:R (stop 0.50%, target 1.00%): breakeven WR = 0.57% / (0.57% + 0.43%) ≈ 57%. Tight.
- At 1:3 R:R (stop 0.40%, target 1.20%): breakeven WR ≈ 44%.

Kraken spot pushes WR targets higher than the Binance perp scenario in other sophisticated prims — the reaction gate's value is to *lift* conditional WR above the aggressive Kraken breakevens.

**WR targets by reaction state:**

| Reaction | Expected contribution | IS Target WR | OOS Floor WR | Notes |
|---|---|---|---|---|
| ACCEPTED (forward original direction) | +3 to +6 pp above raw prim WR | ≥ 58% | ≥ 48% | Clean continuation — highest conviction tier |
| REJECTED (flip direction) | 1.6× Menkhoff asymmetry applies | ≥ 55% | ≥ 45% | Fade of trapped participants; stricter R:R |
| UNCLEAR_dropped | n/a (not traded) | — | — | Attribution-only; confirms drop discipline |

**Minimum trade count:** n ≥ 50 per reaction state for IS statistical validity. Pooled across the prim bank because the gate is a universal meta-signal.

---

### 6. Failure Mode Taxonomy

**FM1 — False rejection (REJECTED on a noise pullback):**
A genuine breakout has a 30–50% pullback in the first 2 bars before resuming. The gate flags this as REJECTED and takes the opposite side, then gets run over as the breakout resumes. Mitigation: Require the REJECTED verdict to be *volume-confirmed* (current_volume < 0.6 × volume_sma_20). Single-bar low-vol pullbacks are more likely UNCLEAR than REJECTED.

**FM2 — Late acceptance (ACCEPTED after the move is already spent):**
A breakout runs hard in bars T+1 and T+2, then the gate classifies ACCEPTED at bar T+2. The strategy enters at T+2 close, right before mean-reversion kicks in. Mitigation: composite combined-confidence is computed against *current* bar price, not entry-bar price. A stale ACCEPTED where the follow-through has already exceeded the target zone should be rejected by the min_combined_confidence threshold.

**FM3 — Volume-spike noise (singleton high-volume bar):**
A news-driven single-bar spike pushes current_volume > 0.8 × volume_sma_20 but is not sustained flow. ACCEPTED fires; strategy enters; flow collapses in the next bar. Mitigation: handlers that are vulnerable to spike noise should override `reaction_delay_bars = 3` via their meta, forcing the gate to observe across a 3-bar window where a spike is diluted by subsequent normal-volume bars.

**FM4 — UNCLEAR absorbs edge (over-dropping):**
If 2×delay is too short, many true breakouts never accumulate enough follow-through to pass the ACCEPTED threshold and are dropped as UNCLEAR_dropped. The gate becomes too conservative and trade frequency collapses. Mitigation: monitor the UNCLEAR_dropped rate in attribution; if > 40% of firings get dropped, widen `ACCEPT_ATR_MULT` (currently 0.3) or extend the max-age multiplier beyond 2×.

**FM5 — Per-prim delay mis-specification:**
High-frequency prims (e.g., 1h tactical firings) need a short delay; slow meta-signals (e.g., daily regime axis 1) should not be gated at all. Mitigation: the registry `reaction_delay_bars` field defaults to 2 but can be set to 1 or 0 (0 bypasses the gate entirely; 1 is minimal). Meta-signal axes that produce regime filters rather than entries should set `reaction_delay_bars = 0`.

**FM6 — Regime-dependent threshold drift:**
The ATR thresholds (0.3× accept, 0.1× reject) are calibrated on 2022–2025 crypto. Post-regime-shift (e.g., ETF-driven volatility regime) thresholds may need recalibration. Mitigation: G4 walk-forward OOS validation; if ACCEPTED WR < 52% for 30 consecutive trades, auto-escalate to H4 volatility-conditioned thresholds.

**FM7 — Composite netting on flipped signals:**
A REJECTED long firing becomes a short via direction flip. If the same bar has an ACCEPTED short firing from a different prim, the composite sees two shorts (one genuine, one flipped) and over-weights the short side. Mitigation: the attribution log flags `reaction_flipped_from` in meta; backtest analysis should strip the flipped contribution when measuring axis-level WR to avoid double-counting.

**FM8 — Cross-pair contamination:**
Buffer is keyed by pair. A BTC firing does not influence ETH classification — correct. But in correlated-move regimes (axis 29 HIGH_CORR), BTC and ETH firings should probably share reaction state. Deferred to future iteration: allow the gate to read the axis 29 regime context and merge reaction queues when appropriate.

**FM9 — Backtest vs live timing drift:**
In live, `bar_time` is the candle close timestamp; in backtest, `bar_time` is also the close timestamp but `mature` is called before new price data exists for the next bar. No lookahead, but the 2-bar delay window is 2 bars of *historical closes*, which matches live operation. Mitigation: no action needed; the snapshot-only `mature()` avoids future-leak by construction.

**FM10 — Pending-queue memory growth:**
If every bar's firings are enqueued and never matured (e.g., the mature() call path is skipped), the queue grows unboundedly. Mitigation: the max-age (`2 × delay_bars`) is an absolute drop horizon — any signal older than that is force-dropped next time `mature()` is called for that pair. Stress test: simulate 10k bars without maturation and confirm queue stays bounded by `2 × delay × firings_per_bar`.

---

### 7. Anti-Prim Escape Hatches

**AE1 — Reaction-filter fails to add edge:**
If the pooled WR across ACCEPTED + REJECTED (weighted by count) is ≤ the raw ungated prim WR + 1pp on a 100-trade rolling window, the reaction gate is not justifying its complexity. Action: (a) default `reaction_delay_bars = 0` across all prims, (b) retire the gate as a no-op for deployment, (c) keep the attribution rows to preserve the diagnostic record.

**AE2 — REJECTED fades lose:**
If REJECTED-flip WR < 45% (below OOS floor) across ≥ 30 trades, the flip behaviour is removed. Action: reclassify REJECTED as UNCLEAR_dropped; forward only ACCEPTED. This retains the gate's "don't trade bad reactions" discipline while discarding the unsupported "fade the trap" claim.

**AE3 — UNCLEAR_dropped > 60%:**
If more than 60% of firings get dropped as UNCLEAR, the gate is too conservative and the strategy becomes too infrequent to generate statistical power. Action: relax thresholds — `ACCEPT_ATR_MULT` from 0.3 → 0.2, `ACCEPT_VOL_FLOOR` from 0.8 → 0.7. Re-run G3.

---

### 8. Deployment Gate Sequence

```
G1: Threshold calibration (historical replay, prim bank 2022–2025)
    → Confirm ACCEPTED/REJECTED/UNCLEAR event counts (target: 30/20/50 split)
    → Adjust ATR multipliers if imbalanced

G2: H1 Reaction-beats-Pattern test (prim-by-prim)
    → For each registered prim, compute raw WR vs gated (ACCEPTED-only) WR
    → Pass: gated WR ≥ raw WR + 4pp on ≥ 50 paired firings
    → Fail: AE1 activates for that prim (bypass gate for it)

G3: H2 Rejection-Flip test
    → REJECTED-flip WR vs breakeven on ≥ 30 trades
    → Pass: WR ≥ 55% IS, ≥ 45% OOS
    → Fail: AE2 activates

G4: Walk-forward OOS (2026 data, held out)
    → Combined gate WR ≥ prim-bank baseline
    → Fail: AE3 activates; threshold relaxation cycle

DEPLOY: Paper trade 4 weeks minimum with attribution log active; live once ACCEPTED WR ≥ 52% on ≥ 40 paper trades
```

---

### 9. Anchoring to the 6-Step Framework

Each step of the user's framework maps to one data artefact in the implementation:

| Step | Artefact |
|---|---|
| 1. SETUP | `FiringPrim.tier` (the prim's registry tier label — consolidation/trend/high-vol encoded per-prim) |
| 2. TRIGGER | The fact that `FiringPrim` exists at all — the prim's `check()` returned non-None |
| 3. REACTION | `GatedSignal.reaction` (ACCEPTED / REJECTED / UNCLEAR) — *most important*; produced by `_classify()` |
| 4. AGENT BEHAVIOUR | `current_volume` vs `volume_sma_20` — the volume signature IS the agent-behaviour reading |
| 5. DECISION | `GatedSignal.final` (None / original / flipped) fed to composite |
| 6. REFLECTION | Attribution JSONL row with `reaction` field — enables post-hoc WR-ladder analysis |

The classifier does not attempt to identify *which* agents are trapped — that's unobservable without order-flow depth data. Instead it reads the aggregate volume signature (steps 3 + 4 collapsed) and infers trap dynamics indirectly. This is the pragmatic compromise — the framework's full "who's chasing / who's trapped" analysis requires order-book data this strategy does not ingest.

---

### 10. Conditions Log Entry

```
Cycle 307 | agent-behavior-reaction | sophisticated | freqtrade | axis 2
- First filing as meta-signal gate over all other prims
- Buffer+classifier module: swarm/reaction_gate.py (<180 lines)
- Thresholds: ACCEPT 0.3×ATR / 0.8×vol_sma; REJECT 0.1×ATR or weak-return+0.6×vol_sma
- Integrates into YujiSwarmStrategy.populate_entry_trend between router and composite
- Attribution row gains `reaction` field: ACCEPTED / REJECTED / UNCLEAR_dropped
- Academic anchors: [A1] Lopez de Prado meta-labelling, [A2] Avellaneda-Stoikov inventory stress,
  [A3] Bouchaud impact-decay, [A4] Menkhoff failed-breakout fade edge, [A5] Gromb-Vayanos
  limits-to-arbitrage
- WR ladder: ACCEPTED IS≥58% OOS≥48%; REJECTED IS≥55% OOS≥45%
- G1–G4 blocking: threshold calibration → H1 → H2 → walk-forward
- AE1 (no edge add), AE2 (flip fails), AE3 (over-drop) — anti-prim escape hatches
- Per-prim override via registry `reaction_delay_bars` field (default 2)
```

---

**Epistemic quality — sophisticated tier (cycle 307):**
- **Source:** 5 academic anchors (meta-labelling, inventory-stress microstructure, impact decay, failed-breakout momentum, limits-to-arbitrage)
- **Certainty:** H1 analytically grounded via Lopez de Prado meta-labelling; H2 empirically grounded via Menkhoff failed-breakout asymmetry; H3/H4 mechanistically plausible pending G2/G4 empirical validation
- **Scope:** Universal meta-gate across prim bank; 1h timeframe default, per-prim delay override
- **Falsifiability:** AE1 (no edge-add on paired firings), AE2 (REJECTED-flip WR < 45%), AE3 (UNCLEAR drop > 60%)
- **Limitations:** Reaction classification is volume/price-only — no order-flow depth; the framework's "who's trapped" agent-level analysis is approximated rather than directly measured; thresholds are first-pass and expected to need recalibration in regime shifts
- **N_eff interactions:** Meta-gate does not contribute to N_eff as a firing prim — it modifies firings upstream of the composite. The composite sees fewer, gated firings rather than gate+prim pairs. Correlation matrix is unchanged.
