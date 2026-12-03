---
prim: planning-fallacy-deadline-overpricing
level: naive
project: polymarket
axis: 53
parent: none (new mechanism class — inside-view deadline optimism bias; orthogonal to no-event-time-decay-fade, anchor-event-recency-bias-fade, category-base-rate-neglect-fade)
updated: 2026-04-25
---

# Planning Fallacy Deadline Overpricing (Axis 53)

## Rule
YES is systematically overpriced on deadline/completion markets at T−30d+. Fade YES (buy NO) in early/mid phase; exit before T−7d.

## Mechanism
Kahneman & Lovallo (1993) planning fallacy: inside-view optimism + reference-class neglect → participants overprice "Will X be completed/achieved/passed by Y?" markets. As deadline approaches and reality diverges, YES erodes. Edge window: T−90d to T−7d.

## Conditions
- Works when: deadline-completion framing; YES > 0.50 at T−30d; no confirmed progress signals; volume ≥ $10k
- Fails when: FM1 (no bias); FM2 (domain-too-narrow); FM3 (spread > edge); FM4 (smart-money arb); FM5 (J-curve not linear); FM6 (classification false positives); FM7 (selection bias)
- Best market types: legislative / tech launch / infrastructure / treaty completion

## Evidence
- Source: paper
- Certainty: hypothesis
- Data: N=0; DRY_RUN
- Citation: Kahneman & Lovallo (1993); Buehler et al. (1994); Flyvbjerg et al. (2002); Kahneman (2011)

## Failure Mode Candidates
- FM1: No Polymarket-specific YES bias on deadline markets
- FM2: Effect only in specific domains (not programmatically capturable)
- FM3: Spread consumes edge
- FM4: Smart-money correction at T−60d+
- FM5: Nonlinear J-curve collapse rather than smooth drift
- FM6: Question classification false positives
- FM7: Survivorship — only on-track markets remain at T−30d

## Implementation
NLP classifier on question title/description (keywords: "complete by", "pass by", "achieve by", "launch by", "sign by", "ratify by"); gate: days_to_resolution ∈ [30,90], YES > 0.50, volume ≥ $10k, ODPS < 5; direction: BUY NO; exit: T−7d or NO ≥ 0.85; stop: YES > entry + 0.10.

## Promotion Gate Status
All gate clauses PENDING except: documented failure modes PASS; no lookahead PASS; risk_edge PASS.
