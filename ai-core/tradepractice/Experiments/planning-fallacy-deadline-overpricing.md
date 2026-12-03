# Experiments — planning-fallacy-deadline-overpricing

## Cycle 3 — REFINE — 2026-04-26 — Implementer report

### Changes

- `polymarket-bot/src/tools/calibrate_planning_fallacy.py`: new file — standalone A9 calibration
  scan tool. Implements full A1 keyword classifier (TIER_A–D1), Gamma API resolved-market
  pagination, CLOB T-30d price fetch, premium computation, per-tier t-test, and A9 gate
  verdict (PASS/KILL/BORDERLINE/INCONCLUSIVE). Citing: planning-fallacy-deadline-overpricing
  intermediate prim (A9 gate spec, 2026-04-26 Cycle 3 REFINE).
- Prim file edited by analyst prior to implementer cycle (intermediate vault updated).

### A9 Calibration Scan Results

**Methodology:**
- Source: Gamma API resolved markets (`active=false&closed=true`)
- Sample: ~5000 resolved markets spanning offsets 0–8000 and 15000–24000 (dates: 2020–2025)
- Classifier: A1 keyword patterns applied to question text (see prim Implementation section)
- Price: CLOB `/prices-history` at T-30d (±3–7 day window); fidelity=1440 (daily)
- `premium_i = YES_price_T30d_i − resolution_indicator_i` (1=YES resolved, 0=NO)

**Raw data with T-30d prices (N=14 total):**

| Tier | endDate | T-30d YES | Resolved | Premium | Question |
|------|---------|-----------|----------|---------|---------|
| TIER_A | 2023-07-01 | 0.155 | NO | +0.155 | Will Dianne Feinstein resign by July 1? |
| TIER_A | 2023-08-31 | 0.050 | NO | +0.050 | Will the SEC approve BlackRock's Bitcoin ETF by August 31? |
| TIER_A | 2023-12-31 | 0.085 | NO | +0.085 | Will the SEC approve BlackRock's Bitcoin ETF by December 31? |
| TIER_A | 2024-01-15 | 0.810 | YES | −0.190 | Bitcoin ETF approved by Jan 15? |
| TIER_A | 2025-01-19 | 0.036 | NO | +0.036 | Will Biden resign before inauguration? |
| TIER_B | 2023-03-31 | 0.060 | NO | +0.060 | Will OpenSea announce a token by March 31? |
| TIER_B | 2023-05-31 | 0.040 | NO | +0.040 | Will OpenSea announce a token by May 31? |
| TIER_B | 2023-09-30 | 0.025 | NO | +0.025 | Will OpenSea announce a token by September 30? |
| TIER_B | 2023-11-30 | 0.655 | YES | −0.345 | Will Egypt open its border for Palestinian refugees by Nov 30? |
| TIER_B | 2024-03-31 | 0.050 | NO | +0.050 | Will OpenAI be for-profit by March? |
| TIER_B | 2024-03-01 | 0.070 | NO | +0.070 | Will OpenSea announce bankruptcy by March 1? |
| TIER_B | 2024-05-01 | 0.495 | NO | +0.495 | OpenSea token by May 1? |
| TIER_C1 | 2023-05-31 | 0.500 | YES | −0.500 | Will OpenAI release GPT-4 by May 31? |
| TIER_C2 | 2025-01-31 | 0.255 | NO | +0.255 | Abstract token launch by January 31? |

### Backtest Results

- Strategy: planning-fallacy-deadline-overpricing (Polymarket prim, DRY_RUN, paper-only)
- Backtest type: A9 retrospective calibration scan (not live-market backtest)
- Timerange: 2022–2026 resolved Polymarket markets
- Trades: N=14 (markets with T-30d CLOB price available)
- Profit (%): N/A (binary held to expiry; single-leg NO position)
- Win rate (%): N/A
- MFE (avg %): N/A
- MAE (avg %): N/A
- MFE capture ratio (%): N/A
- Premature exit rate (%): N/A
- Missed continuation rate (%): N/A
- Max drawdown (%): N/A

