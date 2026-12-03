# Experiments: pre-resolution-spread-compression-signal [axis:49]

## Cycle 2 — REFINE — 2026-04-26 — Implementer report

### Changes
- NONE — analyst-only cycle; implementer scope: nil

### Backtest Results
- N/A — no backtest this cycle

### Analyst Summary (from finding file)
- Intermediate prim advanced from A1–A7 to A1–A8
- FM6 (ODPS-score ≥ 4 false doubt signals) converted from unmitigable failure mode → formal preventive gate A8
- A5 reformulated: streaming-API update count → REST-snapshot observation count (operationally achievable)
- A7 given first empirical calibration anchor from IEM literature
- Naive file status: SUPERSEDED

### Next Steps
- TEST cycle required: pull N≥50 resolved political/macro CLOB datasets
- Apply all 8 gates (A1–A8) in order
- Report: compression_rate distribution, AUC vs price-only baseline, FM5 rate, FM9 rate, A8 hit rate
- Kill condition: AUC ≤ 0.55 across all gate combinations → retire
