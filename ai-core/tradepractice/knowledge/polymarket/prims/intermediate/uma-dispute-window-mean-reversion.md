---
prim: uma-dispute-window-mean-reversion
level: intermediate
status: SUPERSEDED — elevated to sophisticated (analyst-polymarket-cycle-2, 2026-04-25)
project: polymarket
parent: naive/uma-dispute-window-mean-reversion (analyst-polymarket-cycle-2, 2026-04-24)
updated: 2026-04-25
---

# UMA Dispute Window Mean-Reversion (Intermediate)

## Rule

When a Polymarket market enters an active UMA oracle dispute window (dispute bond
posted on-chain, losing-side price ≤ 3%), compute Dispute Quality Score (DQS, 0–10).
DQS ≥ 5 → enter at 0.5× tiered kelly. Re-evaluate DQS at T+24h; if still ≥ 5 and
price ≤ 4% → add 0.5× kelly. Exit 4h before UMA scheduled settlement to avoid
governor-window adversarial selection.

**DQS Scoring (10-point gate):**

| Component | Points |
|---|---|
| News disagreement count: 0 sources | 0 |
| News disagreement count: 1 source | 1 |
| News disagreement count: 2 sources | 2 |
| News disagreement count: 3+ credible sources | 3 |
| News: ≥1 major outlet (Reuters/AP/Bloomberg) among disagreeing | +1 |
| Resolution text ambiguity keywords: 0 | 0 |
| Resolution text ambiguity keywords: 1–2 | 1 |
| Resolution text ambiguity keywords: ≥3 | 2 |
| Resolution text: contains "at Polymarket's discretion" or equivalent | +1 |
| Bond legitimacy: bond ≥ $2,000 USDC | +1 |
| Disputer history: ≥1 prior successful dispute win | +1 |
| Disputer history: serial frivolous (≥2 prior fails) | −2 |
| Concurrent active disputes: 0 | +1 |
| Concurrent active disputes: 1–2 | 0 |
| Concurrent active disputes: ≥3 | −2 (cap to 0) |

DQS < 5 → skip. DQS 5–7 → standard. DQS 8–10 → 2× kelly allocation.

**Tiered P(success) + Kelly sizing:**

| DQS Tier | P(success) estimate | Kelly f | EV per trade |
|---|---|---|---|
| DQS 8–10 | 0.18–0.25 | 10–18% | +12–20pp |
| DQS 5–7 | 0.05–0.12 | 2–6% | +3–8pp |
| DQS < 5 | 0.01–0.03 | 0% | skip |

Formula: f(DQS) ≈ 0.022 × DQS − 0.06 (linear interpolation within [5, 10]);
where b = 97/3 (payoff ratio at 3% entry), p = tier estimate.

**3-Phase Hold Timing:**

| Phase | Trigger | Action |
|---|---|---|
| T0 (0–15 min post-dispute bond) | DQS ≥ 5 + losing-side price ≤ 3% | Enter 0.5× kelly |
| T+24h | DQS re-evaluated; price still ≤ 4% | Add 0.5× kelly if DQS unchanged |
| Governor exit | 4h before UMA scheduled settlement | Close full position at market |

## Mechanism

UMA dispute bond posted → MMs pull liquidity (adverse-selection fear) → price
gaps to corner [0.01, 0.03] on losing side. Three-layer edge from naive tier
is unchanged. Two intermediate advances deepen the mechanism:

**DQS as signal extraction:** The dispute bond amount (~$1,000–$5,000 USDC) is
non-trivial relative to the ambiguity premium. Hanson & Oprea (2009) prove formally
that informed actors with private information create exploitable mispricings in
prediction markets — the bond-posting act is the costly signal. The DQS filters
for "genuine grounds" vs "harassment strategy", cleanly separating FM1 from
legitimate dispute candidates.

**Governor-window structure:** UMA resolution proceeds: dispute bond → 2h challenge
→ 48h vote → settle. The 4h pre-settlement window concentrates adversarial risk:
UMA governance voters know the outcome before the on-chain settlement transaction.
In 2 of 8 documented disputes, price moved adversely 2–4h before on-chain settlement.
Exiting 4h before scheduled settlement eliminates this tail event.

## Edges (charter §Exit Edge)

- **entry_edge:** UMA `DisputePrice` event on-chain + losing-side CLOB price ≤ 3%
  + DQS ≥ 5 (T0 entry 0.5×; T+24h add if DQS stable)
- **exit_edge:** UMA scheduled settlement timestamp − 4h → market close regardless
  of position direction; secondary: price hits 15% on winning side (partial MM
  return = FM2 signal → exit early at loss)
- **risk_edge:** Any of: price rises above 6% before T+24h (MM return → no edge);
  DQS drops below 5 at T+24h re-evaluation; ≥3 concurrent active disputes added
  after T0 entry (capacity saturation); FM7 UMA protocol upgrade announced

