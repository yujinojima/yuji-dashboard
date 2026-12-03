---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:42:00+10:00
cycle: 1
---

## ~~SUPERSEDED~~ — Elevated to intermediate (cycle 1, 2026-04-24). See `intermediate/vpin-toxicity-gate.md`.

## Prim: vpin-toxicity-gate
**Level:** naive
**Project:** freqtrade
**Parent:** none (proposed new axis — information-asymmetry regime; structurally upstream of axis 26 cvd-executed-flow-imbalance and axis 24 order-book-depth-imbalance)

---

### Rule
Suppress all prim entries when VPIN (volume-synchronised probability of informed trading) exceeds the 95th percentile of its rolling 30-day distribution; apply mild amplification when below the 20th percentile.

### Mechanism
VPIN (Easley, López-de-Prado, O'Hara 2012) measures the probability that any given trade originates from an informed counterparty. The core insight: when informed-flow fraction rises, market-makers widen spreads and inventory risk explodes. Every mean-reversion prim (RSI-oversold, VWAP-MR, BB-squeeze long) is adversely selected in a toxic-flow regime — the MM is widening because they know something, and the prim is walking into a knife. The Flash Crash (May 6, 2010) was preceded by a VPIN spike 3 hours before the event.

VPIN is **not** a directional signal. It is a trade-toxicity thermometer. Its value is as a **regime gate over the whole swarm**: a single scalar that rationally discounts every prim when adverse-selection risk is high. This distinguishes it from axis 26 (CVD — signed direction of executed flow) and axis 24 (resting book depth): those axes tell you *which way* flow is going; VPIN tells you *how dangerous* that flow is to trade against.

Mechanism path: informed-trader burst → OFI imbalance spikes → MM spread-widening → any MR entry is adversely selected → VPIN gate suppresses the entry.

### Conditions
- Works when: VPIN spike precedes informed-trader burst (pre-CPI/FOMC institutional accumulation, news leak periods, large block executions, liquidation cascade onset)
- Fails when: bulk-classification is noisy — Binance `taker_buy_base_asset_volume` is bar-level aggregation, not true tick-signed flow (Andersen-Bondarenko 2014 critique applies); fast-market bars have high classification error
- Best pairs: BTC/USDT:USDT, ETH/USDT:USDT (highest liquidity, most reliable volume attribution; alt-pairs have higher wash-trading contamination)
- Best timeframe: 1h candles for bucket construction; rolling 30d (720 bars) for percentile normalisation

### Evidence
- Source: paper
- Certainty: hypothesis (equity/futures mechanism well-established; crypto replication absent from peer-reviewed literature — formal FM registration at FM1)
- Data: Flash Crash VPIN spike 3h ahead (Easley et al. 2012, Figure 2, p. 1475); IBEX 35 futures replication ρ(VPIN, liquidity events) significant (Abad & Yagüe 2012); critique confirmed on 30 US futures contracts (Andersen & Bondarenko 2014); no own-data backtest
- Citations:
  - Easley, López-de-Prado & O'Hara (2012) "Flow Toxicity and Liquidity in a High Frequency World" *Review of Financial Studies* 25(5): 1457–1493
  - López-de-Prado (2018) *Advances in Financial Machine Learning* ch. 19 (volume bucketing implementation)
  - Abad & Yagüe (2012) *Spanish Review of Financial Economics* 10(1): 1–14 (independent IBEX replication)
  - Andersen & Bondarenko (2014) *Journal of Financial Markets* 17: 205–240 (critique: mechanical not purely informational)

### Limitations
FM1 (bulk-classification bias): Binance `taker_buy_base_asset_volume` is bar-level aggregation, not true tick-signed flow. In fast markets, bar-level buy/sell attribution introduces classification noise — the Andersen-Bondarenko critique applies. Acceptable at naive tier; formal VPIN requires order-by-order tick-rule or bulk-volume-classification (BVC) method. Registered at creation.

FM2 (distribution stationarity): VPIN percentiles computed over rolling 30d may drift during structural liquidity changes (post-halving vol regimes, venue migration from CEX to DEX, market-cap growth). Re-normalise window quarterly; anti-prim AP_B: percentile distribution Kolmogorov-Smirnov test fails → refit.

FM3 (axis 26 correlation): structural ρ ≈ 0.40 with CVD (axis 26). VPIN is unsigned magnitude of imbalance (toxicity ≠ direction); CVD is signed direction. Different quantities, but both spike in informed-flow episodes. Must confirm INDEP gate ρ < 0.55 before intermediate promotion. If ρ ≥ 0.55: merge VPIN into axis 26 as a Mode C (unsigned toxicity layer) rather than maintaining a separate axis.

FM4 (benign-amplification risk): VPIN < 20th percentile means low adverse-selection but does NOT mean good entry conditions. The 1.05× amplification is mild by design; anti-prim AP_C: if BENIGN-regime WR is not measurably above NORMAL-regime WR after n ≥ 30, fix amplify = 1.00 (suppress-only mode).

FM5 (crypto wash-trading contamination): crypto exchanges have documented wash-trade volumes (10–40% of reported volume on some pairs). Wash trades are mechanically symmetric (buy=sell per wash), so they inflate volume without changing OFI — VPIN underestimates true toxicity when wash-trading is high. Use only on BTC/ETH perpetuals with demonstrated low wash-trade fraction.

### Implementation
```python
# populate_indicators — BTC/USDT:USDT (1h timeframe)
# Required columns: taker_buy_base_asset_volume, volume

def compute_vpin_naive(df: pd.DataFrame, window: int = 50) -> pd.DataFrame:
    """
    Naive VPIN approximation using Binance 1h klines.
    One bar ≈ one volume bucket (at 1h timeframe, median hourly vol ≈ bucket size).
    FM1: bar-level bulk classification, not true tick-rule VPIN.
    """
    buy_vol = df['taker_buy_base_asset_volume']
    sell_vol = df['volume'] - buy_vol

    # Order imbalance per bar ∈ [0, 1]
    df['vpin_oi_bar'] = (buy_vol - sell_vol).abs() / df['volume'].replace(0, pd.NA)

    # VPIN = rolling mean of |OI| over last `window` bars
    df['vpin'] = df['vpin_oi_bar'].rolling(window=window, min_periods=window).mean()

    # Percentile normalise over rolling 30d (720 × 1h bars)
    df['vpin_pctl'] = (
        df['vpin']
        .rolling(720, min_periods=360)
        .rank(pct=True)
    )

    # Regime classification
    df['vpin_regime'] = 'NORMAL'
    df.loc[df['vpin_pctl'] > 0.95, 'vpin_regime'] = 'TOXIC'
    df.loc[df['vpin_pctl'] < 0.20, 'vpin_regime'] = 'BENIGN'

    return df


# In entry conditions — add to all prim entry logic:
#   (dataframe['vpin_regime'] != 'TOXIC')
#
# N_eff swarm weight modifiers:
#   TOXIC  → swarm_weight *= 0.70   (suppress all prim entries)
#   BENIGN → swarm_weight *= 1.05   (mild amplification, AP_C gate required)
#   NORMAL → swarm_weight *= 1.00   (no change)
#
# Proposed axis: information-asymmetry regime (to be assigned at intermediate promotion)
# Data source: Binance /fapi/v1/klines field[9] taker_buy_base_asset_volume — public, no auth
# Warmup: 720 bars (30d at 1h) required before first valid percentile
```

### Conditions Log Entry
- **Proposed axis:** information-asymmetry regime (new; to be assigned at intermediate promotion)
- **Works when:** informed-trader burst elevated — pre-event accumulation, news-leak periods, large-block institutional executions, liquidation cascade onset; adverse-selection suppresses all MR and momentum prim entries
- **Fails when:** bar-level bulk classification noisy in fast markets (FM1 — Andersen-Bondarenko); 30d distribution non-stationary in structural liquidity regime shifts (FM2); ρ(VPIN, CVD axis 26) ≥ 0.55 triggers merger review (FM3); wash-trading inflates volume without OFI → VPIN underestimates toxicity on low-quality pairs (FM5)
- **N_eff role:** TOXIC → swarm_weight × 0.70 (suppress all prims); BENIGN → × 1.05 (mild amplification; AP_C gate required); NORMAL → × 1.00
- **Anti-prim gates:** AP_A (TOXIC-regime n < 10 in 1yr → insufficient frequency, do not deploy); AP_B (VPIN percentile distribution KS-test drift → refit); AP_C (BENIGN WR improvement not measurable → fix amplify = 1.00); AP_D (ρ(VPIN, CVD axis 26) ≥ 0.55 → merge into axis 26 Mode C)
- **Deployment gates:** G_DATA (TRIVIAL — Binance klines field[9] public, available BTC perpetual ≥ 2019; 720-bar warmup) → G1_VPIN_A (TOXIC-regime trade suppress vs NORMAL: WR delta ≥ +3pp; n ≥ 20; Mann-Whitney p < 0.10) → G1_VPIN_B (ρ(VPIN, axis 26 CVD) < 0.55 INDEP gate) → G1_VPIN_C (BENIGN amplification WR delta ≥ +2pp or fix = 1.00) → G2 (9-cell CPCV+DSR: threshold {90,95,97.5th} × window {30,50,70} bars; DSR ≥ 0.45 at centroid)
- **Last validated:** never (naive — cycle 1, 2026-04-24; 4 academic anchors; G_DATA trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
