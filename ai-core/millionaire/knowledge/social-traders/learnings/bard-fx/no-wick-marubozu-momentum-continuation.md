# No-Wick (Marubozu) Momentum Continuation

**Source:** @bard.fx (rejected as copy-source — see `traders/bard-fx.md`)
**Asset class:** FX / gold (XAU/USD); generalisable to crypto perps
**Sophistication tier:** naive

## Concept (50 words)
A candle that closes at or near its extreme with effectively no opposing wick (a Marubozu) signals one-sided dominance. Enter in the candle's direction on the next bar's open or on a shallow pullback into the candle body, betting the momentum continues for at least one more leg.

## Edge thesis
Marubozu / no-wick candles concentrate one-sided absorption — a full session of dealer fills with no successful pushback. The microstructure case is dealer inventory imbalance (Stoll 1978): the side that absorbed the run is short inventory and slow to fade. The continuation edge comes from (a) momentum auto-correlation at short horizons and (b) trapped counter-trend orders inside the candle body that fuel the next leg. This is **not** original to Bard — it is standard Marubozu / "MIB candle" theory, codified in Nison (1991) and re-skinned by Omar Nowick under the "No-Wick" / "Nowick" brand. Bard's contribution is packaging.

## Setup conditions
- **Timeframe(s):** 5m / 15m primary; 1H acceptable. Lower than 5m the pattern saturates and edge degrades.
- **Instruments:** XAU/USD (Bard's primary). Generalises to BTC, ETH, NQ, ES.
- **Pre-conditions:**
  - HTF bias agrees (1H or 4H trend in same direction as candle close).
  - Inside an active session (London open, NY open, NY killzone). Avoid Asian session and lunch lulls.
  - Not within ±5min of high-impact news (CPI, NFP, FOMC).
  - The candle in question must be among the larger of the prior 20 candles (body ≥ 1.0× ATR(20)) to qualify as a real conviction move, not a low-volume drift.

## Entry signal
Mechanical:
1. Identify a candle where `wick_opposing / total_range ≤ 0.10` (10% — slightly more permissive than the 0.6% codified version because Bard's discretionary read tolerates small wicks).
2. Body-to-range ratio `body / range ≥ 0.80`.
3. Body size ≥ 1.0 × ATR(20).
4. Volume on this candle ≥ 1.2 × SMA(20) of volume.
5. Enter on next candle's open in the candle's direction, OR limit order at the 50% retracement of the Marubozu body (whichever fills first within 5 candles).
6. Cancel order if unfilled after 5 candles.

## Stop placement
Stop at the opposite extreme of the Marubozu candle (its low for longs, high for shorts) plus `0.10 × ATR(20)` buffer to avoid wick-noise stop-outs.

## Target / exit
- **Target 1:** 1.0 R (close 50% of position).
- **Target 2:** Prior swing high/low or 2.0 R (whichever is closer).
- Trail stop to break-even after Target 1 fills.
- Expected RR per full position: 1.0–1.6 R.

## Falsification gates (THE QC BAR)
**Pre-entry invalidation:**
- Counter-trend Marubozu against HTF bias → skip (don't fight the higher TF).
- Volume < 1.2× SMA(20) → skip (insufficient conviction signature).
- Body < 1.0× ATR(20) → skip (it's a small candle, not a Marubozu in any meaningful sense).
- Within ±5min of red-folder news → skip.

**Post-entry exit:**
- Next candle closes back inside the Marubozu body (>50% retraced) → exit at market, edge invalidated.
- 3 consecutive opposite-direction candles after entry → exit at market.

**Drop-the-prim trigger:** If after a 200-trade backtest on BTC/ETH/XAU 15m, hit-rate < 45% with average RR ≤ 1.0, drop. The "90% win rate" marketing claim is implausible; if realised WR is 50–60% with positive expectancy, the prim survives.

## Backtest sketch
- Data: 5m and 15m bars for XAU/USD, BTC/USDT, ETH/USDT, 2022-01 → 2026-04.
- Indicators: ATR(20), volume SMA(20), session boolean (London/NY active flag), HTF EMA(50) on 1H for bias.
- Outputs: trade count, hit-rate, average R, profit factor, max drawdown, regime decomposition (ADX < 20 vs ADX ≥ 20).
- Plateau grid: `body_to_range ∈ [0.75, 0.80, 0.85, 0.90]` × `wick_opposing_max ∈ [0.05, 0.10, 0.15]` × `body_atr_min ∈ [0.8, 1.0, 1.2]` (36 cells — within PBO safe zone if held under 25 by fixing one axis).

## Evidence from source
- "My 90% Win Rate Nowick Trading Strategy (Rules, Entries & Examples)" — public YouTube video by Bard FX, 2026-01 (https://www.youtube.com/watch?v=2LpRJTbrdF4). Title only — full transcript not extractable; technique inferred from third-party summaries of the same Omar Nowick "No-Wick" playbook he repackages.
- "My ONE candle 90% Winrate entry model (Nowick Strategy)" — https://www.youtube.com/watch?v=kvbEc3C52SY. Same technique, single-candle entry model.
- Codified version (community Pine Script): wick_opposing ≤ 0.6% of total range, body 10–50 points (XAU pip-equivalent) — https://www.tradingview.com/script/JEmYNpSk-No-Wick-Strategy-No-wick-candles-by-Sh1n1gam1/.
- IP origin: "Playbook by Omarnowick — No Mentorship" — https://www.scribd.com/document/1011928478/Playbook-by-Omarnowick-No-Mentorship.
- Name "Nowick" is a contraction of "No Wick" (it is not a person's name in the strategy's content; it became a brand). Name re-assigned by us to **No-Wick (Marubozu) Momentum Continuation** for clarity.

## Capacity
Single-trader scaleable to ≥ $1M notional on XAU/USD and major crypto perps. Hyperliquid order book on BTC/ETH absorbs 5m / 15m Marubozu trades up to mid-7-figure notional without material slippage. Edge degrades on smaller-cap perps and any equity small-cap.

## Cross-venue applicability
- **Crypto perps (Hyperliquid, Binance, Bybit):** YES — directly applicable to BTC, ETH, SOL on 5m and 15m. Liquidity sufficient.
- **US equities:** Works on liquid futures (ES, NQ) and large-cap names; degrades on thin small-caps.
- **Polymarket:** N/A — no candle structure on event markets.
- **Hyperliquid specifically:** YES. Marubozu detection is data-only; Hyperliquid's perp data is clean and dense enough to compute body-to-range and ATR robustly. This is the most ship-ready prim from Bard's library for the first-trade vertical.

## Verdict
**WATCH** — needs validation. The mechanic is clean, falsifiable, and well-anchored to standard candle theory + dealer inventory microstructure. The "90% WR" marketing claim is not credible, but a 50–60% WR at 1.0–1.6 R is plausible and would be a positive-EV prim. Recommend a 200-trade backtest on BTC/ETH 5m/15m before promoting to `millionaire/crypto/prims/naive/`. If WR ≥ 50% at avg RR ≥ 1.0 with PF ≥ 1.2, **SHIP** to `millionaire/crypto/prims/naive/no-wick-marubozu-momentum-continuation.md`.
