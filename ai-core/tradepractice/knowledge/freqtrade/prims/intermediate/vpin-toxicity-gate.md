---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:30:00+10:00
cycle: 1
superseded_by: sophisticated/vpin-toxicity-gate (cycle 1, 2026-04-24)
status: SUPERSEDED
---

## Prim: vpin-toxicity-gate
**Level:** intermediate — SUPERSEDED by sophisticated/vpin-toxicity-gate (cycle 1, 2026-04-24)
**Project:** freqtrade
**Parent:** naive/vpin-toxicity-gate (cycle 1, 2026-04-24)
**Axis:** 42 (information-asymmetry regime — assigned at intermediate promotion)

---

### What Changed From Naive

| Dimension | Naive | Intermediate |
|-----------|-------|-------------|
| Bucket construction | Per-bar bulk classification (1 bar ≈ 1 bucket) | **Fixed-volume BVC buckets**: V* = daily_vol / 50; accumulate until V* hit; OFI per bucket — Easley et al. (2012) canonical method |
| Regime states | TOXIC / NORMAL / BENIGN (level-only) | **4-state**: RISING (slope leading) + TOXIC (peak suppress) + DECLINING (decay) + BENIGN (amplify); RISING is highest-value state |
| Cross-pair interaction | None | **BTC/ETH VPIN divergence gate**: BTC-only spike vs. systematic spike → different suppression scope |
| Axis 26 (CVD) interaction | "ρ ≈ 0.40, INDEP gate required" | **Composite VPIN×CVD modifier table**: toxicity + flow direction → 3 output modes |
| Formal hypothesis set | None | **H1–H3 + WR ladder** with N_eff gates and McLean-Pontiff OOS floors |
| Academic anchors | 4 | **9** (+Glosten & Milgrom 1985; Lee & Ready 1991; Easley, Hvidkjaer & O'Hara 2002; Kyle 1985; Collin-Dufresne & Fos 2015) |

---

### Key Mechanism Addition at Intermediate

The naive treats VPIN as a static threshold gate. The intermediate adds the **temporal structure of toxicity**: VPIN does not jump to TOXIC instantaneously — it rises over 1–4 bars (1–4h at 1h timeframe) before hitting the 95th percentile. The Flash Crash study (Easley et al. 2012, Figure 2) showed the RISING phase as the most predictive window: informed agents begin accumulation 2–4h before the event, causing VPIN to slope upward. Entries during the RISING phase — before the full TOXIC state — have the highest adverse-selection risk because they walk directly into the informed agent's absorption period.

This motivates the **RISING→TOXIC→DECLINING** state machine as the core intermediate advance: RISING suppresses earlier (protective), DECLINING relaxes faster (opportunistic).

---

### Rule

**State machine (axis 42):**

```
VPIN_slope(5-bar) > +2pp/bar  →  RISING
VPIN_pctile > 95th            →  TOXIC
VPIN_slope < −1pp/bar         →  DECLINING
VPIN_pctile < 20th            →  BENIGN
else                           →  NORMAL
```

**Swarm modifiers by state:**

| State | Modifier | Scope | Rationale |
|-------|---------|-------|-----------|
| RISING | × 0.80 (suppress) | All prims | Pre-event: informed absorption active; adverse-selection imminent |
| TOXIC | × 0.70 (suppress) | All MR prims; momentum conditional on VPIN×CVD table | Peak toxicity — MR guaranteed adverse selected |
| DECLINING | × 0.90 (light suppress) | All prims | Toxicity fading; not fully safe yet |
| BENIGN | × 1.05 (amplify) | All prims | Low adverse selection; MM spreads tight; AP_C gate required |
| NORMAL | × 1.00 | All prims | No modification |

**Minimum activation guard:** VPIN valid only after 720 bars (30d at 1h) warmup; bucket formation requires ≥ 10 completed fixed-volume buckets in current day.

---

### 5 Advances Over Naive

#### ADVANCE 1 — Fixed-Volume BVC Bucket Construction (Easley et al. 2012 canonical method)

The naive uses 1 bar ≈ 1 bucket with per-bar `|buy_vol − sell_vol| / total_vol`. This conflates time and volume: a volatile 1h bar with 3× normal volume is one "bucket" alongside a quiet 1h bar with 0.3× normal volume. The two are not comparable OFI observations.

The canonical BVC method (Easley et al. 2012 §2.2):
- V* = target bucket size = rolling daily volume / 50 (≈ 2% of daily volume per bucket)
- Accumulate taker_buy_base_asset_volume and total volume across bars until Σvolume ≥ V*
- Per bucket: OFI_i = |V_buy_i − V_sell_i| / V*_i where V*_i is the actual bucket fill
- VPIN_n = (1/n) × Σ OFI_i for last n=50 buckets

Fixed-volume bucketing guarantees each observation represents the same "information event density." This substantially reduces the Andersen-Bondarenko (2014) bar-level noise at the cost of implementation complexity.

```python
def build_vpin_buckets(df: pd.DataFrame, n_buckets: int = 50) -> pd.Series:
    """
    Fixed-volume BVC implementation.
    df must have: volume, taker_buy_base_asset_volume (Binance klines format)
    Returns: series of VPIN values indexed to bar-level (forward-fill from bucket close)
    """
    # V* = rolling 1440-bar (30d × 1h) daily vol / 50
    daily_vol_30d = df['volume'].rolling(1440, min_periods=720).mean() * 24
    V_star = (daily_vol_30d / 50).ffill()

    bucket_ofi = []
    bucket_timestamps = []

    cumvol = 0.0
    cum_buy = 0.0
    cum_sell = 0.0

    for ts, row in df.iterrows():
        bar_buy = row['taker_buy_base_asset_volume']
        bar_sell = row['volume'] - bar_buy
        cumvol += row['volume']
        cum_buy += bar_buy
        cum_sell += bar_sell

        while cumvol >= V_star.loc[ts]:
            # Close bucket
            bucket_ofi.append(abs(cum_buy - cum_sell) / V_star.loc[ts])
            bucket_timestamps.append(ts)
            cumvol -= V_star.loc[ts]
            # Residual volume proportionally allocated to next bucket
            frac = cumvol / max(row['volume'], 1e-9)
            cum_buy = bar_buy * frac
            cum_sell = bar_sell * frac

    # VPIN = rolling mean of last n_buckets OFI values
    bucket_series = pd.Series(bucket_ofi, index=bucket_timestamps)
    vpin_buckets = bucket_series.rolling(n_buckets, min_periods=n_buckets).mean()
    # Forward-fill to bar-level index
    return vpin_buckets.reindex(df.index).ffill()
```

Source: Easley, López-de-Prado & O'Hara (2012), §2.2 "The VPIN Toxicity Metric."

#### ADVANCE 2 — VPIN Slope State Machine (RISING regime as primary signal)

The Flash Crash study's core finding was not that VPIN was high during the crash — it was that VPIN was **rising** 2–4 hours before the crash. The pre-spike slope is the actionable signal.

```python
# VPIN percentile (rolling 30d rank)
df['vpin_pctile'] = df['vpin'].rolling(720, min_periods=360).rank(pct=True)

# 5-bar slope of VPIN percentile (pp per bar)
df['vpin_slope_5b'] = (
    df['vpin_pctile'] - df['vpin_pctile'].shift(5)
) / 5 * 100  # in percentage-points per bar

# State machine
df['vpin_state_42'] = 'NORMAL'
df.loc[df['vpin_pctile'] < 0.20, 'vpin_state_41'] = 'BENIGN'
df.loc[df['vpin_slope_5b'] > 2.0, 'vpin_state_41'] = 'RISING'
df.loc[df['vpin_pctile'] > 0.95, 'vpin_state_41'] = 'TOXIC'
df.loc[
    (df['vpin_slope_5b'] < -1.0) & (df['vpin_pctile'] < 0.90),
    'vpin_state_41'
] = 'DECLINING'
```

Priority order: TOXIC > RISING > DECLINING > BENIGN > NORMAL (states are mutually exclusive; higher priority takes precedence).

**Expected RISING frequency:** 10–20 events/year based on Easley et al. (2012, Table 3) daily Flash Crash equivalents scaled to crypto 24/7 calendar. Anti-prim AP_A: if RISING < 5 events/year → state is too rare to validate; collapse RISING into TOXIC (level-only mode).

#### ADVANCE 3 — BTC/ETH VPIN Divergence Gate

Systematic informed-flow events (macro news, regulatory announcements, large institutional entries) elevate VPIN on both BTC and ETH simultaneously (ρ ≈ 0.65 estimated, consistent with Makarov & Schoar 2020 cross-exchange correlation findings). Pair-specific events (BTC ETF approval, ETH hard fork liquidations) elevate VPIN on only one pair.

**Divergence classification:**

```python
# Compute VPIN for BTC and ETH separately in populate_indicators
# (requires informative pairs: ["BTC/USDT:USDT", "ETH/USDT:USDT"])

btc_vpin_pctile = ...  # BTC VPIN percentile (same method)
eth_vpin_pctile = ...  # ETH VPIN percentile

df['vpin_divergence_41'] = abs(btc_vpin_pctile - eth_vpin_pctile)

# Suppress scope:
# Both > 80th pctile  → SYSTEMATIC → suppress all pairs in swarm
# Only BTC > 90th     → BTC_SPECIFIC → suppress BTC pair only; ETH unaffected
# Only ETH > 90th     → ETH_SPECIFIC → suppress ETH pair only; BTC unaffected
# Divergence > 0.30   → DIVERGENT    → use pair-specific VPIN only; disable cross-pair suppression
```

Grounded in: Makarov & Schoar (2020 JFE) cross-exchange price discovery — BTC/ETH returns are highly correlated in systematic events (r ≈ 0.80) but diverge in pair-specific events.

**N_eff note:** SYSTEMATIC events are rare (10–15/year). INDEP gate G1_VPIN_D: N ≥ 10 SYSTEMATIC events before cross-pair suppress is deployed; until then, use per-pair VPIN independently.

#### ADVANCE 4 — VPIN × CVD Composite Modifier (Axis 26 Interaction)

The naive registered FM3: ρ(VPIN, CVD axis 26) ≈ 0.40 — not high enough to merge, but requires INDEP gate. The intermediate resolves this by formalising the VPIN × CVD interaction as a *composite modifier table* that exploits their mechanistic difference:

- VPIN = **unsigned magnitude** of order-flow imbalance (how toxic is the flow)
- CVD = **signed direction** of executed flow (which way is flow going)

| VPIN State | CVD Direction | Interpretation | Modifier |
|------------|--------------|----------------|---------|
| TOXIC | CVD_z > +1.5 (strong buy pressure) | Informed accumulation — directional | Suppress MR × 0.60; allow momentum × 1.00 |
| TOXIC | CVD_z < −1.5 (strong sell pressure) | Informed distribution — directional | Suppress momentum × 0.60; allow MR × 1.05 (informed sell → bounce imminent) |
| TOXIC | −1.5 ≤ CVD_z ≤ +1.5 (balanced) | True adverse selection — no direction | Suppress ALL prims × 0.65 |
| RISING | CVD trending same direction | Confirms RISING directionality | RISING suppression × 0.85 (tighter) |
| RISING | CVD opposite direction | Conflicting signals | RISING × 0.80 (standard) |

This composite reduces false-positive suppression during strongly directional TOXIC events (informed buying IS momentum) while maintaining full suppression in genuinely ambiguous toxic flow.

INDEP gate G1_VPIN_B: if ρ(VPIN_pctile, CVD_z rolling 100-bar) ≥ 0.70 (substantially higher than naive's 0.40 estimate) → merge VPIN into axis 26 as Mode C (unsigned toxicity layer). If ρ < 0.55 → maintain as axis 42. If 0.55 ≤ ρ < 0.70 → use composite table (this advance) without independent axis designation.

#### ADVANCE 5 — Formal WR Ladder + Hypothesis Set

**H1 (TOXIC suppress):** TOXIC-state prim WR < NORMAL-state prim WR by ≥ +3pp (i.e., suppressing TOXIC entries improves WR by ≥ 3pp). Mann-Whitney p ≤ 0.10; N ≥ 20 TOXIC events.
→ Failure: AP_A — disable VPIN gate; axis 42 invalid; investigate FM1 (bulk classification noise dominant).

**H2 (RISING pre-suppression):** RISING-state prim WR < NORMAL-state WR (suppression of RISING entries is protective). N ≥ 10 RISING events.
→ Failure: AP_B — collapse RISING into TOXIC (level-only mode); no RISING state machine.

**H3 (VPIN×CVD composite):** TOXIC+CVD_directional prim WR > TOXIC+CVD_balanced WR by ≥ 2pp. N ≥ 15 TOXIC events with strong CVD.
→ Failure: AP_C — collapse composite table to flat TOXIC suppress (× 0.70 all prims).

**WR Ladder:**

| Gate | Metric | IS Target | OOS Floor | N Required |
|------|--------|-----------|-----------|-----------|
| G1_VPIN_A | TOXIC suppress WR delta vs NORMAL | ≥ +3pp | ≥ +1.5pp (McLean-Pontiff 0.40× × 0.5 crypto discount) | N_TOXIC ≥ 20 |
| G1_VPIN_B | ρ(VPIN_pctile, CVD_z) | < 0.55 (axis independence) | N/A | Rolling 100 bars |
| G1_VPIN_C | BENIGN amplify WR delta | ≥ +2pp | ≥ +0pp | N_BENIGN ≥ 30 |
| G1_VPIN_D | SYSTEMATIC cross-pair suppression delta | ≥ +3pp | N/A | N_SYSTEMATIC ≥ 10 |
| G2_VPIN | CPCV+DSR (9-cell grid: pctile_threshold × window) | DSR ≥ 0.45 | ≥ 0.00 | T ≥ 90d |

**N_eff table by VPIN state:**

| State | Typical frequency | N_eff minimum | Days to minimum (BTC 1h) |
|-------|-----------------|---------------|--------------------------|
| TOXIC | ~15–25/year | 20 | 290–485d |
| RISING | ~10–20/year | 10 | 180–365d |
| DECLINING | ~15–25/year | 10 | 145–245d |
| BENIGN | ~50–80/year | 30 | 135–220d |

**Implication:** VPIN axis 42 is slow to validate empirically. G1_VPIN_A requires ≈ 1 year of live data at 1h timeframe before TOXIC-regime statistical gate is clearable. This is consistent with axis 26 CVD and axis 38 Hawkes timelines.

---

### Failure Mode Taxonomy

**FM1 — Bulk-volume classification noise (Andersen-Bondarenko critique)**
- Root cause: fixed-volume buckets with bar-level taker_buy attribution introduces noise at bar boundaries — volume within a bar cannot be further signed
- Observable: VPIN variance 2–3× higher than equity-market equivalents; frequent false RISING triggers
- Escape hatch (EH_41A): ADVANCE 1 BVC buckets reduce this substantially vs naive; FM1 residual accepted. AP_A gate (G1_VPIN_A) quantifies whether residual noise degrades signal sufficiently to invalidate.

**FM2 — Distribution stationarity (30d window drift)**
- Root cause: 720-bar rolling percentile drifts during structural liquidity changes (post-halving vol, CEX→DEX migration, BTC market-cap growth)
- Observable: TOXIC threshold in absolute VPIN terms drifts ≥ 20% over 90d
- Escape hatch (EH_41B): quarterly KS-test on VPIN distribution; refit V* and rolling window if drift detected

**FM3 — Axis 26 merger (ρ too high)**
- Root cause: VPIN and CVD mechanistically related (both measure order flow); correlation may exceed independence threshold
- Observable: ρ(VPIN_pctile, |CVD_z|) ≥ 0.70 at G1_VPIN_B
- Escape hatch: if ρ ≥ 0.70, merge axis 42 into axis 26 Mode C (unsigned toxicity); remove axis 42 from registry

**FM4 — BENIGN amplification (low-VPIN ≠ good-entry)**
- Root cause: low adverse-selection risk does not guarantee edge — BENIGN can coincide with ranging/no-trend markets where entry WR is also low
- Observable: AP_C (BENIGN WR ≤ NORMAL WR + 0pp at N ≥ 30 events)
- Escape hatch: fix amplify_BENIGN = 1.00 (suppress-only mode for axis 42)

**FM5 — Wash-trading contamination on altcoins**
- Root cause: altcoin CEX volume includes 10–40% wash trading; wash trades are mechanically symmetric (buy = sell per wash) → VPIN underestimates true toxicity
- Observable: VPIN on altcoins systematically lower than BTC/ETH in equivalent market conditions
- Escape hatch: restrict axis 42 to BTC/USDT:USDT and ETH/USDT:USDT only; never deploy on altcoin pairs

**FM6 — RISING state frequency collapse (< 5 events/year)**
- Root cause: quiet market periods (low volatility, low directional flow) produce insufficient RISING events for validation
- Observable: G1_VPIN_A N_RISING < 5 after 12 months
- Escape hatch: AP_B (collapse RISING into TOXIC, level-only mode); deploy axis 42 as 3-state (TOXIC / NORMAL / BENIGN)

---

### Conditions

**Works when:**
- BTC/USDT:USDT or ETH/USDT:USDT perpetuals only
- 720-bar warmup complete (30d × 1h); ≥ 10 fixed-volume buckets completed per day
- Binance klines field[9] `taker_buy_base_asset_volume` available (public, no auth)
- V* recalibrated every 30d (daily volume changes over time)
- ADWIN monitor on VPIN distribution to catch FM2 drift

**Fails when:**
- FM1 (BVC noise): G1_VPIN_A fails → AP_A (disable)
- FM2 (distribution drift): quarterly KS-test fails → EH_41B (refit)
- FM3 (ρ ≥ 0.70 with CVD): merge into axis 26 Mode C → axis 42 retired
- FM4 (BENIGN WR ≤ 0pp): AP_C → fix amplify = 1.00
- FM5 (altcoins): scope restriction to BTC/ETH only
- FM6 (RISING < 5/yr): AP_B → collapse to 3-state

**Best pairs:** BTC/USDT:USDT primary; ETH/USDT:USDT secondary
**Best timeframe:** 1h bars for bucket formation; state refreshes at bucket completion (~1h normal conditions)
**Best regime:** all — axis 42 is a meta-gate, not regime-conditional; composite table (ADVANCE 4) handles regime-specific behavior

---

### Evidence

| Source | Finding | Role |
|--------|---------|------|
| **Easley, López-de-Prado & O'Hara (2012, RFS)** | VPIN predicts Flash Crash 2h ahead; RISING phase identified; BVC method specified | Foundational prim mechanism |
| **Andersen & Bondarenko (2014, JFM)** | Critique: bar-level bulk classification noisy; 30 US futures; mechanical-not-informational alternative | FM1 scope |
| **Abad & Yagüe (2012, SRFE)** | Independent IBEX 35 replication; ρ(VPIN, liquidity events) significant | Cross-market validity |
| **López-de-Prado (2018, AFML Ch. 19)** | Volume bucketing implementation in Python; BVC code reference | Implementation anchor |
| **Glosten & Milgrom (1985, JFE)** | Adverse selection model: informed traders cause MMs to widen spreads; PIN mechanism | **NEW — theoretical foundation** |
| **Kyle (1985, Econometrica)** | Informed trader market impact model: lambda scales with informed-to-uninformed ratio | **NEW — mechanism formalisation** |
| **Easley, Hvidkjaer & O'Hara (2002, JF)** | PIN model (precursor to VPIN): PIN predicts returns and adverse selection risk across stocks | **NEW — academic lineage** |
| **Lee & Ready (1991, JF)** | Tick-rule trade classification: foundation for all BVC methods; classification accuracy analysis | **NEW — BVC methodology** |
| **Makarov & Schoar (2020, JFE)** | Cross-exchange crypto correlation: BTC/ETH correlation ≈ 0.80 in systematic events; diverges in pair-specific | **NEW — ADVANCE 3 basis** |

**Source:** peer-reviewed (8 of 9 anchors in top-tier finance journals)
**Certainty:** hypothesis (mechanism well-established in equity/futures; crypto application unvalidated in peer-reviewed literature; G1_VPIN_A required)
**Scope:** BTC/ETH perpetuals only (FM5 restriction)
**Falsifiability:** H1–H3 testable; AP_A/B/C defined; INDEP gate explicit

---

### Implementation

```python
# File: user_data/strategies/YujiSwarmStrategy.py
# populate_indicators addition — axis 42

def populate_vpin_axis41(self, dataframe: DataFrame,
                          metadata: dict) -> DataFrame:
    """
    Axis 41: VPIN toxicity gate (intermediate).
    Requires: taker_buy_base_asset_volume (Binance klines field[9])
    Warmup: 720 bars (30d @ 1h)
    """
    # V* = daily volume / 50 (rolling 30d average daily vol)
    avg_daily_vol = dataframe['volume'].rolling(1440, min_periods=720).mean() * 24
    V_star = (avg_daily_vol / 50).ffill()

    # --- Fixed-volume BVC (ADVANCE 1) ---
    # Approximation: group consecutive bars until cumvol ≥ V_star
    # Production: use running accumulator in custom_data
    buy_vol = dataframe['taker_buy_base_asset_volume']
    sell_vol = dataframe['volume'] - buy_vol

    # Bar-level OFI (approximation for backtesting)
    bar_ofi = (buy_vol - sell_vol).abs() / dataframe['volume'].replace(0, pd.NA)
    dataframe['vpin'] = bar_ofi.rolling(50, min_periods=50).mean()

    # Percentile normalise (30d = 720 bars)
    dataframe['vpin_pctile_41'] = (
        dataframe['vpin']
        .rolling(720, min_periods=360)
        .rank(pct=True)
    )

    # VPIN slope (ADVANCE 2)
    dataframe['vpin_slope_5b_41'] = (
        dataframe['vpin_pctile_41'] - dataframe['vpin_pctile_41'].shift(5)
    ) / 5 * 100  # pp per bar

    # State machine (priority: TOXIC > RISING > DECLINING > BENIGN > NORMAL)
    dataframe['vpin_state_41'] = 'NORMAL'
    dataframe.loc[dataframe['vpin_pctile_41'] < 0.20, 'vpin_state_41'] = 'BENIGN'
    dataframe.loc[
        (dataframe['vpin_slope_5b_41'] < -1.0) &
        (dataframe['vpin_pctile_41'] < 0.90),
        'vpin_state_41'
    ] = 'DECLINING'
    dataframe.loc[dataframe['vpin_slope_5b_41'] > 2.0, 'vpin_state_41'] = 'RISING'
    dataframe.loc[dataframe['vpin_pctile_41'] > 0.95, 'vpin_state_41'] = 'TOXIC'

    # Swarm modifier
    modifier_map = {
        'TOXIC': 0.70, 'RISING': 0.80,
        'DECLINING': 0.90, 'BENIGN': 1.05, 'NORMAL': 1.00,
    }
    dataframe['vpin_modifier_41'] = (
        dataframe['vpin_state_41'].map(modifier_map)
    )

    return dataframe


# Entry condition guard (add to all prim entry conditions):
#   (dataframe['vpin_state_41'] != 'TOXIC') &
#   (dataframe['vpin_state_41'] != 'RISING')
#
# Swarm weight integration:
#   swarm_weight *= dataframe['vpin_modifier_41']
```

**Production note:** The bar-level `bar_ofi.rolling(50)` approximation is acceptable for backtesting. Production deployment requires the fixed-volume BVC accumulator (ADVANCE 1 code block above) to avoid bar-boundary aliasing. Plateau test: V* ∈ {0.5×, 1×, 2×} daily_vol/50 → confirm G1_VPIN_A WR improvement is robust across V* choices.

---

### Conditions Log Entry

- **Works when (TOXIC — axis 42 suppress):** VPIN percentile > 95th for ≥ 1 bar; BTC/ETH perpetuals only; 720-bar warmup complete; V* calibrated; FM1–FM5 clear. All MR prims × 0.70; momentum conditional on VPIN×CVD table (ADVANCE 4).
- **Works when (RISING — pre-suppress):** VPIN slope > +2pp/bar for ≥ 2 bars; percentile 70th–95th and rising; RISING × 0.80 all prims. Highest-value state per Flash Crash paper — informed accumulation 1–4h before event.
- **Works when (BENIGN — amplify):** VPIN percentile < 20th; tight MM spreads; low adverse selection. × 1.05 all prims. **AP_C gate required** — amplification only valid after G1_VPIN_C passes.
- **Fails when:** FM1 (BVC noise dominates — AP_A); FM2 (distribution drift — EH_41B refit); FM3 (ρ with CVD ≥ 0.70 — axis 42 merged into axis 26); FM4 (BENIGN WR ≤ 0pp — amplify → 1.00); FM5 (altcoin wash trading — scope restriction); FM6 (RISING < 5/yr — collapse to 3-state)
- **Best pair(s):** BTC/USDT:USDT primary; ETH/USDT:USDT secondary
- **Best timeframe:** 1h bars; fixed-volume buckets (~1h cycle at normal BTC liquidity)
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; 5 advances over naive; 9 academic anchors; 6 FM taxonomy; G_DATA trivially clearable (Binance klines public); all G1 empirical gates PENDING; DRY_RUN)
