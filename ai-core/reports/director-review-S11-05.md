# Director Review — S11-05

**Story:** POST /api/parallax/billing/checkout-session (5pts, Sprint-11)
**Branch / commit:** `feat/parallax-polish-round-2` @ `98cc7b3` (2026-06-08 19:40 +1000)
**Reviewer:** Director (Opus)
**Verdict:** **GO**

---

## Scope reviewed

- `lib/billing/checkout.ts` — pure builder for Stripe Checkout Session params (123 LOC)
- `lib/billing/customer.ts` — idempotent stripe.customers.create wrapper (68 LOC)
- `server/api/parallax/billing/checkout-session.post.ts` — endpoint glue (125 LOC)
- `tests/parallax/billing-checkout.test.ts` — 13 cases on the pure builder
- `tests/parallax/billing-customer.test.ts` — 4 cases on the customer helper
- PRD §S11-05 acceptance criteria (11 items, incl. the 3 Director mandates from S11-04 review)
- `progress.txt` block dated 2026-06-08 / S11-05

Local test run: `pnpm vitest run tests/parallax/billing-checkout.test.ts tests/parallax/billing-customer.test.ts` → **17/17 passed in 137ms**.

---

## Director-mandates from the S11-04 review

| # | Mandate | Present? | Tested? | Notes |
|---|---|---|---|---|
| 1 | Seed missing billing row at checkout with correct `beta_cohort` via `isBetaCohortSignup(now, BETA_CUTOFF)` | YES — `checkout-session.post.ts` L64-73 imports `isBetaCohortSignup` from `~/server/utils/parallax-billing` and feeds it `config.betaCutoff` | YES — `isBetaCohortSignup` itself is covered by S11-04's `billing-beta-cohort.test.ts` (10 cases). The endpoint's seed path is exercised by the live Stripe-test smoke deferred to S11-11 (per the file comment) — acceptable because the predicate it composes is independently proven | Real, not theatre |
| 2 | Idempotency-Key on `customers.create` | YES — `customer.ts` L60-66 passes `{ idempotencyKey: 'parallax-customer-${userId}' }` as the second arg, structural-typed so the test can capture it | YES — `billing-customer.test.ts` cases 2 + 3 assert the exact key string, including the concurrent-Promise.all case proving both callers carry the same key. Case 4 asserts distinct keys for different users | Real, not theatre |
| 3 | Optional fail-open when BETA100 promo missing | YES — `checkout.ts` L98-115: when `betaCohort && !beta100PromotionCodeId`, sets `beta100Skipped=true`, drops `discounts`, KEEPS `trial_period_days=30`, AND re-enables `allow_promotion_codes` so the user can still type a code manually. Endpoint logs a `console.warn` with actionable remediation (set `PS_STRIPE_BETA100_PROMOTION_CODE_ID`) | YES — `billing-checkout.test.ts` "fail-open" case asserts all four outcomes simultaneously (skipped flag, trial retained, discounts undef, allow_promotion_codes true) | Real, not theatre |

All 3 mandates are present, tested, and correctly composed. Theatre check: passed.

---

## Checkout policy correctness

- **`discounts[] vs allow_promotion_codes` mutual exclusion** — correctly handled. Beta user with promo → `discounts` only. Beta user without promo (fail-open) → `allow_promotion_codes` only + trial retained. Non-beta → `allow_promotion_codes` only, no trial, no discount. The mutual-exclusion rule is asserted in test "does NOT enable allow_promotion_codes for beta users (Stripe forbids stacking with discounts)".
- **Trial only for beta_cohort** — `params.subscription_data!.trial_period_days = 30` is inside the `if (betaCohort)` branch; non-beta path asserts `trial_period_days` is `undefined`. Matches PRD AC #3 exactly.
- **`payment_method_collection: 'always'`** — Money-Maker bundle requirement. Present unconditionally on every params object; asserted in the "universal policy" test block.
- **Metadata propagation for the webhook** — `parallax_user_id`, `parallax_plan_id`, `parallax_billing_cycle`, `parallax_beta_cohort` are pinned on BOTH session.metadata AND subscription_data.metadata, plus `client_reference_id`. This is exactly what S11-06's webhook handler needs to look up the user without a DB join. Smart redundancy — Stripe's user lookup is dual-pathed (metadata primary, stripe_customer_id fallback per PRD), and this code already supplies both keys.
- **`automatic_tax.enabled: false`** — correct beta posture; revisit at $5K MRR per Money Maker. Asserted.

No tier mis-routing risk found: `planId` and `cycle` go in via the zod-validated body and flow into both the `priceId` lookup and the metadata fields. Webhook will receive the same plan/cycle the user clicked.

---

## Endpoint glue

- **Auth guard** — `requireParallaxUser(event)` is the first call inside the handler; throws 401 if the session cookie is absent or invalid. Matches PRD AC #4. `requireDatabase()` follows so a misconfigured prod surfaces 503 rather than a runtime crash.
- **Zod validation** — `BodySchema = z.object({ planId, billingCycle })` with `.safeParse`; on failure throws 400 with `parsed.error.flatten()` for client-readable errors. Matches PRD AC #1.
- **Fallback billing-row seed** — falls back to `upsertParallaxBilling(db, userId, { betaCohort: isBetaCohortSignup(...) })` when no row exists. Defensively covers users who predate the S11-04 signup hook AND any user whose signup-time seed silently failed (S11-04 logs warn rather than rolling back the signup). Mandate #1 satisfied.
- **`getRequestURL` origin handling** — `getRequestURL(event).origin` derives the success/cancel URL prefix at runtime, so the endpoint works on localhost, preview deploys, and the custom domain without code changes. Better than reading a static base URL from runtime config.
- **`success_url` discrepancy** — endpoint redirects to `/app/parallax?billing=success`, PRD §S11-05 description says `/app/parallax/today?billing=success`. The PRD path is stale: there is no `pages/app/parallax/today.vue`; the canonical post-login landing is `pages/app/parallax/index.vue`. Endpoint is correct, PRD wording is stale. NOT a blocker, but worth tightening the PRD when convenient.
- **Error path when `session.url` is missing** — explicit `if (!session.url) throw createError({ statusCode: 502, ... })`. Stripe should never return a session without a URL for `mode: 'subscription'`, but the explicit 502 is the right defensive call. Client gets a clean failure instead of a `TypeError` in the frontend.
- **`beta100Skipped` log** — actionable warn that names the missing env var. Will surface in production logs the moment the prod env is incomplete. Good operability hygiene.

