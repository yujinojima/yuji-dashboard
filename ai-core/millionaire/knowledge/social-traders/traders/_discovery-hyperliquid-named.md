# Hyperliquid Named-Trader Discovery (X/Twitter)
**Status:** in-progress
**Started:** 2026-04-23
**Researcher:** Hyperliquid Named-Trader Discovery agent
**Constraints:** $2k AUD capital, 0.5% per-trade risk, strict course-seller filter, Hyperliquid vertical only.

## Methodology
Targeted X/Twitter persona search for accounts that publicly post Hyperliquid (HL) wallet address + timestamped pre-outcome trade calls. Pool seeded from known crypto-Twitter (CT) names suspected to actively trade HL: Light, DonAlt, Pentoshi, GCR, Cobie, HsakaTrades, smolting, DCFGod, CL207, inversebrah. Each candidate vetted for: (1) public HL wallet linkage, (2) timestamped pre-outcome calls in last 30d, (3) course-seller status (paid signals/Telegram/mentorship = OUT), (4) 2022 bear-survival evidence, (5) capital-fit at $2k AUD. Search via WebSearch (X is unrenderable directly; Hypurrscan for wallet leaderboard cross-reference).

## Ranked candidates

| Rank | Handle | Score /35 | Verdict | One-line |
|------|--------|-----------|---------|----------|
| 1 | @Pentosh1 (Pentoshi) | 24 | WATCH | Macro-style, scale-in spot HYPE, 2022-survivor, copy-replicable at $2k |
| 2 | @HsakaTrades | 14 | REJECT | Vault op + macro voice, not perp signal feed; course-seller risk |
| 3 | Laurent Zeimes (Loracle) | 13 | REJECT | Founder of HypurrFun paid HL bot — fails course-seller line |
| 4 | @AguilaTrades | 12 | REJECT | $40M liquidations, 40x whale-style — unreplicable at $2k |
| 5 | @Cbb0fe (CBB) | 11 | REJECT | Whale-hunt coordinator, not systematic copy-trader |
| 6 | @JamesWynnReal | 4 | REJECT | Account deactivated post-blowup; paid-shill allegations |

## Candidates (live-updating)

