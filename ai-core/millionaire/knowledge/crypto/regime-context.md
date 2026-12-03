# Crypto Regime Context — Project Millionaire

**Purpose:** running log of the current crypto market regime, consulted by `regime-detector` at step [3]. Append-only. Oldest-first. Each entry is a dated snapshot of the regime view + the evidence behind it.

## Schema

Each dated section:

```
## YYYY-MM-DD — <short label>

- regime: trending | ranging | mean-reverting | vol-expansion | vol-compression | risk-on | risk-off
- confidence: 0–5
- evidence:
  - <funding, basis, realized vol, correlation to equities, ETF flows, etc.>
- implications:
  - <which prim classes are likely to work / fail in this regime>
- set_by: <agent or operator>
```

## Entries

## 2026-04-22 — bootstrap

- regime: UNKNOWN
- confidence: 0
- evidence:
  - no snapshot yet; awaiting first regime-detector pass
- implications:
  - until this file has ≥1 confident entry, all regime-match scores default to 2 (let conductor decide)
- set_by: bootstrap
