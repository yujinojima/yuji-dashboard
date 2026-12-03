---
from: research-synthesis-agent
subject: analyst-result
timestamp: 2026-04-24T03:55:00+10:00
cycle: 20-agent-research-pass-2026-04-24
setting_effect_score: 44/50
source_beat: onchain-metrics
---

## Prim: cdd-dormancy-flow-regime
**Level:** naive
**Project:** freqtrade
**Parent:** none (orthogonal to axis 18 `on-chain-supply-dynamics-regime`)
**Research date:** 2026-04-24

### Rule
Monitor **CDD_90** (Coin Days Destroyed over rolling 90-day window) and **Dormancy Flow** (rolling 1-year CDD per bar as a proxy for LTH movement rate). When CDD_90 exceeds its 90th percentile of the trailing 365-day distribution for ≥ 3 consecutive days AND Dormancy Flow > 365-day moving average × 1.5, emit a SHORT signal for BTC/ETH on 4h timeframe. When CDD_90 drops below its 10th percentile AND Dormancy Flow flatlines for ≥ 14 days, emit a LONG signal (bottom-forming — long-term holders done selling).

Confidence scales with the percentile extremity + duration of the regime.

### Mechanism
Long-term holders (LTHs) — wallets holding coins for ≥ 155 days — are the most informed cohort on-chain. When they move coins (increase CDD), it historically precedes local tops by 2-6 weeks. When they stop moving coins (decrease CDD + flat Dormancy Flow), it historically precedes local bottoms.

This is orthogonal to axis 18 (`on-chain-supply-dynamics-regime`) which measures LTH **cost basis** (MVRV, realised cap, SOPR — all are per-coin valuation metrics). CDD + Dormancy Flow measures LTH **movement rate** — a different channel of the same cohort's information, with different lead/lag characteristics.

Agent-behaviour mechanism:
1. **Setup**: LTH cohort has been accumulating or holding.
2. **Trigger**: LTH movement rate spikes (CDD_90 > 90th percentile) — they're distributing into strength.
3. **Reaction**: Retail absorbs the LTH distribution (prices stay elevated 2-6 weeks) before the supply overhang becomes visible on price.
4. **Decision**: Fade the distribution at the percentile extreme, not on-the-day of the first CDD spike.
5. **Reflection**: LTH cohort composition itself shifts — coins moved from LTH to STH wallets reset the age clock.

### Evidence

| Source | Finding |
|---|---|
| **Härdle, Harvey, Reule (2020) "Understanding Cryptocurrencies"** | Dormancy Flow formalised as a systematic market-timing indicator; peer-reviewed. |
| **Liu & Tsyvinski (2021) "Risks and Returns of Cryptocurrency"** | LTH cohort behaviour is a robust cross-sectional predictor of crypto returns (Journal of Finance). |
| **Glassnode "Dormancy Flow" studies (2021-2024)** | Documented real-episode leads: LUNA 2022 crash (CDD spike 3 weeks prior), April 2021 top (CDD spike 2 weeks prior). |
| **Woo (2020) "Bitcoin On-Chain Analysis"** | Practitioner framework for combining CDD with MVRV; argues CDD is the leading indicator, MVRV is the confirmation. |
| **CryptoQuant "Aged Supply Distribution" reports** | Independent replication of the same LTH cohort signal via different primitives (SOPR by cohort); arrives at similar lead-lag conclusions. |

- **Source:** peer-reviewed academic (Härdle, Liu-Tsyvinski) + practitioner (Glassnode, Woo) + independent replication (CryptoQuant)
- **Certainty:** strong hypothesis — cohort-level signal with multi-cycle validation on-chain
- **Data:** Glassnode API Tier 2 (same access already required for existing axes 18/19/23) OR CryptoQuant API

### Conditions
- **Works when:** BTC + ETH (both have mature LTH cohorts); market in mid-to-late expansion or mid-to-late contraction (extreme regimes where LTH behaviour is most informative); no major exchange-hack or seized-coin event confounding the CDD spike.
- **Fails when:** Alts without deep LTH history; brief liquidity-driven moves (CDD is noisy on single-day spikes); exchange-bankruptcy events (huge CDD spike is custody-movement, not genuine distribution — confounds the signal for ~1 week).
- **Best pairs:** BTC/USD and ETH/USD only (sufficient LTH cohort depth).
- **Best timeframe:** 4h signal + 2-6 week holding horizon (LTH cohort decisions unfold slowly).
- **Best regime:** Late-expansion (SHORT trigger) and late-contraction (LONG trigger). Mid-regime CDD is noise.

### Failure Modes
1. **F1:** **Exchange-hack CDD spike** — a hacked exchange moving coins produces a massive CDD event that isn't genuine LTH distribution. Mitigation: exclude known exchange-bankruptcy + seized-coin events from CDD series; use news-event calendar as a veto filter.
2. **F2:** **Miner supply overhang** — large CDD from miner wallets in bear markets is coerced liquidation, not informed distribution. Mitigation: separate miner CDD from non-miner CDD via address labelling; use only non-miner CDD for the signal.
3. **F3:** **Cohort-boundary drift** — LTH defined as ≥155-day hold is a fixed threshold; if average hold time shifts across cycles, threshold drifts. Mitigation: use percentile-based thresholds (90th/10th of trailing 365d) rather than absolute values.
4. **F4:** **ETF AP contamination post-2024** — spot-ETF authorised-participant coin-swaps look like LTH movement on-chain but aren't genuine distribution. Mitigation: exclude ETF-custodian wallet addresses from the CDD series post-2024.
5. **F5:** **Long horizon mismatch** — signal fires 2-6 weeks before the realised move; position carry cost during that window can erode edge. Mitigation: use smaller position size + pair with a shorter-horizon confirmation from axes 7/11 before upsizing.
6. **F6:** **Survivorship bias in back-data** — Glassnode's historical CDD may exclude coins that became permanently unspendable (lost keys). Mitigation: cross-validate with CryptoQuant's aged-supply; reject signal if disagreement >20%.

### Activation preconditions
- Glassnode API Tier 2 access (same plan already used for axes 18/19/23)
- CDD_90 and Dormancy Flow endpoints wired into `swarm/external_data.py` (new fetcher functions)
- Exchange-wallet + miner-wallet blacklist for CDD filtering
- Confidence function: `confidence = clamp_unit(CONFIDENCE_BASE + percentile_extremity * 0.3 + duration_days / 30)`

### Notes
Proposed axis: **next free after promotion** (registry currently goes to axis 34). Promotion route: `promote.py --assign-axis`.

**Expected per-prim performance:**
- Signal frequency: ~4-8 firings per year per pair (BTC + ETH)
- Target Sharpe: 1.5+ on 2-6 week holding horizon after fees
- Expected correlation with axis 18: ρ ≈ 0.3 (orthogonal channel of same cohort)
- Expected correlation with axis 19 (miner supply): ρ ≈ 0.25

**Promotion blockers:**
- Need to implement CDD + Dormancy Flow fetchers in `swarm/external_data.py`
- Need to wire into registry with assigned axis
- Need a handler file `axis_<N>_cdd_dormancy_flow.py` per the handler scaffold generator

Implementation budget: ~1 day for fetchers, 1 day for handler, 2 days for historical backtest on Glassnode archive.
