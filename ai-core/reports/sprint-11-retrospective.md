# Sprint-11 Retrospective

This retrospective is combined with the S11-11 per-story review at:

→ **`ai-core/reports/director-review-S11-11.md`** (canonical, full content)

See that file for:
- Per-story audit of S11-11 (the closer)
- Top 3 consequential catches from the per-story review chain
- Architecture coherence assessment of `lib/billing/` + `server/utils/` + `composables/`
- Live cutover risk analysis
- Pace vs. quality honest assessment
- Final verdict: **SHIP TO LIVE WITH PREFLIGHT**
- Top 3 things that made the sprint work
- Top 3 risks for live cutover
- ONE recommendation for Sprint-12

## TL;DR

- **11/11 stories, 35/35 points shipped on day 1 of a 10-day window.**
- Per-story Director review chain caught and folded in mandates BEFORE each story's commit (not as follow-up PRs).
- Three most consequential catches: `updated_at` monotonicity (S11-01 → S11-02), `readRawBody` + idempotency-before-side-effects (S11-05 → S11-06), `getRequestURL.origin` hardening (S11-08 → S11-09).
- Architecture is coherent: pure helpers in `lib/billing/`, single DB write path in `server/utils/parallax-billing.ts`, thin glue endpoints. One seam: E2E exercises helpers, not Nitro routes.
- Cosmetic: PRD records 35 points (correct); commit narrative says 37 — needs correction.
- **Verdict: SHIP TO LIVE WITH PREFLIGHT** (3 user-action items: webhook secret validation, Apple Pay file commit, points correction).
- **Sprint-12 recommendation:** Playwright/`$fetch` ring around the four billing endpoints + wire `verify-apple-pay-file.mjs` into prebuild. Closes the only gap Sprint-11 left open.
