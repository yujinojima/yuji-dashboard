# Launch Runbook — Verandah Goods (AU Senior Dropship Play)

**Owner:** Tron (orchestrator) on behalf of Yuji (founder-operator)
**North Star:** ROAS ≥ 2.0 blended by Day 30, weekly revenue ≥ AUD $2k.
**Operating rule:** every task has an owner, a time estimate, a verification step, and a dependency gate. No task is "done" until verified.

---

## Phase 0 — Pre-launch setup (D-14 → D-1)

### D-14 — Foundations (Yuji, ~3h)
| Task | Owner | Time | Verify | Gate |
|------|-------|------|--------|------|
| Register sole-trader ABN via abr.gov.au | Yuji | 30m | ABN appears in ABN Lookup | none |
| Open business bank account (Up, CommBank, or Wise Business) | Yuji | 60m | BSB + acct number in hand | ABN |
| Buy `verandahgoods.com.au` (Crazy Domains / VentraIP) | Yuji | 20m | WHOIS resolves | none |
| Create `hello@verandahgoods.com.au` via Google Workspace (Business Starter, $9.60/mo) | Yuji | 30m | Test email received | Domain |
| Create 1Password vault `VerandahGoods` — store ABN, bank, domain, GSuite | Yuji | 20m | All 4 records saved | none |

### D-13 — Shopify spine (Yuji, ~2h)
- Shopify Basic signup ($32 AUD/mo), AU store address, AUD currency, Sydney timezone. **Verify:** admin loads at `verandahgoods.myshopify.com`.
- Install Dawn theme → duplicate as "Verandah Live". **Gate:** theme duplicated before editing.
- App installs (free tier where possible): Klaviyo, Judge.me (reviews), Shopify Inbox, Loox (optional), DSers or CJ Dropshipping app, Google & YouTube channel, Meta channel, Pinterest channel. **Verify:** each app in Admin > Apps list.
- Connect `verandahgoods.com.au` → set as primary, force HTTPS, enable www redirect. **Verify:** `https://verandahgoods.com.au` serves the holding splash.

### D-12 — Supply chain partners (Yuji, ~4h)
- Shortlist 3 suppliers per category (garden, kitchen aid, sleep, mobility-lite) on CJ Dropshipping + Zendrop. Filter: AU warehouse or <10-day ship, ≥4.7 rating, ≥500 orders.
- Sign up AU 3PL backup (James & James AU, or Shippit fulfilment) for bulky/hero SKUs. **Verify:** account created + pricing sheet downloaded.
- Email top supplier per SKU with intro, tax invoice requirements, shipping SLA ask, and sample request. **Gate:** min 1 supplier replied per category before D-9.

### D-11 → D-9 — Catalogue build (Yuji + VA, ~12h total)
- Upload 12 SKUs (8 hero + 4 bundle) per `05-store/storefront-spec.md`. Fields: title, handle, vendor="Verandah Goods", type, 5 bullet benefits, spec block, 4+ images, SEO title/meta, alt text.
- Create 4 bundle SKUs (e.g., "Garden Starter Set") with component mapping. **Verify:** preview PDP renders price + images + buy button.
- Photography: **Step 1 — placeholder renders.** Run `prototype/generate-images.sh` (set `FAL_KEY` first; ~3 min, ~$0.40 for 16 images). Generates hero, founder, 3 bundle, and 11 SKU JPGs from `prototype/prompts.json`. SVG fallbacks already ship if generation is skipped. **Step 2 — real photography.** Within 14 days of launch commission a real AU shoot for hero + 3 bundle + top-3 SKU images (Fiverr or local photographer; $20-60/image). Renders are LAUNCH-SAFE for ads/PDPs but the brand wedge ("verandah-real, not studio-white") only fully fires once real photos land. **Gate:** every PDP has ≥4 images (renders count) before D-8; real photography swap-in is a Day-30 milestone.
- Tax: products marked taxable; GST registration deferred until revenue >$75k (note in compliance log).

### D-8 — Copy + IA (Yuji, ~4h)
- Paste homepage blocks from `04-brand/homepage-copy.md` into theme sections: hero, category tiles, "Why Verandah", reviews placeholder, founder letter, trust row.
- Build 3 collection pages: Garden, Kitchen Aid, Sleep Better. Add collection descriptions (80-120 words, benefit-led).
- PDP template polish: above-fold price+buy+shipping-promise; tab accordion for specs, returns, delivery. **Verify:** Lighthouse mobile ≥ 70.

