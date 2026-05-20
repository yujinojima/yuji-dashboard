# Orderflow primitive taxonomy — Stage 1

Generated: 2026-05-20

Research-only artifact for `ai-core/plays/2026-05-20-orderflow-prim-research.md`.

No trading, no exchange/API-key use, no paid-data dependency, no network backfill, and no replacement of `data/primitive_scores.csv` / locked `final_score` is implied. These primitives are candidate features, filters, scoring modifiers, or future standalone prims that must be validated through Freqtrade/walk-forward before promotion.

## Context anchors

- Current allocator stack uses deterministic OHLCV market-state labels: trend/range, volatility compression/expansion, relative strength vs BTC/ETH, reclaim/breakdown, and liquidity sweep/fakeout proxy.
- `YujiPivotBreakoutStrategy` maps to `structural-pivot-breakout`, 4h, currently `UNSCORED/TEST`; replay evidence is directionally supportive for a research-only backtest gate, especially allowing/boosting trend/normal-vol/upside-breakout states and down-weighting expansion/underperform/weak sweep buckets.
- `YujiSwarmStrategy` maps to `ema-pullback-dynamic-support + mtf-momentum-alignment`, target 1h, currently `UNSCORED/TEST`; current replay evidence is low-n and insufficient, but the thesis is trend continuation after pullback.
- Orderflow should answer: **is there real participation behind the OHLCV state?** It should not become proof by itself.

## Source feasibility vocabulary

- **Local:** already available or derivable from local OHLCV/backtest artifacts.
- **Free/manual:** public web pages, downloadable CSVs, exchange UI exports, static snapshots, or manually collected observations; no key assumed.
- **Free/API:** public unauthenticated endpoints or APIs with no private/exchange key; must be approval-gated before any backfill.
- **Paid:** commercial historical tick/orderbook/liquidation/OI/funding datasets; optional only.
- **Exchange/API:** public market-data endpoints; no trading permissions/secrets; not used in this Stage 1 artifact.

## Implementation-ready primitives

### 1. CVD / executed-flow imbalance

**Definition:** Cumulative volume delta: running sum of aggressive buyer volume minus aggressive seller volume over a candle/session/window. In crypto perps, this is usually taker-buy volume minus taker-sell volume. If only trades are available, classify trade aggressor by exchange-provided side or tick rule fallback.

**Required raw data:** timestamp, pair/symbol, trade price, trade size/base amount, aggressor side or `is_buyer_maker`, exchange/venue, contract type; optional open/close candle alignment and volume normalization.

**Feasible source types:**
- Local: not available from OHLCV alone; approximate only if local candles include taker buy volume, usually not in Freqtrade OHLCV.
- Free/API: Binance public aggregate trades / futures taker buy-sell volume if approved later.
- Free/manual: screenshots or exported exchange stats for spot checks.
- Paid: historical tick/trade feeds with aggressor classification.

**Expected edge / spectacular best-case use:** Confirms that a breakout or pullback has genuine aggressive participation. Best case: PivotBreakout enters only when price breaks structure and CVD makes a confirming high; Swarm accepts pullbacks where CVD stabilizes/rises before price resumes.

**Failure mode:** Aggressive flow can be late/chasing, spoofed by wash-like microstructure, fragmented across venues, or inverted near absorption zones where strong sellers/buyers are actually being absorbed.

**Timeframe fit:** Strongest on 1m-1h for construction, aggregated to 1h/4h features. For 4h PivotBreakout use rolling 4h/session CVD and recent-CVD slope; for 1h Swarm use 15m/1h CVD recovery.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: confirmation for upside breakout; filter against wick breakouts with flat/negative CVD.
- Swarm: pullback-continuation confirmation when CVD makes higher low while price retests EMA/support.

**Role:** confirmation; scoring modifier; possible standalone only after high-quality trade data exists.

---

### 2. Taker buy/sell imbalance

