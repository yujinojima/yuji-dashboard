# Director Strategic Frame — AU Senior Dropship Play

**Revenue tag:** REVENUE-DIRECT | **Time to revenue:** <90d | **Allocation:** counts inside the 80% revenue-direct budget per `ai-core/rules/revenue-mindset.md`.

Operating thesis: the sloppy "AliExpress dropship to 55+ AU women" is the pattern Google and ACCC hunt. The winning version is a **curated AU-compliant storefront for an underserved high-LTV demographic, with radical transparency on provenance and shipping**. That version clears Google Ads policy, keeps Stripe happy, and hits $10k/week.

---

## 1. North Star Metric

**Weekly paid-ad ROAS >= 2.0, sustained for 3 consecutive weeks, at >= AUD 2,000/week ad spend.**

Defended against alternatives:
- *Revenue alone* — lets us bleed cash on vanity growth; not a health signal.
- *Contribution margin* — correct direction, but invisible in week 1 and hides ad-market feedback.
- *AOV / CVR* — inputs, not outcomes. A store can have great CVR and lose money.
- *LTV:CAC* — right metric eventually, but needs 60–90 days of repeat data; cannot steer week 1.

ROAS >= 2.0 at scale and duration proves three things simultaneously: (a) Google Ads is not throttling/flagging the account, (b) unit economics survive AE shipping + refunds + returns + payment fees, (c) creative+offer+audience triangle is real, not a one-week novelty spike. This is the single gate to the $10k/week replication model.

## 2. Ideal Customer Profile

- **Age:** 58–72 (core), 55–78 (tails). Self-identifies as "in my sixties."
- **Income:** AUD 45–95k household, or age-pension-plus-super retiree with AUD 25–60k disposable.
- **Geography:** Suburban/regional AU. Metro ring, Sunshine Coast, Newcastle, Geelong, Hobart, Adelaide hills.
- **Digital comfort:** 6/10 — shops on iPad, reads email daily, uses Facebook daily, does not use TikTok.
- **Pain:** daily frictions that "no one designs for" — arthritic hands, fading near-vision, bending hurts, gifts for grandkids feel generic, hobby supplies are priced for craft-shop markups.
- **Purchase triggers:** FB ad mid-morning coffee scroll; email from a brand she already trusts; a grandchild's birthday; a friend's recommendation; a flare-up of pain.
- **Payment:** PayPal is non-negotiable (30–45% of this demographic will abandon without it). Apple Pay growing. Stripe card second. Afterpay irrelevant for this cohort.

**Day in the life (Margaret, 64, Ballarat):** Wakes 6:30, coffee on the verandah, reads the *Guardian Australia* email. Walks the kelpie. Home by 8:30, sits with the iPad — Facebook first, scrolling grandkids' photos. An ad slips in: soft-grip kitchen tools, AU flag in the corner, "ships from Sydney warehouse, 3–5 days." She saves it. Ten a.m. she video-calls her daughter in Perth. Noon, she's in the garden. Back pain flares bending for weeds. She sits, iPad again — the saved ad is still open. Price is AUD 49, PayPal button visible, 30-day returns, phone number in the footer. She reads the two-paragraph founder story — it sounds like a real person, not a Shopify template. She buys. She forwards the order confirmation to her daughter. That forward is the LTV lever we live and die on.

## 3. Positioning Wedge

**For Australian women over 60 who want daily life to feel easier and more dignified, we are the curated homewares and hobby brand that ships from AU warehouses with honest provenance and phone-answered support — unlike the faceless AliExpress resellers and the overpriced chemist-aisle "senior" products.**

## 4. Five Niche Candidates (Ranked)

Filters applied: curated-AE sourcing feasible, AU-compliant (no TGA/electrical/medical), passes Google Ads misleading-claims policy, landed cost < AUD 35, gift-giveability, low returns risk.

