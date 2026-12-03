# NY Open Killzone — Session Bias Filter

**Source:** @nq.rich / RICHK0J (rejected as copy-source — see traders/nq-rich.md). Attribution confidence: MEDIUM. The richk0j.com landing page explicitly names "sessions" as one of the five curriculum buckets. The NY-open killzone is the canonical "session" the NQ-funded-scalper cohort teaches.
**Asset class:** NQ/MNQ (primary). ES, FX majors at the equivalent open. Crypto perps need the bias re-fit by asset.
**Sophistication tier:** intermediate (it's a regime/filter prim, not an entry trigger; it gates the other prims rather than firing standalone)

## Concept (50 words)
The first 60 minutes of NY equity-futures trading (09:30–10:30 ET) concentrate the highest volume and most directional moves of the day. Define a directional bias for this window using overnight-range / pre-market action, then permit only setups that align with the bias. Reject setups in the 12:00–13:30 ET lunch lull.

## Edge thesis
Three mechanisms: (1) Intraday volume profile (Admati & Pfleiderer 1988 "A Theory of Intraday Patterns") — concentrated trading at session open is rational because liquidity and information aggregate, lowering execution costs. (2) Asymmetric information arrival — overnight news, Asia/Europe macro, and pre-market futures price-discovery all crystallise at the cash open. (3) Killzone framing in ICT — practitioner observation that institutional desks execute size in well-defined windows, leaving identifiable signatures (sweeps, FVGs, OBs) primarily inside those windows. The intraday-volume-profile finding is robust across decades of equity microstructure research; the killzone framing is the practitioner overlay on top of it. The combined edge is not a standalone signal — it's a *filter* that improves the WR of every other directional prim that passes through it.

## Setup conditions
This prim is a *session/regime gate*, not an entry. It defines:
- **Active windows (high-priority):** 09:30–10:30 ET, 13:30–14:30 ET (London close + macro data slot), 15:00–16:00 ET (cash close run).
- **Inactive windows (no-trade):** 12:00–13:30 ET lunch lull, 16:15–17:00 ET maintenance, overnight 18:00–02:00 ET (low conviction).
- **Pre-bias formation (08:00–09:30 ET):**
  - If pre-market range > overnight range → bullish bias if break is up, bearish if down.
  - If overnight took out PDH and held → bearish bias for NY (sweep complete; reversion likely).
  - If overnight took out PDL and held → bullish bias.
  - If neither extreme tagged → neutral; require 2x confluence on entries.

## Entry signal
N/A standalone. This prim **gates** other prims. Permitted compositions:
- `liquidity-sweep-ny-open-reversal` only fires if the NY-open killzone window is active AND the sweep direction agrees with the pre-market bias.
- `fair-value-gap-retracement-entry` only fires inside an active window.
- `order-block-retest-continuation` only fires inside active windows.

## Stop placement
N/A (filter prim).

## Target / exit
N/A (filter prim).

## Falsification gates
- Sub-windowed backtest of the FVG and sweep prims shows no WR uplift inside active windows vs full RTH → drop the killzone gate (it's overfit folklore).
- Lunch-lull subset shows positive expectancy → the no-trade window is wrong.
- Pre-market bias filter fails to discriminate winning from losing setups → drop the bias formation rule.
- Active-window subset has lower WR than full RTH → wrong direction; reverse the gate.

## Backtest sketch
- Universe: NQ 1m, 2024-01 → 2026-04.
- Procedure: run each entry-trigger prim (sweep, FVG, OB) twice — once with the killzone gate, once without. Compare WR, average R, expectancy, max drawdown, signal frequency.
- Decision rule: gate is kept iff WR uplift >= 3pp AND signal frequency >= 60% of ungated count (we don't want a filter that destroys signal volume for a marginal WR bump).
- Test pre-market-bias rule similarly: gate sweep/FVG signals on bias agreement; compare with/without.

## Evidence from source
- richk0j.com — "sessions" is one of five curriculum pillars (paraphrased from landing page).
- ICT canon — killzones (Asian, London, NY) are foundational; documentation across TradingView ICT scripts and Phidias Prop Firm guides.
- Academic: Admati & Pfleiderer (1988) intraday-pattern model; Foster & Viswanathan (1990) on liquidity concentration at open/close.

## Capacity
N/A (filter prim) — capacity is determined by the underlying entry triggers it gates.

## Cross-venue applicability
- **NQ/ES/RTY/YM:** direct.
- **FX:** killzone re-fits to London open (08:00 GMT) and NY open (13:30 GMT).
- **Crypto perps (Hyperliquid):** **caveat — crypto trades 24/7, so "session" is a softer construct.** Three plausible inflections: 13:30 UTC (NY equity open), 08:00 UTC (London open), 00:00 UTC (Asia turnover). HYPE specifically may have its own attention cycle around US morning given retail concentration. Re-fit per asset; do not blindly transfer the 09:30–10:30 ET window.
- **Single-name equities:** direct; NY open is the canonical equity session.

## Verdict
**WATCH** for NQ — needs the comparative backtest to confirm the gate adds expectancy. **DROP** as a direct port to crypto — the underlying mechanism (concentrated equity-session liquidity) doesn't exist in 24/7 markets in the same way. Crypto needs its own session-timing prim built from on-chain activity and CEX-volume-profile data, not ported from equity killzones.
