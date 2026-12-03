# Director Review — S11-04: Beta cohort flag on signup

**Commit:** `e1b8755` on `feat/parallax-polish-round-2`
**Date:** 2026-06-08
**Reviewer:** Director
**Verdict:** **GO with note**

---

## 1. S11-03 mandates — folded in correctly?

Yes on the mandatory one, partial on the optional.

### Mandatory (route through `upsertParallaxBilling`) — ✓

`server/utils/parallax-billing.ts:45-53`:

```ts
export async function seedBillingForNewUser(
	db: BillingCapableDb,
	userId: string,
	now: Date,
	betaCutoffIso: string | undefined,
): Promise<ParallaxBilling> {
	const betaCohort = isBetaCohortSignup(now, betaCutoffIso)
	return upsertParallaxBilling(db, userId, { betaCohort })
}
```

Single composition: predicate → upsert. The S11-01-discovered `updated_at` footgun is structurally avoided because every write path now goes through one helper. The pglite test at line 105-116 asserts strict-monotonicity across two seed calls — the very assertion S11-02 added to its own suite, now defended at the signup boundary too. Good.

### Optional (empty-string `BETA_CUTOFF` test) — ✓ predicate, ✗ seed path

`tests/parallax/billing-beta-cohort.test.ts:64-66` covers the predicate with both `undefined` and `''`. The pglite-backed `seedBillingForNewUser` case at line 99-103 only tests `undefined`. Not a blocker — the predicate is the only branch where the empty-string distinction matters, and it's covered — but the symmetry is nice to have for the next dev who greps the test file looking for "what happens when BETA_CUTOFF is blanked in prod?" One added pglite case (call `seedBillingForNewUser(db, id, now, '')` → `beta_cohort: true`) would close it.

## 2. Additive-behaviour risk — does the try/catch preserve existing signup semantics?

Walked the four critical-path failure modes that existed before this commit. All preserved.

| Failure | Pre-S11-04 behavior | Post-S11-04 behavior | Verdict |
|---|---|---|---|
| `DATABASE_URL` unset | 503 at line 46 | 503 at line 46 — happens BEFORE the new try/catch | **Preserved** |
| Duplicate email | 409 at line 58 | 409 at line 58 — same | **Preserved** |
| `bcrypt.hash` fails | propagates, signup fails | propagates, signup fails — same (line 61, before new code) | **Preserved** |
| Initial user-insert fails | propagates | propagates — same (line 62, before new code) | **Preserved** |

The new code runs AFTER `parallax_users` insert succeeds. Three failure paths past that point:

5. **`seedBillingForNewUser` throws** — caught, logged via `console.warn`, signup continues. The user gets their `parallax_users` row, their verify token, their welcome email, and lands without a `parallax_billing` row. When they later visit `/checkout-session` (S11-05), the helper's upsert semantics create the row on demand — but with `beta_cohort=false` because the time-of-checkout is after BETA_CUTOFF for the unlucky few. **This is the one real risk.** Acceptable for a 3pt story given the consolation that S11-05 must handle the no-row case anyway, but it warrants a follow-up test in S11-11 (the E2E gate): "signup succeeds; billing row absent; first checkout creates it." I'd add this to S11-11's criteria rather than re-open S11-04.

6. **Verify-token insert fails (line 84-89)** — propagates, signup 5xxs, but user row + billing row are already committed. This was already a footgun pre-S11-04 (no transaction); not a regression.

7. **Welcome email fails (line 91)** — `sendWelcomeEmail` returns `{sent: false, reason}`, signup returns 200 with `emailSent: false`. Pre-existing behavior, unchanged.

**Dynamic import shape:** correct choice. `await import('~/server/utils/parallax-billing')` defers the module load to first use so that if the file ever introduces a top-level side-effect (e.g., a future getStripe() call at module scope, which would crash without Nitro context), the signup endpoint doesn't take collateral damage. Static import would couple boot-time semantics. Pattern matches the existing `await import('~/lib/db')` on line 49.

## 3. Fail-open policy on `BETA_CUTOFF` — right default?

**Yes, for the current sprint posture.** Long answer:

The predicate at `server/utils/parallax-billing.ts:30-35` returns `true` (beta-on) when:
1. `betaCutoffIso` is `undefined`
2. `betaCutoffIso` is `''` (the `process.env.X || ''` empty-string case)
3. `betaCutoffIso` is unparseable (`new Date('not-a-date').getTime()` returns `NaN`)

