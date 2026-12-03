# Handler stubs — pending review

Generated 21 handler scaffolds for registry axes
that don't yet have an implementation in
`freqtrade/user_data/strategies/swarm/handlers/`.

Each stub is already ~70% of a real handler:
- Module docstring with activation summary + tiers from the registry
- `REQUIRED_INDICATORS` frozenset
- `check()` boilerplate with the same signature as live handlers
- Clear `TODO` markers for the conditional logic

## Merge workflow

1. Pick a stub that has known-working required indicators upstream.
2. Translate the activation summary + tiers into the `check()` body.
3. `mv ai-core/tradepractice/library/handler_stubs/axis_N_*.py \
     freqtrade/user_data/strategies/swarm/handlers/`
4. Register it in `handlers/__init__.py` (add import + HANDLERS entry).
5. Re-run `python3 ai-core/tradepractice/library/audit.py` — the axis
   should shift from `HANDLER_STUB` to `HANDLER_REAL`.

## Generated stubs

- `axis_2_agent_behavior_reaction.py`
- `axis_11_oi_price_divergence_signal.py`
- `axis_14_realized_volatility_term_structure.py`
- `axis_15_options_iv_skew_regime_signal.py`
- `axis_16_dealer_gamma_exposure_regime_signal.py`
- `axis_18_on_chain_supply_dynamics_regime.py`
- `axis_19_miner_supply_profitability_regime.py`
- `axis_20_volatility_risk_premium_regime_signal.py`
- `axis_21_btc_etf_institutional_flow.py`
- `axis_22_stablecoin_supply_momentum_signal.py`
- `axis_23_exchange_netflow_regime_signal.py`
- `axis_24_order_book_depth_imbalance.py`
- `axis_25_liquidation_cascade_regime_signal.py`
- `axis_26_cvd_executed_flow_imbalance.py`
- `axis_27_social_sentiment_narrative_momentum.py`
- `axis_28_intraday_session_asymmetry_regime.py`
- `axis_29_cross_pair_correlation_regime.py`
- `axis_30_dxy_dollar_strength_regime.py`
- `axis_31_btc_dominance_regime_signal.py`
- `axis_32_cross_exchange_funding_divergence_signal.py`
- `axis_33_token_vesting_unlock_signal.py`
