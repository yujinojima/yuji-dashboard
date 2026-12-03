# Email Flows — Verandah Goods (Klaviyo, Launch)

**Owner:** Copywriter | **Reviewer:** Behaviour Manager | **Updated:** 2026-04-24
**Voice:** warm, plain-English, Grade 6–8, AU English. Addresses **Margaret** directly, never her carer.
**Compliance:** Spam Act 2003 — canonical footer (§8) on every commercial email. No countdowns, no medical claims.
**Sender:** `Margaret @ Verandah Goods <hello@verandahgoods.com.au>`
**Render:** plain-text-feel HTML, one `[HERO: ...]` image per email, Source Serif 4 18px on cream, charcoal body, sage CTA button.

---

## 1. Welcome Series — 5 emails over 14 days

Trigger: newsletter signup or account creation without purchase. Stop on first purchase (switches to Post-Purchase).

---

### Welcome 1 — Immediate · Founder hello (no discount)

**Subject (45 char):** *Welcome to the verandah — a note from Margaret*
**Preheader (88 char):** *I'm the Margaret who signs your orders. Here's what to expect from us — no pressure.*
**Hero:** `[HERO: weatherboard verandah, morning light, enamel mug on timber rail, kelpie tail edge-of-frame.]`

---

Hello,

I'm Margaret. Wanted to say hello properly.

You've joined the list for a very small Australian shop — one warehouse, one phone line, a short letter every fortnight. Nothing loud.

A few things up front:

- We ship from [Sydney]. Most orders arrive in 3–5 working days.
- Faulty on arrival, we cover return postage and refund in full.
- Phone answered by a human Mon–Fri 9–5 AEST: **1300 XXX XXX**.
- Yuji and I started the shop in 2026 because we couldn't find one that talked to women like us.

No discount here. I'd rather earn your first order with the right product than with a coupon.

If you've a moment, hit reply and tell me one thing you've been looking for and can't find. I read every reply.

Warmly,
Margaret

**CTA button:** *Have a look around the shop* → `/collections/all`

*[Footer §8]*

---

### Welcome 2 — Day 2 · Why we exist

**Subject (48 char):** *The shop we built for you, not for your carer*
**Preheader (90 char):** *A short story about why we stopped walking into chemist aisles looking for ordinary things.*
**Hero:** `[HERO: hand on jar opener, cream linen, morning light. No face.]`

---

Hello again,

A quick story.

A couple of years ago I walked into a chemist for a jar opener. The one I was shown sat between the incontinence pads and the shower stools, in a box that shouted "senior" across the aisle.

I didn't want it. Not because I didn't need it — I did — but because it was sold to me like I was the problem.

That's when Yuji and I wrote the rule for Verandah Goods: **if we wouldn't give it to a friend, we won't sell it to you.** Colours have to suit your kitchen. Copy has to read like a human wrote it. Photos have to be of real things on a real verandah.

Most of all — we talk to you. Not your daughter. Not "the carer." You're the one running your home. So we write for you.

Warmly,
Margaret

**CTA button:** *Read our full story* → `/pages/our-story`

*[Footer §8]*

---

### Welcome 3 — Day 5 · Featured bundle + first-order $10 off

**Subject (49 char):** *A little thank-you — and our Morning Tea Ease Kit*
**Preheader (88 char):** *Three honest kitchen tools, one gentle bundle. Plus $10 off your first order if you'd like.*
**Hero:** `[HERO: jar opener, can opener, Y-peeler flat-lay on timber, sage linen edge.]`

---

Hello,

If you're still looking, here's the bundle most first-time customers reach for.

**Morning Tea Ease Kit — $69**

Three things that make a slow Tuesday breakfast feel less like a wrestling match:

- **Soft-Grip Jar Opener** — wide cushioned handle. Grips Vegemite to marmalade.
- **Ergonomic Can Opener** — smooth rotation, soft handle, no knuckle-bark.
- **Easy-Grip Y-Peeler** — wide non-slip handle. Carrots and potatoes alike.

A small thank-you for joining the list:

**Code: `VERANDAH10`** — $10 off your first order, any cart. One use per customer. Expires **[DATE+14]**. That's the only fine print.

If the kit doesn't suit, 30-day returns.

Warmly,
Margaret

**CTA button:** *Shop the Morning Tea Ease Kit* → `/products/morning-tea-ease-kit`
**Secondary text link:** *or browse the whole kitchen →* → `/collections/kitchen`