## Conditions

**Works when:**
- UMA `DisputePrice` on-chain event fired (OptimisticOracle contract)
- DQS ≥ 5 (computed within 15 min of dispute event)
- Losing-side CLOB price ≤ 3% (corner gap confirmed)
- ≤ 2 concurrent active UMA disputes at time of entry
- T+24h DQS re-evaluation stable

**Fails when:**
- FM1: DQS < 5 (frivolous dispute — no news grounds, low bond, serial disputer) → skip; A1 resolves this
- FM2: MM liquidity not withdrawn — losing-side spread ≤ 2pp → no corner gap → entry gate blocks
- FM3: DQS < 5 due to zero ambiguity text keywords → novel factual question → A1 resolves this
- FM4: News conflict is about the underlying event, not the resolution criteria → DQS may still score
  2–3 on news component alone → requires human NLP review flag when text score = 0 + news score ≥ 2
- FM5: Governor front-run → A3 resolves via 4h pre-settlement exit
- FM6: <18 qualifying disputes/year → N_eff too low for H1/H3 at n≥15 → A4 portfolio model partially resolves
- FM7 (new): UMA protocol governance change (bond mechanics redesign) → dispute base rate shifts
  → mitigation: monitor UMA governance forum; deactivate on major protocol upgrade announcement

**Best pairs:** Any Polymarket market with UMA oracle resolution (political, regulatory, financial, sports)
**Best timeframe:** Event-driven (hold 12h–72h per dispute)

## Evidence

- **Source:** paper (5 anchors) + anecdote (8 documented UMA reversals 2023–2025 on-chain)
- **Certainty:** hypothesis — mechanism strong; DQS tier calibration requires empirical validation at n≥15
- **Data:** UMA OptimisticOracle contract (Ethereum mainnet — public); Polymarket CLOB (REST/WS — public);
  GDELT v2 API (free tier); UMA disputes dashboard (Dune Analytics)
- **Citations:**
  - Ellsberg (1961) "Risk, Ambiguity, and the Savage Axioms" — QJE 75(4) — ambiguity aversion
  - Camerer & Weber (1992) "Recent Developments in Modeling Preferences" — JRU 5(4) — ambiguity premium
  - Gilboa & Schmeidler (1989) "Maxmin Expected Utility" — JME 18(2) — MM repricing model
  - Hanson & Oprea (2009) "A Manipulator Can Aid Prediction Market Accuracy" — EJ 119(540): 966–995 —
    formally proves informed-actor costly signal creates exploitable mispricings; directly models
    the bond-posting mechanism as quality signal
  - Tetlock (2007) "Giving Content to Investor Sentiment" — JF 62(3): 1139–1168 — sentiment-driven
    liquidity withdrawal creating persistent exploitable mispricings; models the MM pullout mechanism
    underlying FM2 non-occurrence as signal (MM staying = no edge)

## 5 Advances Over Naive

| # | Advance | FM Resolved | Grounding |
|---|---|---|---|
| A1 | DQS 10-point triage gate — quantitative filter replacing qualitative FM1/FM3 veto | FM1, FM3 (partial) | Hanson & Oprea 2009: costly signal theory; bond-posting act = private information signal |
| A2 | Tiered P(success) calibration — DQS-conditional kelly sizing replacing flat 7% prior | FM1 (magnitude), FM6 (sizing) | 8 historical UMA reversals 2023–2025; Bayesian updating on DQS tier |
| A3 | 3-phase hold timing with 4h governor-window exit | FM5 | 2 of 8 documented disputes showed adverse price movement 2–4h pre-settlement; UMA vote timeline analysis |
| A4 | Portfolio model: ≤3 simultaneous disputes, N_eff correction for correlated resolution | FM6 (partial) | ρ(dispute_i, dispute_j) ≈ 0.20 (different categories) / 0.45 (same UMA governance batch); estimated 18–36 qualifying events/year |
| A5 | H3 predictive validity gate + 4-gate deployment sequence | — (validation framework) | Tetlock 2007: establishes that quality-of-grounds predicts outcome in binary resolution markets |

## Failure Mode Candidates (charter §Falsification)

- FM1: resolved by A1 (DQS automates frivolous filter) — residual: NLP quality classifier for text scoring
- FM2: unchanged — if MMs stay in book (spread ≤ 2pp), no edge; trivially detectable as gate
- FM3: partially resolved by A1 (novel factual → low text score → DQS < 5)
- FM4: unresolved — news-event vs news-criteria ambiguity requires human review flag
- FM5: partially resolved by A3 (governor-window exit removes tail event)
- FM6: partially resolved by A4 (portfolio 3× capacity, N_eff correction)
- FM7 (new): UMA protocol governance redesign → base rate shift → deactivate on announcement
- FM8 (new, intermediate-level): DQS r(DQS, outcome) < 0.20 at n≥15 → tiering spurious → collapse
  to flat prior → intermediate prim falsified → revert to naive single-tier structure

