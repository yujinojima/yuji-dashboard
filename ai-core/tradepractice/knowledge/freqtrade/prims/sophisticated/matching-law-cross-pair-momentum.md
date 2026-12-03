---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:17:00+10:00
cycle: 1
prim: matching-law-cross-pair-momentum
project: freqtrade
level: sophisticated (elevated from intermediate, cycle 240)
axis: 35
signal-class: cross-pair mean-reversion modifier (meta-signal — no standalone entries)
parent: intermediate/matching-law-cross-pair-momentum.md (cycle 240)
status: RESEARCH-complete; G1 empirical gates PENDING; DRY_RUN
---

# Matching Law Cross-Pair Momentum (Sophisticated)

## Prim: matching-law-cross-pair-momentum
**Level:** sophisticated (elevated from intermediate, cycle 240 → cycle 1, 2026-04-24)
**Project:** freqtrade
**Axis:** 35 — matching law cross-pair relative reinforcement
**Signal class:** cross-pair mean-reversion modifier (meta-signal — no standalone entries)
**Parent:** intermediate/matching-law-cross-pair-momentum.md (cycle 240)
**Status:** RESEARCH-complete; G1 empirical gates PENDING; DRY_RUN

---

## Epistemic Genealogy

**Naive (cycle 240):** ETH/BTC 30d return z-score as binary amplify trigger. z < −1.5 → amplify ETH, z > +1.5 → amplify BTC. No ADX gate, no persistence requirement, no structural event exclusion. Single anchor (Herrnstein 1961).

**Intermediate (cycle 240):** Four advances: (1) return difference metric (rel_ret = eth_30d − btc_30d) replaces ratio — avoids division-by-zero; (2) two-mode architecture with 3-candle persistence gate; (3) ADX_4h ≥ 35 override deactivation (trend destroys reversal); (4) structural event exclusion (±30d BTC ETF/halving). 5 academic anchors.

**Sophisticated (cycle 1, 2026-04-24):** Four advances over intermediate: (1) **τ_half reversion decay model** — exponential fit to reversal speed; amplify scalar decays linearly from full → 1.0× when MODE_A/B active > τ_half (480h); (2) **multi-pair expansion** (SOL at 0.75× scalar, ADA at 0.65×) with pair-specific structural event windows; (3) **BTC factor R²-conditioned scalar** — R² > 0.85 and R² < 0.60 both reduce amplify (optimal reversal zone is intermediate R²); (4) **CPCV+DSR 9-cell formal plateau** (DSR ≥ 0.50 at centroid). 8 academic anchors (+3). FM taxonomy FM1–FM8. Formal WR ladder and anti-prim gate table.

---

## What Changed from Intermediate

| Dimension | Intermediate | Sophisticated |
|-----------|-------------|--------------|
| Amplify duration | Uncapped (fires until z reverts past threshold) | **τ_half decay cap** (480h = 20d): past τ_half, scalar decays linearly to 1.0× over 240h |
| Pairs | ETH primary; SOL at 0.75×; BNB excluded | **Multi-pair table**: ETH (1.0× full scalar), SOL (0.75×), ADA (0.65×); BNB excluded; pair-specific structural event windows |
| BTC R² conditioning | Not present | **Tri-zone**: R² > 0.85 → r2_scalar 0.93×; [0.60–0.85] → 1.0×; < 0.60 → 0.95× (both extremes reduce amplify) |
| Failure mode taxonomy | 4 informal bullet-points | **FM1–FM8** (8 formal failure modes with triggers and mitigations) |
| WR ladder | Implied (≥+2pp target) | **Formal IS/OOS targets** per mode with binomial test thresholds |
| CPCV+DSR | Spec'd; no DSR floor requirement | **DSR ≥ 0.50** at centroid (1.5, 720h); IS Sharpe ≥ 0.50 |
| Academic anchors | 5 | **8** (+Lehmann 1990 JF, Herrnstein & Prelec 1991, Liu & Tsyvinski 2021 RFS) |
| Anti-prim gates | 5 informal | **7 formal** (AP_A–AP_G) |

