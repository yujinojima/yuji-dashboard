# Trader Dossier — @oksanonq

**Compiled:** 2026-04-23
**Researcher:** Trader Vetting Researcher (Claude)
**Verdict (TL;DR):** **REJECT** — fails Director's `<20 verifiable timestamped pre-outcome calls` gate by total absence of evidence. Cannot even progress to the course-seller gate because there is nothing to evaluate.

---

## 1. Identity

- **Display name (Instagram full_name):** **Anthony Oksen**
- **Real name:** Presumed identical to display name. No corroborating LinkedIn, news, or third-party citation found.
- **Country / age / years trading:** **Unknown.** No bio extractable, no public interviews, no podcast guest appearances.
- **Handle origin:** "Oksen" + "NQ" — initial hypothesis that this was a female Slavic trader (Oksana → NQ) was **wrong**. The name on the profile is masculine ("Anthony"), and the handle reads as the surname "Oksen" concatenated with the futures contract code "NQ" (Nasdaq-100 E-mini).
- **Public social handles found:**
  - Instagram: `https://www.instagram.com/oksanonq/` — exists (full_name resolves), but content non-extractable through public scrape.
  - YouTube `@oksanonq`: **not found** (page resolves to YouTube footer; channel either does not exist or returns no extractable content).
  - X / Twitter `@oksanonq`: **not accessible** (HTTP 402 — auth-walled, but no public mirror finds it either).
  - TradingView `/u/oksanonq/`: **404 — does not exist.**
  - TikTok `@oksanonq`: page returns infinite-loading shell; no third-party indexer (Picuki, Imginn, Dumpor) returns content (403 across the board).
  - LinkedIn `/in/anthony-oksen/`: returns LinkedIn anti-bot 999, no public profile cached by Bing/Google.
- **Linked verified-stats accounts:** **None located.** No Topstep, Apex, MyFundedFutures, TradeDay, Earn2Trade, or TradingView verified-trader badge associated with the handle. No Tradovate-via-prop screenshot leaderboard hit.

---

## 2. What he trades

- **Implied asset class:** NQ / MNQ futures (Nasdaq-100 E-mini), inferred entirely from the suffix "nq" in the handle. **Zero corroboration from posted content** (no public posts indexable).
- **Instruments / timeframe / position-sizing style:** **Unknown.** Cannot evaluate martingale exposure or risk-per-trade discipline.
- **Martingale check:** Indeterminate. Default posture under the strict-quality gate: when sizing style cannot be confirmed, assume worst-case and require positive evidence — not present here.

---

## 3. Course-seller scan (HARD GATE)

- **Paid signals?** Unknown — cannot read bio link.
- **Paid mentorship?** Unknown.
- **Recurring course?** Unknown.
- **Gated paid Telegram / Discord?** Unknown.
- **Affiliate links to prop firms?** Unknown.
- **One-time book / free newsletter / ad-supported YT?** Unknown.

**Verdict:** **N/A — cannot evaluate.** Under the Director's "do not negotiate" rule (#6: "Calls must be timestamped before outcome and independently verifiable"), an account that yields zero verifiable surface area cannot satisfy the gate by definition. This is operationally equivalent to FAIL: no path exists to confirm non-course-seller status, so no path exists to grant PASS.

---

## 4. Track record (the meat) — THE DECISIVE GATE

