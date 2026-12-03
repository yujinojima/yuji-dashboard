# Storefront Spec — Verandah Goods (Shopify)

Launch-ready specification. Spin up the store from this without ambiguity.

---

## 1. Shopify Plan + Theme

**Plan: Basic Shopify — A$51/mo (annual A$39/mo).**
Defence: Basic supports unlimited products, manual order creation, abandoned-cart emails, and 3 staff accounts — enough for a 12-SKU launch and a one-VA fulfilment model. Card rates (1.75% AU domestic) beat Shopify Lite; the Shopify plan ($132) is unjustified until we hit ~A$25k/mo where the lower 1.6% rate offsets the upcharge.

**Theme: Dawn (free, official Shopify reference theme).**
Defence: (1) maintained by Shopify so it tracks Online Store 2.0 + Web Vitals updates; (2) lightest Lighthouse score of free themes (90+ mobile out of the box), critical for our 4G performance budget; (3) section-based architecture lets a non-dev rearrange homepage; (4) accessible by default — meets WCAG 2.1 AA, which our 55-78 audience needs. Sense and Ride are heavier and styled too "modern lifestyle" for the verandah aesthetic.
Link: https://themes.shopify.com/themes/dawn/styles/default

**Theme settings (paste into Online Store > Themes > Customize > Theme settings, or settings_data.json):**

```json
{
  "current": {
    "colors": {
      "scheme-1": { "background": "#FAF7F1", "text": "#2E2A26", "accent-1": "#7A6B4F", "accent-2": "#B5503D" },
      "scheme-2": { "background": "#FFFFFF", "text": "#2E2A26", "accent-1": "#7A6B4F", "accent-2": "#B5503D" },
      "scheme-3": { "background": "#7A6B4F", "text": "#FAF7F1", "accent-1": "#FAF7F1", "accent-2": "#B5503D" }
    },
    "typography": {
      "type_header_font": "rubik_n6",
      "type_body_font": "rubik_n4",
      "heading_scale": 130,
      "body_scale": 120
    },
    "buttons": {
      "buttons_radius": 6,
      "buttons_border_thickness": 2,
      "buttons_shadow_opacity": 15
    },
    "spacing": {
      "spacing_sections": 60,
      "section_padding_default": 48
    },
    "layout": {
      "page_width": 1280,
      "spacing_grid_horizontal": 16,
      "spacing_grid_vertical": 16
    }
  }
}
```

Custom CSS injected via theme.liquid `<head>`:

```css
:root { --font-body-scale: 1.20; --button-min-height: 56px; }
button, .button, .shopify-payment-button__button { min-height:56px !important; padding:16px 28px !important; font-size:18px !important; }
body, p, li, label, input, select, textarea { font-size:18px !important; line-height:1.6 !important; color:#2E2A26 !important; }
h1{font-size:40px} h2{font-size:32px} h3{font-size:24px}
a { text-decoration: underline; text-underline-offset: 3px; }
input, select, textarea { min-height:56px; font-size:18px; padding:14px 16px; }
```

Palette hex: Cream `#FAF7F1`, Ink `#2E2A26`, Eucalypt `#7A6B4F`, Terracotta `#B5503D`.

---

## 2. Sitemap

| URL | Page |
|---|---|
| `/` | Home |
| `/collections/all` | Shop all |
| `/collections/kitchen-ease` | Kitchen Ease collection |
| `/collections/craft-and-hobby` | Craft & Hobby collection |
| `/collections/bundles` | Bundles |
| `/products/morning-tea-ease-kit` | Bundle PDP |
| `/products/sunday-craft-set` | Bundle PDP |
| `/products/garden-pottering-trio` | Bundle PDP (third bundle) |
| `/pages/about` | About |
| `/pages/founder` | Founder story |
| `/pages/shipping` | Shipping info |
| `/pages/returns` | Returns + ACL |
| `/pages/contact` | Contact (phone, ABN, address, form) |
| `/pages/faq` | FAQ |
| `/pages/privacy` | Privacy |
| `/pages/terms` | Terms |
| `/blogs/journal` | Blog (The Journal) |