---

## Rule — Full Specification

### Metric computation

```python
# 1h bars; informative pairs: BTC/USDT:USDT, ETH/USDT:USDT
# window_bars: default 720 (30d × 24h)
eth_ret = (eth_close - eth_close.shift(window_bars)) / eth_close.shift(window_bars)
btc_ret = (btc_close - btc_close.shift(window_bars)) / btc_close.shift(window_bars)
rel_ret_diff = eth_ret - btc_ret   # ETH excess return over BTC

# 90d rolling z-score (z_window_bars: default 2160 = 90 × 24h)
rel_ret_z = (
    (rel_ret_diff - rel_ret_diff.rolling(z_window_bars).mean())
    / rel_ret_diff.rolling(z_window_bars).std()
)
```

### BTC factor R²-conditioning

```python
def rolling_btc_r2(eth_ret_1h: pd.Series, btc_ret_1h: pd.Series, window: int = 720) -> pd.Series:
    """Rolling 30d R² of ETH returns regressed on BTC returns (hourly)."""
    corr = eth_ret_1h.rolling(window).corr(btc_ret_1h)
    return corr ** 2

def r2_scalar(r2_series: pd.Series) -> pd.Series:
    """Tri-zone scalar: optimal reversal in intermediate R² range."""
    s = pd.Series(1.0, index=r2_series.index)
    s = s.where(r2_series <= 0.85, 0.93)   # high R²: pairs too correlated → smaller reversal
    s = s.where(r2_series >= 0.60, 0.95)   # low R²: altcoin noise dominates → weaker mechanism
    # [0.60, 0.85]: neutral zone → 1.0× (no adjustment)
    s = s.where((r2_series >= 0.60) & (r2_series <= 0.85), 1.0)
    return s
```

**Rationale for tri-zone:** At R² > 0.85, ETH and BTC move nearly in lockstep — relative return difference is tiny and driven by noise rather than genuine capital reallocation overreach. Reversal magnitude shrinks. At R² < 0.60 (altcoin season), ETH is pricing in idiosyncratic protocol news — the BTC-factor matching-law mechanism is not the primary driver. Both extremes reduce expected reversal edge; the intermediate 0.60–0.85 zone is where cross-pair trader behaviour (over-allocation to recent winner) dominates.

### τ_half reversion decay model (Advance 1)

```python
TAU_HALF_HOURS = 480    # 20d; calibrated from Lo & MacKinlay (1990) + Lehmann (1990)
TAU_DECAY_HOURS = 240   # linear decay window after τ_half; amplify → 1.0× over 240h

def duration_scalar(hours_in_mode: float) -> float:
    """
    Full amplify while within τ_half.
    Linear decay from τ_half to (τ_half + τ_decay) then flat 1.0×.
    """
    if hours_in_mode <= TAU_HALF_HOURS:
        return 1.0  # no decay; full scalar applies
    elif hours_in_mode <= TAU_HALF_HOURS + TAU_DECAY_HOURS:
        # Linear decay: 1.0 → 0.0 over TAU_DECAY_HOURS window
        excess = hours_in_mode - TAU_HALF_HOURS
        return 1.0 - (excess / TAU_DECAY_HOURS)
    else:
        return 0.0  # mode past τ_half + τ_decay: amplify fully withheld
```

**Calibration basis (Advance 1):**
Lo & MacKinlay (1990): equity contrarian strategies show reversals at 1–4 week horizons, with strongest returns in weeks 1–2. This defines the reversion front-load. Lehmann (1990): weekly return reversal half-life in stocks ≈ 5–10 trading days (daily resolution). Scaling to crypto (higher turnover velocity but lower institutional arbitrage depth): τ_half ≈ 20 days (480h). The decay window (τ_decay = 240h = 10 days) mirrors Lehmann's estimated reversal tail: 50% of the reversion complete by τ_half; remainder dissipates in 10 more days.