**Per-tier statistics:**

| Tier | N | mean_premium | emp_base_YES | p (one-sided, H1>0) | A9 gate |
|------|---|--------------|--------------|----------------------|---------|
| TIER_A | 5 | +0.027 | 0.200 (1/5 YES) | 0.331 | INCONCLUSIVE (N=5 < 10) |
| TIER_B | 7 | +0.056 | 0.143 (1/7 YES) | 0.281 | INCONCLUSIVE (N=7 < 10) |
| TIER_C1 | 1 | −0.500 | 1.000 (1/1 YES) | N/A | INCONCLUSIVE (N=1 < 10) |
| TIER_C2 | 1 | +0.255 | 0.000 (0/1 YES) | N/A | INCONCLUSIVE (N=1 < 10) |
| TIER_D1 | 0 | N/A | N/A | N/A | INCONCLUSIVE (N=0) |

**A9 gate verdict: NOT CLEARED — all tiers INCONCLUSIVE due to N < 10**

Kelly multiplier remains capped at 0.05× (paper-only mode, A9 uncleared).

### Data gap analysis

**Root causes of insufficient N:**

1. **CLOB era cutoff**: CLOB price history unavailable for pre-2022 markets (FPMM era).
   All 2020–2021 planning fallacy candidates returned `EMPTY` from CLOB API.

2. **Market scarcity**: Planning fallacy deadline markets are a small fraction of
   Polymarket's total market count. Across ~5000 resolved markets sampled (offsets
   0–8000, 15000–24000), only ~31 matched A1 classifier with resolution prices available,
   and only 14 of those had T-30d CLOB history.

3. **Short-horizon markets**: Many recent markets (2024–2025) were created with TTR < 60d,
   meaning T-30d is near or past creation date; price history window too narrow.

4. **Classifier coverage**: TIER_B classification mismatches — OpenSea token speculation
   markets (classified TIER_B) do not represent infrastructure planning fallacy;
   Egypt border (classified TIER_B) is geopolitical, not a project deadline.
   TIER_C1 single observation (GPT-4) is invalid — GPT-4 released 47 days before the
   market's endDate, so at T-30d the event had already occurred.

**To clear A9 (path forward):**
- Scan ALL ~25,000+ resolved PM markets (requires full pagination: ~50 pages of 500)
- Apply stricter TIER classifier to exclude non-planning-fallacy "deadline" markets
- Focus on TIER_A (legislative/regulatory) and TIER_C2 (crypto mainnet) where
  Polymarket has the most historical markets with clear planning fallacy mechanism
- Consider supplementing with manual labeling of edge cases

**Preliminary directional signal (not statistically significant):**
- TIER_A: mean_premium = +0.027 (positive direction; below 0.08 threshold)
- TIER_B: mean_premium = +0.056 (positive direction; contaminated by non-PF markets)
- Both positive premiums consistent with planning fallacy hypothesis but insufficient N
- TIER_C1 single observation invalid; TIER_C2 single observation consistent with PF

### Next Steps

- Analyst: expand A9 scan to full PM resolved database (~25k markets). Calibration tool
  `src/tools/calibrate_planning_fallacy.py` is ready; increase `max_pages=60` to `max_pages=500`
  and run overnight. Rate limit: 0.15s/call × 500 pages × ~avg 10 T-30d fetches per page ≈ 12h.
- Analyst: tighten TIER_B classifier to exclude corporate prediction markets (OpenSea, OpenAI
  governance); require explicit infrastructure/construction context.
- Analyst: TIER_C1 classifier needs "product already released at T-30d" exclusion check.
- Analyst: consider batching CLOB price history fetches using async httpx for speed.
- A9 remains UNCLEARED; paper-only mode with 0.05× Kelly cap until cleared.
