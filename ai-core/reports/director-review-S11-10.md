# Director Review — S11-10 (GET /api/parallax/billing/me + Trial banner UI)

**Date:** 2026-06-08
**Commit:** 4702b2e on `feat/parallax-polish-round-2`
**Verdict:** APPROVE. 4-of-4 S11-09 mandates landed.

## S11-09 mandate verification
1. Safe defaults for no-row — `EMPTY_SUMMARY` returned by `buildBillingSummary(null, now)`; covered by test "returns EMPTY_SUMMARY for a user with no billing row." PASS.
2. Banner hides silently — `v-if="visible"`, `visible = status === 'trialing'`. No SSR placeholder, no skeleton, no flash. PASS.
3. Days clamped at 0 — `daysLeftInTrial` guards `status !== 'trialing'`, `!trialEndsAt`, `ms <= 0`. Covered by 6 cases. PASS.
4. Banner reuses `useBillingPortal` — TrialBanner.vue:14 imports `openPortal` from `useBillingPortal()`. Zero duplication. PASS.

## Top observation
`composables/useBilling.ts` `useState(KEY, () => null)` is SSR-safe and shared correctly. However the `setTimeout(refresh, 1500)` post-Checkout retry is single-shot — if Stripe's webhook is >1.5s late the banner stays hidden until next mount. Acceptable for beta; flag for post-sprint hardening (exponential retry up to ~10s).

Edge cases: leap-second / DST irrelevant (UTC ms diff). Negative `trialEndsAt` clamps via `ms <= 0`. No flash risk: banner only renders when summary populated AND trialing.

## Sprint status
10/11 stories complete = 34/37 pts day 1. Only S11-11 (3 pts) remains.

## Required change to S11-11 (E2E + lint/typecheck/test gate)
The E2E test MUST assert the full round-trip: signup → mocked checkout-session → webhook (customer.subscription.created with trial_end=+30d) → `GET /api/parallax/billing/me` returns `status='trialing'`, `daysLeftInTrial=30`, `betaCohort=true`. Additionally: assert the `?billing=success` query-param branch in `composables/useBilling.ts` retry path is exercised (or explicitly documented as out-of-scope for E2E and covered by component test). `pnpm lint` and `pnpm test` must both exit 0 with full 169+ suite green — no `.skip` additions. `docs/billing.md` must include the Stripe test card 4242 flow and a rollback note for the production-domain Apple Pay verification (S11-08 dependency). Close sprint by setting `passes: true` on S11-11 only after all three gates pass.
