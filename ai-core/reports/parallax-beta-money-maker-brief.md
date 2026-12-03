# Parallax Studios — Beta Billing Money-Maker Brief

**Author:** Money Maker · **Date:** 2026-06-08 · **Tag:** REVENUE-DIRECT · **TTR:** <30d

## 0. Critical reconciliation — read first

`pages/pricing.vue` ships **two** customer-facing tiers, not three:

| UI Plan | id in code | Monthly (live) | Annual (live, billed/mo) | regularMonthly (strikethrough) | regularAnnual (strikethrough) |
|---|---|---|---|---|---|
| **Focus OS** | `focus` | **$17** | **$13** | $26 | $22 |
| **Life OS** | `studio` *(misnamed)* | **$28** | **$22** | $46 | $40 |

The PRD/S11-02 reserves env slots for a third `studio` tier (`STRIPE_PRICE_STUDIO_*`). **There is no Studio tier in the UI.** Two paths:

- **(A) Recommended for beta:** treat the in-code `id: 'studio'` on Life OS as a naming bug; only create **2 Stripe products / 4 prices** for beta; leave `STRIPE_PRICE_STUDIO_*` env keys empty (S11-03 `getPriceId()` will throw if anyone hits it — fine). Rename the plan id post-beta.
- (B) Add a real Studio tier before launch. **Do not do this.** It delays revenue, dilutes positioning, and forces a pricing decision you haven't validated.

The "regular" prices are **anchor prices** — customer pays the live price (`$17` / `$13` / `$28` / `$22`). Anchor renders as strikethrough + "Intro offer — 25-43% off". The intro rate is **locked for life** per pricing.vue copy. Stripe prices created at the live amounts; never at the anchor.

## 1. Stripe Dashboard setup (test → live)

Execute in **test mode first**, then duplicate in live by toggling and re-running steps 1–4.

1. **Products** (Settings → Products):
   - `Focus OS` — desc: "Productivity OS for people who think in graphs. Unlimited contexts, dependency graph, Deep Work modes, behaviour monitor." Statement descriptor: `PARALLAX FOCUS`
   - `Life OS` — desc: "Productivity + AI training coach. Everything in Focus OS plus run/lift planning, readiness, and cross-domain coaching." Statement descriptor: `PARALLAX LIFE`
2. **Prices** (recurring, USD) — copy ID into `.env`:

| Price | Amount | Interval | Env var |
|---|---|---|---|
| Focus Monthly | $17.00 | monthly | `STRIPE_PRICE_FOCUS_MONTHLY` |
| Focus Annual | $156.00 ($13×12) billed yearly | yearly | `STRIPE_PRICE_FOCUS_ANNUAL` |
| Life Monthly | $28.00 | monthly | `STRIPE_PRICE_LIFE_MONTHLY` |
| Life Annual | $264.00 ($22×12) billed yearly | yearly | `STRIPE_PRICE_LIFE_ANNUAL` |
| Studio Monthly/Annual | **skip for beta** | — | leave empty |

3. **Tax**: `automatic_tax.enabled: false` (S11-05 already locks this). Defer Stripe Tax until $5K MRR — registration overhead is not worth it pre-product-market-fit.
4. **Customer Portal** (Settings → Billing → Customer portal):
   - Allow: update payment method, cancel subscription (at period end), switch plans across the 4 prices, view invoices.
   - Cancellation reason survey: **on** (free signal).
   - Branding: parallax logo, primary `#0025B8`, support email `hello@parallax.dev`.
5. **Webhook endpoint** (Developers → Webhooks → Add):
   - URL: `https://parallax.dev/api/parallax/billing/webhook`
   - Events (match S11-06 exactly): `customer.subscription.created`, `customer.subscription.updated`, `customer.subscription.deleted`, `invoice.paid`, `invoice.payment_failed`
   - Copy signing secret into `STRIPE_WEBHOOK_SECRET`.
6. **Apple Pay** (Settings → Payment methods → Payment method domains → Add domain): enter `parallax.dev`. Download the file and commit to `public/.well-known/apple-developer-merchantid-domain-association`. Click Verify.

## 2. Env-var inventory (`parallax-studios/.env`)

```
STRIPE_SECRET_KEY=sk_test_...           # server-only, signs API calls
STRIPE_PUBLISHABLE_KEY=pk_test_...      # public, client/Checkout init
STRIPE_WEBHOOK_SECRET=whsec_...         # verifies inbound webhook signature
BETA_CUTOFF=2026-07-31T23:59:59Z        # ISO; unset = beta-on (dev fail-open)
STRIPE_PRICE_FOCUS_MONTHLY=price_...    # Focus OS monthly
STRIPE_PRICE_FOCUS_ANNUAL=price_...     # Focus OS annual
STRIPE_PRICE_LIFE_MONTHLY=price_...     # Life OS monthly
STRIPE_PRICE_LIFE_ANNUAL=price_...      # Life OS annual
STRIPE_PRICE_STUDIO_MONTHLY=            # empty for beta (no UI)
STRIPE_PRICE_STUDIO_ANNUAL=             # empty for beta (no UI)
```

## 3. Trial mechanics

- **Card required up-front.** Reasoning: trial-to-paid conversion is 2–3× higher when card is collected vs. no-card trials (Profitwell, Reforge). Beta cohort is small (<500 signups expected); we need signal, not vanity. S11-05's `subscription_data.trial_period_days: 30` collects the card.
- **Day-30 behaviour:** Stripe auto-charges via `invoice.paid`. No special-case code needed.
- **Email cadence** (post-beta — Stripe sends day-7 trial reminder by default; for beta, augment via Resend/Postmark from your own infra):
  - T-7: "Your trial ends in a week — here's how to make it count" (value reinforcement)
  - T-3: "3 days left — review your plan or switch tiers" (link to portal)
  - T-1: "Charging tomorrow — $X" (transactional, expected by Stripe Radar rules)
  - T+0: "Welcome to paid — here's what changes" (only on `invoice.paid`)