### D-7 — Legal & trust (Yuji, ~2h)
Per `06-legal/compliance-and-ethics-rails.md`:
- Pages: Terms of Service, Privacy Policy, Shipping & Delivery, Returns & Refunds (ACL-compliant), Contact, About. Use Shopify's generators then hand-edit the AU-specific clauses (ACCC, ACL guarantees, 14-day change-of-mind).
- Footer: ABN displayed, `hello@` email, physical return address (home address or PO Box — PO Box preferred).
- Cookie banner (Shopify native). **Verify:** every page linked in footer; all load <1s.

### D-6 — Payments live (Yuji, ~1.5h)
Per `05-store/payments-and-tracking-sop.md`:
- Shopify Payments: enable, complete ID verification (driver licence), link bank account. **Verify:** "Ready to accept payments" banner gone.
- PayPal Business: connect, link same bank. **Verify:** test $1 refund cycles cleanly.
- Afterpay optional — activate if Shopify Payments approved in AU.
- Run 3 test transactions (real card, $1 product, then refund). **Gate:** payouts schedule confirmed before D-5.

### D-5 — Measurement stack (Yuji, ~3h)
- GA4 property `verandahgoods-au`, install via Google & YouTube channel. Enable Enhanced Measurement.
- Meta Pixel: create in Business Manager, install via Meta channel, enable CAPI via Shopify native integration (no Zapier needed).
- Google Ads conversion tag: create 3 actions — Purchase (primary), Begin Checkout, Add to Cart. Install via Google channel.
- Pinterest tag: enable via Pinterest app, verify domain.
- **Verify:** place test order → within 15 min confirm events appear in GA4 DebugView, Meta Events Manager, Google Ads > Conversions, Pinterest Events. **Gate:** all 4 showing before D-3.

### D-4 — Klaviyo flows (VA + Yuji review, ~3h)
- Connect Klaviyo to Shopify, sync historical (empty).
- Build 4 flows from `04-brand` email library: (1) Welcome Series (3 emails, 10% first-order code), (2) Abandoned Cart (3 emails @ 1h / 24h / 72h), (3) Browse Abandonment (2 emails), (4) Post-Purchase Care (3 emails — thank-you, care tips, review request Day 14).
- Load signup form (exit-intent + footer embed). **Verify:** trigger each flow with a test email, confirm all sends.

### D-3 — Google Ads scaffolding (Yuji, ~2h — paused)
Per `07-ads/google-ads-plan.md`:
- Google Ads account under an MCC (create MCC first for future stores). Link GA4, Merchant Center, Shopify.
- Merchant Center: shipping settings (AU flat + free >$80), tax settings, automatic product feed from Shopify.
- Campaigns (draft, **paused**): Brand Search ($20/day), PMax — Garden & Kitchen ($50/day), with product feed + 15 assets (5 headlines, 5 long headlines, 5 descriptions, 10 images, 3 videos, 5 lifestyle).
- Conversion primary = Purchase only (do not stack microconversions). **Gate:** all policy checks green, no disapprovals.

### D-2 — Organic channels warm-up (VA, ~4h)
- Pinterest Business account + claim domain. Create 5 boards (Garden, Kitchen Helpers, Cosy Sleep, Gifts for Mum, Verandah Stories). Produce first 20 pins (Canva template from `07-ads/content-and-channel-plan.md`).
- Facebook Page + Instagram Business. Upload 9 grid tiles + 3 reels (founder intro, product demo, testimonial-style). Link FB/IG to Shop.
- **Verify:** all channels publish-ready with bio, link, cover image. **Gate:** no channel empty on launch.

### D-1 — Pre-flight (Yuji, ~3h)
- **End-to-end test ×5:** desktop Chrome, mobile Safari (iOS), mobile Chrome (Android), incognito card, PayPal flow. Place, confirm email, refund. Log any break.
- Customer support test: send ticket to `hello@`, confirm Shopify Inbox routes it, reply within 1h.
- Conversion tracking: one final $1 order — verify 4-stack (GA4 / Meta / Google Ads / Pinterest) fires **Purchase** with correct revenue.
- Klaviyo: trigger welcome, abandoned cart, post-purchase. Verify all 4.
- Legal pages: click every footer link.
- Tooling audit: every login in 1Password. 2FA on Shopify, Google Ads, Meta, bank, domain registrar, Klaviyo.
- **Gate:** all 6 checks green → Phase 1. Any red → slip by 24h, don't launch dirty.

---

## Phase 1 — Launch Day (Day 0, hour-by-hour)

