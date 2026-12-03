# Director Review — S11-03: Plan → Stripe price ID mapping

**Commit:** `178c8be` on `feat/parallax-polish-round-2`
**Date:** 2026-06-08
**Reviewer:** Director
**Verdict:** **GO**

---

## 1. Director-mandated criteria — are they real?

Both folded in, both genuinely tested. Not theatre.

### (a) Round-trip `planIdFromPriceId(getPriceId(...)) === {plan, cycle}`

`tests/parallax/billing-plans.test.ts` lines 71–80:

```ts
for (const plan of PARALLAX_PLAN_IDS) {
  for (const cycle of PARALLAX_BILLING_CYCLES) {
    const id = getPriceId(plan, cycle, STUB)
    const back = planIdFromPriceId(id, STUB)
    expect(back, `round-trip ${plan}/${cycle}`).toEqual({ plan, cycle })
  }
}
```

This iterates the canonical enums (not a hand-written 4-tuple), so the round trip is asserted exhaustively for the cartesian product the enums define, and it stays correct if a third tier is added later. The companion test (lines 82–91) ensures no two combos share a price ID — catches the failure mode where a copy-paste error makes Focus-Monthly and Life-Monthly resolve to the same Stripe ID, which would round-trip individually but collapse the tier mapping. Both points the S11-02 review was worried about for S11-06 are covered.

### (b) Empty-string safety (the `process.env.X || ''` trap)

Three layers, all worth the keystrokes:

1. **Forward direction** (line 34): `getPriceId('focus', 'monthly', { ...STUB, psStripePriceFocusMonthly: '' })` throws. Truthy-check `if (!value)` in `plans.ts:59` handles both `undefined` and `''` correctly.
2. **Reverse direction with empty caller** (line 67): `planIdFromPriceId('', partial)` returns `null` even when one config slot is also `''`. The `candidate && candidate === priceId` guard at `plans.ts:84` is what makes that work — `candidate` truthy-check shortcuts the `'' === ''` accidental match.
3. **Reverse direction with unknown ID** (line 58): standard null path.

Walked the code: if `nuxt.config.ts:133-136` resolves any of the four env vars to `''` (the `|| ''` fallback), forward lookup fails loud at first use, reverse lookup mis-routes nothing. The S11-06 webhook-mis-routing bug the S11-02 review flagged is structurally foreclosed.

## 2. Forward + reverse correctness — will S11-05 / S11-06 break?

Audited against how the next two stories will actually call this.

| Caller | Pattern | Verdict |
|---|---|---|
| S11-05 Checkout Session | `line_items: [{ price: getPriceId(planId, billingCycle), quantity: 1 }]` after `zod.parse` on the body | **Safe** — the Zod parse on `{planId, billingCycle}` will narrow to the typed enums before this is called, so `getPriceId` only ever receives valid literals. If `.env` is incomplete, the throw happens server-side before Stripe sees a malformed `price: ''`, which is exactly what we want. |
| S11-06 Webhook | `planIdFromPriceId(event.data.object.items.data[0].price.id)` | **Safe** — returns `null` on unknown IDs (e.g., after a live Stripe price remodel), letting the handler log + return 200 instead of crashing the endpoint and triggering Stripe retries. The doc comment at `plans.ts:71-75` says exactly this. |

The `configKeyFor()` helper is a closed-form mapping (`plan === 'focus' ? 'Focus' : 'Life'`), so as long as the four `psStripePrice…` keys in `nuxt.config.ts:133-136` keep their existing names, the lookup table is fixed at compile time. **Verified by grep** — those four keys in nuxt.config.ts match the four fields in `PriceIdConfig` exactly. No drift possible without a type error.

One subtlety worth a sentence: `resolveConfig()` casts `useRuntimeConfig() as unknown as PriceIdConfig`. That's the right escape hatch (Nuxt's auto-generated RuntimeConfig type is much wider), and the structural narrowing means any of the four fields being absent at boot would be caught immediately by the first call site. Accepted.

## 3. Type safety — bypass routes?

Tried four. None work.

1. **Pass a wrong literal string.** Both function signatures take `ParallaxPlanId` / `ParallaxBillingCycle`, which are `'focus' | 'life'` and `'monthly' | 'annual'` derived from the `as const` arrays. A caller writing `getPriceId('pro', 'monthly')` fails at compile time. ✓
2. **Inject a malformed config stub.** `PriceIdConfig` is `{ psStripe…: string }` × 4, all required. Tests inject only the typed stub. ✓
3. **Cast away.** `useRuntimeConfig() as unknown as PriceIdConfig` is the only `as` cast in the file. It's the *receiver* end of the runtime boundary (where escape hatches belong), not the *caller* end. ✓
4. **String coercion of an arbitrary value.** Both functions are pure — they don't accept `unknown` and don't widen anywhere. ✓

