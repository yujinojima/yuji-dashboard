---
name: Earnings Call Speaker-Weighted Sentiment
id: earnings-call-speaker-weighted-sentiment
vertical: equities
sophistication: intermediate
impact: 4
confidence: 4
ease: 3
source: "Sidhu et al. (2026) arxiv:2604.13260 — 16,428 S&P 500 transcripts 2015-2025"
date_added: 2026-04-23
status: active
---

## Hypothesis

Post-earnings returns are predictable using FinBERT sentiment weighted by speaker role: analyst questions 49%, CFO commentary 30%, executive guidance 16%, other 5%. Section-weighted scoring achieves out-of-sample Spearman IC 0.142 vs 0.115 flat-weighted and generates monthly long-short alpha ~2%.

## Setup → Trigger → Reaction

- **Setup:** S&P 500 stock with scheduled quarterly earnings call; speaker-diarized transcript available within hours of call end.
- **Trigger:** Section-weighted FinBERT composite crosses ±1σ cross-sectional threshold within earnings date cohort.
- **Reaction:** Institutional NLP desks and sell-side amplifiers reprice over 1–5 trading days; analyst Q&A leads because it surfaces undisclosed risk — retail momentum followers enter days 2–3.

## Agents Involved

- **Institutional NLP desks:** parse transcripts within minutes, overweight analyst Q&A
- **Sell-side analysts:** post-call notes amplify signal and extend drift window
- **Retail momentum followers:** chase price move days 1–3 post-announcement
- **Market makers:** widen spreads into earnings, normalize post-call, reducing friction for signal execution

## Signals

1. **Speaker-weighted FinBERT score:** 0.49 × sentiment_analyst + 0.30 × sentiment_CFO + 0.16 × sentiment_exec
2. **Cross-sectional IC rank:** rank within earnings date cohort
3. **Long-short portfolio:** top quintile long / bottom quintile short, 1-month hold

## Falsification

- Walk-forward Spearman IC ≤ 0.06 on post-2024 out-of-sample transcripts
- Flat-weighted sentiment matches section-weighted IC on unseen data within 10%
- No significant alpha difference between analyst-heavy and CEO-heavy weighting schemes

## Data Sources

- Transcripts: Refinitiv, Bloomberg Earnings, or Seeking Alpha
- Speaker diarization: AWS Transcribe / AssemblyAI with role labels
- FinBERT: ProsusAI/finbert (HuggingFace)
- Returns: CRSP daily / Yahoo Finance

## Regime Dependence

- Degrades in VIX > 30 regimes where macro factors overwhelm earnings-specific information
- Stronger in mid/small-cap where institutional NLP coverage is sparse (wider mispricing window)
- Analyst weight advantage may compress post-AI-transcript-commoditization (monitor quarterly)
