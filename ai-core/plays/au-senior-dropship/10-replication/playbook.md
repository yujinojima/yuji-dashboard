# Replication Playbook — Cloning Verandah Goods into Stores #2/#3/#N

Verandah Goods is Store #1. The real asset is not one store — it is a repeatable system that spins up niche-specific AU senior-women stores on a 14-day clock. This is the recipe.

## 1. What's reusable across stores (zero marginal cost)

These assets carry over from Verandah Goods to every subsequent store with light re-skinning only:

- **Compliance & ethics pack** — the AU mandatory-claims register, ACCC-safe language list, TGA-trigger blocklist, cooling-off and refund copy, ACL statements. Cost to rebuild: $0.
- **Legal templates** — Terms, Privacy Policy, Refunds, Shipping, T&Cs, supplier agreements, VA agreement, freelancer NDAs. Swap brand name + ABN only.
- **Klaviyo flow templates** — welcome series, abandoned checkout (3-touch), post-purchase, review request, winback. Copy shell reused; subject lines re-voiced per brand.
- **Shopify theme config + app stack** — Dawn-based theme with senior-friendly customisations (18px+ type, WCAG AA contrast, sticky phone/chat), Judge.me, Klaviyo, Loop Returns, Rewind backup, AfterShip. Clone theme in 2 hours.
- **Ad creative formulas** — the 6 hook families, the "problem → gentle solve → AU social proof → offer" beat structure, the founder-story voiceover template.
- **Brand voice guide skeleton** — warm, plain, grandparent-respectful; no urgency tricks, no medical claims, no "beat ageing." Replace tone descriptors for niche.
- **Supplier vetting checklist + contracts** — AE gold-supplier thresholds, 3PL onboarding SOP, QC sampling protocol.
- **Finance model spreadsheet** — P10/P50/P90 scenario template; swap unit economics inputs.
- **Analytics stack** — GA4 + GTM container template, CAPI setup, UTM schema, weekly KPI dashboard.
- **Image-generation pipeline** — `prototype/generate-images.sh` + `prototype/prompts.json` template. Drop into the new store's prototype directory, edit prompts to swap product nouns (jar opener → kneeling pad, etc.) and the `brand_style_anchor` palette/setting, set `FAL_KEY` (or `OPENAI_API_KEY` / `REPLICATE_API_TOKEN`), run. Generates 16 prototype-grade product + scene renders in ~3 minutes. SVG fallbacks ship in the prototype until real photography replaces them. Cost per store at fal Nano Banana rates: ~$0.40 for the full set.

## 2. What must be re-built per store

- **Niche research** — market sizing, competitor teardown, pain-point interviews (5-10 AU women in target).
- **Brand name + domain + logo + palette** — unique identity.
- **SKU shortlist** — 10-15 products; supplier pre-orders for physical QC.
- **Hero creative** — founder story video, product demo, testimonial capture.
- **Trademark search** (IP Australia) and ABN registration under umbrella entity.
- **First 100 customer conversations** — voice calibration can't be copy-pasted.

## 3. Store-cloning process — 14-day sprint (Decision → Ads-on)

| Day | Workstream | Output |
|---|---|---|
| 1 | Niche lock + name shortlist | Niche scorecard filled, 5 names generated |
| 2 | Trademark + domain check, ABN add under parent | Clear name + .com.au secured |
| 3 | Supplier shortlist, sample orders placed | 8 AE suppliers, samples ordered |
| 4 | Brand brief written (reuse VG template) | Brand brief locked |
| 5 | Shopify store cloned, theme re-skinned | Store skeleton live (password-gated) |
| 6 | Legal pack installed, policies re-branded | Policies live |
| 7 | SKU sheet drafted (12 launch products) | SKU sheet v1 |
| 8 | **Run `generate-images.sh` on cloned `prompts.json`** | 16 placeholder renders in `assets/products/` and `assets/scene/` |
| 9 | Product pages written, real photography commissioned (renders ship until photos arrive) | Catalog live |
| 10 | Klaviyo flows cloned + re-voiced | Email automations armed |
| 11 | Ads accounts: Google Ads + Meta, CAPI hooked | Tracking verified |
| 12 | Creative production: 3 hero videos, 6 statics | Creative bank seeded |
| 13 | Compliance rails QA: claim audit, policy review | Ethics checklist signed |
| 14 | Soft launch: Brand + PMax at $50/day, email list warm | Ads on, monitoring active |

Sprint assumes Verandah Goods VA available to parallelise. Solo-founder version: 21 days.

## 4. Niche selection framework — Store #2

### Scoring rubric (1-5 per axis, total /40)

