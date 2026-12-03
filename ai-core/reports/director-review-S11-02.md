# Director Review — S11-02: Stripe SDK + runtime config + .env.example

**Commit:** `ed449dd` on `feat/parallax-polish-round-2`
**Date:** 2026-06-08
**Reviewer:** Director
**Verdict:** **GO**

---

## 1. Director-mandated criterion — monotonic `updated_at`

The fix is real, not theatre.

`server/utils/parallax-billing.ts` is now the single write path. Every call constructs `const now = new Date()` and forwards it into both the INSERT branch (`values`) and the UPDATE branch (`updateSet`). There is no code path through this helper that skips the bump.

Test `(f) two sequential upserts produce strictly increasing updated_at` does what the criterion asked for:
- Uses `.getTime()` and `toBeGreaterThan` — strict inequality, not `>=`. A frozen column would fail here.
- Inserts a 5ms `setTimeout` between the two upserts. This is the only minor concern: on extremely fast (or extremely loaded) CI hardware where wall-clock resolution or scheduling delays misbehave, the gap could theoretically not advance. **But:** `new Date()` is constructed independently in each call (not reused), and 5ms exceeds the resolution of `Date.now()` on every modern OS. Acceptable. If it ever flakes, swap to `vi.useFakeTimers()` with explicit tick advancement — note this as a future hardening, not a blocker.

Bonus: the third test `(f) update path does not reset unrelated columns to defaults` catches the second subtle bug that a naive upsert helper would hit (re-applying schema defaults on UPDATE). Not asked for; correctly anticipated.

Gap 1 from the S11-01 review is closed.

## 2. SDK wiring

| Concern | Verdict | Notes |
|---|---|---|
| `apiVersion` omitted | **Correct call** | The progress.txt learning explains it: Stripe Node 22.x's TS types pin to one apiVersion string and rejects older literals. Letting the SDK default keeps types and runtime in lock-step. The standalone `setup-stripe-beta.py` uses raw HTTP with its own version header — fully independent, fine. |
| `globalThis.__parallaxStripeClient` singleton | **Correct** | Survives Nitro HMR (module-scoped `let` would not), keeps the keep-alive pool warm. Namespaced with `__parallax` prefix so it can't collide with another plugin. The `declare global { var … }` augmentation is the idiomatic Nuxt pattern. |
| "Throw on missing key" message | **Good** | Names the exact env var, tells the reader where to look (`scripts/billing/setup-stripe-beta.py`), and distinguishes prod-missing-env from local-incomplete-setup. Fail-fast at boot beats fail-at-customer's-first-charge. |
| Lazy via `useRuntimeConfig()` inside the function | **Correct** | Module-scope `useRuntimeConfig()` would crash on import because there's no Nitro context yet. Captured as a learning in progress.txt. |

No concerns.

## 3. Public/private split in `runtimeConfig`

Audited every key against the Stripe security model:

| Key | Placement | Correct? |
|---|---|---|
| `PS_STRIPE_SECRET_KEY` | `runtimeConfig` (private) | YES — exposing `sk_*` to the browser is the canonical Stripe breach. |
| `PS_STRIPE_WEBHOOK_SECRET` | private | YES — only used in webhook signature verification, server-only. |
| `PS_STRIPE_PRICE_*` (4 keys) | private | YES — price IDs are not secrets, but they're only ever read from server handlers (Checkout session creation), so private is the right side. If S11-07 needs them on the client later, S11-03's `getPriceId()` indirection lets you expose only the *result*, not the raw IDs. |
| `PS_STRIPE_BETA100_PROMOTION_CODE_ID` | private | YES — auto-attached server-side at Checkout creation, never read by client. |
| `BETA_CUTOFF` | private | YES — server-side cohort gate, no client need. |
| `PS_STRIPE_PUBLISHABLE_KEY` | `runtimeConfig.public` | YES — `pk_*` is *designed* to be public; required by Stripe.js for any client-rendered Element. |

Clean split. No leaks.

## 4. `.env.example` completeness

Walked it as a fresh dev would. A new collaborator clones, copies to `.env`, and runs:

1. Existing project vars present: `DATABASE_URL`, `RESEND_API_KEY`, `RESEND_FROM`, `ANTHROPIC_API_KEY`, `PARALLAX_JWT_SECRET`, optional Strava + Hevy. ✓
2. Sprint-11 vars present: all 9 documented in S11-02 acceptance criteria, with comments explaining where each comes from (`setup-stripe-beta.py` for the price IDs, `register-apple-pay-domain.py` referenced, S11-06 noted as the source for the webhook secret). ✓
3. `RESEND_FROM` is quoted — that's a real bash-sourcing gotcha, and the comment explains why. Good defensive habit. ✓
4. `BETA_CUTOFF` carries a default-locked value (`2026-06-30T23:59:59Z`) directly in the file, so it's both an example and a documented spec choice. ✓

A fresh clone can provision Parallax from this file plus the two billing setup scripts. The webhook secret is the one variable that *must* wait until S11-06 deploys an endpoint, and the file says so explicitly. No gaps.

## 5. Sprint-11 timeline

10-day GO target: 2026-06-18. Today: 2026-06-08.

- S11-01 + S11-02 complete on day 1. Two stories landed in one day with 12 tests, ESLint clean, full typecheck clean, Director's mandated fix integrated mid-story.
- Remaining critical path: S11-03 (2pt) → S11-04 → S11-05 → S11-06 → S11-07 → S11-11. Six stories in nine remaining days. Pace is healthy.
- Heaviest stories ahead: S11-06 (webhook idempotency) and S11-05 (checkout session with beta-cohort branching). Budget two days each; everything else is one day.
- S11-08 (Apple Pay domain registration) runs in parallel — Stripe Dashboard / domain verification, not code-blocked.

**On track for 2026-06-18 GO.** Ahead of where the S11-01 review projected.

## 6. Required change to NEXT story (S11-03 — Plan → price ID mapping)

S11-03 builds `lib/billing/plans.ts` with `getPriceId(planId, billingCycle)` and `planIdFromPriceId()`. The acceptance criteria already cover "throws on missing env" and "unit test covers all 4 combos + throws." Add one criterion:

> `planIdFromPriceId()` is the inverse of `getPriceId()` and a round-trip test asserts it: for every (plan, cycle) combo, `planIdFromPriceId(getPriceId(plan, cycle)) === plan`. This forecloses a webhook bug where a Stripe event arrives carrying a price ID and the handler maps it back to the wrong `plan_id`.

Optional but valuable:

> The map from price ID → planId must handle the case where an env var is empty string (not just `undefined`) — the nuxt.config.ts pattern is `process.env.X || ''`, so a missing env shows up as `''` at runtime. Test that `planIdFromPriceId('')` throws or returns `null` cleanly rather than silently matching a tier whose env happens to also be empty.

This second one is a concrete trap created by the `|| ''` fallback chosen in S11-02. Worth catching now before S11-06 ships.

## 7. Verdict rationale

**GO** — not "GO with note." Every concern from the S11-01 review is resolved in this commit:

- Monotonic `updated_at` fix is real, tested with strict inequality, and lives in the one helper that owns the write path.
- SDK wiring choices (lazy, HMR-safe singleton, no apiVersion, fail-fast error) are all defensible and documented.
- Runtime config split is correct; no secrets leak to client.
- `.env.example` is self-serve-complete.
- Sprint pace is on track for 2026-06-18.

Move to S11-03.
