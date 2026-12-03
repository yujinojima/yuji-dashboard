# Gold NY Killzone — Liquidity Sweep + FVG Retest

**Source:** @bard.fx (rejected as copy-source — see `traders/bard-fx.md`)
**Asset class:** XAU/USD (gold) primary; transferable to BTC perps
**Sophistication tier:** intermediate

## Concept (50 words)
At 7:00–10:00 ET (NY killzone), wait for price to sweep a near-term liquidity pool (prior swing high or low), then form a Fair Value Gap (FVG) on the rejection leg. Enter on the first retracement back into the FVG with break-of-structure confirmation. Target the opposite side of the swept range.

## Edge thesis
The NY killzone concentrates the highest gold-market volume of the day, anchored by the 8:30 ET US data drop and the 9:30 ET US equity open. The setup combines two well-documented edges: (a) liquidity sweeps trap counter-trend traders who supplied stops at the swept extreme — Hendershott & Menkveld (2014) shows ~67% of intraday price pressure mean-reverts; (b) Fair Value Gaps mark dealer-inventory imbalance zones that magnetise price for rebalancing (Stoll 1978). Bard FX did not invent this — it is the mainstream ICT/SMC NY-killzone playbook recycled into a paid course. The free YouTube content demonstrates the pattern on live gold sessions.

## Setup conditions
- **Timeframe(s):** Bias on 1H / 15m, execution on 5m or 1m.
- **Instruments:** XAU/USD primary; BTC/ETH on the same clock (NY killzone applies to crypto liquidity too).
- **Pre-conditions:**
  - Time window: 07:00–10:00 ET (NY killzone). Bard often references the 8:30 ET data drop as the volatility injection.
  - HTF bias defined: 1H trend (EMA(50) slope and price vs EMA(200)) sets directional preference.
  - Identifiable near-term liquidity: prior 1H swing high (for short setup) or prior 1H swing low (for long setup) within ±0.5 × ATR(20, 1H) of current price.
  - No high-impact news inside the killzone (CPI, NFP, FOMC) — those are *trade-the-news* setups, different prim.

## Entry signal
**Long setup:**
1. Inside 07:00–10:00 ET, price sweeps a recent 1H swing low (wick prints below the prior low by ≥ 0.10 × ATR(20, 1H)).
2. Same 5m candle or the next closes back above the swept low.
3. A bullish FVG forms within the next 6 × 5m candles (three-candle pattern: `high[i-2] < low[i]`, gap 0.05–0.4% of price for gold; 0.1–0.6% for crypto).
4. Break of structure confirms — price prints a 5m higher-high above the local swing-high formed during the rejection leg.
5. Enter on retracement: limit buy at FVG midpoint OR at FVG top (whichever fills within 8 × 5m candles). Cancel order if unfilled.

Short setup is mirror.

## Stop placement
Below the swept liquidity wick low (long) / above the swept wick high (short), plus 0.10 × ATR(20, 5m) buffer.

## Target / exit
- **Target 1:** Opposite end of the rejection range (the local swing-high that formed during the rejection leg). Close 50% of position.
- **Target 2:** Daily VWAP, or the next 1H swing high/low, or 2.5 R — whichever closer.
- Trail stop to entry after Target 1 fills.
- Expected RR: 1.5–3.0 R per full setup.

## Falsification gates (THE QC BAR)
**Pre-entry invalidation:**
- Sweep occurs but price does NOT close back above the swept level within 2 × 5m candles → genuine breakdown, skip.
- No FVG forms within 6 candles of the rejection → no entry trigger, skip.
- ADX(14, 1H) > 40 (parabolic / news-driven trend) → skip; FVGs in trends become continuation gaps not retracement zones.
- Outside 07:00–10:00 ET → skip (the prim is killzone-specific; no edge claim outside).

**Post-entry exit:**
- Price closes 5m candle below the swept liquidity wick low (long) → exit at market.
- Price stays inside FVG for > 6 × 5m candles without progress → exit at break-even.

**Drop-the-prim trigger:** If 100-trade backtest shows hit-rate < 40% with average RR < 1.5, drop. Setup is sensitive to FVG-detection rules — re-test with 2 alternative FVG definitions before discarding.

## Backtest sketch
- Data: 5m XAU/USD and BTC/USDT bars, 2022-01 → 2026-04, filtered to 07:00–10:00 ET window.
- Indicators: ATR(20) on 1H and 5m, FVG detector (3-candle pattern), session window flag, ADX(14) on 1H, EMA(50) and EMA(200) on 1H for bias.
- Output: trade count per month (gold should produce ~8–15/month; crypto ~5–10), hit-rate, avg R, profit factor, time-of-day P&L distribution within the killzone.

## Evidence from source
- "Day Trading with Free Signals (GOLD) - Nowick Strategy" — https://www.youtube.com/watch?v=AGBfLfkZX3Q. Title confirms gold focus and "free signals" framing during what his content elsewhere identifies as NY killzone live streams.
- "LIVE DAY TRADING - (XAU/USD) - LETS GET IT!" — https://www.youtube.com/watch?v=ftwV8je15s8. Live NY-session gold scalping context.
- The full sequence (sweep → FVG → BoS → retest) is the canonical ICT NY-killzone model documented at fxnx.com and acy.com (cited in research). Bard's framing matches this model exactly. Name "Gold NY Killzone — Liquidity Sweep + FVG Retest" assigned by us.

## Capacity
- Gold spot/CFDs: $5M+ notional comfortable on a 5m setup; XAU/USD intraday liquidity is ~$50B+ during NY killzone.
- Crypto perps: ≥ $1M on BTC/ETH; degrades fast below top-10 perps.
- Single-trader scaleable.

## Cross-venue applicability
- **Hyperliquid:** YES on BTC and ETH perps. NY killzone is a real volume window on crypto too (~30–40% of intraday volume concentrated 13:00–17:00 UTC = 09:00–13:00 ET). FVG detection works identically on perps OHLC.
- **US equities:** Works on /ES and /NQ futures during US cash-open killzone (09:30–10:30 ET).
- **Polymarket:** N/A.
- **FX majors:** Works on EUR/USD, GBP/USD; Bard does not focus there.

## Verdict
**WATCH** — strongest of Bard's setups in expected-value terms because it stacks two independent edges (sweep mean-reversion + FVG fill). Compound edge is plausible 55–65% WR at 1.5–2.0 R. Validate against existing `liquidity-sweep-reversal.md` and `fair-value-gap-price-discovery.md` intermediate prims — this is essentially their **time-windowed killzone composition**. If composition delivers ≥ 5pp WR uplift over either standalone prim, **SHIP** as a sophisticated-tier composition prim at `millionaire/crypto/prims/sophisticated/ny-killzone-sweep-fvg-composition.md`.
