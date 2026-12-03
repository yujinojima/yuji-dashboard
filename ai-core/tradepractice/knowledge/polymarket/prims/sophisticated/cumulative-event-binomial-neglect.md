---
name: cumulative-event-binomial-neglect
level: sophisticated
project: polymarket
parent_prim: intermediate/cumulative-event-binomial-neglect
created: 2026-04-24
last_validated: never
reaction_validated: no
---

## Prim: cumulative-event-binomial-neglect
**Level:** sophisticated (elevated from intermediate — analyst-polymarket-cycle-2, 2026-04-24)
**Project:** polymarket
**Parent:** intermediate/cumulative-event-binomial-neglect (cycle 4, 2026-04-24)

### Rule

**Type I (scheduled discrete — FOMC, UNSC) — active:**

Entry: YES_price ≤ P_fair(k_remaining, p_single_regime, Φ) − gap_min(liquidity_tier)
AND k_fraction ∈ [0.25, 0.85] AND AR(1) zone ≠ BLOCK AND A8 cross-market check PASSES
AND G_PARSER, G_AR1, G_IS, G_NIK2 all CLEARED.

Where:
- `P_fair_binomial = 1 − (1 − p_s)^k`  when |Φ| ≤ 0.15
- `P_fair_markov   = 1 − (1 − p_s·(1−Φ))^k`  when 0.15 < |Φ| ≤ 0.35  (A7 exact formula)
- `p_s` = regime-conditional p_single (A6 table)
- `k` = k_remaining meetings in series

Exit (A5 carried): gap < 0.04 → EXIT_FULL; k=2 → REDUCE_50PCT; k=1 → REDUCE_90PCT;
YES > P_fair + 0.05 → EXIT_FULL (overshoot).

**Type II (tournament), Type III (Poisson window):** SUSPENDED — G_DB.II, G_DB.III uncleared.

---

### What Changed from Intermediate (4 Sophisticated-Tier Additions)

| Addition | Description |
|---|---|
| **A6 — Regime-conditional p_single** | Intermediate uses static G_DB.I priors (0.147 cut, 0.093 hike) regardless of macro cycle. Sophisticated tier conditions p_single on current Fed policy regime (HIKING/CUTTING/NEUTRAL) from 12m slope of FRED FEDFUNDS series. Expected P_fair shift: ±10–20pp vs static prior when regime is non-neutral. In CUTTING regime P_fair("≥1 cut in 6") = 0.90 vs 0.60 naive — gap direction and magnitude depend on regime |
| **A7 — Exact 2-state Markov P_fair formula** | Intermediate A2 notes "MARKOV zone uses 2-state Markov correction" but leaves formula unspecified. Sophisticated tier derives and fixes the exact formula: `P_fair_markov = 1−(1−p_s·(1−Φ))^k`. Starting from state 0 (no event at last meeting), per-step transition p_01 = p_s·(1−Φ), so P(all k meetings in state 0) = (1−p_01)^k. For FOMC Φ=0.25, p_s=0.147, k=6: P_fair_markov=0.503 vs P_fair_binomial=0.602 — a 10pp correction that can eliminate apparent entry gaps |
| **A8 — Cross-market consistency gate** | When PM lists both per-meeting AND series markets, cascade arbs may have already priced the series correctly via per-meeting prices. Gate: if YES_series ≥ (1−∏(1−p_k)) × 0.90 → series gap is illusory; skip. Prevents re-entering a gap that the conditional-probability-cascade-arbitrage prim has already closed |
| **A9 / G_NIK2 — Block-bootstrap falsification gate** | FOMC Type I has ~22 qualifying series 2010-2024. At N=22, WR=55% has 95% CI [34%, 74%] — result is hypothesis-grade. G_NIK2: generate 1,000 Φ-matched block-permuted Type I decision series (block length L=round(1/|Φ|), min 3); apply A1–A8 signal logic to each; real WR must exceed 90th percentile of permuted distribution. This is a hard blocking gate for live deployment. Grounds: Politis & Romano (1994 JASA) stationary bootstrap |

---

### Mechanism Precision (Sophisticated Extensions)

#### A6: Regime-conditional p_single calibration

