# Payments & Tracking SOP — AU Senior Dropship (Verandah Goods)

Owner: Backend Builder. Audience: store operator. Scope: payment stack, conversion tracking, transactional comms, fulfilment, ops cadence, pre-launch checklist.

Design constraint: AU shoppers 55+ require **PayPal** at top of checkout. Missing PayPal = ~30-45% checkout abandonment in this cohort.

---

## Section 1 — Payment Stack Setup

**End state:** AU checkout shows PayPal -> Apple Pay -> Shop Pay -> Card, in that order.

### Step 1. ABN registration
- Go to `abr.gov.au` -> Apply for ABN.
- Choose **Sole Trader** (5-min, instant ABN, no extra accounting). Reincorporate as Pty Ltd only after AUD $75k turnover or when adding a co-owner / liability shield is needed.
- GST registration: optional below $75k turnover. **Skip GST at launch** to avoid BAS overhead and price disadvantage vs untaxed competitors. Set a calendar trigger to register the day you cross $75k trailing 12-month revenue (legal obligation).

### Step 2. AU business bank account
- Recommended: **ING Business Optional Account**, **Macquarie Business Transaction**, or **Up Business**. KYC in 1-3 days, no monthly fee, modern API/CSV exports.
- Avoid Big 4 (CBA/NAB/Westpac/ANZ): KYC takes 5-10 days, branch visits, signature cards, slow to integrate with Stripe/PayPal.
- Required to receive Shopify Payments + PayPal payouts.

### Step 3. Activate Shopify Payments
- Shopify admin -> Settings -> Payments -> **Activate Shopify Payments**.
- KYC docs: ABN, photo ID (driver licence/passport), business bank BSB+account.
- Rate: **1.75% domestic AUD + $0.30 per transaction**. International cards 2.9%.
- Shop Pay defaults ON when activated. Leave ON.

