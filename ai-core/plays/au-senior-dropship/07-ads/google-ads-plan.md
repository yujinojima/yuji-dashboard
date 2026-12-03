# Google Ads Plan — Verandah Goods (AU Senior Dropship Play)

**Owner:** Yuji / VA
**Brand:** Verandah Goods
**Market:** Australia (metro + regional)
**Launch Budget:** $100 AUD / day (week 1), ramp to $300/day by week 4
**Platform:** Google Ads + Google Merchant Center
**Compliance Rail:** `06-legal/compliance-and-ethics-rails.md` — no medical claims, no age targeting, no fake urgency.

This plan is buildable in Google Ads Editor. All decisions pre-made; only swap `[REPLACE_BEFORE_LAUNCH]` tokens.

---

## 1. Account Structure

- **MCC:** YES. Child account `Verandah Goods AU` sits under it for replication, shared audiences, shared negatives, cross-account conversions.
- **Currency AUD, time zone Australia/Sydney** (cannot change later). Card billing to start, invoicing once credit granted.
- **Linked:** Google Merchant Center (AU feed), GA4, YouTube brand channel, Search Console.

### Conversion goals

| Goal | Type | Value | Attribution |
|---|---|---|---|
| Purchase | Primary | Dynamic (order total) | Data-driven |
| Begin Checkout | Secondary | $10 | Data-driven |
| Add to Cart | Secondary | $5 | Data-driven |
| Phone call >60s | Secondary | $15 | Data-driven |

Only Purchase is "Account default / primary"; others are "Observation only" so Smart Bidding optimises purchases, not abandoners. **Enhanced Conversions ON** (SHA-256 hashed email, phone, name, street, postcode — Shopify tag handles natively). **Consent Mode v2** required.

---

## 2. Campaign Structure (Week 1 Launch)

Four campaigns, launched in this order. All share: Location = Australia (exclude External Territories — Norfolk Island, Cocos, Christmas Island — weak fulfillment SLA); Language = English (Australia) + English; Ad Schedule = peak 9am-1pm bid +15%, soft 8pm-11pm bid +0%, dead 1am-6am bid -50% (pause if bid-cap budgets allow).

### Campaign 1 — Brand Search (Verandah Goods)

- **Type:** Search | **Objective:** Sales (manual) | **Networks:** Search only (Search Partners OFF, Display OFF)
- **Daily budget (wk 1):** $10
- **Bid strategy:** Manual CPC with Enhanced CPC → switch to Target Impression Share 90% top-of-page once brand queries build.
- **Locations:** Australia | **Language:** English (AU) + English
- **Audience signals:** none (brand intent is enough)
- **Ad scheduling:** 24/7 (brand queries happen anytime)
- **Devices:** all, observe
- **Ad group 1:** `brand-core` — keywords: `[verandah goods]`, `[verandah goods australia]`, `"verandah goods"`, `[verandahgoods]`

### Campaign 2 — Performance Max (PMax)

- **Type:** Performance Max | **Objective:** Sales | **Daily budget (wk 1):** $60
- **Bid strategy:** Maximize Conversion Value, NO tROAS at launch (let it learn 2 weeks → then set tROAS 250%).
- **Feed:** Full 12-SKU Merchant Center feed, AU market.
- **Asset group:** single group, "Verandah Goods — Launch" (split by theme in week 3 once data segments are visible).
- **Final URL expansion:** ON, but exclude `/policies/*`, `/account/*`, `/cart/*`, `/blogs/*`.
- **Audience signals:** (details in §5)
- **Locations:** AU, English (AU)
- **Ad scheduling:** peak 9am-1pm +15% via bid adjustments not supported in PMax → use budget pacing via `ad_schedule` script (see §8).

### Campaign 3 — Search: Problem-Aware Keywords

