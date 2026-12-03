---
prim: uma-dispute-window-mean-reversion
level: sophisticated
project: polymarket
parent: intermediate/uma-dispute-window-mean-reversion (analyst-polymarket-cycle-2, 2026-04-24)
updated: 2026-04-25
---

# UMA Dispute Window Mean-Reversion (Sophisticated)

## Rule

When a Polymarket market enters an active UMA oracle dispute window, compute DQS (0–10).
Apply RSI_PM regime gate. If ODPS fired in prior 24–48h, apply sister-prim DQS adjustment.
DQS ≥ 5 (RSI_PM ≤ 1.0) or DQS ≥ 7 (RSI_PM > 2.5) → enter at tiered kelly.
Exit at whichever is FIRST: cumulative UMA votes > 40% of circulating supply OR T−4h before settlement.

**DQS Scoring (10-point gate) — inherited from intermediate:**

| Component | Points |
|---|---|
| News disagreement: 0 sources | 0 |
| News disagreement: 1 source | 1 |
| News disagreement: 2 sources | 2 |
| News disagreement: 3+ credible | 3 |
| ≥1 major outlet (Reuters/AP/Bloomberg) | +1 |
| Resolution text ambiguity keywords: 0 | 0 |
| Resolution text ambiguity keywords: 1–2 | 1 |
| Resolution text ambiguity keywords: ≥3 | 2 |
| "at Polymarket's discretion" clause | +1 |
| Bond ≥ $2,000 USDC | +1 |
| Disputer ≥1 prior successful dispute win | +1 |
| Serial frivolous (≥2 prior fails) | −2 |
| 0 concurrent active disputes | +1 |
| 1–2 concurrent active disputes | 0 |
| ≥3 concurrent active disputes | −2 (cap to 0) |

**ODPS sister-prim DQS adjustment (A8):**
- ODPS confidence ≥ 0.68 fired 24–48h before: DQS baseline +1
- ODPS confidence < 0.40 (surprise dispute): DQS baseline −1
- ODPS not deployed: no adjustment

**RSI_PM regime gate (A7):**
- RSI_PM = (n_active_disputes × bond_total_USDC) / (n_resolved_30d × mean_bond_USDC)
- RSI_PM > 2.5 → skip DQS 5–6 tier; require DQS ≥ 7; Kelly × 0.70
- RSI_PM 1.0–2.5 → standard thresholds
- RSI_PM ≤ 1.0 → standard thresholds (quieter governance environment)
- RSI_PM unavailable → default RSI_PM ≤ 1.0 (FM9 fallback)

**Tiered P(success) + Kelly (Bayesian posterior after n≥8):**

| DQS Tier | Prior P(success) | Posterior update | Kelly f | EV |
|---|---|---|---|---|
| DQS 8–10 | Beta(5,20) → 0.25 | recal at n=8,15,30 | 10–18% | +12–20pp |
| DQS 5–7 | Beta(2,8) → 0.20 | recal at n=8,15,30 | 2–6% | +3–8pp |
| DQS < 5 | — | skip | 0% | negative |

AP-BAYES: if posterior P(success|DQS≥5) < 0.04 at n≥15 → suspend DQS 5-7 tier, require DQS≥8.

**N_eff Kelly correction (A8 — sister-prim correlation):**
```
ρ(ODPS, UDW) prior = 0.65 (same dispute event triggers both signals)
N_eff = N / (1 + (N−1) × ρ̄)
f_adj = f_UDW × (N_eff / N)
When ODPS position open: f_UDW = min(f_UDW, f_UDW × (1 − 0.65)) → 0.35× base
When ODPS not open: f_UDW unchanged
```

**3-Phase Hold (unchanged from intermediate):**

| Phase | Trigger | Action |
|---|---|---|
| T0 (0–15 min) | DQS ≥ threshold + price ≤ 3% | Enter 0.5× kelly |
| T+24h | DQS re-eval; price ≤ 4% | Add 0.5× kelly if DQS stable |
| Governor exit | cum_votes > 40% supply OR T−4h before settlement | Close full position |

**CPCV+DSR 6-cell validation grid (A6):**
```
DQS_tier ∈ {5–7, 8–10} × dispute_type ∈ {political, market, resolution-criteria}
= 6 cells; K=5 folds; 7d purge + 48h embargo; C=100 LH paths; G_DSR: centroid DSR ≥ 0.50
SR_IS floor: 0.70
```

## Mechanism

UMA dispute bond posted → MMs withdraw liquidity (Gilboa-Schmeidler maxmin EU repricing) →
price gaps to corner on losing side. Sophisticated layer adds three mechanistic dimensions:

- **A6 CPCV+DSR**: dispute outcomes are cross-sectionally heterogeneous by market type.
  Political markets have higher DQS prediction validity (clearer resolution criteria) than
  market/financial disputes. CPCV sub-period stability prevents overfitting to political-only
  dispute clusters.

- **A7 RSI_PM**: UMA governance attention is finite. When dispute queue is long (RSI_PM > 2.5),
  voters are informationally overloaded → systematic under-reading of individual dispute merits
  → higher P(frivolous dispute succeeds by governance fatigue) → conservative DQS threshold.
  Epstein-Zin (1989): ambiguity aversion increases nonlinearly under attention constraints.

- **A8 Sister-Prim Integration**: ODPS predicts dispute BEFORE it occurs using LLM + framing
  signals. UDW exploits the price dislocation DURING the dispute. If both agree (ODPS high
  confidence + UDW entry), epistemic consistency is a second-order quality signal. If ODPS
  was not confident but dispute occurred anyway (surprise), that itself signals frivolous
  action (rational actors would have anticipated it). N_eff correction prevents double-Kelly
  on same underlying event.

- **A9 Bayesian Recalibration**: DQS → P(success) mapping is theoretical at naive/intermediate.
  After n≥8 outcomes, MAP estimate updates tier boundaries. The Beta prior reflects genuine
  uncertainty (2 successes / 8 total prior belief for DQS 5-7), preventing overconfidence
  from thin early data.

- **A10 Dynamic Governor Exit**: UMA vote participation is endogenous to signal. Heavy whale
  participation (>40% cumulative) means the outcome is determined regardless of time remaining.
  Waiting for T−4h after outcome is clear leaves gains on the table and extends adverse-
  selection exposure. On-chain vote monitoring closes this lag.

## Edges

- **entry_edge:** UMA `DisputePrice` on-chain event + losing-side CLOB ≤ 3% + DQS (adjusted) ≥ threshold + RSI_PM gate PASS
- **exit_edge:** cum_votes > 40% circulating UMA supply OR T−4h before scheduled settlement (whichever first); secondary: price > 6% pre-T+24h (MM return signal)
- **risk_edge:** price > 6% pre-T+24h; DQS < threshold at T+24h; ≥3 concurrent disputes added post-entry; FM7 (UMA protocol redesign); AP-BAYES triggered; AP-1/AP-3 CPCV gate failed

## Conditions

**Works when:**
- UMA `DisputePrice` event on-chain; DQS ≥ 5 (or ≥7 if RSI_PM > 2.5) within 15 min
- Losing-side price ≤ 3%; ≤2 concurrent disputes; RSI_PM ≤ 2.5 preferred
- ODPS deployed and aligned (DQS +1 bonus)
- T+24h re-eval DQS stable; n_outcomes allows Bayesian recalibration ≥8

**Fails when:**
- FM1: NLP DQS pipeline partially manual (G1 pipeline not built → text scoring requires human-in-loop)
- FM2: MM liquidity not withdrawn (spread ≤ 2pp → no corner gap → skip)
- FM3: News conflict about event resolution criteria (requires human review flag in NLP pipeline)
- FM4: residual (resolved by A7 RSI_PM triage)
- FM5: substantially resolved by A10 dynamic exit (still residual for rapid settlement)
- FM6: resolved by A4 portfolio cap ≤3 disputes (unchanged)
- FM7: UMA protocol redesign → base rate shift → all gates fail → retire
- FM8: r(DQS, outcome) < 0.20 at n≥15 → AP-BAYES may fire; flat prior collapse
- FM9: RSI_PM measurement unavailable → RSI_PM ≤ 1.0 fallback (standard thresholds)
- FM10: ρ(ODPS,UDW) empirical < 0.40 at n≥10 → decouple sister-prim DQS adjustment

## Evidence

- **Source:** paper (9 anchors) + anecdote (8 UMA reversals 2023–2025) + sister-prim integration
- **Certainty:** hypothesis — DQS tier calibration and RSI_PM thresholds untested at n≥15
- **Anchors:**
  1. Ellsberg 1961 (QJE) — ambiguity aversion
  2. Camerer & Weber 1992 (JRU) — ambiguity premium
  3. Gilboa & Schmeidler 1989 (JME) — maxmin EU / MM repricing
  4. Hanson & Oprea 2009 (EJ 119:966–995) — costly signal + exploitable mispricing
  5. Tetlock 2007 (JF 62:1139–1168) — sentiment liquidity withdrawal
  6. Bailey, Borwein & López de Prado 2015 (SSRN 2326253) — CPCV + DSR framework
  7. MacLean & Thorp 2011 — Kelly N_eff scaling for correlated positions
  8. Epstein & Zin 1989 (Econometrica 57:937–969) — recursive utility + ambiguity under attention constraints
  9. Cramton & Schwartz 1991 — strategic timing under information asymmetry

