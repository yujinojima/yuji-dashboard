# Senior-Friendly UX Standards — AU Women 55-78

**Purpose.** The UX bible for the store builder. Every decision defaults to: readable, trustworthy, calm, slow-to-alarm. This is a cohort with 6/10 digital comfort, shopping on iPad mid-morning, discovering via Facebook, and paying with PayPal. They abandon at the first whiff of scam.

**Primary sources.** WCAG 2.2 AA (W3C), Nielsen Norman Group "Usability for Seniors" (NN/g, 2023 update), Apple HIG, Material Design 3, Shopify core-web-vitals guidance, and the cohort-specific behavioural profile in `02-research/au-senior-women-market-intel.md`.

---

## 1. Accessibility baseline (WCAG 2.2 AA + senior overlay)

- **Font size.** Body text **18px minimum** (absolute floor 16px per WCAG SC 1.4.4, but NN/g recommends 1.2× for 55+). Aim 18-20px body, 24-32px headings. Never rely on "click to zoom" — set the default high.
- **Contrast.** WCAG 2.2 AA requires 4.5:1 body / 3:1 large text. For this cohort target **7:1 (AAA)**. No grey-on-grey. Primary text `#1A1A1A` on `#FFFFFF`.
- **Tap targets.** WCAG 2.2 SC 2.5.8 requires 24×24 CSS px minimum. iOS HIG: 44×44pt. Material: 48×48dp. **Standard here: 48×48px on iPad, 56px on primary CTAs.** Minimum 8px gap between targets.
- **Line-height** 1.5-1.6× font size. **Line-length** 55-75 characters (`max-width: 65ch`). **Letter-spacing** default; never tracked-out uppercase in body.
- **Motion.** Honour `prefers-reduced-motion: reduce`. No parallax, no auto-rotating carousels, no "scroll-jacking." Animations ≤ 200ms, ease-out.
- **Screen-reader.** Every icon button has `aria-label`. Every image has meaningful `alt` (decorative → `alt=""`). Focus ring visible (2px solid `#0057B7`, never removed). Skip-to-content link. Form fields have real `<label>`, not placeholders.
- **Touch accuracy.** Allow 500ms hover/press tolerance. No double-tap-to-zoom traps. No swipe-only interactions.

## 2. Information architecture

- **Nav items: 3-5 max.** Recommended: `Shop`, `About`, `Reviews`, `Help`, `Cart`. No mega-menus. No hamburger on desktop/iPad — show the nav.
- **Menu structure: by concern, not by category.** 55+ women search "knee pain pillow" not "orthopaedic accessories." Use plain words: *Better Sleep*, *Easier Gardening*, *Hands & Grip*, *Feet & Legs*.
- **Breadcrumbs: yes** on PDPs and collection pages. `Home › Shop › Better Sleep › Product`. Helps orientation and reduces back-button anxiety.
- **Search.** Visible, not hidden in an icon. Placeholder: "Search — e.g. knee pillow." Returns fuzzy matches and corrects typos.
- **Footer** repeats the nav, plus Contact, Shipping, Returns, Privacy, Terms. All reachable in one click.

## 3. Homepage — above-the-fold formula

- **Hero image.** Real Australian woman 55-70 using the product, natural light, looks like your aunt. **Never stock 30-year-olds.** Local context cues (kitchen, garden, veranda).
- **H1.** Benefit-led, 6-10 words, Grade 6 reading age. Example: "Gentle support for knees that ache at night." Not "Revolutionary orthopaedic innovation."
- **Sub-line.** One sentence: who it's for, what it does.
- **Single primary CTA.** "Shop Sleep Comfort" — one button, 56px tall, 18px+ text, high contrast. No competing secondary CTAs above fold.
- **Trust band** (immediately below hero, always visible): `Ships from Melbourne warehouse` · `30-day easy returns` · `PayPal + Afterpay + card` · `Phone: 1300-XXX-XXX`. Four icons, labelled text, no mystery pictograms.
- **Social proof placement.** Star rating + review count under the H1 ("4.8 from 2,314 Australian reviews"). Full review block further down with names, suburbs, dates. Avoid celebrity or influencer framing — this cohort distrusts it.

