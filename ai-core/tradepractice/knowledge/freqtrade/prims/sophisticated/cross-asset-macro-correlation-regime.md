---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:20:04+10:00
cycle: 1
mode: RESEARCH
---

## Prim: cross-asset-macro-correlation-regime
**Level:** sophisticated (revised from cycle 120 — cycle 1, 2026-04-24)
**Project:** freqtrade
**Parent:** intermediate/cross-asset-macro-correlation-regime (cycle 118)

### Rule
Suppress-only meta-signal (axis 17). DCC-GARCH ρ_t (threshold 0.40) determines sub-regime: `crypto_native` / `neutral_coupled` / `fear_driven` / `momentum_driven`. **NEW cycle 1:** RMT complexity gap cg_t = λ₁/Σλᵢ − ρ̄_pairwise (5-asset PCA on daily returns) adds phase detection. Phase I (cg_t rising, ρ_t ∈ 0.35–0.40) → early partial suppress 0.97×/0.98×; Phase II (ρ_t ≥ 0.40) → full sub-regime modifiers per 4×3 lookup; Phase III (cg_t declining, ρ_t 0.30–0.40 falling) → relaxed 0.99×. Output: `macro_corr_modifier_17` broadcast to all YujiSwarmStrategy sister prims.

### Mechanism

