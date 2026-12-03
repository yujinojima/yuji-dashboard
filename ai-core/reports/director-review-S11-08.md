# Director Review — S11-08: Apple Pay live-mode docs + CI verify guard

**Verdict: PASS**

S11-07 mandate landed. `scripts/billing/verify-apple-pay-file.mjs` covers all three failure modes (missing, <50B placeholder, SHA-256 drift), auto-skips in test mode, and gives actionable error text pointing at `docs/billing.md`. Smoke-tested both modes: test-mode skips (exit 0), simulated live without file fails loudly (exit 1). `docs/billing.md` is comprehensive — locked decisions table, env inventory, manual + webhook smoke tests, Apple Pay live procedure (7 steps incl. hash pin), production cutover checklist, webhook event table, user-lookup waterfall. A junior could operate the billing surface from this doc alone.

**Top observation:** Two gaps to flag, not block. (1) `isTestMode()` returns true when `PS_STRIPE_SECRET_KEY` is **empty/unset** — CI environments without secrets will silently skip the guard. The guard only fires on `sk_live_*`, which is fine for now but means the prebuild safety net is dormant until live keys land. (2) `package.json` `prebuild` is still MISSING — the wiring is documented as a "live-launch action item" in `docs/billing.md` step 7, but until the live file is committed AND prebuild is wired, the guard isn't actually enforced by CI.

**Required change to S11-09 (GET /api/parallax/billing/portal + Manage Subscription link, 2pts):**

1. **Stable error contract.** 409 when `stripe_customer_id IS NULL` must return `{ error: 'no_customer', hint: 'start checkout first' }` — frontend will branch on `error` code, not status text. Document the error shape in `docs/billing.md`.
2. **Always-fresh portal session.** Do NOT cache the portal URL; Stripe portal sessions are short-lived (single use, ~5min). Endpoint returns a fresh URL per call.
3. **Return URL hardening.** `return_url` must come from `useRequestURL().origin` (server-side), never trust client-sent origin — open-redirect prevention.
4. **Manage Subscription button visibility predicate** ships in S11-09 even though `useBilling` composable is S11-10. Use a minimal inline fetch of `/api/parallax/billing/me` (or read `parallax_billing.status` directly server-side and pass via SSR) so the button isn't dead-styled. Don't block S11-09 on S11-10.
5. **Test contract.** ≥1 pglite test: no-customer-id → 409; valid customer → calls Stripe portal create with correct `return_url` (mock SDK structurally per S11-05 pattern).

**Sprint health:** 8/11 done, 27/37 pts, day 1 close. Three stories remain (7pts: S11-09 2pt, S11-10 3pt, S11-11 3pt — total 8pt, S11-10 currently 3pt). Comfortably ahead of the 10-day window.
