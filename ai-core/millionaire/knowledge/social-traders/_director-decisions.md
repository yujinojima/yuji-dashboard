# Social-Trader Pipeline — Director Decisions

**DO NOT NEGOTIATE:** No trader enters the registry, and no trade enters the candidate slate, unless the underlying call is **timestamped before outcome is known and independently verifiable**. Followers, vibes, screenshots of P&L, and Telegram broadcasts after the fact are inadmissible. This rule outranks every other decision below.

**North-Star Metric:** Number of *executed* copy trades per quarter where Yuji's realised return ≥ source trader's realised return on the same setup, net of fees and slippage. Target: **3 in Q1, 8 in Q2.** (Followers, registry size, content output — all vanity until this number moves.)

---

## Decision 1 — Sequencing

**Decision:** Run the social-trader pipeline FIRST. Pause the 30-prim expansion until Phase 4 (candidate trade) ships.

**Defence:** The 30-prim expansion is inventory addition to a library where Tron has already flagged closure-not-inventory as the gap. Social-trader pipeline is a fundamentally new signal source whose Phase 1 deep-dives directly inform whether the new prim class is even worth building — running in parallel risks designing prims for traders who fail vetting. One concrete copy-trade in the next 30 days beats six speculative prims.

## Decision 2 — Manual-copy vs Execution-Pipeline Target

**Decision:** Phase 3 designs the **manual workflow as the primary spec**, with a one-page "automation seam" appendix naming the 3 hooks where automation will later attach (signal ingest, position sizing, exit trigger). No automation code in Phase 3.

**Defence:** Premature automation of a signal source you haven't validated is the most expensive failure mode in copy-trading. Yuji executing manually for the first 5-10 trades is the cheapest way to surface translation errors (size, timing, instrument substitution). The seam appendix prevents lock-in without paying the cost.

## Decision 3 — Vertical Priority for First Candidate Trade

**Decision:** **Crypto** (Hyperliquid).

**Defence:** Crypto prims are the starved vertical (6 prims even after the 1.75× polymarket weighting fix), the social-trader pool on X/Telegram skews crypto-native with on-chain verifiability (wallet calls timestamped on-chain, satisfying the do-not-negotiate rule), and Hyperliquid gives Yuji 24/7 fills without broker friction. FX/CFD via AU broker is the second pick only if crypto vetting yields zero candidates.

## Decision 4 — Quality Bar

**Decision:** **Strict.** Reject any trader without (a) ≥20 timestamped pre-outcome calls, (b) verifiable performance through 2022 drawdown OR through one full crypto bear quarter, (c) non-course-seller status per Decision 5. No exceptions for popularity.

**Defence:** Yuji is BCBA-in-progress and ex-Deloitte — a registry padded with unverifiable "known names" is professionally embarrassing and operationally useless. A small registry of 3 vetted traders beats a list of 30 with mixed quality, because the candidate-trade output is downstream of registry trust. If strict filter yields zero, that *is* the finding — surface it, don't dilute.

## Decision 5 — Scope of "Selling Courses" Disqualifier

**Decision:** Disqualify if **any** of: paid signal channel, paid mentorship (1:1 or group), recurring course/cohort sales, gated Discord/Telegram with monetary entry. **Allow:** one-time book/PDF, sponsored brand deals **disclosed and not signal-based** (e.g., broker affiliate is fine; "use code X for my premium signals" is not), free public newsletter, ad-supported YouTube.

**Defence:** The disqualifier exists because course-sellers' incentive flips from being-right to looking-right; that incentive corruption is the failure mode we're filtering for, not commerce in general. A book is a one-shot artifact judgable on merit; a paid signal channel is an ongoing conflict where the trader profits whether or not subscribers do.

---

## Three Kill-Criteria for the Entire Pipeline

1. **Vetting yield collapse:** If Phase 1 + Phase 2 combined produce **fewer than 3 traders** clearing the strict bar, kill the pipeline — there is no registry to build.
2. **Translation failure:** If after 5 manual copy-trades, Yuji's realised return is <50% of the source trader's on the same setup (slippage/sizing/timing erosion), kill — the signal does not survive the user.
3. **Time-to-revenue breach:** If 90 days from Phase 0 kickoff have passed with zero executed copy-trade meeting the North-Star metric, kill — this was a 30-90d bet and it failed.

---

## 100-word Summary

- **Sequencing:** Social-trader pipeline FIRST; pause the 30-prim expansion until candidate trade ships.
- **Manual vs automation:** Phase 3 spec is manual-primary with a one-page automation-seam appendix; no automation code yet.
- **First-trade vertical:** Crypto on Hyperliquid — starved prim vertical, on-chain verifiability, 24/7 execution.
- **Quality bar:** Strict. ≥20 timestamped pre-outcome calls + 2022 (or crypto-bear) drawdown survival + non-course-seller. Zero exceptions.
- **Course-seller line:** Paid signals, paid mentorship, recurring courses, gated paid channels = OUT. One-time books, disclosed non-signal sponsorships, free newsletters, ad-supported YouTube = IN.
- **Do not negotiate:** Calls must be timestamped before outcome and independently verifiable. Everything else is downstream.
