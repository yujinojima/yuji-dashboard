# Hyperliquid On-Chain Wallet Discovery
**Status:** complete (initial pass)
**Date:** 2026-04-23
**Vertical:** Crypto / Hyperliquid
**Capital context:** AUD $2,000 first-trade ceiling; 0.5 % per-trade risk

## Methodology + which dashboards rendered

WebFetch was attempted against six Hyperliquid analytics dashboards (`hypurrscan.io`, `hyperstats.org/traders`, `coinglass.com/hyperliquid`, `coinglass.com/hl/<address>`, `hyperscreener.asxn.xyz`, `dexly.trade/hyperliquid/leaderboard`). **Every dashboard rendered as a JS-only SPA** — the AI fetcher returned only headers, FAQ text and zero rows. CoinGlass per-wallet pages returned `$0` placeholder values, confirming the table is hydrated client-side. `cryptopolitan.com` and `beincrypto.com` blocked WebFetch with HTTP 403.

Pivot used: WebSearch on news outlets (CoinDesk, MEXC News, OSINT.industries, Cryptorank, Lookonchain X posts, ChainCatcher, BlockBeats, Gate Learn) where wallet addresses appear in published article bodies. Six addresses recovered from `osint.industries`'s ZachXBT case study on the qwatio cluster; one full address from BeInCrypto/Gate articles; one truncated address (`0x6f90…336a`) corroborated across three independent outlets; three handle/identity tags (qwatio, AguilaTrades, NervousDegen) without full on-chain confirmation. All API-style enumeration (`stats.hyperliquid.xyz/Mainnet`, the public position REST endpoint) is reachable but not WebFetch-able as a leaderboard — it is per-address only and requires the address as input, not output. Dune dashboards were not rendered for the same SPA reason; they would need a paid CSV export to enumerate.

This is therefore a **news-corroborated wallet list, not a leaderboard pull**. Quality bar in `_executive-decisions.md` (≥20 timestamped pre-outcome calls + 2022 drawdown survival + non-course-seller) cannot be met from on-chain data alone — wallets carry no track-record context outside the chain.

## Top 8 wallets

| # | Address (stub) | 30d / Total PnL | Style | X-linked? | Copy-feasible @ $2k AUD | Verdict |
|---|----|----|----|----|----|----|
| 1 | `0x6f90…336a` | +$1.5M total (since Feb 2024); $20.6B volume | Maker-rebate bot, market-neutral, one-sided quoting | No (anonymous) | NO — strategy is HFT, not copy-able | NOT-MIRRORABLE |
| 2 | `0xf3f4…` (qwatio cluster head) | +$20M cumulative across cluster | High-leverage directional (40-50x), BTC/ETH/MELANIA | **Yes — @qwatio** (William Parker, UK) | YES with size adjust | SUITABLE-WITH-SIZE-ADJUST (high tail risk) |
| 3 | `0x7ab8c59db7b959bb8c3481d5b9836dfbc939af21` | qwatio sub-wallet | High-leverage directional | **Yes — @qwatio cluster** | YES with size adjust | SUITABLE-WITH-SIZE-ADJUST |
| 4 | `0x312f8282f68e17e33b8edde9b52909a77c75d950` | qwatio sub-wallet | High-leverage directional | **Yes — @qwatio cluster** | YES with size adjust | SUITABLE-WITH-SIZE-ADJUST |
| 5 | `0xab3067c58811ade7aa17b58808db3b4c2e86f603` | qwatio sub-wallet | High-leverage directional | **Yes — @qwatio cluster** | YES with size adjust | SUITABLE-WITH-SIZE-ADJUST |
| 6 | `0xe4d31c2541a9ce596419879b1a46ffc7cd202c62` | +$10M (single ETH/BTC long, 50x) | Mostly-long high-conviction directional | **Yes — @qwatio cluster** | YES with size adjust | SUITABLE-WITH-SIZE-ADJUST |
| 7 | `0x51d99A4022a55CAd07a3c958F0600d8bb0B3992` | qwatio current-holdings (suspected) | Holding wallet | **Yes — @qwatio cluster** | NO — non-trading wallet | NOT-MIRRORABLE |
| 8 | AguilaTrades (address not publicly disclosed) | +$41.7M peak → −$37.6M giveback | Mega-leverage BTC swing | Self-disclosed handle (no full address) | UNKNOWN — address not confirmed | NOT-MIRRORABLE (no entry point) |