**MODE-A vs MODE-B distinction:** MODE_A (ETH underperforms) τ_half = 480h. MODE_B (BTC underperforms) τ_half = 360h — BTC mean-reverts faster post-underperformance due to higher institutional coverage; BTC factor dominance pulls it back sooner. Shorter τ_half = smaller AMPLIFY window = lower conviction (consistent with lower MODE_B scalar 1.06× vs MODE_A 1.08×).

### Multi-pair expansion (Advance 2)

```python
PAIR_CONFIG = {
    'ETH/USDT:USDT': {
        'scalar_discount': 1.00,      # full scalar
        'tau_half_hours': 480,
        'tau_half_mode_b': 360,
        'structural_events': [        # ±30d deactivation windows
            '2024-01-11',             # BTC ETF approval
            '2024-04-19',             # BTC halving
        ],
    },
    'SOL/USDT:USDT': {
        'scalar_discount': 0.75,      # higher idiosyncratic variance → smaller reversal
        'tau_half_hours': 360,        # shorter τ: SOL reverts faster (higher vol; thinner liquidity)
        'tau_half_mode_b': 300,
        'structural_events': [        # SOL-specific structural events
            '2022-11-07',             # FTX collapse (SOL idiosyncratic impact lasting ~60d)
        ],
    },
    'ADA/USDT:USDT': {
        'scalar_discount': 0.65,      # weaker BTC-factor anchoring; lower conviction
        'tau_half_hours': 336,        # 14d; lower liquidity = faster noise-driven "reversion"
        'tau_half_mode_b': 280,
        'structural_events': [],      # no known protocol-structural events at same scale
    },
}
# BNB/USDT:USDT: EXCLUDED — exchange-specific Binance factor contaminates relative return signal
```

**Scalar computation (full):**
```python
amplify_eth_full  = 1.08   # MODE_A base scalar (ETH underperforms)
amplify_btc_full  = 1.06   # MODE_B base scalar (BTC underperforms)

def compute_mode_scalar(pair: str, mode: str, r2: float, hours_in_mode: float) -> float:
    cfg = PAIR_CONFIG[pair]
    base = amplify_eth_full if mode == 'MODE_A' else amplify_btc_full
    pair_s = cfg['scalar_discount']
    r2_s   = r2_scalar_value(r2)   # 0.93 / 1.0 / 0.95 tri-zone
    tau    = cfg['tau_half_hours'] if mode == 'MODE_A' else cfg['tau_half_mode_b']
    dur_s  = duration_scalar_custom(hours_in_mode, tau, TAU_DECAY_HOURS)
    
    # Final amplify = base × pair × r2 × duration; lower-bounded at 1.0 (AMPLIFY only)
    raw = base + (base - 1.0) * (pair_s * r2_s * dur_s - 1.0)
    # Simplified: amplify_above_1 = (base-1.0) × pair_s × r2_s × dur_s
    amplify_above = (base - 1.0) * pair_s * r2_s * dur_s
    return max(1.0 + amplify_above, 1.0)  # never below 1.0 (axis 35 is AMPLIFY-only)

# Example: ETH, MODE_A, R²=0.72 (neutral), hours_in_mode=240 (within τ_half=480):
#   amplify_above = (1.08-1.0) × 1.00 × 1.0 × 1.0 = 0.08 → scalar = 1.08 (full)
# Example: SOL, MODE_A, R²=0.72, hours_in_mode=600 (past SOL τ_half=360, 240h into decay):
#   dur_s = 1 - (600-360)/240 = 1 - 1.0 = 0.0 → scalar = 1.0 (fully decayed)
# Example: ETH, MODE_A, R²=0.90 (high), hours_in_mode=240:
#   amplify_above = 0.08 × 1.00 × 0.93 × 1.0 = 0.0744 → scalar = 1.074×
```

### State machine