**Retained from cycle 120:**
DCC-GARCH (Engle 2002) replaces static Pearson. GARCH(1,1) on each return series → standardised residuals ε_t → DCC update: Q_t = (1 − 0.03 − 0.95)Q̄ + 0.03(ε_{t-1}ε'_{t-1}) + 0.95Q_{t-1}. ρ_t threshold 0.40 (not 0.50) corrects vol-clustering bias: Katsiampa (2017) finds BTC GARCH α+β = 0.968, inflating static Pearson by 0.08–0.15. DCC detects regime transitions 5–8 days earlier than rolling Pearson.

**New cycle-1 mechanism — RMT complexity gap:**
Mukhia, Ansari & Nurujjaman (2026, arXiv:2604.19107) identify a robust 3-phase structural signature during exogenous shocks using Random Matrix Theory. They define complexity_gap = λ₁_normalised − ρ̄_pairwise, where λ₁_norm = leading eigenvalue / sum of eigenvalues and ρ̄ = mean pairwise absolute correlation across the asset matrix. Confirmed across G5 markets in COVID crash, 2022 bear, GFC, and the 2025 US tariff shock event.

Three phases:
- **Phase I:** cg_t rising while ρ_t < 0.40. Correlation structure concentrating — systematic loading increasing. Detects onset 3–5 trading days before DCC threshold crossing. DCC is blind here (FM5).
- **Phase II:** cg_t at local maximum, ρ_t ≥ 0.40. Peak co-movement. Existing DCC sub-regime modifiers apply. Most crowded entry point for suppress positions.
- **Phase III:** cg_t declining, ρ_t falling from peak (range 0.30–0.40). Structural recovery. DCC remains in suppress zone due to lag, but market has partially normalised.

Theoretical basis for eigenvalue-based regime detection: Laloux et al. (1999, Phys Rev Lett) establish that the leading eigenvalue absorbs market-wide co-movement, while the bulk eigenvalue spectrum is random noise. Plerou et al. (2002, PRE) confirm this decomposition holds across market regimes.

### Conditions

| Phase | ρ_t range | cg_t condition | MR modifier | Momentum modifier |
|-------|-----------|----------------|-------------|-------------------|
| BASELINE (crypto_native) | < 0.35 | low / flat | 1.00× | 1.00× |
| **Phase I (pre-suppress)** | 0.35–0.40 | rising ≥ 2 daily bars | **0.97×** | **0.98×** |
| Phase II — fear_driven | ≥ 0.40, VIX > 28 | peak | 0.92× | 0.95× |
| Phase II — neutral_coupled | ≥ 0.40, VIX 20–28 | peak | 0.95× | 0.98× |
| Phase II — momentum_driven | ≥ 0.40, VIX < 20 | peak | 0.97× | 1.05× |
| Phase II — event_spike | ≥ 0.40, RV ratio > 2.5× | causation bypass | skip correlation regime | skip |
| **Phase III (recovery)** | 0.30–0.40, falling | declining ≥ 2 daily bars | **0.99×** | **0.99×** |

- **Works when (Phase I):** cg_slope > 0 for ≥ 2 consecutive daily bars; ρ_t ∈ 0.35–0.40; sub-regime not momentum_driven (VIX ≥ 20)
- **Works when (Phase II):** ρ_t ≥ 0.40; sub-regime classifier active; axis 25 check (event_spike RV ratio gate)
- **Works when (Phase III):** cg_slope < 0 for ≥ 2 bars; ρ_t ∈ 0.30–0.40 and declining; relaxation magnitude 50% (0.99× = midpoint between 0.98× Phase I and 1.00× baseline)
- **Fails when (FM1):** LUNA/FTX causation bypass — RV ratio > 2.5× → skip correlation regime; fire `event_spike` direct (A1 existing)
- **Fails when (FM2):** Panic-bottom conjunction at fear_driven exit → A2 buy-trigger existing
- **Fails when (FM3):** ρ_t boundary oscillation 0.38–0.42 → hysteresis ±0.02 (A3 existing)
- **Fails when (FM4):** `event_spike` frequency ~1/year (not ≥ 3/year as intermediate stated — cycle 120 correction retained)
- **Fails when (FM5 — new):** Phase I gate fires when ρ_t < 0.35 (sub-noise region); fix: Phase I requires ρ_t ≥ 0.35 lower bound
- **Fails when (FM6 — new):** < 3 of 5 assets available for PCA → cg_t = NaN; phase_state = 'BASE'; fallback DCC-only (drop Phase I/III modifiers, retain Phase II)
- **Best pairs:** BTC/USDT:USDT meta-signal; all YujiSwarmStrategy pairs receive modifier
- **Best timeframe:** cg_t and DCC on daily bars; @informative('1d'); modifier broadcast to 1h bars

### Evidence

- **Source:** research (9 anchors — 3 new primary; no own-data backtest; analytical only)
- **Certainty:** hypothesis (H_macro cycle 120 analytical; H4/H5 new; D2–D5 PENDING)
- **Data:**
  - H_macro (cycle 120): WR(equity_coupled) < WR(crypto_native) ≥ 5pp, p < 0.10 — IS target
  - H4 (new): Phase I WR Δ ≥ +2pp IS at n ≥ 20 Phase I episodes
  - H5 (new): Phase III relaxation WR Δ ≥ +1pp IS at n ≥ 20 Phase III episodes
  - OOS floor (McLean-Pontiff): 25–50% degradation → Phase I WR Δ ≥ +1pp OOS
- **Citations:**
  1. **Mukhia, Ansari & Nurujjaman (2026, arXiv:2604.19107)** [NEW PRIMARY] — RMT complexity gap; 3-phase shock pattern across G5 markets + 2025 US tariff event; Phase I onset 3–5 trading days before peak
  2. **Laloux, Cizeau, Bouchaud & Potters (1999, Phys Rev Lett 83:1467)** [NEW] — RMT cleaning of financial correlation matrices; leading eigenvalue = market mode; theoretical basis for cg_t
  3. **Plerou, Gopikrishnan, Rosenow, Amaral & Stanley (2002, PRE 65:066126)** [NEW] — RMT market correlations; bulk vs market-mode eigenvalue decomposition confirmed empirically
  4. Engle (2002, JBES 20:339) — DCC-GARCH specification
  5. Katsiampa (2017, Econ Letters 158) — BTC GARCH(1,1) α+β = 0.968
  6. Tse & Tsui (2002, J Econometrics 108) — DCC alternative specification
  7. Brechmann & Czado (2013, J Finan Econometrics) — Vine-Copula vs DCC calibration
  8. McLean & Pontiff (2016, JF 71:5) — IS/OOS anomaly degradation 25–50%
  9. Bailey, Borwein, López de Prado & Zhu (2014, JPM) — Probabilistic Sharpe Ratio

### Limitations

**FM1:** Causation bypass (LUNA/FTX RV ratio > 2.5× → skip; A1 existing)
**FM2:** Panic-bottom conjunction at fear_driven exit → A2 buy-trigger existing
**FM3:** Boundary hysteresis at ρ_t 0.38–0.42 (A3 existing)
**FM4:** `event_spike` ~1/year (not ≥ 3/year — cycle 120 correction)
**FM5 (new):** Phase I sub-threshold noise (ρ_t < 0.35) → no Phase I pre-suppress; requires ρ_t ≥ 0.35 lower bound
**FM6 (new):** cg_t data gap (< 3 assets) → NaN → BASE fallback; most likely failure: US10Y yield (FRED/yfinance dependency) or Gold (PAXG/GC=F source)

**Anti-prim escape hatches:**
- **A1** (existing): Phase II suppress WR Δ < 0pp → anti-prim
- **A2** (existing): Panic-bottom trigger invalidated
- **A3** (existing): Boundary hysteresis ineffective
- **AP_D (new):** Phase I early suppress WR Δ < 0pp at n ≥ 20 episodes → drop Phase I; revert DCC-threshold-only suppress (not full anti-prim)
- **AP_E (new):** Phase III relaxation WR Δ < 0pp at n ≥ 20 episodes → drop Phase III; maintain full suppress until ρ_t < 0.30

**Hypotheses:**
- H_macro (cycle 120): WR(equity_coupled) < WR(crypto_native) ≥ 5pp, p < 0.10
- H4 (new): cg_t Phase I gate WR Δ ≥ +2pp IS (n ≥ 20, Mann-Whitney p ≤ 0.10)
- H5 (new): Phase III partial relaxation WR Δ ≥ +1pp IS (n ≥ 20)

**N_eff table:**
| Phase | Typical frequency | N_eff (ρ̄_inter=0.20) | N_raw_minimum |
|-------|-------------------|----------------------|---------------|
| Phase I episodes | ~4–6/year | N / 1.40 | 28 |
| Phase II episodes | ~40–60 days/year | N / 1.40 | 22 |
| Phase III episodes | ~4–6/year | N / 1.40 | 28 |

Phase I/III at ~4–6/year → N_raw_minimum 28 requires ~5 years of data for definitive H4/H5 test. Interim: analytical validation via known episodes (COVID Phase I onset Feb 2020; SVB Phase I March 2023; 2025 tariff Phase I April 2025).

### Implementation

**Retained (cycle 120):**
- `arch` library: GARCH(1,1) → standardised residuals → DCC update → ρ_t column
- DCC parameters: α=0.03, β=0.95 (Engle 2002)
- Threshold ρ_t = 0.40 (DCC-adjusted, not raw Pearson)

**New cycle-1 addition — complexity gap computation:**
```python
# @informative('1d') block — append after DCC ρ_t computation
import numpy as np
from sklearn.decomposition import PCA

def compute_complexity_gap(df_daily, window=60):
    """
    Assets: BTC_ret, SPX_ret, DXY_ret, Gold_ret, US10Y_chg
    Sources: BTC via freqtrade OHLCV; SPX/DXY/Gold/10Y via yfinance
    Data gap guard: if < 3 assets available → return NaN
    """
    available = df_daily.dropna(axis=1, thresh=window)
    if available.shape[1] < 3:
        return np.nan
    pca = PCA()
    pca.fit(available.iloc[-window:])
    lambda1_norm = pca.explained_variance_ratio_[0]
    corr = available.iloc[-window:].corr().abs().values
    mask = ~np.eye(corr.shape[0], dtype=bool)
    rho_bar = corr[mask].mean()
    return float(lambda1_norm - rho_bar)

# Per-bar columns to add:
# cg_t: rolling complexity gap (60-day window)
# cg_slope: cg_t - cg_t.shift(1)  (positive = rising)
# phase_state: derived from cg_slope + dcc_rho_t
#   'I'    if cg_slope > 0 and 0.35 <= dcc_rho_t < 0.40 (for >= 2 consecutive bars)
#   'II'   if dcc_rho_t >= 0.40
#   'III'  if cg_slope < 0 and 0.30 <= dcc_rho_t < 0.40 (for >= 2 consecutive bars)
#   'BASE' otherwise (or NaN on cg_t)

# Modifier lookup (replaces binary suppress):
# macro_corr_modifier_17 = modifier_table[phase_state][sub_regime][prim_class]
```

Asset sources:
- BTC_ret: from freqtrade OHLCV (already available)
- SPX_ret, DXY_ret, Gold_ret, US10Y_chg: `yf.download(['^GSPC','DX-Y.NYB','GC=F','^TNX'], period='90d', interval='1d')` — called once per session; cached; no new API keys

Files: `user_data/strategies/meta_signals/axis17_macro_corr.py` — add `compute_complexity_gap()`, phase_state classifier, Phase I/III modifier rows. No new files needed; extend existing DCC handler.

**D2 immediate next step (unblocked, ~1 hour):**
`yf.download(['BTC-USD','^GSPC'], start='2020-01-01')` → plot ρ_t vs known episodes. **Add to D2:** plot cg_t alongside ρ_t; verify Phase I precedes Phase II by ≥ 1 daily bar in COVID (Feb 2020), SVB (March 2023), 2025 tariff (April 2025). If Phase I gap is < 1 bar in ≥ 2 of 3 episodes → FM5 structural; AP_D pre-triggered; drop Phase I before D3.

**D3–D5 (retained from cycle 120):**
- D3: label YujiRSIStrategy + YujiFVGStrategy backtest entries by DCC regime; binomial test H_macro. **Extend:** also label by phase_state; extract H4/H5 WR deltas.
- D4: CPCV+DSR grid
- D5: dry-run 30-day integration

### Conditions Log Entry
- **Works when (Phase I pre-suppress):** cg_t slope > 0 ≥ 2 daily bars; ρ_t ∈ 0.35–0.40; VIX ≥ 20; modifier 0.97×/0.98×
- **Works when (Phase II full):** ρ_t ≥ 0.40; sub-regime per table (0.92×–1.05×); causation bypass gate clear
- **Works when (Phase III recovery):** cg_t slope < 0 ≥ 2 bars; ρ_t 0.30–0.40 falling; modifier 0.99×
- **Fails when:** FM5 (ρ_t < 0.35 → no Phase I); FM6 (< 3 assets → NaN → BASE); FM1 causation bypass; FM3 oscillation; AP_D (Phase I WR Δ < 0pp); AP_E (Phase III WR Δ < 0pp)
- **Last validated:** never (RESEARCH revision — cycle 1, 2026-04-24; 5 advances over cycle 120; 3 new primary anchors Mukhia 2026 / Laloux 1999 / Plerou 2002; FM5/FM6 + AP_D/AP_E; H4/H5; Phase I/III modifiers; D2 PENDING)

---

**5 advances over cycle 120:**
1. RMT complexity gap (cg_t) computation — Phase I early-warning gate 3–5d before DCC threshold (Mukhia et al. 2026)
2. Phase III recovery relaxation (0.99× partial vs full suppress) — AP_D/AP_E escape hatches
3. 3 new academic anchors: Mukhia 2026 (PRIMARY), Laloux 1999, Plerou 2002
4. Extended 6-row modifier table (Phase I/III rows added; event_spike row clarified)
5. FM5/FM6 failure mode taxonomy + D2 extension for Phase I/III validation

**Files written:** `knowledge/freqtrade/prims/sophisticated/cross-asset-macro-correlation-regime.md` (revised) | `knowledge/conditions-log.md` (revision entry appended) | `knowledge/epistemic-index.md` (revised row only — no bank state change)

**Bank state:** unchanged (revision to existing sophisticated prim; no tier change). freqtrade 43 naive / 44 intermediate / 50 sophisticated. 40 regime axes (axis 17 retained).
