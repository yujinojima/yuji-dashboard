<!-- SUPERSEDED → intermediate/cumulative-event-binomial-neglect.md (cycle 4, 2026-04-24) -->
---
name: cumulative-event-binomial-neglect
level: naive
project: polymarket
parent_prim: none
created: 2026-04-24
last_validated: never
reaction_validated: no
---

## Prim: cumulative-event-binomial-neglect
**Level:** naive
**Project:** polymarket
**Parent:** none
**Class:** 25th polymarket prim — binomial compound probability neglect mechanism

### Rule

```
question contains "at least once/one" structure with K ≥ 5 identified opportunities
AND p_single drawn from event-type prior table (G_DB uncleared)
AND P_fair = 1 − (1 − p_single)^K
AND YES_price < P_fair − 0.10
AND liquidity ≥ $5,000
→ BUY YES. α = 0.06 Kelly (prior tier, all gates uncleared).

p_single priors (academic; G_DB uncleared — empirical calibration required before deployment):
  fomc_cut:           0.15
  fomc_hike:          0.12
  un_veto:            0.20
  championship_round: 0.50
  policy_meeting:     0.20
  default:            0.20

Exit:
  K_remaining ≤ 1 (signal degenerates to p_single — edge gone)
  OR P_fair_current < YES_price + 0.05 (trailing convergence exit)
```

### Mechanism

Polymarket contracts of the form "will event E occur at least once across K future opportunities by date Z?" are systematically underpriced. Participants anchor to the per-opportunity probability p_single rather than computing the binomial complement P_fair = 1 − (1 − p_single)^K (Feller 1968 Vol. 1).

**Why anchoring produces underprice:** A FOMC cut question with K=6 remaining meetings and p_single=0.15 has P_fair = 1 − (0.85)^6 ≈ 0.62. If the market trades YES=0.35, participants are implicitly pricing the question as if only one meeting existed. This is not irrationality about a single event — it is a compound calculation error masked by the naturalness of "what's the chance this happens at the next meeting?"

**Cognitive mechanism — support theory (Tversky & Koehler 1994):** When a question is described as a single compound event ("at least once in 6 meetings"), participants assess support for a coarser representation than when each meeting is listed individually. The cumulative probability of the coarser description is systematically underestimated relative to the exhaustive enumeration.

**Prospect theory amplifier (Kahneman & Tversky 1979):** The probability-weighting function π(p) underweights moderate probabilities. A correct P_fair=0.62 would be weighted toward 0.55 even if computed; the anchoring-to-p_single failure compresses it further to 0.35, compounding both errors.

**Distinction from existing prims:**

| Prim | Mechanism | Signal source |
|---|---|---|
| favourite-longshot-bias-fade | Probability weighting at extremes (< 0.07 or > 0.93) | Price level |
| no-event-time-decay-fade | Poisson temporal decay not reflected in price | Days remaining |
| category-base-rate-neglect-fade | Inside-view / outside-view divergence | Category base rate |
| **cumulative-event-binomial-neglect** | **Anchoring to p_single rather than binomial complement** | **K-opportunities structure in question text** |

The distinguishing signal is the question's multi-opportunity structure — the compound calculation error is independent of the overall time remaining and of category base-rate effects.

### Blocking Validation

Two gates must clear before any capital deployment:
1. **G_PARSER** — keyword heuristic precision ≥ 0.85 at N=30 manually labelled questions (K extraction + event-type classification). Currently a stub; precision unvalidated.
2. **G_IS** — Mann-Whitney U backtest on ≥ 20 resolved "at least once" PM markets per mode; WR vs null 0.50 at p < 0.10. N_calib=0 at creation.

### Conditions

- **Works when:** Question contains "at least once/one/1" or "≥1" structure detectable via keyword heuristic; K extractable from question text ("in K meetings/rounds/occasions"); K ≥ 5; p_single ∈ [0.08, 0.35] (Mode A zone); gap = P_fair − YES_price ≥ 0.10; liquidity ≥ $5,000; not a sequential-dependent structure ("consecutive" / "in a row" — these violate independence)
- **Fails when:** K is ambiguous or unextractable from question text; p_single prior is stale or wrong event type (G_DB uncleared — all priors are academic estimates); opportunities are not independent (sequential-dependent Type S markets — binomial complement formula invalid); market is near K_remaining ≤ 1 (edge vanishes as compound calculation error resolves to terminal single-event price); structural change during contract lifetime alters p_single mid-contract; sophisticated participants have already closed the gap (edge near fee floor); market liquidity < $5,000 (adversarial selection, wide spread)
- **Best pairs:** FOMC/Fed meetings ("will the Fed cut rates at least once in 6 FOMC meetings?"); UN Security Council votes; political/legislative events with known schedules and countable opportunities; championship rounds with K distinct teams/rounds
- **Best timeframe:** Enter when K ≥ 5 opportunities remain; hold through opportunities as P_fair updates dynamically; exit when K_remaining ≤ 1 or trailing convergence triggers

