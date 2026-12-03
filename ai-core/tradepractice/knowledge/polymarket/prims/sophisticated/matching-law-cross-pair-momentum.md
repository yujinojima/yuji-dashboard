---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:31:24+10:00
cycle: 1
---

---

## Prim: matching-law-cross-pair-momentum
**Level:** sophisticated (elevated from intermediate)
**Project:** freqtrade
**Axis:** 35

### Rule
Cross-pair mean-reversion modifier. `rel_ret_diff = eth_ret_30d − btc_ret_30d`; z-score over 90d window. MODE_A (ETH underperforms, z < −1.5): amplify ETH entries at 1.08× base. MODE_B (BTC underperforms, z > +1.5): 1.06× base. AMPLIFY-only, no SUPPRESS direction. Axis 25/34 hard-floor override.

### 4 Advances Over Intermediate

**[1] τ_half reversion decay model** — Calibrated from Lehmann (1990 JF): equity weekly reversal half-life ≈ 5–10 days; crypto analog τ_half = 480h (ETH MODE_A) / 360h (MODE_B). Past τ_half, amplify scalar decays linearly to 1.0× over 240h then withheld fully. Prevents amplifying into the reversion tail after the front-load completes.

**[2] Multi-pair expansion** — SOL at 0.75× scalar discount (higher idiosyncratic variance); ADA at 0.65×; BNB excluded (exchange-specific factor). Pair-specific structural event windows. Grounded in Herrnstein & Prelec (1991) melioration theory for multi-option simultaneous matching-law dynamics.

**[3] BTC factor R²-conditioned tri-zone scalar** — R² > 0.85: pairs too correlated, tiny reversal → 0.93×. R² [0.60–0.85]: optimal reversal zone → 1.0×. R² < 0.60: idiosyncratic altcoin noise → 0.95×. Both extremes reduce expected edge; intermediate R² is the mechanism's home.

**[4] CPCV+DSR 9-cell formal plateau** — `z_threshold ∈ {1.0,1.5,2.0} × window_bars ∈ {480,720,1080}`. K=5 CPCV. Centroid (1.5, 720h) DSR ≥ 0.50; IS Sharpe ≥ 0.50.

### Conditions
- **Works when:** rel_ret_z outside ±1.5; persistence ≥ 3 bars; ADX_4h < 35; not in structural event window; hours_in_mode < τ_half; R²_BTC_ETH ∈ [0.60–0.85]
- **Fails when:** FM1 data gap; FM2 insufficient warmup; FM3/FM4 axis 25/34 override; FM5 |rel_ret_diff| < 0.02; FM6 structural event window; FM7 past τ_half+τ_decay; FM8 ADX ≥ 35

### Evidence
8 academic anchors: Herrnstein 1961 (PRIMARY, matching law), Lo & MacKinlay 1990 RFS (PRIMARY, reversal mechanism), Jegadeesh 1990 JF, Liu/Tsyvinski/Yang 2022 JFE, Moskowitz & Grinblatt 1999 JF, **Lehmann 1990 JF** (NEW — τ_half calibration), **Herrnstein & Prelec 1991** (NEW — multi-pair melioration), **Liu & Tsyvinski 2021 RFS** (NEW — direct crypto reversal evidence)

### Deployment Gates
`G_DATA_35` (trivial) → `G1_35A/B` (MODE_A/B WR ≥+1.5pp, n≥15-20, MW p<0.10) → `G1_35C/D` (persistence + ADX gates) → `G1_35E` (τ decay improvement ≥+0.5pp, n≥10) → `G1_35F` (R² conditioning WR delta, n≥20) → `G1_35G` (SOL secondary ≥+1.0pp) → `INDEP_35` → `G2_35` (9-cell CPCV+DSR, DSR ≥ 0.50)

### Anti-prim Gates
AP_A (MODE_A WR≤0 → retire), AP_B (MODE_B WR≤0 → retire), AP_C (ρ≥0.30 → merger with axis 29), AP_D (persistence null → 1-candle), AP_E (McLean-Pontiff), AP_F (τ decay null → remove), AP_G (R² null → fix r2_scalar=1.0)

### Conditions Log Entry
- Works when: ETH/BTC relative return z-score at ±1.5 extreme, sustained ≥ 3h, non-trending (ADX<35), within τ_half, intermediate BTC R²
- Fails when: data gap, structural event window, past τ_half+τ_decay, ADX≥35, axis 25/34 active
- Last validated: never (RESEARCH cycle 1, 2026-04-24; DRY_RUN)

---

**Bank state after cycle 1:** freqtrade 37N / 39I / **42S** (+1 today: axis 35; note: axis 36 also elevated in parallel cycle 2 today). 36 regime axes unchanged. Intermediate `matching-law-cross-pair-momentum` marked SUPERSEDED in epistemic index. Conditions log appended. Committed `6b93bbb`.