In dev, this is right: a fresh checkout without `.env` populated shouldn't lock new signups out of the trial. In prod, it's also right *for now* because: the BETA100 promo (S11-05) makes the trial effectively free anyway, and Stripe's `payment_method_collection: 'always'` ensures the card is captured up-front, so even if every signup falsely gets beta=true, the worst case is one extra month of $0 charge before auto-renewal. Compare to fail-closed: a config typo locks every signup out of the trial → support tickets, refunds, brand damage. Fail-open is the cheaper failure mode.

**However:** post-beta (after S11-11 ships), this should flip. Once the trial costs Stripe processing fees, leaving an unparseable cutoff defaulting to "everyone's on trial" is a foot-gun. I'll add a follow-up note to the post-Sprint-11 roadmap: "convert `isBetaCohortSignup` to fail-closed once BETA100 promo is retired." Not for S11-04, not for S11-05.

The progress.txt entry (line 8 of the S11-04 block) names this trade-off explicitly. Good documentation.

## 4. Boundary behavior — at-cutoff treated as "after"

`now.getTime() < cutoff.getTime()` is strict-less-than. At the exact millisecond `BETA_CUTOFF`, beta=false (no trial).

PRD line 1572 says "every new parallax_users row created on or before BETA_CUTOFF" — that wording is inclusive. The code is exclusive. Mismatch.

**Defending the code:** The probability of a signup landing on the exact millisecond is ~0, but the asymmetry matters at the cutoff *day boundary*. With `BETA_CUTOFF='2026-06-30T23:59:59Z'`, signups at `23:59:58.999Z` are beta, signups at `23:59:59.000Z` are not. The cutoff is meant to be a clean wall, not an inclusive ceiling. If the intent was "all of 2026-06-30 should be beta," set the cutoff to `2026-07-01T00:00:00Z`.

**Verdict:** the code is right, the PRD wording is loose. The test at line 56-60 asserts exclusive semantics deliberately and the comment at progress.txt names the call. No change needed; just align PRD copy when S11-11 closes the sprint.

## 5. Test coverage gaps the unit test can't see

Three the unit test won't catch — all minor for a 3pt story, none blocking GO:

1. **The signup HTTP handler's `try/catch` shape is itself untested.** If a future refactor accidentally moves the seed call BEFORE the user insert, the unit test still passes but the signup endpoint now fails for a missing-billing-row reason. A handler-level test (or the S11-11 E2E gate) would prevent this. Acceptable to defer to S11-11.
2. **`console.warn` is swallowed.** If the seed fails in prod, the warn lands in server logs but there's no metric / alert path. For a beta product this is fine; for billing, it's mediocre. Worth a Sentry/Pino-level log call instead of `console.warn` once an observability layer lands — out of scope for Sprint-11.
3. **Race: two simultaneous signups for the same email.** Existing code at line 52-58 is the SELECT-then-INSERT pattern (TOCTOU), pre-S11-04. The new billing seed inherits this — if two requests interleave between the `existing.length` check and the user insert, two signups could each try to seed billing for distinct users. That's fine (different `user_id`, different row), so S11-04 doesn't make this worse. Pre-existing concern.

## 6. Sprint-11 timeline check

Day 1 ends: **4 of 11 stories complete** (S11-01, S11-02, S11-03, S11-04). 7 stories in 9 days. 10-day target 2026-06-18 holds.

- Remaining points: 25. Done: 12. Pace is ~12 pts/day so far — that's anomalously fast because S11-01 through S11-04 are foundation work; S11-05 (5pt) and S11-06 (5pt) are the meat.
- Day 1 produced 116/116 tests + 4 commits with zero rework. Three Director reviews returned GO or GO-with-note in under a minute each. Loop is healthy.
- S11-04 added 10 new tests (predicate + pglite-backed seed + idempotency + multi-user) — the right scope for a 3pt story. Director-mandated S11-03 criteria added ~30 LOC of test, S11-04 absorbed both mandates with ~20 LOC of additional test code. The marginal cost of the review loop is approximately zero.

**Tracking ahead of plan.** S11-05 should be a full-day story (5pt, two new branches: card-required + BETA100 promo attach). If it ships on day 2, we have a 3-day buffer for S11-11 (the E2E gate).

## 7. Required change to NEXT story (S11-05 — POST /checkout-session, 5pt, biggest story in sprint)

S11-05's acceptance criteria already cover the eight checkout-session payload requirements (Zod validation, idempotent customer creation, conditional trial, conditional promo, payment_method_collection, etc.). Two mandatory additions, one optional, all flow from S11-04 review:

### Mandatory 1 — Handle "no parallax_billing row yet"

S11-04's try/catch means a small number of users in prod will sign up without a billing row (when the seed fails for any reason — DB hiccup, transient pglite quirk in tests, future schema-mismatch during a rolling deploy). S11-05's checkout endpoint MUST handle this case:

> **Add to S11-05 acceptance criteria:** *"If the user has no `parallax_billing` row at checkout time, the endpoint calls `upsertParallaxBilling(db, userId, { betaCohort: isBetaCohortSignup(now, process.env.BETA_CUTOFF) })` to create one before proceeding. The trial-period-days and promo-code branches then read the freshly-created row's `beta_cohort`. Test: delete the billing row for a signed-up user, hit /checkout-session, assert the response includes trial_period_days when the call would still be pre-cutoff."*

Without this, a failed S11-04 seed produces a silent regression: that user starts a paid subscription with no trial, no BETA100 discount. Cheapest fix to specify upfront.

### Mandatory 2 — Customer-create idempotency under concurrent calls

The PRD already says "Creates Stripe customer exactly once per user (uses existing stripe_customer_id on subsequent calls)." That's a SELECT-then-CREATE TOCTOU window — same shape as the existing signup race. Two concurrent /checkout-session calls for the same user can each see `stripe_customer_id IS NULL`, each call `stripe.customers.create`, and each persist a different `cus_…` ID. Stripe doesn't dedupe by metadata.

> **Add to S11-05 acceptance criteria:** *"After `stripe.customers.create`, the `stripe_customer_id` is persisted via `upsertParallaxBilling(db, userId, { stripeCustomerId })`. If the persist would overwrite an existing non-null `stripe_customer_id` (i.e., two concurrent calls), the endpoint reads-back, keeps the earlier ID, and best-effort calls `stripe.customers.update(orphan_id, { metadata: { orphaned: 'true' } })` so we can vacuum dupes later. Test: simulate two parallel /checkout-session calls; assert exactly one final `stripe_customer_id` persists."*

This is fiddly but the right time to specify it. The webhook (S11-06) will reconcile on `customer.subscription.created` anyway — but cleaner not to need to.

### Optional — Promo-code resolution failure mode

`PS_STRIPE_BETA100_PROMOTION_CODE_ID` arrives as `''` if unset (same env-fallback pattern as S11-03's price IDs). If it's empty for a beta_cohort=true user, the current spec says "include `discounts: [{ promotion_code: PS_STRIPE_BETA100_PROMOTION_CODE_ID }]`" — which would send an empty string to Stripe and get rejected.

> **Add to S11-05 acceptance criteria (optional):** *"If `betaCohort` is true but `PS_STRIPE_BETA100_PROMOTION_CODE_ID` is empty/unset, omit `discounts` and log a warning. The user still gets the 30-day trial — they just don't get the auto-applied BETA100 code (they can type it manually since `allow_promotion_codes: true`)."*

Fail-open consistent with S11-04's posture: a missing promo env shouldn't lock the user out of the trial.

## 8. Verdict rationale

**GO with note.**

- Both S11-03 mandates folded in. Mandatory one (route through `upsertParallaxBilling`) is structurally honored — `seedBillingForNewUser` is a thin composition over the helper. Optional one (empty-string `BETA_CUTOFF` test) is covered at the predicate level; the pglite-backed seed test missed the empty-string case, which is the "note" but not a blocker.
- Additive try/catch shape preserves all four pre-existing signup failure modes (DATABASE_URL, duplicate email, bcrypt, user-insert). The fifth failure mode (seed itself fails) is correctly downgraded to a warn-and-continue — losing a billing row is recoverable via upsert; losing a signup is not.
- Fail-open default is right for the current sprint posture (BETA100 makes trial free; card captured up-front limits the financial blast radius). Should flip to fail-closed post-beta. Out of scope for S11-04.
- Strict-less-than boundary is correct semantically even though PRD copy is loose. Code wins.
- Test coverage is adequate for a 3pt foundation story. The signup-handler integration gap is real but small, and the right place to close it is S11-11 (E2E).
- Sprint pace remains ahead of the 2026-06-18 target. 4-of-11 done at day 1 is the right tempo for the foundation work; the two 5pt stories ahead will set the actual cadence.

S11-05 carries two mandatory criteria additions (handle missing billing row; customer-create concurrency) and one optional one (empty BETA100 env fail-open). All flow directly from S11-04's behavior. Move.