### Step 4. PayPal Express Checkout (mandatory)
- Create a **PayPal Business** account at `paypal.com.au/business` (NOT a personal account — personal accounts cap at $10k/mo and don't expose Express Checkout).
- Shopify admin -> Settings -> Payments -> Add Payment Method -> PayPal -> Activate -> log in with the Business account.
- Why this matters: 30-45% of AU 55+ buyers will not complete checkout without PayPal (per market intel doc). It is the single highest-leverage payment install.

### Step 5. Apple Pay
- Auto-enabled when Shopify Payments is on, for iOS Safari users.
- Verify domain registration: Settings -> Payments -> Shopify Payments -> Manage -> **Apple Pay domain registered** = green tick.
- Test on a real iPhone — desktop preview won't render the button.

### Step 6. Stripe (fallback only)
- Use only if Shopify Payments KYC fails (rare for sole traders with clean ABN).
- `stripe.com/au` -> apply -> 1.75% + $0.30 domestic, same as Shopify Payments.
- **Mutually exclusive with Shopify Payments on Shopify** — pick one. Default = Shopify Payments (lower fees on Shop Pay, native checkout integration).

### Step 7. Checkout button order
- Settings -> Checkout -> Wallets / Express checkout -> drag to:
  1. PayPal
  2. Apple Pay
  3. Shop Pay
  4. Credit/Debit Card (always shown below the express row)

### Step 8. Test transactions
- **Dev pass:** enable Bogus Gateway (Settings -> Payments -> Manage manual payment methods) -> place a test order -> verify order flows through fulfilment.
- **Live pass:** disable Bogus -> place a real **$1 PayPal order** + **$1 card order** from a fresh device -> verify funds in PayPal + Shopify Payments dashboards -> refund both -> verify refunds settle.

### Step 9. Fraud filter
- Shopify admin -> Settings -> Checkout -> Fraud analysis ON.
- Manual review threshold: **AUD $200**. Older buyers using a new device, mismatched billing/shipping (gift orders), or unusual postcodes get auto-flagged — review before fulfilling. Reduces chargeback risk without blocking legitimate orders.

---

## Section 2 — Conversion Tracking & Analytics

### Step 1. GA4
- analytics.google.com -> Create property "Verandah Goods AU" -> data stream = web.
- Install via Shopify admin -> Settings -> Customer Events -> Add custom pixel -> paste GA4 gtag snippet. **No GTM at v1** (GTM adds latency + complexity for one tag).
- Mark as conversions: `purchase`, `begin_checkout`, `add_to_cart`. Standard Shopify Customer Events emit `view_item`, `add_to_cart`, `begin_checkout`, `purchase` automatically.

### Step 2. Meta Pixel + Conversions API (CAPI)
- Install **Facebook & Instagram** sales channel app -> connect Meta Business -> auto-installs pixel + CAPI.
- **Server-side CAPI is mandatory in 2026** — iOS 14.5+ ATT plus Safari ITP have gutted client-side pixel attribution. CAPI sends purchase events server-to-server with hashed email/phone for deterministic match.
- Verify: Meta Events Manager -> Test Events -> place a test order -> confirm `Purchase` fires from both Browser and Server with high event match quality (>7).

### Step 3. Google Ads conversion tracking
- Install **Google & YouTube** sales channel app -> link Google Ads account -> import Shopify Purchase as conversion.
- **Enhanced Conversions ON** — hashes email/phone for cross-device attribution. Critical post-cookie.
- Conversion action = "Purchase", category = "Purchase", count = "Every", attribution = "Data-driven".

### Step 4. Pinterest Tag
- Install **Pinterest** sales channel app -> connect Pinterest Business -> auto-installs tag + CAPI.
- Verify in Pinterest Ads -> Conversions.

### Step 5. TikTok Pixel — DEFER
- Per content plan, no TikTok ads at launch. Skip install to avoid script bloat.

### Step 6. Server-side tracking
- Use Shopify Customer Events API (built-in, free) for v1.
- Defer Stape / Trackify until monthly ad spend exceeds AUD $5k/mo (cost AUD $50-200/mo for Stape; only justified when CAPI signal lift > tool cost).

### Step 7. GA4 audiences for remarketing
Define three audiences in GA4 -> Configure -> Audiences:
1. **Viewed product, no purchase, 7d** — `view_item` and not `purchase`, lookback 7 days.
2. **Added to cart, no purchase, 7d** — `add_to_cart` and not `purchase`, lookback 7 days.
3. **Purchased, 60d** — `purchase` in last 60 days. Use for win-back / cross-sell.

Push these to Google Ads + Meta via native integrations.

### Step 8. UTM convention
Standard schema (document in shared sheet, reference in every ad/email):

| Param | Values |
|---|---|
| `utm_source` | `meta`, `google`, `pinterest`, `klaviyo`, `organic` |
| `utm_medium` | `paid-social`, `paid-search`, `email`, `affiliate` |
| `utm_campaign` | `<launch-quarter>-<theme>` e.g. `2026q2-comfort-shoes` |
| `utm_content` | creative ID e.g. `vid-grandma-walk-15s-v3` |
| `utm_term` | keyword (paid search) or audience (paid social) |

Lowercase, hyphens not underscores, no spaces. GA4 -> Acquisition reports key off these fields.

---

## Section 3 — Transactional Email & Order Lifecycle

### Step 1. Shopify default emails
- Settings -> Notifications -> customise: order confirmation, shipping confirmation, out-for-delivery, return label.
- Brand voice = warm, plain English, large body text in HTML (16px min, dark grey on white). Address customer by first name. No emoji in subject lines (renders as boxes on older email clients).

### Step 2. Klaviyo flows
Free tier covers 250 contacts / 500 emails per month — sufficient for first 60 days. Set these flows:

| Flow | Trigger | Condition | Delay / cadence |
|---|---|---|---|
| Welcome series (5) | List subscribe | New subscriber | 0h, 24h, 72h, 7d, 14d |
| Abandoned cart (3) | Started Checkout, no Placed Order | Cart > $0 | 1h, 24h, 72h |
| Browse abandonment (1) | Viewed Product, no Started Checkout | Viewed >= 2 products | 24h |
| Post-purchase thank you | Placed Order | First order | Immediate (0m) |
| Review request | Fulfilled Order | Order delivered | 12 days post-delivery (calls Judge.me API) |
| Win-back | No order in 60d / 90d | Past purchaser | 60d email 1, 90d email 2 |

### Step 3. SMS — DEFER
AU 55+ SMS open rates are ~95% but consent capture friction at checkout is high (extra field, privacy concerns) and depresses CVR by 3-5%. Revisit at v2 once email list > 2k and brand trust is established.

### Step 4. Customer support inbox
- `hello@verandahgoods.com.au` -> **Google Workspace** ($14/user/mo) -> single shared mailbox.
- Operator checks twice daily: 9am, 4pm AEST. SLA: respond within 4 business hours.
- Upgrade to **Front / Help Scout / Missive** ($15-30/user/mo) only when ticket volume > 30/day or a second operator joins.

---

## Section 4 — Fulfilment Pipeline

### Step 1. Supplier integration
- **CJ Dropshipping (AU warehouse subset)** + **Zendrop AU** — install both Shopify apps, connect, map SKUs.
- Enable **auto-fulfilment** for in-stock AU-warehoused SKUs only. Disable auto-fulfilment for any SKU that ships from CN to keep manual gate on long-lead orders.

### Step 2. AU 3PL fallback
- For SKUs without an AU warehouse option, set up **ShipBob AU** or **Yes Logistics** (Sydney/Melbourne) — 4-week onboarding lead time. Kick off **concurrent with launch prep**, not after.
- Stock 1 month forward demand at 3PL based on conservative forecast (revisit weekly).

### Step 3. Tracking
- Shopify auto-pushes tracking emails on fulfilment.
- Install **AfterShip** ($9/mo) for branded tracking page. Worth it: AU 55+ buyers check tracking 4-7 times per order vs 1-2 for younger cohorts. Branded page = trust + reduced "where is my order" tickets.

### Step 4. Returns
- Install **Loop Returns** ($29/mo for starter) or **Returnly**.
- AusPost reply-paid return labels. Cost: **$9.95 per return absorbed by Verandah Goods** (per brand promise — see returns policy).
- 30-day return window from delivery date. Non-faulty returns refund minus return label cost only if customer accepts store credit + 10% bonus.

---

## Section 5 — Operations Cadence

**Daily** (operator, 30 min total):
- Order fulfilment check — anything stuck > 24h?
- Customer support inbox to zero.
- Ad ROAS spot check — Meta + Google dashboards, flag any campaign at < target ROAS.

**Weekly** (Friday 4pm AEST):
- 5-number Director update: revenue, orders, CAC, AOV, contribution margin.
- Ad creative refresh decision — kill bottom-quartile creatives, queue 3 new for following week.
- Supplier stock check — flag any SKU at < 14 days cover.

**Monthly** (last business day):
- P&L close — Xero or spreadsheet reconciliation against Shopify + PayPal + Stripe.
- BAS prep (only if GST registered).
- Competitor price check — top 5 SKUs vs 3 named competitors.

---

## Section 6 — Tools / SaaS Cost Sheet (launch month, AUD)

| Tool | $/mo |
|---|---|
| Shopify Basic | $51 |
| Klaviyo (free tier <= 250 contacts) | $0 |
| Judge.me reviews | $15 |
| AfterShip branded tracking | $9 |
| Loop Returns | $29 |
| Google Workspace (1 user) | $14 |
| Domain `verandahgoods.com.au` ($25/yr amortised) | $2 |
| **Fixed SaaS total** | **~$120** |

**Variable** (not in fixed sheet): Shopify Payments + PayPal fees (~2.6% blended), ad spend, COGS, AusPost shipping, return label absorption.

---

## Section 7 — Pre-Launch Verification Checklist

Run sequentially. Each item has a verify command/URL and a pass criterion. **No item skipped.**

| # | Item | Verify | Pass criterion |
|---|---|---|---|
| 1 | ABN active | `abr.business.gov.au/Search` | ABN status = Active |
| 2 | Business bank verified | Shopify -> Settings -> Payments -> payout account | "Payouts enabled" green |
| 3 | Shopify Payments live | Settings -> Payments | "Shopify Payments active" + AUD payout |
| 4 | PayPal $1 transaction | Buy from store with personal PayPal -> refund | Funds in PayPal Business -> refund settles |
| 5 | Card $1 transaction | Buy with personal card incognito -> refund | Funds in Shopify Payments -> refund settles |
| 6 | Apple Pay button renders | Open store on real iPhone Safari | Apple Pay button visible at checkout |
| 7 | Checkout button order | Place test order -> screenshot | Order: PayPal, Apple Pay, Shop Pay, Card |
| 8 | GA4 purchase event fires | GA4 DebugView during $1 test order | `purchase` event with revenue + items |
| 9 | Meta CAPI Purchase fires | Events Manager -> Test Events | Purchase fires Browser + Server, EMQ >= 7 |
| 10 | Google Ads conversion fires | Google Ads -> Tools -> Conversions | "Recent conversions" = 1, status verified |
| 11 | Klaviyo abandoned cart sends | Add to cart, leave 1h on test profile | Email 1 received in test inbox |
| 12 | Order confirmation email | Place test order | Email received within 60s, brand-styled |
| 13 | Tracking email + AfterShip page | Fulfil test order with tracking number | Tracking email + branded AfterShip page load |
| 14 | Loop returns flow | Initiate return on test order | Return label PDF issued, AusPost reply-paid |
| 15 | Fraud filter active | Settings -> Checkout -> Fraud analysis | Status = ON, threshold AUD $200 |

When 15/15 pass: cleared for launch. File checklist screenshot + timestamps in `09-runbook/launch-verification-<date>.md`.

---

## Cross-references
- Compliance / consent / ACL terms: `06-legal/compliance-and-ethics-rails.md`
- Cost assumptions feed into: `08-finance/money-maker-financial-model.md`
- PayPal-essential rationale: `02-research/au-senior-women-market-intel.md`
- Brand voice for transactional emails: `04-brand/`
