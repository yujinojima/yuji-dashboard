# Market Structure Shift — Entry Trigger

**Source:** @nq.rich / RICHK0J (rejected as copy-source — see traders/nq-rich.md). Attribution confidence: LOW-MEDIUM. The richk0j.com landing page lists "structure" as one of the five curriculum pillars. Market-structure-shift (MSS) — also called Change of Character (CHoCH) — is the canonical structural construct in the SMC/ICT cohort.
**Asset class:** NQ/MNQ futures. Direct transfer to ES, crypto perps, FX, single-name equities.
**Sophistication tier:** intermediate (with the displacement and confluence gates; naive otherwise — most retail re-tellings of MSS are pure pattern-matching with no falsification)

## Concept (50 words)
Market structure on a given timeframe is a sequence of higher highs / higher lows (uptrend) or lower highs / lower lows (downtrend). A market structure shift occurs when an opposite-direction impulse breaks the most recent significant swing. Enter on the first pullback after the shift, with displacement (large-body candle) confirming the break.

## Edge thesis
The mechanism is two-part: (1) a regime-detection claim — that an MSS marks the moment when the dominant order flow flips direction, and (2) an early-entry claim — that the first pullback after the shift offers a low-risk entry into the new regime before it is fully priced. The first claim is loose (regime changes don't always announce themselves cleanly) but is the same intuition behind academic regime-switching models (Hamilton 1989). The second claim is the practitioner's bet: that the post-shift pullback is shallow because the new dominant flow doesn't allow deep retracements. Empirical support is mostly cohort backtests (50–60% WR with confirmation, untested rigorously).

The key discipline is the *displacement* requirement: the candle that breaks the swing must be a wide-range body candle (>= 1.5x ATR(14)) — not a marginal break by a wick. This filter rejects the false breaks that the naive version of the prim suffers from.

## Setup conditions
- **Instrument:** NQ/MNQ.
- **Timeframe:** 5m or 15m for entry; 1h for HTF context.
- **Session:** RTH 09:30–15:00 ET. The MSS works in any session but the cohort focuses on RTH.
- **Pre-conditions:**
  - Identifiable pre-shift structure: at least 2 swing highs and 2 swing lows in the prior 30 bars (5m), defining either an uptrend or downtrend.
  - Displacement candle: the candle that breaks the most recent significant opposite-direction swing has body size >= 1.5x ATR(14) on the entry timeframe.
  - Volume on the displacement candle >= 1.5x SMA(20).
  - Optional liquidity-sweep confluence: an MSS that occurs *after* a sweep of the prior swing extreme is materially stronger (cohort claim, untested).
  - HTF (1h) regime is neutral or already aligned with the new direction (don't take a 5m bullish MSS against a 1h established downtrend).

## Entry signal
1. Displacement candle closes beyond the most recent significant opposite swing (e.g. for bullish MSS: 5m close > most recent 5m lower high).
2. Wait for pullback: price must retrace at least to 50% of the displacement candle's range, but not deeper than its low (for bullish).
3. **Confirmation candle: bullish 5m close above the displacement candle's midpoint, on volume >= prior 5 bars' average.**
4. Enter market on confirmation close.

## Stop placement
For bullish MSS: stop = `displacement_candle_low − 0.5 ATR(14)`. For bearish: mirror. Fixed minimum 12 NQ points.

## Target / exit
- **Primary:** the swing extreme on the *opposite* side of the new trend (e.g. for bullish MSS: prior swing high before the shift sequence began).
- **Secondary:** 1.5× the displacement candle's range, projected from entry.
- **Trail:** breakeven at 1R; structure-trail behind each new 5m higher low (bullish) thereafter.
- **Time stop:** exit if not at 1R within 15 bars (regime call has decayed).

## Falsification gates
- WR < 50% across n >= 100 NQ MSS setups 2024–2026 → DROP.
- Removing the displacement-size filter does not degrade WR by >= 5pp → the displacement gate is overfit decoration.
- Pullback-required variant performs worse than enter-on-displacement-close → the early-entry premise is wrong; revert to a simpler breakout entry.
- Sweep-confluence subset doesn't outperform the no-sweep subset → drop the optional gate.

## Backtest sketch
- Universe: NQ continuous, 5m + 1h, 2024–2026.
- Detection — careful causal swing identification: at bar `t`, compute swings using a fractal/Williams-style rule with lookback `k=5`. Require the displacement candle to have closed by `t-1` (no forward-look).
- Plateau: displacement multiplier ∈ {1.0, 1.5, 2.0, 2.5}; pullback depth ∈ {30%, 50%, 70%}; with/without sweep confluence; with/without HTF gate.
- Cells: 48. CPCV + DSR. Frequency floor: >= 40 setups/year/cell.

## Evidence from source
- richk0j.com — "structure" curriculum bucket. MSS/CHoCH is the structural concept the SMC cohort teaches.
- ICT canon — "change of character" is original ICT vocabulary; MSS is the SMC-derivative naming.
- Cohort literature: TradingView SMC indicators (LuxAlgo, Tradingview-SMC), Phidias, joshyattridge/smart-money-concepts Python package on GitHub.
- Academic distant relative: Hamilton (1989) Markov regime-switching models — same intuition (regime breaks discrete and detectable), formalised.

## Capacity
Same as FVG and OB: 1–50 contracts trivial, 50–500 has slippage on the entry candle. Frequency is high enough (100+ setups/year on NQ, very rough estimate) for size to compound meaningfully on a single account.

## Cross-venue applicability
- **NQ/ES/RTY/YM:** direct.
- **Crypto perps (Hyperliquid):** transfers — the structural-shift idea is timeframe-agnostic and asset-agnostic. HYPE/BTC/ETH on 15m–4h is the natural fit. Swing-detection parameters need re-fitting (crypto has noisier intra-bar structure).
- **FX:** transfers; standard SMC application.
- **Single-name equities:** transfers but degraded — earnings and news create structural shifts that aren't tradable.

## Verdict
**WATCH** for NQ — clean technique but no rigorous backtest yet. Build it third in the queue (after FVG and liquidity-sweep, both of which have stronger academic anchoring). **WATCH** as a Hyperliquid port — viable but lower-priority than FVG. Promote to `millionaire/equities/prims/intermediate/` only after a CPCV-validated WR >= 55% with the causal swing-detection rule.
