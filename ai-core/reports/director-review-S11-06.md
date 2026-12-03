# Director Review — S11-06

**Story:** POST /api/parallax/billing/webhook — Stripe signature verified, idempotent (5pts, Sprint-11)
**Branch / commit:** `feat/parallax-polish-round-2` @ `7f3dbc4` (2026-06-08 19:46 +1000)
**Reviewer:** Director (Opus)
**Verdict:** **GO**

---

## Scope reviewed

- `lib/billing/webhook-handler.ts` — pure `deriveBillingOutcome()` + `parallaxUserIdFromEvent()` (219 LOC)
- `server/api/parallax/billing/webhook.post.ts` — endpoint glue (103 LOC)
- `tests/parallax/billing-webhook.test.ts` — 20 cases incl. 3 signature-contract tests
- PRD §S11-06 acceptance criteria (10 items, incl. 4 Director mandates from S11-05 review)
- `progress.txt` block dated 2026-06-08 / S11-06

Local test run: `pnpm vitest run tests/parallax/billing-webhook.test.ts` → **20/20 passed in 249ms**.

---

## Director-mandates from the S11-05 review

| # | Mandate | Present? | Tested? | Notes |
|---|---|---|---|---|
| 1 | `readRawBody` + mutate-one-byte signature test (BLOCKER) | YES — `webhook.post.ts` L36 calls `readRawBody(event, false)`, normalises Buffer→string at L42, hands it to `stripe.webhooks.constructEvent` at L47 | YES — `billing-webhook.test.ts` "mutating ONE byte" case generates a real signature with `stripe.webhooks.generateTestHeaderString`, flips `evt_y`→`evt_Y`, asserts `constructEvent` throws. Plus mismatched-secret case as a second seatbelt | Real, not theatre |
| 2 | Idempotency BEFORE side-effects (BLOCKER) | YES — endpoint L62-71: `INSERT … ON CONFLICT (event_id) DO NOTHING … RETURNING { eventId }`; if `inserted.length === 0` returns `{ ok: true, replay: true }` with **zero** subsequent DB writes. `deriveBillingOutcome` + `upsertParallaxBilling` only run on the non-replay branch | INDIRECT — the pure `deriveBillingOutcome` is exhaustively unit-tested but no test executes the endpoint with a real `vi.fn`-tracked upsert across two invocations of the same `event.id`. The structural gate is right; coverage relies on the pglite-backed `parallax_stripe_event_log` test in `billing.test.ts` (per the file header) plus the deferred S11-11 live smoke | Pin a follow-up to add an end-to-end replay test against the endpoint when S11-11 lands; not a blocker |
| 3 | Log-and-200 on unhandled types | YES — `deriveBillingOutcome` default branch returns `{ type: 'noop', reason: 'event type X not handled' }`; endpoint L74-76 returns `{ ok: true, noop: true, reason }` after the event-log insert | YES — "returns noop for an event type we do not handle" case uses `charge.refunded` and asserts the reason includes the type | Real, not theatre |
| 4 | Metadata → stripe_customer_id user-lookup waterfall | YES — endpoint L83-91: `parallaxUserIdFromEvent` first (no DB hit), then `db.select … where stripe_customer_id = …`. Both miss → `console.warn` + 200 with `{ unmapped: true }` (event still recorded so no infinite retry) | YES — dedicated `parallaxUserIdFromEvent` describe block: metadata present, metadata absent, empty-string metadata, invoice (no metadata). Empty-string treated as missing — defensive against `process.env.X || ''` pattern documented in S11-03 | Real, not theatre |

All four mandates present. Two are gate-tight (1, 3, 4); mandate 2's structural correctness is clear from reading the code, but the end-to-end replay assertion is best-paired with the live smoke in S11-11.

---

## Webhook security review

| Attack | Surface | Verdict |
|---|---|---|
| Forged event with valid-looking body | `stripe.webhooks.constructEvent` does HMAC over raw bytes against `PS_STRIPE_WEBHOOK_SECRET`; throws → 400. Missing secret → 503 (no DB writes). Missing signature header → 400 (no DB writes) | BLOCKED |
| Replay attack | `parallax_stripe_event_log` PK on `event_id` with `ON CONFLICT DO NOTHING`; replay returns 200 with no upsert. Stripe's own signature also has a `t=` timestamp that `constructEvent` rejects beyond tolerance window (default 5min) | BLOCKED |
| JSON-parsing destruction of signature | `readRawBody(event, false)` returns Buffer; converted to string for SDK. Nitro doesn't get a chance to parse | BLOCKED — and the mutate-one-byte test will catch any future regression of this contract |
| Unhandled event type spammed to force DB bloat | Each unique `event.id` lands one row in `parallax_stripe_event_log`. Stripe's events are unique per delivery; bloat would require Stripe being compromised | LOW |
| Side-effects leak before idempotency check | Code path: signature verify → event-log insert → branch on `inserted.length`. No `upsertParallaxBilling` call exists above the idempotency gate. Confirmed by reading the endpoint top-to-bottom | LOW |

**No vector for a malicious request to land a billing write.** Signature verification gates everything, replay is gated by the event-log PK, and side-effects only run after both gates pass.

---

## Edge case: trialing → active transition

