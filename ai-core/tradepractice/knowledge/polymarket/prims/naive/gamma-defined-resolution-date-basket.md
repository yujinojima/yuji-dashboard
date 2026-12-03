# Prim: Gamma-Defined Resolution-Date Basket

**Level:** Naive
**Project:** Polymarket
**Parent:** none (new prim class — portfolio-construction binary convexity)
**Cycle:** analyst-polymarket-cycle-2 (2026-04-24)

---

## Rule

Build a delta-neutral basket of ≥8 PM binary markets (mid ∈ [0.30, 0.70], days-to-resolution ∈ [1, 7], pairwise outcome-ρ < 0.20); weight long-YES and long-NO positions to minimize aggregate portfolio delta ≈ 0; hold all legs to resolution; collect E[|resolution − entry_mid|] − fees per position.

---

## Mechanism

PM binary markets near resolution with mid ∈ [0.30, 0.70] carry embedded convexity: resolution moves price from ~0.5 to exactly 0 or 1 (a ±50pp discrete jump). In traditional derivatives this is gamma. PM has no options layer — gamma-equivalent exposure is only accessible via basket construction.

A delta-neutral basket makes this convexity **path-independent**: directional outcomes cancel across legs; every position contributes |resolution − entry_mid| to P&L regardless of which way it resolves. Expected value per position = E[|X − entry_mid|] − fees. For mid ≈ 0.50, gross convexity ≈ 50pp per position; net after PM fees (~0.5–2pp/trade) ≈ 48–49pp. The edge compounds across a portfolio of N uncorrelated positions.

The edge is not from mispricing — it exists because PM has no mechanism to sell convexity directly. Basket construction creates synthetic gamma that retail PM participants cannot manufacture or arb away.

**Agent behaviour:** Different crowds hold YES and NO on each individual market; no participant maintains a joint delta book across uncorrelated markets. The basket constructor is the sole participant with a portfolio-level convexity view. Whale entry on one leg does not affect other legs' convexity.

---

## Conditions

- **Works when:** ≥8 qualifying markets simultaneously available (mid ∈ [0.30, 0.70] × [1, 7d resolution] × pairwise ρ < 0.20); PM fees < expected convexity per position; basket outcomes are genuinely independent
- **Fails when:** correlated macro event (election night cascade, pandemic shock) hits multiple basket markets simultaneously — ρ spikes, delta-neutrality breaks (FM1); fee structure erodes expected convexity below the fee floor (FM2); too few qualifying markets prevent basket formation (FM3); mids drift significantly between rebalances creating residual delta exposure (FM4)
- **Best market selection:** mix outcome clusters — sports + geopolitics + science + crypto events; never >3 markets from same event cluster
- **Best timeframe:** 1–7d holding window (resolution-driven); daily delta rebalance as mids shift

---

## Evidence

- **Source:** paper analogy + research note
- **Certainty:** hypothesis
- **Data:** E[|X − 0.50|] for X ∼ Bernoulli(0.5) = 0.50 (exact math); PM fees ≈ 0.5–2pp round-trip; estimated net edge per qualifying position ≈ 3–8pp on basket notional (research note score 35/50: Edge 6, Cap 8, Evi 7, Impl 6, Moat 8)
- **Citation:**
  - Augenblick & Rabin (2021) *Journal of Economic Theory* — "Belief Movement, Uncertainty Reduction, and Rational Updating"; PM belief volatility patterns, near-resolution clustering behaviour
  - Black-Scholes gamma theory (canonical): delta-neutral basket → long realized variance
  - Research note: `knowledge/raw-research/polymarket-native/2026-04-24.md` (Candidate 6)

---

## Failure Modes

**FM1 — Macro Cascade Correlation:**
A single macro event (election result, major geopolitical shock) simultaneously triggers resolution-direction clarity on multiple basket markets → realized pairwise ρ spikes above 0.20 assumption. Delta-neutral weights built on low-ρ prior become wrong ex-post. Mitigation at this tier: unknown.

**FM2 — Fee Threshold Breach:**
PM changes fee structure (e.g., introduces maker fees, raises taker fee). Expected convexity per position falls below fees. Mitigation: monitor PM fee structure; compute net-convexity floor before each basket entry.

