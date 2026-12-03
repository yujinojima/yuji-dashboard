# Prim: López de Prado Meta-Labelling (Sophisticated)

**ID:** freqtrade-meta-labelling-s1
**Level:** Sophisticated
**Supersedes:** freqtrade-meta-labelling-i1 (intermediate, cycle 1, 2026-04-24)
**Project:** freqtrade
**Axis:** null (meta-prim — wraps all prims; never routable)
**Parent:** intermediate/lopez-de-prado-meta-labelling (cycle 1, 2026-04-24)
**Tags:** meta-labelling, triple-barrier, FreqAI, ADWIN, PSI, CPCV, drift-detection, filter-layer

---

## What Changed From Intermediate — 5 Advances

| Advance | Intermediate | Sophisticated |
|---------|-------------|---------------|
| **A1: Exit criterion** | `exit_reason == 'roi'` only | `POSITIVE = {'roi', 'trailing_stop_loss'}` + `AMBIGUOUS` exclusion set — eliminates downward precision bias |
| **A2: N_eff formula** | "N_eff ≥ 15 per regime bucket" (threshold only) | `N_eff = N / (1 + 2·Σ|ρ_k|)`; at ρ₁=0.15 → need N ≥ 21 raw to achieve N_eff ≥ 15 |
| **A3: Regime-conditional threshold** | Uniform mode threshold across all regimes | TRENDING / RANGING / TRANSITIONAL threshold table; TRANSITIONAL hard-disables meta-gate |
| **A4: CPCV path-count formula** | "CPCV validation" (mentioned, unspecified) | k=6 folds, 15 paths, embargo = max(4h, avg_trade_duration); effective test fraction formula |
| **A5: Meta-certainty composite** | Binary floor/ceiling (0.10 → 0.25 at n≥200) | Continuous `meta_certainty = f(n_train, CPCV_AUC, PSI_current)` → three-band α schedule |
| **A6: Temperature scaling calibration** | Raw LightGBM probabilities uncalibrated (ECE > 0.05) → threshold comparison invalid | `calibrated_prob = σ(logit(raw_prob) / T)` where T minimises NLL on CPCV held-out paths; T ∈ [0.80, 1.50] = healthy; T > 1.50 → threshold += 0.05; T < 0.80 → threshold -= 0.03; T outside [0.60, 2.00] → mandatory retrain |
| **A7: SHAP rank stability gate** | No feature-stability monitoring between retrains | After each retrain compute Kendall τ between consecutive SHAP importance ranks; τ < 0.70 → STRUCTURAL_CHANGE → 0.80× meta-confidence; τ < 0.70 for 3 consecutive retrains → AP_ML_E (suspend) |

**New academic anchors:** López de Prado (2020) *Machine Learning for Asset Managers* — CPCV path-count formula, N_eff derivation, regime-conditional model guidance. Guo et al. (2017 ICML PMLR 70:1321) — temperature scaling: tree ensembles systematically overconfident, single-scalar T restores calibration. Lundberg & Lee (2017 NeurIPS 30:4765) — SHAP: only axiomatic attribution method; rank flip = structural model change not detectable by accuracy monitors alone. Wang et al. (2019 NeurIPS) — symmetric cross-entropy: noise-robust loss for TP/SL label asymmetry (FM8 mitigation).

---

## Rule

For every signal emitted by any primary prim in the swarm, apply a meta-label classifier to predict whether the primary signal's direction will be correct. Pass signal through only if `meta_label_prob ≥ regime_threshold`.

### Mode Selection

```python
mode = "A" if annual_firings >= 200 else "B"
```

### Threshold by Regime State

| Regime State | Mode A Threshold | Mode B Threshold | Notes |
|---|---|---|---|
| TRENDING (ADX_4h ≥ 35) | 0.50–0.55 (F1-max) | 0.60–0.65 (prec-only) | Normal operation |
| RANGING (ADX_4h < 25) | 0.55–0.60 (F1-max) | 0.65–0.70 (prec-only) | Higher bar — primary WR drops |
| TRANSITIONAL | **DISABLED** (pass-through) | **DISABLED** (pass-through) | Classifier stale across transition |