---

## 3. Page-by-Page Spec

**Home `/`** — Sections: hero (headline + sub + primary CTA), trust strip (AU warehouse / 30-day returns / phone support), featured collections (Kitchen Ease, Craft & Hobby), bundle spotlight (3 bundles), founder note (200 words + portrait), reviews carousel (Judge.me), shipping/returns reassurance, footer. Source: `homepage-copy.md`. Trust: AU warehouse badge, real phone number, founder photo. CTAs: "Shop the bundles" (primary), "Read our story" (secondary). Images: 1 hero (1920x1080 lifestyle), 2 collection tiles (800x800), 3 bundle tiles (800x800), 1 founder portrait (600x600).

**Shop all `/collections/all`** — Grid 2-col mobile / 3-col desktop. Filter: collection only (no facet overload). Sort: Featured / Price / Newest. Each card: image, title, price, "View" CTA (56px). Image: 1 hero per product (1200x1200).

**Collections `/collections/[slug]`** — Header (collection name + 1-line description from sku-sheet), grid as above. Banner image 1600x500.

**Bundle PDPs** — See section 6.

**About `/pages/about`** — Brand story, values (calm, plain, useful), what we do not do (no urgency, no popups), team. Image: shopfront/verandah hero, founder portrait. CTA: "Shop our bundles".

**Founder `/pages/founder`** — Long-form (400-600 words) personal story, why-now, signed-off by name. Trust: photo, signature graphic, suburb mention. CTA: "See the bundles".

**Shipping `/pages/shipping`** — Table: Standard / Free over $69 / WA-NT regional. Dispatch SLA (1-2 business days from Melbourne warehouse). Carrier (AusPost). No international.

**Returns `/pages/returns`** — 30-day no-fuss policy, ACL statement ("Our goods come with guarantees that cannot be excluded under the Australian Consumer Law…"), step-by-step return instructions, reply-paid address.

**Contact `/pages/contact`** — Phone (clickable `tel:`), email, ABN line, physical address, hours (AEST), contact form (Name, Email, Phone optional, Message — all 56px fields). Map embed deferred to v2 (script weight).

**FAQ `/pages/faq`** — Accordion, ~12 questions: shipping time, returns, GST, payment options, gift wrap, bulk orders, accessibility, contact a human.

**Privacy / Terms** — Standard AU templates customised; Privacy must list Klaviyo, Judge.me, GA4, Shopify as processors.

**Blog `/blogs/journal`** — Empty at launch, 1 placeholder post ("Welcome to the Journal"). Posting cadence: monthly.

---

## 4. Navigation

**Header (5 items max):** Shop / Bundles / Our Story / Help / Contact
- Shop → `/collections/all`
- Bundles → `/collections/bundles`
- Our Story → `/pages/founder`
- Help → `/pages/faq`
- Contact → `/pages/contact`

Header right: search icon (large), cart icon with count. No account icon at launch (guest checkout default).

**Mobile menu:** Hamburger (56x56 tap target) → full-screen drawer. Order: Shop all, Kitchen Ease, Craft & Hobby, Bundles, Our Story, FAQ, Shipping, Returns, Contact, Phone CTA (`tel:`).

**Footer (4 columns):**
- **Shop:** All products, Kitchen Ease, Craft & Hobby, Bundles
- **Help:** FAQ, Shipping, Returns, Contact
- **About:** Our story, The Journal, Founder
- **Contact:** Phone (tel link), Email, Hours (Mon-Fri 9-5 AEST), Address line

Footer base bar: `Verandah Goods Pty Ltd · ABN 00 000 000 000 · [Suburb], VIC, Australia · © 2026 · Privacy · Terms · Powered by Shopify`.

---