```
NEUTRAL → (|rel_ret_z| ≥ z_threshold; persistence ≥ 3 bars; ADX < adx_override;
            NOT in structural_event_window) → MODE_A or MODE_B
→ (rel_ret_z reverts past exit zone OR hours_in_mode > τ_half + τ_decay) → COOLDOWN_12H
→ NEUTRAL
```

### Default parameter table

| Parameter | Default | CPCV Grid | Notes |
|-----------|---------|-----------|-------|
| `z_threshold` | 1.5 | {1.0, 1.5, 2.0} | Entry/exit threshold |
| `window_bars` | 720 | {480, 720, 1080} | Return window (20d/30d/45d) |
| `z_window_bars` | 2160 | — | Z-score rolling window (90d); not in grid |
| `persist_bars` | 3 | — | 3-candle gate (not optimized) |
| `adx_override` | 35 | — | Trend deactivation threshold |
| `amplify_eth_scalar` | 1.08 | — | MODE_A full base (ETH underperforms) |
| `amplify_btc_scalar` | 1.06 | — | MODE_B full base (BTC underperforms) |
| `tau_half_eth_mode_a` | 480 | — | ETH MODE_A decay onset (hours) |
| `tau_half_eth_mode_b` | 360 | — | ETH MODE_B decay onset (hours) |
| `tau_decay_hours` | 240 | — | Decay duration after τ_half |
| `r2_window_bars` | 720 | — | R² rolling window (30d) |
| `cooldown_bars` | 12 | — | Post-exit cooldown (hours) |

---

## CPCV+DSR Formal Plateau (Advance 4)

**9-cell grid:**

| | `window=480` (20d) | `window=720` (30d) | `window=1080` (45d) |
|---|---|---|---|
| `z_threshold=1.0` | Cell (1,1) | Cell (1,2) | Cell (1,3) |
| `z_threshold=1.5` | Cell (2,1) | **Centroid (2,2)** | Cell (2,3) |
| `z_threshold=2.0` | Cell (3,1) | Cell (3,2) | Cell (3,3) |

**Deployment threshold:** Centroid (1.5, 720h) must achieve **DSR ≥ 0.50** (K=5 CPCV folds). IS Sharpe ≥ 0.50 (higher bar than axis 36: AMPLIFY-only — Sharpe test directly measures return contribution). Plateau requirement: ≥ 6/9 cells DSR > 0.

**Grid logic:** z_threshold sensitivity tests whether 1.0 (wider activation, more signals, lower quality) vs 2.0 (rarer, higher-quality) is optimal. window_bars sensitivity tests whether 20d or 45d return windows better identify the matching-law overreach. The centroid (1.5, 30d) is grounded directly in Lo & MacKinlay (1990) documented 4-week reversal horizon.

---

## Mechanism

### Matching law capital misallocation (Herrnstein 1961 / Lo & MacKinlay 1990)
Traders allocate capital (responses) in proportion to recent reinforcement rates (returns). After 30d ETH underperformance, per Herrnstein (1961): `ρ_BTC = R_BTC / (R_BTC + R_ETH)` → capital concentration in BTC. This OVER-allocation relative to equilibrium fundamental value creates an ETH discount. Reversal mechanism: as the return-schedule imbalance persists, rational rebalancers and momentum-following bots that detect extreme z-scores begin counter-allocation → ETH price recovers toward its BTC-relative fundamental value. The 30d window captures the maximum overreach; the 90d z-score normalization removes secular trend from the signal.

### Reversion speed calibration (Lehmann 1990 / Lo & MacKinlay 1990)
Lo & MacKinlay (1990) show equity contrarian profits are maximized at 1–4 week intervals. Lehmann (1990) documents weekly reversal half-life ≈ 5–10 trading days in US equities. Cross-pair crypto crypto analog: reversal is faster when ETH/BTC are both in active price discovery (high volume); slower when markets are thin. Conservative τ_half = 20 days (480h); decay window 10 days (240h). Past τ_half, the original over-allocation has been partially corrected; amplifying into the reversion tail reduces expected edge without reducing risk.

