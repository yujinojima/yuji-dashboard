# Risk Register — Verandah Goods + Portfolio

Honest list. Probability and Impact are L / M / H. Owner is Yuji unless delegated.

| # | Risk | Prob | Impact | Mitigation | Trigger (act when...) | Owner |
|---|---|---|---|---|---|---|
| 1 | **Google Ads policy strike / account suspension** | M | H | Pre-flight every ad through ACCC + Google policy checklist; no age-targeted negative framing; no "senior" in body; second backup MCC account warmed in parallel | Any disapproval with "misleading" or "personalised ads" flag | Yuji |
| 2 | **Stripe / Shopify Payments dispute rate >1% (warning)** | M | H | 3-day hold policy awareness; pre-emptive refunds on stalled shipments; clear "est. 14-21 day delivery" on every PDP; chargeback response SOP in 24h | Dispute rate >0.75% (one before the warning) | Yuji + VA |
| 3 | **Stripe dispute rate >2% (suspension)** | L | CRIT | Everything in #2 + AU 3PL cutover for top 5 SKUs by week 6 to compress delivery | Dispute rate trending past 1% for 2 weeks | Yuji |
| 4 | **AliExpress supplier stockout mid-campaign** | H | M | 2 backup suppliers per top-10 SKU; 20-unit buffer stock at AU 3PL for hero SKU; pause ads on stockout within 4h | Supplier inventory <30 units OR ship time >7d | VA |
| 5 | **AU 3PL onboarding delay (3-4 weeks)** | M | M | Start 3PL conversations pre-launch (week 0); keep AE fulfilment as fallback for full launch; don't bet launch date on 3PL | 3PL quoting >3 weeks to onboard | Yuji |
| 6 | **ACCC investigation — misleading claim** | L | CRIT | Claims register pre-approved by checklist; no "Australian-made" unless true; no "clinically proven"; founder-story factually truthful; document substantiation for every comparative claim | Any customer complaint citing ACCC or "misleading" | Yuji |
| 7 | **TGA notice — inadvertent therapeutic claim** | L | CRIT | TGA trigger-word blocklist on every product page and ad; "comfort" OK, "relief" borderline, "treats/cures/heals" banned; legal spot-check monthly | Any product copy mentioning a body system, condition, or medical outcome | Yuji |
| 8 | **Negative review wave (Trustpilot / Google)** | M | M | Proactive review solicitation from day 1 (Judge.me post-purchase flow); <24h complaint response; public reply to negatives with resolution path; floor rate 4.3+ | 3+ 1-2 star reviews in 7 days | VA |
| 9 | **Founder bandwidth burnout** | H | H | Hard cap founder hours at 35/week; VA onboarded by week 6; one full rest day / week non-negotiable; fortnightly "am I OK?" journal check-in | >50 hrs/week for 2 consecutive weeks | Yuji |
| 10 | **Domain or trademark challenge** | L | M | IP Australia search pre-name-lock; class 35 + 24 + 21 filing within 60 days of launch; defensive .com.au + .com + .au | Any cease-and-desist letter | Yuji + lawyer |
| 11 | **PayPal account hold (new seller + dispute)** | M | M | Do not enable PayPal for first 90 days; Shopify Payments primary; if PayPal added, fund the reserve float ($2-3k) proactively | First PayPal dispute | Yuji |
| 12 | **Shopify theme/app conflict breaking checkout** | M | H | Staging duplicate store for app testing; zero app installs during ad spend peaks; Rewind backup daily; checkout test every Monday | Any checkout error report from customer | Yuji |
| 13 | **Q2-Q3 winter dip (gardening seasonality)** | H | M | Shift creative to indoor-garden, winter-bloom, gifting themes May-Aug; Store #2 (cosy textiles) hedges category; reduce ad spend 30% in deepest dip | May 1 calendar | Yuji |
| 14 | **AUD/USD swing — AE COGS inflation** | M | M | Reprice every 60 days; baseline model at 0.62 AUD/USD; hedge via 90-day AE bulk pre-orders when AUD >0.68 | AUD <0.60 for 14 days | Yuji |
| 15 | **Cash-flow gap — AE upfront vs Shopify 3-day hold** | H | H | $8k minimum working capital float before launch; credit card (0% 12mo intro) as overdraft buffer; expedite Shopify payout once 30-day track record clean | Cash runway <21 days of ad spend + COGS | Yuji |
| 16 | **Personal liability — sole trader gets sued** | L | CRIT | Convert to Pty Ltd at $20k aggregate revenue OR before first 3PL contract (whichever first); $2m public liability insurance from day 1; product liability add-on | Any legal threat OR $20k revenue hit | Yuji + accountant |

## Risk-watch dashboard — 8 weekly metrics

Yuji checks Monday 10am. Any red triggers the matching mitigation above.

| Metric | Green | Amber | Red |
|---|---|---|---|
| **Dispute rate (trailing 30d)** | <0.5% | 0.5-0.75% | >0.75% |
| **Ad policy disapproval count** | 0 | 1-2 | 3+ |
| **Average ship time (order → delivered)** | <14d | 14-21d | >21d |
| **Supplier stock status (hero SKU)** | >100 units | 30-100 | <30 |
| **Refund rate** | <3% | 3-5% | >5% |
| **Review rating (14d trailing avg)** | >4.5 | 4.2-4.5 | <4.2 |
| **Cash runway (weeks of spend)** | >6 wks | 3-6 wks | <3 wks |
| **Founder hours logged** | <35/wk | 35-45 | >45 |

Dashboard lives in Sheets; VA updates by 9am Monday; Yuji reviews by 11am; actions logged in `09-runbook/weekly-log.md`.
