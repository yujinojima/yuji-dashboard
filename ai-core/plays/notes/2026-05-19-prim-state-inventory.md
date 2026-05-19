# Prim inventory + market-state hypothesis map — 2026-05-19

- Play: `ai-core/plays/2026-05-19-market-state-prim-allocation.md`
- Stage: 1 only
- Scope inspected: `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md`, `ai-core/tradepractice/charter.md`, `data/primitive_scores.csv`, crypto/Freqtrade prim docs, `freqtrade/user_data/strategies/YujiResearchStrategies.py`, local data inventory/freshness notes, and recent local backtest/play outputs.
- Safety: no network downloads, no config/env dumps, no live container touches.

## Promotion / ranking layer — do not replace

This inventory does **not** create a new promotion model. The locked TradePractice weighted score remains the score-driven control layer:

```text
final_score =  0.55 * profit_n
             + 0.15 * ddq_n
             + 0.10 * sharpe_n
             + 0.10 * profit_factor_n
             + 0.10 * trades_per_month_n
```

Score buckets from the charter / CSV control layer:

| Score / state | Bucket | Default mode |
|---|---|---|
| null | UNSCORED | TEST |
| 0 | REJECT | FALSIFY |
| 0 < score < 0.45 | WEAK | FALSIFY or REFINE |
| 0.45 ≤ score ≤ 0.65 | MARGINAL | TEST or REFINE |
| score > 0.65, confidence < 0.5 | STRONG_LOW_CONF | TEST |
| score > 0.65, confidence ≥ 0.5 | STRONG_HIGH_CONF | PROMOTE candidate |

Exit diagnostics (`mfe_capture_pct`, `premature_exit_pct`, `missed_continuation_pct`, `mfe_pct`, `force_exit_refine`) remain separate and are not blended into `final_score`.

## Local data reality for testability

Existing local Binance data is the best immediate validation layer:

- Binance `4h`: `BTC/USDT`, `ETH/USDT`, `SOL/USDT` from 2022-01-01 to 2026-04-08/21, zero internal gaps in the freshness report; usable now for state-conditioned tests.
- Binance `1h`: `BTC/USDT`, `ETH/USDT` from 2020-01-01 to 2026-04-09; ADA/AVAX/DOGE/LINK/SOL/XRP from 2025-01-01 to 2026-04-21; usable for shorter, broader cross-section tests.
- Binance `15m`: broad 2020/2021→2025/2026 coverage but with known gap counts; usable for exploratory intraday/liquidity labels with gap caveats.
- Kraken `1h`: configured dry-run set exists but only ~2026-03-10 to 2026-04-09; too short for high-confidence walk-forward.
- Duplicate/suspect data dir is byte-identical to canonical, so no blocker from duplicate divergence.

## Researched prims from `data/primitive_scores.csv`

These are the researched/control-layer primitives. They are **not** the same thing as implemented Freqtrade strategy classes.