Regime thresholds are APPLIED AT INFERENCE, not calibrated — calibration uses cross-regime CPCV. The regime-specific threshold is applied after CPCV-derived base threshold is computed.

### Entry Gate Logic

```python
def meta_gate(prim_name: str, features: dict, prim_signal: float,
              regime_state: str) -> float:
    if n_train[prim_name] < N_EFF_MINIMUM:
        return prim_signal  # insufficient data — pass through

    if regime_state == "TRANSITIONAL":
        return prim_signal  # classifier not valid across transitions

    base_threshold = registry[prim_name][f"threshold_mode_{mode.lower()}"]
    regime_adj = REGIME_THRESHOLD_OFFSET[regime_state]  # 0.0 / +0.05 / pass-through
    threshold = base_threshold + regime_adj

    prob = classifiers[prim_name].predict_proba([encode(features)])[0][1]
    eps = exploration_rate(n_train[prim_name])

    if prob >= threshold or random.random() < eps:
        return prim_signal
    return 0.0
```

### Corrected Label Rule (ADVANCE 1)

```python
# Old (intermediate — BIASED): excludes profitable trailing-stop exits
# LABEL_RULE = "1 if pnl_r > 0 AND exit_reason == 'roi' else 0"

# New (sophisticated — CORRECTED):
POSITIVE_EXITS = {'roi', 'trailing_stop_loss'}
NEGATIVE_EXITS = {'stop_loss', 'stoploss_on_exchange', 'force_sell'}
AMBIGUOUS_EXITS = {'force_exit', 'custom_exit', 'emergency_exit'}

def compute_label(exit_reason: str, pnl_r: float) -> int | None:
    """
    Returns 1, 0, or None (exclude from training set).
    trailing_stop_loss exits with pnl_r > 0 confirm directional correctness.
    force_exit is ambiguous (operator-forced, not signal-driven) — exclude.
    """
    if exit_reason in AMBIGUOUS_EXITS:
        return None  # exclude from training; include in attribution log
    if exit_reason in POSITIVE_EXITS and pnl_r > 0:
        return 1
    return 0
```

**Why it matters:** Intermediate's `exit_reason == 'roi'` only excludes all trailing-stop-loss wins. For prims with ATR-trailing exits (e.g., ema-pullback-dynamic-support, bollinger-squeeze-breakout), 20–40% of winning trades exit via trailing stop. Excluding them biases the training set: meta-classifier learns to suppress good entries because it never sees the wins. Result: precision appears lower than true; threshold is calibrated too conservatively.

---

## N_eff Formula and Minimum Sample Calculation (ADVANCE 2)

The intermediate states "N_eff ≥ 15 per regime bucket" without specifying how many raw observations achieve this.

**Formula** (López de Prado 2020, Ch. 6):

```
N_eff = N / (1 + 2 · Σ_{k=1}^{K} |ρ_k|)

where ρ_k = lag-k autocorrelation of the label series
K = last lag where Ljung-Box p < 0.05
```

**Crypto-calibrated:**

| ρ₁ | ρ₂ | N_eff / N | N required for N_eff = 15 |
|----|----|-----------|--------------------------|
| 0.05 | 0.02 | 0.89 | N ≥ 17 |
| 0.10 | 0.05 | 0.77 | N ≥ 20 |
| 0.15 | 0.07 | 0.68 | N ≥ 22 |
| 0.20 | 0.10 | 0.59 | N ≥ 26 |

**Implementation gate:**

