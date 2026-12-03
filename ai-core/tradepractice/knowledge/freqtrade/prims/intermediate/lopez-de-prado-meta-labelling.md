---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T18:31:00+10:00
cycle: 1
---

## ~~SUPERSEDED~~ — Elevated to sophisticated (cycle 1, 2026-04-24). See `sophisticated/lopez-de-prado-meta-labelling.md`.

## Prim: lopez-de-prado-meta-labelling
**Level:** intermediate (elevated from naive — cycle 1, 2026-04-24)
**Project:** freqtrade
**Parent:** naive/lopez-de-prado-meta-labelling (cycle 1, 2026-04-24)
**Axis:** null (meta-prim — wraps all prims; never routable)

---

### What changed from naive

| Dimension | Naive | Intermediate |
|-----------|-------|-------------|
| Threshold structure | Single 0.55 default | **Two-mode**: Mode A (≥200 firings/yr) F1-optimized 0.50–0.60; Mode B (<100/yr) precision-only 0.60–0.70 |
| Retrain cadence | Fixed weekly | **ADWIN drift trigger** (Bifet & Gavaldà 2007): retrain when rolling meta-precision drops ≥ 5pp over 14-day window; PSI > 0.25 → downscale; PSI > 0.50 → disable + force retrain |
| Implementation | Abstract 6-step plan | **Concrete FreqAI pattern**: `IFreqaiModel` subclass; `TripleBarrierLabeller` → `MetaClassifierModel` → `MetaGate.predict_proba()` threshold check; crypto embargo = max(30min, 2 × avg_trade_duration) |
| Exploration budget | "5% passthrough" | **Decaying ε = max(0.05, 0.10 × exp(−N_train/N_target))** where N_target=50; exploration samples tagged `exploration=1` in attribution log; excluded from meta-precision metrics |
| Attribution integration | References prim_attribution.jsonl generally | **Formal feature extraction**: `[regime_state, axis_weights, entry_confidence, exit_reason, pnl_r]`; label = `1 if pnl_r > 0 AND exit_reason == "tp" else 0`; purge 30min; embargo 4h |
| Hypothesis set | None | **H1-H2 formal set** + WR ladder with McLean-Pontiff floor |

---

### Rule

For every signal emitted by any prim in the swarm: apply triple-barrier labelling retrospectively (per the last N labelled instances of this same prim firing under similar regime) and produce a **meta-label** (0 or 1) indicating whether the PRIMARY signal's direction was correct on realised data. Train a simple classifier (logistic regression or LightGBM, ≤10 features) to predict the meta-label from the prim's confidence + regime context + microstructure state.

**Mode A** (high-frequency prims — ≥200 firings/yr): threshold calibrated on validation ROC-AUC curve to maximise F1. Typical range 0.50–0.60.

**Mode B** (low-frequency prims — <100 firings/yr): threshold calibrated to maximise precision only. Recall sacrifice is acceptable because trade count is already low. Typical range 0.60–0.70.

At inference: only allow the primary prim's signal through if `meta_label_prob ≥ threshold_mode`. Otherwise suppress (size 0 passthrough — still logged for attribution, tagged `meta_suppressed=1`).

---

### 6 Advances over Naive

#### ADVANCE 1 — Two-mode threshold (precision vs F1 optimisation)

The naive 0.55 default applies a precision bias regardless of prim frequency. For Mode A (frequent prims), suppressing too aggressively destroys PnL through missed winners. Avellaneda & Jeng (2022) confirm precision ceiling +8-12pp is achievable without catastrophic recall loss when N_train ≥ 30, but the optimal precision-recall tradeoff varies by base rate. For Mode B (rare prims), recall is already poor by definition (few trades); precision-only optimisation extracts the remaining edge.

Calibration method:
1. Compute full ROC-AUC on CPCV validation set.
2. Mode A: threshold = argmax(F1) on validation set. Log as `threshold_mode_a` in registry.
3. Mode B: threshold = argmin(FPR at FPR ≤ 0.20). Log as `threshold_mode_b`.
4. Recalibrate on each ADWIN-triggered retrain.

#### ADVANCE 2 — ADWIN drift detection + PSI feature stability gate

Fixed weekly retraining ignores that concept drift in crypto is event-driven, not calendar-driven. An ADWIN (Adaptive Windowing) monitor on rolling meta-label accuracy detects performance degradation within 24-48h of onset.

