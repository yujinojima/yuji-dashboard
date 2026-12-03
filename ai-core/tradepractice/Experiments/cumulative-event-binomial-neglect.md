# Experiments — cumulative-event-binomial-neglect

## Cycle 7 — REFINE — 2026-04-26 — Implementer report

### Changes

- `polymarket-bot/src/strategies/cumulative_event_binomial_neglect.py`:
  - Added `import datetime` (required by FM7 age gate)
  - Added `MARKET_MIN_AGE_DAYS = 7`, `P_SINGLE_MIN = 0.08`, `P_SINGLE_MAX = 0.35`
  - Added `ENTRY_WINDOW_MIN/MAX/MODE_B_CUTOFF/GAP_ADD_MODE_B` constants
  - Added `GDELT_VELOCITY_SKIP_MULTIPLIER = 4.0`
  - Added `_market_age_days(m)` helper — days from `start_date`; returns 0 on parse failure
  - Added `_entry_window_valid(k_remaining, k_total)` — returns `(valid, entry_mode, gap_add)`:
    Mode A (ratio ∈ [0.50, 0.85]) → gap_add=0.0; Mode B (ratio ∈ [0.25, 0.50)) → gap_add=+0.04
  - Added `gdelt_news_gate(entity)` — wraps `_GdeltGate.check()`; returns `position_scalar`;
    skips when `news_velocity_multiplier > 4.0×` (stub: UNAVAILABLE, so never skips)
  - **FM7 gate** in `scan()`: `_market_age_days(market) < 7 → continue`
    (cumulative-event-binomial-neglect cycle 7 REFINE; prevents new-market noise)
  - **FM8 gate** in `scan()`: `not (0.08 ≤ p_single ≤ 0.35) → continue`
    (cycle 7 REFINE; restricts to empirically calibrated p_single band)
  - **Entry window gate** in `scan()`: `_entry_window_valid(k, structure.k_total)` after n_threshold
    (cycle 7 REFINE; blocks too-early > 0.85 and degenerate-late < 0.25 entries)
  - **gap_add** applied to threshold: `threshold = _gap_threshold(mode) + gap_threshold_boost + gap_add`
    (Mode B series adds +0.04 above mode threshold)
  - **A6 GDELT call** replaced: `_GdeltGate.check()` → `gdelt_news_gate()`;
    `kelly_scalar` → `position_scalar` in sizing path
  - Reason string extended with `entry_mode` and `gap_add` fields

### Backtest Results

- Strategy: CumulativeEventBinomialNeglect (polymarket DRY_RUN)
- Mode: RESEARCH_BACKTEST_PENDING — all blocking gates uncleared
- Scanner: PASS (no errors; 0 CEBN signals in live scan — all markets either
  below liquidity floor, below age gate, p_single out of range, or K parser
  returning k_total=0 so entry window → NONE)
- Trades: N/A (DRY_RUN; G_PARSER + G_IS uncleared)
- Profit (%): N/A
- Win rate (%): N/A
- MFE (avg %): N/A
- MAE (avg %): N/A
- MFE capture ratio (%): N/A
- Premature exit rate (%): N/A
- Missed continuation rate (%): N/A
- Max drawdown (%): N/A

### Gate Status (unchanged — all uncleared)

| Gate | Status | Blocker |
|------|--------|---------|
| G_PARSER | UNCLEARED | Precision < 0.85 on N=30 spot-check not run |
| G_IS | UNCLEARED | N ≥ 15 Type I resolved PM markets not accumulated |
| G_AR1 | UNCLEARED | AR(1) Φ data source not available |
| G_DB.I | PARTIAL | FOMC/UNSC empirical priors exist; Gamma validation pending |
| G_CDF_PARSER | UNCLEARED | Mode D blocked |
| G_RHO | UNCLEARED | N < 10 co-filed pairs |
| G_GDELT | UNAVAILABLE | Stub; velocity gate will fire when G_GDELT cleared |

### Next Steps

- G_PARSER precision check: manual spot-check N=30 live FOMC/UNSC questions; confirm
  k_total extraction and entry_mode classification before any further refinement
- G_IS: once PM markets with "at least once in K" structure resolve (estimated 12–18
  months for N=15 Type I), run Mann-Whitney U test on entry-window-gated subset
- Anti-prim B monitoring: track IS WR disaggregated by entry_mode (A vs B) from first
  live signals to validate +0.04 Mode B gap_add is correctly conservative
- Anti-prim C: instrument G_PARSER miss rate once scanner runs on live market feed