- **Type:** Search | **Objective:** Sales | **Daily budget (wk 1):** $30
- **Bid strategy:** Maximize Conversions (no tCPA) for first 15 conversions, then switch to tCPA = $35.
- **Networks:** Search only. Search Partners OFF (noise). Display OFF.
- **Audience signals (observation, not targeting):** In-market — Home & Garden > Kitchen & Dining; In-market — Crafts & Hobbies; Custom segment `senior-buyer-intent` (built from competitor URLs + search terms, see §5).
- **Ad scheduling:** peak 9am-1pm +15%, evenings +0%, 1am-6am -50%
- **Devices:** observation only at launch

### Campaign 4 — Search: Solution-Aware (DEFERRED to Week 3)

- Same structure as Campaign 3, broader keywords (kitchen aids, craft kits). Launch only if wk 1-2 ROAS > 1.5.

---

## 3. Keyword Bank (Search Campaigns)

### Campaign 1 — Brand (4 keywords)

Ad group `brand-core`:
`[verandah goods]`, `[verandah goods australia]`, `"verandah goods"`, `[verandahgoods]`

### Campaign 3 — Problem-Aware (40 keywords, 5 ad groups, 8 each)

**A — Jar & Bottle Opening:** `"easy grip jar opener"`, `"jar opener australia"`, `[easy grip jar opener australia]`, `"bottle opener for weak hands"`, `"one handed jar opener"`, `"electric jar opener"`, `[jar opener for seniors]`, `jar opener` (broad, armoured).

**B — Weighted Cutlery & Grip Aids:** `"weighted cutlery"`, `[weighted cutlery australia]`, `"heavy cutlery for shaky hands"`, `"built up cutlery"`, `"easy grip cutlery"`, `[weighted spoon australia]`, `"bendable cutlery"`, `"tremor cutlery"`.

**C — Diamond Painting & Craft Kits:** `"diamond painting kit australia"`, `[diamond painting kit]`, `"diamond art kit"`, `"5d diamond painting"`, `"large diamond painting kit"`, `[paint by numbers adults australia]`, `"paint by numbers kit"`, `"craft kit for seniors"`.

**D — Reading & Magnification:** `"hands free magnifier"`, `"lighted magnifier reading"`, `[magnifier with light australia]`, `"large print crossword book"`, `"large print puzzle book australia"`, `"magnifying glass with stand"`, `"page holder for reading"`, `"book stand for bed"`.

**E — Garden & Home Ease:** `"long handle garden tools"`, `"kneeler stool garden"`, `"easy grip garden tools"`, `"lightweight watering can"`, `"raised garden bed stool"`, `[garden stool with handles]`, `"no bend garden tools"`, `"easy reach gripper"`.

### Campaign 4 — Solution-Aware (wk 3, 30 keywords)

Drafted but NOT launched wk 1: kitchen aids australia, craft kits adults, gifts for mum 70th, practical gifts for grandma, hobby kits australia, etc. Spec deferred to week 3 brief.

---

## 4. Negative Keyword List (~110 terms)

Apply as a **shared negative list** `VG-Global-Negatives` attached to all campaigns. Create a second list `VG-Search-Only-Negatives` attached to Search campaigns only (some PMax placements benefit from broader reach).

**Competitors (14):** `[bettercaremarket]`, `"bettercaremarket"`, `[ils australia]`, `"independence shop"`, `[independence australia]`, `"mobility aids store"`, `[aidacare]`, `"aidacare"`, `[patient handling]`, `"starlight supplies"`, `[care shop]`, `[dalcross]`, `"easylivingaids"`, `"nrs healthcare"`.

**Medical / Regulated (18):** `"arthritis cure"`, `"arthritis treatment"`, `"cure arthritis"`, `"medical device"`, `"tga approved"`, `"tga listed"`, `"ndis"`, `"ndis provider"`, `"ndis approved"`, `"prescription"`, `"occupational therapy"`, `"physiotherapy"`, `"rehabilitation"`, `"clinical"`, `"medicare"`, `"my aged care"`, `"home care package"`, `"dva"`.

**Free / DIY / Research (16):** `"free"`, `"free download"`, `"diy"`, `"how to make"`, `"how do i make"`, `"tutorial"`, `"youtube"`, `"reddit"`, `"pdf"`, `"pattern free"`, `"template"`, `"printable"`, `"second hand"`, `"ebay"`, `"gumtree"`, `"facebook marketplace"`.