**Definition:** Candle/window ratio or z-score of taker buy volume vs taker sell volume, usually `taker_buy_quote_volume / total_quote_volume` or `(buy - sell) / total`.

**Required raw data:** candle or trade-level taker buy volume, total volume, timestamp, pair, venue, spot/perp flag; optional quote/base notional and rolling baseline.

**Feasible source types:**
- Local: possible only if stored candles include taker fields; standard OHLCV is insufficient.
- Free/API: public futures/spot kline fields on some exchanges, Binance futures taker buy/sell stats if approved.
- Free/manual: exchange data pages for snapshots.
- Paid: normalized multi-venue derivatives data.

**Expected edge / spectacular best-case use:** Lightweight CVD substitute. Best case: detect participation expansion before the allocator boosts breakouts; reject entries where price rises on weak taker-buy share.

**Failure mode:** High buy imbalance can mark climax buying; low sell imbalance can mark capitulation exhaustion. Window choice matters; raw ratios overreact during low volume.

**Timeframe fit:** 5m-4h. More robust as rolling z-score or percentile on 1h/4h than as one-candle trigger.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: require taker-buy share above pair/session baseline on breakout candle or follow-through candle.
- Swarm: prefer pullbacks where sell imbalance decays and buy imbalance returns on reclaim.

**Role:** confirmation; filter; scoring modifier.

---

### 3. Open interest expansion/contraction

**Definition:** Change in outstanding derivative contracts. Combined with price direction, OI distinguishes new leverage entering from shorts/longs covering or position reductions.

**Required raw data:** timestamp, symbol, open interest contracts/notional, price, volume, funding context, exchange/venue, contract type; optional aggregation across major perps venues.

**Feasible source types:**
- Local: not available from OHLCV.
- Free/API: public futures OI endpoints or venue data pages if approved.
- Free/manual: Coinglass/venue screenshots or exported snapshots where available.
- Paid: normalized historical OI across venues.

**Expected edge / spectacular best-case use:** Breakout quality filter. Best case: PivotBreakout only boosts breakouts where price rises with healthy OI expansion and taker/CVD confirmation; avoids breakouts that are just short covering or thin liquidity.

**Failure mode:** OI expansion can mean crowded leverage that later flushes. OI contraction with rising price can still be bullish short squeeze. Cross-venue fragmentation can mislead if only one exchange is sampled.

**Timeframe fit:** 15m-4h and daily regime context. Best as candle-aligned delta and rolling percentile.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: confirmation when price breakout + OI expansion + non-extreme funding; caution when price expansion is late and OI spikes vertically.
- Swarm: helps avoid pullbacks where OI keeps rising against price, signaling trapped leverage rather than clean reset.

**Role:** confirmation; filter; scoring modifier.

---

### 4. OI + price regime combinations

**Definition:** Four-state derivative regime from joint price and OI movement: price up/OI up, price up/OI down, price down/OI up, price down/OI down.

**Required raw data:** candle-aligned close/return, open-interest delta, volume, funding; rolling thresholds for meaningful movement.

**Feasible source types:**
- Local: blocked until OI is introduced.
- Free/API: public OI endpoint plus local candles if approved.
- Free/manual: periodic snapshots for research labeling.
- Paid: historical OI time series.

**Expected edge / spectacular best-case use:** Turns raw OI into actionable context. Best case: identify continuation (`price up + OI up + positive CVD`) vs short squeeze (`price up + OI down`) vs dangerous trapped-long regime (`price down + OI up`).

**Failure mode:** Threshold noise, rollovers, exchange-specific contract changes, and mixed regimes across venues. `price up + OI down` may still be highly profitable in squeeze regimes.

**Timeframe fit:** 1h/4h. Good match for allocator state buckets.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: boost clean new-position continuation; downgrade short-cover-only moves unless explicitly modeling squeeze continuation.
- Swarm: down-weight EMA pullbacks if price is weakening while OI rises, suggesting trapped longs.

**Role:** filter; scoring modifier; sometimes confirmation.

---

### 5. Funding-rate crowding

