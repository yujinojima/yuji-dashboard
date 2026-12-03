---
name: Multi-Agent LLM Equity Synthesis Monthly Long Signal
id: multi-agent-llm-equity-monthly
vertical: equities
sophistication: sophisticated
tags: [llm, multi-agent, fundamental, news, macro, monthly-rebalance]
sources: [news feeds, SEC filings, macro data, price-volume]
created: 2026-04-22
cycle: 20260422T132120Z
novelty: 4
evidence: 4
testability: 4
---

## Hypothesis
Routing four specialist LLM agents (News, Fundamentals, Dynamics, Macro) through a synthesis agent that issues monthly equity buy/neutral/sell recommendations generates statistically significant long-only alpha over S&P 500 passive benchmark. Published validation: live signals generated at each observation date (no look-ahead), OOS Spearman IC > 0 with statistical significance. Source: MarketSenseAI (Fatouros & Metaxas 2026).

## Setup → Trigger → Reaction
- **Setup:** For each stock in coverage universe, run four specialist agents monthly: News agent (sentiment/event flags), Fundamentals agent (financial statement signals), Dynamics agent (trend/momentum), Macro agent (sector/macro regime). Synthesis agent reads all four sub-reports and issues buy/neutral/sell with written thesis.
- **Trigger:** Monthly calendar rebalance (end-of-month).
- **Reaction:** Construct long portfolio from buy-rated stocks. Equal-weight or ICE-score-weight. Hold 30 days. Exclude stocks with synthesis agent conviction below threshold.

## Agents Involved
- **News specialist** — processes recent news sentiment and catalyst flags
- **Fundamentals specialist** — earnings trajectory, balance sheet signals
- **Dynamics specialist** — price momentum, trend, technicals
- **Macro specialist** — sector rotation, macro regime overlay
- **Synthesis agent** — integrates all four sub-reports into conviction-scored recommendation

## Signals
1. Synthesis agent recommendation (buy/neutral/sell)
2. Cross-specialist agreement score (4/4 consensus = highest conviction)
3. Fundamentals agent earnings trajectory flag
4. Macro agent regime tag (growth/defensive) — gates sector allocation

## Falsification
- Null: buy recommendations underperform passive S&P 500 benchmark in post-publication OOS holdout (2026+).
- Testable: replicate at each monthly rebalance using public LLM API, track realized 1-month forward Spearman IC. Must show IC > 0 at p < 0.05 over 24-month forward window.
- Signal crowding test: check if alpha erodes as MarketSenseAI gains adoption.

## Data Sources
- News: Bloomberg RSS, Finviz, Reuters
- Fundamentals: SEC EDGAR, Compustat, Refinitiv
- Dynamics: CRSP/Yahoo daily returns
- Macro: FRED, sector ETF returns (SPY sectors)

## Regime Dependence
Alpha expected to concentrate in high-dispersion fundamental environments (earnings season, high VIX). Likely compresses in low-dispersion momentum-dominated regimes where news/fundamentals are less differentiated. Macro agent provides partial regime conditioning but not full regime gating — add explicit VIX or cross-sectional dispersion filter for deployment.