**Career / Training (10):** `"jobs"`, `"job vacancy"`, `"salary"`, `"training course"`, `"certificate"`, `"tafe"`, `"course online"`, `"university"`, `"internship"`, `"wholesale jobs"`.

**Adjacent niches we don't sell (24):** `[wheelchair]`, `"wheelchair"`, `[walker]`, `"walker with wheels"`, `[rollator]`, `"hearing aid"`, `[hearing aids]`, `[denture]`, `"denture cleaner"`, `"incontinence"`, `"adult diapers"`, `"catheter"`, `"bed pan"`, `"commode"`, `"stairlift"`, `"mobility scooter"`, `"oxygen concentrator"`, `"cpap"`, `"blood pressure monitor"`, `"pulse oximeter"`, `"diabetes monitor"`, `"compression stockings"`, `"lift chair"`, `"hospital bed"`.

**Trademark / platforms (12):** `[amazon]`, `[ebay]`, `[temu]`, `[kmart]`, `[bunnings]`, `[officeworks]`, `[coles]`, `[woolworths]`, `[priceline]`, `[chemist warehouse]`, `[dymocks]`, `[big w]`.

**Demographic-risk (8):** `"dementia"`, `"alzheimer"`, `"stroke recovery"`, `"palliative"`, `"hospice"`, `"nursing home"`, `"aged care facility"`, `"end of life"`.

**Wrong-intent (10):** `"for kids"`, `"for toddler"`, `"baby"`, `"commercial"`, `"bulk wholesale"`, `"supplier"`, `"manufacturer"`, `"bulk order"`, `"resell"`, `"distributor"`.

**Total: ~112 negatives.** Review weekly and append actual SQR noise.

---

## 5. Performance Max Asset Group — "Verandah Goods — Launch"

### Headlines (5 × ≤30 char)
1. `Ships From Australia`
2. `Founder-Picked Home Helpers`
3. `Easy-Grip Kitchen & Craft`
4. `Shop Verandah Goods AU`
5. `Thoughtful Gifts That Work`

### Long Headlines (5 × ≤90 char)
1. `Sensible home helpers, hand-picked and shipped from Australia. 30-day easy returns.`
2. `Easy-grip kitchen tools, weighted cutlery, craft kits and reading aids — plain-English.`
3. `Founder-picked, Australian-shipped. Calm, capable products for everyday independence.`
4. `Verandah Goods: the sensible home store. Phone support, PayPal, 30-day returns.`
5. `Kitchen ease, craft kits, reading aids — shipped locally, explained plainly.`

### Descriptions (5 × ≤90 char)
1. `Shipped from Australia. Phone support on weekdays. 30-day returns, no jargon.`
2. `Founder-picked for everyday ease in the kitchen, craft room and reading chair.`
3. `PayPal, Apple Pay, card. Free shipping on orders over $69 across Australia.`
4. `Plain-English product descriptions, calm photography, no pushy pop-ups.`
5. `Gift bundles, kitchen helpers, craft kits — built around comfort, not complication.`

### Business name
`Verandah Goods`

### Images — production brief for creative team
Naming convention: `VG-{type}-{ratio}-{n}.jpg`. All JPEG, sRGB, <5 MB.

**Logos (5):** Square 1200×1200, landscape 1200×300, also provide 512×128 transparent PNG.
- Full colour, mono-dark, mono-light, icon-only, stacked — 5 files.

**Marketing 1.91:1 landscape (5, 1200×628):** (1) timber bench hero, (2) kitchen ease bundle flat-lay, (3) opened diamond painting kit, (4) lit magnifier on armchair, (5) kraft packaging.

**Square 1:1 (5, 1200×1200):** jar opener on linen, weighted cutlery flat-lay, diamond painting close-up, stand magnifier, brand tile.

**Portrait 4:5 (2, 960×1200):** kitchen bundle vertical, craft kit vertical.

