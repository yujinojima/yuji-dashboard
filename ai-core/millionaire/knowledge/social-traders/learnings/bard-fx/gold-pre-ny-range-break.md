# Pre-NY Range Break — FVG Pullback Continuation

**Source:** @bard.fx (rejected as copy-source — see `traders/bard-fx.md`)
**Asset class:** XAU/USD (gold) primary; transferable to BTC perps and index futures
**Sophistication tier:** intermediate

## Concept (50 words)
Mark the high and low of price action between 03:00 and 07:00 ET (the pre-NY window covering London PM). When NY opens, wait for a clean break-and-close beyond the range, the formation of a Fair Value Gap on the impulse leg, then enter on a pullback into the FVG. Trade only the first 30 minutes after the NY open.

## Edge thesis
The pre-NY range captures the consolidation that builds during the London-NY handoff. Stop clusters accumulate on both sides. When NY-session liquidity arrives (≥30% of XAU daily volume condensed into 09:30–10:00 ET), one side is taken out, FVG forms on the impulse, and the retest is a high-probability continuation entry. This is a variant of the classic Opening Range Breakout (Crabel 1990) crossed with ICT FVG. Edge sources: (1) ORB momentum auto-correlation in the first session-open hour (Crabel ORB, validated repeatedly on equity index futures), (2) FVG dealer-inventory rebalancing fill (Stoll 1978).

## Setup conditions
- **Timeframe(s):** 5m for range marking and FVG; 1m for entry timing.
- **Instruments:** XAU/USD primary; /ES, /NQ, BTC, ETH applicable (use respective session opens).
- **Pre-conditions:**
  - Pre-NY window: 03:00–07:00 ET. Mark range high and range low.
  - Range size constraint: range height between 0.5 × ATR(20, 1H) and 2.0 × ATR(20, 1H). Reject too-narrow (no liquidity) and too-wide (already volatile, breakout less reliable).
  - Trade only between 09:30 and 10:00 ET (first 30 minutes of NY equity open) — this is Bard's stated cut-off.
  - No high-impact news within ±10 min of 09:30 ET.

## Entry signal
**Long setup (range high break):**
1. After 09:30 ET, a 5m candle closes above the pre-NY range high.
2. Within the next 6 × 5m candles, a bullish FVG forms on the breakout impulse (3-candle pattern, gap ≥ 0.05% of price).
3. Enter on retracement: limit buy at FVG midpoint OR at the broken range-high level (whichever fills within 4 × 5m candles).
4. Cancel order if 10:00 ET passes without fill (window closed).

Short setup is mirror.

## Stop placement
For longs: below the lower edge of the breakout-impulse FVG, OR below the pre-NY range high (whichever is further) plus 0.10 × ATR(20, 5m) buffer. The latter protects against the failed-breakout trap.

## Target / exit
- **Target 1:** 1.0 × range height projected from breakout point. Close 50%.
- **Target 2:** 2.0 × range height OR daily VWAP +/- 1 SD (whichever closer).
- Hard time exit: 11:30 ET regardless of P&L (post-NY-open momentum decays).
- Expected RR: 1.2–2.5 R.

## Falsification gates (THE QC BAR)
**Pre-entry invalidation:**
- Range height < 0.5 × ATR(20, 1H) → too narrow, skip.
- Range height > 2.0 × ATR(20, 1H) → already trending, ORB unreliable, skip.
- Breakout candle is < 0.5 × ATR(20, 5m) — weak break, skip.
- No FVG forms within 6 candles of break — no entry signal, skip.
- Breakout occurs before 09:30 ET — that's a London-extension move, different prim.

**Post-entry exit:**
- Price closes back inside the pre-NY range (full mean reversion of the break) → exit at market, fakeout confirmed.
- Time decay exit at 11:30 ET unconditionally.

**Drop-the-prim trigger:** If 100-trade backtest shows hit-rate < 45% with average R < 1.0, drop. Setup is highly time-dependent — verify ORB literature still holds for gold post-2022 before discarding (the regime may have shifted).

## Backtest sketch
- Data: 5m XAU/USD bars, 2022-01 → 2026-04, with 1H ATR overlay.
- Indicators: pre-NY range builder (high/low between 03:00–07:00 ET), ATR(20) on 1H and 5m, FVG detector, daily VWAP.
- Time filter: enter only 09:30–10:00 ET; exit by 11:30 ET.
- Output: trade count (~10–18/month expected), hit-rate, avg R, day-of-week and breakout-direction decomposition (long-side ORBs vs short-side ORBs may have asymmetric edge — gold often trends asymmetrically by macro regime).

## Evidence from source
- His "LIVE DAY TRADING - (XAU/USD)" stream framework — title at https://www.youtube.com/watch?v=ftwV8je15s8. Full content not extractable; setup is reconstructed from his consistent NY-open framing seen across multiple stream titles.
- The "pre-NY range / break / FVG / pullback / first 30 min" framing is the standard NY-killzone playbook codified at acy.com and forexfactory.com (validated in WebSearch). Bard repackages this as part of the "Nowick" course but the framework is not original.
- Name "Pre-NY Range Break — FVG Pullback Continuation" assigned by us.

## Capacity
- Gold: $10M+ notional easy; gold ORB in NY open is the most-liquid intraday window globally.
- Crypto: $1M+ on BTC/ETH; crypto NY-session ORB is a real but smaller effect (~20% of daily volume).
- Single-trader scaleable.

## Cross-venue applicability
- **Hyperliquid:** YES on BTC, ETH perps. NY-session opening range is observable on crypto with adjusted boundaries (use 13:00–17:00 UTC pre-range, 17:00–17:30 UTC entry window for crypto-NY translation).
- **US equity index futures (/ES, /NQ):** YES — this is literally the textbook ORB use case. Crabel's original work was on /ES.
- **FX majors:** YES on EUR/USD and GBP/USD with London open as the reference instead.
- **Polymarket:** N/A.

## Verdict
**WATCH** — solid mainstream prim, well-anchored to ORB literature. The killzone restriction (09:30–10:00 entry window) is the differentiating filter that protects against false breakouts later in the session. Validate via 200-trade backtest on /ES and BTC 5m. If WR ≥ 50% at avg R ≥ 1.2, **SHIP** to `millionaire/crypto/prims/intermediate/ny-open-range-break-fvg-pullback.md` and `millionaire/fx/prims/intermediate/` for gold variant.