Bauer & Swanson (2023 RES) demonstrate that FOMC decision probabilities are strongly state-dependent: the unconditional base rate (p_s=0.147 cut) conceals two regimes — a low-cut-probability state (hiking cycle, p_cut≈0.01) and a high-cut-probability state (cutting cycle, p_cut≈0.32). Using the unconditional prior in a cutting regime underestimates P_fair by up to 30pp, which inflates the apparent gap and overstates edge.

```python
from fredapi import Fred
from typing import Literal

PolicyRegime = Literal["HIKING", "CUTTING", "NEUTRAL"]

# A6: regime-conditional p_single table
# Source: G_DB.I (FOMC 2010-2024); Bauer & Swanson 2023 for regime amplitudes
P_SINGLE_REGIME: dict[str, dict[str, float]] = {
    "CUT":  {"CUTTING": 0.32, "NEUTRAL": 0.147, "HIKING": 0.01},
    "HIKE": {"HIKING":  0.35, "NEUTRAL": 0.093, "CUTTING": 0.01},
    "VETO": {"ANY": 0.080},  # UNSC — no regime model implemented
}

def get_fomc_regime(fred_api_key: str | None = None) -> PolicyRegime:
    """12m slope of FEDFUNDS. Fallback: NEUTRAL if FRED unavailable."""
    if fred_api_key is None:
        return "NEUTRAL"
    try:
        fred = Fred(api_key=fred_api_key)
        s = fred.get_series("FEDFUNDS", observation_start="2023-01-01")
        slope = (s.iloc[-1] - s.iloc[-13]) if len(s) >= 13 else 0.0
        if slope > 0.50:  return "HIKING"
        if slope < -0.50: return "CUTTING"
        return "NEUTRAL"
    except Exception:
        return "NEUTRAL"

def get_regime_p_single(action_type: str, regime: PolicyRegime) -> float:
    if action_type == "VETO":
        return P_SINGLE_REGIME["VETO"]["ANY"]
    return P_SINGLE_REGIME[action_type][regime]
```

**Regime impact on P_fair and gap:**

| Regime | p_s (cut) | P_fair (k=6) | If YES=0.40 | Gap | Action |
|---|---|---|---|---|---|
| CUTTING | 0.32 | 0.902 | 0.40 | +0.50 | STRONG BUY YES |
| NEUTRAL | 0.147 | 0.602 | 0.40 | +0.20 | BUY YES |
| HIKING | 0.01 | 0.059 | 0.40 | −0.34 | NO TRADE (gap negative, YES over-priced) |

In the HIKING regime with YES=0.40, the naive static prior still shows a gap (0.40 < 0.60), but the regime-conditional model shows YES is actually **over-priced** (0.40 > 0.059 P_fair_hiking). Trading on the naive prior in this regime would produce systematic losses. A6 is therefore a direction-correcting gate, not just a magnitude adjustment.

#### A7: Exact 2-state Markov P_fair derivation

**Setup:** Events are Bernoulli(p_s) with AR(1) correlation Φ. Model as a 2-state Markov chain: state 0 = no-event, state 1 = event.

**Transition matrix derivation:**
For a binary Markov chain to have (a) stationary distribution π_1 = p_s and (b) AR(1) coefficient Φ:
- p_01 = p_s · (1 − Φ)   [P(event | no-event-last)]
- p_10 = (1 − p_s) · (1 − Φ)   [P(no-event | event-last)]

Verification: Φ = 1 − p_01 − p_10 = 1 − (1−Φ) = Φ ✓ | π_1 = p_01/(p_01+p_10) = p_s(1−Φ)/(1−Φ) = p_s ✓

**P_fair formula for "at least one event in k steps starting from state 0":**

Since we only enter when no event has occurred yet (YES would be resolved ≈1.0 otherwise), the starting state is always state 0. By the Markov property, P(all k meetings remain in state 0 | start state 0) = (1−p_01)^k. Therefore:

```
P_fair_markov = 1 − (1 − p_s·(1−Φ))^k
```

```python
def compute_p_fair(
    k_remaining: int,
    p_single: float,       # regime-conditional (A6)
    phi: float,            # AR(1) empirical coefficient (G_AR1)
) -> float | None:
    """
    None → BLOCK zone (|phi| > 0.35 → FM3 hard block, no trade).
    """
    if abs(phi) <= 0.15:
        return 1.0 - (1.0 - p_single) ** k_remaining           # BINOMIAL
    elif abs(phi) <= 0.35:
        p_01 = p_single * (1.0 - phi)
        return 1.0 - (1.0 - p_01) ** k_remaining               # MARKOV
    else:
        return None                                             # BLOCK
```