1. **Arthritis-friendly kitchen & home tools** (jar openers, ergonomic peelers, weighted cutlery, easy-grip gardening shears). *Rationale:* universal pain, high perceived value, non-medical framing ("easy-grip", not "arthritis aid"), AOV AUD 45–85 bundle-friendly. *Rejection risk:* any therapeutic claim drags it into TGA — copy discipline required.
2. **Hobby kits — paint-by-numbers, diamond painting, quilting notions.** *Rationale:* evergreen repeat purchase, huge AE supply, gift-perfect, no regulatory surface. *Rejection risk:* commoditised on Amazon — curation + AU warehousing + brand story are the moat.
3. **Senior gardening accessories** (kneeler seats, long-handle tools, lightweight hose systems, raised-bed kits). *Rationale:* AU-garden-culture tailwind, emotional fit, bundleable, AOV AUD 60+. *Rejection risk:* seasonality (Q2–Q3 AU winter dip) — plan 2nd niche overlap.
4. **Grandmother-to-grandchild gift kits** (curated boxes: craft + book + note card). *Rationale:* best LTV story, gift-occasion demand, Instagram/FB-shareable. *Rejection risk:* higher ops complexity (kitting) — needs 3PL partner, not pure dropship.
5. **Vision-friendly reading aids** (large-print puzzle books, lighted magnifiers framed as "reading lamps", ergonomic book stands). *Rationale:* clear pain, gift-giveable, AOV stackable. *Rejection risk:* lighted magnifiers flirt with medical-device framing — copy and category must stay "reading lamp".

**Director's lean:** #1 primary, #2 as adjacent category for the same store. Both clear all gates and together give enough SKU variety for a real brand, not a one-SKU test.

**Explicitly rejected this round:** low-impact home fitness (electrical/injury risk), memory-support games (cognitive claims = TGA trap), hearing-aid accessories (medical-device adjacency), pet care (different ICP + demographic leak).

## 5. Go/No-Go Gates (130-min loop halts)

- **Gate A (t+50 min) — Unit economics:** if no chosen niche shows >= 3x markup at landed cost < AUD 35 with AU 3PL or AU-warehoused AE supplier delivering <= 10 business days, **halt**. Cannot make ROAS 2.0 math work otherwise.
- **Gate B (t+85 min) — Compliance:** if ACL (Australian Consumer Law) + ACCC country-of-origin + Google Ads misleading-claims review surfaces any must-have claim we cannot make honestly, **halt and pivot niche**.
- **Gate C (t+115 min) — Launch readiness:** if by this point we lack (a) legal entity path, (b) PayPal + Stripe approval readiness, (c) at least 6 SKUs with supplier-verified stock and images we can legally use, **halt and downgrade to soft-launch plan**, not full paid launch.

## 6. Decision Rights

- **Niche pick (final):** Director.
- **Pricing & unit economics:** Money Maker proposes, Director approves.
- **Creative, copy, brand voice:** Copywriter owns; Content Strategist reviews; Director approves launch-day hero assets only.
- **Store build & tech:** Frontend Builder + Backend Builder; Tron coordinates; no Director sign-off needed below launch gate.
- **Legal/compliance copy:** Researcher drafts, Director approves (personal liability).
- **Launch go-live:** Director, after Gate C passes.

## 7. Definition of Done (130-min deliverable)

The play ships when these artefacts exist under `ai-core/plays/au-senior-dropship/`:

1. `01-strategy/director-strategic-frame.md` (this doc).
2. `02-research/niche-scorecard.md` — five niches scored on margin, ship-time, compliance, ad policy, LTV.
3. `02-research/supplier-shortlist.md` — >= 3 AE suppliers per winning niche with AU-warehouse verification.
4. `03-product/sku-sheet.csv` — 6–12 SKUs: cost, landed, retail, margin, images, claims copy.
5. `04-brand/brand-brief.md` — name, voice, visual direction, tagline, founder story.
6. `04-brand/voice-guide.md` — do/don't copy patterns for the 60+ AU voice.
7. `05-store/storefront-spec.md` — pages, trust elements, PayPal/Stripe/Apple Pay, shipping-promise copy.
8. `06-legal/compliance-checklist.md` — ACL, ACCC provenance, privacy, returns, TGA-avoidance copy rules.
9. `07-ads/google-ads-plan.md` — campaign structure, keywords, negatives, policy-safe ad copy, daily budget ladder.
10. `07-ads/creative-brief.md` — 3 hero ad angles with ICP-specific hooks.
11. `08-finance/unit-economics.md` — per-SKU and blended P&L, break-even ROAS, path to $10k/week.
12. `09-runbook/launch-day.md` — hour-by-hour checklist from first ad dollar to day-3 review.
13. `10-replication/playbook.md` — how to clone this store to niche #2 in < 14 days.

If 10 of 13 exist and Gates A–C all passed, the run ships. Under 10 = partial; Director reviews and decides what to patch before any paid traffic turns on.
