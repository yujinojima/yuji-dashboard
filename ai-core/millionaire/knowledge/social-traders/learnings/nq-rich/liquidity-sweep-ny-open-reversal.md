# Liquidity Sweep — NY Open Reversal

**Source:** @nq.rich / RICHK0J (rejected as copy-source — see traders/nq-rich.md). Attribution confidence: LOW. The technique is the dominant entry trigger in the NQ-funded-scalper cohort he positions himself in; he almost certainly teaches a variant of it, but no direct caption/video evidence retrievable in this pass.
**Asset class:** NASDAQ-100 e-mini and micro futures (NQ/MNQ). Adapts cleanly to crypto perps (Hyperliquid HYPE/BTC/ETH) and to FX majors at session opens.
**Sophistication tier:** intermediate (the conceptual frame is naive ICT; the regime-gated, confirmation-required version is intermediate)

## Concept (50 words)
At the New York equity-futures open, price first runs above the prior session's high (or below the low) to harvest stop orders parked just outside the range, then reverses through the swept level. Enter the reversal on the close back inside the range, not on the wick.

## Edge thesis
Three converging mechanisms: (1) Stoll (1978) dealer-inventory rebalancing — market makers absorbing the stop cascade are left with one-sided inventory and pull quotes back toward fair value. (2) ICT/SMC stop-hunt narrative — institutional desks need counterparty liquidity to fill size; the cluster of stops above PDH/below PDL is the cheapest source. (3) Asymmetric session liquidity — the 09:30–10:30 ET window concentrates daily volume into the first hour, so the sweep-and-revert pattern compresses into a tradable timeframe instead of dragging across days. The ResearchGate 2024 EUR/USD liquidity-pool study found prior-day-low sweeps reverted on 23.8% of days (n=84), and the BTC weekly SFP work cited in the freqtrade liquidity-sweep prim showed 91% reversion with confirmation (n=22). Cohort-typical NQ implementations claim 55–65% win rates with a confirmation candle.

## Setup conditions
- **Instrument:** NQ or MNQ. Equivalent setups exist on ES, CL, GC.
- **Timeframe:** 1–5 minute for entry trigger, 15-minute for structure context.
- **Session:** 09:30–10:30 ET ("NY killzone" in ICT vocabulary). Secondary window 10:00–11:00 ET around the cash-equity 10:00 macro data slot.
- **Pre-conditions:**
  - Prior-day high (PDH) or low (PDL) clearly defined and within ~30 NQ points of the open.
  - Asia/London session left a definable range (no all-day trend that already broke and held).
  - VIX < 30 (extreme volatility regimes turn sweeps into genuine breakouts).
  - No tier-1 macro release in the next 30 min (NFP, CPI, FOMC kill the mean-reversion edge).

## Entry signal
Mechanical, falsifiable:
1. Price prints a 1-minute candle whose **wick** extends >= 0.10% (~20 NQ points) beyond PDH (for short) or PDL (for long).
2. **Body of that candle, or the next candle, closes back inside** the prior range (i.e. below PDH for the short case).
3. Volume on the sweep candle >= 1.5x the trailing 20-bar average (institutional-flow proxy).
4. Time stamp falls in 09:30–10:30 ET window.
5. Optional CVD divergence: cumulative-volume-delta on the sweep candle is opposite-signed to the wick (positive CVD on a downside wick = absorbing).
Enter market or limit on the close of the confirmation candle.

## Stop placement
Beyond the swept extreme by 1 ATR(14) on the 1-minute chart, or fixed 15 NQ points (whichever is wider). For shorts: stop = sweep-candle high + 1 ATR. For longs: stop = sweep-candle low − 1 ATR.

## Target / exit
- **Primary target:** opposite side of the prior range (PDL for a short from PDH-sweep, and vice versa).
- **Secondary target:** prior session VWAP, then prior-day midpoint.
- **Trail:** move stop to breakeven once 1R achieved; trail behind 5-min swing structure thereafter.
- **Time stop:** exit any open position by 11:00 ET if neither target nor stop hit (the killzone edge decays).

