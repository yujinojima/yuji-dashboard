---
name: Speaker-Weighted Earnings Call Sentiment Long-Short
id: speaker-weighted-earnings-sentiment
vertical: equities
sophistication: intermediate
tags: [nlp, earnings, sentiment, speaker-role, finbert, long-short]
sources: [earnings call transcripts, FinBERT, CRSP returns]
created: 2026-04-22
cycle: 20260422T132120Z
novelty: 4
evidence: 4
testability: 3
---

## Hypothesis
Weighting earnings call sentence-level sentiment by empirically derived speaker-role weights — Analyst 49%, CFO 30%, Executive 16%, Other 5% — produces a section-weighted sentiment score with OOS Spearman IC ≈ 0.142 (vs 0.115 equal-weight), generating statistically significant monthly long-short alpha over 2015–2025 across 16,428 S&P 500 transcripts. Source: Sidhu, Fan, Pishgar 2026.

## Setup → Trigger → Reaction
- **Setup:** Parse earnings call transcripts by speaker role (diarize or use transcript metadata). Score each sentence with FinBERT. Aggregate into section-weighted score using empirical weights. Compute score delta vs prior quarter for momentum variant.
- **Trigger:** Earnings call transcript available (within 24h of call completion).
- **Reaction:** Rank coverage universe by section-weighted sentiment score. Long top quintile, short bottom quintile. Hold until next earnings event or 30 calendar days.

## Agents Involved
- **Sell-side analysts (49% weight)** — questions reveal private information extraction attempts; their tone is the strongest predictor
- **CFO (30%)** — forward guidance framing, conservative by training → negative CFO tone is high-signal
- **CEO/Executives (16%)** — strategic narrative; lower predictive weight vs CFO
- **Retail/other (5%)** — noise; minimal weighting

## Signals
1. Section-weighted composite sentiment score (primary)
2. CFO sub-score delta vs prior quarter (forward guidance shift)
3. Analyst tone divergence from executive tone (analysts bullish, executives cautious = risk flag)
4. Score vs consensus EPS surprise interaction (sentiment independent of beat/miss)

## Falsification
- Null: section-weighted IC not statistically greater than equal-weight IC in post-2025 OOS holdout (p > 0.05 on IC difference).
- Testable with public transcripts (Seeking Alpha, company IR) + FinBERT via HuggingFace.
- Speaker weight robustness: re-estimate weights on rolling expanding window; check stability.

## Data Sources
- Earnings call transcripts: Seeking Alpha Earnings Call Transcripts, company IR pages, Refinitiv Eikon
- FinBERT (prosusai/finbert, HuggingFace)
- CRSP or Compustat 1-month and 3-month forward returns

## Regime Dependence
Signal expected strongest in high-uncertainty earnings environments (wide guidance dispersion, post-shock quarters). Likely compresses during consensus-beat streaks with low dispersion. No explicit regime gate in source paper — add cross-sectional earnings dispersion filter (e.g., IQR of EPS surprise distribution) before live deployment.