---

## Risk surface for the live launch

| Risk | Surface | Verdict |
|---|---|---|
| Paying user gets the wrong tier | `planId` from zod-validated body → `priceId` from `getPriceId()` (round-trip-tested in S11-03) → echoed in metadata for the webhook | LOW — round-trip property holds |
| No trial when they should have one | Branch is `if (billing.betaCohort)`, where `billing` is either the loaded row OR a fresh seed that computed `betaCohort` via the same `isBetaCohortSignup` predicate the signup path uses | LOW — single source of truth |
| Double customer creation under concurrency | Stable Idempotency-Key per user; Stripe-side dedup | LOW — Stripe enforces server-side |
| Revenue-lossy fail-open | When BETA100 promo missing: user still completes checkout, still gets the trial, still pays at day 30. Just misses the 50% discount and the warning fires in logs. Director's S11-04 mandate was explicit: "better to capture the signup than reject it" | LOW — fail-open is revenue-positive |
| Trial without card capture | `payment_method_collection: 'always'` is non-conditional in the builder. Cannot be skipped | LOW |
| Webhook can't match the session back to a user | Three lookup keys carried: `client_reference_id`, session.metadata.parallax_user_id, subscription_data.metadata.parallax_user_id. Plus the customer record itself has metadata.parallax_user_id (mandate #2's create call sets it). Four independent paths | VERY LOW — over-instrumented in our favour |

No revenue-leak vectors identified. The only behavioural deviation from "perfect" is the fail-open BETA100 path, which is itself a Director mandate and the right call.

---

## Sprint cadence

- **Days elapsed in 10-day window:** 1 of 10
- **Points shipped:** 17 of (rough total) ~35
- **Stories shipped today:** S11-01 (3) + S11-02 (3) + S11-03 (3) + S11-04 (3) + S11-05 (**5**) = 5 of 11 stories
- **Pace:** ~17 points/day. Sustained, this would clear the sprint in 2 days. Realistic expectation: the remaining stories (S11-06 webhook, S11-07 pricing wiring, S11-10/11/13 verification + smoke + launch checklist) are heavier on integration risk than line count. Confidence sprint lands well inside the 10-day window: HIGH.
- **Quality vs velocity tradeoff:** the 5pt story shipped with 17 unit tests + zero ESLint errors + clean typecheck + Director mandates folded BEFORE commit (per the progress.txt learning bullet). This is exactly the rhythm we want — quality and velocity are not in tension when the agent is folding review feedback into the same commit instead of leaving it for a follow-up.

---

## Required changes to the NEXT story (S11-06)

The S11-06 acceptance criteria are sound but two gaps deserve to be tightened **before** the agent starts:

1. **Make raw-body capture explicit in the acceptance criteria.** Nitro/h3 defaults to JSON-parsing the request body, which destroys the byte-for-byte signature input. The handler MUST use `readRawBody(event, false)` (or equivalent) and pass that Buffer to `stripe.webhooks.constructEvent`. Add an explicit AC: "Endpoint reads the body via readRawBody (Buffer), NOT readBody — verified by a test that signs a payload, mutates one byte, and asserts a 400."

2. **Idempotency must be checked BEFORE side effects, and the event-log insert is the atomic gate.** The PRD description says the right thing but the AC list doesn't pin it. Add: "Event-log INSERT … ON CONFLICT (event_id) DO NOTHING RETURNING happens BEFORE any parallax_billing upsert. If the RETURNING array is empty (replay), the handler returns 200 immediately and performs zero further DB writes — asserted by a test that replays the same event with a vi.fn-tracked upsert and confirms it was never called on the second run."

3. **Director-mandated, log-and-200 on unhandled event types.** Stripe sends ~150 event types; we handle 5. Unknown types should be logged at info level with `event.type` and `event.id`, then return 200 so Stripe doesn't retry forever. Add an AC. Test that any unhandled `event.type` (e.g. `customer.created`) is acknowledged with 200 and no DB writes.

4. **User-lookup fallback ordering must be tested.** The PRD already specifies "metadata.parallax_user_id primary, stripe_customer_id fallback." Pin it: a test where metadata is absent (legacy customer) must still resolve via the customer-id index, and a test where BOTH are absent must 200 + warn (not throw — same fail-open posture as S11-05's BETA100 path).

Items 1 and 2 are blockers for sign-off on S11-06. Items 3 and 4 are required-changes but cheap to fold in.

---

## Decision

**GO.** S11-05 ships clean. All three S11-04 Director mandates are real, tested, and correctly composed. The Money Maker policy bundle (card up-front, 30-day trial for beta, BETA100 auto-attach, fail-open on promo gap, no automatic tax until $5K MRR) is encoded faithfully. Risk surface for the live launch is acceptable across every dimension reviewed. Proceed to S11-06 with the four required-changes above folded into its acceptance criteria before the agent picks it up.