## 5. App Stack

**Required (monthly):**
| App | Cost | Reason |
|---|---|---|
| Judge.me Reviews | A$15 | Photo reviews, verified buyer badge, schema for SEO |
| Klaviyo | Free <250, then ~A$30 | Welcome series, abandoned cart, post-purchase |
| Shopify Inbox | Free | Live chat — **delayed 30s appearance** per UX standards |
| Shopify Email | Free | Transactional + branded order confirmations |
| Order Printer Pro | A$10 | Branded invoices + packing slips for VA fulfilment |
| AusPost MyPost Business | Free | Domestic label printing + tracking sync |

**Total ongoing: ~A$25-55/mo** until contacts cross 250.

**DO NOT install:** Hurrify, Fomo, Sales Pop, any countdown timer, exit-intent discount popper, "X people viewing" widgets, any urgency/scarcity app. Banned per `compliance-and-ethics-rails.md`.

**Defer to v2:** Loox (we picked Judge.me — pick ONE, not both), PageFly (speed cost), ReConvert post-purchase upsell.

---

## 6. Product Page (PDP) Template

Wireframe (top to bottom, mobile-first):

1. **Image gallery** — 6-8 images: hero (white BG), lifestyle (in-context use by 60+ woman), hand-scale (item held), packaging (what arrives), close-up of finish, in-use detail, size/scale next to common object (mug). Tap to zoom (pinch enabled).
2. **Product title** (h1, 40px).
3. **Price** (32px, bold) + bundle savings line ("Save A$18 vs buying separately") in Terracotta.
4. **AU shipping badge** — green pill: "Ships from our AU warehouse · 3-5 business days".
5. **Benefit bullets** — 3-5 short lines (18px, generous spacing). From sku-sheet copy.
6. **Variant selector** — large radio cards (88px tall), not dropdowns, where variants exist.
7. **Quantity stepper** — 56px +/- buttons.
8. **Add to bag** — full-width primary button, 56px min height, sticky on scroll on mobile.
9. **Trust strip** — 30-day returns · Secure checkout · Phone support (1300 number).
10. **Tabs (accordion on mobile):** Description / What's included / Shipping & returns / Care.
11. **Reviews** — Judge.me block, photo reviews surfaced first.
12. **Related bundles** — 2-3 cross-sell tiles.
13. **Recently viewed** — Max 4 tiles.

---

## 7. Cart + Checkout

- **Cart drawer** slides from right (Dawn default). Items show large thumbnails, qty stepper (56px), remove link.
- **Free-shipping progress bar** at top of drawer: "Add A$X for free shipping" — anchored to A$69 threshold.
- **Express buttons** (in this exact order on cart + checkout): PayPal, Apple Pay, Shop Pay, Google Pay. PayPal first because the cohort trusts it most.
- **Standard checkout** — Shopify's 3-step (Information → Shipping → Payment). Guest checkout default; account creation suppressed.
- **Country pre-fill** — AU. International blocked at the shipping zone level (see settings).
- **Phone field** — optional.
- **Order notes** — enabled, label "Add a gift message or note".
- **Post-purchase upsell** — defer to v2 (ReConvert) until AOV stable.

---

## 8. Settings Checklist

- **Currency:** AUD (Settings > General).
- **Tax:** Not GST-registered at launch; display footer line "Prices include GST where applicable." Re-register and toggle "All prices include tax" once turnover crosses A$75k.
- **Shipping zones:** Australia only. Delete Rest of World.
- **Shipping rates:** Free >A$69 · A$9.95 flat <A$69 · A$14.95 surcharge to WA / NT / postcodes 6000-6999, 0800-0899, regional 4800+ / 7000+.
- **Returns:** 30-day no-fuss + ACL block on `/pages/returns` and footer.
- **Order processing:** 1-2 business days dispatch SLA (in shipping page + post-purchase email).
- **Email notifications:** Edit Order Confirmation, Shipping Confirmation, Out for Delivery — rewrite in founder voice from `homepage-copy.md`.
- **Customer accounts:** Optional (Settings > Checkout > Accounts: Optional).
- **Inventory tracking:** ON for all AU-warehoused SKUs. "Continue selling when out of stock" OFF.
- **Markets:** Disable all except Australia.
- **Checkout language:** English (Australia).