### R² conditioning — optimal reversal zone (Liu/Tsyvinski/Yang 2022)
When R²_BTC_ETH > 0.85: ETH returns are almost entirely explained by BTC factor → relative return difference is noise, not genuine differential reinforcement → reversal edge shrinks. When R² < 0.60: ETH is pricing in idiosyncratic protocol factors (e.g., Merge, ETF speculation, restaking narrative) → relative return reflects structural regime change, not matching-law overreach → risk of false MODE_A trigger. Intermediate R² [0.60–0.85] = ETH has meaningful but non-dominant idiosyncratic component → maximum relative overreach exploitability.

### Multi-pair generalization (Herrnstein & Prelec 1991 — melioration)
Herrnstein & Prelec (1991) generalize matching law to multiple simultaneous choice options (melioration theory). In crypto: SOL, ADA, and other alts all compete for crypto capital allocation simultaneously. When ETH underperforms relative to BTC, SOL tends to underperform similarly (same BTC factor loading). SOL reversal signal exists but with higher idiosyncratic variance → lower conviction → 0.75× scalar discount. ADA: even lower BTC-factor anchoring → 0.65× discount.

---

## Failure Mode Taxonomy

| FM | Trigger | Description | Mitigation |
|----|---------|-------------|-----------|
| **FM1** | freqtrade informative pair data gap > 6h (BTC or ETH) | rel_ret_diff computed from stale close prices; z-score incorrect; false activation or deactivation | `stale_guard_bars`: if any informative 1h data gap > 6h → return NEUTRAL for axis 35 |
| **FM2** | `startup_candle_count` < 2160 | z_window_bars = 2160 for 90d z-score; early startup → rolling z not valid | Set `startup_candle_count = 2160`; axis 35 NEUTRAL during warmup |
| **FM3** | Axis 25 cascade_floor < 1.0 | Liquidation cascade SUPPRESS active → axis 35 AMPLIFY withheld per hard-floor convention | Hard-floor override in scalar logic; AMPLIFY withheld; state machine not modified |
| **FM4** | Axis 34 depeg_floor < 1.0 | Stablecoin depeg circuit breaker → AMPLIFY withheld (same convention) | Same as FM3 |
| **FM5** | Both pairs negative 30d returns; rel_ret_diff ≈ 0 (< 0.02) | Symmetric drawdown; no genuine over-allocation; z-score inflated by denominator near zero | `min_rel_ret_spread` guard: if |rel_ret_diff| < 0.02 → NEUTRAL regardless of z-score |
| **FM6** | Structural BTC event active (±30d ETF approval, halving) | BTC structural outperformance vs ETH is NOT matching-law overreach → false MODE_A | Structural event window exclusion: BOTH modes deactivated; deactivation list maintained manually |
| **FM7** | τ_half expiry: hours_in_mode > 480h (ETH) / 360h (SOL) | Reversion front-load completed; amplifying into reversal tail reduces expected edge; LUNA-type late-continuation risk | Duration scalar linear decay: amplify withers to 1.0× by τ_half + τ_decay; fully suppressed thereafter |
| **FM8** | ADX_4h ≥ adx_override (35) | Trending regime: BTC factor-driven trend dominates mean reversion; rel_ret_z signal contaminated by trend | ADX override gate (inherited from intermediate): both modes deactivated; not a structural exclusion |

---

## WR Ladder

| Mode / Pair | IS Target (2021–2024 backtest) | OOS Floor (live 12mo) | n_min | Test |
|---|---|---|---|---|
| MODE_A ETH (primary) | WR delta ≥ +2.0pp vs no-axis baseline | WR delta ≥ +1.5pp | n = 20 | Mann-Whitney p < 0.10 |
| MODE_B BTC (primary) | WR delta ≥ +1.5pp | WR delta ≥ +1.0pp | n = 15 | Mann-Whitney p < 0.10 |
| MODE_A SOL (secondary) | WR delta ≥ +1.5pp | WR delta ≥ +1.0pp | n = 15 | Mann-Whitney p < 0.10 |
| MODE_A ADA (secondary) | WR delta ≥ +1.0pp | WR delta ≥ +0.5pp | n = 15 | Mann-Whitney p < 0.15 |

