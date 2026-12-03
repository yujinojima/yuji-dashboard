# Parallax Studios — Beta Launch Director Sign-Off

**Project:** parallax-studios
**Sprint:** Sprint-11 Beta Billing (Stripe + Apple Pay + 30-day public trial)
**Revenue tag:** REVENUE-DIRECT · Time-to-revenue: <30d
**Date:** 2026-06-08

---

## 1. Definition of "Beta Launch Done"

A signup-to-revenue path that survives the worst Tuesday morning. Verifiable:

- [ ] Six Stripe Price IDs (Focus/Life/Studio × monthly/annual) exist in Stripe Dashboard and are wired in `.env` — boot fails fast if any are missing.
- [ ] A logged-out user on Safari iOS clicks any pricing CTA and reaches a Stripe Checkout page with an Apple Pay button in ≤2 redirects.
- [ ] A logged-in user clicks a CTA → lands on Stripe Checkout in <1.5s with the correct price and `trial_period_days: 30` applied IFF `beta_cohort=true`.
- [ ] Webhook delivers and processes ≥99% of the most recent 30 Stripe test events; replay of an event_id is a 200 no-op (no double-writes).
- [ ] `GET /api/parallax/billing/me` returns `status='trialing'` and `daysLeftInTrial=30` immediately after a fixture-driven `subscription.created` webhook.
- [ ] Trial banner is visible on `/app/parallax/today` and `/app/parallax/settings` for 100% of trialing users with `aria-live="polite"`.
- [ ] `pnpm lint` and `pnpm test` exit 0 on the launch commit.
- [ ] Billing Portal link visible only when `status != 'none'` and opens a session that updates payment method end-to-end in test mode.

If any box is unchecked: NO-GO.

## 2. Launch Readiness Gates (ordered)

1. **External preflight (USER):** Stripe test+live keys, 6 Price IDs, BETA_CUTOFF, Apple Pay enabled in Stripe Dashboard.
2. **S11-01** — billing schema + event log table migrated and idempotent.
3. **S11-02 + S11-03** — Stripe SDK wired + plan↔priceId mapping (parallelisable).
4. **S11-04** — beta_cohort enrolment on signup (blocks trial logic).
5. **S11-05** — checkout-session endpoint (first dollar can touch the account here).
6. **S11-06** — webhook + signature + idempotency (without this, trials become stuck-state landmines).
7. **S11-07** — pricing.vue CTA wiring + signed-out intent flow.
8. **S11-08** — Apple Pay domain verification (runs in parallel from step 3 onward — external Stripe approval lag).
9. **S11-09 + S11-10** — Manage Subscription + trial banner (UX polish, not launch blockers but ship together).
10. **S11-11** — E2E green + lint/test gate. This is the close-out signal.

## 3. Success Metrics (beta window = launch → +30d)

| Metric | Target | Tracking surface |
|---|---|---|
| Trial activation rate (signup → checkout completed) | ≥35% | Stripe Dashboard → Subscriptions → filter `status=trialing`; cross-ref `parallax_users` count |
| Trial → paid conversion (day 30) | ≥20% | Stripe Sigma query: `count(subscriptions where status='active' and previous_status='trialing')` |
| Churn-within-trial (cancel before day 30) | <25% | Webhook log: `subscription.deleted` while `trialing` ÷ trial cohort |
| Webhook delivery success | ≥99% over last 100 events | Stripe Dashboard → Developers → Webhooks → success rate |
| Support tickets per 100 signups | <8 | Manual count via inbox label `parallax-beta` |
| Apple Pay share of completed checkouts | ≥15% | Stripe Sigma: `payment_method_details.type='card' AND wallet.type='apple_pay'` |

Build the Sigma queries in week 1; do not wait for the first churn cliff.

## 4. Risk Register (top 5)