## 5 Sophisticated Advances Over Intermediate

| # | Advance | FM Resolved |
|---|---|---|
| A6 | CPCV+DSR 6-cell validation grid (political/market/resolution × DQS tier) | AP-1/AP-3 retirement conditions; overfitting prevention |
| A7 | RSI_PM Polymarket Resolution-Stress regime gate | FM4 (residual); governance attention depletion |
| A8 | Sister-prim ODPS integration: DQS ±1 adj + N_eff ρ=0.65 Kelly correction | FM8 (DQS predictive validity); double-Kelly prevention |
| A9 | Bayesian DQS posterior recalibration (Beta priors; update at n=8,15,30) | FM8 (AP-BAYES; calibration decay prevention) |
| A10 | Dynamic governor exit via on-chain vote participation threshold (>40%) | FM5 (substantial resolution; adversarial-selection window closed earlier) |

## Hypotheses & WR Ladder

| Hypothesis | IS Target | OOS Floor | Retirement |
|---|---|---|---|
| H1: P(success\|DQS≥5) ≥ 5% | p≥0.05 at n≥8 | p≥0.03 | posterior < 0.04 at n≥15 → AP-BAYES |
| H2: EV per trade ≥ +2pp | n≥8, EV≥+2pp | ≥+0.5pp | live EV < 0pp at n≥10 → retire |
| H3: r(DQS, outcome) ≥ 0.30 | n≥15, r≥0.30 | r≥0.15 | r < 0.10 at n≥20 → flat prior |
| H4: RSI_PM gate reduces false positives | DQS 5-7 WR higher when RSI_PM ≤ 1.0 vs > 2.5 | — | Δ WR < 2pp at n≥8 per tier → remove gate |
| G_DSR: CPCV centroid DSR ≥ 0.50 | 6-cell; K=5; C=100 | — | centroid DSR ≤ 0 → retire |

**Deployment gate sequence:** G1_PIPELINE (on-chain listener + NLP) → G2_H1 (DRY_RUN H1) → G3_H2 (EV) → G4_H3 (r-val) → G5_RSI (H4 regime validation) → G_DSR (CPCV formal validation)

## Failure Mode Taxonomy

| FM | Description | Escape |
|---|---|---|
| FM1 | NLP text scorer partially manual | G1_PIPELINE automation |
| FM2 | MM liquidity not withdrawn | CLOB spread > 2pp check |
| FM3 | News conflict re criteria not outcome | human review flag in NLP |
| FM4 | governance fatigue (partially resolved by RSI_PM) | A7 RSI_PM gate |
| FM5 | adversarial governance timing (substantially resolved by A10) | A10 vote-threshold exit |
| FM6 | portfolio concentration | ≤3 concurrent; N_eff correction |
| FM7 | UMA protocol redesign | auto-retire |
| FM8 | DQS–outcome correlation spurious | AP-BAYES; A9 recalibration |
| FM9 | RSI_PM measurement unavailable | default to standard thresholds |
| FM10 | ρ(ODPS,UDW) drift < 0.40 | decouple sister-prim DQS adj |

## Implementation

```
G1_PIPELINE components:
1. On-chain UMA DisputePrice event listener (web3.py / polymarket-bot/listeners/)
   - Subscribe to UMA oracle contract DisputePrice events
   - Parse: market_id, bond_USDC, disputer_address, scheduled_settlement_ts
2. Disputer history scorer: query past disputes by disputer_address
3. NLP resolution-text scorer: keyword regex + LLM ambiguity confidence
4. GDELT / NewsAPI headline scraper → DQS news component
5. UMA governance vote monitor: VotingInterface.getVote(roundId) → live cum_votes
6. RSI_PM calculator: n_active / n_resolved_30d × bond ratio

DQS auto-computation trigger → entry signal → T+24h re-eval → A10 exit monitor
ODPS integration: subscribe to ODPS signal feed → apply DQS ±1 at entry time
```

## Promotion Gate Status

| Clause | Status |
|---|---|
| ≥100 trades | BLOCKING (~18–24m at 36 qualifying/year) |
| Positive expectancy | BLOCKING (G2_H1, G3_H2 pending) |
| ≥2 regimes | PASS (RSI_PM gate; political/market/resolution-criteria sub-types; A7) |
| Failure modes documented | PASS (FM1–FM10) |
| No lookahead | PASS (all signals post-bond event or post-vote-threshold) |
| Risk_edge defined | PASS |
| Backtest evidence | BLOCKING (G1_PIPELINE prerequisite) |
| Exit behaviour | BLOCKING (A10 dynamic exit untested; T+24h re-eval untested) |
| G_DSR gate | BLOCKING (requires n≥15 per 6-cell) |
| ODPS integration | BLOCKING (requires ODPS live deployment; ρ empirical) |