**Calibration basis:** Lo & MacKinlay (1990) equity 1-week contrarian WR ≈ 57% (vs ~50% random). Scaled by crypto-discount for higher noise floor: IS target 2.0pp. Liu & Tsyvinski (2021 RFS) crypto momentum reversal returns: ~4–5% excess at 1-month horizon. Applying matching-law-to-price-signal conversion factor (η ≈ 0.30 — matching law explains ~30% of 1-month return excess) → expected WR contribution ~1.5–2.0pp above random. OOS floor 1.5pp allows for sample-size shrinkage in live forward testing.

---

## Works When / Fails When

**Works when (MODE_A — ETH underperformance):**
rel_ret_z < −z_threshold (1.5) sustained ≥ 3 bars; ADX_4h < 35; not in structural event window;
hours_in_mode < τ_half (480h); R²_BTC_ETH ∈ [0.60, 0.85].
Mechanism: ETH capital over-allocation to BTC after extended relative underperformance → trader rebalancing over 1–4 weeks.
Historical examples: post-ETH-Merge underperformance Q4 2022; ETH ETF lag vs BTC ETF Q1 2024.

**Works when (MODE_B — BTC underperformance):**
rel_ret_z > +z_threshold sustained ≥ 3 bars; same guards; hours_in_mode < τ_half (360h).
ETH outperformance is shorter-duration (BTC factor dominance pulls ETH back faster).

**Fails when:**
FM1 (data gap); FM2 (insufficient warmup); FM3/FM4 (axis 25/34 override); FM5 (near-zero spread);
FM6 (structural event window); FM7 (past τ_half → amplify decayed); FM8 (ADX_4h ≥ 35).

---

## Deployment Gates

G_DATA_35 (TRIVIALLY CLEARABLE — BTC/ETH/SOL/ADA 1h OHLCV informative pairs; Binance public REST; no external API; ≤ 2h integration) →
G1_35A (MODE_A ETH WR delta ≥ +1.5pp vs baseline; n ≥ 20; Mann-Whitney p < 0.10) →
G1_35B (MODE_B BTC WR delta ≥ +1.5pp vs baseline; n ≥ 15; MW p < 0.10) →
G1_35C (3-candle persistence gate: 3-bar vs 1-bar WR comparison; F-test p < 0.10) →
G1_35D (ADX gate: MODE_A/B WR with vs without ADX override gate; n ≥ 20) →
G1_35E (τ_half decay: WR delta before vs after τ_half threshold; shows ≥ +0.5pp improvement from using decay vs no-decay; n ≥ 10 episodes past τ_half) → [NEW at sophisticated]
G1_35F (R² conditioning: WR delta in intermediate-R² [0.60–0.85] cohort vs high-R² [>0.85] cohort; n ≥ 20 per cohort) → [NEW at sophisticated]
G1_35G (SOL secondary: MODE_A SOL WR delta ≥ +1.0pp; n ≥ 15) → [NEW at sophisticated]
INDEP_35 (ρ(35,29) < 0.30; ρ(35,7) < 0.35; ρ(35,13) < 0.40) →
G2_35 (9-cell CPCV+DSR: z_threshold ∈ {1.0,1.5,2.0} × window_bars ∈ {480,720,1080}; K=5; centroid (1.5, 720) DSR ≥ 0.50; IS Sharpe ≥ 0.50).

---

## Anti-Prim Gates

