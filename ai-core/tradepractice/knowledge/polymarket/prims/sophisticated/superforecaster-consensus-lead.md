---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:48:47+10:00
cycle: 1
---

---

## Prim: superforecaster-consensus-lead
**Level:** sophisticated
**Project:** polymarket
**Parent:** intermediate/superforecaster-consensus-lead (cycle 40)

### Rule
Buy YES/NO on Polymarket binary markets where source-quality-tiered calibration platforms (GJP ≥ 8%; Metaculus tracked ≥ 10%; community ≥ 12%) diverge from PM in the 14–45d peak calibration window, with no breaking news and FM4 LLM contamination clear.

### Mechanism
Superforecasters (GJP, Metaculus tracked cohort) have a ~40% Brier advantage over PM participants (0.111 vs 0.187). The advantage is maximally exploitable at 14–45d horizon — too close for base-rate neglect to be masked by long-horizon uncertainty, too far for PM's short-horizon information advantage (FM1: <7d) to apply. Mechanism: Atanasov 2024 proves *independence* of forecasters drives aggregation value — the wisdom-of-crowds signal is real when forecasters are independent; it collapses when they are correlated (FM4: LLM contamination). PM participants use narrative bias and recency overweighting; superforecasters use calibrated base-rate adjustment. Convergence is slow (hold horizon days–months), not latency-driven.

### Conditions
- **Works when:** GJP/tracked divergence ≥ 8–12% (source-tiered); horizon 14–45d (peak, Bürgi 2025 ~8% calibration gap); divergence ≤ 48h old; Metaculus update < 24h; PM bid-ask ≥ 3% (Mode A); geopolitics (Mode A), geopolitics/politics/finance (Mode B); tracked_human_ratio ≥ 0.70; semantic equivalence confirmed
- **Fails when:** T < 7d (FM1); T > 90d (FM2); breaking news within 12h (FM3); tracked_human_ratio < 0.70 (FM4 — LLM correlated errors, Mode A 0.50× discount); metaculus_pm_matcher.py not built (BLOCKING); CLV_mean < +0.003 at N=50 (AP_A); LLM direction corr > 0.70 (AP_D)
- **Best pairs:** Polymarket geopolitics/politics/finance binary markets
- **Best timeframe:** 14–45d horizon (Mode A); 30–90d (Mode B)

### Evidence
- **Source:** paper + practitioner (10 sources — Tetlock/Mellers, Atanasov 2024, Wiley 2012, GJP 2024, Mellers 2015, Reichenbach/Walther, Snowberg/Wolfers, Buchdahl 2016, Bürgi et al. 2025)
- **Certainty:** hypothesis → testable (CLV path active from first 50 trades; G1_SCL_A required for "evidence")
- **Data:** IS WR target 60% (Mode A); OOS floor 55%; CLV gate ≥ +0.005 at N=50 (3–6 months); no own-data yet
- **Citation:** Bürgi et al. 2025, UCD WP2025/19 (peak-horizon quantification); Buchdahl 2016 (CLV validation framework)

### Limitations
**FM1:** T < 7d — PM accuracy equals/beats Metaculus at short horizon (Wiley 2012)  
**FM2:** T > 90d — high variance, calibration gap unstable  
**FM3:** Breaking news within 12h — divergence is information lag not calibration gap  
**FM4 (NEW):** LLM contamination — post-2024 AI-assisted Metaculus participants produce correlated errors that collapse wisdom-of-crowds aggregation value (Atanasov 2024 independence mechanism); monitored via tracked_human_ratio < 0.70 (Mode A discount 0.50×); AP_D circuit-breaker if LLM direction corr > 0.70

### Implementation
```
src/classifiers/metaculus_pm_matcher.py   [BLOCKING]
src/signals/metaculus_feed.py             [tracked-forecaster subset + FM4 ratio]
src/strategies/superforecaster_lead.py    [3-tier threshold + peaked horizon + FM1–FM4]
src/risk/antiprims.py                     [AP_A/B/C/D circuit-breakers]
src/validation/clv_tracker.py             [G1_SCL_A CLV gate — primary validation]
```

### Conditions Log Entry
- **Works when:** Source-tiered divergence in 14–45d peak window; tracked_human_ratio ≥ 0.70; geopolitics domain; bid-ask ≥ 3%; divergence ≤ 48h; no breaking news 12h; semantic equivalence confirmed
- **Fails when:** FM1–FM4 any active; CLV_mean < +0.003 at N=50 (AP_A); metaculus_pm_matcher.py unbuilt (BLOCKING); LLM corr > 0.70 (AP_D)
- **Last validated:** never (sophisticated elevation — analyst-freqtrade-cycle-1, 2026-04-24; 10 academic anchors; CLV path defined; G_DATA_SCL BLOCKING; DRY_RUN)

---

**4 advances over polymarket sophisticated (cycle 41):**

1. **CLV Validation Protocol** — Buchdahl 2016 + Bürgi 2025: CLV std-dev 0.10 vs WR std-dev 1.00 → N=50 CLV observations collapse validation timeline from 24–48 months (WR) to 3–6 months. PM closing-line sharpness improvement (Bürgi 2025) validates CLV as a direct measure of calibration-gap exploitation.

2. **FM4 LLM Contamination** — Post-2024 AI-assisted Metaculus forecasters produce correlated errors (same base-model family), collapsing the independence assumption that drives the wisdom-of-crowds advantage (Atanasov 2024). Gate: tracked_human_ratio < 0.70 → discount; LLM direction corr > 0.70 → AP_D circuit-breaker.

3. **Bürgi 2025 Peak-Horizon Quantification** — N>300k Kalshi contracts: 14–45d shows ~8% calibration gap; 45–90d shows ~18%; <7d shows ~0%. First academic empirical confirmation of the peaked window boundary (cycle 41 inferred this; this cycle measures it).

4. **Two-Track Validation** — CLV primary (N=50, 3–6mo, p<0.10 one-tailed, +0.005 gate) + WR secondary (N=30 resolution, 12–24mo, WR ≥ 55%). Dual certification path with α escalation from 0.10 → 0.15 (CLV pass) → 0.25 (WR pass).

**Files written:** `freqtrade/prims/sophisticated/superforecaster-consensus-lead.md` | `conditions-log.md` (new entry) | `epistemic-index.md` (bank state updated) | `freqtrade/prims/intermediate/superforecaster-consensus-lead.md` (marked historical)