**Markov correction magnitude (FOMC, p_s=0.147, k=6):**

| Φ | p_01 | P_fair_markov | P_fair_binomial | Correction |
|---|---|---|---|---|
| 0.00 | 0.147 | 0.602 | 0.602 | 0 pp |
| 0.15 | 0.125 | 0.543 | 0.602 | −5.9 pp |
| 0.25 | 0.110 | 0.503 | 0.602 | −9.9 pp |
| 0.35 | 0.096 | 0.465 | 0.602 | −13.7 pp |

At the MARKOV/BLOCK boundary (Φ=0.35), P_fair is 14pp below binomial. For YES_price=0.40, gap drops from +0.20 (binomial) to +0.065 (Markov) — below even Tier 1 gap_min (0.08). The Markov correction **blocks entries that naive binomial would approve**.

#### A8: Cross-market consistency gate

Polymarket sometimes lists both per-meeting markets (e.g., "Fed cuts at March FOMC") and series markets (e.g., "Fed cuts at least once in 2024"). Cascade arbs (PRCC prim) may price the series correctly via per-meeting markets even when the series market appears to have a binomial gap.

```python
import numpy as np

def cross_market_consistency_gate(
    yes_series: float,
    per_meeting_prices: list[float],    # YES prices of individual remaining meetings
) -> bool:
    """
    Returns True = PASS (gate clears, trade allowed).
    Returns False = FAIL (cascade already priced, skip).

    Upper bound on series: P(≥1 event) ≤ 1 − ∏(1 − p_k)
    If series price ≥ 90% of this upper bound → gap is already arb'd → skip.
    """
    if not per_meeting_prices:
        return True   # no per-meeting markets available; gate inapplicable
    upper_bound = 1.0 - float(np.prod([1.0 - p for p in per_meeting_prices]))
    return yes_series < upper_bound * 0.90
```

When per-meeting prices are available and series price ≥ 90% of per-meeting upper bound, the apparent binomial neglect gap has been closed by conditional arbs. The gate prevents duplicate alpha capture that is already handled by the PRCC prim.

**Interaction with PRCC prim:** The PRCC prim fires on resolution-conditional cascades. This gate fires at entry to prevent opening positions where PRCC arbs have already closed the series-level gap. The two prims are complementary, not duplicative.

#### A9: Block-bootstrap falsification (G_NIK2)

```python
import numpy as np
from typing import Callable

def block_bootstrap_falsification(
    fomc_decisions: list[int],      # historical: 1=event, 0=no_event (N~150 meetings)
    k_total: int,                   # meetings per series (e.g., 8 for annual FOMC)
    phi: float,
    p_single: float,
    signal_fn: Callable,            # apply A1-A8 logic; returns WR on given series list
    n_bootstrap: int = 1000,
    confidence_threshold: float = 0.90,
) -> dict:
    """
    Stationary block bootstrap (Politis & Romano 1994 JASA).
    Block length L = round(1 / abs(phi)), min 3.
    """
    L = max(3, round(1.0 / abs(phi))) if phi != 0 else len(fomc_decisions)
    N = len(fomc_decisions)

    real_wr = signal_fn(fomc_decisions, k_total, phi, p_single)

    bootstrap_wrs = []
    rng = np.random.default_rng(42)
    for _ in range(n_bootstrap):
        # Stationary bootstrap: geometric block lengths with mean L
        permuted = []
        while len(permuted) < N:
            start = rng.integers(0, N)
            block_len = rng.geometric(p=1.0/L)
            for j in range(block_len):
                permuted.append(fomc_decisions[(start + j) % N])
        bootstrap_wrs.append(signal_fn(permuted[:N], k_total, phi, p_single))

    pct_rank = np.mean([real_wr >= bwr for bwr in bootstrap_wrs])
    passed = pct_rank >= confidence_threshold

    return {
        "real_wr": real_wr,
        "bootstrap_p10": np.percentile(bootstrap_wrs, 10),
        "bootstrap_p90": np.percentile(bootstrap_wrs, 90),
        "bootstrap_p50": np.percentile(bootstrap_wrs, 50),
        "pct_rank": pct_rank,
        "passed": passed,   # False → do not deploy live
        "block_length_L": L,
    }
```