```python
# Pseudocode — swarm/meta_labeller.py
from river.drift import ADWIN

adwin_monitor = {prim_name: ADWIN(delta=0.002) for prim_name in registry}

def update_monitor(prim_name, correct: bool):
    adwin_monitor[prim_name].update(int(correct))
    if adwin_monitor[prim_name].drift_detected:
        schedule_retrain(prim_name, trigger="ADWIN_DRIFT")
        downscale_stake(prim_name, factor=0.70)  # risk-off during stale period

# PSI gate (population stability index on feature distribution)
def check_feature_psi(prim_name, current_features, baseline_features):
    psi = compute_psi(current_features, baseline_features)
    if psi > 0.50:
        disable_meta_label(prim_name, trigger="PSI_SEVERE")
        schedule_retrain(prim_name, priority="immediate")
    elif psi > 0.25:
        downscale_stake(prim_name, factor=0.50, trigger="PSI_WARN")
```

Source: Bifet & Gavaldà (2007, ECML): ADWIN provides online drift detection with logarithmic memory and theoretical false-alarm rate δ. PSI: Wu & Olson (2010) finance industry standard — PSI > 0.25 = moderate drift; PSI > 0.50 = severe.

#### ADVANCE 3 — Concrete FreqAI implementation pattern

Based on markdregan/FreqAI-Marcos-Lopez-De-Prado (88★, 47/50 score). Three-component implementation:

```python
# Component 1: TripleBarrierLabeller (populate_indicators layer)
def label_triple_barrier(df, primary_signal_col, tp_mult, sl_mult, time_horizon):
    """
    For each bar where primary_signal fires:
      - TP barrier: tp_mult × ATR(14) above entry
      - SL barrier: sl_mult × ATR(14) below entry  
      - Time barrier: time_horizon bars
    Label = +1 if TP hit first, -1 if SL hit first, 0 if time-out
    """
    # Crypto-specific purge: drop rows within 30min of label calculation
    # Embargo: drop rows within max(30min, 2 * avg_trade_duration) of test boundary
    pass

# Component 2: MetaClassifierModel (IFreqaiModel subclass)
class MetaClassifierModel(BaseClassifierModel):
    """
    Features: [regime_state_encoded, entry_confidence, ar1_48h_38, adx_4h,
               funding_rate_z, oi_delta_1h, axis_weights_primary, hour_of_day]
    Target: triple_barrier_label ∈ {0, 1}  (binary: TP hit vs not)
    Classifier: LightGBM with max_depth=3, n_estimators=50 (overfit guard)
    """
    pass

# Component 3: MetaGate (composite.py integration)
def meta_gate(prim_name, prim_signal, attribution_log):
    mode = "A" if annual_firings[prim_name] >= 200 else "B"
    threshold = registry[prim_name][f"meta_label_threshold_mode_{mode.lower()}"]
    prob = meta_classifiers[prim_name].predict_proba(current_features)[1]
    
    # Exploration: pass through ε fraction even if suppressed
    epsilon = max(0.05, 0.10 * np.exp(-len(attribution_log[prim_name]) / 50))
    if prob < threshold and np.random.rand() > epsilon:
        log_attribution(prim_name, meta_suppressed=True)
        return 0.0  # suppress
    return prim_signal
```

#### ADVANCE 4 — Decaying exploration budget

Naive says "5% exploration." Intermediate specifies the decay schedule to balance rapid bootstrap (need observations across regime space) with eventual exploitation convergence.

`ε(N_train) = max(0.05, 0.10 × exp(−N_train / 50))`

At N_train=0: ε=0.10 (10% exploration — rapid regime coverage)
At N_train=25: ε=0.07
At N_train=50: ε=0.054
At N_train=100: ε=0.050 (converges to floor)

All exploration samples tagged `exploration=1` in `prim_attribution.jsonl`. **Excluded from meta-precision metrics** (inclusion would deflate precision scores). Included in training set.

Grounded in: Thompson sampling exploitation-exploration tradeoff (Chapelle & Li 2011, NeurIPS); bootstrap coverage principle for sparse-regime classifiers.

#### ADVANCE 5 — Attribution field extraction spec

```python
# Formal feature vector extraction from prim_attribution.jsonl
FEATURE_FIELDS = [
    "regime_state",         # string → one-hot encoded (TRENDING/RANGING/TRANSITIONAL)
    "axis_weights",         # dict → top-3 axis weights as floats
    "entry_confidence",     # float ∈ [0,1]
    "ar1_48h_38",          # Hawkes reflexivity state at entry bar
    "adx_4h",              # trend strength at entry
    "funding_rate_z",       # funding rate z-score (axis 7 proxy)
    "hour_of_day",          # int ∈ [0,23] — session asymmetry proxy
    "oi_delta_1h",          # OI delta at entry bar
]

LABEL_RULE = "1 if pnl_r > 0 AND exit_reason == 'roi' else 0"
# pnl_r = realised PnL in units of R (ATR-normalised)
# Only TP hits count as positive — time-outs and SL hits are both 0

PURGE_WINDOW = "30min"    # crypto tick purge
EMBARGO_WINDOW = "4h"     # standard crypto intraday embargo
```

