# Director Review — S11-11 (Sprint-11 closer): Billing happy-path E2E + lint/typecheck/test gate

**Date:** 2026-06-08
**Commit:** `f01bb1a` on `feat/parallax-polish-round-2`
**Reviewer:** Director (Opus)
**Verdict:** **APPROVE — sprint closes**

This is the combined per-story review of S11-11 AND the Sprint-11 retrospective. The retrospective duplicate at `ai-core/reports/sprint-11-retrospective.md` is a pointer to this file.

---

## Part A — Per-story review: S11-11

### Scope reviewed

- `tests/parallax/billing-e2e.test.ts` (NEW, 276 LOC, 3 cases)
- PRD §S11-11 acceptance criteria (8 items, incl. 4 Director mandates from S11-10 review)
- `progress.txt` block dated 2026-06-08 / S11-11 + Sprint-11 closing notes
- Sprint-11 summary fields: `completedAt`, `dayShipped: 1`, `pointsShipped: 35 / pointsTotal: 35`

### S11-10 mandates — audit

| # | Mandate | Landed? | Evidence |
|---|---|---|---|
| 1 | Full round-trip in one composed test (signup → seed → ensureStripeCustomer → checkout params → webhook dedup → derive+upsert → /me summary) | ✓ | Test 1 walks every step in order, asserts at each layer |
| 2 | `daysLeftInTrial=30`, `status='trialing'`, `betaCohort=true` post-webhook | ✓ | Lines 190-195 |
| 3 | `pnpm lint` + `pnpm test` exit 0; no `.skip` added | ✓ | Full suite 172/172 + 1 pre-existing skipped; lint clean for Sprint-11 files (3 pre-existing `<br/>` warnings in pricing.vue copy noted) |
| 4 | docs/billing.md has 4242-card flow + Apple Pay rollback note | ✓ | Shipped in S11-08 (referenced, not re-shipped) |

All four met. Bonus: cases 2 + 3 (payment_failed mid-trial, FK cascade audit-trail preservation) were not asked for; they catch the two scenarios most likely to bite at launch.

### Quality of the composed E2E

The test reads like the runtime flow. Each section is labelled `=== N. <step> ===` and each assertion targets a real contract:
- **Idempotency key shape** — `parallax-customer-${user.id}` (not a generic random string) is asserted via `mock.calls[0]?.[1]`. If S11-05's idempotency key ever drifts, this fails.
- **Event-log dedup gate** — explicit replay-the-same-event check (line 176-181) asserts `returning([])` short-circuits. This is the actual contract the webhook endpoint relies on.
- **`updated_at` monotonicity** — line 215 asserts the lifecycle bumps the timestamp. The Director S11-01 mandate is exercised end-to-end here, not just in its unit test.

Layers it *does* skip: the actual h3 endpoints (`checkout-session.post.ts`, `webhook.post.ts`, `portal.get.ts`, `me.get.ts`). The test exercises every pure helper but not the endpoint glue — so a regression in `readRawBody`, header parsing, `getRequestURL(event).origin`, or status-code mapping would NOT be caught. That's the gap. For day-1 of a 10-day window, acceptable; before live cutover, a single Playwright test that hits the real Nitro routes through `$fetch` would close it.

### Verdict on S11-11: APPROVE

Sprint-11 is closed. `passes:true` flipped on S11-11; `pointsShipped:35, pointsTotal:35, dayShipped:1, completedAt:2026-06-08`.

### Minor flag

The S11-11 commit message and `progress.txt` closing notes both say **"37/37 points"** but the actual tally of the 11 stories is **35** (and `pointsShipped:35` in the PRD is correct). The 37 figure appears twice in narrative text. Cosmetic, but worth correcting before any external sprint demo to keep numbers consistent.

---

## Part B — Sprint-11 retrospective

### Did the per-story review chain catch real issues? Top 3 consequential catches

The chain demonstrably worked — every story from S11-02 onwards folded review-mandated changes in **before commit**, not as follow-up. The three most consequential:

1. **`updated_at` monotonicity mandate (S11-01 review → S11-02 implementation).**
   Demanded a single write helper (`server/utils/parallax-billing.ts:upsertParallaxBilling`) that bumps `updated_at` on every UPDATE path, plus a strict-inequality test. **What it prevented:** silently broken audit timestamps + impossible-to-debug "did the webhook actually fire?" support tickets. Without this, the Sprint-11 lifecycle would have shipped with multiple write paths racing the same column.