**Lifestyle (5, 1200×1200):** models 55-75 yrs, diverse, hands using product. NO clinical settings, walkers, or medical framing. Warm wood, linen, ceramic tones.

**Video (1 required, +1 optional):** 15-sec 9:16 vertical and 16-sec 16:9. Opens product-in-hand, mid 3 use shots (jar, spoon, craft), end card `Verandah Goods — ships from Australia` + URL. No voice-over medical claims; "easier grip" not "treats arthritis."

### Sitelinks (4, with 2-line descriptions each)
1. **Kitchen Ease Bundle** → `/collections/kitchen-ease` | Jar openers, weighted cutlery, lid grips. | Ships from AU in 2–5 business days.
2. **Craft & Hobby Kits** → `/collections/craft-hobby` | Diamond painting and paint-by-numbers. | Large-format, easy-to-see pieces.
3. **Reading & Magnifiers** → `/collections/reading` | Lit magnifiers and page holders. | Rechargeable, adjustable stand.
4. **Customer Reviews** → `/pages/reviews` | Real AU customer feedback. | Plain-English product notes.

### Callouts (8, ≤25 char)
1. `Ships From Australia`
2. `30-Day Returns`
3. `PayPal & Apple Pay`
4. `Phone Support Weekdays`
5. `Free Shipping Over $69`
6. `Founder-Picked`
7. `Trusted by 500+ AU Buyers [REPLACE_BEFORE_LAUNCH]`
8. `Plain-English Returns`

> Callout #7 is held until we have verifiable order data. Do NOT publish until 500 genuine orders shipped. Until then substitute `Real Humans Answer Email`.

### Structured snippets
- **Brands:** Verandah Goods
- **Featured:** Kitchen Ease Bundle, Craft Kit Bundle, Reading Aid Bundle, Garden Bundle
- **Models:** Easy-Grip, Weighted, Lit-Magnifier, Large-Format, Hands-Free
- **Styles:** Kitchen, Craft & Hobby, Reading, Garden, Gift Bundles

### Promotion extension
`Free Shipping on orders over $69 | code not required | AU-wide`

### Audience signals (PMax + Campaign 3 observation)

**In-market:** Home & Garden > Kitchen & Dining; Home & Garden > Home Decor; Hobbies & Leisure > Arts & Crafts; Gifts & Occasions > Gifts.

**Custom `senior-buyer-intent`:** searches — `jar opener australia`, `weighted cutlery`, `diamond painting kit`, `easy grip kitchen`, `large print crossword`, `gifts for grandma`, `gifts for mum 70th birthday`. URLs — bettercaremarket.com.au, independenceshop.com.au, aidacare.com.au, amazon.com.au/kitchen-aids, etsy.com/diamond-painting-au.

**Custom `gifter-intent`:** searches — `gift for 70th birthday`, `practical gift for parent`, `mother's day gift australia`. URLs — notonthehighstreet.com, hardtofind.com.au.

**NOT used:** age demographics (Google restricts retail age-targeting), health audiences, hospital/aged-care affinity. Intent only.

---

## 6. Responsive Search Ads (RSA) — Campaign 3

Write one RSA per ad group. All RSAs share the same framework; only the verticalised lines change. Example below is **Ad Group A: Jar & Bottle Opening**. Replicate pattern for B, C, D, E with themed lines.

### RSA: `rsa-jar-openers-v1`

**Final URL:** `https://verandahgoods.com.au/collections/kitchen-ease`
**Display path:** `/kitchen-ease` / `/jar-opener`

**Headlines (15 × ≤30 char):**
1. `Easy-Grip Jar Opener AU`
2. `Open Jars Without The Fight`
3. `Ships From Australia`
4. `Built For Everyday Hands`
5. `30-Day Returns`
6. `Phone Support Weekdays`
7. `Founder-Picked, AU Shipped`
8. `Calm, Capable Kitchen Tools`
9. `Verandah Goods`
10. `Weighted & Lightweight Grip`
11. `No Jargon. Plain English.`
12. `Free Shipping Over $69`
13. `Sensible Home Helpers`
14. `Explore Kitchen Ease`
15. `Shop The Range Today`

