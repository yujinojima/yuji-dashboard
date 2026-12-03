<!-- SUPERSEDED: elevated to intermediate — analyst-polymarket-cycle-2, 2026-04-25 -->
<!-- See: knowledge/polymarket/prims/intermediate/uma-dispute-window-mean-reversion.md -->
---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T21:34:00+10:00
cycle: 2
---

---

## Prim: uma-dispute-window-mean-reversion
**Level:** naive (new — analyst-polymarket-cycle-2, 2026-04-24)
**Project:** polymarket
**Parent:** none (new axis — oracle-dispute exploitation layer; sister prim to `oracle-dispute-prediction-signal` which predicts disputes BEFORE they occur; this exploits the price dislocation DURING an active dispute)

---

### Rule

When a Polymarket market enters an active UMA oracle dispute window (dispute bond posted on-chain, price has gapped to a corner: YES ∈ [0.01, 0.03] or [0.99, 0.97]), buy the "losing" side if ≥ 2 credible news sources disagree with the proposed settlement AND resolution text contains discretionary language. Edge: true P(dispute succeeds) ≈ 5–15% vs market price of 2–3%.

### Mechanism

After a proposed settlement, PM market-makers pull liquidity (adverse-selection fear: if the dispute succeeds and the market flips 95pp, they lose). The market gaps to a corner. The 2–3% residual on the "losing" side does NOT reflect the true dispute-success probability when the dispute has substantive grounds.

Three-layer edge:

1. **Ambiguity aversion vacuum** (Ellsberg 1961): MMs reprice the losing side as if dispute success probability ≈ 0. But historical UMA data 2023–2025 shows 5–8 documented "wrong settlement" reversals — true base rate is 5–15% for disputes with substantive grounds.

2. **Liquidity withdrawal asymmetry**: MMs withdraw from BOTH sides, but the losing-side withdrawal overshoots because MMs fear the full 95pp move; they price it at 2% instead of 8%. The winning side is already anchored by the proposed settlement.

3. **Bounded loss structure**: Loss if dispute fails = 2–3pp. Gain if dispute wins = 95–97pp. Even at 5% true probability, EV = 0.05 × 95 − 0.95 × 3 = +1.90pp on capital at risk. Kelly fraction = (0.05 × 95 − 0.95 × 3) / 95 ≈ 2%.

Sister prim relationship: `oracle-dispute-prediction-signal` (sophisticated) enters 2–10 days BEFORE resolution to pre-position in markets likely to be disputed. This prim enters WITHIN 30 MINUTES of the dispute-bond-posted event, exploiting the price dislocation that occurs AFTER the dispute goes live.

### Agent Behaviour

- **Who is acting**: UMA voters (slow, 2–7 day process) + committed disputers (the bond poster, who spent USDC to dispute — has an informed view)
- **Who is absent**: Market-makers (pulled liquidity, afraid of 95pp adverse move)
- **Who is systematically wrong**: Fast-settling bots that gap the price to the corner on proposed-settlement without checking dispute-grounds quality
- **Critical asymmetry**: The disputer has already committed capital (bond ≈ $1,000–$5,000 USDC). Frivolous disputes are self-penalising (bond is slashed if dispute fails). The bond-posting act itself is an informed signal.

### Conditions

**Works when:**
- UMA dispute bond posted on-chain (ProposePrice disputed event on Ethereum mainnet)
- ≥ 2 credible news sources disagree with proposed settlement direction (GDELT or NewsAPI cross-check)
- Resolution text contains discretionary language: "as determined by", "reasonably interpreted as", "substantially", "at Polymarket's discretion", "in the judgment of"
- Market price of losing side ≤ 3%
- Dispute has ≤ 2 simultaneous disputes elsewhere on-chain (resource constraint on UMA voters)

**Fails when (failure modes):**
- FM1: **Frivolous dispute** — single disputer, no news disagreement, clean resolution text → true P ≈ 2% → no edge
- FM2: **Liquid market** — if MMs stay in the book (spread ≤ 2pp), market has already correctly priced the dispute probability → no corner gap, no entry trigger
- FM3: **Novel factual question** — genuinely ambiguous event with no resolution precedent → true dispute probability is unassessable → skip
- FM4: **Resolution text is clear but news is conflicted** — news conflict is about the UNDERLYING EVENT (not the resolution criteria) → losing side price may be correctly priced at 2%
- FM5: **Post-UMA vote adverse selection** — if informed disputer knows the UMA vote result before it settles on-chain, they trade against you in the 30-min window before settlement → gap-risk on the winning side
- FM6: **Low-frequency supply** — 1–4 qualifying disputes per month system-wide; strategy does not scale to large position sizes

