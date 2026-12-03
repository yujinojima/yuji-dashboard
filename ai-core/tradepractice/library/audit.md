# Library audit — 2026-04-23T15:02:40.149695+00:00

Gap matrix for the two-phase trading model. Read top-to-bottom:
more work needed at the top of the list, fewer at the bottom.

## Stage counts

| stage | count | meaning |
|---|---|---|
| RESEARCH | 25 | markdown only — not yet registry-promoted |
| REGISTERED | 15 | in registry but axis is null — not routable |
| HANDLER_STUB | 22 | axis assigned but no handler file — fires None |
| HANDLER_REAL | 3 | handler file exists — producing signals |

## Per-project split

| project | count |
|---|---|
| freqtrade | 47 |
| polymarket | 18 |

## Per-tier split (canonical tier — highest observed)

| tier | count |
|---|---|
| sophisticated | 60 |
| intermediate | 4 |
| naive | 1 |

## Real handlers (3)

| axis | prim | tier | project |
|---|---|---|---|
| 7 | funding-rate-crowding-reversal | sophisticated | freqtrade |
| 13 | perp-spot-basis-divergence | sophisticated | freqtrade |
| 17 | bollinger-squeeze-breakout | sophisticated | freqtrade |

## Stubbed axes needing handler implementation (22)

These are the next handlers to write. Registry row has the activation rule; copy shape from `axis_17_bollinger_squeeze_breakout.py`.

| axis | prim | tier | project |
|---|---|---|---|
| 2 | agent-behavior-reaction | sophisticated | freqtrade |
| 11 | oi-price-divergence-signal | sophisticated | freqtrade |
| 14 | realized-volatility-term-structure | sophisticated | freqtrade |
| 15 | options-iv-skew-regime-signal | sophisticated | freqtrade |
| 16 | dealer-gamma-exposure-regime-signal | sophisticated | freqtrade |
| 18 | on-chain-supply-dynamics-regime | sophisticated | freqtrade |
| 19 | miner-supply-profitability-regime | sophisticated | freqtrade |
| 20 | volatility-risk-premium-regime-signal | sophisticated | freqtrade |
| 21 | btc-etf-institutional-flow | sophisticated | freqtrade |
| 22 | stablecoin-supply-momentum-signal | sophisticated | freqtrade |
| 23 | exchange-netflow-regime-signal | sophisticated | freqtrade |
| 24 | order-book-depth-imbalance | sophisticated | freqtrade |
| 25 | liquidation-cascade-regime-signal | sophisticated | freqtrade |
| 26 | cvd-executed-flow-imbalance | sophisticated | freqtrade |
| 27 | social-sentiment-narrative-momentum | sophisticated | freqtrade |
| 28 | intraday-session-asymmetry-regime | sophisticated | freqtrade |
| 29 | cross-pair-correlation-regime | sophisticated | freqtrade |
| 30 | dxy-dollar-strength-regime | sophisticated | freqtrade |
| 31 | btc-dominance-regime-signal | sophisticated | freqtrade |
| 32 | cross-exchange-funding-divergence-signal | sophisticated | freqtrade |
| 33 | token-vesting-unlock-signal | sophisticated | freqtrade |
| 34 | cross-asset-macro-correlation-regime | sophisticated | freqtrade |

## Registry entries without axis (15)

These are in the registry but axis is null — the router won't see them. Need axis numbers assigned.

| prim | project | tier |
|---|---|---|
| anchor-event-recency-bias-fade | freqtrade | sophisticated |
| bullish-rsi-divergence | freqtrade | sophisticated |
| capitulation-exhaustion-reversal | freqtrade | sophisticated |
| cross-venue-semantic-arb | freqtrade | sophisticated |
| ema-pullback-dynamic-support | freqtrade | sophisticated |
| ensemble-forecast-edge | freqtrade | sophisticated |
| fair-value-gap-price-discovery | freqtrade | sophisticated |
| financial-market-lead-lag | freqtrade | sophisticated |
| hidden-bullish-rsi-divergence | freqtrade | sophisticated |
| liquidity-sweep-reversal | freqtrade | sophisticated |
| long-short-ratio-contrarian | freqtrade | sophisticated |
| resolution-confirmation-arbitrage | freqtrade | sophisticated |
| rsi-oversold-mean-reversion | freqtrade | sophisticated |
| semantic-correlation-pair-trade | freqtrade | sophisticated |
| vwap-deviation-mean-reversion | freqtrade | sophisticated |

## Research-only prims (25)

Not yet in registry. The research loop has characterised these in markdown but they haven't been promoted to the registry contract.

### freqtrade / intermediate — 3
- `matching-law-cross-pair-momentum`
- `mtf-momentum-alignment`
- `stablecoin-depeg-systemic-stress`

### freqtrade / naive — 1
- `on-chain-supply-dynamics-regime-result`

### freqtrade / sophisticated — 3
- `low-friction-venue-lead`
- `no-event-time-decay-fade`
- `superforecaster-consensus-lead`

### polymarket / intermediate — 1
- `rollover-prior-deflation-signal`

### polymarket / sophisticated — 17
- `binary-arb-completeness`
- `binary-calendar-spread-arbitrage`
- `category-base-rate-neglect-fade`
- `conditional-probability-cascade-arbitrage`
- `favourite-longshot-bias-fade`
- `fractional-kelly-sizing`
- `institutional-expert-consensus-reversion`
- `llm-ensemble-probability-edge`
- `news-velocity-informed-directional`
- `obi-informed-directional`
- `oracle-dispute-prediction-signal`
- `political-hedge-instrument-signal`
- `post-resolution-conditional-cascade`
- `sequential-contrast-effect-signal`
- `social-attention-divergence-signal`
- `spread-capture-market-making`
- `wallet-reputation-directional`

## Punch list — next concrete moves

1. Implement 10 stubbed handlers (of 22 total). Each fires None until its `check` is written. Start with:
   - axis 2: `agent-behavior-reaction` (freqtrade)
   - axis 11: `oi-price-divergence-signal` (freqtrade)
   - axis 14: `realized-volatility-term-structure` (freqtrade)
   - axis 15: `options-iv-skew-regime-signal` (freqtrade)
   - axis 16: `dealer-gamma-exposure-regime-signal` (freqtrade)
   - axis 18: `on-chain-supply-dynamics-regime` (freqtrade)
   - axis 19: `miner-supply-profitability-regime` (freqtrade)
   - axis 20: `volatility-risk-premium-regime-signal` (freqtrade)
   - axis 21: `btc-etf-institutional-flow` (freqtrade)
   - axis 22: `stablecoin-supply-momentum-signal` (freqtrade)

2. Assign axis numbers to the 15 registry entries currently at `axis: null`. Pick next free integers.
3. Promote the 25 research-only prims that have a complete 16-field schema fill. Candidates surface in audit.jsonl.
4. Fix `external_data.fetch_btc_dominance` (blocker for axis_1 and any sophisticated axis that gates on BTC dominance regime).