### Evidence

- **Source:** paper (cognitive psychology + prediction market theory) + hypothesis (Polymarket-specific cumulative structure untested)
- **Certainty:** hypothesis
- **Data:**
  - **Tversky & Kahneman (1974, Science)** — "Judgment under Uncertainty: Heuristics and Biases": anchoring-and-adjustment heuristic; participants estimate by starting from an initial value and adjusting insufficiently; directly explains anchoring to p_single and failure to adjust to binomial compound
  - **Bar-Hillel (1980, Acta Psychologica)** — "The base-rate fallacy in probability judgments": cumulative probability underestimation in sequential compound events; participants systematically underestimate P(at least one occurrence across K trials)
  - **Tversky & Koehler (1994, Psychological Review)** — "Support theory: A nonextensional representation of subjective probability": unpacking effect — coarsely described compound events receive less probability support than exhaustively enumerated equivalents; directly predicts the anchoring failure in cumulative PM contracts
  - **Kahneman & Tversky (1979, Econometrica)** — "Prospect theory: An analysis of decision under risk": probability weighting function π(p); compounds the anchoring error with additional compression of mid-range probabilities
  - **Fox & Tversky (1998, Management Science)** — "A belief-based account of decision under uncertainty": competence hypothesis; participants assigned more probability to events they understand well; less relevant for prediction markets but explains differential expertise effects
  - **Feller (1968) "An Introduction to Probability Theory and Its Applications" Vol. 1** — binomial complement formula derivation; P(at least 1 success in K Bernoulli trials) = 1 − (1−p)^K; the mathematical ground truth the market fails to compute
  - **Wolfers & Zitzewitz (2004, JEP)** — "Prediction markets": PM prices well calibrated on average; well-calibrated average is compatible with systematic underprice in the specific "at least once in K" contract class (a minority of contracts in their sample)
  - **Sundali & Croson (2006, OBHDP)** — "Biases in casino betting: The hot hand and the gambler's fallacy": gambler's fallacy in sequential binary settings; related mechanism (independence misperception in multi-trial contexts)
  - **Manski (2006, JEL)** — "Interpreting the Predictions of Prediction Markets": compound probability failure in PMs; notes PM participants often fail to correctly aggregate probabilities across dependent resolution conditions; supports compound calculation error hypothesis
  - **No peer-reviewed study directly tests binomial neglect in Polymarket cumulative-structure contracts** — this is the primary evidence gap; G_IS backtest on resolved PM "at least once" contracts is the mandatory refinement path

### Limitations (8)