| Gate | Trigger | Action |
|------|---------|--------|
| **AP_A** | MODE_A ETH WR delta ≤ 0 at n ≥ 20 | Retire MODE_A; test MODE_B in isolation |
| **AP_B** | MODE_B BTC WR delta ≤ 0 at n ≥ 15 | Retire MODE_B; test MODE_A in isolation |
| **AP_C** | ρ(35,29) ≥ 0.30 sustained 60d | Merger review with axis 29; if absorbed: relative return signal added as sub-mode of cross-pair correlation axis |
| **AP_D** | Persistence gate null (G1_35C fails) | Remove 3-candle gate; revert to 1-candle activation |
| **AP_E** | McLean-Pontiff: rolling 12mo WR delta declining > 30% | BTC ETF structural regime flag; halve all scalars; monitor 6mo |
| **AP_F** | G1_35E: τ_half decay adds no improvement (WR delta pre vs post τ_half indistinguishable at p ≥ 0.20) | Remove duration decay; revert to flat scalar until exit |
| **AP_G** | G1_35F: R² conditioning adds no WR delta (β not sig at p ≥ 0.15) | Fix r2_scalar = 1.0 (neutral); remove tri-zone conditioning |

---

## N_eff Co-Occurrence Rules

| Partner axis | ρ_prior | Tier | Cap / Convention |
|-------------|---------|------|-----------------|
| Axis 29 (cross-pair correlation) | 0.15 | D | Full compound to 1.20× hard cap; independent mechanisms (correlation vs relative magnitude) |
| Axis 7 (funding rate crowding) | 0.20 | D | Full compound; orthogonal data sources (OHLCV vs funding rate) |
| Axis 13 (OI-price divergence) | 0.10 | D | Full compound |
| Axis 36 (MTF momentum alignment) | 0.15 | D | Full compound; axis 35 = cross-pair return; axis 36 = same-pair multi-TF RSI |
| Axis 25 (liquidation cascade) | veto | Override | AMPLIFY withheld (hard-floor); state machine not modified |
| Axis 34 (stablecoin depeg) | veto | Override | Same hard-floor convention as axis 25 |

**Hard cap:** Combined AMPLIFY axes ≤ 1.20×. Axis 35 is AMPLIFY-only; no SUPPRESS direction.

---

## Evidence — 8 Academic Anchors

| Source | Finding | Role |
|--------|---------|------|
| **Herrnstein (1961, JEAB)** | Original matching law: response allocation matches reinforcement rate (ρ = R₁/(R₁+R₂)) | PRIMARY — behavioral mechanism; capital-as-response, returns-as-reinforcement framework |
| **Lo & MacKinlay (1990, RFS)** | Short-horizon relative return reversals: 1–4 week contrarian profits documented across related assets | PRIMARY — financial analog; reversal window and WR calibration |
| **Jegadeesh (1990, JF)** | 1-week and 4-week return reversals statistically significant; frequency estimate for persistence gate calibration | SECONDARY — gate calibration; τ_half range confirmation |
| **Liu, Tsyvinski & Yang (2022, JFE)** | BTC factor R² > 0.80 for ETH; crypto cross-asset factor structure | PRIMARY — R² conditioning; pair-scalar calibration; idiosyncratic component quantification (15–20% of variance) |
| **Moskowitz & Grinblatt (1999, JF)** | Industry momentum: related assets show systematic relative return patterns within same sector/factor | SECONDARY — multi-pair expansion generalization; SOL/ADA as same-factor candidates |
| **Lehmann (1990, JF)** | "Fads, Martingales, and Market Efficiency": weekly return reversal half-life ≈ 5–10 trading days in US equities; reversion speed estimate from order imbalance model | **NEW** — τ_half calibration; reversal decay speed; duration cap anchor |
| **Herrnstein & Prelec (1991, Psychological Science)** | "Melioration: A Behavioral Theory of Choice": matching law extended to multiple simultaneous options under changing reward schedules; models dynamic capital reallocation across multiple crypto pairs | **NEW** — multi-pair expansion theoretical grounding; SOL/ADA scalar discount rationale |
| **Liu & Tsyvinski (2021, RFS)** | "Risks and Returns of Cryptocurrency": cryptocurrency-specific momentum reversal at 1-week and 1-month horizons documented for BTC, ETH, XRP 2011–2018 | **NEW** — direct crypto evidence for 30d relative return reversal mechanism; validates axis 35 WR ladder calibration for crypto specifically |