| Prim | Tier | Score bucket | Score | Matched strategy in CSV | Likely market-state labels | Local Binance testable now? | Notes / blockers |
|---|---:|---:|---:|---|---|---|---|
| `rsi-oversold-mean-reversion` | sophisticated | WEAK | 0.0967 | `YujiVWAPMeanReversionStrategy` | range / mean-reversion; volatility expansion after selloff; reclaim from oversold; BTC-led risk-off bounce where relevant | **Blocked as implemented** | CSV match points to strategy class not present in current `freqtrade/user_data/strategies`; prior score says weak and last mode `FALSIFY(KILL)`. Could be re-tested only if strategy source is restored or mapped to a current RSI reclaim class. |
| `vwap-deviation-mean-reversion` | sophisticated | WEAK | 0.0967 | `YujiVWAPMeanReversionStrategy` | range; VWAP/deviation reclaim; volatility expansion fade; liquidity fakeout/reclaim proxy | **Blocked as implemented** | Same missing current class; prior evidence weak. Do not promote. |
| `cointegration-residual-reversion` | sophisticated | WEAK | 0.3121 | `YujiCointegrationResidualReversionStrategy` | range / pair residual mean-reversion; relative strength divergence; BTC/ETH/SOL correlation spread | **Blocked as implemented** | Matched class absent from current strategy file. Needs strategy source plus pair-spread feature harness before local retest. |
| `volume-clock-informed-trading` | sophisticated | UNSCORED | null | — | intraday session asymmetry; volume anomaly; liquidity expansion/compression | **Partially testable** | OHLCV volume and timestamp are local; no full strategy exists. Can label sessions/volume clock on Binance data, but needs implementation for Freqtrade backtest. |
| `lopez-de-prado-meta-labelling` | sophisticated | UNSCORED | null | — | meta-filter across trend/range/volatility/correlation labels | **Blocked** | Requires base event labels and outcome labels; should come after state labeller and trade/event dataset. |
| `mtf-momentum-alignment` | sophisticated | UNSCORED | null | — | trend; relative strength; BTC-led/correlation; reclaim continuation | **Testable with current implementation proxy** | Current `YujiFluidStrategy`, `YujiSwarmStrategy`, and `YujiLorentzianKNNStrategy` express versions of EMA/momentum alignment. Needs CSV token mapping if adopted. |
| `intraday-session-asymmetry-regime` | sophisticated | UNSCORED | null | — | session/time-of-day; volatility expansion/compression; volume anomaly | **Partially testable** | Binance `1h`/`15m` can test session labels offline; no current dedicated strategy. |
| `bollinger-squeeze-breakout` | sophisticated | UNSCORED | null | — | volatility compression → expansion; breakout/reclaim; trend/range transition | **Testable with implementation needed** | Local OHLCV sufficient to compute bands/squeeze; no current class. Good Stage 2/3 candidate if implemented later. |
| `bullish-rsi-divergence` | sophisticated | UNSCORED | null | — | range/reversal; liquidity sweep/fakeout proxy; reclaim; vol expansion after selloff | **Partially testable** | Current `YujiBriefRsiReclaimStrategy` is RSI-band/reclaim, not true divergence. Needs divergence detector for clean test. |
| `cross-pair-correlation-regime` | sophisticated | UNSCORED | null | — | BTC-led/correlation; relative strength; regime dispersion | **Testable as labeller** | Local Binance BTC/ETH/SOL 4h and wider 1h cross-section are enough for correlation labels; no dedicated trading strategy yet. |
| `ema-pullback-dynamic-support` | sophisticated | UNSCORED | null | — | trend; reclaim/pullback; volatility compression in trend; relative strength | **Testable with current implementation proxy** | `YujiSwarmStrategy` is close: trend-aligned EMA stack plus EMA20 pullback reclaim. |
| `spread-compression-informed-exhaustion` | naive | UNSCORED | null | — | volatility/spread compression; exhaustion; fakeout/reversal | **Partially blocked** | OHLCV range can proxy spread compression, but real spread/orderbook data is not local in the inspected Binance OHLCV layer. |
| `realized-skewness-regime-signal` | naive | UNSCORED | null | — | volatility expansion; asymmetric tails; reversal/continuation after skew shock | **Testable as labeller** | OHLCV returns are sufficient for realized skewness labels; no dedicated strategy. |
| `liquidity-sweep-reversal` | sophisticated | UNSCORED | null | — | liquidity sweep/fakeout proxy; reclaim; range reversal; vol expansion | **Testable with current implementation proxy** | `YujiSmartMoneyStrategy` is explicitly prior-20-low sweep + reclaim, though recent Kraken 1h test produced zero trades due strict filters. |
| `kyle-lambda-impact-regime` | intermediate | UNSCORED | null | — | liquidity/impact; volatility expansion; volume anomaly | **Partially blocked** | Can approximate impact with candle return / volume, but true Kyle lambda wants higher quality trade/orderbook data. |
| `btc-dominance-regime-signal` | sophisticated | UNSCORED | null | — | BTC-led/correlation; relative strength vs BTC; risk-on/risk-off | **Partially blocked** | BTC/USDT relative strength/correlation is local; true BTC dominance requires external market-cap data not present locally. |
| `funding-rate-crowding-reversal` / `funding-rate-serial-correlation-signal` | sophisticated/intermediate | UNSCORED | null | — | crowded carry; reversal; liquidity/fakeout; BTC-led perp regime | **Blocked** | Requires funding/OI/perp data; not in inspected local OHLCV. |
| `oi-price-divergence-signal` / `perp-spot-basis-divergence` / `cross-exchange-funding-divergence-signal` | sophisticated | UNSCORED | null | — | derivatives divergence; squeeze/flush; fakeout/reclaim | **Blocked** | Needs OI/funding/basis/cross-exchange data, not local OHLCV. |
| `exchange-netflow-regime-signal`, `cdd-dormancy-flow-regime`, `miner-supply-profitability-regime`, `on-chain-supply-dynamics-regime` | sophisticated | UNSCORED | null | — | on-chain flow/supply stress; BTC-led macro regime | **Blocked** | Requires on-chain/external datasets. |
| `order-book-depth-imbalance`, `iceberg-absorption-detection`, `cvd-executed-flow-imbalance`, `taker-flow-streak-momentum-signal` | naive/sophisticated | UNSCORED | null | — | microstructure liquidity; sweep/fakeout; volume/flow anomaly | **Mostly blocked** | Kraken trade feather files exist, but Binance OHLCV-only local layer cannot test true order-book/CVD/taker-flow without reconstruction/data parser. |
| `options-*`, `dealer-gamma-exposure-regime-signal` | naive/sophisticated | UNSCORED | null | — | options IV/skew/gamma vol compression/expansion | **Blocked** | Requires options chain/gamma/skew data. |
| `stablecoin-*`, `ethena-usde-negative-funding-regime`, `dxy-dollar-strength-regime`, `btc-etf-institutional-flow`, `token-vesting-unlock-signal`, `hyperliquid-top-wallet-copy-signal`, `agent-behavior-reaction`, `rmt-complexity-gap-regime`, `capitulation-exhaustion-reversal`, `fair-value-gap-price-discovery`, `long-short-ratio-contrarian`, `hidden-bullish-rsi-divergence`, `realized-volatility-term-structure` | mixed | mostly UNSCORED | null | — | varied macro/on-chain/flow/reversal/volatility states | **Mixed** | OHLCV-only labels can approximate some price/volatility/reclaim pieces, but each needs either external data or an implemented strategy before Freqtrade validation. |