Note: only one address (`0x6f90…336a`) from `app.hyperliquid.xyz/leaderboard` long-term winners is corroborated; the qwatio cluster is well-documented but its trading behaviour is degenerate, not durable.

## Per-wallet detail

### Wallet 1 — `0x6f90…336a` (Maker-rebate Bot)
- **Source dashboard:** beincrypto.com / gate.com / coinstats.app — corroborated across 3 outlets
- **Trailing 30d PnL:** Not isolatable (steady accrual — bot averages a few thousand $/day over ~2 yr)
- **Trailing total PnL / drawdown:** +$1.5M realised on $6.8k initial; $20.6B cumulative volume; near-zero drawdown by design
- **Volume / position style:** Pure HFT maker-rebate; one-sided quoting; market-neutral; never holds directional exposure
- **Top 3 instruments traded:** Not disclosed; rebate bots target deepest order books — typically BTC, ETH, HYPE perps
- **Linked X/Twitter identity?** No — fully anonymous
- **Survived 2022 / 2024 crypto drawdowns?** Account opened Feb 2024 — no 2022 sample
- **Capital-mirror feasible @ $2k AUD?** **NO** — strategy is co-located bot infra with sub-millisecond cancel/reprice; $2k cannot replicate
- **Copy latency:** N/A — strategy *is* latency
- **Verdict:** NOT-MIRRORABLE
- **One-line decisive fact:** This is an infra play, not a directional alpha — manual copying is mathematically impossible.

### Wallets 2-7 — qwatio cluster (`0xf3f4…`, `0x7ab8…af21`, `0x312f…d950`, `0xab30…f603`, `0xe4d3…2c62`, `0x51d9…3992`)
- **Source dashboard:** osint.industries case study (ZachXBT linkage); CoinDesk; Cryptopolitan; BlockchainNews
- **Trailing 30d PnL:** Highly volatile — +$9M short BTC (40x) one week, −$3.7M next; +$10M long ETH/BTC (50x); single intentional liquidation event drained $1.8M
- **Trailing total PnL / drawdown:** ~+$20M peak gross; multiple full-cycle blow-ups documented (CoinDesk Jul 2025: lost $3.7M in a week)
- **Volume / position style:** 40-50x leverage; directional BTC/ETH; periodic memecoin (MELANIA) longs; "all-in" style with tail-event behaviour (e.g. self-liquidating $200M ETH position)
- **Top 3 instruments traded:** BTC perp, ETH perp, MELANIA
- **Linked X/Twitter identity?** **YES — @qwatio**, OSINT-confirmed via on-chain signing slip; operator identified as William Parker (34, UK). Account is purchased phishing-adjacent — not organically built.
- **Survived 2022 / 2024 drawdowns?** Cluster activity is post-2024; no 2022 record. Demonstrably *fails* the executive-decisions quality bar (no ≥20 timestamped pre-outcome calls; ZachXBT identified link to hacker wallets — a hard course-seller-equivalent disqualifier).
- **Capital-mirror feasible @ $2k AUD?** Technically yes (BTC perp at 40x has small min-notional), but at his risk profile a single trade can blow Yuji's full $2k in minutes
- **Copy latency:** Fast — public REST endpoint per `hyperliquid-smart-money-copy.md` polls in 30-60s; qwatio holds positions for hours-to-days
- **Verdict:** SUITABLE-WITH-SIZE-ADJUST — but **flagged for Director review** under quality bar
- **One-line decisive fact:** Identifiable, copyable, and well-known — but the operator is a leveraged degenerate with ZachXBT-confirmed sketchy provenance, not a process trader.

### Wallet 8 — AguilaTrades (address not publicly published)
- **Source dashboard:** ChainCatcher / Bitget / OKX / WEEX
- **Trailing 30d PnL:** +$32.91M unrealised on a $480M BTC long roll-up (Jul 2025); subsequently went +$41.7M → −$37.6M (mid-2025 → early-2026)
- **Volume / position style:** Mega-size BTC long swings, 20x leverage, $400M+ notional positions
- **Top 3 instruments traded:** BTC perp dominant; some ETH
- **Linked X/Twitter identity?** Self-disclosed handle "AguilaTrades"; full on-chain wallet not surfaced in public articles within 25 tool calls
- **Survived 2022/2024 drawdowns?** Unknown — handle visibility is 2025 onward
- **Capital-mirror feasible @ $2k AUD?** Cannot answer — address not in hand
- **Verdict:** NOT-MIRRORABLE (without further dashboard pull)
- **One-line decisive fact:** Famous on-chain swing trader, but every public article references the handle without ever publishing the address — recovery requires a hydrated dashboard (Hypurrscan label search) outside WebFetch's reach.

