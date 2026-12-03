# Director Review — S11-09 (Billing Portal + Manage Subscription)

**Verdict: APPROVED.** All 5 S11-08 mandates met and tested. 7/7 portal tests pass; full suite 159/159. Commit `bfe4ad3`.

## Mandates Audit
1. **409 contract** — discriminated result `{ok:false, code:409, message}` with `/pricing` hint. Covered by 2 tests (no row; row with null customer).
2. **Always-fresh session** — explicit no-cache test asserting `create.toHaveBeenCalledTimes(2)` on sequential calls.
3. **getRequestURL.origin** — handler uses `getRequestURL(event).origin`; comment cites mandate. Test pins verbatim origin echo.
4. **Button independent of S11-10** — Sidebar renders unconditionally; 409 fail-softs via `navigateTo('/pricing')`.
5. **pglite + structural mock** — `StripeBillingPortalContract` interface + `vi.fn`, real pglite drizzle. Bonus: cross-user isolation test.

## Top Observation
Architecture is clean — pure `createPortalSession` returns a discriminated union, handler is 30 lines of glue. Caller (`useBillingPortal`) handles every variant: success redirects, 409 navigates, other errors surface inline. UX placement between email and Sign Out is correct; loading state and `role="alert"` error are appropriate.

## Risk Check
No portal-URL leak vector: customer ID is derived server-side from `userId` (auth-guard); origin is h3-verified. Cross-user isolation test confirms.

## Timeline
29/37 pts shipped. Two stories left, on track.

## Required Change for S11-10 (Trial Banner, 3pts)
**Mandate: `/api/parallax/billing/me` MUST return safe defaults (no 404, no 500) when the user has zero billing rows** — mirror S11-09's fail-soft. The TrialBanner must hide silently when `status !== 'trialing'`; never flash on first paint (SSR-safe default). Add a structural-mock test asserting the no-row case returns `{planId:null, status:'none', daysLeftInTrial:0, ...}` and that `daysLeftInTrial` is clamped at 0 for expired trials. The banner's "Manage subscription" link MUST reuse `useBillingPortal` — do not duplicate the redirect logic.