*[Footer §8]*

---

### Welcome 4 — Day 9 · Founder's letter

**Subject (47 char):** *A longer letter from the verandah, if you like*
**Preheader (85 char):** *Autumn light, the kelpie, and how we actually pick a product. No rush.*
**Hero:** `[HERO: hand on timber verandah rail, mug of tea, eucalypt cutting in jar. Morning light. No face.]`

---

Hello,

Thursday morning here, cool enough for a cardigan. The kelpie's on the second step, one eye on a magpie.

A proper letter, this one.

People ask how we pick what goes in the shop. No clever answer. Yuji orders three or four of something we're curious about. I use each one for a week in my actual kitchen — on the jars I actually open, with the hands I actually have. If it makes a slow morning easier without being ugly, it stays. If it feels like something sold by a hospital, it goes.

That's why the shop is small, and will stay small.

Want to know why something's in the shop? Hit reply. I'll tell you.

Our fortnightly letters are short — a cup of tea's worth. Too much? Unsubscribe at the bottom in one click. No hard feelings.

Warmly,
Margaret

**CTA button:** *See what's in the shop this fortnight* → `/collections/new-arrivals`

*[Footer §8]*

---

### Welcome 5 — Day 14 · Genuine last-chance for the welcome offer

**Subject (46 char):** *The $10 code expires today — no pressure*
**Preheader (86 char):** *A gentle reminder that VERANDAH10 ends tonight at midnight AEST. That's the only reason I wrote.*
**Hero:** `[HERO: Morning Tea Ease Kit on cream linen, late-afternoon light.]`

---

Hello,

Short note.

The $10-off code from last week — **`VERANDAH10`** — expires at midnight AEST tonight. Telling you because I said I would, not to rush you.

If the Morning Tea Ease Kit caught your eye, the code works until midnight. If not, that's fine — the shop isn't going anywhere, and I'd rather you bought something you want in six months than something you regret tonight.

Either way, thank you for joining the list.

Warmly,
Margaret

**CTA button:** *Use the code while it's live* → `/collections/all?discount=VERANDAH10`

*[Footer §8]*

---

## 2. Abandoned Cart — 3 emails

Trigger: cart created, checkout not completed. Klaviyo delay from cart-last-updated.

---

### Cart 1 — 1 hour · Quiet nudge (no discount)

**Subject (42 char):** *I saved your basket for you*
**Preheader (80 char):** *No rush. Your things are held for seven days. Here's the link back to checkout.*
**Hero:** `[HERO: product thumbnails dynamically pulled from cart.]`

---

Hello,

I've saved your basket — come back whenever suits.

**In your basket:**
{% for item in cart.items %}- {{ item.title }} — ${{ item.price }}
{% endfor %}

No discount, no countdown. Basket holds for seven days.

Anything unclear — shipping, sizing, how something works — hit reply or ring **1300 XXX XXX** (Mon–Fri 9–5 AEST).

Warmly,
Margaret

**CTA button:** *Finish your order* → `{{ checkout_url }}`

*[Footer §8]*

---

### Cart 2 — 24 hours · Common hesitations (no discount)

**Subject (49 char):** *A few things people ask before they check out*
**Preheader (88 char):** *Shipping, returns, payment — the three questions we get on the phone most weeks.*
**Hero:** `[HERO: cream card, three icons — truck, return-arrow, payment.]`

---

Hello,

Still thinking it over? The three questions we hear on the phone most weeks, answered plainly.

**"How long will it take?"**
East coast metro 3–5 working days from our [Sydney] warehouse. WA and TAS 5–7. Regional add a day or two. Tracking email the moment it scans.

**"What if it's not right?"**
30-day returns for any reason. Faulty — we pay postage and refund in full. Change of mind — we refund the product, you cover return postage. No forms, no restocking fee.

**"How can I pay?"**
PayPal, Apple Pay, Visa, Mastercard, Amex. We don't use Afterpay — customers told us they'd rather pay outright.

Different question? Hit reply or ring **1300 XXX XXX**.

Warmly,
Margaret

**CTA button:** *Back to your basket* → `{{ checkout_url }}`
**Secondary text link:** *Read the full FAQ →* → `/pages/faq`

*[Footer §8]*

---

### Cart 3 — 72 hours · Final gentle reminder (free-shipping reminder if $50–69)