## 4. Product detail page (PDP)

- **Images: 6-8.** Ratio ~60% lifestyle (real woman using it) / 40% clean white-background. Include one **scale reference against a hand or common object** (teacup, paperback) so size is unambiguous.
- **Above fold:** product name, price in AUD (`$49.95 AUD`), 3-5 benefit bullets in plain English, star rating, single "Add to Cart" button, AU shipping promise ("Ships today from Melbourne. Usually arrives in 3-5 days.").
- **Below fold:** long description, how-to-use, care instructions, FAQ, full reviews, shipping/returns detail, "Questions? Call 1300-XXX-XXX 9am-5pm AEST."
- **Sticky add-to-cart on mobile/iPad** — bottom bar, 56px, always reachable. Desktop: right-rail sticky.
- **Variants** as large labelled buttons, not dropdowns. Out-of-stock dimmed with plain-English note.
- **Returns/refund** stated above the fold: "Not right? Send it back within 30 days — we pay return shipping."

## 5. Cart + Checkout

- **Steps: 3 max.** Cart → Details+Shipping+Payment (single page) → Confirmation. Shopify's accelerated checkout is fine if simplified.
- **Guest checkout on by default.** Forcing account creation is the #1 abandonment driver in this cohort.
- **Payment buttons.** Large (56px), in order: **PayPal** (first and biggest — this is the cohort's trust anchor), Apple Pay, Card, Afterpay. Each clearly labelled with brand mark.
- **Form fields** 56px tall, 18px text, one field per row on mobile. Autocomplete attributes on (`autocomplete="email"`, `postal-code`, etc.). Clear labels above the field — never float-labels only.
- **Error messages** plain English next to the field: "We need your suburb so we can ship to you." No red-only signalling (fails colour-blind AA). Icon + text.
- **Email pre-populated** from cart/login. Confirmation email sent within 60 seconds with order number, photo, expected arrival window, and support phone.
- **Shipping cost shown in the cart**, not revealed at step 3. Hidden shipping is experienced as deception.

## 6. Trust architecture (ranked by impact for this cohort)

1. **PayPal prominent** at checkout AND on PDP ("PayPal accepted" badge).
2. **AU phone number**, clickable (`tel:`), visible in header and footer. 1300 or local landline, not mobile.
3. **Physical AU address** (street address, suburb, state, postcode) in footer. Not a PO box. Not overseas.
4. **"Ships from [Melbourne] warehouse"** badge with real location named.
5. **Founder photo + 150-word story** on About page. Face + first name + why-we-started. Parasocial trust is the moat.
6. **Real reviews.** Full first name + last initial, suburb, date, verified-buyer tag. "Margaret K., Ballarat VIC, 12 March 2026" — never "John D. Mar 2024."
7. **Refund policy in plain English** on PDP above fold, full policy one click away.
8. **HTTPS padlock** emphasised — do not break it with mixed content. Many seniors still look.
9. **No popups for the first 10 seconds.** Any earlier reads as scam. Email capture via inline form in footer + a single post-scroll modal after 60s on site, dismissible with a real "×" button ≥ 24×24px.

## 7. Anti-patterns — do not ship

- Countdown timers, "only 2 left" fake scarcity, "47 people viewing now" widgets.
- Exit-intent popups, mid-scroll chatbot attacks, full-screen interstitials.
- Autoplay video with sound. Autoplay at all, ideally.
- Dark-pattern unsubscribe ("are you sure?" × 3), guilt-trip opt-outs ("No thanks, I hate saving money").
- Cookie banners that hide "Reject all" or pre-tick consent — breaches AU Privacy Act expectations and GDPR if selling to EU.
- Hidden shipping costs until checkout step 3.
- Auto-subscribing to email at checkout without a checkbox.
- Fake "as seen on" logos. This cohort will google it.
- "Silver surfer" / "for grandmas" / "perfect for the elderly" copy — condescension kills conversion.

## 8. Form factor — iPad first, then mobile, then desktop

Expected split for this cohort: **iPad 45-55%, mobile 25-30%, desktop 20-25%** (NN/g senior device research + AU Facebook-iPad behavioural pattern).

- **iPad.** Primary target. Design at 1024×768 and 834×1194. Portrait orientation dominant. Buttons 56px. Sticky cart bar. No hover-dependent UI.
- **Mobile (iPhone).** Single column. Thumb-zone CTAs. Nav collapses but visible trust band stays. Click-to-call phone in sticky header.
- **Desktop.** Centre content at 1200px max. Two-column PDP (images left, buy box right). Larger type than typical (18px body), more whitespace.

## 9. Copy voice

- **Reading age Grade 6-8**, Flesch Reading Ease 60-70. Run every page through Hemingway App.
- **Sentence length** ≤ 20 words average; max 28.
- **Use "you,"** not "our customers" or "users."
- **Plain words:** *easy*, *gentle*, *warm*, *helps*, *made to last*. Avoid *synergy*, *revolutionary*, *cutting-edge*, *game-changing*.
- **No condescension.** Write as if to a competent 65-year-old friend, because that's who's reading. Never "silver surfer," "for grandmas," "even seniors can use it."
- **Australian English.** `colour`, `organise`, `centre`. AUD prices. AEST/AEDT times. Suburbs not "cities."
- **Honesty over hype.** "Works for most people with mild knee pain" beats "Ends knee pain forever."

## 10. Shopify-specific recommendations

- **Theme: Dawn** (Shopify's reference theme — fastest, cleanest, most accessible) or **Sense** for a softer look. Avoid heavy paid themes (Impulse, Prestige) — bloat and accessibility debt. **Ride is fine.** Do not use themes that require app-based sections.
- **Apps that help:**
  - **Judge.me** — reviews with photo, name, location, verified-buyer.
  - **Klaviyo** — email with good accessibility templates.
  - **Shopify Inbox** — support, but only visible after 20s idle, never auto-opened.
  - **Rebuy** — only if configured without aggressive upsell popups.
- **Apps to avoid:** countdown/scarcity apps (Hurrify, Ultimate Sales Boost), intrusive popup apps (Privy default config), chat apps that auto-open (Tidio default).
- **Page builders:** PageFly or Shogun with extreme care — they inject CSS/JS that hurts LCP. Prefer native theme sections.
- **Checkout:** use Shop Pay + PayPal Express + Apple Pay. Do not turn on Shop's aggressive marketing opt-ins.

## 11. Speed targets

- **LCP < 2.5s** on 4G (WCAG-adjacent Core Web Vitals "Good").
- **CLS < 0.1**, **INP < 200ms**.
- **Page weight < 2MB** total; hero image < 200KB WebP/AVIF.
- **≤ 3 third-party scripts** total (analytics, reviews, pixel). Every extra script audited against revenue impact.
- Preload hero image, lazy-load below-fold images, self-host fonts with `font-display: swap`, `system-ui` fallback.
- Test on throttled "Slow 4G" in Chrome DevTools and on a real iPad (older models are slower than phones).

---

## Summary — 8 rules the store builder must follow

1. **18px+ body, 7:1 contrast, 48-56px tap targets.** No exceptions. This is the readability floor for WCAG AA + senior overlay.
2. **iPad is the primary target, not mobile.** Design portrait-first at 834×1194 with sticky 56px CTAs and real nav (no hamburger).
3. **PayPal + AU phone + Melbourne address + founder face = the trust stack.** All four visible within 5 seconds of landing. Missing any one drops conversion hard.
4. **Menu by concern, not category.** 3-5 nav items in plain English ("Better Sleep," "Easier Gardening"), breadcrumbs on every PDP, visible search bar.
5. **Above-the-fold PDP formula:** 6-8 images (hand-scale reference included), benefit bullets, AUD price, AU shipping promise, single 56px add-to-cart, sticky on scroll.
6. **3-step guest checkout with PayPal first.** Shipping cost shown in cart. Form fields 56px with proper labels. Plain-English error messages.
7. **Zero dark patterns.** No countdowns, fake scarcity, exit-intent popups, autoplay sound, or popups in the first 10 seconds. They read as scam to this cohort and kill trust permanently.
8. **Grade 6-8 copy in Australian English, no condescension.** "You" not "our customers." Never "silver surfer" or "for grandmas." LCP < 2.5s, page < 2MB, ≤3 third-party scripts.