## Top 3 deep-dives

### 1. `0x6f90…336a` — The maker-rebate bot
This wallet is the cleanest documented "winning trader" on Hyperliquid by realised PnL with verifiable on-chain history. The owner deposited $6,800 in early February 2024 and ran a one-sided market-making bot that earned $1.5M+ in maker rebates by harvesting Hyperliquid's 0.0030 % rebate-per-fill across $20.6B of round-trip notional. The strategy carries near-zero directional exposure: every quote is single-sided, every fill is immediately cancelled or flipped, and the bot rarely holds a position longer than seconds. For Yuji, this is a *pedagogical* wallet — it proves Hyperliquid's microstructure pays liquidity providers — but it is **not copy-able**. The edge is co-location, cancel-rate quota access, and infra discipline. Manual mirroring through the on-chain copy-prim would replay only a tiny fraction of fills and would lose to fees the moment latency exceeds ~50 ms. Add to watchlist for pattern study only; do not allocate capital.

### 2. qwatio cluster (`0xf3f4…` head + 5 sibling wallets)
This is the only X-linked, on-chain-verifiable trader cluster currently in our crawl. The OSINT case study by ZachXBT cross-walked six addresses to the same operator (William Parker, UK) via a signature slip on the @qwatio Twitter account. The cluster runs 40-50x directional bets — short BTC into Trump executive-order announcements, long ETH/BTC into rallies, periodic MELANIA memecoin longs. Realised PnL is **gross-positive** (~$20M cumulative) but drawdowns are catastrophic (single weeks of −$3.7M). For Yuji's pipeline, this wallet *technically* satisfies copy-feasibility (small position-min, public position API, X-confirmed identity) but **flagrantly fails the executive-decisions quality bar**: no ≥20 timestamped pre-outcome calls in a structured feed, no 2022 drawdown survival (account is post-2024), and ZachXBT-confirmed links to hacker wallets put the operator on the wrong side of the "non-course-seller" gate by spirit if not letter. Useful as a *short-list pattern* for what Strict Director Mode is meant to exclude.

### 3. AguilaTrades (handle confirmed; full address pending)
AguilaTrades is the most prominent self-disclosed swing-trader handle on Hyperliquid, with documented +$41.7M peak across 2025. The trader runs $400M+ BTC longs at 20x and rolls them aggressively. *However*, in 25 tool calls I could not surface the full 0x address from any indexable news source — every article references "AguilaTrades" the handle and renders position screenshots from Hypurrscan, but never publishes the address inline. To complete this wallet, the next pass needs either (a) a Hypurrscan label search via the dashboard's API (Beta endpoints exist but undocumented), or (b) a Dune dashboard CSV export under a paid Dune seat. Listed here as the highest-priority follow-up because AguilaTrades is the closest current public match to the executive-decisions ideal: durable identity, multi-million-dollar realised swings, on-chain verifiable.

## Live-position scan
Of the top 3, **no live position can be confirmed within tool-call budget**. The maker-rebate bot (`0x6f90…336a`) by design holds zero net position at most timestamps. The qwatio cluster wallets would require a per-address Hyperliquid public-info REST call (`https://api.hyperliquid.xyz/info` POST, body `{"type":"clearinghouseState","user":"<address>"}`) — this is reachable from the on-chain copy-prim's Watcher but not from WebFetch directly. AguilaTrades address is unknown. **Recommendation:** the Hyperliquid copy-prim Watcher should be pointed at the six qwatio cluster addresses on a 60s poll and emit a snapshot to logs; that is a 10-line shell + curl, not a research task.

## Existing prim refresh
`crypto/prims/naive/hyperliquid-smart-money-copy.md` currently has no concrete watchlist embedded. **Add the following 3 seeds to the prim's "Setup" section as starting candidates** (with the explicit caveat that none clear the strict quality bar yet — they are the on-chain-verifiable starter set, used for *infrastructure validation* only):