Note for S11-05: the Checkout endpoint must `z.enum(['focus', 'life'])` + `z.enum(['monthly', 'annual'])` on its body. The string literal types in `plans.ts` are the canonical shape — reuse them via `z.enum([...PARALLAX_PLAN_IDS])` rather than duplicating the array. Folded into S11-05's existing acceptance criteria (already says "Zod-validates body; rejects unknown plan / cycle"). Nothing to add.

## 4. Throw message — developer UX

The throw at `plans.ts:60-62`:

> `Stripe price ID missing for plan=focus cycle=monthly. Set PS_STRIPE_PRICE_FOCUS_MONTHLY in parallax-studios/.env (run scripts/billing/setup-stripe-beta.py to create the Stripe resources first).`

Three things a stuck developer needs to see, all three are present:

1. **The exact .env line to fix** — `PS_STRIPE_PRICE_FOCUS_MONTHLY`. The `envNameFor()` helper does direct interpolation rather than camelCase-regex-conversion. Progress.txt notes the initial regex implementation was a foot-gun (the `ps` prefix double-underscored after `toUpperCase()`); rewriting to interpolation from the source enums is shorter *and* correct. Tested at line 39–42 of the spec.
2. **What to do if .env is empty** — point at `scripts/billing/setup-stripe-beta.py`. Tested at line 44–47. The dev who's never seen this codebase knows exactly which script provisions the IDs.
3. **The repo path** — `parallax-studios/.env`, not just `.env`. In a workspace with seven projects, this disambiguation matters.

This is what fail-loud looks like: the error message is also the runbook. No improvement to suggest.

## 5. Sprint-11 timeline check

Day 1 ends: 3 of 11 stories complete (S11-01, S11-02, S11-03). 8 stories in 9 days. 10-day target 2026-06-18 holds.

- Heaviest remaining: S11-05 (5pt — checkout session, beta-cohort branching, BETA100 promo attach, `payment_method_collection: 'always'`) and S11-06 (5pt — webhook with signature verification, idempotency, three event-handler branches).
- Day 1 produced 24 new tests + 218 LOC of new code with zero rework. Pace is healthy. Director-mandated criteria for S11-03 added negligible scope (~30 lines of test) — proof the review loop is paying for itself.
- S11-04 (next, 3pt) is the simplest "stories ahead" — modify signup, insert one billing row, three pglite cases. Should be a half-day, leaving day 2 free for S11-05 prep.

**Tracking ahead of plan.** No re-baselining needed.

## 6. Required change to NEXT story (S11-04 — Beta cohort flag)

S11-04 will modify `server/api/parallax/auth/signup.post.ts` to insert a `parallax_billing` row on every signup with `beta_cohort` set to `signupTime <= BETA_CUTOFF`. Acceptance criteria are mostly solid. **One mandatory addition, one optional:**

**Mandatory:** *The signup → billing-row insert must go through `upsertParallaxBilling()` (the helper added in S11-02), not a raw `db.insert(parallaxBilling).values(...)`.* Two reasons. (a) Consistency — S11-02 already established this helper as the canonical write path so `updated_at` stays monotonic; bypassing it for the first write means new signups land with an `updated_at` that won't advance until the next event. (b) Idempotency — the existing acceptance criterion "Re-running signup for an existing email returns 409 and does not duplicate billing rows" is exactly the helper's contract (it patch-merges on conflict). Hand-rolling a second insert path is how the helper drifts. Add: *"The new billing row is created via `upsertParallaxBilling(db, userId, { betaCohort, planId: 'focus' })`, not a raw insert."*

**Optional but valuable:** *Add a test case where `BETA_CUTOFF` is set to a value in the past at signup time, and `BETA_CUTOFF=''` (the empty-string case again — `process.env.BETA_CUTOFF || ''` arrives as `''`).* The existing criterion `"BETA_CUTOFF unset is treated as 'beta is on' (default fail-open during dev)"` should explicitly include the empty-string equivalent, since `nuxt.config.ts` will route both `undefined` and unset env to `''`. Without this, a deploy with the env var blanked accidentally flips beta off for everyone — silent failure of the dev-fail-open intent. One extra pglite case.

## 7. Verdict rationale

**GO.** Not "GO with note."

- Both mandated criteria are tested with the right shape (cartesian loops, not hand-written tuples), the right semantics (strict equality on the round trip, null-return for empty-string), and the right rationale (each test has a comment naming the bug it forecloses).
- Forward + reverse mapping is structurally sound for S11-05 and S11-06 — confirmed by walking how each downstream caller will use it.
- Type safety is airtight; the one `as unknown as` cast is on the correct (boundary) end.
- Throw message is the runbook. Devs will not need to read this code to debug an empty env var — the error tells them everything.
- Sprint pace is ahead of the 2026-06-18 target.

S11-04 carries one mandatory addition (route signup-time inserts through `upsertParallaxBilling`) and one optional one (empty-string `BETA_CUTOFF` case). Both are small. Move.