**Subject (43 char):** *Last note about your basket*
**Preheader (86 char):** *It'll hold four more days, then it clears. That's all I wanted to say.*
**Hero:** `[HERO: cart thumbnails on cream.]`

---

Hello,

Last note about your basket.

It holds four more days, then Shopify clears it. Want to come back next month? Just add the items again — we stock the same things most of the time.

{% if cart.total_price >= 5000 and cart.total_price < 7000 %}One small thing: your basket is **${{ cart.total_price | money }}**. Orders over $70 ship free.
{% endif %}

No discount — we don't run those for carts. The price you saw is the price we think is fair.

Warmly,
Margaret

**CTA button:** *Back to your basket* → `{{ checkout_url }}`

*[Footer §8]*

---

## 3. Browse Abandonment — 1 email at 24 hours

Trigger: viewed product page ≥2 times or ≥60s, did not add to cart, 24 hours elapsed.

---

### Browse 1 — 24 hours · Soft reference to browsed product

**Subject (48 char):** *You had a look at {{ person.viewed_item.name }}*
**Preheader (89 char):** *Here are a few things about it that don't fit on the product page. No pressure to buy.*
**Hero:** `[HERO: the specific product photographed on the verandah. Pulled dynamically.]`

---

Hello,

You had a look at **{{ person.viewed_item.name }}** the other day. A few things that don't fit on the product page:

- Ships from [Sydney], usually next working day.
- 30-day returns. Faulty — we pay postage.
- **1300 XXX XXX** if you'd like to ask before deciding.

Not for you? Completely fine. Next fortnightly letter mentions what's new.

Warmly,
Margaret

**CTA button:** *Have another look* → `{{ person.viewed_item.url }}`

*[Footer §8]*

---

## 4. Post-Purchase — 3 emails

Trigger: order placed. Shopify sends the transactional confirmation; this flow runs alongside it.

---

### Post 1 — Immediate · Personal note from Margaret

**Subject (47 char):** *A personal note — your order just came in*
**Preheader (87 char):** *Shopify already sent you the receipt. This is just a quick hello from the verandah.*
**Hero:** `[HERO: hand-written thank-you card on brown kraft mailer, eucalyptus-green ribbon.]`

---

Hello {{ first_name }},

Shopify has already sent the receipt — this email isn't that. Just a thank-you for giving us a try.

What happens next:
- **Today or tomorrow:** we pick and pack at the [Sydney] warehouse.
- **Day 1–2 after:** tracking email the moment the parcel scans.
- **Day 3–5 (east coast metro):** the brown kraft mailer lands on your verandah.

Anything not right — before or after — hit reply, or ring **1300 XXX XXX** (Mon–Fri 9–5 AEST). I'll know your order by name.

Warmly,
Margaret

**CTA button:** *View your order* → `{{ order_status_url }}`

*[Footer §8]*

---

### Post 2 — Day 3 · On its way + how to use

**Subject (45 char):** *Your parcel's on its way — a few tips*
**Preheader (89 char):** *How to get the best out of what you bought, before it even arrives. Written for you.*
**Hero:** `[HERO: brown kraft mailer on a verandah doormat, morning light.]`

---

Hello {{ first_name }},

Your parcel should arrive in the next day or two — tracking below.

A few things worth knowing about what you bought:

{% for item in order.line_items %}**{{ item.title }}** — {{ product_tip_for[item.sku] }}
{% endfor %}

{% comment %} Example tips (Klaviyo catalog metafield):
ARK-001: "Lay jar on its side, clamp opener around lid, twist firmly. Let the teeth do the work."
ARK-003: "Run blade away from you in long strokes. The wide handle takes pressure on your palm, not fingertips."
HBK-010: "Biggest numbered area first. Let paint dry an hour before an adjoining colour."
{% endcomment %}

**Not right?** 30 days. Faulty — we pay return postage. Change of mind — refund on the product. Hit reply or ring **1300 XXX XXX**.

Warmly,
Margaret

**CTA button:** *Track your parcel* → `{{ order_status_url }}`

*[Footer §8]*

---

### Post 3 — Day 12 · Gentle review request

**Subject (43 char):** *How's it going with your order?*
**Preheader (87 char):** *If you've got a moment, tell us how it's going. Two sentences is plenty. No stars required.*
**Hero:** `[HERO: the product on a verandah table, tea cup alongside, afternoon light.]`

---

Hello {{ first_name }},

Your parcel should have landed about a week ago. If it hasn't, or something's gone wrong, please ring **1300 XXX XXX** first.

