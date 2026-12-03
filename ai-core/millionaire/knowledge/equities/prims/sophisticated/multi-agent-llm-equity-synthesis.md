---
name: Multi-Agent LLM Equity Synthesis Signal
id: multi-agent-llm-equity-synthesis
vertical: equities
sophistication: sophisticated
impact: 4
confidence: 4
ease: 2
source: "Fatouros & Metaxas (2026) arXiv:2604.17327"
date_added: "2026-04-26"
---

## Hypothesis
Routing four specialist LLM agents (News, Fundamentals, Dynamics, Macro) through a synthesis agent generates a monthly equity direction signal with live, look-ahead-free validation. The multi-agent architecture captures orthogonal information dimensions that single-agent or ensemble-averaging approaches miss; the synthesis step provides non-linear integration that produces IC superior to any constituent agent alone. Validated via deployed MarketSenseAI system with live signal generation eliminating look-ahead bias.

## Setup → Trigger → Reaction
- **Setup**: At month-end rebalance window, each specialist agent independently analyzes its information domain for each covered stock. No inter-agent communication before synthesis.
- **Trigger**: Synthesis agent receives all four specialist outputs and issues directional thesis: {STRONG_BUY, BUY, HOLD, SELL, STRONG_SELL} with supporting rationale.
- **Reaction**: STRONG_BUY/BUY signals are entered at next open; portfolio held for 1 month. SELL signals are shorted or excluded from long book. Synthesis-driven long-short generates alpha over passive benchmark and random portfolio.

## Agents Involved
- **News agent**: NLP over recent press, earnings announcements, analyst report sentiment
- **Fundamentals agent**: earnings quality, balance sheet health, guidance revision direction
- **Dynamics agent**: price momentum, technical condition, realized vol regime
- **Macro agent**: sector macro tailwinds, rate sensitivity, FX exposure, policy risk
- **Synthesis agent**: non-linear integration of four specialist signals into directional thesis
- **Market participants** (reaction): monthly rebalancing flow absorbs signal with 1–3 day execution lag

## Signals
1. Synthesis agent conviction level: {STRONG_BUY, BUY, HOLD, SELL, STRONG_SELL}
2. Specialist agent agreement count: 4/4 agreement = highest conviction tier
3. Dynamics agent regime flag: confirming momentum strengthens conviction
4. Macro agent headwind/tailwind score: sector-level macro context
5. News agent sentiment delta (recent vs. prior month) — change in tone matters more than absolute level

## Falsification
- If synthesis IC = arithmetic average of constituent agent ICs, synthesis adds no non-linear integration value — pure ensemble
- If out-of-sample IC drops below 0.05 on a 12-month rolling forward window, system is overfit
- If signal requires T+3 or more for full execution at scale (liquidity/slippage), monthly alpha evaporates
- If removing any single specialist agent has < 10% IC impact, that agent is redundant — architecture simplifiable

## Data Sources
- News/earnings call transcripts: Refinitiv Eikon, Bloomberg Terminal, or AlphaVantage
- Fundamental data: SEC EDGAR, Compustat, FactSet
- Price dynamics: daily OHLCV + options market (for vol regime)
- Macro: FRED, central bank release calendar, sector ETF flows (XLF, XLE, XLK, etc.)
- LLM inference: Claude Sonnet 4.6 or Opus 4.7 for synthesis step; Haiku 4.5 for specialist agents

## Regime Dependence
- Monthly rebalancing cadence — signal is slow; not valid for intraday or weekly holding periods
- Macro agent weight should increase in high-rate / policy-dominated regimes (2022–present pattern)
- Dynamics agent weight should decrease in mean-reverting / low-dispersion regimes
- News agent weight should increase during earnings season (Feb, May, Aug, Nov)
- System validated live (no look-ahead) — regime-agnostic within equity universe, but holding period must match rebalance frequency