**Definition:** Perpetual funding rate level, percentile, and persistence used as a proxy for directional crowding and cost-of-carry pressure.

**Required raw data:** timestamped funding rate by symbol/venue, next funding time, mark/index price, optional predicted funding and OI.

**Feasible source types:**
- Local: not available unless previously captured.
- Free/API: public funding history endpoints on venues if approved.
- Free/manual: exchange funding pages, Coinglass-like public pages for spot checks.
- Paid: multi-venue funding datasets.

**Expected edge / spectacular best-case use:** Avoids joining late crowded moves; identifies contrarian reversal risk. Best case: PivotBreakout accepts long breakouts only when funding is neutral/moderately positive, not euphoric; Swarm avoids dip-buying when funding remains extreme positive and price is failing.

**Failure mode:** Strong bull trends can sustain positive funding for long periods; contrarian use too early can block major winners. Funding is periodic and can lag fast moves.

**Timeframe fit:** 4h-1d context; also useful as 8h funding-cycle feature. Less useful as low-timeframe trigger.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: filter/scoring penalty for extreme positive funding into late volatility expansion; mild confirmation if funding normalizes after reset.
- Swarm: crowding filter around EMA pullbacks; avoid longs when crowded longs have not flushed.

**Role:** filter; scoring modifier; exit aid during crowding extremes.

---

### 6. Long/short ratio and positioning crowd

**Definition:** Account or position ratio of longs vs shorts, ideally separated into top-trader accounts/positions vs broad accounts where available.

**Required raw data:** timestamp, symbol, long/short account ratio, long/short position ratio, venue, sampling period; optional OI and funding.

**Feasible source types:**
- Local: unavailable.
- Free/API: some exchange public endpoints for global/top trader ratios if approved.
- Free/manual: venue pages/screenshots.
- Paid: normalized positioning/crowding feeds.

**Expected edge / spectacular best-case use:** Detect when a setup is too consensus. Best case: avoid long breakouts when top-trader long ratio is already extreme and funding/OI confirm crowding; identify squeeze potential when shorts are crowded and price reclaims structure.

**Failure mode:** Ratios are exchange-specific, lagged, and not necessarily smart money. Crowded can get more crowded in trends.

**Timeframe fit:** 1h-1d context; weak for sub-hour triggers.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: scoring penalty if breakout occurs into one-sided long crowd; boost if upside reclaim occurs while shorts are crowded and CVD turns up.
- Swarm: filter pullbacks when crowding remains against the trade or when long crowding is extreme after expansion.

**Role:** filter; scoring modifier.

---

### 7. Liquidation cluster / liquidation sweep context

**Definition:** Estimated zones where leveraged positions may be liquidated, plus actual liquidation prints when available. A sweep event occurs when price trades into a cluster and then reclaims/rejects.

**Required raw data:** liquidation orders/prints by side, price, size, timestamp; estimated liquidation heatmap levels if available; local OHLCV high/low for zone touch/reclaim; optional OI/funding.

**Feasible source types:**
- Local: OHLCV can approximate sweeps via `liquidity_sweep_fakeout_proxy`, but not true liquidation clusters.
- Free/manual: public liquidation heatmap screenshots for hypothesis notes.
- Free/API: limited public liquidation streams from some venues if approved; historical often limited.
- Paid: historical liquidation/heatmap data.

**Expected edge / spectacular best-case use:** Turn current wick/sweep proxy into real leverage-flush context. Best case: identify downside liquidation sweeps that reclaim as high-quality Swarm/Pivot continuation entries, and avoid upside breakouts occurring directly into large long-liquidation/short-liquidation magnet exhaustion zones.

**Failure mode:** Heatmaps are estimates, venue-specific, and can become self-fulfilling/changing. Actual liquidation cascades can continue rather than reverse.

