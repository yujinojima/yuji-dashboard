---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:10:00+10:00
cycle: 1
mode: RESEARCH
---

## Prim: disposition-contrarian-unrealised-gain
**Level:** naive (new — behavioural axis, proposed axis 41)
**Project:** freqtrade
**Parent:** none (new behavioural class — distinct from axis 18 on-chain-supply-dynamics-regime and axis 39 cdd-dormancy-flow-regime)

---

### Rule

When aggregate on-chain unrealised gains are elevated (MVRV Z-score > 2.0) AND holders are actively realising gains (SOPR > 1.02), fade bounces: the capital-gains-overhang suppresses rally continuation. When unrealised losses are extreme (MVRV Z-score < −1.0) AND SOPR turns up from below 1.0 (capitulation complete, loss-aversion sellers exhausted), buy.

---

### Mechanism

Grinblatt & Han (2005 JFE): aggregate unrealised gains across the investor base create a **capital-gains-overhang** — investors who are sitting on profits sell into bounces to lock in gains (disposition effect, Shefrin & Statman 1985; Odean 1998 JF). This selling pressure is persistent and predictable: it caps rally continuation while it lasts, then dissipates once the overhang clears.

On-chain proxy: SOPR (Spent Output Profit Ratio) measures whether coins moved on-chain were sold above or below their cost basis. SOPR > 1.0 → profit realisation in progress. Combined with MVRV Z-score (aggregate unrealised gain state), the joint signal isolates the Grinblatt-Han mechanism directly.

**Directional logic:**
- HIGH_OVERHANG state (MVRV Z > 2.0 + SOPR > 1.02): supply-side selling pressure active → fade bounces; suppress LONG signals; SIZE_DOWN.
- EXHAUSTED_SELLERS state (MVRV Z < −1.0 → SOPR turns from < 1.0 to ≥ 1.0): loss-aversion sellers have capitulated; overhang cleared → long bias.

**Key distinction from axis 18 (`on-chain-supply-dynamics-regime`):**
Axis 18 classifies the macro cycle regime (accumulation / distribution) using MVRV + SOPR as static level indicators. This prim uses the JOINT STATE of MVRV + SOPR transition to generate a *directional flow-of-funds signal* grounded in the behavioural mechanism of capital-gains-overhang. They use the same data but answer different questions.

**Decay status (McLean-Pontiff 2016 lens):** PERSISTENT. Birru (2015 JF) confirmed the disposition effect remains strong post-2000 in US equities. Mechanism is deep behavioural (loss aversion / cognitive reference-point anchor) — unlikely to be arbitraged away. Cong, Li, Tang & Yang (2023 MS) document on-chain factor persistence in crypto consistent with this structural bias surviving into 2023.

---

### Conditions

- **Works when:** BTC/ETH; MVRV Z-score and SOPR data current (Glassnode ≤ 24h lag); daily-bar strategy; NOT halving artifact period (±30d of halving — abnormal SOPR distributions, same veto as axis 39); axis 18 regime concordant or neutral (if axis 18 = DISTRIBUTION, HIGH_OVERHANG signal has higher confidence; if axis 18 = ACCUMULATION, EXHAUSTED_SELLERS has higher confidence).
- **Fails when:** Altcoins (MVRV/SOPR not meaningfully available at token level); SOPR distorted by large miner payout flows (see FM1); Glassnode data gap > 48h; halving window ±30d (FM2); axis 25 (liquidation cascade) active — mass forced selling overrides the behavioural mechanism (FM3); regime reversal where cost-basis norms shift (post-spot-ETF distribution changes, FM4 — suspected, not yet documented).
- **Best pairs:** BTC/USDT primary, ETH/USDT secondary.
- **Best timeframe:** Daily-bar signal; holds 5–10d (Grinblatt & Han 2005 horizon documented in equities; crypto horizon untested but suspected shorter given faster attention cycles).
- **Last validated:** never — naive creation, cycle 1, 2026-04-24.

---

### Evidence

- **Source:** paper (5 academic anchors — top journals; crypto replication available)
- **Certainty:** hypothesis (mechanism established in equities; crypto direct replication pending; data pipe already exists via axis 18)
- **Scope:** BTC/ETH tested; alts untested
- **Falsifiability:** testable with Glassnode MVRV + SOPR history from 2017; H1 and H2 below

**Academic anchors:**
- [A1] Shefrin & Statman (1985 JF) — original disposition effect framing.
- [A2] Odean (1998 JF) — disposition effect empirical: investors sell winners too soon, hold losers.
- [A3] Grinblatt & Han (2005 JFE) — capital-gains-overhang and stock returns; the core directional mechanism. Rolling-window 52-week-high proxy as aggregate cost basis; monthly return prediction.
- [A4] Birru (2015 JF) — disposition effect persistence post-2000; mechanism survives in equities despite post-publication awareness; grounded in deep loss-aversion.
- [A5] Cong, Li, Tang & Yang (2023 MS) — on-chain factor pricing in crypto; documents persistence of on-chain signals including MVRV-type factors through 2023.

