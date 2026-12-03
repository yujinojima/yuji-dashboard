---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:17:02+10:00
cycle: 1
---

---

## Prim: stablecoin-depeg-systemic-stress
**Level:** sophisticated (elevated from intermediate)
**Project:** freqtrade
**Parent:** intermediate/stablecoin-depeg-systemic-stress (cycle 203)

### Rule
Stablecoin peg-stability circuit breaker (SUPPRESS-only meta-signal). Poll CoinGecko cross-venue median every 15 min. Classify stress mode. Apply **continuous severity floor** based on N_eff stablecoin correlation, DeFi TVL-at-risk, τ-stratified exponential decay, and (conditionally) intermediary capital depletion state. Floor range: **0.88× → 0.70×**.

### Mechanism
DeFi collateral devaluation pathway (unchanged from intermediate). New sophisticated-only channel:

**Intermediary capital depletion amplifier** — Aldasoro, Beltran & Grinberg (BIS WP 1340, March 2026) IV-identifies: 1% net stablecoin inflow → +40 bps CIP deviation; **effect amplifies when intermediary balance-sheets are depleted**. When SEVERE_STRESS + DXY BULL_STRONG + 7d net stablecoin flow < −2%, the depeg-to-crypto transmission is ~1.5× stronger → additional −0.05 floor extension (0.80 → 0.75×). This is the first BIS-grade causal estimate of the Gromb/Vayanos (2002) mechanism in a crypto context, upgrading the theoretical anchor to empirically measured.

### What changed from Intermediate

| Dimension | Intermediate | Sophisticated |
|-----------|-------------|--------------|
| Severity scale | Binary: 0.88× / 0.80× | **Continuous:** N_eff + TVL-at-risk; range 0.88–0.70× |
| Multi-stablecoin rule | ≥ 2 stablecoins → flat SEVERE | **N_eff formula** (ρ≈0.50): N=2→1.33, N=3→1.50; scaled depth |
| TVL sensitivity | None | **DeFiLlama TVL-at-risk:** max 0.10 additional depth |
| Recovery model | Flat 6h/12h cooldowns | **τ-stratified exponential:** USDT τ≈4h, USDC τ≈18h, FDUSD τ≈8h |
| Intermediary stress | Not modelled | **BIS WP 1340:** DXY bull + net outflows → −0.05 extension |
| Global floor | 0.80× (hard) | **0.70×** (reachable at max TVL + intermediary stressed) |
| CPCV+DSR | 6-cell (Sortino ≥ 0.03) | **9-cell** (DSR ≥ 0.50) |
| Academic anchors | 5 | **6** (+BIS WP 1340) |

### Evidence — 6 Academic Anchors
1. **Lyons & Viswanath-Natraj (2023 JFE)** — 1,500 bps USDC/USDT spreads; AP constraint confirmed; PRIMARY
2. **Gorton & Zhang (2021 NBER 29166)** — bank-run taxonomy; basis for collateral-backed vs algorithmic classification
3. **Gromb & Vayanos (2002 JF)** — AP capital constraint mechanism (theoretical)
4. **Cimon & Walsh (2023 BOC WP)** — DeFi collateral liquidation channel; TVL-at-risk calibration
5. **Uhlig (2022 NBER WP 30199)** — algorithmic death spiral; validates PERMANENT flag
6. **Aldasoro, Beltran & Grinberg (2026 BIS WP 1340)** — **NEW PRIMARY**: IV-causal stablecoin flow → FX; state-dependent amplification under intermediary capital depletion; +40 bps CIP per 1% net flow; **unlocked sophisticated elevation**

### Conditions Log Entry
- Works when: MINOR_STRESS (collateral-backed depeg 0.30–0.80%, ≥45 min; DeFi TVL > $5B; exogenous cause); floor continuous 0.80–0.88×
- Works when: SEVERE_STRESS (≥ 0.80% depeg; or ≥2 simultaneous); floor base 0.80×; TVL-scaled → 0.75×; intermediary-amplified → 0.70×
- Works when: INTERMEDIARY_AMPLIFIER (BIS WP 1340): SEVERE_STRESS + DXY BULL_STRONG + 7d net flow < −2% → additional −0.05 depth
- Fails when: Venue glitch < 30 min; axis 25 fires first (axis 34 redundant); DeFiLlama unavailable (fallback to flat floors)
- Deployment gates: G_DATA_34 → G1_34A–G1_34E → INDEP_34 → G2_34 (9-cell DSR ≥ 0.50)
- Anti-prim AP_F: G1_34D WR delta < 0.5pp → retire BIS amplifier; revert 0.80× flat
- Last validated: never (RESEARCH elevation — cycle 1, 2026-04-24; DRY_RUN)
- **Prim bank: freqtrade 37 naive / 39 intermediate / 40 sophisticated**

### Implementation
- `user_data/strategies/meta_signals/axis34_stablecoin_depeg.py` — StablecoinDepegCircuitBreaker (N_eff + TVL + τ-decay + intermediary amplifier)
- `user_data/strategies/meta_signals/axis34_defillama_client.py` — DeFiLlama TVL thin wrapper
- `user_data/strategies/meta_signals/axis34_flow_monitor.py` — Glassnode/Artemis 7d net-mint monitor

**Commit:** `cd50705`