- **≥20 timestamped pre-outcome calls visible?** **No — zero located.** (<20 = REJECT per locked Director rule #4.)
- **Last 30 visible calls:** Not extractable. No archive.org snapshots accessible (web.archive.org blocked from this harness; no third-party IG mirror accepts our request).
- **2022 NQ bear market drawdown survival check:** **Cannot perform.** Account-age unknown; no time-series data.
- **Cumulative hit-rate / R-multiple:** **Cannot compute.**
- **Verified stats:** **None.** No TradingView verified-trader profile, no Topstep funded-trader leaderboard hit, no Apex public payout post, no public Tradovate JSON.

**This single section is the gate that decides the dossier.** The Director's locked rule is unambiguous: ≥20 timestamped pre-outcome calls + 2022 drawdown survival + non-course-seller, **zero exceptions**. Zero of these can be evidenced for @oksanonq.

---

## 5. Reputation signals

- **IG account age:** Unknown (cannot read profile metadata).
- **Follower count:** Unknown. (Critically: the handle returns *something* — a `full_name` populates — so the account exists and is not banned, but its scale is opaque to public scraping.)
- **Engagement ratio:** Unknown.
- **Mentioned by reputable futures outlets** (futures.io, Optimus Futures, Elite Trader, Topstep blog, Trade2Win, Reddit r/FuturesTrading, r/Daytrading): **Zero mentions found** across Bing, DuckDuckGo, Google (via fetch), and direct quoted-string searches.
- **Cross-platform presence:** **None confirmed.** This is unusual and itself a signal — serious public traders typically have at least one of YouTube, X, or TradingView lit up to drive funnel.
- **Red flags:**
  - **Total third-party silence** is the loudest red flag. A trader with 1k+ followers usually leaves trace evidence (a Reddit "anyone follow X?" thread, a screenshot reposted, a podcast appearance, a prop-firm leaderboard, a TradingView idea cross-post). Oksanonq has *none*.
  - **No verifiable surface area** is structurally consistent with: (a) a small private/locked account, (b) a recently-deleted or recently-rebranded account, (c) a paid-signals account that deliberately keeps its claims un-archivable, or (d) a personal trading log with no public ambition. None of (a)-(d) supports COPY status.
  - The handle pattern "[name][instrument]" is common among aspiring-influencer trader handles, suggesting (d) is unlikely; (a)-(c) are all reasons to walk.

---

## 6. Capital-proportional feasibility @ AUD $2,000

Even if track record materialised tomorrow, the structural mismatch is severe:

- **NQ E-mini:** $20/point, ~$2,200-$2,800 day-margin at most brokers. **One-tick = $5.** A typical 20-point intraday stop = **$400 risk** = **20% of the entire $2k bankroll** on a single trade. Money Maker's 0.5% per-trade rule allows **$10 risk**. Mathematically impossible.
- **MNQ Micro:** $2/point. A 20-point stop = $40 risk = **2% of bankroll** = **4× the Money Maker per-trade ceiling on the first 5 trades** (0.5% = $10) and 2× the post-5 ceiling (1.0% = $20). Still violating.
- **Practical floor for one MNQ contract at 0.5% risk:** stop must be ≤ 5 points = $10. NQ intraday rarely respects 5-point stops — that's noise width. **Strategy-instrument-bankroll triangle is broken.**
- **AU access:** NQ/MNQ is reachable for an Australian retail trader via Interactive Brokers AU, AMP Global, or — preferably — through a US-based prop firm evaluation (Topstep, Apex, MyFundedFutures) that bypasses personal-capital constraints. But **prop-firm routing means we'd be copying his calls into a $50k funded account, not our $2k bankroll** — which violates Money Maker's `$2,000 first-trade ceiling` rule and the `Sharpe-weighted, hard 50% single-trader cap` allocation rule (single-trader prop deployment = 100% concentration).
- **Latency budget:** NQ is the most latency-sensitive scalp vehicle in retail. Copying social posts (with translation lag of seconds-to-minutes from IG post → Yuji read → Yuji execute) will eat 2-5 ticks ($10-$25) on every entry. On a 5-point stop, that's **20%-50% of the risk budget burned to translation alone before the trade has a chance**. Dealbreaker.

**Verdict on feasibility:** Even if Section 4 produced a clean track record, the instrument-bankroll-latency triangle disqualifies this trader for our $2k first-trade configuration. Director's first-trade vertical is **Hyperliquid crypto** (rule #3) anyway — NQ futures is wrong-vertical.

---

## 7. Scoring (1-5 each; 1 = worst, 5 = best)

| Axis | Score | Why |
|---|---|---|
| Transparency | **1** | Zero extractable bio, zero linked stats, zero cross-platform corroboration. |
| Verifiability | **1** | No timestamped calls, no verified-trader profile, no prop-firm leaderboard, no archive.org snapshot accessible. |
| Track-record length (years) | **1** | Unknown. Default = unproven. |
| Course-seller risk (lower=cleaner; 5 = cleanest) | **1** | Cannot evaluate; default to worst-case under strict-quality posture. (If bio later reveals "DM for signals" or a Whop link, this would be confirmed FAIL.) |
| Capital-proportional feasibility @ $2k | **1** | NQ math is structurally hostile to a $2k AUD bankroll with 0.5% risk; even MNQ violates per-trade risk ceiling. |
| Drawdown survival (2022) | **1** | Account age unknown. Cannot evidence survival. |
| AU instrument accessibility | **3** | NQ/MNQ is reachable via IBKR AU + prop-firm routing, but routing route violates first-trade $2k ceiling. Vertical-mismatched anyway (Hyperliquid is the locked first vertical). |
| **Total** | **9 / 35** | Floor score across the board with the single non-zero pulled up by AU accessibility — which itself is moot. |

---

## 8. Final verdict

**REJECT.**

**Gate that decided it:** Director's locked rule #4 — "≥20 timestamped pre-outcome calls + 2022 (or crypto-bear) drawdown survival + non-course-seller. Zero exceptions." Zero timestamped calls are visible. Zero archived calls are accessible. Zero cross-platform mirrors confirm the trader's claims. The account exists (full_name resolves to "Anthony Oksen") but produces no evaluable signal surface.

**Secondary disqualifiers** (any one would also block):
- Vertical mismatch — Director's locked first-trade vertical is **Hyperliquid crypto** (rule #3); NQ futures is structurally wrong vertical for the first ship.
- Capital-proportional infeasibility — NQ contract risk floor exceeds the $2k bankroll's per-trade risk ceiling at every realistic stop width.
- Course-seller status indeterminate — under strict-quality posture, "indeterminate" defaults to FAIL because the rule requires positive evidence of non-course-seller status, not absence of evidence of course-seller status.

**Operator note:** This is the cleanest possible REJECT — no judgement call required, no edge-case to debate. Move on.

---

## 9. If COPY: candidate first-trade signal

**N/A — REJECTED.** No first-trade candidate. Even hypothetically, NQ futures would be vertical-mismatched against the Director's locked Hyperliquid-crypto first-trade (rule #3), so the best possible outcome for this trader would be "WATCH for future use after first crypto trade ships" — but he doesn't clear the verifiability gate to qualify for WATCH either.

---

## 10. Sources

All URLs accessed during vetting. Asterisk = blocked or returned no useful content.

- `https://www.instagram.com/oksanonq/` — *resolves; full_name = "Anthony Oksen" extracted; bio/posts/followers not extractable through public scrape (no explicit login wall, but image-only content delivery).*
- `https://www.instagram.com/oksanonq/?__a=1` — *legacy JSON endpoint; only `username` + `full_name` returned. Bio/follower/external_url fields absent.*
- `https://www.instagram.com/oksanonq/embed/` — *embed shell only; no profile content.*
- `https://www.instagram.com/anthonyoksen/` — *handle exists in some form but no extractable content; not confirmed same person.*
- `https://www.youtube.com/@oksanonq` — *only YouTube footer rendered; channel either does not exist or page-shell-only.*
- `https://x.com/oksanonq` — *HTTP 402 (X auth wall). No third-party mirror found.*
- `https://www.tradingview.com/u/oksanonq/` — **404 (does not exist).**
- `https://www.tiktok.com/@oksanonq` — *infinite-loading shell; no content.*
- `https://www.linkedin.com/in/anthony-oksen/` — *HTTP 999 (LinkedIn anti-bot); no cached profile in Bing/Google.*
- `https://www.picuki.com/profile/oksanonq` — *403 blocked.*
- `https://imginn.com/oksanonq/` — *403 blocked.*
- `https://dumpor.io/v/oksanonq` — *403 blocked.*
- `https://web.archive.org/web/2024/https://www.instagram.com/oksanonq/` — *web.archive.org blocked from this harness; no archived snapshot retrievable.*
- `https://www.bing.com/search?q=%22oksanonq%22` — zero relevant results across ~53 hits.
- `https://www.bing.com/search?q=%22Anthony+Oksen%22+trader` — zero relevant results across ~57 hits.
- `https://www.bing.com/search?q=%22Anthony+Oksen%22` — zero relevant results.
- `https://duckduckgo.com/?q=%22oksanonq%22` — zero results returned.
- WebSearch: `"oksanonq" instagram trader NQ futures` — zero matches; only generic NQ-futures content.
- WebSearch: `"oksano nq" OR "oksanonq" trader profile review` — zero matches.
- WebSearch: `"oksanonq" YouTube TradingView Topstep Apex funded` — zero matches.
- WebSearch: `"Anthony Oksen" trader futures NQ` — zero matches.
- WebSearch: `"Anthony Oksen" instagram trading mentor` — zero matches.
- WebSearch: `"oksanonq" tiktok OR youtube OR twitter` — zero matches.
- WebSearch: `"oksen" trader NQ futures prop firm` — zero matches.
- WebSearch: `site:instagram.com oksanonq` — zero exact matches; only similar-named unrelated accounts.

**Coverage note:** 24 distinct retrieval attempts across 10+ platforms and 4 search engines. The signal is robust: this trader has no verifiable public footprint beyond the bare existence of the IG handle and a single piece of name metadata. Under the Director's strict-quality bar, this is a clean REJECT.