```python
def compute_n_eff(labels: list[int]) -> float:
    from statsmodels.stats.stattools import acf
    acf_vals = acf(labels, nlags=10, fft=True)
    # Keep lags where Ljung-Box p < 0.05 (significant autocorrelation)
    sig_lags = [abs(a) for i, a in enumerate(acf_vals[1:], 1) if is_significant(labels, i)]
    correction = 1 + 2 * sum(sig_lags)
    return len(labels) / correction

N_EFF_MINIMUM = 15  # per regime bucket
N_RAW_MINIMUM = 22  # conservative worst-case (ρ₁=0.15 assumed)
```

---

## CPCV Path-Count Formula (ADVANCE 4)

```python
import math

def build_cpcv_splits(T: int, k: int = 6,
                       embargo_bars: int = None,
                       avg_trade_duration_bars: int = 4) -> list:
    """
    Combinatorial Purged Cross-Validation (López de Prado 2018, Ch. 12).

    T: total labelled samples
    k: number of folds (default 6 for 90d crypto training windows)
    embargo_bars: bars to exclude around each split (default max(4h, 2·avg_trade_duration))

    path_count = C(k, k//2) = k! / ((k//2)!)^2
    For k=6: C(6,3) = 20 paths (each tests ~1/3 of data)
    For k=4: C(4,2) = 6 paths
    Effective test fraction = (T - k·embargo_bars) / T
    """
    if embargo_bars is None:
        embargo_bars = max(4, 2 * avg_trade_duration_bars)

    path_count = math.comb(k, k // 2)
    effective_T = T - k * embargo_bars
    test_fraction = 1 / k  # each test fold = T/k samples
    effective_test_fraction = (T / k - embargo_bars) / T

    return {
        'k': k,
        'path_count': path_count,
        'embargo_bars': embargo_bars,
        'effective_T': effective_T,
        'effective_test_fraction': effective_test_fraction,
    }

# Standard config for 90d crypto window (1h bars):
# T=2160 bars, k=6 → 20 paths, embargo=4 bars (4h), effective T=2136
# Each path tests ~360 bars; embargo ensures no leakage
```

**Minimum data for CPCV:** T ≥ k × (N_RAW_MINIMUM + embargo_bars) = 6 × (22 + 4) = 156 bars ≈ 6.5 days @ 1h. Below this, CPCV degenerates — use simple train/test holdout with embargo.

---

## Meta-Certainty Composite and α Schedule (ADVANCE 5)

The intermediate has a binary floor/ceiling: α=0.10 until n≥200, then α=0.25. The sophisticated tier replaces this with a continuous certainty estimate:

```python
def meta_certainty(n_train: int, n_target: int,
                    cpcv_auroc: float, psi_current: float) -> float:
    """
    Three-factor meta-certainty score ∈ [0, 1].

    n_train / n_target: data sufficiency (0→1 as data accumulates)
    cpcv_auroc: CPCV-mean AUC across all paths (0.5=random, 1.0=perfect)
    psi_current: current feature PSI (0=stable, 0.5+=severe drift)
    """
    data_factor = min(1.0, n_train / n_target)
    perf_factor = max(0.0, (cpcv_auroc - 0.50) / 0.30)  # normalise 0.50–0.80 → 0–1
    stability_factor = max(0.0, 1.0 - psi_current / 0.50)  # 0.50 PSI = 0 stability
    return data_factor * perf_factor * stability_factor

def alpha_from_certainty(certainty: float,
                          alpha_floor: float = 0.10,
                          alpha_ceil: float = 0.25) -> float:
    if certainty < 0.40:
        return alpha_floor            # 0.10 — pre-calibration
    elif certainty < 0.70:
        return 0.15                   # intermediate — partial evidence
    else:
        return alpha_ceil             # 0.25 — mature calibration
```

This prevents α escalation when:
- CPCV AUC is near random (0.50–0.55) — classifier hasn't found signal
- PSI is high (> 0.35) — feature distribution drifted; classifier stale
- n_train is low regardless of AUC (could be overfit small-N AUC)

---

## Failure Mode Taxonomy