**Descriptions (4 × ≤90 char):**
1. `Ships from Australia. 30-day easy returns. PayPal, Apple Pay, card.`
2. `Founder-picked jar openers and kitchen helpers. Plain-English product notes.`
3. `Phone support weekdays. Real humans answer email. No dark patterns.`
4. `Free shipping on orders over $69. Explore the Kitchen Ease range.`

**Sitelink + callout assignments:** inherit account-level sitelinks + callouts.

### RSA pattern for other ad groups

- **B (Weighted cutlery):** swap H1 `Weighted Cutlery AU`, H2 `For Steadier Meals`, desc `Weighted cutlery that sits well in the hand.`
- **C (Craft kits):** H1 `Diamond Painting Kits AU`, H2 `Large Pieces, Easy To See`, desc `Hobby kits that arrive complete, no extras to buy.`
- **D (Reading/magnifier):** H1 `Lit Magnifier + Stand`, H2 `Hands-Free Reading`, desc `Rechargeable magnifier with adjustable stand and light.`
- **E (Garden):** H1 `Long-Handle Garden Tools`, H2 `Less Bending Required`, desc `Lightweight garden tools picked for comfort.`

**Compliance check every line:** no `cure`, `treat`, `prevent`, `medical`, `TGA`, `NDIS`, `only 3 left`, `hurry`, `old`, `elderly`, `seniors`, `disabled`, `arthritic`. (Rail per `06-legal/compliance-and-ethics-rails.md`.)

### Pin strategy
Pin Headline 9 (`Verandah Goods`) to position 3 only. Leave the rest unpinned so Google's learning finds the combo. Over-pinning is the #1 RSA performance killer.

---

## 7. Budget Ladder

| Week | Total Daily | PMax | Brand | Problem-Aware | Solution-Aware | Decision Rule |
|---|---|---|---|---|---|---|
| 1 | $100 | $60 | $10 | $30 | — | Learning phase. Do not touch. |
| 2 | $150 | $90 | $15 | $45 | — | Hold if ROAS ≥ 0.8. Pause losing ad groups only. |
| 3 | $200 | $120 | $20 | $60 | — | If blended ROAS > 1.5, scale. If < 0.8, restructure not add. |
| 4 | $300 | $180 | $30 | $90 | — | Add Solution-Aware only if wk 3 ROAS ≥ 1.5. |

- **Month-1 total spend:** ~$5,300 AUD.
- **Month-2 target:** $9-12k if MER (blended) ≥ 1.8 and CAC < $45.
- **Scaling rule:** never raise a PMax budget >20% per 3-day window (resets learning).
- **Kill rule:** any Search ad group with 30+ clicks and 0 conversions after 5 days → pause, SQR review, add negatives, relaunch once.

---

## 8. Conversion + Reporting

### Conversion weighting
- Purchase: dynamic order_total (AOV target $85).
- Begin Checkout: $10.
- Add to Cart: $5.
- Phone call >60s: $15.

Only Purchase is a "primary" goal. Smart Bidding optimises that single goal. The other three are "observation only" — they guide analysts, not the algorithm.

### Automated alerts (Google Ads Scripts)

Deploy 4 scripts on day 1 from the Google Ads Scripts library (or Optmyzr equivalent):

1. **Spend Pacer** — alerts if any campaign spends >130% of daily budget by 2pm AEST. Email: `yuji@verandahgoods.com.au` + SMS via Twilio webhook.
2. **ROAS Floor** — daily at 9am runs ROAS query; any campaign <0.8 ROAS over trailing 3 days → email flag.
3. **Disapproval Watch** — runs hourly. Any ad/asset status = `DISAPPROVED` → immediate email.
4. **Negative Keyword Conflict** — weekly Sunday 8am. Flags keywords blocked by our own negative list.

Scripts lifted from `https://developers.google.com/google-ads/scripts/docs/examples`. Each <200 lines.