**Timeframe fit:** 5m-4h. For current system, aggregate to 1h/4h sweep labels.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: distinguish clean upside breakout from stop-run fakeout; boost breakouts after cleared overhead short-liquidation clusters only if follow-through confirms.
- Swarm: high value for pullback entries after downside liquidation sweep + reclaim + restored CVD.

**Role:** confirmation; filter; exit aid; occasional standalone reversal component.

---

### 8. Order book imbalance and depth skew

**Definition:** Relative bid vs ask depth within defined basis-point bands around midprice, plus imbalance changes over time. Example: `(bid_depth_50bp - ask_depth_50bp) / total_depth_50bp`.

**Required raw data:** timestamped order book snapshots, bids/asks price levels and sizes, midprice, venue, symbol; depth bands; optional update events for persistence/cancellation.

**Feasible source types:**
- Local: unavailable from candles.
- Free/API: live public order book snapshots only; historical snapshots usually unavailable without collecting prospectively or paying.
- Free/manual: one-off screenshots, useful only for qualitative notes.
- Paid: historical L2 books.

**Expected edge / spectacular best-case use:** Execution-quality and near-term support/resistance filter. Best case: avoid buying PivotBreakout into heavy ask wall unless aggressive flow is eating it; confirm Swarm pullback where bid depth replenishes under support.

**Failure mode:** Spoofing/cancelled liquidity; visible book is not full liquidity; books differ across venues; snapshot frequency can miss real conditions.

**Timeframe fit:** Seconds-15m primarily; can be summarized into 1h/4h book-pressure features, but edge decays as timeframe grows.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: confirmation only near trigger; not a 4h standalone signal unless summarized with persistence.
- Swarm: useful as entry refinement around dynamic support but hard to backtest without historical L2.

**Role:** filter; execution/entry aid; scoring modifier only if historical data exists.

---

### 9. Large trade / volume bubble impulse

**Definition:** Detection of unusually large executed trades or volume bursts relative to rolling baseline, separated by aggressive side where possible.

**Required raw data:** trade prints with timestamp, price, size/notional, side/aggressor; rolling baseline by pair/time-of-day; optional candle volume if tick data unavailable.

**Feasible source types:**
- Local: OHLCV volume z-score can approximate volume impulse, but cannot identify individual prints or side.
- Free/API: public recent trades/aggTrades if approved; historical availability limited.
- Free/manual: exchange tape/screenshots for case studies.
- Paid: historical tick feeds.

**Expected edge / spectacular best-case use:** Detect institutional/whale participation or forced flow. Best case: PivotBreakout breakout candle has a volume bubble plus positive delta and closes near high; Swarm pullback reversal starts with a sell-climax bubble that price absorbs.

**Failure mode:** Large trades can be hedges, internalized flow, or exhaustion; one-off bubbles without follow-through often fade.

**Timeframe fit:** 1m-1h, aggregated to 4h as event count/max impulse.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: breakout participation confirmation; avoid if bubble is opposite-side absorption or occurs after overextended expansion.
- Swarm: capitulation/exhaustion marker near EMA/support, especially if followed by reclaim.

**Role:** confirmation; exit aid; possible standalone impulse primitive after testing.

---

### 10. Absorption at support/resistance

**Definition:** Heavy aggressive flow into a level without proportional price progress, implying passive liquidity is absorbing market orders. Bullish absorption: strong sell delta into support but price holds/reclaims. Bearish absorption: strong buy delta into resistance but price stalls/rejects.

**Required raw data:** price near predefined level, trade delta/taker imbalance, volume, high/low/close, optional order book replenishment, repeated tests of level.

**Feasible source types:**
- Local: partial proxy from OHLCV wick/reclaim + high volume near rolling highs/lows/EMA; true absorption requires delta/trades.
- Free/API: public trades plus local levels if approved.
- Free/manual: chart/tape observation.
- Paid: L2/tick datasets.

**Expected edge / spectacular best-case use:** Earlier and cleaner continuation/reversal filter. Best case: Swarm enters pullback continuation after sell absorption at EMA/support; PivotBreakout avoids upside breakouts where buy delta is absorbed at prior high.