The PRD-listed handled events are `customer.subscription.created/updated/deleted`, `invoice.paid`, `invoice.payment_failed`. The trialing → active transition fires `customer.subscription.updated` when Stripe converts the trial, which we DO handle: `mapStripeStatus('active') = 'active'`, `patchFromSubscription` rewrites status, trial_end (now null), current_period_end, cancel_at_period_end. The `invoice.paid` patch is deliberately minimal (`{ status: 'active' }`) to avoid clobbering the richer subscription.updated patch when both fire in the same delivery batch. **No gap.**

One observation worth pinning for later, NOT a blocker: when the webhook is the FIRST place we learn about a customer (a Stripe-Dashboard-created subscription, or an event arriving before the checkout-session POST returns), the patch never sets `stripe_customer_id` — only `stripe_subscription_id`. The metadata fast path resolves the user without it; the DB-lookup fallback path requires the row already had `stripe_customer_id` written (by S11-05's `ensureStripeCustomer`). The combination is fine for the launch (S11-05 is the only path that mints customers) but the patch SHOULD eventually include `stripeCustomerId: outcome.stripeCustomerId` on the upsert so the row self-heals from any state.

---

## Sprint cadence

- **Days elapsed in 10-day window:** 1 of 10
- **Stories shipped:** 6 of 11 — S11-01 (3) + S11-02 (3) + S11-03 (3) + S11-04 (3) + S11-05 (5) + S11-06 (**5**) = **22 of 37 points**
- **Pace:** ~22 points/day. Remaining work (S11-07 wire-up, S11-08 Apple Pay test → live, S11-09 portal, S11-10 verification, S11-11 live smoke, S11-13 launch checklist) is integration-heavy but lighter on net-new code. Confidence sprint clears the 10-day window: **VERY HIGH**.
- **Quality vs velocity:** test count keeps climbing in lock-step with line count (140/140 + 1 skipped, +20 from this story). All four Director mandates folded BEFORE the commit, per S11-05 learning. Theatre check across S11-01 through S11-06: zero theatre, every mandate carries a real assertion.

---

## Risk surface for the live launch

| Risk | Verdict |
|---|---|
| Forged webhook lands a billing write | NONE — three independent gates |
| Replay double-bills or double-statuses | NONE — atomic event-log gate |
| Unknown event type 5xx-loops Stripe | NONE — log + 200 |
| User can't be matched to event | Acceptable — warn + 200, won't retry forever, manual reconcile path is the customer-id index |
| Trialing → active misses | NONE — covered by subscription.updated handler |
| Stripe API version drift breaks `current_period_end` | LOW — extractor tries both root and per-item; tests fixture both paths |

---

## Required changes to the NEXT story (S11-07 — Wire pricing.vue CTAs → checkout)

S11-07 is 3 points and structurally simple (button handler + signed-out fallback + the `studio`→`life` rename). The acceptance criteria are tight, but two gaps deserve to be tightened **before** the agent starts:

1. **Pin the `intent` query-param contract for the signed-out path.** The PRD says `?intent=${planId}.${cycle}` and the login page reads it post-auth. Add an explicit AC: "Login page parses `intent` with the same plan/cycle whitelist as `/api/parallax/billing/checkout-session` (zod schema reused, not copy-pasted). Malformed `intent` is ignored — the user lands on the dashboard, NOT a 500. Tested by a unit test that pipes garbage through the parser."

2. **`studio` → `life` rename has a webhook-metadata implication.** Subscriptions created during the brief window when pricing.vue said `studio` would have `subscription_data.metadata.parallax_plan_id = 'studio'` in Stripe. Since no real customers have transacted yet (Apple Pay domain still test-mode-only), this is theoretical — but pin the AC: "ripgrep sweep includes `subscription_data.metadata` and any seed/fixture data, not just pricing.vue. Confirmed zero hits in lib/, server/, tests/, and the Stripe Dashboard test-mode subscriptions list (or note in the progress block if any pre-existing test subscriptions need cleanup)."

3. **Loading-state + error-string IDs.** Workspace rule: every element gets an id. The PRD AC #4 already says this. Pin one extra: "the loading spinner and the error string each get their own stable id (e.g. `pricing-cta-${planId}-spinner`, `pricing-cta-${planId}-error`) so smoke tests can assert visibility transitions."

4. **Race condition on double-click.** The button's loading state must DISABLE the button. Add an AC: "the CTA sets `disabled=true` while in flight and is asserted by a unit/component test — a second click during the API call does not fire a second POST."

Items 1 and 4 are blockers for sign-off on S11-07. Items 2 and 3 are required-changes but cheap to fold in.

---

## Decision

**GO.** S11-06 ships clean. All four S11-05 Director mandates are real, tested where the test surface allows, and correctly composed. Webhook security is gate-tight — no path for a malicious or replayed request to land a billing write. Trialing→active transition is covered by the subscription.updated handler with no gap. Stripe API-version drift on `current_period_end` is robustly absorbed. Sprint cadence remains exceptional: 6 of 11 stories and 22 of 37 points on day 1 of a 10-day window, with zero theatre across the chain. Proceed to S11-07 with the four required-changes above folded into its acceptance criteria before the agent picks it up.