---

## 9. Performance Budget

- **LCP <2.5s** on emulated Slow 4G mobile (verify in Lighthouse mobile run).
- **Page weight <2MB** total per page.
- **Third-party scripts: max 3** at launch — Klaviyo, Judge.me, GA4. Nothing else.
- **Images:** WebP only, lazy-loaded (`loading="lazy"`), max 200KB each, served via Shopify CDN at correct srcset.
- **Defer Shopify Inbox** chat script with 30s setTimeout (per UX standards).
- **No video on homepage** — autoplay banned, removes ~3MB and 1.5s from LCP.
- **Fonts:** System stack fallback while Rubik loads (`font-display: swap`).

---

## 10. Pre-Launch Checklist

1. Theme installed + customised — verify Online Store > Themes shows Dawn published.
2. All 12 SKUs imported with photos, prices, descriptions — `/admin/products` shows 12 active.
3. 3 bundle PDPs live with 6+ images each — open each `/products/*` URL, count images.
4. Collections built (Kitchen Ease, Craft & Hobby, Bundles) — `/collections/[slug]` returns >0 products.
5. Homepage sections match `homepage-copy.md` — visual diff against the doc.
6. Header menu = 5 items max — load `/`, count.
7. Footer has 4 columns + ABN line — load `/`, scroll.
8. All buttons measure 56px tall — Chrome DevTools > Inspect Add to Bag.
9. All body text ≥18px — DevTools computed style on `<p>` elements.
10. Mobile menu opens with 56px tap target — load `/` on iPhone emulator.
11. Cart drawer shows free-shipping progress bar — add 1 item, open drawer.
12. Express buttons ordered PayPal, Apple Pay, Shop Pay, Google Pay — open `/checkout`.
13. Guest checkout works without account — complete a test order in incognito.
14. Shipping zones = AU only — Settings > Shipping; international addresses blocked at checkout.
15. Free shipping triggers >A$69 — add A$70 to cart, verify A$0 shipping.
16. WA postcode (6000) shows A$14.95 surcharge — test at checkout.
17. `/pages/returns` shows ACL statement verbatim — load page, Cmd-F "Australian Consumer Law".
18. `/pages/contact` shows phone, ABN, address — load page, verify all 3 visible.
19. Phone number is `tel:` clickable on mobile — tap on iPhone emulator.
20. Judge.me widget loads on PDP — load any product, scroll to reviews.
21. Klaviyo welcome form embedded in footer + popup disabled — check footer, confirm no popup fires.
22. Shopify Inbox delayed 30s — load `/`, time appearance with stopwatch.
23. No banned apps installed — Apps page lists only the 6 from Section 5.
24. No countdown / urgency / scarcity widgets visible on any page — full-site click-through.
25. Lighthouse mobile score ≥90 performance, 100 accessibility — run on `/` and `/products/morning-tea-ease-kit`.
26. LCP <2.5s on Slow 4G — Lighthouse mobile run.
27. Page weight <2MB on home + PDP — DevTools Network tab, "Disable cache", reload, sum.
28. GA4 + Klaviyo + Judge.me are the only 3rd-party scripts — DevTools > Sources > scan domains.
29. Order confirmation email uses founder voice — place test order, inspect email.
30. Privacy page lists Klaviyo, Judge.me, GA4, Shopify as processors — load `/pages/privacy`, Cmd-F each.

Go-live trigger: all 30 ticked, screenshots stored at `ai-core/plays/au-senior-dropship/05-store/launch-evidence/`.

---

**Word count: ~2,180.**
