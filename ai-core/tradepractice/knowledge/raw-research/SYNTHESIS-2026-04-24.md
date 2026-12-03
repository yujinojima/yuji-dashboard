# Research Synthesis — 20-Agent Parallel Pass — 2026-04-24

**Method:** 20 independent research agents, each assigned a non-overlapping beat, each scoring candidates against a standardised 5-dimension setting-effect rubric (identity / backing / data access / timeframe fit / uniqueness vs existing registry). Reject threshold <25/50.

**Total candidates surfaced:** ~130 across 20 output files under `knowledge/raw-research/<beat>/2026-04-24.md`.
**Passed rubric (≥25/50):** ~95
**Strong tier (≥35/50):** ~50
**Top tier (≥40/50):** 27

---

## Top 27 candidates for library expansion — ranked by setting-effect score

### Tier A — 44+/50 (ship as naive prims immediately)

| Rank | Candidate | Score | Source beat | Mechanism |
|---|---|---|---|---|
| 1 | **lopez-de-prado-meta-labelling** | 47 | freqtrade-tail | Triple-barrier + meta-label wrapper — Pareto-improves any existing prim |
| 2 | **cdd-dormancy-flow-regime** | 44 | onchain-metrics | LTH *movement rate* (orthogonal to existing axis 18 LTH *cost basis*) |
| 3 | **ethena-usde-negative-funding-regime** | 44 | defi-yield | Funding-level regime (vs existing axis 32 funding *divergence*) |
| 4 | **stablecoin-lending-rate-spike-regime** | 44 | defi-yield | Aave/Compound spike = crypto credit-stress leading indicator |
| 5 | **eurusd-jpyusd-fx-momentum-btc-lead** | 44 | fx-rates-crypto | Menkhoff-Sarno canonical FX momentum → BTC lead-lag |
| 6 | **sofr-rates-expectations-regime** | 43 | fx-rates-crypto | Fed-funds expectations via FRED → crypto beta |
| 7 | **real-yield-surprise-btc-duration** | 43 | fx-rates-crypto | DFII10 daily surprise → BTC duration proxy |

### Tier B — 40-42/50 (draft this cycle)

| Rank | Candidate | Score | Beat | Mechanism |
|---|---|---|---|---|
| 8 | **hlp-vault-counter-flow-regime** | 42 | onchain-perpdex | Hyperliquid protocol-vault inventory as retail-exhaustion indicator (Sharpe 2.89 docs-verified) |
| 9 | **top-n-wallet-co-entry-clustering** | 42 | onchain-perpdex | K-of-N top wallets co-entering (Bayesian aggregation; refines hyperliquid-copy prim) |
| 10 | **options-block-trade-tape** | 42 | options-flow | Signed institutional flow (Pan-Poteshman 2006 RFS t>3.0) |
| 11 | **freqai-lstm-dynamic-weighted** | 42 | freqtrade-tail | PyTorch LSTM with per-indicator learned weights (fills deep-learning gap) |
| 12 | **lido-steth-discount-basis-unwind** | 42 | defi-yield | stETH/ETH discount basis with documented unwind dynamics |
| 13 | **vpin-toxicity-gate** | 41 | microstructure | López-de-Prado VPIN as swarm-wide adverse-selection suppressor |
| 14 | **cointegration-residual-reversion-intraday** | 41 | quantconnect | ADF cointegration on pairs + residual z-score entry (Sharpe 3.01 QC published) |
| 15 | **residual-factor-momentum-ff3** | 41 | quantconnect | Fama-French residuals then momentum on residuals |
| 16 | **nrpl-realized-cap-ratio** | 41 | onchain-metrics | Dollar-magnitude realised flow (vs per-coin SOPR) |
| 17 | **pendle-pt-yield-basis-dislocation** | 41 | defi-yield | Pendle PT mispricing vs implied fixed-yield curve |
| 18 | **turn-of-month-flow-seasonality** | 40 | youtube-systematic | Lakonishok-Smidt calendar anomaly; replication-confirmed ≥1987 |
| 19 | **stablecoin-exchange-inflow-ssr-osc** | 40 | onchain-metrics | Dry-powder *deployment* (vs stablecoin *supply*) |
| 20 | **freqai-psi-adwin-governance** | 40 | freqtrade-tail | Population-stability-index + ADWIN drift detection (anti-prim governance) |
| 21 | **smart-money-vs-retail-cohort-divergence** | 40 | onchain-perpdex | Coinglass/ASXN top-cohort vs general ratio divergence |
| 22 | **funding-oi-joint-skew-reversion** | 40 | onchain-perpdex | Triple gate: funding percentile + OI skew + OI delta |
| 23 | **fomc-cpi-llm-hawk-dove-event-study** | 40 | llm-sentiment | LLM-classified macro event sentiment; complements axis 27 blackout |
| 24 | **crypto-equity-cross-signal-mstr-coin** | 40 | llm-sentiment | MSTR/COIN/MARA/RIOT SEC filings → BTC direction (Ante 2023) |
| 25 | **disposition-contrarian-unrealised-gain** | 40 | behavioural | Only `persistent` behavioural candidate; reuses axis 18 MVRV plumbing |
| 26 | **token-pead-guidance-drift** | 40 | behavioural | Post-earnings-drift transported to crypto (thin analyst coverage = persistent) |

### Tier C — 37-39/50 (draft next cycle)

27 more candidates in this band — see source reports for details. Highlights:

- **lorentzian-ml-knn-classifier** (38, tradingview) — only ML classifier in the library
- **etf-premium-discount-dislocation** (39, etf-cta-flow) — iNAV as AP-stress indicator
- **cot-non-commercial-extreme-reversal** (38, etf-cta-flow) — CME positioning percentile reversion
- **ornstein-uhlenbeck-spread-optimal-stop** (38, quantconnect) — OU-MLE optimal stopping
- **polymarket-combinatorial-bounds-arbitrage** (38, reddit-algo) — $40M realised arb per arXiv 2508.03474
- **intraday-option-reversals** (37, academic-deep) — Filippou dealer-inventory dislocation
- **post-earnings-announcement-drift-sue** (39, quantconnect) — SUE standardised earnings surprise
- **smb-stock-in-play-relative-volume-gate** (35, instagram-futures) — novel UNIVERSE GATE, not a directional signal
- **mancini-failed-breakdown-reclaim** (36, instagram-futures) — refinement for liquidity-sweep-reversal
- **book-flow-confluence-entry** (39, microstructure) — AND-gate composition of axes 24+26
- **clv-self-benchmark-meta-prim** (37, sports-analogue) — closing-line-value as prim-selection gate; ~20× statistical efficiency

---

## New research sources to add to pro-trader-sources.txt

Per `new-sources/2026-04-24.md` agent output — 7 new sources with functional RSS feeds, all ≥40/50 setting-effect:

1. Jane Street Tech Blog (41) — prop-firm engineering
2. Rob Carver / Investment Idiocy (44) — systematic futures, 12y public track
3. Quantitativo (42) — ML momentum + mean-reversion, Sharpe 1.38-1.78
4. Rzepczynski — Disciplined Systematic Global Macro Views (43) — trend/macro
5. Quantocracy aggregator (40) — fan-out quant-blog discovery
6. Glassnode Insights (43) — BTC on-chain, freqtrade-native
7. Coin Metrics State of the Network (43) — institutional on-chain + macro

Proposal file: `ai-core/tradepractice/research/new-sources-proposal.txt`. Merge after review.

---

## Source quality findings (per-beat)

Honest per-beat judgment — not every beat was productive:

| Beat | Verdict |
|---|---|
| **freqtrade-tail (GitHub)** | ★★★★★ — highest single-candidate score (47/50, meta-labelling) |
| **on-chain metrics / perpdex** | ★★★★★ — 11 candidates at ≥36, crypto-native mechanisms |
| **defi-yield-arb** | ★★★★★ — 7 candidates at ≥37, all crypto-native |
| **fx-rates-crypto** | ★★★★★ — 6 candidates at ≥36, FX/rates side unexplored before |
| **academic-deep (SSRN/ICAIF)** | ★★★★ — 2 solid drafts from venues arxiv missed |
| **quantconnect** | ★★★★ — 5 accepts, institutional-quality academic replication |
| **microstructure** | ★★★★ — 7 candidates, mostly orchestration/correction prims |
| **polymarket-native** | ★★★★ — 7 candidates, all novel vs existing polymarket prims |
| **llm-sentiment** | ★★★★ — 8 candidates, FOMC/equity-crypto cross-signal strongest |
| **options-flow** | ★★★★ — 7 candidates, block trade tape most novel |
| **etf-cta-flow** | ★★★ — 5 shortlist, CFTC/ETF data paths established |
| **youtube-systematic** | ★★★ — 3 drafts, TOM seasonality is the gem |
| **behavioural-anomalies** | ★★★ — 7 candidates, only disposition is `persistent` |
| **instagram-futures** | ★★★ — 1 draft + 3 pend; RTH-session dependency limits crypto transport |
| **reddit-algo** | ★★★ — 3 drafts, polymarket combinatorial arb reinforced |
| **tradingview** | ★★★ — 1 accept (Lorentzian ML) — library already dense in TA prims |
| **sports-analogue** | ★★★ — 3 drafts, CLV meta-prim is highest-leverage |
| **new-sources** | ★★★★★ — 7 new RSS-backed sources, all ≥40 |
| **twitter-crypto-quants** | ★★ — 1 weak draft; "positions and vibes, not reproducible rules" |
| **fx-carry / academic-deep overlap** | flagged for dedup during synthesis |

**Structural finding (consistent across beats):** Public social-media content (Twitter, Instagram) underperforms institutional/academic sources by 5-10× in per-hour prim yield. Institutional blogs (Jane Street, Carver, Glassnode Insights) + academic venues (SSRN, ICAIF) + GitHub deep-tail are the high-signal channels for library growth. Social media's best use is **lead generation** (pointing at named traders) not primary extraction.

---

## What this synthesis doesn't do

- Doesn't draft the top-27 as full library markdowns (~4000 lines of writing). That's the next step — budget-gate on operator approval.
- Doesn't run fidelity simulation. Backtest execution is a separate cycle after markdowns exist + handlers generated.
- Doesn't resolve N_eff correlation estimates against existing axes. Each new prim's `n_eff_correlations` field needs empirical measurement once data exists.
- Doesn't assign axis numbers. Promotion via `library/promote.py --commit --assign-axis` is the explicit gate.

## Recommended next steps (in order)

1. **Commit raw-research + this synthesis** (immediate, safety).
2. **Draft top-7 Tier A prims as markdowns** (next cycle, ~1000 lines).
3. **Add the 7 new sources** to `pro-trader-sources.txt` + re-enable the scraper cron.
4. **Re-run `library/audit.py`** to update gap matrix.
5. **Pick 3 Tier A prims with ready handlers** for backtest → promotion to sophisticated.
6. **Operator-gated**: fund polymarket wallet (unblocks combinatorial arb — separate synthesis already covers this).

---

Generated 2026-04-24 from 20 parallel research agents. Setting-effect rubric applied uniformly. See per-beat reports under `ai-core/tradepractice/knowledge/raw-research/*/2026-04-24.md` for full scoring details per candidate.