## Implemented Freqtrade strategies currently present

Only one strategy file is present: `freqtrade/user_data/strategies/YujiResearchStrategies.py`. These are implemented classes and can be backtested locally, but most are **not currently matched in `primitive_scores.csv`**.

| Implemented strategy | Timeframe | Strategy thesis | Likely market-state labels | Existing local evidence | Local Binance testable now? | Candidate prim mapping |
|---|---:|---|---|---|---|---|
| `YujiFluidStrategy` | 1h | EMA20 crossing EMA50 with price above EMA200, positive EMA200 slope, RSI 45–68, volume participation. | trend; reclaim/continuation; relative strength; BTC-led if applied to alts during BTC trend | Recent Kraken 1h 2026-03-20→2026-04-01 exported-trades test: 0 trades; diagnosis found sparse EMA cross and trend filter conflict. | **Yes on Binance 1h** for BTC/ETH and 2025+ alt set; not ideal on Binance 4h because class timeframe is 1h. | `mtf-momentum-alignment`, maybe `ema-pullback-dynamic-support` after mapping. |
| `YujiSmartMoneyStrategy` | 1h | Prior-20-low liquidity sweep + close reclaim, above EMA50, green candle, RSI 35–62, volume participation. | liquidity sweep/fakeout proxy; reclaim; range-to-trend reversal; volatility expansion | Recent Kraken 1h same window: 0 trades; diagnosis found reclaim usually happened below EMA50, so strict trend confirmation killed entries. | **Yes on Binance 1h**; also inspect 15m with gap caveats if adapted. | `liquidity-sweep-reversal`. |
| `YujiBriefRsiReclaimStrategy` | 1h | RSI-band bullish candle / low ATR% reclaim hypothesis from TradingView brief. | range/reclaim; volatility compression filter; weak relative-strength proxy via RSI | Recent Kraken 1h tests: 76 trades with -2.07% total in one window; 36 trades with -0.11% total in shorter window. | **Yes on Binance 1h**; likely useful as a quick falsification/control, not promotion. | `bullish-rsi-divergence` only as loose proxy; better as separate RSI-reclaim candidate if added to CSV. |
| `YujiSwarmStrategy` | 1h | EMA20 > EMA50 > EMA200 trend stack plus EMA20 pullback reclaim, RSI 48–66, volume > SMA, low range%. | trend; pullback reclaim; volatility compression in trend; relative strength | Recent Kraken 1h 2026-03-20→2026-03-25: 0 trades, likely strict conjunction/short sample. | **Yes on Binance 1h**; strong Stage 3 candidate because it directly maps to deterministic state labels. | `ema-pullback-dynamic-support`, `mtf-momentum-alignment`. |
| `YujiLorentzianKNNStrategy` | 4h | Lorentzian k-NN classifier over RSI/CCI/ADX/WaveTrend/returns, filtered by EMA trend and ADX. | trend; relative strength/momentum; volatility expansion if ADX rising; BTC-led/correlation can be overlaid | Recent Binance 4h walk windows exist in backtest artifacts, but not represented in CSV; needs aggregation into score builder if selected. | **Yes on Binance 4h** for BTC/ETH/SOL, directly matches usable local 4h data. | `lopez-de-prado-meta-labelling`? no; better separate `ml-lorentzian-knn-classifier` researched doc exists outside current CSV. |
| `YujiPivotBreakoutStrategy` | 4h | Confirmed structural pivot-high breakout above EMA200/slope with volume and bounded pivot range. | volatility compression → expansion; breakout/reclaim; trend continuation; relative strength; BTC-led overlay | Recent Binance 4h walk windows show nonzero trades. Examples: full-ish 2025 window had 39 trades, +1.15% total, PF 1.44; rolling windows ranged from negative to positive and need formal score aggregation. | **Yes on Binance 4h** for BTC/ETH/SOL; this is the most immediately testable implemented breakout/state candidate. | `bollinger-squeeze-breakout` is only a loose vol-expansion cousin; better map to `structural-pivot-breakout` if added to control CSV. |