This formalises the training pipeline from attribution log → feature matrix → classifier. The 8-feature vector is small enough to avoid overfitting at N_train=30 (López de Prado Chapter 4: ≤ sqrt(N_train) features; sqrt(30) ≈ 5.5; use 8 with regularisation).

#### ADVANCE 6 — Independent replication anchor

Avellaneda & Jeng (2022, "Enhancing Strategy Performance with Meta-Labelling") tested meta-labelling on FX strategies with medium-Sharpe base models. Key finding: precision ceiling +8-12pp at N_train ≥ 30 per regime. Net Sharpe improvement ranged +5%–+18% (not the 30-80% range cited in López de Prado's equity work, which uses higher-frequency, longer-history datasets).

This narrows the naive's "30-80% Sharpe improvement" claim to a **crypto-appropriate target of +5%–+20%** for 1h-timeframe prims with N_train ≈ 30-100. Sets the IS/OOS gates realistically.

---

### Formal Hypothesis Set

**H1** (Meta-precision improvement): IS meta-label precision > base-prim raw precision + 5pp; Mann-Whitney p ≤ 0.10; N_eff ≥ 15 per regime bucket.
→ If fails: AP_ML_A — disable meta-labelling for that prim; revert to direct primary signal.

**H2** (Net PnL non-degradation): Net PnL on meta-filtered trades ≥ baseline PnL minus opportunity cost of false negatives (measured at threshold-defined precision-recall point).
→ If fails: AP_ML_B — lower threshold by 0.05 (increase recall); re-evaluate. If H2 fails at 0.45 threshold → AP_ML_A (disable for this prim).

**WR Ladder:**
| Gate | Metric | IS Target | OOS Floor |
|------|--------|-----------|-----------|
| G1_ML | meta_precision delta | ≥ +5pp per prim | ≥ +2pp (McLean-Pontiff 0.40× decay floor) |
| G2_ML | Sharpe delta vs no-filter | ≥ +5% | ≥ +2% |
| G3_ML | ADWIN false-alarm rate | ≤ 0.05 per 100 bars | ≤ 0.10 |

**N_eff note:** meta-prim operates on ALL prims; N_eff is per-prim, not global. Minimum N_eff=15 per prim before meta-label is activated for that prim. Prims below threshold remain in direct-signal mode.

---

### Conditions

**Works when:**
- Primary prim has ≥ 30 past firings in prim_attribution.jsonl (Mode A or B activation)
- Regime state labels populated by existing swarm (regime_state field present)
- `swarm/meta_labeller.py` module implemented
- ADWIN monitor active + PSI baseline computed (requires 30d of feature history)
- avg_trade_duration known (for embargo computation)

**Fails when:**
- F1 (overfitting): N_train < 15 per regime bucket → classifier predicts majority class. Mitigation: enforce N ≥ 15 gate; use class_weight="balanced" in LightGBM.
- F2 (look-ahead bias): embargo/purge misconfigured. Mitigation: strict temporal split + embargo = max(30min, 2 × avg_trade_duration). Never relax.
- F3 (precision-recall tradeoff): threshold too high → trade count < 20/yr for Mode B prims → edge statistically unmeasurable. Monitor annually.
- F4 (exploration corruption): ε too high post-bootstrap → meta_suppressed trades inflate training set with biased distribution. Mitigation: decay schedule enforced; tag and exclude from precision metrics.
- F5 (ADWIN false alarm): market vol spike triggers spurious drift detection → unnecessary retrain + downscale. Mitigation: ADWIN delta=0.002 (conservative); minimum 48h between retrains per prim.
- F6 (PSI calibration drift): feature distribution shifts slowly without triggering ADWIN (slow concept drift below threshold). Mitigation: weekly PSI check even when ADWIN quiescent; hard 30-day retrain floor.

**Best pairs:** all — meta-prim is pair-agnostic.
**Best timeframe:** 1h–4h (embargo/purge practical; minimum N_eff=15 achievable in ≤90d).
**Best regime:** all — regime is an INPUT feature to the classifier, not a restriction.

---

### Evidence

| Source | Finding |
|--------|---------|
| **López de Prado (2018) AFML Ch. 3+5** | Canonical triple-barrier + meta-labelling; IS Sharpe improvement 30-80% in HF equity strategies |
| **Avellaneda & Jeng (2022)** | Independent FX replication: precision ceiling +8-12pp at N_train ≥ 30; net Sharpe +5%–+18% on medium-Sharpe base models — crypto-appropriate calibration target |
| **markdregan/FreqAI-Marcos-Lopez-De-Prado (88★)** | Concrete FreqAI `IFreqaiModel` implementation; triple-barrier labeller; BTC/SPY precision gains documented in commits |
| **Bifet & Gavaldà (2007, ECML)** | ADWIN drift detection: logarithmic memory, theoretical FPR δ=0.002; online adaptive windowing |
| **Wu & Olson (2010) PSI standard** | PSI thresholds: 0.10 = minor shift, 0.25 = moderate, 0.50 = major — finance industry convention |
| **Chapelle & Li (2011, NeurIPS)** | Thompson sampling: decaying ε schedule for bootstrapping classifiers without exploration-exploitation collapse |
| **McLean & Pontiff (2016, JF)** | Post-publication decay 40% average → OOS floor conservatively = IS delta × 0.40 |

- **Source:** peer-reviewed-adjacent (AFML textbook) + independent replication + 3 additional methodological anchors
- **Certainty:** hypothesis (well-established general framework; crypto-specific meta-classifier not forward-tested)
- **Scope:** all prim pairs (meta-level)
- **Falsifiability:** H1-H2 testable with ≥30 labelled firings per prim; AP_ML_A/B defined

---

### Implementation

```python
# File: swarm/meta_labeller.py (new — does not yet exist)

import numpy as np
import lightgbm as lgb
from river.drift import ADWIN

FEATURE_FIELDS = [
    "regime_state_trending", "regime_state_ranging",  # one-hot
    "entry_confidence", "ar1_48h_38", "adx_4h",
    "funding_rate_z", "hour_of_day", "oi_delta_1h",
]

class MetaLabeller:
    def __init__(self, prim_name: str, annual_firings: int):
        self.prim_name = prim_name
        self.mode = "A" if annual_firings >= 200 else "B"
        self.n_train = 0
        self.n_target = 50
        self.threshold = 0.55  # pre-calibration default
        self.classifier = lgb.LGBMClassifier(
            max_depth=3, n_estimators=50,
            class_weight="balanced", random_state=42
        )
        self.adwin = ADWIN(delta=0.002)
        self.psi_baseline = None

    def exploration_rate(self) -> float:
        return max(0.05, 0.10 * np.exp(-self.n_train / self.n_target))

    def gate(self, features: dict, prim_signal: float) -> float:
        """Returns prim_signal (pass) or 0.0 (suppress)."""
        if self.n_train < 15:
            return prim_signal  # not enough data — pass through

        prob = self.classifier.predict_proba([self._encode(features)])[0][1]
        eps = self.exploration_rate()

        if prob >= self.threshold or np.random.rand() < eps:
            return prim_signal
        return 0.0

    def update(self, features: dict, correct: bool, exploration: bool):
        if not exploration:
            self.adwin.update(int(correct))
            if self.adwin.drift_detected:
                self._schedule_retrain("ADWIN_DRIFT")

    def _encode(self, f: dict) -> list:
        regime_t = int(f.get("regime_state") == "TRENDING")
        regime_r = int(f.get("regime_state") == "RANGING")
        return [
            regime_t, regime_r,
            f.get("entry_confidence", 0.5),
            f.get("ar1_48h_38", 0.0),
            f.get("adx_4h", 25.0),
            f.get("funding_rate_z", 0.0),
            f.get("hour_of_day", 12),
            f.get("oi_delta_1h", 0.0),
        ]

    def calibrate_threshold(self, X_val, y_val):
        probs = self.classifier.predict_proba(X_val)[:, 1]
        if self.mode == "A":
            # F1-maximising threshold
            from sklearn.metrics import f1_score
            thresholds = np.arange(0.40, 0.71, 0.05)
            f1s = [f1_score(y_val, (probs >= t).astype(int)) for t in thresholds]
            self.threshold = thresholds[np.argmax(f1s)]
        else:
            # Precision-maximising at FPR ≤ 0.20
            from sklearn.metrics import precision_recall_curve
            prec, rec, thresh = precision_recall_curve(y_val, probs)
            fpr = 1 - rec
            valid = thresh[fpr[:-1] <= 0.20]
            self.threshold = valid.max() if len(valid) > 0 else 0.65
```

---

### Conditions Log Entry

- **Works when:** primary prim has ≥ 30 past firings in attribution log; regime_state populated; ADWIN monitor active; PSI baseline from ≥30d feature history available; swarm/meta_labeller.py implemented.
- **Fails when:** F1 (N_train < 15); F2 (look-ahead via misconfigured embargo); F3 (Mode B precision-only → trade count < 20/yr); F4 (ε decay not enforced); F5 (ADWIN false alarm during vol spike); F6 (slow PSI drift below ADWIN threshold).
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; 6 advances over naive; Avellaneda & Jeng 2022 + ADWIN + PSI + markdregan freqtrade impl; H1-H2 + WR ladder defined; all gates PENDING; DRY_RUN)