2. **`readRawBody` + signature contract + idempotency-before-side-effects (S11-05 review → S11-06 implementation).**
   Four interlocking mandates: raw body (Nitro's auto-JSON would have destroyed the signature input), `INSERT ... ON CONFLICT DO NOTHING RETURNING` ordering, unhandled-type noop, metadata→customer-id fallback. **What it prevented:** the highest-CVSS class of webhook bugs (replay attacks, signature bypass, double-charging, lost users on metadata gaps). Each of these is a launch-blocker class issue, caught pre-commit.

3. **`getRequestURL(event).origin` + always-fresh portal (S11-08 review → S11-09 implementation).**
   The return-URL hardening blocks open-redirect via spoofed `Host` header. The no-cache rule prevents stale 5-minute-expired portal URLs from being handed to users. **What it prevented:** a CVSS 6-7 open redirect (phishing pivot) and a generic source of "manage subscription button doesn't work sometimes" support load.

The chain's pattern — Director reviews story N, mandates land in story N+1, story N+1's review verifies them — is observably what kept the sprint from accumulating debt. The S11-11 E2E exercises every mandated fix.

### Architecture coherence — 10+ new modules under `lib/billing/`, `server/utils/`, `composables/`

The surface is coherent. Verified shape:

```
lib/billing/         (pure helpers — DB-injectable, Stripe-mockable, no nuxt imports)
  plans.ts           getPriceId / planIdFromPriceId (round-trip)
  customer.ts        ensureStripeCustomer (idempotency key)
  checkout.ts        buildCheckoutSessionParams (pure params builder)
  webhook-handler.ts deriveBillingOutcome + parallaxUserIdFromEvent
  portal.ts          createPortalSession (discriminated union return)
  me.ts              buildBillingSummary (ISO serialisation, clamped days)
  intent.ts          parseCheckoutIntent (login-page resume)

server/utils/
  stripe.ts          memoised HMR-safe getStripe()
  parallax-billing.ts isBetaCohortSignup / seedBillingForNewUser / upsertParallaxBilling (single write path)

server/api/parallax/billing/  (thin glue — 30-125 LOC each, no business logic)
  checkout-session.post.ts / webhook.post.ts / portal.get.ts / me.get.ts

composables/        (thin client wrappers — fail-soft, double-fire-guarded)
  useBillingCheckout.ts / useBillingPortal.ts / useBilling.ts
```

The discipline is real: **pure helpers in `lib/billing/`, single DB write path in `server/utils/parallax-billing.ts`, endpoints are glue.** This is the right shape for billing — pure helpers are exhaustively testable with pglite + structural mocks (no Stripe network), and the endpoint thinness means PR review of route changes stays small.

**The one seam that will bite:** the E2E test exercises the helpers in composition but **not** the four endpoints. If a refactor accidentally drops `readRawBody` or swaps `getRequestURL` for `event.node.req.headers.host`, the unit tests stay green and the bug ships. Sprint-12 should add a thin Playwright/`$fetch` ring around the four routes (1 happy path each).

### Live cutover risk — highest-probability day-of-launch failure

**Webhook signature verification fails in production because `PS_STRIPE_WEBHOOK_SECRET` is the wrong value.** This is the single most likely failure mode because:

- The secret is the only piece of the lifecycle that **cannot be tested in CI** (it's generated by Stripe Dashboard when the endpoint is registered, and the production secret is different from any test value).
- The endpoint's failure mode on a bad secret is a 400 from `constructEvent`, which Stripe retries with backoff (good) but the user-facing path between "Checkout completes" and "trial banner appears" stays broken until the secret is fixed (bad — first wave of beta users will think the product is broken).
- The S11-11 E2E mocks `constructEvent` entirely, so even a 100%-green test suite doesn't tell you the production secret is right.

**Mitigation that should ship before cutover:** a `scripts/billing/verify-webhook-secret.mjs` that sends a Stripe-CLI-generated test event against the production webhook URL and asserts the response is 200, not 400. Run it manually after registering the endpoint, before flipping live keys to the user-facing CTAs. Five minutes of work.

Secondary risks:
- **Apple Pay verification file** — `scripts/billing/verify-apple-pay-file.mjs` exists but isn't wired into prebuild yet (flagged in S11-08 review, still open). If the live file isn't downloaded + committed, Apple Pay silently degrades to "no payment method" on Safari — beta users will think checkout is broken.
- **`useBilling` 1.5s single-shot refresh** (S11-10) — if the Stripe webhook is >1.5s late after the user returns from Checkout, the trial banner stays hidden until next page mount. Acceptable for beta, but expect support tickets.

### Pace vs. quality — 35 points on day 1 of a 10-day window. Anything sacrificed?

Honest assessment: **very little, but specifically these:**

1. **No real endpoint-level test.** The E2E composes helpers; it doesn't hit the Nitro routes. This is the biggest hole and the right thing to close in Sprint-12.
2. **`useBilling` retry is single-shot.** Flagged in the S11-10 review as acceptable for beta, deferred to "post-sprint hardening." It's tech debt with a known shape.
3. **Apple Pay prebuild guard is dormant.** Script exists, isn't wired. The live launch checklist documents the manual step, so the guard would only catch regressions, not the first deploy.
4. **`<br/>` lint warnings in `pricing.vue`** — pre-existing, not from Sprint-11, but noted in the closing block. Cosmetic.

What was **NOT** sacrificed: schema integrity, idempotency contracts, signature verification, open-redirect protection, cross-user isolation, FK cascade semantics, audit-trail preservation. The load-bearing stuff has tests with the right shape (real DB, structural Stripe mocks).

The pace was sustainable because most stories were small (2-3 pts) and the two big ones (S11-01 5pts schema, S11-05 5pts checkout, S11-06 5pts webhook) were the ones that got the most review scrutiny. The chain caught issues at the layer where they were cheapest to fix.

---

## Final verdict: **SHIP TO LIVE WITH PREFLIGHT**

The product is launch-ready in test mode. Three preflight items gate live:

1. **Webhook secret validation** — register endpoint in Stripe live mode, copy `whsec_*` into `.env`, send a test event via Stripe CLI, assert 200. Five minutes.
2. **Apple Pay verification file** — download from Stripe Dashboard live mode, commit to `public/.well-known/apple-developer-merchantid-domain-association`, then wire `scripts/billing/verify-apple-pay-file.mjs` into `package.json` prebuild.
3. **Cosmetic** — correct the "37 points" narrative in the S11-11 commit message context / progress.txt to match the PRD's `pointsShipped: 35`.

All three are user-action / single-script items, not engineering work.

## Top 3 things that made Sprint-11 work

1. **Per-story Director review with mandates folding into the NEXT story before commit.** Not as follow-up PRs. This is the single biggest pattern from this sprint and should become standard for revenue-direct work.
2. **Pure helpers in `lib/billing/`, thin glue in routes, single write path in `server/utils/parallax-billing.ts`.** Testable, mockable, and the seam between helper and route is small enough that PR review stays cheap.
3. **Structural Stripe mocks (`vi.fn`) + real pglite, never real network.** Tests run in 137-249ms each; the E2E in <1s. Fast feedback loop = many tests = high confidence.

## Top 3 risks for live cutover

1. **Webhook secret misconfiguration on first live deploy** — the one thing CI cannot verify; 400s from Stripe with retry-backoff masks the breakage to anyone not watching Stripe Dashboard. (See preflight #1.)
2. **Apple Pay verification file missing** — silent degradation on Safari; beta users assume product is broken; guard exists but isn't wired. (See preflight #2.)
3. **Endpoint-level regressions invisible to current test suite** — `readRawBody`, `getRequestURL.origin`, header parsing, status-code mapping not in any test. A future refactor could ship a broken webhook with green CI.

## ONE recommendation for Sprint-12

**Ship a thin Playwright/`$fetch` ring around the four billing endpoints (one happy-path test per route) and wire `scripts/billing/verify-apple-pay-file.mjs` into prebuild.** Both are <1 day of work. They close the only gap Sprint-11's quality discipline left open: endpoint-glue regressions. Do this BEFORE any new revenue feature (cancellation, plan-switching, dunning emails) so Sprint-12's new code lands on a fully-asserted billing surface, not a half-tested one.