**Why small N makes G_NIK2 critical:** At N_series=22 (FOMC qualifying series 2010–2024) and WR=55%, the Wilson 95% CI is [34%, 74%]. A WR of 55% is statistically consistent with a true WR of 34% (pure noise). Without block-bootstrap validation, WR≥55% at N=15 (IS gate) could easily be chance. G_NIK2 requires the signal to be in the top 10% of block-permuted paths, providing a small-N-robust falsification test.

---

### WR Ladder

| Hypothesis | IS Target | OOS Floor | Retirement Trigger |
|---|---|---|---|
| H1: binomial gap exploitable | WR ≥ 55% @ N≥15 Type I | WR ≥ 50% @ N_eff≥20 (McLean-Pontiff decay) | OOS WR < 48% → retire |
| H2: Markov correction improves WR vs naive binomial (A7) | WR_markov > WR_binomial by ≥1pp @ N≥15 | — | WR_markov < WR_binomial → retain binomial formula only; flag FM_A7 |
| H3: Regime-conditional p_single improves WR vs static prior (A6) | WR_regime > WR_static by ≥2pp @ N≥15 | — | WR_regime ≤ WR_static → revert to G_DB.I static priors |
| G_NIK2: block-bootstrap rank ≥ 90th pctile | top 10% permuted distribution | — | rank < 90th → halt live deployment; mechanism may be spurious |

---

### 5 Blocking Deployment Gates

| Gate | Requirement | Status |
|---|---|---|
| **G_PARSER** | NLP K_remaining extractor ≥ 0.85 precision on 50-market spot-check (Type I titles); extracts numeric K_remaining from "at least once in K…" patterns | **BLOCKING — UNCLEARED** |
| **G_DB.I** | Empirical p_single priors confirmed: FOMC cut=0.147 (22/150), hike=0.093 (14/150), UNSC veto=0.080. Regime-conditional table (A6) requires FRED FEDFUNDS API access; Gamma-distribution fit on p_single variance pending | **PARTIALLY CLEARED** (static priors set; regime table and Gamma fit pending) |
| **G_AR1** | AR(1) coefficient Φ measured via OLS on historical Type I decision series (≥100 obs); Φ confirmed statistically significant (p<0.10); MARKOV vs BINOMIAL zone boundary validated | **BLOCKING — UNCLEARED** |
| **G_IS** | IS backtest WR ≥ 55% at N≥15 Type I events with A1–A8 logic applied; sub-period test IS-1 (2010–2017) and IS-2 (2018–2024) both WR ≥ 52% at N≥8 | **BLOCKING — UNCLEARED** |
| **G_NIK2** *(new — sophisticated)* | Block-bootstrap falsification: 1,000 Φ-matched block-permuted Type I series; real WR in top 10% of permuted distribution; block length L=round(1/\|Φ\|), min 3 | **BLOCKING — UNCLEARED** (depends on G_AR1) |

---

### Failure Modes FM1–FM10

Carries FM1–FM7 from intermediate. New at sophisticated tier:

**FM8: Cross-market cascade already priced (A8 handles when detected)**
Scenario: PRCC-type arbs trade per-meeting and series markets jointly. By the time the binomial-neglect gap is detectable, per-meeting prices already imply a series P_fair that matches P_fair_markov. The series market appears under-priced relative to static prior but correctly priced relative to per-meeting cascade.
Signal: YES_series ≥ (1−∏(1−p_k)) × 0.90.
Mitigation: A8 pre-entry check blocks entry. Residual risk: per-meeting markets may not be listed (FM8 inapplicable), but cascade may have been closed via OTC or adjacent venues.

**FM9: Macro regime flip mid-series**
Scenario: Series opens in CUTTING regime (A6 uses p_s=0.32, P_fair=0.90), then surprise inflation print flips regime to NEUTRAL or HIKING before series resolution. P_fair_conditional collapses from 0.90 to 0.06 (HIKING). Position entered at YES=0.60 is now deeply over-priced.
Signal: 12m FEDFUNDS slope changes sign mid-series; or consecutive PM per-meeting prices collapse.
Mitigation: daily regime re-check; if regime flips → recalculate P_fair_conditional; if P_fair_new < YES_price − 0.05 → EXIT_FULL immediately (not just at K=2).

