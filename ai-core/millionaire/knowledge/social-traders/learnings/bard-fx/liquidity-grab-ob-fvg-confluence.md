# Liquidity Grab + Order Block + FVG — Three-Layer SMC Confluence

**Source:** @bard.fx (rejected as copy-source — see `traders/bard-fx.md`)
**Asset class:** XAU/USD primary; transferable to crypto perps and futures
**Sophistication tier:** sophisticated

## Concept (50 words)
Require three independent SMC signals to align before entering: (1) a liquidity grab that sweeps a recent extreme and rejects, (2) an Order Block — the last opposing-direction candle before the impulse that broke market structure — present in the rejection zone, (3) a Fair Value Gap inside or adjacent to that Order Block. Enter on retest of the OB-FVG zone with break-of-structure confirmation.

## Edge thesis
Each leg has independent academic anchors: liquidity sweeps exploit trapped stops (Hendershott & Menkveld 2014 — 67% intraday price-pressure reversion); Order Blocks mark the last institutional accumulation candle before structural break (Stoll 1978 dealer inventory theory); FVGs are dealer rebalancing zones. The compound probability argument is straightforward: if each leg alone has ~55% WR, requiring all three independent confirmations should push WR materially higher (Bayesian update, assuming partial independence). The trade-off is signal frequency collapses — confluence is rare. Bard's content presents this as the "high-probability" filter version of standard SMC; the framework is canonical ICT, recycled.

## Setup conditions
- **Timeframe(s):** Bias on 1H, structure on 15m, execution on 5m.
- **Instruments:** XAU/USD, BTC/USDT, ETH/USDT, /ES, /NQ.
- **Pre-conditions:**
  - Defined HTF bias on 1H (EMA(50) slope > 0 for longs).
  - Identifiable 15m liquidity pool (recent swing extreme) within ±0.75 × ATR(20, 1H) of current price.
  - ADX(14, 1H) between 15 and 35 (needs structure, not parabolic — confluence model breaks in pure trends).
  - Active session: London or NY (Asian session optional, lower frequency).

## Entry signal
**Long setup:**
1. Price sweeps a 15m swing low (wick ≥ 0.10 × ATR(20, 15m) below the prior low) and rejects (close back above).
2. Identify the **Order Block** = the last bearish 5m or 15m candle prior to the bullish impulse leg that broke 15m structure. Mark its body high and body low.
3. Identify a bullish **FVG** within or immediately above the OB body (3-candle pattern, gap ≥ 0.05% of price).
4. Wait for **Break of Structure** (BoS): price prints a 5m higher-high above the local swing-high formed during the rejection leg.
5. Enter on retracement: limit buy at FVG midpoint, with the OB body acting as a deeper safety net for re-entry. Cancel after 8 × 5m candles unfilled.

Short setup is mirror.

## Stop placement
Below the OB body low (long) or above the OB body high (short), plus 0.10 × ATR(20, 5m) buffer. The OB is the structural invalidation level.

## Target / exit
- **Target 1:** Local 15m swing high formed pre-sweep. Close 50%.
- **Target 2:** Next 1H structural level (swing high/low or daily VWAP). Close 50%.
- Trail stop to entry on T1 fill, to T1 on T2 fill.
- Expected RR: 2.0–4.0 R per full position. The confluence model's edge is in the high-RR tail.

## Falsification gates (THE QC BAR)
**Pre-entry invalidation:**
- Any of the three signals (sweep, OB, FVG) absent → no trade.
- BoS does not form within 6 × 5m candles of rejection → no trade.
- ADX(14, 1H) > 40 → skip (parabolic trend; confluence model's mean-reversion bias is wrong-side).
- No HTF bias agreement → skip; this prim does NOT counter-trend the HTF.

**Post-entry exit:**
- Price closes 5m candle below the OB body low (long) → exit, structural invalidation.
- Setup stalls inside FVG for > 8 × 5m candles without progress → exit at break-even.

**Drop-the-prim trigger:** Signal frequency expected to be 4–8/month per instrument. If 60-trade backtest (12 months on a single instrument) shows hit-rate < 55% with avg RR < 2.0, the compound-confluence thesis fails — drop. Also drop if signal frequency < 2/month (signal too rare to justify maintenance).

## Backtest sketch
- Data: 5m and 15m bars for XAU/USD, BTC/USDT, ETH/USDT, 2022-01 → 2026-04.
- Indicators: 15m swing detector, ATR(20) on 15m and 5m, OB detector (last opposite-color candle before structural-break impulse), FVG detector, BoS detector, ADX(14, 1H), EMA(50) on 1H.
- Composition stress test: compare to standalone `liquidity-sweep-reversal.md` and `fair-value-gap-price-discovery.md` — confluence must deliver ≥ 5pp WR uplift OR ≥ 0.5 R uplift to justify the frequency loss.
- Output: per-instrument trade count, hit-rate, avg R, profit factor, time-to-target distribution.

## Evidence from source
- Bard's content frequently shows multi-step SMC chart walkthroughs in his free YouTube videos demonstrating exactly this composition (sweep → OB mark-up → FVG → BoS → retest entry). The framework is standard ICT; verification of his framing comes from third-party SMC resources at https://acy.com/en/market-news/education/confirmation-model-ob-fvg-liquidity-sweep-j-o-20251112-094218/ and the canonical "Liquidity Grab + OB + FVG" PDF at https://www.scribd.com/document/974892957/Liquidity-Grab-OB-FVG-Trading-Strategy that maps to his teaching.
- Name "Liquidity Grab + OB + FVG — Three-Layer SMC Confluence" assigned by us.

## Capacity
- Gold and BTC/ETH: $10M+ notional comfortable.
- Smaller crypto perps (top 10–30): $250k–$1M depending on book depth.
- Single-trader scaleable; confluence rarity (low-frequency) is itself capacity-friendly.

## Cross-venue applicability
- **Hyperliquid:** YES on BTC and ETH. The three-layer composition is data-only (no exchange-specific dependency). On Hyperliquid this is the highest-RR sophisticated prim from Bard's library.
- **US equity index futures:** YES on /ES and /NQ.
- **FX majors:** YES on EUR/USD, GBP/USD.
- **Polymarket:** N/A — no candle structure.

## Verdict
**WATCH** — most theoretically sound of Bard's prims because it stacks three independent edges. Practically, the signal frequency may be the killer — if it produces fewer than 5 trades/month per instrument, opportunity cost vs simpler prims is high. Run a 12-month backtest first to measure frequency. If signal count ≥ 5/month/instrument and WR ≥ 60% at avg RR ≥ 2.0, **SHIP** to `millionaire/crypto/prims/sophisticated/sweep-ob-fvg-confluence.md`.