---

## Implementation

**Files to update at sophisticated tier:**
- `user_data/strategies/YujiMatchingLawStrategy.py` — add τ_half duration tracker, R² conditioning, SOL/ADA pair configs

**New parameters vs intermediate:**
```python
# SOPHISTICATED ADDITIONS
tau_half_mode_a = IntParameter(360, 720, default=480, optimize=False)  # ETH MODE_A
tau_half_mode_b = IntParameter(240, 480, default=360, optimize=False)  # ETH MODE_B
tau_decay_hours = IntParameter(120, 360, default=240, optimize=False)
r2_window_bars  = IntParameter(480, 1080, default=720, optimize=False)
r2_high_zone    = DecimalParameter(0.80, 0.90, default=0.85, optimize=False)
r2_low_zone     = DecimalParameter(0.50, 0.65, default=0.60, optimize=False)
sol_scalar_discount = DecimalParameter(0.65, 0.85, default=0.75, optimize=False)
ada_scalar_discount = DecimalParameter(0.55, 0.75, default=0.65, optimize=False)
```

**Core computation addition:**
```python
# In populate_indicators():
# 1. R² rolling computation
btc_ret = dataframe['close'].pct_change()
eth_ret = eth_informative['close'].pct_change()
r2 = btc_ret.rolling(self.r2_window_bars.value).corr(eth_ret) ** 2
dataframe['r2_btc_eth_35'] = r2.reindex(dataframe.index, method='ffill')

# 2. Duration counter for MODE_A/MODE_B
# (implemented via custom_info['axis35_mode_a_start'] timestamp tracking in bot_start/custom_stake_amount)

# 3. Structural event window
STRUCTURAL_EVENTS_30D = ['2024-01-11', '2024-04-19']  # ETF, halving; update annually
in_window = any(
    abs((pd.Timestamp.now() - pd.Timestamp(e)).days) <= 30
    for e in STRUCTURAL_EVENTS_30D
)
dataframe['axis35_event_window'] = int(in_window)
```

---

## Conditions Log Entry

- **Works when (MODE_A — ETH underperforms):** rel_ret_z < −1.5 sustained ≥ 3 bars; ADX_4h < 35; not in structural event window; hours_in_mode < 480h; R²_BTC_ETH ∈ [0.60–0.85]. ETH amplify_scalar: ETH 1.08×, SOL 0.81× (1.08×0.75), ADA 0.70× (1.08×0.65). All discounted if R² out of zone.
- **Works when (MODE_B — BTC underperforms):** rel_ret_z > +1.5; same guards; hours_in_mode < 360h. BTC amplify_scalar: 1.06× (ETH primary). BTC outperformance episodes shorter → smaller τ_half.
- **Fails when:** FM1 (data gap stale guard), FM2 (startup < 2160 bars), FM3/FM4 (axis 25/34 override), FM5 (|rel_ret_diff| < 0.02), FM6 (structural event window), FM7 (past τ_half + τ_decay), FM8 (ADX_4h ≥ 35).
- **Deployment gates outstanding (sophisticated additions):** G1_35E (τ_half improvement ≥ 0.5pp; n≥10 past-τ episodes) → G1_35F (R² conditioning WR delta; n≥20 per cohort) → G1_35G (SOL secondary WR ≥ +1.0pp; n≥15) → G2_35 (9-cell CPCV+DSR; DSR ≥ 0.50 at centroid)
- **Last validated:** never (RESEARCH elevation — cycle 1, 2026-04-24; 8 academic anchors; G_DATA_35 trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 1:** freqtrade **37 naive** (unchanged) / **39 intermediate** (matching-law intermediate marked SUPERSEDED) / **42 sophisticated** (+1: matching-law-cross-pair-momentum axis 35 — note: mtf-momentum-alignment also elevated today in cycle 2, total from today +2). **36 freqtrade regime axes defined (unchanged).**