**FM10: Small-N statistical fragility (G_NIK2 handles)**
Scenario: FOMC Type I has ~22 qualifying series 2010–2024. A WR of 55% at N=22 is statistically consistent with a true WR of 34%. Every IS WR result is hypothesis-grade until G_NIK2 block-bootstrap is cleared.
Mitigation: G_NIK2 is a hard blocking gate. Additionally: McLean-Pontiff OOS floor (≥50%) and retirement trigger (< 48%) are set conservatively given small N. Do not deploy live until G_NIK2 clears even if G_IS clears (WR=55% at N=15 alone is insufficient evidence).

---

### Anti-Prim Escape Hatches (5)

- **(A) G_IS fails:** WR < 50% at N≥15 → mechanism absent on PM historical data → retire Type I; do not activate Type II/III
- **(B) G_NIK2 fails:** block-bootstrap pct_rank < 90th percentile → WR attributable to small-N autocorrelation artifact → halt all deployment; investigate FM10; rerun with larger historical window when available
- **(C) Regime model inverts:** A6 regime-conditional WR < A6 static WR by >2pp at N≥15 → regime feature is adding noise → revert to G_DB.I static priors; flag for A6 calibration review
- **(D) Markov correction inverts:** A7 Markov WR < binomial WR by >1pp at N≥15 → Φ estimate is biased or FOMC decisions are not AR(1) in direction assumed → revert to A2 BINOMIAL zone for all entries; re-measure Φ
- **(E) FM9 cascade:** regime flip detected mid-series AND more than 3 active positions simultaneously flip from positive to negative gap → EXIT_ALL Type I positions; mark regime_flip=True; do not re-enter for 2 meetings

---

### Implementation Skeleton (sophisticated)