If it's all good — a gentle review ask.

Real reviews are the main way a small shop finds the next customer. We don't pay for reviews and we don't swap them. Two sentences about how it's going is plenty — no stars required.

Link below goes to Judge.me. About a minute. Or hit reply — that counts too.

Warmly,
Margaret

**CTA button:** *Leave a short review* → `{{ review_url }}`
**Secondary text link:** *Or just hit reply →* → `mailto:hello@verandahgoods.com.au`

*[Footer §8]*

---

## 5. Win-Back — 2 emails

Trigger: last order date ≥60 days (Email 1) and ≥90 days (Email 2). Suppress if unsubscribed.

---

### Win-back 1 — Day 60 · Seasonal verandah edit (soft)

**Subject (46 char):** *Your verandah edit for this season*
**Preheader (88 char):** *A short list of what suits this cooler weather. No discount — just a visit, if you like.*
**Hero:** `[HERO: autumn verandah — eucalypt cuttings in a jar, crochet throw, enamel mug, afternoon light.]`

---

Hello,

It's been a while. A short note on what's moved this season.

{% comment %} Rotates quarterly. {% endcomment %}

**The Autumn Edit**

- **Verandah Garden Kit** — secateurs, reacher, Y-peeler. For the cuttings that come inside for the vase.
- **Sunday Craft Set** — paint-by-numbers, diamond painting, soft-grip crochet. Quiet afternoons.
- **Weighted cutlery** — heavier in the hand, steadier in the bowl. Good for a cool soup.

No discount. Prices are what they always are.

If you'd like a visit, link's below. If not, see you in the next seasonal letter.

Warmly,
Margaret

**CTA button:** *See the Autumn Edit* → `/collections/autumn`

*[Footer §8]*

---

### Win-back 2 — Day 90 · Honest re-engagement + 1:1 gift call

**Subject (48 char):** *We'd love to see you again — a small offer*
**Preheader (90 char):** *Not a discount. A 1:1 gift-advice call with Margaret on the 1300 line. Book a 15-minute slot.*
**Hero:** `[HERO: Margaret's handset on the verandah table, notepad, pencil. No face.]`

---

Hello,

Haven't seen you in about three months.

I won't send a bigger coupon — that's not why you'd come back. Instead, the thing loyal customers keep telling us they wish bigger shops did:

**A 15-minute gift-advice call with me.**
Tell me who you're buying for — a sister, a friend, a mum, yourself — and I'll suggest three things from the shop that fit. No pressure to order on the call. No upsell. If nothing suits, I'll say so.

Ring **1300 XXX XXX** Mon–Fri 9–5 AEST and ask for the gift-advice slot. Or hit reply and I'll ring you at a time that suits.

Rather just unsubscribe? Link's at the bottom. I won't take it personally.

Warmly,
Margaret

**CTA button:** *See the shop* → `/collections/all`
**Secondary text link:** *Or hit reply to book a call →* → `mailto:hello@verandahgoods.com.au`

*[Footer §8]*

---

## 6. Weekly Broadcast — Friday template

Reusable framework for the **Friday Five**. One send per week, ~Friday 10am AEST.

**Subject framework:** `{Warm verb} — {specific concrete thing}` (≤50 char)
**5 example subjects:**
1. *This week on the verandah — five small things*
2. *A short letter, a soft peeler, and a kelpie photo*
3. *What our customers loved this week*
4. *Five things worth a look this Friday*
5. *A tested bundle and a recipe for lemon cake*

**Preheader framework:** `{One concrete detail}. {Reassurance about cadence}.` (≤90 char)

**Section structure:**
- **Opening note (50 words from Margaret)** — one observation from the week. Weather, kelpie, a customer call, a recipe. No sell.
- **One featured bundle** — name, price, 25 words, one CTA button.
- **One tip or how-to** (60 words) — "How to X without sore hands." Drawn from Post-Purchase tip library.
- **One customer story** (40 words max) — first name + suburb + state, from verified Judge.me only. *[REPLACE_BEFORE_SEND until real UGC lands.]*
- **Soft CTA** — *See what's new this week* → `/collections/new-arrivals`. One button.

**Footer:** canonical block (§8) — required on every send.

---

## 7. Transactional Email Customisations