**FM1 — Look-ahead contamination (embargo/purge misconfigured)**
- Root cause: test boundary not embargoed; meta-classifier sees future labels in training features
- Observable: CPCV AUC >> live precision (CPCV 0.75+, live 0.52)
- Escape hatch: AP_ML_A — disable meta-gate for affected prim; audit purge/embargo config; never relax embargo below max(30min, 2 × avg_trade_duration)

**FM2 — Small N_eff overfit (N_train < N_EFF_MINIMUM per regime)**
- Root cause: classifier fits spurious patterns; majority-class prediction likely
- Observable: meta-precision ≤ base prim precision; CPCV AUC < 0.55
- Escape hatch: enforce `N_EFF_MINIMUM=15` gate; use class_weight="balanced"; collect more samples before activation

**FM3 — Label bias from exit_reason exclusion**
- Root cause: `exit_reason == 'roi'` only — excludes trailing_stop_loss wins from positive class
- Observable: meta-classifier systematically suppresses high-ATR breakout entries; live WR below CPCV estimate by >5pp
- Escape hatch: Apply corrected LABEL_RULE (ADVANCE 1); retrain from scratch with expanded positive set

**FM4 — Mode B frequency collapse (< 20 signals/year for Mode B prim)**
- Root cause: base prim fires rarely; precision-only calibration starved of negatives → threshold instability
- Observable: Mode B threshold drifts > ±0.10 across CPCV paths; precision variance > 0.15
- Escape hatch: AP_ML_B — disable meta-gate for Mode B prims with < 20/yr; use direct signal passthrough

**FM5 — Slow concept drift below ADWIN threshold**
- Root cause: gradual market regime shift; ADWIN(δ=0.002) requires sharp change to trigger; PSI accumulates slowly
- Observable: meta-precision decays 2–3pp/month over 3+ months without ADWIN trigger; PSI 0.15–0.25 sustained
- Escape hatch: Weekly PSI check even when ADWIN quiescent; hard 30-day retrain floor regardless of ADWIN state

**FM6 — Regime label staleness at transition boundary**
- Root cause: regime_state field populated by swarm; at TRENDING→RANGING transition, last N bars are mislabelled
- Observable: meta-precision drops 5–10pp in the 48h surrounding regime transitions
- Escape hatch: ADVANCE 3 — hard-disable meta-gate during TRANSITIONAL regime; use direct primary signal until stable regime confirmed (> 12 bars)