1. AU 55+ women relevance
2. AOV potential ($80+ = 4, $120+ = 5)
3. Supplier availability (AE + AU 3PL)
4. Compliance risk (low = 5, medical/beauty = 1-2)
5. Creative moat potential (story-led = 5)
6. Portfolio fit (non-cannibalising with VG = 5)
7. Seasonality smoothness (year-round = 5)
8. Google search intent volume

Min threshold: 28/40 to proceed.

### Five candidate niches (pair with Verandah Goods)

| Niche | Notes | Cannibalisation risk |
|---|---|---|
| **Grandparent gift hampers** (new-grandparent milestone) | Gift-driven, recurring emotional trigger, higher AOV, counter-seasonal | Low — gift buyer ≠ self-buyer |
| **AU coastal lifestyle homewares** (60+) | Overlaps VG garden aesthetic but indoor-coastal tilt; share supplier base | Medium — watch creative split |
| **Garden + wildlife homewares for retirees** | Native bird feeders, possum-safe items, veggie-patch aids | High — overlaps VG; DO NOT PICK |
| **Cosy-home textiles (throws, heated items, wool)** | Q2-Q3 winter boost, hedges VG gardening dip | Low — counter-seasonal complement |
| **Hobby-craft — watercolour/knitting kits for 55+** | Different purchase mindset (hobbyist), strong community pull | Low — non-overlapping |

**Default recommendation for Store #2: Cosy-home textiles.** Hedges Verandah Goods' winter dip and shares freight/3PL infrastructure.

## 5. Portfolio economics (5-store model)

Money Maker baseline:

- Working capital across 5 stores: **$83k** (samples, ad float, 3PL bond, software, legal, VA)
- Expected survivors to profitability: **2 of 5** (40% strike rate is realistic, not pessimistic)
- Per-store kill threshold: month 4 CAC > 1.3x contribution margin with no creative breakthrough
- Portfolio revenue at steady-state (P50): $35-55k/mo aggregate at month 12
- Portfolio revenue at P90: $110k/mo by month 18
- Capital recycled from Store #1 P50 contribution margin funds Stores #2-3 from month 4

Portfolio-level CAC cap: blended $38 across stores at steady-state.

## 6. Cross-store data leverage

Store #1 teaches Store #2:

- **Creative patterns** — which hook families (fear-of-loss, nostalgia, pride-of-home, grandkid, founder-story) converted in AU 55+ women; port winners.
- **Audience signals** — Meta lookalikes seeded from VG purchaser list (LTV-weighted) drop Store #2 CAC by 15-25% vs. cold.
- **Supplier reliability scores** — VG's vetted AE supplier pool carries forward; blocklist known bad actors.
- **Ad copy compliance edge cases** — Google Ads disapprovals we've seen (age-based targeting language, "senior" trigger, mobility claims) become Store #2's forbidden-words list on day 1.
- **Email deliverability reputation** — shared Klaviyo account builds sender rep faster than fresh.
- **Customer service SOPs** — response templates, complaint de-escalation, refund edge cases.

## 7. Operational scaling

| Milestone | Hire trigger | Role |
|---|---|---|
| Store #1 month 2 | $5k/mo revenue OR 20 orders/week | **VA (20 hrs/week, $6-9/hr PH/VN)** — CS, order QA, review chasing |
| Store #2 launch | Day 1 of sprint | VA defends founder's 20 hrs/week; founder stays on strategy + creative |
| Aggregate $20k/mo | Month 4-6 | **Creative freelancer** (videographer/editor, $800-1200/mo retainer) |
| Aggregate $50k/mo | Month 6-9 | **Performance marketing agency OR senior in-house operator.** Not before — agencies bleed margin on small accounts. |
| Aggregate $100k/mo | Month 9-12 | **Ops lead + second VA**, founder moves to portfolio GM role |

Do not hire before triggers. Premature hiring is the #1 portfolio killer.

## 8. Brand portfolio governance

- **Parent entity: Umbrella Pty Ltd (form at $100k aggregate revenue or Store #2 launch, whichever first).** Before that, sole trader ABN per brand is cheaper but exposes personal liability.
- **Each brand is a trading name under the parent**, not a separate entity (until a brand exits).
- **Founder-led story scales to ~3 brands**; beyond that the founder cannot be the face of everything. By Store #4, each brand gets its own named curator/"buyer" — real people, real bios, paid freelance ambassadors.
- **Cross-brand email spam is forbidden** — each list stays single-purpose; violates OAIC spam rules and erodes trust.
- **Supplier consolidation is allowed and encouraged** — one master supplier contract per AE partner, invoiced to parent.
- **Shared back-office** (Klaviyo, GA, Xero, legal, VA pool) runs under parent; customer-facing assets stay brand-pure.
- **Exit readiness** — each brand maintains clean P&L separability so individual brands can be sold (Flippa, Quiet Light) without untangling the portfolio.

Rule of thumb: customers see a single brand; operators see a portfolio.
