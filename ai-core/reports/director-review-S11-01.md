# Director Review — S11-01: parallax_billing + stripe_event_log schema

**Commit:** `448708d` on `feat/parallax-polish-round-2`
**Date:** 2026-06-08
**Reviewer:** Director
**Verdict:** **GO with note**

---

## 1. What landed

- `lib/db/migrations/0033_create_parallax_billing.sql` — 3 enums (`plan`, `cycle`, `status`), 2 tables (`parallax_billing`, `parallax_stripe_event_log`), 2 indexes (status, partial on beta_cohort=TRUE).
- `lib/db/schema.ts` — Drizzle exports for both tables + drizzle-zod insert schemas (`InsertParallaxBillingSchema`, `InsertParallaxStripeEventLogSchema`).
- `scripts/apply-migrations.mjs` + `tests/parallax/setup.ts` PARALLAX_MIGRATIONS — both wired (the four-file rule from the agent's own learnings was followed).
- `tests/parallax/billing.test.ts` — 9 cases covering FK cascade, dual UNIQUE, zod enum rejection/acceptance, defaults, beta-cohort round-trip, event-log idempotency, event-log multi-type insert.
- Quality: vitest 82/82 + 1 skipped (no regressions), ESLint clean.

## 2. Correctness — does it meet what S11-02 → S11-11 need?

**Yes, with two minor gaps.** Walked the downstream stories:

| Story | Requires | Schema delivers? |
|---|---|---|
| S11-04 (beta cohort signup) | Pre-create row with `status='none'`, `beta_cohort` flag, optional `plan_id='focus'` placeholder | ✓ All columns nullable where needed; `status` defaults `'none'` |
| S11-05 (checkout-session) | `stripe_customer_id` upsert, lookup by user_id, read `beta_cohort` flag | ✓ UNIQUE + PK lookup paths both indexed |
| S11-06 (webhook) | Resolve user from either `customer_id` or `subscription_id`; upsert subscription state; idempotency via `event_id` | ✓ Both Stripe IDs UNIQUE; event-log PK + `ON CONFLICT DO NOTHING` proven by test (d) |
| S11-09 (portal) | Read `stripe_customer_id` for portal session | ✓ |
| S11-10 (`/billing/me` + banner) | Read `status`, `trial_ends_at`, `current_period_end`, `cancel_at_period_end`, `beta_cohort` | ✓ All present, server can compute `daysLeftInTrial` from `trial_ends_at` |
| S11-11 (E2E) | Full insert/update flow via pglite | ✓ Tests prove this already |

**Gap 1 — `updated_at` has no auto-update trigger.** Column has `DEFAULT NOW()` on INSERT but no `BEFORE UPDATE` trigger. The S11-06 webhook handler MUST set `updated_at: new Date()` on every upsert or the column will only ever reflect the INSERT time. This is a footgun — easy to forget, silent failure mode (no test will catch it because all values are valid). **Action: add to S11-02 acceptance criteria that the billing upsert helper sets `updated_at` explicitly.**

**Gap 2 — Drizzle schema is missing the partial `beta_cohort` index.** The SQL has `parallax_billing_beta_cohort_idx … WHERE beta_cohort = TRUE`, but `schema.ts` table-options callback only declares `statusIdx`. Drizzle introspection / `drizzle-kit push` would attempt to drop the partial index. Migrations are forward-applied via the hardcoded file list so this won't bite in production today, but it's a divergence. **Action: add the partial index to schema.ts via `.where()` in table options, or document the divergence in `progress.txt`.**

## 3. Risk — billing schema is hard to migrate later

Walked the schema with a "what will I regret in 6 months" lens:

| Item | Risk level | Notes |
|---|---|---|
| `parallax_billing_status` enum missing `'unpaid'` | LOW | Stripe `invoice.payment_failed` → S11-06 maps to `'past_due'`, but a direct `subscription.status='unpaid'` delivery would fail the enum. Adding an enum value later is one-line ALTER TYPE. Acceptable. |
| `parallax_billing_status` enum missing `'paused'`, `'trial_will_end'` | LOW | Same as above — Stripe has more statuses than the 6 chosen. The 6 cover the happy path. Can extend cheaply. |
| No `payload JSONB` on event_log | MEDIUM | Stripe lets you re-fetch by event_id, but having the raw payload for forensic debugging (and replay against new handler code) is cheap insurance. Adding later is a single ALTER + nullable column. Acceptable but flag for S11-06 to consider. |
| `plan_id` nullable | LOW | S11-04 plans to populate with `'focus'` placeholder. Nullable is correct — it lets S11-05 differentiate "never started checkout" from "started but Stripe webhook hasn't landed". |
| FK `ON DELETE CASCADE` | LOW-MEDIUM | Right call for a user-owned table, but: deleting a user with an active Stripe subscription will silently drop the billing record without cancelling the subscription. Mitigation belongs in a higher layer (user-delete endpoint must cancel Stripe sub first). **Flag this for whenever the user-delete path lands — not a Sprint-11 blocker.** |
| No `created_at` separate from `updated_at` | LOW | Cohort analytics ("how many users got billing rows in week 1") need a created_at. Workaround: query `parallax_users.created_at` via the FK. Acceptable for beta. |
| UNIQUE on `stripe_subscription_id` | CORRECT | One sub per user. If we ever support multi-sub-per-user (unlikely for this product), this becomes a 5-minute drop-constraint. |

**No CRITICAL or HIGH risks.** Gap 1 (`updated_at`) is the only thing I'd insist on fixing before S11-06 ships.

## 4. Sprint fit

Right depth. Schema + types + migration runner wiring + test coverage of the contract S11-02→11 build on. No premature optimisation (no analytics columns, no payload JSONB, no audit log) — exactly the minimum the next 10 stories need.

Codebase patterns documented in progress.txt are correct and reusable (the "4 files to update per migration" pattern especially — that's the kind of learning that prevents future Ralph stalls).

## 5. 10-day timeline

Critical path from the prior signoff: `S11-01 → 02 → 04 → 05 → 06 → 07 → 11`.

- Day 0 (2026-06-08): S11-01 lands clean. ✓
- Remaining 6 critical-path stories in 10 working days = average 1.7 days/story. Schema landed in 1 day with 9 tests and 4-file migration wiring, which is a healthy pace. Stripe SDK integration (S11-02) and webhook idempotency (S11-06) are the heavier stories — budget ~2 days each.
- Apple Pay (S11-08) is user-side / Stripe Dashboard and runs in parallel. Not blocked by code.

**On track for the 2026-06-18 GO date** assuming Ralph maintains current cadence and the preflight (Stripe keys, 6 Price IDs, BETA_CUTOFF env) is complete before S11-05.

## 6. Required changes to NEXT story (S11-02)

Add one acceptance criterion:

> The exported `upsertBilling()` (or equivalent helper) sets `updated_at: new Date()` on every UPDATE path. A test asserts that two sequential upserts produce strictly increasing `updated_at` timestamps.

This forecloses Gap 1 above before it becomes a webhook bug discovered in production.

Optional (not blocking, but cheap to add now):

> Schema.ts table-options reflects the partial `beta_cohort` index added in migration 0033, OR a note in progress.txt documents that the SQL migration is canonical and Drizzle introspection should not be used for this table.

## 7. Verdict rationale

**GO with note** because:
- Schema correctly meets every downstream story's read/write needs.
- Tests prove the load-bearing invariants (cascade, unique, idempotency, defaults).
- The two gaps (`updated_at` trigger, schema.ts partial-index divergence) are addressable in S11-02 without re-migrating.
- No CRITICAL/HIGH risks that warrant a HOLD or a schema rework.

Sprint-11 is on track. Move to S11-02.