| Time | Action | Verify |
|------|--------|--------|
| 06:00 | Place $1 test order. Confirm tracking on GA4, Meta, Google Ads, Pinterest | Screenshot in `09-runbook/day0-log.md` |
| 07:00 | Unpause Brand Search ($20/d) + PMax Garden/Kitchen ($50/d). Total = $70/day | Campaigns "Eligible" in Google Ads |
| 08:00 | First organic FB post + IG grid tile + 3 Pinterest pins | Links click through to correct PDP |
| 09:00 | Founder letter email to seed list (friends, family, prior supporters) via Klaviyo | Open rate tracked |
| 10:00 | Monitor impressions + disapprovals. Expect <100 impressions this early | No disapproved assets/products |
| 12:00 | Lunch check: support inbox zero, any orders reviewed | Screenshot |
| 14:00 | PMax learning-phase signal check (don't edit — read-only) | Note impressions, clicks, any conversions |
| 16:00 | Day-close review. Post numbers to `daily-log.md` | 5-number dashboard filled |
| 18:00 | **Laptop shut.** No edits, no dashboard refresh, no panic-scroll. | Discipline gate |

**Rule:** on Day 0, **no campaign edits after 07:00** unless there's a live disapproval or billing fail. Smart Bidding hates twitch.

---

## Phase 2 — Week 1 (Days 1-7)

**Daily rhythm (~1.5h):**
- 08:30 — support inbox zero (Shopify Inbox + `hello@` email). SLA: reply within 4 business hours.
- 09:00 — fulfilment check: every paid order routed to CJ/Zendrop/3PL with tracking assigned within 24h.
- 09:30 — creative spot-check: scan Google Ads + Meta for disapprovals; fix and resubmit same-day.
- 10:00 — 5-number update to `daily-log.md`.
- 16:00 — close the window. No evening edits.

**Hard rules:**
- PMax learning phase: **do not touch** for 7 days or 50 conversions (whichever first). No budget changes, no bid changes, no asset swaps.
- Brand Search can be tuned anytime (keywords only, not bids).
- Day 3: write retrospective note (3 lines: what's working / what's noise / what's broken).
- Day 7: weekly review vs North Star. Compute 7-day blended ROAS = revenue ÷ ad spend. Target trajectory ≥ 2.0.

**Decision gate @ Day 7:**
- Green (ROAS ≥ 1.5 & ≥3 orders) → continue at $70/day into Week 2 auto-scale logic.
- Amber (revenue >0 but ROAS <1.5) → hold budget, open creative iteration for Week 2.
- Red (0 orders + <500 sessions) → diagnostic: traffic vs conversion. If traffic OK, store problem; if no traffic, PMax asset problem. Fix before Week 2.

---

## Phase 3 — Weeks 2-4 (Days 8-30)

**Weekly cadence:**
| Day | Ritual | Output |
|-----|--------|--------|
| Mon | Data review (Shopify + GA4 + Ads). Set week's creative & offer decisions. | Weekly plan note |
| Tue | VA uploads new 10-pin batch. Yuji drafts blog post (600 words, SEO keyword from `07-ads/content-and-channel-plan.md`) | Published blog + pins |
| Wed | New ad creative (2 images + 1 video) swapped into PMax asset group, 2 new Brand Search ad variants | Uploaded, in-review |
| Thu | Klaviyo broadcast to full list (product story + offer). | Campaign sent |
| Fri | Weekly Director update (template below). 5 numbers + 3 decisions + 1 unknown. | Slack/doc post |
| Sat | Half-day support catch-up (if backlog). | Inbox zero |
| Sun | Rest. No store work. | Discipline gate |

**Budget ladder (no skipping steps):**
- Week 2: if 7-day ROAS > 1.5 → PMax from $50 → $100/d; Brand stays $20/d; **total $120/d**. If <1.5, hold.
- Week 3: if 14-day ROAS > 2.0 sustained → PMax $150/d; launch Solution-Aware Search (aching-back / can't-kneel keywords) at $30/d; **total $200/d**.
- Week 4: if 21-day ROAS > 2.0 AND repeat-customer rate signal (any 2nd orders appearing) → PMax $200/d, Solution Search $50/d, Brand $30/d, test Pinterest Ads $20/d; **total $300/d**.

**Do not scale on a single strong day.** Require 7-day rolling ROAS to hit the gate.

---

## Phase 4 — Decision Gate @ Day 30

Director tree (per `01-strategy/director-strategic-frame.md` and `08-finance/money-maker-financial-model.md`):

| Verdict | Signal | Action |
|---------|--------|--------|
| **Green** | 3 consecutive weeks ROAS ≥ 2.0 AND weekly revenue > $2k | Scale paid to $500-1000/day. Begin Store #2 niche research (`10-replication/`). Lock supplier agreements on top 3 SKUs. |
| **Amber** | Weekly revenue $500-2000 AND ROAS 1.0-1.9 | 30-day iteration: new hero creative, new offer (bundle discount or free-gift threshold), AOV lift via upsell app. Hold budget. Re-evaluate Day 60. |
| **Red** | Hit kill criteria in financial model (ROAS <0.8 for 14 days, OR net cash burn >$3k, OR >5% dispute rate) | Pause all paid ads. Keep organic + email. Decide within 7 days: pivot niche (stay on same store) OR retire and redeploy capital. |

Director writes the verdict. Tron schedules the next 30 days. Money Maker audits revenue alignment.

---

## Daily 5-Number Dashboard Template

Paste into `daily-log.md` every day by 16:00:

```
Date: YYYY-MM-DD | Day N
1. Revenue (AUD):      $___
2. Orders:              __
3. AOV:                $___
4. Blended ROAS:      _.__   (revenue ÷ all ad spend today)
5. Support tickets open: __
Notes (1 line): ___
```

No charts. No commentary >1 line. Discipline = five numbers, every day.

---

## Weekly Director Update Template

Every Friday by 17:00. Paste to `weekly-log.md` and Director channel:

```
Week: N (YYYY-MM-DD to YYYY-MM-DD)

Five numbers:
  • Revenue:               $____
  • Orders:                 ___
  • Blended ROAS:          _.__
  • New email subscribers:  ___
  • Repeat-customer count:  ___

Three decisions needed (Director input required):
  1. ___
  2. ___
  3. ___

One unknown (research target for next week):
  • ___
```

---

## Roles — Yuji vs VA vs Agency

**Yuji himself (non-delegable):**
- Director decisions, budget approvals, all gate calls
- First 30 days of Google Ads campaign structure & bid strategy
- Founder letter emails + brand voice copy
- Supplier relationships, payment/banking, legal signoffs
- Daily 5-number + weekly Director update

**VA ($15-25/hr AU-timezone, Philippines/AU, 15-20h/week starting Week 2):**
- Shopify product uploads, catalogue maintenance
- Pinterest pin production (Canva), scheduling
- Customer support tier 1 (shipping status, returns, FAQ; escalate edge cases)
- Klaviyo segment maintenance, campaign build from templates
- Weekly ops report into Yuji's inbox

**Agency — NOT YET.** Defer to Month 3+.

**Why VA-first, not agency:**
1. Agencies cost $1500-3000/mo minimum. Financial model shows that kills Month 1-2 contribution margin before Smart Bidding has learned. A VA at $400-600/mo preserves runway.
2. First store is a learning engine — Yuji needs hands-on-keyboard intuition for what's working in Google Ads and creative. Outsourcing that in Month 1 outsources the edge.
3. Once Store #1 hits green gate and Store #2 launches, agency becomes an aggregate bet across 2-3 stores — economics flip.
4. Rule: **agency is a scaling multiplier, not a launching mechanism.**

VA hiring: OnlineJobs.ph or Support Shepherd. Start 10h/week trial Week 2, expand to 20h/week if delivery quality ≥ 8/10.

---

## Tooling Access Checklist (end of D-1)

All of the below stored in **1Password vault `VerandahGoods`**, 2FA enabled everywhere:

**Core identity**
- ABN + bank account login
- Domain registrar (Crazy Domains / VentraIP)
- Google Workspace (hello@verandahgoods.com.au)

**Store & payments**
- Shopify Admin
- Shopify Payments (ID-verified)
- PayPal Business
- Afterpay (if activated)

**Measurement**
- Google Ads (+ MCC parent)
- Google Analytics 4
- Google Merchant Center
- Google Search Console
- Meta Business Manager (incl. Pixel + FB Page + IG)
- Pinterest Business

**Marketing**
- Klaviyo
- Canva Pro (team seat for VA)
- Shopify Inbox

**Supply**
- CJ Dropshipping + Zendrop
- AU 3PL partner portal
- Supplier contacts (shared note in 1Password)

**Ops**
- 1Password itself (recovery key printed, stored in sealed envelope at home)
- Bitwarden as cold-backup for the 1Password recovery key
- Notion / doc store for `daily-log.md`, `weekly-log.md`, retros

**Verification on D-1:** Yuji logs into each tool from a fresh browser profile with 1Password autofill. Any account that fails = red gate, fix before 18:00 D-1.

---

## Escalation rules (any day)

- **Payment disabled / held funds:** stop ads, contact Shopify Payments support within 1h, log case number. Do not rerun ads until resolved.
- **>2 disapprovals same day:** pause the offending campaign, check policy center, appeal. Don't let disapprovals accumulate.
- **Chargeback received:** respond within 48h with tracking + delivery proof (SOP in `05-store/payments-and-tracking-sop.md`).
- **Supplier stockout on a hero SKU:** switch to backup supplier within 24h; if none, mark SKU "sold out" on PDP and remove from PMax feed.
- **Anything ambiguous:** escalate to Director via weekly update unless cash or legal risk — those are same-day.

---

**End of runbook.** Any deviation from this sequence requires a Director-logged exception. Tron owns the schedule; Yuji owns the calls.