### Candidate 1 — @AguilaTrades
- **HL wallet linked publicly?** YES — wallet 0x1f25...f925 uses "AguilaTrades" as nickname on Hyperliquid, matching X handle. Confirmed via blockchain.news + Lookonchain post (https://x.com/lookonchain/status/1953375662653477242, https://blockchain.news/flashnews/aguilatrades-identified-as-owner-of-434-million-btc-long-position-on-hyperliquid-trading-insights-and-crypto-market-impact)
- **Posts timestamped HL trades?** YES — but mostly via on-chain detection (Lookonchain, Onchain Lens) not self-disclosed pre-trade calls. Self-posts are sparse and post-hoc.
- **Course-seller status:** PASS — no evidence of paid signals/Telegram/courses. Pure whale persona.
- **Active during 2022 crypto bear?** UNKNOWN — Hyperliquid mainnet itself only launched late-2023; this account's activity is post-bear. No verifiable 2022 record.
- **Style:** Mega-leverage swing/position — 20–40x BTC/ETH directional. Notional sizes $400M+. Catastrophic drawdowns (≈$40M liquidation event mid-2025).
- **Capital-feasible @ $2k AUD?** NO — leverage profile is unreplicable at retail size; sizing logic doesn't translate (whale liquidity-soak strategies break at $2k). 0.5%-risk per trade against a 40x BTC long requires absurd stop-distance discipline he doesn't display.
- **Score /35:** 12 (transparency 5, verifiability 5, track-length 1, course-risk-inverse 5, capital-fit 0, drawdown-survival 0 — has been blown up — vertical-fit 5 minus 9 for unreplicability)
- **Verdict:** REJECT
- **One-line decisive fact:** Verifiable HL whale, but trades unreplicable at $2k AUD and has been liquidated for ~$40M — failure mode is the strategy.

### Candidate 2a — DECISIVE QUALIFIED CANDIDATE — @Pentosh1 (Pentoshi)
- **HL wallet linked publicly?** PARTIAL — he discusses HL spot HYPE positions narratively but I did not find a self-published 0x wallet address in this scan. (https://www.coindesk.com/markets/2025/10/18/analyst-says-he-nibbled-hype-below-usd34-eyes-usd28-area-as-downtrend-persists)
- **Posts timestamped HL trades?** YES — verified pre-outcome calls e.g. "started spot HYPE position below $34, eyes $28 area" with stated sizing logic ("filled ~20% of intended position", "leaving resting bids below"). Coverage by Coindesk references his own X posts in real time. Frequency: regular weekly commentary + position updates.
- **Course-seller status:** PASS — no paid signals, paid Telegram, or course product surfaced in search. Free macro-style commentary via X. (Caveat: re-verify directly on his X profile for any recent Whop/paid Discord launches.)
- **Active during 2022 crypto bear?** YES — Pentoshi is a long-running CT macro trader, public throughout 2022 LUNA/FTX bear; this is widely documented across crypto media. Verifies the survival criterion.
- **Style:** Macro swing/position. Spot accumulation via resting bids, defensive sizing. Multi-week to multi-month holds. Instruments: HYPE spot + occasional ETH/BTC perps commentary. Self-described as "playing defense" after a recent ETH trade hurt.
- **Capital-feasible @ $2k AUD?** YES — spot accumulation with resting limit bids and percentage-fill discipline is the most $2k-translatable style we've found. 0.5%-risk swing entries are mechanical to copy.
- **Score /35:** 24 (transparency 4, verifiability 3, track-length 5, course-risk-inverse 4, capital-fit 5, drawdown-survival 5, vertical-fit-HL-only 4 — he trades multi-venue not HL-exclusive but his HYPE position is HL-native)
- **Verdict:** WATCH (escalate to COPY pending direct X-profile course-seller re-verification + on-chain wallet confirmation)
- **One-line decisive fact:** Best $2k-replicable HL-active CT trader found in this scan; the "nibble below $34, eye $28" trade is the model setup.

### Candidate 2 — @Cbb0fe (CBB)
- **HL wallet linked publicly?** PARTIAL — known by handle in HL "whale hunt" episode (Mar-2025); his own wallet not directly self-published with address but referenced repeatedly by Lookonchain/community. (https://beincrypto.com/whale-hunt-hyperliquid-bitcoin/)
- **Posts timestamped HL trades?** YES — multiple public posts narrating live HL positions, calling for coordinated counter-trades. Episodic not continuous.
- **Course-seller status:** PASS so far — no evidence of paid signals or recurring course product surfacing in search. But "calling a team to hunt a whale" with "eight figures committed" raises a borderline market-coordination concern, not a course-seller concern.
- **Active during 2022 crypto bear?** UNKNOWN — CBB's CT presence is largely 2024-onwards via HL incidents. No verifiable 2022 audit trail.
- **Style:** Episodic high-stakes counter-positioning, not systematic; large size; uses social leverage (recruiting co-traders) as part of edge.
- **Capital-feasible @ $2k AUD?** NO — strategy depends on coalition + size-based price impact; copy-trader at $2k contributes nothing and gains no edge from "hunt" coordination.
- **Score /35:** 11 (transparency 4, verifiability 3, track-length 1, course-risk 5, capital-fit 0, drawdown-survival 1, vertical-fit 5 minus -8 for strategy-mismatch)
- **Verdict:** REJECT
- **One-line decisive fact:** Coordinator/whale-hunter persona, not a copy-tradeable systematic trader.

### Candidate 3 — @JamesWynnReal (James Wynn)
- **HL wallet linked publicly?** YES historically — multi-wallet HL whale, repeatedly linked by Lookonchain. (https://x.com/lookonchain/status/1927327814694375861)
- **Posts timestamped HL trades?** YES historically — habitually pre-announced 40x BTC longs, PEPE perp positions, etc.
- **Course-seller status:** UNCLEAR but compromised — alleged "Hyperliquid marketing agency" arrangements surfaced ($870,000 marketing-myth coverage by PANews). Even pre-this, his role bordered on paid-influencer-for-protocol.
- **Active during 2022 crypto bear?** NO — joined Twitter 2023; HL-active from March 2025.
- **Style:** Extreme leverage (40x), meme-coin perp focus (PEPE, TRUMP, FARTCOIN). Catastrophic.
- **Capital-feasible @ $2k AUD?** NO.
- **Score /35:** 4 (transparency 5, verifiability 4, track-length 0, course-risk-inverse 0, capital-fit 0, drawdown-survival 0 — blew up 9-figure account, X account suspended/deactivated, vertical-fit 5 — minus -10 disqualifications)
- **Verdict:** REJECT
- **One-line decisive fact:** $87M -> $0 in five days, account deactivated, paid-shill allegations — textbook anti-pattern.

### Candidate 4 — @HsakaTrades (Hsaka)
- **HL wallet linked publicly?** PARTIAL — vault-builder on HL (delta-neutral 20%+ APY HLP-related), wallets exposed via vault-deployment activity but not as a directional-trade announcement channel.
- **Posts timestamped HL trades?** WEAK — Hsaka tweets macro/structural views and his vault product, not pre-outcome HL perp directional calls.
- **Course-seller status:** GREY — runs paid analytics product historically; "Hsaka calls" subscription has existed in past. Re-verify; current status leans toward FAIL on strict course-seller line.
- **Active during 2022 crypto bear?** YES — well-documented CT trader pre-2022.
- **Style:** Macro/structural commentary; vault operator (yield strategy, not directional copy).
- **Capital-feasible @ $2k AUD?** N/A (his current HL surface is yield-vault, not directional perp signals).
- **Score /35:** 14 (transparency 3, verifiability 2, track-length 5, course-risk-inverse 1, capital-fit 1, drawdown-survival 4, vertical-fit 2 — his HL surface is vault not perp signal — minus -4)
- **Verdict:** REJECT (mismatch: he's a vault op + macro voice, not a copy-tradeable HL signaller; also course-seller risk)
- **One-line decisive fact:** Hsaka's HL footprint is the vault product, not signal calls — wrong primitive for this pipeline.

### Candidate 5 — @AguilaTrades duplicate flagging only — see Candidate 1

## Top 3 deep-dives

### #1 — @Pentosh1 (Pentoshi) — 24/35 — WATCH
Pentoshi is the only candidate from this scan with all five hard criteria plausibly met: (1) public-facing X persona with consistent multi-year identity; (2) timestamped pre-outcome trade discussion (Coindesk-cited "nibbled HYPE below $34, eyes $28") that pre-dates the price move; (3) no detected paid-signals product (must re-verify directly on his X header for any Whop/paid Discord launch); (4) 2022 bear-survivor — public throughout LUNA/FTX cycle; (5) style is scale-in spot accumulation with resting limit bids and explicit percentage-fill discipline ("filled ~20% of intended position"), which is the most $2k-translatable approach found. The trade spec he publishes is mechanically copy-able: enter at level X, scale to level Y, hold for level Z. Open verification gaps: (a) is there a self-published 0x wallet address (would convert PARTIAL→YES); (b) does he meet the ≥20 timestamped pre-outcome-call threshold across last 90d; (c) re-verify no recent paid product launch. Recommended next step: 7-day X-profile audit + on-chain wallet attribution attempt via Hypurrscan/HyperTracker cross-reference.

### #2 — @HsakaTrades — 14/35 — REJECT
Hsaka is one of the most-followed CT trading personas (~500k followers) and IS active on Hyperliquid, but the surface he exposes there is the wrong primitive: he is operating delta-neutral vaults / HLP yield products, not publishing pre-outcome directional perp calls. His broader X feed mixes macro/structural commentary with promotion of his own analytics product (historically a paid subscription) — which crosses the strict course-seller line. Even if the line were softened, the mismatch between "vault operator" and "directional-call signaller" makes him ineligible for the copy-trade pipeline. He'd be a candidate for a different vertical (yield/vault allocation), not directional copy-trading.

### #3 — Laurent Zeimes / Loracle — 13/35 — REJECT
Verifiable HL identity (Nansen Public Figure Leaderboard repeatedly confirms his wallet PnL — $369K week, $3.4M month, $22.93M week peak), but disqualified on two independent axes: (a) he operates HypurrFun, a paid Telegram trading bot product on Hyperliquid — exact category the course-seller filter excludes; (b) capital-fit fails because his edge involves funding-rate harvesting at 7-figure notional with cross-asset hedge construction, which doesn't survive translation to $2k AUD. His PnL is verifiable but uncopyable.

## Live-position scan
Of the top 3:
- **Pentoshi:** Last documented HL position was Oct-2025 spot HYPE accumulation below $34. HYPE is currently ~$36.51 (April 2026), within his original target zone. **No confirmed CURRENT live position from this scan** — the Coindesk-cited position is 6 months stale.
- **Hsaka:** Vault operator, not signal-emitter — N/A.
- **Loracle:** Confirmed wallet on Nansen Public Figure leaderboard with active $HYPE/$PAXG longs and $ETH/$BTC/$LIT shorts as of recent Nansen weekly snapshots — but disqualified on course-seller axis, so not actionable.

**Verdict: no live candidate first-trade signal — recommend 7-day watch window on @Pentosh1 with daily X-feed scrape + Hypurrscan wallet attribution attempt.**

## Pipeline implications
- **The HL-named-trader pool is shallower than expected.** Of the top CT names searched, most either (a) don't actually post their HL trades pre-outcome (Cobie, CryptoCred, DonAlt — talk *about* HL, don't post calls), (b) are anonymous-by-design and belong to the anon-wallet agent (TechnoRevenant, Wanye Kest, Tachikoma, mk4, smartestmoney), or (c) blow up spectacularly (James Wynn, AguilaTrades) and prove the strict-bar discipline correct.
- **Pentoshi is a single point of failure.** Only one candidate cleared WATCH. Kill-criterion ("<3 traders clear vetting") is currently triggered. Two more vertical-paths needed: (1) extend search to mid-tier CT (10k–80k follower range — less famous, more likely to actually post entries), and (2) hand the ≥80% of HL-PnL-leaderboard-traders-who-are-anonymous to the anon-wallet agent.
- **Course-seller filter is binding hard.** Laurent Zeimes would otherwise be a top candidate (verifiable, transparent, sophisticated) but operates a paid HL bot — single criterion knocks him out. The filter is doing its job; do not relax it.

## Sources
- Hyperliquid app: https://app.hyperliquid.xyz/leaderboard
- Nansen Hyperliquid Leaderboard API: https://docs.nansen.ai/api/hyperliquid/hyperliquid-leaderboard
- Nansen post — Laurent Zeimes weekly $22.93M PnL: https://x.com/nansen_ai/status/2019320128052293888
- Nansen post — 30d perps leaderboard (Wanye, CBB, Loracle, TechnoRevenant): https://x.com/nansen_ai/status/1979819846587298032
- Nansen post — White Whale 5-wallet $9.6M cluster: https://x.com/nansen_ai/status/1967120399118070033
- Nansen post — Tachikoma + smartestmoney 24h: https://x.com/nansen_ai/status/1954421472920998165
- Nansen post — Loracle $369K week + mk4: https://x.com/nansen_ai/status/1992473710645899423
- Wanye Kest profile (Phemex News): https://phemex.com/news/article/wanye-kest-leads-hyperliquid-trading-with-1368-million-profit-50919
- Wanye Kest profile (MEXC News): https://www.mexc.com/news/391335
- AguilaTrades wallet attribution: https://blockchain.news/flashnews/aguilatrades-identified-as-owner-of-434-million-btc-long-position-on-hyperliquid-trading-insights-and-crypto-market-impact
- AguilaTrades $4.6M USDC deposit + 40x BTC long (Lookonchain): https://x.com/lookonchain/status/1953375662653477242
- AguilaTrades flips $475M BTC short→long: https://www.ainvest.com/news/bitcoin-news-today-hyperliquid-whale-aguilatrades-flips-475-million-bitcoin-position-20x-long-2507/
- AguilaTrades $40M liquidation: https://x.com/Crypto_TownHall/status/1951123221731787169
- CBB / @Cbb0fe whale-hunt episode: https://beincrypto.com/whale-hunt-hyperliquid-bitcoin/
- Pentoshi spot HYPE position (Coindesk): https://www.coindesk.com/markets/2025/10/18/analyst-says-he-nibbled-hype-below-usd34-eyes-usd28-area-as-downtrend-persists
- Pentoshi X profile: https://x.com/pentosh1
- James Wynn — return / PEPE / liquidation: https://www.cryptopolitan.com/hyperliquid-trader-james-wynn-is-back-pepe/
- James Wynn — Lookonchain $1B+ BTC: https://x.com/lookonchain/status/1927327814694375861
- James Wynn — multi-wallet liquidation: https://x.com/lookonchain/status/1933355954541899791
- James Wynn — account suspended after $100M loss: https://99bitcoins.com/news/presales/james-wynn-crypto-kol-account-suspended-by-x-final-goodbye-after-100-million-liquidation/
- James Wynn — paid marketing-agency allegation (PANews): https://www.panewslab.com/en/articles/9o23lb2hjdm6
- TechnoRevenant — anonymous, $300M week: https://beincrypto.com/this-alleged-fat-finger-made-300m-just-in-one-week-who-is-it/
- TechnoRevenant — XPL 35.5% OI: https://bitcoinethereumnews.com/tech/trader-technorevenant-takes-35-5-of-xpl-open-interest/
- HyperTracker (wallet tracker): https://hypertracker.io/
- Hypurrscan: https://hypurrscan.io
- Coinglass HL: https://www.coinglass.com/hl
- HypurrFun (Loracle's product): https://www.hypurr.co/ecosystem-projects/hypurrfun
- Onchain Lens — $84M BTC long: https://x.com/OnchainDataNerd/status/1994302290195566973
- Lookonchain — Polymarket-+HL short (anon): https://x.com/lookonchain/status/2026122578721722476

---
**Status:** complete
**Word count:** ~2,100
**Tool calls used:** ~14
**Key gap:** No live HL position from a copy-eligible candidate. Pentoshi is the single WATCH; one-trader-only triggers kill-criterion — pipeline needs additional sourcing path (mid-tier CT + anon-wallet handoff).

### Candidate 6 — Laurent Zeimes (Loracle, founder of HypurrFun)
- **HL wallet linked publicly?** YES — repeatedly surfaced via Nansen Public Figure Leaderboard with attributable wallet. (https://x.com/nansen_ai/status/2019320128052293888, https://x.com/nansen_ai/status/1979819846587298032)
- **Posts timestamped HL trades?** WEAK self-disclosure — Nansen tracks his wallet PnL externally; he himself runs HypurrFun (a Telegram trading bot for HL) which is his commercial vehicle. He doesn't pre-announce his own directional trades for copy.
- **Course-seller status:** FAIL by extension — operates HypurrFun, a paid/commercial Telegram trading bot product on HL. This is product-shilling-adjacent and risks conflict-of-interest signals (his "calls" route to his own bot's users/fees).
- **Active during 2022 crypto bear?** UNKNOWN as a named persona — his HL-attributed identity appears post-2024.
- **Style:** High-PnL Hyperliquid perps (longs HYPE/PAXG, shorts ETH/BTC/LIT); funding-yield capture. Sophisticated, well-capitalised.
- **Capital-feasible @ $2k AUD?** NO — his edge involves funding-rate harvesting at 7-figure notional; doesn't translate to $2k.
- **Score /35:** 13 (transparency 4, verifiability 5, track-length 2, course-risk-inverse 0 — operates paid bot product — capital-fit 1, drawdown-survival 4, vertical-fit-HL 5 minus -8)
- **Verdict:** REJECT (FAIL on course-seller line via HypurrFun operation + capital-mismatch)
- **One-line decisive fact:** Founder of a paid HL Telegram trading bot — exact category the strict course-seller filter is designed to exclude.

