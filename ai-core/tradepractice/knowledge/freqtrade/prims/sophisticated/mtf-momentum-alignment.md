---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:24:07+10:00
cycle: 1
---

All three files written. Now output the prim in the required format.

---

## Prim: mtf-momentum-alignment
**Level:** sophisticated (elevated from intermediate, cycle 2 — 2026-04-24)
**Project:** freqtrade
**Parent:** intermediate/mtf-momentum-alignment (cycle 242)

### Rule
4-TF multi-timeframe momentum alignment regime classifier. When RSI_1h, RSI_4h, EMA_200_1d, and RSI_1w (new 4th TF) all agree bullishly ≥ 3 consecutive bars: BULL_ALIGNED_4 → trend prim scalar = 1.10 × r2_scalar (R²-conditioned). Dampened to 1.03 × r2_scalar when BULL_ALIGNED_4 duration exceeds τ_cap (3096h, ~129d). 3/4 TF: 1.07 × r2_scalar. BEAR_ALIGNED (0/4): 0.93× suppress. DIVERGENT (|RSI_1h − RSI_4h| > 15, 1–2 of 4 bullish): 1.05× MR amplify. Hard cap 1.20×. Axis 25/34 override retained.

### Mechanism
Four novel advances over intermediate: **(1) Late-regime dampener** — Daniel & Moskowitz (2016 JFE) crash returns concentrate at regime age > τ_median. Duration counter; 1.10× → 1.03× past τ_cap. FM7 escape: require 6-bar gap before counter resets. **(2) Weekly RSI as 4th TF** — Moskowitz/Ooi/Pedersen (2012 JFE): 12-month TSMOM strongest at weekly+ horizons. 4-TF false-alignment probability = (0.5)^4 = 6.25%. Adds BULL_ALIGNED_4 tier (1.10×) above BULL_ALIGNED_3 (1.07×). **(3) BTC-factor R²-conditioned scalar** — Liu/Tsyvinski/Yang (2022 JFE): BTC factor R² range 0.55–0.92. r2_scalar = clamp(0.95, 1.10, 0.95 + (r2_30d − 0.60)/0.25 × 0.15). R²>0.85 = systematic regime → full amplify. R²<0.60 = altcoin-season noise → reduce. **(4) CPCV+DSR 9-cell plateau** — grid: rsi_bull_threshold ∈ {47,50,53} × ema_period ∈ {100,200,250}; K=5; centroid DSR ≥ 0.50.

### Conditions
- **Works when (BULL_ALIGNED_4):** All 4 TFs bullish ≥ 3 bars; r2_scalar active; duration_bars ≤ τ_cap
- **Works when (DIVERGENT):** bull_count_4tf ∈ {1,2} AND |RSI_1h − RSI_4h| > 15 ≥ 3 bars
- **Works when (BEAR_ALIGNED):** 0/4 TFs bullish ≥ 3 bars; suppress longs
- **Fails when:** FM6 rapid regime flip (LUNA/FTX); FM7 duration counter resets via 1-bar gap (fix: 6-bar gap); FM8 1w RSI stale (fallback: drop C4, 3-TF max); FM9 ETH-BTC decoupling event (r2_30d < 0.50 → override r2_scalar = 1.0); FM10 DIVERGENT false-trigger during TF phase-in transition
- **Best pairs:** BTC/USDT:USDT, ETH/USDT:USDT meta-signal (applies to all YujiSwarmStrategy sister prims)
- **Best timeframe:** Meta-signal on 1h; informative 4h RSI, 1d EMA, 1w RSI

### Evidence
- **Source:** research (5 primary academic anchors + 6 supporting; no backtest own-data)
- **Certainty:** hypothesis (all G1 empirical gates PENDING; DRY_RUN)
- **Data:** WR delta targets: IS ≥+1.5pp (3-TF) / ≥+2.0pp (4-TF); OOS floor ≥+0.75pp (McLean-Pontiff 25–50% degradation); live floor ≥+0.50pp
- **Citations:** Jegadeesh & Titman (1993 JF); Moskowitz/Ooi/Pedersen (2012 JFE); Daniel & Moskowitz (2016 JFE); Jegadeesh (1990 JF); Liu/Tsyvinski/Yang (2022 JFE); Griffin/Ji/Martin (2003 JF); McLean & Pontiff (2016 JF); Bailey/Borwein/López de Prado (2014 JPM)

### Limitations
FM1 (1d EMA stale data gap); FM2 (startup warmup < 4800 bars); FM3/FM4 (axis 25/34 suppress override); FM5 (RSI boundary ambiguity near 50); FM6 (rapid regime flip — inherent latency, not patchable by this prim); FM7 (late-regime counter reset exploit; mitigation: 6-bar gap requirement); FM8 (1w RSI stale; mitigation: fallback to 3-TF); FM9 (ETH/BTC decoupling event; mitigation: r2_scalar floor override at r2_30d < 0.50); FM10 (DIVERGENT false-trigger during TF phase-in; mitigation: detect rising bull_count pattern). Six anti-prim escape hatches (AP_A: BULL_ALIGNED null; AP_E: late-regime dampener null → remove; AP_F: r2_scalar null → fix to 1.0).

### Implementation
1w RSI via `@informative('1w')`; r2_scalar from rolling 720-bar corr²(ETH_ret, BTC_ret); `duration_bars` counter with 6-bar gap tolerance; late_regime_flag boolean column; `mtf_trend_scalar_36` / `mtf_mr_scalar_36` broadcast to YujiSwarmStrategy sister prims. File: `YujiMTFMomentumAlignmentStrategy.py` (upgrade 1w informative + r2 computation + duration counter).

### Conditions Log Entry
- Works when: 4-TF bullish alignment (1h/4h/1d/1w RSI+EMA) ≥ 3 bars; r2_30d > 0.60; duration_bars ≤ 3096h
- Fails when: Axis 25/34 suppress active; 1w data gap; ETH/BTC decoupling (r2_30d < 0.50); rapid regime flip < 3 bars; late-regime (> τ_cap) — dampener active
- Last validated: never (RESEARCH elevation cycle 2, 2026-04-24; DRY_RUN; backtest required)

---

**Files written:**
- `knowledge/freqtrade/prims/sophisticated/mtf-momentum-alignment.md` — full sophisticated prim (new)
- `knowledge/conditions-log.md` — intermediate entry marked `[historical — superseded cycle 2]`; sophisticated entry appended
- `knowledge/epistemic-index.md` — intermediate row marked SUPERSEDED; sophisticated row added

**Bank state:** 37 naive / 39 intermediate / **41 sophisticated** (+1). 37 freqtrade regime axes.

**Next cycle:** BACKTEST-ANALYSIS — `YujiMTFMomentumAlignmentStrategy.py` with 4-TF upgrade (add 1w RSI informative, r2_scalar, duration counter). Pass: G1_36A WR delta ≥+1.5pp vs NEUTRAL (n≥20); G1_36B suppress (n≥15); G1_36C DIVERGENT (n≥20). If any fail → activate AP_A/B/C escape hatch and simplify.
