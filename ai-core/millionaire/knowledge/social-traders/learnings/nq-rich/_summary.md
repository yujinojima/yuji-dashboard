# Summary — @nq.rich / RICHK0J Prim Extraction

**Mining date:** 2026-04-24
**Status:** Complete (low-attribution-confidence pass)

## Counts

| Metric | Value |
|---|---|
| Videos analysed (long-form) | 0 — none discoverable in this pass |
| Captions / reels analysed | 0 — Instagram render not parseable through WebFetch |
| Landing-page artefacts analysed | 1 (richk0j.com) |
| Web search queries executed | 9 |
| Prims extracted | **6** |

## Prims extracted

| # | Slug | Tier | Verdict | Attribution confidence |
|---|---|---|---|---|
| 1 | liquidity-sweep-ny-open-reversal | intermediate | WATCH | LOW |
| 2 | fair-value-gap-retracement-entry | intermediate | **SHIP** | LOW |
| 3 | order-block-retest-continuation | intermediate | WATCH | LOW |
| 4 | ny-open-killzone-session-bias | intermediate | WATCH (NQ) / DROP (crypto) | MEDIUM |
| 5 | prop-firm-eval-survival-risk-rules | intermediate | **SHIP** | MEDIUM-HIGH |
| 6 | market-structure-shift-entry-trigger | intermediate | WATCH | LOW-MEDIUM |

## Most-promising prim
**`prop-firm-eval-survival-risk-rules`** — it's the prim with the highest attribution confidence (the marketing concretely sells it), the strongest mechanism (deterministic capital-preservation arithmetic), the cleanest cross-venue port (the underlying logic transfers verbatim to self-funded crypto), and zero backtest blocker (it's a risk overlay that can only improve survival probability given positive entry expectancy).

Runner-up: **`fair-value-gap-retracement-entry`** — already academically anchored via the freqtrade FVG intermediate prim (Stoll 1978, Hasbrouck 1991, Hendershott & Menkveld 2014), so the NQ version is a port rather than a discovery.

## Originality

**Zero original technique.** Every prim above is part of the ICT (Inner Circle Trader, Michael Huddleston 2010+) and SMC (Smart Money Concepts) canon. The trader's contribution is *packaging and instruction*, not invention. Specifically:
- Liquidity sweep — ICT killzone + sweep, taught universally across the cohort.
- FVG — original ICT terminology; widely re-implemented in TradingView and Python (joshyattridge/smart-money-concepts).
- Order block — original ICT terminology.
- NY-open killzone — original ICT terminology.
- Market structure shift / CHoCH — original ICT terminology.
- Prop-firm eval rules — industry-standard risk arithmetic, not unique to him.

The honest verdict: he is recycling the ICT canon, repackaged for the NQ-funded-trader cohort. This does not invalidate the techniques — ICT concepts are supported by decades of dealer-inventory and price-pressure microstructure literature (Stoll 1978, Hasbrouck 1991, Hendershott & Menkveld 2014, Foster & Viswanathan 1990) — but it confirms the original `_executive-decisions.md` reject-as-copy-source verdict.

## Cross-applicability to Hyperliquid (Director's first-trade vertical)

| Prim | Hyperliquid fit | Action |
|---|---|---|
| FVG retracement | **Strong** — academic anchor is dealer-inventory; Hyperliquid has both HLP and external MMs | Port to `millionaire/crypto/prims/intermediate/fair-value-gap-retracement-hyperliquid.md` |
| Capital preservation overlay (re-framed eval rules) | **Strong** — generic logic, transfers verbatim | Port to `millionaire/crypto/prims/intermediate/capital-preservation-overlay.md` |
| Liquidity sweep reversal | **Already shipped** as freqtrade intermediate prim with crypto regime gating | No action — use existing |
| Market structure shift | **Moderate** — viable on HYPE 15m–4h with re-fit swing detection | Lower priority |
| Order block retest | **Weak** — high overfit risk, weakest academic anchor | Drop for first cohort |
| NY-open killzone | **Drop** — equity-session liquidity concentration doesn't exist 24/7 in crypto | Build a crypto-native session prim instead |

## Promotion recommendations

**Immediate (this cycle):**
1. Promote `prop-firm-eval-survival-risk-rules` re-framed as `capital-preservation-overlay.md` to `millionaire/crypto/prims/intermediate/`. Apply to all live Hyperliquid trades immediately — risk overlay only, no new entry logic required.
2. Schedule the Hyperliquid FVG port (`fair-value-gap-retracement-hyperliquid.md`) using the existing freqtrade intermediate FVG prim as the base. Run the frequency scan on HYPE/BTC/ETH 1h–4h before backtest.

**Next cycle:**
3. NQ frequency scan for `liquidity-sweep-ny-open-reversal` on NQ 1m 2024–2026; if viable, promote to `millionaire/equities/prims/intermediate/`.
4. Build the crypto-native session-bias prim to replace the NY-open killzone — using on-chain activity timing and CEX-volume-profile inflections, not equity hours.

**Backlog:**
5. `market-structure-shift-entry-trigger` — backtest on NQ first; if WR >= 55%, port to crypto.
6. `order-block-retest-continuation` — only if FVG and sweep prove insufficient signal volume in production.

## Net assessment

This trader was correctly rejected as a copy-source. His public surface is too thin to copy from directly, his marketing oversells, and his techniques are entirely derivative of the ICT canon. **However, the extraction was still net-positive**: it surfaced the prop-firm eval-survival overlay (high-immediacy, deterministic value) and reinforced the FVG + liquidity-sweep + MSS triad as the priority intermediate prims for the Hyperliquid vertical. The freqtrade implementations of FVG and liquidity-sweep already exist at intermediate tier with academic anchoring; the NQ work here is mostly a confirmation of where to look next, not a new direction.