1. `0xe4d31c2541a9ce596419879b1a46ffc7cd202c62` — qwatio sibling wallet, cleanest single-strategy address in the cluster (the +$10M ETH/BTC long earner)
2. `0x6f90…336a` (full address pending) — for *negative* watchlist: copy-prim should detect that this wallet's behaviour is HFT-shaped (>1000 fills/hour) and auto-skip
3. AguilaTrades address — placeholder; populate once dashboard pull lands

These seeds are for validating the polling/diff/recovery loop, not for live capital deployment under the locked $2,000 ceiling.

## Pipeline implications

- **On-chain copy vs named-persona copy — latency:** On-chain copy wins on latency (60s polling vs human-disclosed signal lag of minutes-to-hours on X) and on verifiability (every entry has an on-chain timestamp before outcome — automatically satisfies the "timestamped pre-outcome" gate). Named-persona copy wins on *context* — the trader's stated thesis, instrument rationale, and stop logic are visible.
- **Anonymous-wallet trust problem:** The on-chain wallet pool has only one X-linked cluster (qwatio) and that cluster fails the quality bar. Every other top-PnL wallet is anonymous. Without identity, there is **no way to verify the operator survived 2022 or is non-course-seller** — the executive-decisions bar is structurally impossible to meet from on-chain data alone for ~95 % of wallets.
- **Recommendation for Yuji's first trade source:** **Named-persona copy**, not on-chain. The on-chain copy prim (`hyperliquid-smart-money-copy.md`) should be built as **infrastructure** (Watcher / Sizer / Recovery agents wired and tested against the qwatio cluster as a synthetic load) so that *when* a future named-persona surfaces with a verifiable on-chain address, the rails are ready to fire on it within a single polling interval.

## Sources

- https://hypurrscan.io/ (rendered as SPA — no rows)
- https://hyperstats.org/traders (rendered as SPA — no rows)
- https://hypertracker.io/
- https://www.coinglass.com/hyperliquid (no rows in WebFetch)
- https://www.coinglass.com/hl
- https://www.coinglass.com/hyperliquid/0xb317d2bc2d3d2df5fa441b5bae0ab9d8b07283ae ($0 placeholders)
- https://www.coinglass.com/hyperliquid/0x5078c2fbea2b2ad61bc840bc023e35fce56bedb6 ($0 placeholders)
- https://hyperscreener.asxn.xyz/ (SPA)
- https://dexly.trade/hyperliquid/leaderboard
- https://beacontrade.io/leaderboard
- https://www.osint.industries/project/who-is-the-hyperliquid-whale-how-osint-shook-crypto-twitter (qwatio 6-address cluster)
- https://www.cryptopolitan.com/hyperliquid-has-a-new-top-trader/ (White Whale article — 403 on fetch)
- https://www.cryptopolitan.com/hyperliquid-whale-shorted-btc-x-account/ (qwatio identity)
- https://www.coindesk.com/markets/2025/07/07/hyperliquid-trader-qwatio-loses-37m-this-week-on-extreme-bitcoin-ether-shorts
- https://blockchain.news/flashnews/hyperliquid-trader-qwatio-closes-melania-5x-long-position-with-65k-profit-opens-40x-btc-short
- https://www.mitrade.com/insights/news/live-news/article-3-707089-20250320 (qwatio reveal)
- https://beincrypto.com/hyperliquid-trader-earns-millions-from-maker-strategy/ (0x6f90…336a maker bot)
- https://www.gate.com/learn/articles/how-to-turn-6800-into-1-5m-with-a-maker-rebate-bot-on-hyper-liquid/12197
- https://coinstats.app/news/00a0c91f57b3b83bde46f202558dbee1447e83942384e0349a71613ca5af4215_How-a-Hyperliquid-Trader-Turned-6800-Into-15-Million/
- https://www.chaincatcher.com/en/article/2196503 (AguilaTrades 7M USDC withdrawal)
- https://www.weex.com/news/detail/trader-aguilatrades-rolled-over-their-long-btc-position-increasing-it-to-480-million-with-an-unrealized-profit-of-3291-million-99586
- https://www.bitget.com/news/detail/12560604815548 (AguilaTrades narrowing profit)
- https://www.okx.com/en-us/learn/hyperliquid-loss-leveraged-trading-lessons (AguilaTrades giveback)
- https://www.mexc.com/news/982407 (NervousDegen $16.39M whale, no full address)
- https://x.com/lookonchain/status/2017885115859505623 (8-trader wipeout summary)
- https://app.hyperliquid.xyz/info (REST API endpoint — for downstream Watcher use, not WebFetch)