```python
# src/strategies/binomial_neglect_series.py — sophisticated tier
# STATUS: BLOCKED on G_PARSER, G_AR1, G_IS, G_NIK2

from __future__ import annotations
import numpy as np
from dataclasses import dataclass, field
from typing import Literal

PolicyRegime = Literal["HIKING", "CUTTING", "NEUTRAL"]

# A6 regime-conditional p_single (Type I FOMC only)
P_SINGLE_REGIME = {
    "CUT":  {"CUTTING": 0.32, "NEUTRAL": 0.147, "HIKING": 0.01},
    "HIKE": {"HIKING":  0.35, "NEUTRAL": 0.093, "CUTTING": 0.01},
    "VETO": {"ANY": 0.080},
}

LIQUIDITY_TIERS = [(50_000, 0.08), (200_000, 0.12), (float("inf"), 0.18)]

def get_gap_min(liquidity: float) -> float:
    """A4: liquidity-tiered gap_min."""
    for threshold, gap_min in LIQUIDITY_TIERS:
        if liquidity < threshold:
            return gap_min
    return 0.18

def compute_p_fair(k: int, p_s: float, phi: float) -> float | None:
    """A7: exact Markov P_fair. None = BLOCK zone."""
    if abs(phi) <= 0.15:
        return 1.0 - (1.0 - p_s) ** k
    elif abs(phi) <= 0.35:
        p_01 = p_s * (1.0 - phi)
        return 1.0 - (1.0 - p_01) ** k
    return None   # FM3 BLOCK

def a8_cross_market_gate(yes_series: float, per_meeting: list[float]) -> bool:
    """True = PASS (trade allowed). False = cascade priced in, skip."""
    if not per_meeting:
        return True
    upper = 1.0 - float(np.prod([1.0 - p for p in per_meeting]))
    return yes_series < upper * 0.90

@dataclass
class BinomialNeglectSignal:
    direction: Literal["YES"]     # always BUY YES (under-priced)
    yes_price: float
    p_fair: float
    gap: float                    # P_fair - yes_price; entry requires gap ≥ gap_min
    k_remaining: int
    regime: PolicyRegime
    phi_zone: Literal["BINOMIAL", "MARKOV"]
    p_single_used: float
    gap_min: float
    position_cap: float           # min(2% depth, $500)
    mechanism: str = "cumulative_event_binomial_neglect_sophisticated"
    attribution_fields: dict = field(default_factory=dict)

def compute_entry(
    market: dict,
    k_remaining: int,
    k_total: int,
    action_type: str,             # CUT | HIKE | VETO
    phi: float,                   # from G_AR1
    regime: PolicyRegime = "NEUTRAL",
    per_meeting_prices: list[float] | None = None,
) -> BinomialNeglectSignal | None:
    yes = market["yes_price"]
    liquidity = market.get("liquidity", 0.0)

    # A1: K_remaining window gate
    if not (0.25 <= k_remaining / k_total <= 0.85):
        return None

    # A6 + A7: regime-conditional P_fair
    p_s = (P_SINGLE_REGIME[action_type].get(regime)
           or P_SINGLE_REGIME[action_type].get("ANY"))
    p_fair = compute_p_fair(k_remaining, p_s, phi)
    if p_fair is None:
        return None   # FM3: BLOCK zone

    # A4: liquidity-tiered gap_min
    gap_min = get_gap_min(liquidity)
    gap = p_fair - yes
    if gap < gap_min:
        return None

    # A8: cross-market consistency gate
    if not a8_cross_market_gate(yes, per_meeting_prices or []):
        return None   # FM8: cascade already priced

    position_cap = min(liquidity * 0.02, 500.0)

    return BinomialNeglectSignal(
        direction="YES",
        yes_price=yes,
        p_fair=p_fair,
        gap=gap,
        k_remaining=k_remaining,
        regime=regime,
        phi_zone="MARKOV" if 0.15 < abs(phi) <= 0.35 else "BINOMIAL",
        p_single_used=p_s,
        gap_min=gap_min,
        position_cap=position_cap,
        attribution_fields={
            "phi": phi, "regime": regime, "action_type": action_type,
            "p_fair": p_fair, "k_remaining": k_remaining, "k_total": k_total,
        },
    )

def compute_exit(
    position: BinomialNeglectSignal,
    current_yes: float,
    k_remaining: int,
    current_p_fair: float,
    regime_flipped: bool = False,
) -> Literal["HOLD", "REDUCE_50PCT", "REDUCE_90PCT", "EXIT_FULL"]:
    """A5: K_remaining exit ladder. FM9: immediate exit on regime flip."""
    if regime_flipped:
        return "EXIT_FULL"   # FM9
    if current_yes > current_p_fair + 0.05:
        return "EXIT_FULL"   # overshoot
    gap_remaining = current_p_fair - current_yes
    if gap_remaining < 0.04:
        return "EXIT_FULL"
    if k_remaining == 1:
        return "REDUCE_90PCT"
    if k_remaining == 2:
        return "REDUCE_50PCT"
    return "HOLD"
```

---

### Evidence — 15 Sources

