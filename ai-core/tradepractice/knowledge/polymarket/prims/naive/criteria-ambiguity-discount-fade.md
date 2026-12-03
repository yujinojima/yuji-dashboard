---
prim: criteria-ambiguity-discount-fade
level: naive
project: polymarket
axis: 51
parent: none (new axis 51 — resolution-criteria ambiguity premium layer)
updated: 2026-04-25
---

# Criteria Ambiguity Discount Fade (Axis 51)

## Rule
When a Polymarket market's resolution criteria are vague or ambiguous, the market price is systematically biased toward 50% (ambiguity discount); when a clarity event reduces that ambiguity, fade the discount by taking a position aligned with the now-identifiable resolution direction.

## Mechanism
Ellsberg (1961) demonstrated that agents demand a premium for Knightian uncertainty (unknown probability) over risk (known probability), even at equivalent expected values. Fox & Tversky (1995) extended this to the comparative ignorance effect: ambiguity aversion amplifies when the agent believes their counterparty has superior knowledge of the underlying probability. In Polymarket, vague resolution criteria (subjective language, conditional clauses, definitional ambiguity) prevent traders from confidently estimating P(YES) independently of criteria interpretation — so they shade toward 50% to limit adverse resolution exposure. This produces a systematic gap between the fundamental probability and the market price (compressed toward 0.5). The gap closes when a clarity event makes criteria unambiguous, triggering repricing toward the fundamental.

## Edges
- entry_edge: ambiguity_score ≥ 3 AND clarity_event_detected AND |price − P_fundamental| ≥ 0.08 → enter direction of identifiable resolution outcome
- exit_edge: price within 3pp of P_fundamental OR T−2h before resolution; partial TP at 50% gap closure
- risk_edge: UMA dispute escalation OR criteria retroactively reinterpreted → stop if |price − entry| > 8pp adverse

## Conditions
- Works when: criteria contain ≥3 subjective modifiers/conditional clauses; clarity event verifiable; ODPS-score < 5
- Fails when: criteria already crisp; clarity event itself ambiguous; UMA risk high; <$10k liquidity
- Best pairs: political/regulatory markets with qualitative criteria; macro event markets with definitional hedges
- Best timeframe: entry 24–72h post-clarity; exit T−2h or convergence

## Evidence
- Source: paper + anecdote
- Certainty: hypothesis
- Data: none — naive tier, no backtest
- Citations:
  - Ellsberg (1961) QJE 75(4):643–669
  - Fox & Tversky (1995) JRU 11(1):35–58
  - Berg et al. (2003) JEP — resolution criteria specificity in prediction markets
  - Hanson (2009) — criteria ambiguity degrades prediction market price discovery

## Failure Mode Candidates
- FM1: no measurable ambiguity premium (ambiguity score uncorrelated with |price − 0.5|)
- FM2: clarity events are themselves ambiguous; discount does not collapse
- FM3: thin liquidity in ambiguous markets → spread cost > premium
- FM4: UMA dispute escalation triggered by clarity event (position frozen)
- FM5: professional MMs already correct for criteria ambiguity → no observable discount
- FM6: survivorship bias — only non-dispute resolved markets in training set

## Implementation
- Criteria text: `GET /markets?limit=100&active=false` → `description` field
- Ambiguity score: count(conditional_clause_keywords) + count(subjective_modifier_keywords) + count(definitional_reference_keywords); threshold ≥ 3
- Keywords: ["significant," "major," "materially," "substantially," "as determined by," "at the discretion of," "defined as," "including but not limited to," "if applicable"]
- Fundamental estimate: LLM ensemble (3×) or base rate from similar resolved markets
- Clarity detection: ≥2 keyword overlaps between official source text and criteria language
- ODPS gate: skip if oracle-dispute-prediction-signal score ≥ 5
- Position size: 0.25× fractional Kelly (naive, no backtest)

## Status
- Created: 2026-04-25 (analyst-polymarket-cycle-2, DISCOVER)
- Promotion gate: 2/8 clauses passing (failure modes documented; risk_edge defined)