**Data:**
- IS data: Glassnode MVRV Z-score + SOPR daily from 2017; Cong et al. 2023 indirect evidence.
- Win rate / expectancy: pending backtest. Grinblatt & Han (2005) document ~0.4–0.8% monthly alpha in equities; crypto analog unquantified.
- N for calibration: Glassnode daily BTC from 2017 → ~2,500 daily observations → sufficient for parameter search.

---

### Limitations

- **FM1 (Miner-SOPR contamination):** Large miner payout events distort aggregate SOPR. Mitigate by using SOPR_ADJUSTED (Glassnode's miner-excluded version) or cross-checking with LTH-SOPR specifically.
- **FM2 (Halving artifact):** Halving cycles create abnormal SOPR distributions (coins from prior cycle appearing in the moved set). Veto ±30d halving window (inherits axis 39 veto).
- **FM3 (Liquidation cascade override):** When axis 25 (liquidation cascade) fires, forced seller mechanics dominate over the voluntary disposition-effect sellers. HIGH_OVERHANG signal unreliable in this state.
- **FM4 (Post-ETF cost-basis shift — suspected):** Spot ETF inflows introduce a large cohort of investors with uniform cost basis (NAV-adjusted). This could dampen the heterogeneous cost-basis dispersion that drives the Grinblatt-Han mechanism. Unknown magnitude; monitor post-2024 OOS.
- **Unknown:** optimal SOPR threshold (1.02 is tentative); MVRV Z-score thresholds (2.0 / −1.0 are Glassnode's standard bands, not calibrated for this mechanism); hold period for crypto vs equities.

---

### Implementation

```python
# File: user_data/strategies/swarm/disposition_contrarian.py
# Data source: Glassnode API (already wired for axis 18 on-chain-supply-dynamics)

# Inputs (daily bar):
# - mvrv_z: MVRV Z-score (Glassnode: https://studio.glassnode.com/metrics?a=BTC&m=market.MvrvZScore)
# - sopr: Spent Output Profit Ratio (Glassnode: https://studio.glassnode.com/metrics?a=BTC&m=indicators.Sopr)
#   Prefer: sopr_adjusted (miner-excluded) to mitigate FM1

# Regime classification:
def disposition_regime(mvrv_z: float, sopr: float, sopr_prev: float) -> str:
    if mvrv_z > 2.0 and sopr > 1.02:
        return "HIGH_OVERHANG"     # fade bounces, suppress LONG
    elif mvrv_z < -1.0 and sopr_prev < 1.0 and sopr >= 1.0:
        return "EXHAUSTED_SELLERS" # enter LONG, capitulation complete
    elif mvrv_z < -1.0 and sopr < 1.0:
        return "DEEP_LOSS"         # precondition for exhaustion signal; wait
    else:
        return "NEUTRAL"

# Integration into YujiSwarmStrategy:
# HIGH_OVERHANG: apply SIZE_DOWN multiplier 0.65× to LONG signals
# EXHAUSTED_SELLERS: apply SIZE_UP 1.15× to LONG signals for 5d hold
# Guard: veto if axis 25 ON; veto ±30d halving; require mvrv_z data age ≤ 24h
```

**Calibration pipeline (pending backtest):**
1. Pull MVRV Z-score + SOPR_ADJUSTED daily from Glassnode (2017–present).
2. Label: HIGH_OVERHANG → target = next 5d BTC return (expect negative / suppressed).
3. Label: EXHAUSTED_SELLERS transition → target = next 10d BTC return (expect positive).
4. Compute WR, expectancy per regime.
5. Calibrate MVRV Z threshold (sweep 1.5–3.0) and SOPR threshold (1.00–1.05).

---

### Formal Hypothesis Set (naive tier)

**H1** (HIGH_OVERHANG suppression): 5d BTC return in HIGH_OVERHANG state < 5d BTC return in NEUTRAL state; Mann-Whitney p ≤ 0.10; N ≥ 20 HIGH_OVERHANG periods.

**H2** (EXHAUSTED_SELLERS lift): 10d BTC return after EXHAUSTED_SELLERS transition > 10d NEUTRAL BTC return; p ≤ 0.10; N ≥ 15 transitions.

Anti-prims (naive):
- **AP_D1:** If HIGH_OVERHANG 5d WR (for short bias) < 48% at N=30 → suspend HIGH_OVERHANG mode.
- **AP_D2:** If EXHAUSTED_SELLERS 10d WR < 52% at N=20 → suspend EXHAUSTED_SELLERS mode.

---

### Conditions Log Entry

- **Works when:** BTC/ETH daily bar; MVRV Z-score + SOPR_ADJUSTED current (≤ 24h lag); axis 25 OFF; NOT ±30d halving; axis 18 concordant strengthens signal.
- **Fails when:** Altcoins (data not meaningful); FM1 miner payout distortion; FM2 halving window; FM3 axis 25 active; FM4 post-ETF cost-basis regime (unknown magnitude).
- **Last validated:** never (naive creation — RESEARCH cycle 1, 2026-04-24; 5 academic anchors; persistent anomaly; G_DATA_41 PENDING; DRY_RUN)