**Failure mode:** Absorption can precede either reversal or delayed breakout once passive liquidity is consumed. Without L2, proxies can confuse low momentum with absorption.

**Timeframe fit:** 5m-1h construction, 1h/4h summarized feature. Works around known levels rather than all candles.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: filter failed breakouts where buy pressure is absorbed; confirmation if resistance absorbs sells after breakout/retest.
- Swarm: high-value confirmation for EMA/dynamic-support pullbacks.

**Role:** confirmation; filter; standalone candidate for reversal/continuation entries.

---

### 11. Delta divergence vs price

**Definition:** Divergence between price structure and executed-flow delta/CVD. Bullish example: price makes lower low while CVD makes higher low; bearish example: price makes higher high while CVD makes lower high.

**Required raw data:** CVD or delta series, price swing highs/lows, timestamps, pair; swing detection parameters; optional volume/OI/funding context.

**Feasible source types:**
- Local: not true delta; possible weak proxy using OBV or close-location volume but should be labeled as OHLCV proxy only.
- Free/API: public trades/taker volume if approved.
- Free/manual: charting observation.
- Paid: tick/delta history.

**Expected edge / spectacular best-case use:** Avoid fake breakouts and improve exits. Best case: PivotBreakout exits or down-weights when price makes new high but CVD fails; Swarm enters after bullish delta divergence on pullback.

**Failure mode:** Divergences can persist for long periods and produce early exits in strong trends. Swing definitions are parameter-sensitive.

**Timeframe fit:** 15m-4h; especially useful as 1h/4h confirmation/exit aid.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: fakeout filter and exit aid after extension.
- Swarm: continuation pullback quality signal if bullish divergence forms at dynamic support.

**Role:** filter; exit aid; confirmation.

---

### 12. Perp-spot basis and premium/discount divergence

**Definition:** Difference between perpetual/futures mark price and spot/index price, plus changes in basis. Captures leverage demand, dislocations, and potential mean-reversion/crowding pressure.

**Required raw data:** timestamped spot price, perp mark price, index price, contract symbol, basis percentage, funding; optional OI.

**Feasible source types:**
- Local: possible only if both spot and futures candles are locally stored; likely not currently available.
- Free/API: public spot/perp klines or mark/index price endpoints if approved.
- Free/manual: exchange pages.
- Paid: multi-venue basis datasets.

**Expected edge / spectacular best-case use:** Distinguish healthy spot-led breakouts from leverage-led squeezes. Best case: boost PivotBreakout when spot leads and basis is controlled; down-weight moves where perp premium spikes without spot confirmation.

**Failure mode:** Basis is structurally different in bull/bear regimes; short-lived dislocations can be profitable momentum rather than fade candidates.

**Timeframe fit:** 15m-1d. Good allocator context on 1h/4h.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: filter late leverage-led breakouts; confirmation when spot/perp basis is not stretched.
- Swarm: avoid pullbacks where basis remains euphoric and spot is weak.

**Role:** filter; scoring modifier; exit aid.

---

### 13. Cross-exchange flow divergence

**Definition:** Difference in flow/price behavior across venues, e.g. Binance perp CVD rising while Coinbase spot lags, or spot-leading vs perp-leading moves.

**Required raw data:** synchronized price, volume, taker/delta or trade data across venues; symbol mapping; quote normalization; latency/clock alignment.

**Feasible source types:**
- Local: unavailable unless multi-venue history exists.
- Free/API: public venue endpoints if approved, but historical synchronized backfills are operationally heavy.
- Free/manual: qualitative comparison from charts.
- Paid: normalized multi-exchange data.

**Expected edge / spectacular best-case use:** Identify whether move is broad and real or isolated to leveraged venue. Best case: PivotBreakout only boosts broad spot+perp participation; Swarm avoids exchange-local spikes.

**Failure mode:** Venue microstructure differs; mapping USD/USDT/perp/spot can introduce false divergence; outages and liquidity differences distort readings.