### Weekly review template (Sundays, 30 min)

**The 5 numbers:**
1. Spend (AUD)
2. Conversions (purchases)
3. ROAS (revenue / spend)
4. CAC (spend / purchases)
5. New-to-brand %

**The 3 changes (max):**
- Budget shift between campaigns.
- Up to 5 new negative keywords.
- Up to 2 ad copy swaps.

No more than 3 changes per week. Discipline over cleverness.

---

## 9. Policy Safety — Pre-Launch Ad Copy Checklist (15 items)

Run against every ad, sitelink, callout, image, and landing page destination.

1. [ ] No medical / therapeutic claim (no `cure`, `treat`, `heal`, `relieve pain`, `therapy`, `rehab`).
2. [ ] No regulatory-body shorthand (no `TGA approved`, `NDIS`, `Medicare`, `DVA`, `PBS`).
3. [ ] No target-demographic language (no `elderly`, `senior`, `for disabled`, `for arthritic hands`, `old people`).
4. [ ] No fake scarcity (no `only 3 left`, `ends tonight`, `24hr flash sale` unless literally true and documented).
5. [ ] No fake reviews or star ratings unless sourced from Merchant Center or verified reviews platform.
6. [ ] No misleading price (sale price must reflect genuine prior price held ≥ 30 days).
7. [ ] Shipping origin stated truthfully (`ships from Australia` only if the 12 SKU feed confirms AU warehouse — audit Merchant Center shipping attribute).
8. [ ] Returns statement matches site policy exactly (30-day, buyer pays return unless faulty).
9. [ ] Business name matches ASIC registration + Merchant Center verified address.
10. [ ] Trademark check: no competitor brand terms in any headline or description (Google Ads Trademark Policy).
11. [ ] Landing page loads in <3s on mobile 4G and matches ad promise (Google Misleading Representations rule).
12. [ ] Clear contact info: phone, email, ABN, physical address on footer (ACCC consumer law).
13. [ ] Australian Consumer Law notice on returns page: `Our goods come with guarantees that cannot be excluded under the Australian Consumer Law.`
14. [ ] Dropshipping policy 2025-2026: supplier agreement on file, product availability real-time synced, seller-of-record = Verandah Goods Pty Ltd.
15. [ ] Merchant Center feed has all required AU attributes: `identifier_exists`, `gtin` where available, `brand`, `item_group_id` for variants, `shipping[country:AU]`.

A failed item = stop. Fix + re-review. No launches with open failures.

---

## 10. First 7-Day Playbook

**Day 1 (Mon) — Launch.** 09:00 AEST: run §9 checklist, all green. 10:00: launch Campaigns 1, 2, 3 (4 stays drafted). Submit 5 RSAs (one per A-E). Submit PMax asset group complete. Turn on the 4 scripts. 17:00: verify Enhanced Conversions in Tag Assistant + Merchant Center feed live.

**Day 2-3 — Observe.** Do not touch. Smart Bidding needs ≥50 conversions. Only action: fix any disapproval within 2 hours.

**Day 4 — Disapproval review.** Audit asset statuses. Appeal legitimate disapprovals; replace ambiguous ones. Add ≤10 SQR negatives.

**Day 5 — Pacing review.** If any campaign >110% daily, cut 10%. If <70%, leave it — PMax under-paces early. Verify Merchant Center approval rate >90%.

**Day 6-7 — Weekly review.** Run the 5 numbers (§8). Compare vs North Star (month-1 target: 30 purchases, ROAS ≥ 0.8, CAC < $60). Make ≤3 changes: usually (a) trim a low-converting ad group, (b) add ~5 SQR negatives, (c) pause the weakest PMax image. Write a 1-paragraph note to `07-ads/week-1-retrospective.md`.

---

## Replication Hook

Everything in this plan — MCC, shared negative list `VG-Global-Negatives`, audience segment definitions, RSA framework — ports to brand #2 by changing 6 values: business name, final URL, display path, 5 images, brand headlines, custom segment seed URLs. Target replication time: 90 minutes.

---