## Top testable candidates now

1. **`YujiPivotBreakoutStrategy` / structural breakout state**
   - Pros: implemented, 4h, uses local Binance 4h data with zero internal gaps for BTC/ETH/SOL, already produces trades in recent backtests.
   - State hypothesis: works best in trend + volatility expansion after compression + reclaim/breakout states; should fail in range/chop and BTC-led risk-off breakdowns.
   - Caveat: not currently represented in `primitive_scores.csv`; Stage 2/3 should not invent promotion rules, only map/test and later feed score-builder workflow.

2. **`YujiSwarmStrategy` / EMA pullback dynamic support**
   - Pros: implemented state-clean logic: trend stack, pullback reclaim, low range%, volume confirmation.
   - State hypothesis: should work in orderly trends / volatility compression within trend, not in broad ranges or sharp expansion flushes.
   - Caveat: recent short Kraken window had 0 trades; Binance 1h cross-section is needed before deciding if signal is simply too strict.

3. **`YujiSmartMoneyStrategy` / liquidity sweep reversal**
   - Pros: directly tests liquidity sweep/fakeout + reclaim proxy using OHLCV only.
   - State hypothesis: should work in range/reversal or post-sweep reclaim states, fail when sweeps are bearish continuation below EMA50.
   - Caveat: recent diagnosis showed the above-EMA50 requirement blocks most sweep events; good falsification/refinement candidate, not promotion.

4. **`cross-pair-correlation-regime` and `mtf-momentum-alignment` as labeller-first researched prims**
   - Pros: no external data required for initial labels; BTC/ETH/SOL 4h plus wider Binance 1h data can compute BTC-led/correlation and relative strength context.
   - Caveat: no dedicated strategy class; Stage 2 should label, Stage 3 should map to implemented strategies instead of treating labels as strategies.

## Blocked / do-not-test-now buckets

- **External derivatives needed:** funding, OI, basis, long/short ratio, options IV/skew/gamma.
- **External on-chain/macro needed:** exchange netflow, CDD/dormancy, miner supply, stablecoin supply/depeg, DXY, ETF flows, token unlocks.
- **True microstructure needed:** order book depth, iceberg absorption, true CVD/taker-flow. Kraken trade feathers may help later, but this stage did not build a parser and Binance local data is OHLCV-first.
- **Missing historical strategy source:** CSV-matched `YujiVWAPMeanReversionStrategy` and `YujiCointegrationResidualReversionStrategy` are not present in current implemented strategy files, so their WEAK scores are historical/control-layer evidence, not currently executable classes.

## Recommended Stage 2 direction

Design deterministic OHLCV-derived labels first, using local Binance data:

- trend/range: EMA stack/slope + ADX-like proxy.
- volatility compression/expansion: ATR%, rolling range%, Bollinger width or realized-vol percentile.
- relative strength: pair return vs BTC and/or ETH over rolling windows.
- liquidity sweep/fakeout proxy: low/high breach then close reclaim/failure versus rolling extrema.
- reclaim/breakdown: close crossing EMA/pivot/rolling level after prior violation.
- BTC-led/correlation: rolling correlation/beta to BTC, plus dispersion labels.

These labels should feed the existing Freqtrade/walk-forward + `primitive_scores.csv` workflow. They are context features and test stratifiers, not a new promotion gate.