- **Cancel UX:** **Stripe Customer Portal only** for beta. In-app deep-links to portal via the `/api/parallax/billing/portal` endpoint (S11-09). Don't build a custom cancel flow — portal is free, compliant, and lets users self-serve.
- **Refunds within 48h of trial conversion:** **Auto-approve, no questions.** This is cheap goodwill insurance. Policy: "If you forgot to cancel, email within 48h of the charge and we refund." Honour the public 7-day-on-annual policy already on the pricing page.

## 4. Promo / coupon strategy

**Recommended: (a) trial only, no coupon.** Reasoning:

- The pricing page already shows a **25–43% "Intro offer"** anchored against a fake "regular" price. Adding a beta coupon stacks two discount messages and trains buyers to wait. Bad signal hygiene.
- The **"first 100 paid users lock in 50% off for life"** clause in pricing.vue FAQ is already a founders' coupon by another name. Implement it as a Stripe **Promotion Code** (`BETA100`, 50% off forever, max redemptions 100, applies to all 4 prices) and surface it only to qualified signups (Tron decides the comms). This satisfies the public promise without inventing a second discount.
- LTV math: at $13/mo annual Focus, 50%-off-for-life → $6.50/mo. If 90% churn within 12 months, contribution per founder ≈ $35. Worth it for 100 testimonials + referrals; **not** worth it for 5,000.

## 5. Apple Pay — YES, ship it

S11-08 is 2 story points, mostly external. Expected uplift on mobile-Safari conversion is **20–40%** (Stripe's own data on Payment Element vs. card-only on mobile). The 90-day re-verification is one-time copy-paste. Skipping it leaves money on the floor — your audience (active, mobile-heavy 20–45) is exactly Apple Pay's sweet spot. Ship.

## 6. Revenue model — first 90 days

Assumptions (conservative): 200 beta signups/mo from organic + Yuji's network; **25% pick a paid tier** during trial (card-required baseline); 70% trial-to-paid conversion; 60/40 Focus/Life mix; 70/30 annual/monthly split (annual is the headline pricing). Blended ARPU = `0.6×($17×0.3 + $13×0.7) + 0.4×($28×0.3 + $22×0.7)` ≈ **$18.40/mo**.

| Month | Signups | Trials started (25%) | Paid (70% conv) | Cumulative paid | End-of-month MRR |
|---|---|---|---|---|---|
| M1 | 200 | 50 | 0 (still in trial) | 0 | $0 |
| M2 | 200 | 50 | 35 (M1 cohort converts) | 35 | **$644** |
| M3 | 200 | 50 | 35 (M2 cohort) + 33 net (5% churn) | 68 | **$1,251** |

90-day exit MRR: **~$1.2K**. Honest assessment: this is validation revenue, not livable revenue. The real number that matters is **trial-to-paid % and churn after month 1** — those are the levers for the post-beta remodel.

## 7. Top 3 revenue risks

1. **Trial-decline rate at card capture** — collecting card pre-trial cuts signups 30–60% vs. no-card. *Mitigation:* A/B post-beta if signups <150/mo; for now, keep card-required for signal quality.
2. **Involuntary churn from card failures at trial conversion** — 5–10% of cards fail on first charge. *Mitigation:* Stripe Smart Retries (on by default); add dunning emails day-1/3/7; ensure `invoice.payment_failed` flips `status='past_due'` (S11-06 already does this).
3. **Apple Pay vs. Checkout conversion mismatch** — if Apple Pay redirect bounces back to a stale Checkout, users abandon. *Mitigation:* manual smoke-test the iOS Safari → Apple Pay → success_url path before launch (S11-08 + S11-11 cover this).

## 8. Post-beta pricing remodel — data to collect

Surface in a single `/admin/billing-insights` view (build month 2):

- **WTP signal:** `SELECT plan_id, billing_cycle, COUNT(*) FROM parallax_billing WHERE status IN ('trialing','active') GROUP BY 1,2;` — does Life @ $22/mo annual beat Focus @ $13/mo in mix? If yes, raise Focus.
- **Trial conversion by cohort:** `% trialing→active` split by signup week and plan_id. <50% = price too high or value unclear.
- **Annual/monthly split:** if <60% pick annual, the 25%-off annual incentive is too weak.
- **Feature-usage by tier:** track `ai_coach_call_count`, `dependency_graph_node_count`, `journal_entry_count` per user, joined to `plan_id`. Identifies which Life-OS feature is the real upgrade driver.
- **Support load by tier:** tag every support email with `plan_id`; if Focus generates >2× tickets per dollar, support cost is misaligned.
- **Cancellation reasons** from Stripe portal survey — export weekly.

## 3 decisions Yuji must make this week (unblocks S11-04, S11-05, S11-08)

1. **BETA_CUTOFF date** — recommend `2026-07-31T23:59:59Z` (54 days runway). Unblocks S11-04.
2. **Studio tier — kill or build?** Recommend **kill for beta**, rename in-code `id: 'studio'` → `'life'` post-beta. Unblocks S11-03/S11-05 (no env slot anxiety).
3. **Production domain for Apple Pay verification** — confirm `parallax.dev` is final (not staging.parallax.dev / app.parallax.dev). Unblocks S11-08 file commit.