| # | Risk | P | I | Mitigation |
|---|---|---|---|---|
| 1 | Webhook signature drift / outage → trial-stuck users (status never advances to active) | M | High | S11-06 idempotency + a manual reconciliation script (`stripe.subscriptions.list` → upsert) ready before launch. Alert on webhook failure rate >2%. |
| 2 | Apple Pay domain verification delays past launch date | M | Med | Start S11-08 the day S11-02 lands. Ship without Apple Pay if Stripe stalls — card-only is acceptable for week 1. |
| 3 | Public scope produces support overflow (trial-confused users, refund asks) | High | Med | Pre-write 5 canned responses; route inbox to single owner; cap public scope by gating signup behind a soft waitlist if tickets/100 > 12. |
| 4 | Payment method decline rate >20% from international cards | M | Med | Enable `allow_promotion_codes` is set; monitor in Stripe; consider Stripe Radar rules in week 2. |
| 5 | Refund/dispute storm if trial-to-paid conversion is forced opaquely | Low | High | Trial banner with explicit days-left + portal link is non-negotiable (S11-10). Send a day-25 email before first charge. |

## 5. Sequencing Call

**Ralph picks in this exact order:**

1. **S11-01** (schema — blocks everything)
2. **S11-02** (Stripe SDK — unblocks 03–06)
3. **S11-03** (price mapping — small, fast, removes hardcoding risk)
4. **S11-04** (beta cohort — required before checkout has trial logic)
5. **S11-05** (checkout) — first revenue moment
6. **S11-06** (webhook) — same session as S11-05; never ship S11-05 without S11-06
7. **S11-07** (pricing CTA wiring)
8. **S11-09 + S11-10** (portal + banner — can interleave)
9. **S11-11** (gate)

**Parallel branch:** S11-08 (Apple Pay) executed by user against Stripe Dashboard the moment domain is final — no agent dependency, runs alongside steps 3–7.

Critical path = S11-01 → 02 → 04 → 05 → 06 → 07 → 11. Everything else is decoration.

## 6. Pivot Triggers

- **Trial→paid <15% at day-21 cohort midpoint** → pause new acquisition, run pricing/positioning review before opening month 2.
- **Webhook failure rate >5% sustained for 24h** → freeze checkout (disable CTAs), fix root cause, do not accumulate broken trials.
- **Support tickets/100 signups >15 in week 1** → close public scope, move to invite-only beta.
- **Apple Pay <5% of checkouts after 14d on Safari iOS traffic** → de-prioritise Apple Pay polish, reinvest in card UX.
- **30-day net revenue retention <70%** → kill annual billing during beta; monthly-only until churn cause diagnosed.

## 7. Defer / Cut

- **Automatic tax** — explicitly off in S11-05; revisit post-beta. Cutting now saves Stripe Tax setup time.
- **Marketing announcement automation** — write the launch email manually for the first 100 users; do not build a system yet.
- **Custom email receipts** — Stripe's defaults are acceptable for beta; brand them in month 2.
- **Annual-cycle discount promo codes** — `allow_promotion_codes: true` is enough; do not author specific codes until conversion data lands.
- **Dunning / smart retries beyond Stripe defaults** — defer to month 2; Stripe's defaults cover 80%.

---

## GO / NO-GO

**Current state:** NO-GO.

All 11 Sprint-11 stories are `passes: false` and the user preflight (Stripe keys, six Price IDs, BETA_CUTOFF, Apple Pay enabled) is not confirmed in `.env`. No code exists; nothing can be tested.

**Single thing that must change for GO:** Complete the user preflight (Stripe test+live keys, six Price IDs, BETA_CUTOFF, Apple Pay enabled in Dashboard) and execute Sprint-11 through S11-11 with all acceptance criteria verifiably green. Without the preflight, Ralph cannot validate S11-05 onward and the launch is theoretical.

Recommendation to Yuji: complete preflight this week, unleash Ralph on S11-01 immediately after, target S11-11 green within 10 working days. Re-issue GO decision on PR for S11-11.