## Falsification gates
- WR < 50% across n >= 100 NY-open setups on NQ 2024–2026 → DROP.
- Average R achieved < 1.0 over n >= 50 winners → DROP (a coin-flip pays nothing after slippage).
- Edge does not survive a 25 bp slippage adjustment → DROP.
- Performance materially better in the *no-confirmation* variant than the *confirmation-required* variant → reverts to naive tier and we re-examine.
- VIX > 30 subset shows positive expectancy → the regime gate is wrong.

## Backtest sketch
- Universe: NQ continuous futures, 1-minute and 5-minute bars, 2024-01 → 2026-04.
- Loop: at each 09:30 ET session open, mark PDH/PDL. Walk forward 1-minute bars 09:30 → 10:30. For each bar, evaluate the 5-step entry filter. Record wick extent, confirmation latency, volume ratio, CVD sign. Simulate fills with 1-tick adverse slippage. Stop = sweep extreme ± 1 ATR. Targets at PDL/PDH and prior-day VWAP.
- Plateau axes: wick threshold ∈ {0.05%, 0.10%, 0.15%, 0.20%}; confirmation window ∈ {same-bar, next-bar, within-3-bars}; volume multiplier ∈ {1.0, 1.5, 2.0}.
- Total cells: 36. Within PBO safe zone for 100+ trades, marginal otherwise — apply CPCV.
- Frequency floor: setups must occur >= 40 times per year on NQ to be statistically tractable.

## Evidence from source
- richk0j.com — landing page lists "structure" and "sessions" as two of the five curriculum buckets. The NY-open killzone is the canonical "session" the cohort teaches; PDH/PDL sweeps are the canonical "structure" event. Paraphrase, not quoted at length.
- @nq.rich Instagram — handle name and "🏦🥷🏼" emoji set are typical of the smart-money-stop-hunt aesthetic; profile content not retrievable in this pass.
- ICT canon (Inner Circle Trader, 2010+) — defines the killzone + sweep pattern; the specific NQ implementation is community-developed.
- Cohort literature: Phidias Prop Firm guide, Aron Groups buy-side/sell-side liquidity write-up, Zeiierman 2024.

## Capacity
NQ retail-scalper signal. The setup occurs roughly 80–150 times per year (rough estimate, needs frequency scan). Fills in 1–10 NQ contracts are trivial; 50+ contracts begin to suffer slippage during the volatile open. Capacity ceiling for a single-account retail trader: ~$2M notional per fill. This is the wrong technique for institutional size; it is built around retail-prop-firm scale.

## Cross-venue applicability
- **Equity index futures (ES, RTY, YM):** direct transfer. ES is more liquid, RTY less liquid but more volatile.
- **Crypto perps (Hyperliquid HYPE/BTC/ETH):** transfer requires redefining "session open." UTC midnight, 08:00 UTC, and 13:30 UTC (NY equity open) are the three liquidity inflections in BTC. The PDH/PDL concept survives; the killzone window must be re-fit per asset. The freqtrade `liquidity-sweep-reversal.md` prim (intermediate tier) already validates the conceptual core for crypto with ADX < 30 regime gating.
- **FX majors:** London open (08:00 GMT) and NY open (13:30 GMT) are the analogous killzones. EUR/USD ResearchGate 2024 study supports.
- **Equities (single names):** transfer is poor — single-name liquidity is too fragmented and event-driven; index futures are where the institutional stop-hunt economics work.

## Verdict
**WATCH** — for NQ and ES adoption inside the equities sleeve, contingent on a frequency scan and CPCV-validated WR >= 55%. The freqtrade prim already SHIPS the crypto variant; the equities-futures version is a port, not a discovery. Promote to `millionaire/equities/prims/intermediate/` once the NQ frequency scan completes and yields a tradable signal count.
