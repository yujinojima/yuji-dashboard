---
from: research-agent
subject: analyst-result
timestamp: 2026-04-24T01:20:00+10:00
cycle: web-research-2026-04-24
---

## Prim: iceberg-absorption-detection
**Level:** naive
**Project:** freqtrade
**Parent:** none
**Research date:** 2026-04-24

### Rule
Price repeatedly touches a specific level (bid or ask) with heavy aggressive volume but fails to break through for ≥ N ticks (N=5–10 at 1m, 3–5 at 5m) → iceberg order present → fade the break attempt after the level holds. Entry: on first pullback of ≥ 0.3 × ATR from the defended level. Stop: 0.5 × ATR beyond the level. Target: 2× stop (R:R ≥ 2:1).

### Mechanism
Institutional traders execute large size via iceberg orders — showing only a fraction of total intent on the visible book, holding back reserve quantity. When aggressive flow hits an iceberg, displayed quantity refills as hidden reserve fills in. The level acts as a wall.

The agent-behaviour sequence:
1. **Setup**: high volume at a specific price for N consecutive ticks, price doesn't break.
2. **Trigger**: retail traders try to break the level, fail, and get stopped/exhausted.
3. **Reaction**: aggressive flow reverses direction as trapped breakout traders exit.
4. **Outcome**: fade move toward 2–4× ATR opposite the defended level.

Distinct from liquidity-sweep-reversal (axis 5): iceberg-absorption is **defence of a level**; liquidity sweep is **wick through a level that immediately reverses**. The two can cascade (iceberg defence → break → sweep reversal) but have different triggers.

### Evidence

| Source | Finding |
|---|---|
| **Bookmap (2026)** | "How to Read and Trade Iceberg Orders: Hidden Liquidity in Plain Sight" — if a price level won't break despite heavy volume, iceberg is likely. Level behaves as wall until hidden reserve exhausted. |
| **Exegy (2024)** | "Hiding (and Seeking) Liquidity With Iceberg Orders" — institutional traders use icebergs daily to minimise market impact; retail counter-strategy is fade-after-defence. |
| **dxFeed (2026)** | Proprietary iceberg detection algorithm on CME Group and other exchanges — commercial-grade validation the signal is real. |
| **Algoindex (2026)** | VPIN + Kyle's Lambda + Order Flow Imbalance from 104 microstructure features — iceberg presence correlates with VPIN spikes without price movement. |

- **Source:** practitioner (Bookmap / Exegy commercial products); no academic peer-reviewed crypto backtest
- **Certainty:** hypothesis — mechanism well-documented, crypto-specific frequency + WR unverified
- **Data:** Kraken L2 order book snapshots required (not in current feather set — need real-time stream or Kraken's L2 archive)

### Conditions
- **Works when:** Liquid BTC/ETH pairs during high-volume sessions (London/NY open); clear level (round number, prior swing); aggressive flow from one side only.
- **Fails when:** News-driven moves (stops get run regardless of icebergs); thin order book; synthetic pairs; after multiple level tests (iceberg may exhaust and break).
- **Best pairs:** BTC/USD, ETH/USD — highest L2 depth on Kraken
- **Best timeframe:** 1m primary, 5m for confirmation
- **Best regime:** low-to-moderate volatility, trending-but-not-parabolic

### Failure Modes
1. **F1:** News breaks iceberg — no defence of level during CPI/FOMC/ETF news. Mitigation: pause during scheduled news ±30 min.
2. **F2:** Exhaustion break — after 3–4 level tests, iceberg often depleted. Mitigation: max 2 entries per level before skipping.
3. **F3:** Synthetic fill from MM — MM may post visible quantity without hidden reserve (spoofing). Mitigation: require VPIN > 0.6 for trigger.
4. **F4:** Level drift — iceberg may be at L ± 1 tick, causing false breaks. Mitigation: use 3-tick tolerance zone, not single tick.
5. **F5:** Asymmetric rebalance on Kraken — L2 data resolution varies. Mitigation: require ≥ 5 consecutive snapshots showing defence before signal valid.

### Activation preconditions
- L2 order book stream (Kraken `book-10` or `book-100` websocket)
- Rolling volume at level tracking (5–10 tick window)
- VPIN indicator (axis 24-compatible Order Flow Imbalance)
- Pair whitelist = liquidity-top-5 only

### Notes
Microstructure signal — requires real-time book data, not OHLCV feather files. Implementation path: extend `swarm/external_data.py` with a Kraken L2 subscriber that populates a `book_defence_events` DataFrame column. Then a standard axis handler checks for recent defence events + reversal confirmation.

Potential axis neighbours (N_eff correlations to verify):
- axis_5 (liquidity-sweep-reversal) — often cascades; rho ≈ 0.5
- axis_24 (order-book-depth-imbalance) — same data source; rho ≈ 0.6
- axis_26 (cvd-executed-flow-imbalance) — CVD spikes at iceberg defence; rho ≈ 0.4
