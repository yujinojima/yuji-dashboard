# Director Review — S11-07: Wire pricing.vue CTAs to checkout-session

**Verdict: PASS**

All four S11-06 mandates landed and are tested:

1. **Strict zod-style intent validation** — `parseCheckoutIntent` rejects non-strings, wrong arity, unknown plan, unknown cycle, case mismatches, and injection-shaped fuzz (7 cases, including 10KB string, `<script>`, SQL fragment, `%00`). Null on any failure; never throws.
2. **Loading=disabled + no double-fire** — Button has `:disabled="isPlanLoading(plan)"`, AND the composable has a programmatic re-entrancy guard (`if (loading.value !== null) return`) tested via `vi.mock('#imports')` with a deferred-resolve fetch. Two cases: same-plan and cross-plan both confirmed single-fire.
3. **Studio→Life sweep** — `git grep "'studio'"` shows only a fix-documenting comment. The remaining `studio` matches in `lib/server/utils/*` are part of the legitimate string `parallax-studios` (project/domain name) — not the stale plan id.
4. **Stable IDs** — `pricing-cta-{plan}`, `pricing-cta-loading-{plan}`, `pricing-cta-error-{plan}` all present (workspace id rule honored).

**Top observation:** `errorFor`-scoped error display is the right call — switching plans clears the stale error from the previously-failed plan. Intent survives signup→signin transition because `setMode()` mutates only refs, not `route.query`. Tests 152/152 + 1 skipped, lint/typecheck clean.

**Required change to S11-08 (Apple Pay domain verification, 2pts):** S11-08 is mostly test-mode-complete; only the live `.well-known/apple-developer-merchantid-domain-association` file and `docs/billing.md` polish remain. **Mandate:** add a CI/build-time check that fails loudly if the `.well-known` file is missing or differs from the Stripe-issued bytes in production builds — a silent 404 here kills Apple Pay conversion with no error surface. Include the verification URL and expected hash in `docs/billing.md` for ops repeatability.

**Sprint health:** 7/11 done, 25/37 pts, end of day 1. Foundation (S11-01..03) + entire revenue path (S11-04..07) shipped. On track for early sprint close.