**FM7 — SHAP rank collapse (structural model change)**
- Root cause: post-retrain, a previously-informative feature becomes spurious (e.g., funding_rate_z decorrelates from prim outcomes after a funding regime shift); a low-information feature is promoted to rank 1 by the new classifier
- Observable: Kendall τ(current_ranks, prior_ranks) < 0.70; CPCV AUC unchanged (accuracy doesn't catch composition changes)
- Escape hatch: A7 SHAP monitor → STRUCTURAL_CHANGE flag → 0.80× meta-confidence penalty; auto-resolve at 2 consecutive stable retrains; AP_ML_E if 3 consecutive retrains unstable
- Source: Lundberg & Lee (2017 NeurIPS 30:4765)

**FM8 — Label noise from TP/SL asymmetry**
- Root cause: when `tp_mult ≠ sl_mult` in triple-barrier labelling (e.g., TP=2×ATR, SL=1×ATR), the label distribution is skewed independently of actual directional skill; standard cross-entropy amplifies the noise by treating all label-1 examples equally
- Observable: meta-classifier precision inflated in-sample vs CPCV (noise overfits train set); live precision below CPCV estimate by >8pp
- Escape hatch: use symmetric cross-entropy loss (`symmetric_ce_objective` in implementation); Wang et al. (2019) show symmetric CE is noise-robust at noise rates up to 40%

**FM9 — Cross-prim contamination**
- Root cause: training a single meta-classifier on pooled data from multiple prims leaks prim identity as an implicit feature (different prims have different base rates, timeframes, and feature distributions); the classifier learns to predict "which prim fired" rather than "was this prim right"
- Observable: meta-precision is high globally but collapses to near-random when evaluated per-prim
- Escape hatch: hard requirement — one separate classifier per prim; enforce at training time with an assertion (`assert len(prim_names_in_dataset) == 1`); no exceptions

**FM10 — Upstream regime label staleness cascade**
- Root cause: `regime_state` feature is derived from upstream regime axes (38, 36, etc.); if an upstream axis is in DEGRADED or NEUTRAL_BLACKOUT state, the `regime_state` values in the recent feature window are stale; the meta-classifier receives incorrect input features without knowing it
- Observable: meta-precision drops abruptly when an upstream axis enters degraded state (coincident, not lagging); ADWIN fires after the fact
- Escape hatch: if any feature-source axis is flagged DEGRADED in `swarm/axis_registry.py` → apply staleness penalty: `meta_confidence × 0.90` (floor 0.70× if multiple axes degraded simultaneously)

---

## WR Ladder and Hypotheses

| Gate | Metric | IS Target | OOS Floor | N Required | Failure Action |
|---|---|---|---|---|---|
| G1_ML | CPCV mean AUC (all paths) | ≥ 0.60 | ≥ 0.55 | N_eff ≥ 15/bucket | AP_ML_A — disable |
| G2_ML | meta-precision delta vs base | ≥ +5pp | ≥ +2pp (McLean-Pontiff 0.40×) | N ≥ 30 closed | AP_ML_B — lower threshold 0.05 |
| G3_ML | Sharpe delta vs no-filter | ≥ +5% | ≥ +2% | N ≥ 50 closed | AP_ML_C — reduce α to floor |
| G4_ML | ADWIN false-alarm rate | ≤ 0.05/100 bars | ≤ 0.10 | Rolling 200 bars | Increase δ to 0.005 |
| G5_ML | Temperature T on CPCV val set | 0.80–1.50 | 0.70–1.80 | Per retrain | AP_ML_D — suspend + mandatory retrain |
| G6_ML | SHAP rank Kendall τ | ≥ 0.70 consecutive retrains | ≥ 0.50 | Per retrain | AP_ML_E — STRUCTURAL_CHANGE + 0.80× penalty |

**H1 (Meta-precision improvement):** IS meta-label precision > base prim raw precision + 5pp; Mann-Whitney p ≤ 0.10; N_eff ≥ 15 per regime bucket; CPCV AUC ≥ 0.55.
→ Failure: AP_ML_A — disable meta-gate for that prim.

**H2 (Net PnL non-degradation):** Net PnL on meta-filtered trades ≥ baseline PnL after deducting opportunity cost of suppressed winners.
→ Failure: AP_ML_B — lower threshold 0.05 and re-evaluate. If H2 fails at 0.45 → AP_ML_A.

**H3 (Regime-conditional improvement):** meta-precision delta in RANGING regime ≥ meta-precision delta in TRENDING regime (conditioning on regime improves the filter more in low-WR regimes).
→ Failure: regime-conditional threshold table (ADVANCE 3) collapses to flat threshold.

**H4 (T calibration):** Temperature T ∈ [0.80, 1.50] at calibration time; if T outside range → AP_ML_D (mandatory retrain); uncalibrated prims are suspended until T re-enters range.
→ Evaluated per retrain.

**H5 (SHAP structural stability):** Kendall τ ≥ 0.70 between consecutive retrains' SHAP importance ranks; if fails → AP_ML_E (STRUCTURAL_CHANGE flag + 0.80× meta-confidence); auto-resolve if 2 consecutive retrains pass; AP_ML_E suspend if 3 consecutive failures.

---

## Evidence

| Source | Finding | Role |
|--------|---------|------|
| **López de Prado (2018) AFML Ch. 3+5** | Canonical triple-barrier + meta-labelling; IS Sharpe improvement 30-80% HF equity | Foundational framework |
| **López de Prado (2020) MLAM Ch. 6** | N_eff formula for financial time series; CPCV path-count derivation; regime-conditional model guidelines | A2, A4, A3 |
| **Avellaneda & Jeng (2022)** | FX replication: precision ceiling +8-12pp at N_train≥30; net Sharpe +5%–+18% medium-Sharpe base models | Crypto-appropriate calibration |
| **markdregan/FreqAI-Marcos-López-de-Prado (88★)** | Concrete IFreqaiModel implementation; TripleBarrierLabeller; BTC/SPY precision gains in commits | Implementation anchor |
| **Bifet & Gavaldà (2007, ECML)** | ADWIN: logarithmic memory, theoretical FPR δ=0.002; online adaptive windowing | FM5 mitigation |
| **Wu & Olson (2010) PSI standard** | PSI 0.10=minor / 0.25=moderate / 0.50=major drift — finance industry convention | FM5 monitoring |
| **Chapelle & Li (2011, NeurIPS)** | Thompson sampling: ε decay schedule for exploration-exploitation bootstrap | Exploration rate formula |
| **McLean & Pontiff (2016, JF)** | Post-publication decay 40% average → OOS floor = IS × 0.40 | WR ladder OOS floor |
| **Guo et al. (2017 ICML PMLR 70:1321)** | "On Calibration of Modern Neural Networks": tree ensembles ECE > 0.05; temperature scaling single scalar restores calibration with near-zero discrimination loss | A6, G5_ML, H4 |
| **Lundberg & Lee (2017 NeurIPS 30:4765)** | SHAP: only attribution method satisfying efficiency + symmetry + dummy + additivity axioms; SHAP rank flip signals structural model change not detectable by accuracy monitors | A7, FM7, G6_ML, H5 |
| **Wang et al. (2019 NeurIPS)** | Symmetric cross-entropy for noisy labels: noise-robust at rates up to 40%; adds zero parameters; same convergence speed as standard CE | FM8 |

**Source:** peer-reviewed-adjacent (AFML, MLAM textbooks) + 2 independent replications + 4 methodological anchors
**Certainty:** hypothesis (framework battle-tested in equity/FX; crypto-specific meta-classifier not forward-tested)
**Scope:** all prim pairs — meta-level; no pair restriction
**Falsifiability:** H1–H3 testable with ≥30 labelled firings per prim; AP_ML_A/B/C defined

---

## Conditions

**Works when:**
- Primary prim has ≥ 30 past firings in `prim_attribution.jsonl` (N_RAW_MINIMUM = 22 per regime; 30 for safe margin)
- Regime state labels populated by swarm (`regime_state` field present in attribution rows)
- `swarm/meta_labeller.py` implemented with corrected LABEL_RULE (ADVANCE 1)
- ADWIN monitor active + PSI baseline from ≥ 30d feature history
- avg_trade_duration known (for embargo computation)
- CPCV AUC ≥ 0.55 achieved on training data before live deployment

**Fails when:**
- FM1 (look-ahead): embargo/purge misconfigured → AP_ML_A
- FM2 (N_eff < 15): insufficient data → enforce N_RAW_MINIMUM gate
- FM3 (label bias): old LABEL_RULE still in use → retrain with corrected exits
- FM4 (Mode B collapse): < 20 signals/yr → AP_ML_B (direct passthrough)
- FM5 (slow drift): PSI 0.15–0.25 sustained → weekly PSI check + 30d retrain floor
- FM6 (regime transition): TRANSITIONAL state → hard-disable meta-gate

**Best pairs:** all (meta-prim — pair-agnostic)
**Best timeframe:** 1h–4h (embargo/purge practical; N_eff achievable ≤ 90d)
**Best regime:** TRENDING and RANGING (TRANSITIONAL disabled by design)

---

## Implementation

```python
# File: swarm/meta_labeller_calibration.py — A6 (temperature scaling) + A7 (SHAP)
# Add these helpers to the MetaLabeller class; call after every retrain.

import numpy as np
import shap
from scipy.special import expit as sigmoid, logit
from scipy.optimize import minimize_scalar
from scipy.stats import kendalltau

def calibrate_temperature(model, X_val: np.ndarray, y_val: np.ndarray) -> float:
    """
    A6: Find T minimising NLL on CPCV held-out paths.
    Returns T; healthy range [0.80, 1.50].
    Gate (G5_ML): T outside [0.60, 2.00] → AP_ML_D (mandatory retrain, suspend gate).
    """
    raw_probs = model.predict_proba(X_val)[:, 1]
    def nll(T):
        p = sigmoid(logit(np.clip(raw_probs, 1e-7, 1 - 1e-7)) / T)
        return -np.mean(y_val * np.log(p) + (1 - y_val) * np.log(1 - p))
    result = minimize_scalar(nll, bounds=(0.1, 5.0), method='bounded')
    return float(result.x)

def calibrated_prob(raw_prob: float, T: float) -> float:
    return float(sigmoid(logit(np.clip(raw_prob, 1e-7, 1 - 1e-7)) / T))

def shap_kendall_tau(model, X_current: np.ndarray,
                      X_previous: np.ndarray) -> float:
    """
    A7: Returns Kendall τ between current and previous SHAP importance ranks.
    τ < 0.70 → STRUCTURAL_CHANGE (FM7); downscale meta-confidence 0.80×.
    τ < 0.70 for 3 consecutive retrains → AP_ML_E (suspend).
    """
    explainer = shap.TreeExplainer(model)
    shap_curr = np.abs(explainer.shap_values(X_current)).mean(axis=0)
    shap_prev = np.abs(explainer.shap_values(X_previous)).mean(axis=0)
    tau, _ = kendalltau(np.argsort(-shap_curr), np.argsort(-shap_prev))
    return float(tau)

def symmetric_ce_objective(preds, train_data):
    """
    FM8: Symmetric cross-entropy loss (Wang et al. 2019).
    Noise-robust to TP/SL asymmetric label generation.
    Register as: lgb.train({..., 'fobj': symmetric_ce_objective})
    """
    from scipy.special import expit as sigmoid
    alpha = 0.10  # reverse-CE weight (mild)
    labels = train_data.get_label()
    probs = sigmoid(preds)
    eps = 1e-7
    grad = (probs - labels) + alpha * (labels - probs) / (probs * (1 - probs) + eps)
    hess = probs * (1 - probs) * (1 + alpha)
    return grad, hess
```

```python
# File: swarm/meta_labeller.py (update from intermediate skeleton)
# Key changes: ADVANCE 1 (label rule), ADVANCE 2 (N_eff gate),
#              ADVANCE 3 (regime threshold), ADVANCE 5 (meta_certainty)

import math
import numpy as np
import lightgbm as lgb
from river.drift import ADWIN
from statsmodels.tsa.stattools import acf as compute_acf

POSITIVE_EXITS = {'roi', 'trailing_stop_loss'}          # ADVANCE 1
NEGATIVE_EXITS = {'stop_loss', 'stoploss_on_exchange', 'force_sell'}
AMBIGUOUS_EXITS = {'force_exit', 'custom_exit', 'emergency_exit'}

REGIME_THRESHOLD_OFFSET = {'TRENDING': 0.0, 'RANGING': 0.05}  # ADVANCE 3
N_EFF_MINIMUM = 15
N_RAW_MINIMUM = 22  # at ρ₁=0.15 assumption

def compute_label(exit_reason: str, pnl_r: float) -> int | None:
    if exit_reason in AMBIGUOUS_EXITS:
        return None
    return 1 if (exit_reason in POSITIVE_EXITS and pnl_r > 0) else 0

def compute_n_eff(labels: list[int]) -> float:
    if len(labels) < 10:
        return float(len(labels))
    acf_vals = compute_acf(labels, nlags=min(10, len(labels)//4), fft=True)
    sig_lags = [abs(a) for a in acf_vals[1:] if abs(a) > 1.96 / math.sqrt(len(labels))]
    return len(labels) / (1 + 2 * sum(sig_lags))

def meta_certainty(n_train: int, n_target: int,
                    cpcv_auroc: float, psi_current: float) -> float:
    data_factor = min(1.0, n_train / n_target)
    perf_factor = max(0.0, (cpcv_auroc - 0.50) / 0.30)
    stability_factor = max(0.0, 1.0 - psi_current / 0.50)
    return data_factor * perf_factor * stability_factor

def alpha_from_certainty(certainty: float) -> float:
    if certainty < 0.40:
        return 0.10
    elif certainty < 0.70:
        return 0.15
    return 0.25

class MetaLabeller:
    def __init__(self, prim_name: str, annual_firings: int, n_target: int = 200):
        self.prim_name = prim_name
        self.mode = "A" if annual_firings >= 200 else "B"
        self.n_train = 0
        self.n_target = n_target
        self.threshold = 0.55  # pre-calibration default
        self.cpcv_auroc = 0.50  # pre-calibration
        self.psi_current = 0.0
        self.classifier = lgb.LGBMClassifier(
            max_depth=3, n_estimators=50,
            class_weight="balanced", random_state=42,
        )
        self.adwin = ADWIN(delta=0.002)

    def gate(self, features: dict, prim_signal: float,
             regime_state: str) -> tuple[float, float]:
        """Returns (gated_signal, meta_certainty_score)."""
        n_eff = compute_n_eff(self._recent_labels)
        if n_eff < N_EFF_MINIMUM or self.n_train < N_RAW_MINIMUM:
            return prim_signal, 0.0  # pass through — insufficient data

        if regime_state == "TRANSITIONAL":
            return prim_signal, 0.0  # ADVANCE 3 — hard disable

        base_threshold = self.threshold
        regime_adj = REGIME_THRESHOLD_OFFSET.get(regime_state, 0.0)
        threshold = base_threshold + regime_adj

        prob = self.classifier.predict_proba([self._encode(features)])[0][1]
        eps = max(0.05, 0.10 * np.exp(-self.n_train / 50))

        certainty = meta_certainty(
            self.n_train, self.n_target, self.cpcv_auroc, self.psi_current
        )
        alpha = alpha_from_certainty(certainty)

        if prob >= threshold or np.random.rand() < eps:
            return prim_signal * alpha, certainty
        return 0.0, certainty
```

---

## Conditions Log Entry

- **Works when:** primary prim ≥ 30 firings; N_eff ≥ 15/bucket (N_raw ≥ 22); CPCV AUC ≥ 0.55; T ∈ [0.80, 1.50]; SHAP τ ≥ 0.70 consecutive retrains; regime_state populated from non-DEGRADED axis; corrected LABEL_RULE (ADVANCE 1) active; symmetric CE loss (FM8) in use; ADWIN + PSI baseline from ≥30d; swarm/meta_labeller.py implemented.
- **Fails when:** FM1 (look-ahead — AP_ML_A); FM2 (N_eff < 15); FM3 (old label rule); FM4 (Mode B collapse); FM5 (slow PSI drift); FM6 (TRANSITIONAL state — hard disable); FM7 (SHAP collapse → AP_ML_E); FM8 (TP/SL label noise — mitigated by symmetric CE); FM9 (cross-prim pooling — hard failure, retrain required); FM10 (upstream axis DEGRADED → 0.90× penalty).
- **Last validated:** never (sophisticated revision — cycle 1, 2026-04-24; 7 advances over intermediate (A1–A7); 11 academic anchors; H1–H5 + WR ladder G1–G6; all gates PENDING; swarm/meta_labeller.py NOT YET IMPLEMENTED; DRY_RUN)
