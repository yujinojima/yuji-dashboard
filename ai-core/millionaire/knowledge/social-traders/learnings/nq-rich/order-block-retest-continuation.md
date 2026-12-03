# Order Block — Retest Continuation

**Source:** @nq.rich / RICHK0J (rejected as copy-source — see traders/nq-rich.md). Attribution confidence: LOW. The order-block construct is the third leg of the ICT triad (sweep, FVG, OB) and is teaching-staple in the cohort.
**Asset class:** NQ/MNQ futures. Adapts to ES, crypto perps, FX.
**Sophistication tier:** intermediate (with the volume + sweep-precondition + body-confirmation gates; naive otherwise)

## Concept (50 words)
An order block is the last opposite-direction candle before a strong move that breaks structure. After the move, price often retraces back to that candle and reacts off it — the assumption is that institutional limit orders left in that zone re-engage. Enter on the retest with confirmation.

## Edge thesis
Practitioner construct without dedicated peer-reviewed validation, but the underlying mechanism is the same dealer-inventory story (Stoll 1978) as the FVG: the OB candle marks where one-sided institutional flow began, leaving the dealer book imbalanced; when price returns, dealers and the original institutional desk both have inventory reasons to engage. The OB is a discrete-zone reformulation of the same idea as a support/resistance level, with the additional precondition that *the level was created by a directional move that broke prior structure* — i.e. it filters for levels that were institutionally meaningful, not arbitrary swing points. Cohort backtests claim 50–60% WR with confirmation; without confirmation it degrades to coin-flip.

The OB has a documented over-fitting hazard: the definition is loose enough that practitioners often re-draw blocks ex-post to fit price action. The mechanical version below removes that degree of freedom by requiring the structural break to predate the OB identification.

## Setup conditions
- **Instrument:** NQ/MNQ.
- **Timeframe:** 5-min entry, 15-min for OB identification, 1h for trend context.
- **Session:** 09:30–14:00 ET (full RTH; the OB mechanism doesn't need the killzone compression).
- **Pre-conditions:**
  - Identifiable structural break (15-min): price closes above a defined swing high (for bullish OB) or below a swing low (for bearish OB).
  - The OB candle = the last bearish candle before the bullish break (for bullish OB), or the last bullish candle before a bearish break.
  - OB candle volume >= 1.2x SMA(20) — institutional-imbalance proxy (lower threshold than FVG because OBs are more frequent).
  - OB age <= 30 bars on the 15-min when retest occurs.
  - HTF (1h) trend agrees with OB direction: 1h EMA(50) sloped up for bullish OB.
  - Optional liquidity-sweep precondition: a sweep of an opposite-side stop cluster occurred *before* the OB formed — significantly upgrades WR (cohort claim, untested).

## Entry signal
1. Price retraces into the OB zone (`[ob_low, ob_high]` of the 15-min OB candle).
2. **5-min confirmation candle closes inside the OB zone in the OB direction** (bullish close inside a bullish OB).
3. Volume on the confirmation candle >= prior 5 bars' average.
4. Enter market on confirmation close.

## Stop placement
Bullish OB: stop = `ob_low − 1 ATR(14, 5min)`. Bearish: mirror. Fixed minimum 12 NQ points.

## Target / exit
- **Primary:** prior structural high (the level that was broken to confirm the OB). This is the natural objective: the move that created the OB is expected to resume.
- **Secondary:** 1.5× the height of the structural-break impulse, projected from OB.
- **Trail:** breakeven at 1R; structure-trail thereafter (move stop behind each new 5-min higher low).
- **Time stop:** exit if not at 1R within 20 bars (the dealer-inventory rationale decays).

## Falsification gates
- WR < 50% across n >= 100 NQ OB retests 2024–2026 → DROP.
- The sweep-precondition subset fails to outperform the no-sweep subset → drop the optional gate.
- Stops hit > 60% of OBs → the stop placement is too tight; re-test with `ob_low − 1.5 ATR`.
- OBs identified ex-post (looking-back overlap) outperform OBs identified live → there is data leakage in the detection; rebuild.

## Backtest sketch
- Universe: NQ continuous, 5m + 15m + 1h, 2024–2026.
- Detection requires careful *causal* OB identification: at bar `t`, check if any prior 15-min candle within the last 30 bars was the last opposite-coloured candle before a structural break that confirmed by bar `t-1`. Forbid forward-looking re-labelling.
- Plateau: OB-age max ∈ {15, 30, 45}; vol-mult ∈ {1.0, 1.2, 1.5, 2.0}; with/without sweep-precondition; with/without HTF gate.
- Cells: 48. Apply CPCV + DSR. Frequency floor: >= 30 setups/year/cell.

## Evidence from source
- richk0j.com: "structure" curriculum bucket. OBs are the second-most-cited structural primitive after FVGs.
- ICT canon (Huddleston 2010+) — OB is original ICT terminology; widely re-taught across the cohort.
- Cohort literature: TradingView OB indicator scripts, ATAS OB tutorials, Zeiierman blog.

## Capacity
Same as FVG: 1–50 contracts trivial. The 5-min confirmation entry has more time-tolerance than the killzone sweep, so slippage is friendlier.

## Cross-venue applicability
- **ES/RTY/YM:** direct transfer.
- **Crypto perps (Hyperliquid HYPE/BTC/ETH):** transfers in principle but **lower-priority than FVG and liquidity sweep** — the OB construct has the highest over-fitting risk and the weakest academic anchor. If the FVG prim ports first and works, OB becomes a marginal addition rather than a foundational technique.
- **FX/equities:** transfers.

## Verdict
**WATCH** — useful as the third leg of an ICT-style ensemble (sweep, FVG, OB) but should not lead. Build the FVG and sweep prims first; add OB only if their combined frequency is too low to feed the strategy. Promote to `millionaire/equities/prims/intermediate/` only after a clean ex-ante backtest with the causal-detection rule above.