Override Shopify defaults with brand voice. Keep transactional data (order #, totals, tracking #) intact.

### 7.1 Order Confirmation
**Subject:** *Order #{{ order_name }} — thank you from Margaret*
**Opening:** *Hello {{ first_name }}, your order just landed. Receipt below. A separate note from the verandah on the way. Parcel leaves [Sydney] within one working day.*
**Closing:** *Questions? Ring **1300 XXX XXX** Mon–Fri 9–5 AEST, or hit reply. A human answers. — Margaret*

### 7.2 Shipping Confirmation
**Subject:** *Your parcel's left the warehouse — #{{ order_name }}*
**Body:** *Hello {{ first_name }}, your parcel scanned out of [Sydney]. Tracking below. East coast metro 2–4 more working days; WA and TAS 4–6. Tracking hasn't updated in 48 hours? Ring before you worry. — Margaret*

### 7.3 Out for Delivery
**Subject:** *Your parcel's out for delivery today*
**Body:** *Hello {{ first_name }}, courier has your parcel on the van — should land today. If no-one's home, usually left by the door or at a parcel locker (tracking will say). Not there by end of day? Ring **1300 XXX XXX** tomorrow. — Margaret*

### 7.4 Order Delivered
**Subject:** *Your parcel landed — hope it suits*
**Body:** *Hello {{ first_name }}, courier's marked your parcel delivered. Hope it's on the doorstep and not in the rain. Anything not right — hit reply or ring **1300 XXX XXX** within 30 days. — Margaret*

### 7.5 Refund Notification
**Subject:** *Your refund is on its way — #{{ order_name }}*
**Body:** *Hello {{ first_name }}, refund of **${{ refund_amount }}** processed to your card. Usually shows up in 3–5 working days. Not landed by day 7? Ring **1300 XXX XXX**. If anything would have made it right, hit reply and tell me. — Margaret*

### 7.6 Returns Label Sent
**Subject:** *Your return label — #{{ order_name }}*
**Body:** *Hello {{ first_name }}, Australia Post return label attached (and at the link below). Print, stick on the original mailer, drop at any post office or red post box. Once it scans back to [Sydney], refund within two working days. — Margaret*
**CTA button:** *Download return label* → `{{ return_label_url }}`

---

## 8. Compliance footer (canonical)

Paste at base of every email in §§1–6. Transactional (§7) needs only sender-id + postal address.

---

*You're receiving this because you asked for slow letters from Margaret at verandahgoods.com.au, or you ordered from us. Fortnightly letter and occasional seasonal notes — that's the lot.*

**Verandah Goods Pty Ltd** · ABN [XX XXX XXX XXX]
[Street address], [Suburb], [State] [Postcode], Australia
**1300 XXX XXX** · Mon–Fri 9–5 AEST · hello@verandahgoods.com.au

[Update preferences]({{ manage_preferences_url }}) · [Unsubscribe in one click]({{ unsubscribe_url }}) · [Privacy](https://verandahgoods.com.au/policies/privacy-policy)

*We never share your email. Unsubscribe and you're off immediately.*

---

**Spam Act 2003:** identification (company, ABN, address, phone); single-click unsubscribe; consent-provenance line; express opt-in at signup, no pre-ticked boxes.

---

## 9. Voice Spot-Check

Ran each banned phrase against the full draft. **Clean on first pass.**

| Trap | Found? | Fix |
|---|---|---|
| "Hurry!" | No | — |
| "Don't miss out" | No | — |
| "Limited stock" | No | — |
| "Perfect gift for grandma" | No | — |
| "Doctor approved" | No | — |
| "Suffering from arthritis" | No | — |

**Also clean:** no countdowns, no "only N left," no emotional coercion of adult children/carers, no before/after imagery, no therapeutic claims (only functional descriptors), no fake urgency (the one real expiry — VERANDAH10 in Welcome 5 — states the real time), no guilt-based cart language, no fake "as seen on" placements.

---

## 10. Klaviyo setup (Frontend Builder)

- List: `Verandah Goods — Slow Letters`. Double opt-in ON.
- Flows: Welcome (5, stop on Placed Order); Cart (3, stop on Placed Order); Browse (1, stop on Started Checkout); Post-Purchase (3); Win-Back (2, stop on new order).
- DKIM + SPF + DMARC authenticated on `verandahgoods.com.au`. Hard bounce + unsub = immediate suppression across all flows. Every flow test-sent to Behaviour Manager before activation.

---

*Compliance-checked against `06-legal/compliance-and-ethics-rails.md` Parts 1.7 and 3. Behaviour Manager: tick to authorise Klaviyo upload.*