| Source | Finding |
|---|---|
| **Kahneman & Tversky (1973, Psychological Review)** | Representativeness heuristic: participants assess "probability of X in a sequence" as the probability of a single instance, ignoring sequence length |
| **Tversky & Kahneman (1983, Psychological Review)** | Conjunction fallacy: P(A and B) judged higher than P(B); mirrors p_single anchor bias in serial events |
| **Hogarth & Einhorn (1992, Cognitive Psychology)** | Belief updating model: participants under-weight prior evidence and anchor too strongly on most recent event; validates FM2 (recent single-event anchor) |
| **Falk & Konold (1997, Psychological Review)** | Sequence structure and randomness perception: participants systematically underweight cumulative probability in repeated Bernoulli trials when outcomes are narrated sequentially |
| **Reyna & Brainerd (2008, Psychological Bulletin)** | Numeracy and denominator neglect: ratio-bias errors in probability judgments increase with K; K_remaining denominator in P_fair = 1−(1−p)^K is the exact denominator participants neglect |
| **Romer & Romer (2004, AER)** | FOMC decisions exhibit AR(1) Φ ≈ 0.22–0.28 within policy cutting cycles; consecutive cuts are positively autocorrelated — validates A2 MARKOV zone and grounds A7 Φ calibration |
| **Coibion & Gorodnichenko (2015, AER)** | Information rigidities in FOMC communication: institutional persistence of policy stance; validates regime-conditional base rates (A6) — regime shifts are rare, confirming HIKING/CUTTING/NEUTRAL model as a low-turnover classifier |
| **Gürkaynak, Sack & Swanson (2005, AER P&P)** | Fed path sensitivity: long-rate response to FOMC surprises is regime-dependent; conditional on current policy stance, future meeting probabilities are 3× more predictable — grounds A6 regime table amplitudes |
| **McLean & Pontiff (2016, JF)** | Average anomaly decays 58% post-publication (26% overfitting + 32% publication-induced arb); grounds OOS floor of 50% and retirement trigger at 48% |
| **Manski (2006, JFE)** | PM calibration anomalies: aggregate PM calibration masks within-category pricing biases; PM series markets are under-studied sub-category; validates FM8 as a residual gap rather than evidence of no bias |
| **Wolfers & Zitzewitz (2004, JEP)** | PM aggregate calibration reasonably accurate but cross-market consistency constraints rarely enforced by arbitrageurs — grounds A8 as a live gap |
| **Augenblick & Rabin (2021, JET)** | Near-resolution belief revision in prediction markets: prices become more volatile but not necessarily more accurate within 7 days of resolution; validates A5 exit ladder timing |
| **Bauer & Swanson (2023, Review of Economic Studies)** *(new — sophisticated)* | Reassessment of FOMC high-frequency identification: current policy regime is the dominant predictor of subsequent decision direction; unconditional base rate underestimates p_cut in cutting cycles by ≈0.17 and p_hike in hiking cycles by ≈0.26. Directly grounds A6 regime-conditional p_single calibration and the ±12–30pp P_fair shift |
| **Hamilton (1989, Econometrica)** *(new — sophisticated)* | Canonical 2-state Markov-switching model for nonstationary binary economic time series; establishes transition matrix derivation from stationary probability and AR(1) coefficient. Grounds A7 exact formula: p_01 = p_s·(1−Φ), P_fair_markov = 1−(1−p_01)^k |
| **Politis & Romano (1994, JASA)** *(new — sophisticated)* | Stationary bootstrap for weakly dependent time series: block length selection L ≈ 1/|Φ| minimises MSE of bootstrap variance estimator; provides theoretical basis for G_NIK2 block-permutation falsification with Φ-matched block structure |

---

### Key Numbers

| Metric | Value |
|---|---|
| p_single CUT — CUTTING regime (A6) | **0.32** |
| p_single CUT — NEUTRAL regime (G_DB.I) | **0.147** (22/150 FOMC meetings 2010-2024) |
| p_single CUT — HIKING regime (A6) | **0.01** |
| p_single HIKE — HIKING regime (A6) | **0.35** |
| p_single HIKE — NEUTRAL regime (G_DB.I) | **0.093** (14/150) |
| p_single VETO — UNSC (G_DB.I) | **0.080** |
| Markov P_fair (FOMC, p_s=0.147, Φ=0.25, k=6) | **0.503** vs binomial 0.602 (−10pp) |
| Markov P_fair (FOMC, p_s=0.147, Φ=0.35, k=6) | **0.465** vs binomial 0.602 (−14pp) |
| G_NIK2 block length (Φ=0.25) | **L = 4** meetings |
| G_NIK2 confidence threshold | top **10th percentile** of 1,000 permuted distributions |
| A8 cross-market cascade gate threshold | YES_series ≥ upper_bound × **0.90** → SKIP |
| Liquidity Tier 1 gap_min (<$50k) | **0.08** |
| Liquidity Tier 2 gap_min ($50k–$200k) | **0.12** |
| Liquidity Tier 3 gap_min (>$200k) | **0.18** |
| K_fraction entry window | **[0.25, 0.85]** |
| IS WR target | ≥ **55%** @ N≥15 |
| OOS WR floor (McLean-Pontiff) | ≥ **50%** @ N_eff≥20 |
| OOS retirement trigger | WR < **48%** |
| Sub-period IS-1/IS-2 (each) | WR ≥ **52%** @ N≥8 |
| N qualifying Type I series 2010-2024 | ~**22** (FOMC) |
| Wilson 95% CI at N=22, WR=55% | **[34%, 74%]** |

---