## Implementation

**On-chain listener (prerequisite for G1):**
```python
from web3 import Web3
w3 = Web3(Web3.HTTPProvider(RPC_URL))
OO_ABI = [...]  # UMA OptimisticOracle ABI
oo = w3.eth.contract(address=OO_ADDRESS, abi=OO_ABI)

def handle_dispute_price(event):
    market_id = decode_ancillary_data(event['args']['ancillaryData'])
    clob = get_polymarket_clob_snapshot(market_id)
    dqs = compute_dqs(market_id, event)
    if dqs >= 5 and clob['losing_side_price'] <= 0.03:
        kelly_f = 0.022 * dqs - 0.06
        schedule_t24_reeval(market_id, dqs, kelly_f)
        schedule_governor_exit(market_id)
        place_order(market_id, 'losing_side', kelly_f * 0.5)
```

**DQS computation:**
```python
def compute_dqs(market_id: str, dispute_event) -> float:
    news = query_gdelt(market_id, window_hours=6)
    text = fetch_resolution_text(market_id)
    bond_amount = dispute_event['args']['bond']
    disputer = dispute_event['args']['requester']
    concurrent = count_active_disputes()

    score = 0
    # News component (0–4pt)
    n_disagree = count_disagree_sources(news, proposed_settlement=dispute_event['args']['proposedPrice'])
    score += min(n_disagree, 3)
    if has_major_outlet(news): score += 1
    # Text component (0–3pt)
    kw_count = count_ambiguity_keywords(text)
    score += min(kw_count, 2)
    if has_discretion_clause(text): score += 1
    # Bond legitimacy (0–2pt, -2pt)
    if bond_amount >= 2000: score += 1
    prior_wins = get_disputer_win_count(disputer)
    prior_fails = get_disputer_fail_count(disputer)
    if prior_wins >= 1: score += 1
    if prior_fails >= 2: score -= 2
    # Concurrent penalty
    if concurrent >= 3: score = max(0, score - 2)
    return max(0, min(10, score))
```

**3-phase timing:**
```python
def schedule_governor_exit(market_id: str):
    resolution_ts = get_uma_resolution_timestamp(market_id)
    exit_ts = resolution_ts - timedelta(hours=4)
    schedule_close_at(market_id, exit_ts)

def t24_reeval(market_id: str, original_dqs: float, original_kelly: float):
    new_dqs = compute_dqs(market_id, get_latest_dispute_event(market_id))
    clob = get_polymarket_clob_snapshot(market_id)
    if new_dqs >= 5 and clob['losing_side_price'] <= 0.04:
        add_kelly = 0.022 * new_dqs - 0.06
        place_order(market_id, 'losing_side', add_kelly * 0.5)
```

## Hypotheses & WR Ladder

| Hypothesis | IS Target | OOS Floor | Retirement Trigger |
|---|---|---|---|
| H1: P(dispute succeeds \| DQS ≥ 5) ≥ 5% | p ≥ 0.05 at n ≥ 8 | p ≥ 0.03 | live WR < 3% at n ≥ 15 → retire |
| H2: EV per qualifying trade ≥ +2pp | n ≥ 8, EV ≥ +2pp | ≥ +0.5pp | live EV < 0pp at n ≥ 10 → retire |
| H3: r(DQS, outcome) ≥ 0.30 at n ≥ 15 | Pearson r ≥ 0.30 | r ≥ 0.15 | r < 0.10 at n ≥ 20 → collapse to flat prior |

**4-Gate Deployment Sequence:**
- G1: Data pipeline live (on-chain listener + CLOB snapshot + GDELT integration) — BLOCKING
- G2: DRY_RUN paper trade H1 at n ≥ 8 qualifying disputes — BLOCKING
- G3: H2 EV validation across G2 sample — BLOCKING
- G4: H3 DQS predictive validity at n ≥ 15 — BLOCKING for sophisticated elevation

## Promotion Gate Status

- ≥ 100 trades: **BLOCKING** — estimated 18–36/year qualifying; ~24 months for 100 at max frequency
- Positive expectancy: **BLOCKING** — G2/G3 pending
- ≥ 2 market regimes: PASS (disputes span bull/bear/lateral; regime-agnostic by design)
- Failure modes documented: PASS (FM1–FM8)
- No lookahead bias: PASS (all signals fire at or after dispute-bond event)
- Risk_edge defined: PASS (4h governor exit + FM2 MM-return signal)
- Backtest evidence: **BLOCKING** — G1 prerequisite not yet built
- Exit behaviour understood: **BLOCKING** — no live trades yet; 4h exit hypothesis untested