1. **K extraction is unvalidated (#1 blocker)** — the signal requires extracting K (number of opportunities) from free-text question titles via keyword heuristic. The G_PARSER stub (regex-based) has no validated precision. "Will the Fed cut rates at least once in 6 FOMC meetings?" extracts K=6 correctly; "will at least one G7 leader resign by end of 2026?" requires implicit K inference from political calendar — much harder. Parser precision ≥ 0.85 at N=30 is required before the signal is trustworthy.

2. **p_single priors are academic estimates, not calibrated** — the current p_single table (fomc_cut=0.15, fomc_hike=0.12, etc.) is drawn from academic literature and expert consensus, not from PM historical resolution frequency per event type. G_DB requires a per-event-type base rate database built from ≥ 50 resolved markets per type. Using stale or wrong-event-type priors will generate false positives (P_fair computed with wrong p_single) or miss real edges (p_single too low → P_fair understated → real gap missed).

3. **Independence assumption may be violated** — the binomial complement formula P_fair = 1 − (1−p_single)^K assumes K Bernoulli trials with constant, independent p. In reality: (a) regime persistence (FOMC in hiking cycle: p_cut is time-varying and correlated across meetings); (b) sequential-dependent events ("consecutive" / "in a row") where each trial's p depends on prior outcomes. Type S markets are excluded by keyword filter, but regime persistence (Type R markets) requires AR(1) correction — not implemented at naive level.

4. **No IS backtest data** — N_calib=0. All seven gate flags uncleared at creation. The signal is research-only until G_IS passes Mann-Whitney U on ≥ 20 resolved PM "at least once" contracts with WR vs null 0.50 at p < 0.10. Without this, α=0.06 (prior tier) is purely theoretical.

5. **Sophisticated participants may close gap in high-liquidity markets** — in deep markets ($200k+ liquidity), institutional desks with compound probability models will have already priced the binomial complement. The edge likely concentrates in $5k–$50k liquidity range where retail anchoring dominates. Liquidity threshold set at $5k minimum but no upper bound — needs validation.

6. **K_remaining decay degrades the signal** — as events resolve without the target occurring, K_remaining shrinks. At K_remaining=1, P_fair=p_single and the compound edge vanishes entirely (EH-2 exit). For a position entered at K=6, half the expected life of the compound advantage is already consumed by K=3. Residual-K Kelly scaling required at intermediate level.

7. **Type M vs Type R mislabelling** — "at least one of 5 countries ratifies the treaty" is Type M (K distinct heterogeneous targets with different p_i values); "at least one FOMC cut in 6 meetings" is Type R (K homogeneous repeating periods). Mislabelling Type M as Type R uses a wrong formula. Keyword classifier (MULTI_TARGET_RE) reduces this risk but is heuristic-level, not validated.

8. **No implementation** — `cumulative_event_binomial_neglect.py` exists at sophisticated tier (cycle 161) with all gates uncleared. The naive rule described here is the mathematical kernel embedded in that implementation. No standalone naive strategy file required — the live code is the reference implementation (RESEARCH_BACKTEST_PENDING). All three gate flags at creation: G_PARSER unvalidated, G_IS N_calib=0, G_DB static priors only.

### Implementation

- **Live file:** `src/strategies/cumulative_event_binomial_neglect.py` (sophisticated prim, cycle 161 — all gates uncleared, RESEARCH_BACKTEST_PENDING)
- **Key naive logic (extracted from live file):**
  ```python
  # Type R formula (Feller 1968):
  p_fair = 1.0 - (1.0 - p_single) ** k_remaining

  # Entry gate:
  gap = p_fair - market.yes_price
  if gap >= 0.10 and k_remaining >= 5:
      signal = BUY_YES(alpha=0.06)  # prior tier Kelly

  # Exit:
  if k_remaining <= 1:
      exit("EH-2: compound edge degenerated to p_single")
  if p_fair_current < market.yes_price + 0.05:
      exit("EH-3: trailing convergence")
  ```
- **p_single lookup:** `_P_SINGLE_PRIORS` dict in live file (academic priors; G_DB required for calibration)
- **K extraction:** `_K_EXTRACT_RE` regex in live file (heuristic; G_PARSER precision unvalidated)
- **Sizing:** fractional-kelly-sizing sophisticated at α=0.06 (prior tier), cap at 5% bankroll

### Conditions Log Entry

- Works when: "at least once/one" question structure; K ≥ 5 extractable; p_single ∈ [0.08, 0.35]; gap = P_fair − YES_price ≥ 0.10; liquidity ≥ $5k; non-sequential (independence assumed)
- Fails when: K unextractable or ambiguous; p_single prior wrong event type (G_DB uncleared); Type S sequential-dependent structure; K_remaining ≤ 1; high-liquidity markets with sophisticated participants; regime persistence violates independence (requires AR(1) correction)
- Last validated: never

## Refinement History

- 2026-04-24 (cycle 4): Created as naive prim. 25th polymarket prim class. Binomial complement anchoring mechanism grounded in Tversky & Kahneman (1974) anchoring heuristic, Bar-Hillel (1980) cumulative underestimation, and Tversky & Koehler (1994) support theory. Live implementation exists at sophisticated tier (cycle 161, `cumulative_event_binomial_neglect.py`) with all 8 gates uncleared and N_calib=0. Naive prim documents the mathematical kernel (binomial complement formula) stripped of sophisticated upgrades (AR(1) correction, N_eff Kelly scaling, Mode D CDF extension, CPCV/DSR validation). 8 limitations documented. Zero own-data.

## Next Refinement Path (Intermediate)

Four upgrades required:
1. **K-type taxonomy (R/M/S)** — validate keyword classifiers (SEQUENTIAL_RE, MULTI_TARGET_RE) on N=50 manually labelled PM questions; Type M needs formula P_fair = 1 − Π(1−p_i) with heterogeneous p_i values; G_PARSER precision ≥ 0.85 required.
2. **Residual-K dynamic Kelly scalar** — at entry K=6 and K_remaining=3, the compound edge is partially consumed; scale Kelly by k_remaining/k_entry (floor 0.33) to avoid over-sizing late entries.
3. **Three-mode gap architecture** — Mode A (K≥5, p∈[0.08,0.35], gap≥0.10), Mode B (K∈[3,4], p∈[0.20,0.55], gap≥0.14), Mode C (K=2, gap≥0.20 — requires G_IS+G_DB); differentiates signal strength by K/p regime.
4. **G_IS backtest** — collect resolved PM "at least once" markets from Gamma API; run Mann-Whitney U on WR vs null 0.50 per mode; N_calib target ≥ 20 per mode before capital deployment.