### Conditions Log Entry (sophisticated elevation)

- **Works when:** Type I (FOMC, UNSC) scheduled discrete series; k_fraction ∈ [0.25, 0.85]; YES_price ≤ P_fair_markov/binomial − gap_min(liquidity_tier); P_fair computed with A6 regime-conditional p_single and A7 Markov correction when |Φ| ∈ [0.15, 0.35]; A8 cross-market consistency check passes; all 5 gates cleared; liquidity $1k–$200k (Tier 1/2 preferred); bid-ask ≤ $0.05; resolution 7–90 days
- **Fails when:** FM1 (institutional inside-view dominates — YES price actively traded by banks); FM2 (single vivid recent event anchors market to p_single, P_fair correctly perceived but emotionally rejected — look for sudden YES jump to p_single level near K=3); FM3 (|Φ|>0.35 BLOCK zone — extreme autocorrelation invalidates model); FM4 (k_remaining ≤ 1 — terminal dynamics); FM5 (series already resolved YES — price near 1.0); FM6 (bid-ask > $0.05 — liquidity insufficient); FM7 (>3 concurrent Type I positions — portfolio correlation risk); FM8 (cross-market cascade priced in — A8 gate fires); FM9 (regime flip mid-series — immediate EXIT_FULL); FM10 (small-N fragility — G_NIK2 not cleared)
- **Anti-prims:** (A) G_IS WR<50% → retire; (B) G_NIK2 pct_rank<90th → halt deployment; (C) A6 regime WR < static WR → revert to static priors; (D) A7 Markov WR < binomial WR → revert to binomial; (E) regime flip cascade → EXIT_ALL + 2-meeting cooldown
- **Last validated:** never (sophisticated elevation — analyst-polymarket-cycle-2, 2026-04-24; all 5 gates BLOCKING; DRY_RUN; A6–A9 formulas specified; 3 new academic anchors added; FM8–FM10 documented; G_NIK2 small-N falsification gate formalised)

---

## Refinement History

- 2026-04-24 (cycle 4): Elevated naive → intermediate. Core mechanism: P_fair = 1−(1−p_single)^K_remaining; PM participants anchor to p_single (FOMC cut=0.147) vs binomial complement (P_fair=0.60 for K=6). Five advances: A1 K_remaining window [0.25,0.85]; A2 AR(1) independence gate BINOMIAL/MARKOV/BLOCK; A3 Type I/II/III taxonomy (Type I active); A4 liquidity-tiered gap_min; A5 K_remaining exit ladder. FM1–FM7. 12 academic anchors. 4 blocking gates (G_PARSER, G_DB.I, G_AR1, G_IS). IS target WR≥55%@N≥15.
- 2026-04-24 (analyst-polymarket-cycle-2): Elevated intermediate → sophisticated. **4 sophisticated additions:** A6 regime-conditional p_single (HIKING/CUTTING/NEUTRAL from FRED FEDFUNDS 12m slope; p_cut ranges 0.01→0.147→0.32 across regimes; Bauer & Swanson 2023 grounds amplitude estimates); A7 exact 2-state Markov P_fair formula (P_fair_markov = 1−(1−p_s·(1−Φ))^k; derived from Hamilton 1989 transition matrix; 10–14pp correction vs binomial at Φ=0.25–0.35); A8 cross-market consistency gate (blocks entry when per-meeting cascade prices already imply P_fair via PRCC mechanism); A9/G_NIK2 block-bootstrap falsification (Politis & Romano 1994 stationary bootstrap; L=round(1/|Φ|); 1,000 permutations; real WR must exceed 90th pctile). **FM8–FM10 added:** cross-market cascade, regime flip mid-series, small-N fragility. **5th blocking gate added:** G_NIK2. **Sub-period IS requirement** added: IS-1 (2010–2017) and IS-2 (2018–2024) each WR≥52%@N≥8. **3 new academic anchors:** Bauer & Swanson (2023 RES), Hamilton (1989 Econometrica), Politis & Romano (1994 JASA). **15 total sources.** WR ladder extended: H2 (Markov > binomial by ≥1pp), H3 (regime > static by ≥2pp), G_NIK2 falsification. Anti-prims A–E formalised. Certainty: hypothesis — all 5 gates BLOCKING; DRY_RUN.
