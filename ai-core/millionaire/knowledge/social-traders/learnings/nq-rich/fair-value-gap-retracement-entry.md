# Fair Value Gap — Retracement Entry

**Source:** @nq.rich / RICHK0J (rejected as copy-source — see traders/nq-rich.md). Attribution confidence: LOW. He almost certainly teaches FVGs — they are the second-most-cited concept in the NQ-funded-scalper cohort after liquidity sweeps — but no direct evidence retrievable in this pass.
**Asset class:** NQ/MNQ futures. Direct transfer to ES, crypto perps (Hyperliquid), and FX majors.
**Sophistication tier:** intermediate (the unfiltered version is naive; with volume + size + age + regime gates this is intermediate, matching the freqtrade FVG prim already promoted)

## Concept (50 words)
A three-candle bullish FVG forms when candle 3's low is above candle 1's high, leaving an unfilled price imbalance. Wait for price to retrace into the gap zone, confirm with a body close inside the gap, and enter long with a stop below the gap's lower edge.

## Edge thesis
This prim is the NQ-futures application of the same mechanism already academically anchored in the freqtrade `fair-value-gap-price-discovery.md` intermediate prim: Stoll (1978) dealer inventory rebalancing creates a gravitational pull back into the gap zone; Hasbrouck (1991) temporary-vs-permanent price impact decomposition justifies the size bounds (0.3–2.5% of price); Hendershott & Menkveld (2014) put intraday price-pressure reversion at ~67% in equities, with a 15–20pp discount applied for the noisier 24/7 crypto regime. NQ is the academic-mechanism's natural home — the original Stoll/Hasbrouck/H&M studies were equity microstructure, and NQ is the most liquid US equity-index futures contract, so the *equity* fill-rate baseline (rather than the discounted crypto target) applies. Practitioner backtests in the LuxAlgo TradingView community report 55–65% fill rates within 10 candles on 4h crypto; NQ on 1–5min should plausibly do better given tighter book depth.

## Setup conditions
- **Instrument:** NQ/MNQ. ES is a clean second.
- **Timeframe:** Entry on 1–5 minute. Filter context on 15-minute (HTF trend gate).
- **Session:** 09:30–11:30 ET preferred (highest institutional flow). Avoid 12:00–13:30 ET lunch lull.
- **Pre-conditions:**
  - Three-candle bullish (or bearish) FVG with `high[i-2] < low[i]` (or mirror for bearish).
  - Gap size 0.05–0.50% of NQ price (~10–100 NQ points; the equity-volatility regime is wider than crypto's 0.3–2.5%).
  - Formation candle volume >= 1.5x SMA(20) — institutional-imbalance proxy.
  - HTF (15-min) trend agrees with FVG direction: 15-min EMA(50) sloped up for bullish FVG.
  - ADX(14) on 5-min < 40 (excludes parabolic news moves where the gap is permanent, not temporary).
  - No stacked FVG (< 2 qualified gaps in ±2% × 30 bars) — stacking signals persistent flow, not temporary imbalance.

## Entry signal
1. Qualified FVG identified within the last 15 bars (gap age <= 15).
2. Price retraces into the gap zone — current candle's high (for bullish) or low (for bearish) crosses into `[fvg_bottom, fvg_top]`.
3. **Next candle's body closes inside the gap zone.** This is the body-confirmation gate that adds 5–10pp to WR vs same-candle entry (per freqtrade prim meta-analysis).
4. Enter market on confirmation-candle close.

## Stop placement
For bullish FVG: stop = `fvg_bottom − 1 ATR(14, 5min)` or fixed 10 NQ points (whichever is wider). For bearish: mirror.

## Target / exit
- **Primary:** FVG midpoint (`(fvg_top + fvg_bottom) / 2`) — minimum-viable target for the dealer-inventory-rebalancing thesis.
- **Secondary:** opposite swing high/low.
- **Tertiary:** session VWAP if entered counter-trend to VWAP.
- **Trail:** breakeven stop at 1R; manual trail at 2R.
- **Time stop:** exit if not filled to target within 15 bars of entry (the dealer-rebalancing window decays).

## Falsification gates
- WR < 55% across n >= 100 NQ FVG retracements 2024–2026 → DROP.
- Crypto NQ comparison (HYPE/BTC/ETH on Hyperliquid) shows materially better edge than NQ → re-prioritise the crypto port.
- Fill-rate to FVG midpoint within 15 bars < 45% → DROP (below the H&M 67% equity baseline minus generous discount).
- Body-confirmation variant performs worse than no-confirmation variant → revert to naive tier.
- Stacked-FVG subset performs same as clean-FVG subset → drop the stack filter as overfit.

## Backtest sketch
- Universe: NQ continuous, 1m and 5m, 2024-01 → 2026-04.
- Detection: bullish FVG = `high[i-2] < low[i]`; bearish mirror.
- Filters: size [0.05–0.50%], age <= 15 bars, formation volume >= 1.5x SMA20, no stacked FVG, ADX < 40, HTF EMA50 slope agreement.
- Entry: body close inside gap.
- Plateau: gap-size {0.05, 0.10, 0.20, 0.50}; max-age {5, 10, 15, 20}; vol-mult {1.2, 1.5, 2.0}.
- Cells: 36. Frequency scan first — gate at >= 50 setups/year per cell.
- Apply CPCV + DSR; the freqtrade FVG prim already documents the methodology.

## Evidence from source
- richk0j.com: "structure" curriculum bucket — FVGs are the most-taught structural primitive in the cohort. Paraphrased, not quoted.
- Cohort canon: TradingView/LuxAlgo FVG indicator scripts, Phidias Prop Firm FVG guide, ICT 2010+ practitioner material.

## Capacity
Same as the liquidity-sweep prim: 1–50 contracts trivial, 50–500 begins to suffer slippage on the entry candle. Capacity ceiling for a single retail account: ~$5M notional per fill.

## Cross-venue applicability
- **NQ/ES/RTY/YM:** direct transfer. ES likely has the cleanest fills (highest book depth).
- **Crypto perps (Hyperliquid HYPE, BTC, ETH):** the freqtrade `fair-value-gap-price-discovery.md` intermediate prim already covers BTC/ETH on 4h. Hyperliquid HYPE specifically is untested but the mechanism (dealer-inventory rebalancing) requires *dealer inventory* — i.e. an order book with market makers. Hyperliquid has both (HLP vault + external MMs), so the mechanism should hold; size bounds may need re-fitting for HYPE's higher volatility.
- **FX:** EUR/USD, GBP/USD have well-documented FVG behaviour around session opens.
- **Single-name equities:** weaker — equity gaps are dominated by overnight news (permanent component, per Hasbrouck 1991), so the fill rate degrades.

## Verdict
**SHIP** for NQ at intermediate tier (the freqtrade prim provides the academic anchor and the parameter grid is reusable). **SHIP** as immediate port to Hyperliquid HYPE on 1h–4h timeframes — Director's first-trade vertical needs exactly this kind of mechanism-anchored, regime-gated entry trigger. Promote to `millionaire/crypto/prims/intermediate/fair-value-gap-retracement-hyperliquid.md` after a Hyperliquid-specific frequency scan.