### Evidence
- **Source:** paper (Ellsberg 1961 ambiguity aversion; Camerer & Weber 1992 ambiguity premium in financial markets) + anecdote (UMA on-chain dispute history 2023–2025; Polymarket documented resolution disputes)
- **Certainty:** hypothesis — mechanism clear; EV magnitude requires calibration of P(dispute succeeds | substantive grounds) distribution from historical UMA data
- **Data:** UMA dispute events are on-chain (Ethereum; UMA OptimisticOracle contract); Polymarket CLOB prices are public (REST + WS); historical dispute resolution available via UMA disputes dashboard + Dune Analytics (UMA-specific dashboards exist)
- **Citation:**
  - Ellsberg (1961) "Risk, Ambiguity, and the Savage Axioms" — *QJE* 75(4): 643–669 — foundational ambiguity aversion
  - Camerer & Weber (1992) "Recent Developments in Modeling Preferences: Uncertainty and Ambiguity" — *JRU* 5(4): 325–370 — ambiguity premium in asset pricing
  - Gilboa & Schmeidler (1989) "Maxmin Expected Utility with Non-Unique Prior" — *JME* 18(2): 141–153 — maxmin EU as MM repricing model
  - UMA Protocol Documentation (2024) — OptimisticOracle dispute mechanism + vote resolution timeline
  - Polymarket (2023–2025) — documented resolution disputes (on-chain verifiable)

### Limitations (Failure Mode Taxonomy)
- FM1: Frivolous dispute filter is hard to automate without NLP — requires dispute grounds quality classifier
- FM2: Liquidity detection (spread monitoring) is trivial to add as gate
- FM3: Resolution novelty is the hardest failure mode to detect — partially mitigated by keyword veto list
- FM4–FM5: Adverse selection risk during the hold window (2–7 days) — Kelly sizing at 2% mitigates
- FM6: Volume constraint — this is a supplementary yield strategy, not a primary edge

### WR Ladder (Preliminary — no live data)
| State | IS Target | OOS Floor | Retirement Trigger |
|---|---|---|---|
| H1: true P(dispute succeeds \| substantive grounds) ≥ 5% | p ≥ 0.05 at n≥8 disputes | p ≥ 0.03 | live WR < 3% at n≥15 → retire |
| H2: EV per qualifying trade ≥ +2pp | EV ≥ +2pp at n≥8 | ≥ +0.5pp | live EV < 0pp at n≥10 → retire |

### Implementation

**Prerequisites (blocking before deployment):**
1. On-chain listener: monitor UMA `OptimisticOracle.ProposePrice` + `DisputePrice` events on Ethereum mainnet
2. CLOB snapshot: on `DisputePrice` event, pull Polymarket CLOB for the corresponding market (map via UMA ancillary data → PM market slug)
3. News classifier: query GDELT (`gkg_allcats`, `events` API) + NewsAPI for top-5 sources; check directional disagreement with proposed settlement
4. Resolution text scorer: keyword list veto + optional LLM ambiguity score
5. Kelly calculator: f = (p×b − (1−p)) / b where b = 97/3, p = estimated P(dispute succeeds)

**Signal generation:**
```python
def uma_dispute_signal(dispute_event, clob_snapshot, news_result, text_score):
    losing_price = clob_snapshot['YES'] if dispute_event['direction'] == 'NO_wins' else clob_snapshot['NO']
    if losing_price > 0.03:
        return None  # no corner gap — FM2
    if news_result['n_disagreeing'] < 2:
        return None  # no news grounds — FM1
    if text_score['ambiguity_score'] < 0.3:
        return None  # clean text — FM4
    p_true = estimate_dispute_probability(news_result, text_score)  # base: 0.07
    kelly_f = max(0, (p_true * 97 - (1 - p_true) * 3) / 97)
    return {'side': 'losing', 'kelly_f': kelly_f, 'p_true': p_true}
```

**Exit logic:** UMA `PriceSettled` on-chain event → close position at market regardless of direction.

### Conditions Log Entry
- **Works when:** UMA dispute bond posted; ≥2 credible sources disagree with settlement; discretionary resolution text; losing-side price ≤ 3%; ≤2 concurrent active disputes system-wide
- **Fails when:** FM1 (frivolous dispute — no news grounds); FM2 (liquid market — no corner gap); FM3 (novel factual resolution question); FM4 (news conflict about event, not criteria); FM5 (informed disputer trading against hold)
- **Last validated:** never (naive — analyst-polymarket-cycle-2, 2026-04-24; H1–H2 pending; UMA on-chain listener not yet built; DRY_RUN)

---

**Research basis:** polymarket-native beat, 2026-04-24 research pass (score 34/50: Edge 8, Capacity 5, Evidence 7, Implementability 6, Moat 8). Synthesis confirmed distinct from `oracle-dispute-prediction-signal` (pre-dispute signal) and `resolution-confirmation-arbitrage` (post-resolution capital efficiency). No overlap with any existing prim in bank.

**Files written:** `knowledge/polymarket/prims/naive/uma-dispute-window-mean-reversion.md` | `knowledge/conditions-log.md` | `knowledge/epistemic-index.md`

**Bank state after analyst-polymarket-cycle-2 (uma-dispute-window-mean-reversion new naive):** polymarket **27 naive** (+1) / **29 intermediate** (unchanged; cumulative-event-binomial-neglect now sophisticated) / **33 sophisticated** (unchanged). Freqtrade unchanged (44N / 44I / 53S).