**FM3 — Basket Formation Failure:**
At any given snapshot, too few markets qualify (mid ∈ [0.30, 0.70] × [1, 7d] × pairwise ρ < 0.20). If fewer than 8 qualify, basket cannot be formed. Mitigation: unknown at naive tier (frequency unknown — needs historical data).

**FM4 — Delta Drift:**
Mids shift intraday; a basket delta-neutral at entry may have residual delta by hour 2. Continuous rebalancing is not feasible at PM tx cost. Daily rebalance leaves 12–24h windows of delta exposure.

---

## Limitations

1. **No backtest.** E[edge] is theoretical; PM historical data needed to verify (a) near-0.5 clustering pre-resolution, (b) basket-qualification frequency, (c) fee profile at basket scale.
2. **LP solver required.** Delta-neutral weighting across 8+ legs needs an optimization step — more complex than single-market entry. No public PM implementation documented.
3. **Correlation structure is estimated.** Pairwise ρ of binary outcomes across PM markets is not publicly documented; cross-cluster ρ < 0.05 assumed but unvalidated.
4. **Frequency unknown.** How often ≥8 uncorrelated markets simultaneously qualify is unknown. Could be always, or rare.
5. **Delta computation uses a simplification.** Binary call delta ≈ 2×mid − 1 is a naive approximation; actual delta depends on the full probability distribution and liquidity.

---

## Implementation Sketch

```python
from scipy.optimize import linprog
import numpy as np

def build_gamma_basket(
    markets: list[dict],          # [{id, mid, days_to_resolution, category}]
    min_basket_size: int = 8,
    max_mid: float = 0.70,
    min_mid: float = 0.30,
    max_days: int = 7,
    max_pairwise_rho: float = 0.20,
) -> dict | None:
    """
    Filter markets, estimate pairwise ρ from outcome clusters,
    solve LP for delta-neutral weights.
    Returns basket or None if cannot form ≥ min_basket_size.
    """
    # Step 1: Filter qualifying markets
    qualifying = [
        m for m in markets
        if min_mid <= m["mid"] <= max_mid
        and 1 <= m["days_to_resolution"] <= max_days
    ]
    if len(qualifying) < min_basket_size:
        return None

    # Step 2: Estimate pairwise ρ (prior: same cluster = 0.80, cross = 0.05)
    CLUSTER_CATEGORIES = {"sports", "science", "crypto"}  # low intra-ρ clusters
    selected = []
    for m in qualifying:
        # Greedy: add if pairwise ρ < threshold with all already selected
        rho_ok = all(
            (0.80 if m["category"] == s["category"] else 0.05) < max_pairwise_rho
            for s in selected
        )
        if rho_ok:
            selected.append(m)
        if len(selected) >= min_basket_size * 2:
            break

    if len(selected) < min_basket_size:
        return None

    # Step 3: Solve LP for delta-neutral weights
    # delta_i = 2*mid_i - 1 (binary call delta approximation)
    deltas = np.array([2 * m["mid"] - 1 for m in selected])
    n = len(selected)

    # Minimize -sum(w_i * |mid_i - 0.5|) subject to sum(w_i * delta_i) = 0, w_i >= 0
    # Approximation: LP on w_i; delta-neutral equality as constraint
    c = -np.abs(np.array([m["mid"] - 0.5 for m in selected]))  # maximize convexity
    A_eq = [deltas]
    b_eq = [0.0]
    bounds = [(0.01, 0.30)] * n  # min 1%, max 30% per leg

    result = linprog(c, A_eq=A_eq, b_eq=b_eq, bounds=bounds, method="highs")

    if not result.success:
        return None

    return {
        "markets": selected,
        "weights": result.x,
        "expected_convexity_pp": float(-result.fun * 100),
        "basket_delta": float(np.dot(result.x, deltas)),
    }
```

---

## Conditions Log Entry

- **Works when:** ≥8 uncorrelated PM binaries in [0.30, 0.70] × [1, 7d]; delta-neutral basket achievable via LP; PM fees < expected convexity per position (~2pp threshold); outcome clusters are genuinely independent
- **Fails when:** macro cascade (FM1); fee breach (FM2); basket formation failure (FM3); delta drift uncorrected (FM4)
- **Last validated:** never (new naive prim — analyst-polymarket-cycle-2, 2026-04-24; theory-only; DRY_RUN pending)