**Timeframe fit:** 5m-4h. More practical as 1h/4h breadth/confirmation score than tick-level signal in current stack.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: broad participation confirmation.
- Swarm: confidence modifier for pullback continuation when leadership is not isolated.

**Role:** confirmation; scoring modifier.

---

### 14. Volume profile / high-volume node acceptance-rejection

**Definition:** Price interaction with historical volume-at-price zones: high-volume nodes (acceptance), low-volume nodes (fast-travel gaps), point of control, value area high/low.

**Required raw data:** OHLCV with enough intrabar granularity to estimate volume at price, or tick/trade prints for accurate profile; rolling/session profile definitions.

**Feasible source types:**
- Local: approximate from local OHLCV, better with lower timeframe candles; no keys required.
- Free/manual: charting tools for visual profile notes.
- Free/API: public historical klines if future approved backfill is needed.
- Paid: tick-based volume profile.

**Expected edge / spectacular best-case use:** Gives structural targets/stops and distinguishes breakout acceptance from rejection. Best case: PivotBreakout buys acceptance above value area/high-volume node and exits near next node; Swarm buys pullback to accepted high-volume support.

**Failure mode:** Candle-derived volume-at-price is approximate; profiles change with lookback; crypto venues fragment volume.

**Timeframe fit:** 1h/4h/daily profile; useful with existing local OHLCV if built conservatively.

**Interaction with PivotBreakout and Swarm:**
- PivotBreakout: confirmation of acceptance above prior value; exit aid near next HVN/resistance.
- Swarm: dynamic support confluence for EMA pullbacks.

**Role:** confirmation; exit aid; scoring modifier; feasible local-first candidate.

---

## Priority recommendation for future stages

### Highest-upside and feasible-first candidates

1. **Volume profile / acceptance-rejection** — can be approximated from local lower-timeframe OHLCV without keys; strong interaction with both PivotBreakout and Swarm.
2. **OHLCV proxy absorption/sweep refinement** — extend existing reclaim/sweep labels using volume z-score and close-location; local-first and directly relevant to replay evidence.
3. **Funding/OI regime design** — high conceptual value, but requires approved public data collection later; keep schema-ready, not backfilled now.
4. **CVD/taker imbalance** — probably the core orderflow edge if good public/historical data is approved later; not local-first.

### Lower immediate feasibility

- Historical order book imbalance, liquidation heatmaps, cross-exchange synchronized flow, and true absorption require historical tick/L2/derivatives datasets. They are powerful, but should stay optional/paid/API-marked until Stage 3 feasibility confirms an approved source.

## Minimal feature shape implied by this taxonomy

Each future orderflow feature should be candle-aligned and auditable:

```text
exchange, symbol, pair, venue_type, timeframe, candle_open_ts, candle_close_ts,
feature_name, feature_value, feature_zscore_or_percentile, feature_direction,
lookback, source_type, source_grain, source_confidence, generated_at, notes
```

Suggested categorical labels for allocator compatibility:

```text
cvd_confirming | cvd_diverging | taker_buy_dominant | taker_sell_dominant |
oi_expanding_with_price | oi_expanding_against_price | oi_contracting |
funding_neutral | funding_crowded_long | funding_crowded_short |
liquidation_sweep_reclaim | liquidation_cascade | book_bid_support | book_ask_resistance |
volume_impulse_confirming | absorption_support | absorption_resistance |
basis_spot_led | basis_perp_led_stretched | profile_acceptance | profile_rejection
```

## Research boundaries carried forward

- Do not use orderflow labels to place trades.
- Do not start exchange/API collection without explicit approval.
- Do not invent `final_score` rows for PivotBreakout, Swarm, or new orderflow prims.
- Treat orderflow as evidence to be replayed/backtested through the existing Freqtrade + primitive scoring system.
- For the spectacular version: market-state allocator says a strategy is eligible, orderflow confirms participation quality, then the locked score layer ranks/promotes only after evidence accumulates.
