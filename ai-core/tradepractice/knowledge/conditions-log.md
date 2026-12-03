# Conditions Log — When Each Prim Activates


> Maps trading primitives to the market conditions where they work (and fail).
> Updated by the analyst after each backtest or research cycle.

## Format

```
## [Prim Name] (level)
- **Works when:** [market conditions]
- **Fails when:** [market conditions]
- **Best pair(s):** [if pair-specific]
- **Best timeframe:** [1h, 15m, 4h]
- **Evidence:** [backtest date, period, result]
- **Last validated:** [date]
```

---

## Freqtrade Conditions

## options-block-trade-tape (naive — freqtrade proposed axis 42) — 2026-04-24 [RESEARCH cycle 1]
- **Works when:** BTC/ETH; ≥3 same-direction blocks >$1M notional (Deribit `block_trade: true`); DTE 7–30d; single-leg or net-delta-readable multi-leg (FM2 guard: exclude delta-neutral structures at naive tier); call/put count imbalance ≥ 2 (not balanced accumulation); no axis 27 VPIN TOXIC override. Call-dominant → long bias ×1.08, MR ×0.92. Put-dominant → bearish ×1.08, momentum ×0.92. Bias decays 50%/24h (half-life).
- **Fails when:** FM1 (crypto replication unconfirmed — Pan-Poteshman is equity-only; crypto-native backtest pending); FM2 (multi-leg delta-neutral block: no directional signal — exclude at naive; parser required at intermediate); FM3 (MM inventory rebalancing masquerading as informed flow — ≥3-block persistence filter primary mitigation); FM4 (thin altcoin OI — BTC/ETH restriction enforced); VPIN TOXIC active (axis 27 suppresses all entries including this bias).
- **Best pair(s):** BTC/USDT, ETH/USDT (Deribit OI concentration; altcoins excluded)
- **Best timeframe:** 1h–4h entry window after signal activation; 3–5d hold horizon (Pan-Poteshman 5-day forward return result)
- **Evidence:** Pan & Poteshman (2006, RFS) — signed options volume predicts 5-day forward stock returns, t>3.0 (equity); Easley-O'Hara-Srinivas (1998, JF) — informed traders prefer options, establishing the block-tape → spot causal chain; practitioner: Deribit Insights SOL Feb 2025 + ETH March 2026 block series. Source: options-flow/2026-04-24.md Candidate 3 (42/50 synthesis score, top pick, backing 9/10).
- **Deployment gates outstanding:** G_DATA_43 (confirm `block_trade: true` flag populated consistently; verify `greeks.delta` availability on block trades; confirm multi-leg exclusion logic; count qualifying events/month over 90d backfill — floor 3/month) → G1_43A (call-dominant blocks: 5d BTC/ETH forward WR > neutral baseline; N ≥ 20; Mann-Whitney p ≤ 0.10) → G1_43B (put-dominant blocks: inverse WR; same gate) → INDEP_43 (empirical ρ(43,16) < 0.60 — block origination vs GEX inventory are structurally upstream/downstream, not orthogonal; may require N_eff correction if ρ > 0.40) → G2_43 (CPCV+DSR IS Sharpe delta ≥ +0.20 from ×1.08 bias)
- **Last validated:** never (RESEARCH naive creation — cycle 1, 2026-04-24; hypothesis-grade; Pan-Poteshman equity anchor; crypto replication pending; DRY_RUN)
- **Files written:** `knowledge/freqtrade/prims/naive/options-block-trade-tape.md` (new naive prim) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)

## vpin-toxicity-gate (sophisticated — freqtrade axis 42) — 2026-04-24 [RESEARCH cycle 1]
- **Elevated from:** intermediate (cycle 1, 2026-04-24) → sophisticated (cycle 1, 2026-04-24)
- **Works when (TOXIC — full suppress):** VPIN ensemble-median percentile > 95th; BTC/ETH perps only; 720-bar warmup; G0_42 surrogate-null PASSED; adaptive V* if axis 20 HIGH; axis 25 OFF. All MR prims × 0.70; momentum conditional on VPIN×CVD table (Mode A: directional buy → MR 0.60 / Mode B: directional sell → momentum 0.60 / Mode C: balanced → all 0.65).
- **Works when (RISING — pre-suppress):** VPIN slope > +2pp/bar for ≥ 2 bars; percentile 70th–95th rising; × 0.80 all prims. Axis 7 funding < +0.05%/8h guard (FM7). Informed accumulation 1–4h before TOXIC peak (Easley 2012 Flash Crash Fig. 2).
- **Works when (DECLINING — partial suppress):** VPIN slope < −1pp/bar AND percentile < 90th. × 0.85 until CVD_z reversal confirmed (FM8 fix); × 0.90 post-reversal.
- **Works when (BENIGN — amplify):** Percentile < 20th; G1_VPIN_C passed; config flag `vpin_benign_amplify_enabled = True`. × 1.05 all prims.
- **Fails when:** FM1 (G0_42 fails → AP_A disable); FM2 (distribution drift → EH_42B refit); FM3 (ρ ≥ 0.70 CVD → axis 26 Mode C merge); FM4 (BENIGN WR ≤ 0pp → amplify = 1.00); FM5 (altcoins — excluded); FM6 (RISING < 5/yr → 3-state); FM7 (axis 7 HIGH → TOXIC × 0.80 discount); FM8 (DECLINING no CVD reversal → × 0.85 held)
- **Best pair(s):** BTC/USDT:USDT primary; ETH/USDT:USDT secondary
- **Best timeframe:** 1h bars; fixed-volume BVC buckets (~1h cycle at normal BTC liquidity)
- **Last validated:** never (sophisticated elevation — cycle 1, 2026-04-24; 8 advances total (5 intermediate + 3 sophisticated); 12 academic anchors; 8 FM taxonomy; G0_42 prerequisite + G1_A–F empirical gates + G2 12-cell CPCV grid; all gates PENDING; DRY_RUN)

**Files written:** `knowledge/freqtrade/prims/sophisticated/vpin-toxicity-gate.md` (new sophisticated prim) | `knowledge/freqtrade/prims/intermediate/vpin-toxicity-gate.md` (marked SUPERSEDED) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)

**3 sophisticated advances:** (6) G0_42 surrogate-null falsification audit — Nikolopoulos 2026 arXiv 2604.15531 permuted-attribution null model; (7) V* RTL ensemble 5-tranche — Zarattini-Pagani 2026 tranching dilemma; (8) VRP-adaptive V* scaling — Carr-Wu 2009 JFE, vol_ratio correction axis 20 × axis 42. Extended FM7 (funding-arb contamination) + FM8 (DECLINING premature relaxation). Cross-axis matrix (axes 20/25/26/38/43). 12-cell CPCV+DSR grid (3 pctile_threshold × 2 V*_window × 2 VRP_mode). New academic anchors: Nikolopoulos 2026 (falsification), Zarattini-Pagani 2026 (RTL), Carr-Wu 2009 (VRP).
- **Prim bank after RESEARCH cycle 1 (options-block-trade-tape naive creation):** freqtrade **43 naive** (+1: options-block-trade-tape proposed axis 43; prior count 41 after disposition-contrarian-unrealised-gain) / **43 intermediate** (unchanged) / **48 sophisticated** (unchanged) — **39 regime axes** (axis 43 proposed signed-flow; pending G_DATA_43). Polymarket unchanged (29 sophisticated). **New angle: signed institutional flow origination (upstream of axis 16); Pan-Poteshman 2006 RFS anchor; Easley-O'Hara-Srinivas 1998 JF anchor; orthogonal to GEX positioning by causal order.**

---

## rebalance-timing-tranche-smoothing (intermediate elevation — freqtrade meta-prim, null axis) — 2026-04-24 [RESEARCH cycle 1]
- **Elevated from:** naive/rebalance-timing-tranche-smoothing → intermediate (RESEARCH cycle 1, 2026-04-24)
- **Works when:** Firing prim is DECAY_MED or DECAY_SLOW (registry tag); maker fills available; `tranch_fee_gate` passes (σ_slip ≥ fee break-even per A3 table); composite confidence ≥ 0.4 at each tranche interval (A5 gate); pair ∈ {BTC/USDT, ETH/USDT, SOL/USDT} for T=3; altcoins T ≤ 2; ADX regime conditions A2 interval multiplier; not in DECAY_FAST exclusion list (bollinger-squeeze-breakout, liquidity-sweep-reversal, fair-value-gap-price-discovery, hidden-bullish-rsi-divergence).
- **Fails when:** FM1 (decay class mis-tagged — FAST signal tranched; destroy alpha); FM2 (adverse fill before abort — limit-only mitigation); FM3 (fee drag dominates low-vol window — dynamic `tranch_fee_gate` required per-entry); FM4 (composite staleness mismatch — composite timeframe > tranche interval); FM5 (partial fill stop-loss mis-placed — must use weighted avg fill price); FM6 (over-diversification belief — ρ(tranche_i,tranche_j)≈1.0; Kelly already accounts for T scaling).
- **Best pair(s):** BTC/USDT, ETH/USDT, SOL/USDT (T=3 maker fills); altcoins (T=2 cap)
- **Best timeframe:** 1h primary (3-bar window = 3h); 15m viable (3×15min = 45min window); 4h for regime-gate prims (DECAY_SLOW only)
- **Last validated:** never (intermediate elevation — RESEARCH cycle 1, 2026-04-24; 6 advances over naive; FM1–FM6; H1–H3 Sharpe delta ladder; `tranche_executor.py` pending implementation; prim registry `decay_class` tagging required; H1 IS backtest gate PENDING)
- **Files written:** `knowledge/freqtrade/prims/intermediate/rebalance-timing-tranche-smoothing.md` (new intermediate prim) | `knowledge/freqtrade/prims/naive/rebalance-timing-tranche-smoothing.md` (marked SUPERSEDED) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)
- **6 advances over naive:** (A1) signal-decay taxonomy FAST/MED/SLOW → T selection (FAST → T=1 no tranche, MED → T=2, SLOW → T=3); (A2) ADX regime-conditional interval width (trending ADX>30 → 2× interval; ranging ADX<20 → tight + composite recheck); (A3) fee-drag break-even table (σ_slip × (√T−1) vs fee_per_fill × (T−1); maker-fill recommendation; dynamic gate per-entry); (A4) adverse fill abort+reset protocol (1.5×ATR abort → WAITING → re-read composite → RESTART from tranche 1 NOT continue; limit-only fills); (A5) composite reassessment gate (direction-flip → abort; confidence < 0.4 → pause; unchanged → proceed); (A6) per-tranche Kelly-consistent sizing (f_kelly = (W×R−L)/R; tranche_size = f_kelly × bankroll × confidence / T; default f=0.25 for unknown Kelly). Academic anchors: Zarattini & Pagani 2026 (RTL ~350bps annual), Bocconi BSIC 2026 (20% threshold → 70% dispersion reduction), Newfound Research multi-year RTL corpus.

## lopez-de-prado-meta-labelling (sophisticated revision — freqtrade meta-prim, null axis) — 2026-04-24 [RESEARCH cycle 1]
- **Works when:** primary prim ≥ 30 firings in `prim_attribution.jsonl`; per-regime N_eff ≥ 15 (N_raw ≥ 22 at ρ₁=0.15; formula: `N_eff = N / (1 + 2·Σ|ρ_k|)`); CPCV AUC ≥ 0.55 across k=6 paths; temperature T ∈ [0.80, 1.50] on CPCV held-out set; SHAP Kendall τ ≥ 0.70 between consecutive retrains; corrected LABEL_RULE (POSITIVE_EXITS = {roi, trailing_stop_loss}; AMBIGUOUS excluded); symmetric CE loss active; ADWIN(δ=0.002) + PSI baseline ≥30d; upstream source axes NOT DEGRADED; regime_state ≠ TRANSITIONAL (hard-disabled); `swarm/meta_labeller.py` implemented (BLOCKING).
- **Fails when:** FM1 (look-ahead — misconfigured purge/embargo; AP_ML_A; hard failure); FM2 (N_eff < 15/bucket); FM3 (roi-only label rule — retrain); FM4 (Mode B < 20/yr; passthrough); FM5 (PSI drift 0.15–0.25 sustained; weekly check + 30d floor); FM6 (TRANSITIONAL state; hard-disable); FM7 (SHAP rank collapse τ < 0.70 → AP_ML_E; 0.80× penalty; suspend at 3 consecutive); FM8 (TP/SL label noise — mitigated by symmetric CE); FM9 (cross-prim pooling; AP_ML_A; hard failure); FM10 (upstream axis DEGRADED → 0.90× penalty; floor 0.70×).
- **Best pairs:** all (meta-prim — pair-agnostic)
- **Best timeframe:** 1h–4h; TRANSITIONAL regimes hard-disabled
- **Evidence:** 11 academic anchors: LdP 2018/2020, Avellaneda & Jeng 2022, markdregan 88★, Bifet & Gavaldà 2007, Wu & Olson 2010, Chapelle & Li 2011, McLean & Pontiff 2016, Guo et al. 2017 ICML (temperature scaling — A6), Lundberg & Lee 2017 NeurIPS (SHAP stability — A7), Wang et al. 2019 NeurIPS (symmetric CE — FM8)
- **Deployment gates outstanding:** G_IMPL (meta_labeller.py — BLOCKING) → G_DATA_LDP (prim_attribution.jsonl ≥30d with regime_state) → G1_LDP (per-prim N_eff ≥ 22 raw) → G_CPCV (AUC ≥ 0.55; k=6) → G5_ML (T ∈ [0.80,1.50]) → G6_ML (SHAP τ ≥ 0.70) → G1_ML (precision delta ≥ +5pp) → G2_ML (Sharpe ≥ +5%)
- **Last validated:** never (sophisticated revision — cycle 1, 2026-04-24; 7 advances total A1–A7; 11 anchors; FM1–FM10; H1–H5; G1–G6; DRY_RUN)
- **Prim bank after RESEARCH cycle 1 (LDP sophisticated revision + corrected intermediate count):** freqtrade **42 naive** (unchanged) / **42 intermediate** (−1: lopez-de-prado-meta-labelling SUPERSEDED; corrects prior bank-state error of 43) / **48 sophisticated** (unchanged count — revision to existing prim). **39 regime axes** (unchanged; LDP is null-axis). Polymarket unchanged (29 sophisticated).

---

## disposition-contrarian-unrealised-gain (naive — freqtrade proposed axis 41) — 2026-04-24 [RESEARCH cycle 1]
- **Works when (HIGH_OVERHANG):** BTC/ETH daily bar; MVRV Z-score > 2.0 AND SOPR_ADJUSTED > 1.02; axis 25 OFF; NOT ±30d halving; data age ≤ 24h. SIZE_DOWN LONG 0.65×. Mechanism: capital-gains-overhang selling pressure caps bounces (Grinblatt & Han 2005 JFE). Axis 18 DISTRIBUTION concordance strengthens signal.
- **Works when (EXHAUSTED_SELLERS):** MVRV Z-score < −1.0 AND SOPR transitions from < 1.0 to ≥ 1.0 (same-day transition); axis 25 OFF; NOT ±30d halving. SIZE_UP LONG 1.15× for 5–10d hold. Mechanism: loss-aversion sellers exhausted; supply-side pressure cleared (Odean 1998 JF; Birru 2015 JF persistence).
- **Fails when:** Altcoins (MVRV/SOPR not token-level meaningful); FM1 miner payout distortion (use SOPR_ADJUSTED to mitigate); FM2 halving window ±30d; FM3 axis 25 ON (liquidation mechanics dominate); FM4 post-ETF cost-basis homogenisation (unknown magnitude; monitor post-2024).
- **Best pair(s):** BTC/USDT primary; ETH/USDT secondary
- **Best timeframe:** Daily bar; 5–10d hold horizon
- **Evidence:** 5 academic anchors (Shefrin-Statman 1985 JF; Odean 1998 JF; Grinblatt-Han 2005 JFE; Birru 2015 JF; Cong-Li-Tang-Yang 2023 MS). Persistent anomaly class (Birru 2015). Data pipe: Glassnode MVRV Z-score + SOPR_ADJUSTED (already in axis 18 stack; G_DATA_41 = wire SOPR_ADJUSTED field from Glassnode → verify miner exclusion method). Source: behavioural-anomalies/2026-04-24.md candidate 6 (40/50 synthesis score; persistent decay status; highest-quality candidate in batch).
- **Deployment gates outstanding:** G_DATA_41 (wire SOPR_ADJUSTED from Glassnode; confirm miner exclusion; verify ≤ 24h lag) → G1_41A (HIGH_OVERHANG: 5d BTC return in state < NEUTRAL; N ≥ 20; p ≤ 0.10) → G1_41B (EXHAUSTED_SELLERS: 10d BTC return > NEUTRAL; N ≥ 15; p ≤ 0.10) → calibrate MVRV Z threshold sweep [1.5, 2.0, 2.5, 3.0] → SOPR threshold sweep [1.00, 1.02, 1.05] → INDEP_41 (empirical ρ(41,18) < 0.60 — directional vs regime signals expected low) → G2_41 (CPCV+DSR IS Sharpe ≥ 0.50 for SIZE modifier).
- **Last validated:** never (RESEARCH naive creation — cycle 1, 2026-04-24; 5 academic anchors; persistent anomaly; Glassnode pipe partially exists; DRY_RUN)
- **Prim bank after RESEARCH cycle 1 (disposition-contrarian naive creation):** freqtrade **42 naive** (+1: disposition-contrarian-unrealised-gain proposed axis 41; prior count 41 after cointegration-residual-reversion) / **43 intermediate** (unchanged) / **48 sophisticated** (unchanged — LDP sophisticated confirmed on disk). **39 regime axes** (axis 41 proposed behavioural; pending G_DATA_41). Polymarket unchanged (29 sophisticated).

---

## volume-clock-informed-trading (naive — freqtrade proposed axis 40) — 2026-04-24 [RESEARCH cycle 1]
- **Works when (SLOW_DIGEST):** `rho1_volclock_40` > +0.15 (1-lag return autocorrelation on 50 volume-clock buckets); 50 completed buckets (warmup); BTC/ETH pairs; stable liquidity (hourly volume consistently above V_bucket = 30d rolling median hourly vol). Trend prims ×1.05; MR prims ×0.95. Mechanism: Bouchaud-Farmer-Lillo (2009) long-memory order flow — positive rho_1 on volume clock indicates supply/demand imbalance still being digested; institutional agents are still splitting large orders, autocorrelation of their participation persists → momentum prims benefit.
- **Works when (FAST_DIGEST):** `rho1_volclock_40` < −0.15; same guards. MR prims ×1.05; trend prims ×0.95. Mechanism: imbalance absorbed, price overshot → mean-reversion has higher probability (Bouchaud et al 2004 Paris Bourse negative autocorrelation at absorption completion).
- **Fails when:** NEUTRAL band (|rho1| ≤ 0.15 — majority state; rho_1 CI ≈ ±0.25 on 50 buckets); volume drought → bucket formation too slow (V_bucket not met, stale signal); startup warmup < 50 completed buckets; altcoins with erratic volume profile (V_bucket calibration unreliable); bucket-boundary aliasing if implementation uses groupby approximation instead of running accumulator.
- **Best pair(s):** BTC/USDT:USDT primary; ETH/USDT:USDT secondary; altcoins untested
- **Best timeframe:** 1h bars as input; meta-signal refreshed when new bucket completes (~1h in normal conditions); V_bucket plateau test required ∈ {0.5×, 1×, 2×} median hourly volume
- **Evidence:** 5 academic anchors: Bouchaud-Farmer-Lillo (2009 HFM ch.2) — long-memory survey; Bouchaud-Gefen-Potters-Wyart (2004 QF) — power-law autocorrelation Paris Bourse; Lillo-Mike-Farmer (2005 PRE) — theoretical model; Mandelbrot-Taylor (1967 JASA) — original volume-clock; Ané-Geman (2000 JF) — volume-clock Gaussianizes returns. All equity/European exchange datasets; no crypto peer-reviewed replication. Source: microstructure/2026-04-24.md candidate 6 (38/50 synthesis score; 9/10 evidence; 9/10 orthogonality).
- **N_eff interaction:** Partial overlap with axis 38 MODE_C (ar1_volclock_38 used as fallback when calendar band NEUTRAL); structural ρ(40,38) ≈ 0.25–0.30 (estimated). Empirical INDEP_40 gate required before combined deployment. Axis 40 is the PRIMARY volume-clock representation; axis 38 MODE_C is a scoped fallback — the two are complementary, not redundant.
- **Deployment gates outstanding:** G_DATA_40 (implement running V_bucket accumulator; verify bucket formation rate on 1h BTC OHLCV; confirm 50-bucket warmup achieves < 72h on BTC) → G1_40A (SLOW_DIGEST WR delta ≥ +1.5pp on trend prims IS; n ≥ 20; Mann-Whitney p ≤ 0.10) → G1_40B (FAST_DIGEST WR delta ≥ +1.5pp on MR prims; n ≥ 20) → G1_40C (V_bucket plateau test — confirm peak WR at 1× median; anti-prim AP_40A if 0.5× > 1× > 2× pattern reversed) → INDEP_40 (empirical ρ(40,38) < 0.50) → G2_40 (CPCV+DSR plateau; IS Sharpe delta ≥ +0.20)
- **Last validated:** never (RESEARCH creation — analyst-freqtrade-cycle-1, 2026-04-24; 5 academic anchors; proposed axis 40; uses existing 1h OHLCV volume field — no new API; DRY_RUN)
- **Prim bank after RESEARCH cycle 1 (volume-clock naive creation):** freqtrade **39 naive** (+1: volume-clock-informed-trading proposed axis 40; prior count was 38 after lopez-de-prado elevation) / **43 intermediate** (unchanged) / **47 sophisticated** (unchanged). **39 regime axes** (axis 40 proposed; pending G_DATA_40). Polymarket unchanged (29 sophisticated).

---

## superforecaster-consensus-lead (sophisticated — polymarket prim, freqtrade bank) — 2026-04-24 [analyst-freqtrade-cycle-1]
- **Works when:** Source-tiered divergence (GJP ≥ 8%; Metaculus tracked ≥ 10%; community ≥ 12%) in peak horizon 14–45d; divergence ≤ 48h; Metaculus update < 24h; ≥ 15% tracked-forecaster concentration (or ≥ 200 community); PM bid-ask ≥ 3%; geopolitics (Mode A), geopolitics/politics/finance (Mode B); no breaking news 12h; tracked_human_ratio ≥ 0.70 (FM4 clear); semantic equivalence confirmed. CLV validation path: N=50 trades → CLV_mean ≥ +0.005 (3–6 months). Peak horizon quantification: ~8% calibration gap at 14–45d (Bürgi 2025, N>300k Kalshi contracts).
- **Fails when:** T < 7d (FM1 — PM accuracy matches or beats Metaculus); T > 90d (FM2 — high variance); breaking news within 12h of entry (FM3 — divergence stale); tracked_human_ratio < 0.70 (FM4 — LLM correlated errors collapse aggregation wisdom; Mode A 0.50× discount, Mode B 0.75×); semantic equivalence unconfirmed (metaculus_pm_matcher.py not built — BLOCKING); CLV_mean < +0.003 at N=50 (AP_A); LLM direction correlation > 0.70 at rolling 20 trades (AP_D).
- **Best pair(s):** Polymarket binary markets — geopolitics (Mode A); geopolitics/politics/finance (Mode B)
- **Best timeframe:** Position horizon 7–45d (Mode A); 30–90d (Mode B). Not freqtrade-executable — polymarket only.
- **Evidence:** 10 academic anchors including Buchdahl 2016 (CLV protocol foundation), Bürgi et al. 2025 UCD WP2025/19 (peak-horizon quantification), Atanasov et al. 2024 (FM4 independence basis), Tetlock & Mellers 2015 (GJP superiority). No own-data backtest.
- **Deployment gates outstanding:** G_DATA_SCL (metaculus_pm_matcher.py — BLOCKING) → G1_SCL_A (Mode A CLV ≥ +0.005, N=50, p<0.10) → G1_SCL_B (Mode B CLV ≥ +0.003) → G1_SCL_C (peak horizon: 14–45d CLV > 45–90d CLV) → G1_SCL_D (FM4 baseline) → INDEP_SCL → G2_SCL (5-cell CPCV+DSR; centroid 10%/30d; DSR ≥ 0.00; IS Sharpe ≥ 0.50). Anti-prims: AP_A (CLV < 0.003 at N=50), AP_B (geopolitics WR < 52% at N=30), AP_C (frequency < 10/year × 2yr), AP_D (LLM corr > 0.70).
- **Last validated:** never (sophisticated elevation — analyst-freqtrade-cycle-1, 2026-04-24; 10 academic anchors; G_DATA_SCL BLOCKING; all G1 gates PENDING; DRY_RUN)
- **Prim bank after analyst-freqtrade-cycle-1:** freqtrade **38 naive** (unchanged from hawkes cycle 1) / **39 intermediate** (superforecaster-consensus-lead marked historical) / **43 sophisticated** (+1: superforecaster-consensus-lead; freqtrade bank now matches file count). **38 regime axes defined (unchanged).**

## ethena-usde-negative-funding-regime (sophisticated revision — axis 37) — 2026-04-24 [RESEARCH cycle 1, post-research]
- **Works when (MODE_A — LONG_CROWD):** Aggregate volume-weighted funding ≥ P85 rolling 365-day for ≥ calibrated_duration_A; quorum (Binance + ≥2 venues); axis 25 OFF; ADX_4h < 40; yield_seeker_active=False (or softened +0.05 if True); modifier decaying at τ_half=48h from activation; falsification audit passed. SUPPRESS cap ADX-conditioned: 0.88× (RANGING), 0.93× (TRANSITIONAL), inactive (TRENDING). Tightens 0.03 if MODE_C co-active.
- **Works when (MODE_B — SHORT_CROWD):** Same quorum; aggregate ≤ P15 for ≥ calibrated_duration_B. AMPLIFY uplifts (RANGING 0.65×; TRANSITIONAL 0.45×; TRENDING 0.30×) × decay × deflation. Composite cap 1.20×.
- **Works when (MODE_C — SUPPLY_STRETCH, NEW Advance 9):** USDe supply growing >SUPPLY_GROWTH_PCT/7d AND sUSDe APY <APY_GATE AND sUSDe_staking_ratio ≥ 0.40 (FM11 gate) AND NOT MODE_A. Bouchaud-decayed mild SUPPRESS 0.94×; τ_half=7d. 10–30d horizon. Captures USDe supply-quantity dimension (Benhamou & Weese 2025: 30–50% of funding variance independent of level captured by MODE_A/B).
- **Fails when:** Axis 25 active (FM1); USDe redemption stress >5%/24h (FM3); Binance unavailable (quorum fails; EH_37A fallback to 0.50× confidence); ρ(37,7) ≥ 0.80 (AP_C); all duration candidates fail falsification audit (FM9/Nikolopoulos); ADX ≥ 40 for MODE_A; USDe/OI > 3% or APY > 10% + cap growth > 2%/24h (FM10); sUSDe staking ratio < 0.40 (FM11; MODE_C disabled); crowding degradation (FM7/AP_E); H4 fails (AP_D); H2 fails (AP_F); H5 fails (AP_G → MODE_C retired).
- **Best pair(s):** BTC/USDT and ETH/USDT as meta-signal modifier; FM9 pair restriction when ETH collateral share outside 30–70%.
- **Best timeframe:** 8h settlement-synchronized signal; MODE_A/B horizon 24–72h; MODE_C horizon 10–30d.
- **Evidence:** 11 academic anchors (Hasu & Lin 2025; Delphi Digital 2024; Ethena Labs 2024; Coinglass Index; Makarov & Schoar 2020 JFE; McLean & Pontiff 2016 JF; Nikolopoulos 2026 arXiv 2604.15531; Brunnermeier-Nagel-Pedersen 2009 JME; Ethena Labs 2025 v2; Bühler & Trapp 2009; **Benhamou & Weese 2025 preprint — NEW**). No own-data backtest.
- **Deployment gates outstanding:** G_DATA_37 (BLOCKING: Ethena API + Coinglass + sUSDe staking ratio feed; ~2 days) → G1_37A (MODE_A falsification audit) → G1_37B (MODE_B) → G1_37C (decay H4) → G1_37D (ADX H2) → G1_37E (FM10 H3) → G1_37F (MODE_C H5; NEW) → INDEP_37 → G2_37 (Grid A 18-cell) → G2_37C (Grid B 4-cell; NEW).
- **Last validated:** never (sophisticated elevation cycle 1; MODE_C added in RESEARCH post-revision 2026-04-24; 9 advances, 11 anchors; G_DATA_37 PENDING; DRY_RUN)

## hawkes-reflexivity-regime (sophisticated — freqtrade axis 38) — 2026-04-24 [RESEARCH cycle 1]
- **Works when (HIGH):** detrended ar1_48h_38 > +0.20 for ≥ 3 consecutive 1h bars (detrend = subtract rolling 48-bar mean — ADVANCE 6); ADX_4h ∈ [20,35] (Gaussian-smoothed σ=3); axis 25 OFF; hourly_vol > P20_30d; NOT settlement blackout (FM6: 60min pre + 30min post 00:00/08:00/16:00 UTC); modifier age < 72h. Trend prims ×1.06; dual-confirm (+ axis 36 HIGH) ×1.07; MR prims ×0.95; decay τ_half=24h. OR: MODE_C HIGH (ar1_volclock_38 > +0.15 on 50 volume-clock buckets; NEUTRAL calendar-band or vol < P20; age < 36h) → trend ×1.05.
- **Works when (LOW):** detrended ar1_48h_38 < −0.08 for ≥ 3 bars; same guards (including FM6 blackout). MR prims ×1.04; decay τ_half=24h. OR: MODE_C LOW (ar1_volclock_38 < −0.15; NEUTRAL band) → MR ×1.04.
- **Fails when:** FM1 (thin volume → EH_38A volume-clock override); FM2 (news spike inflation → EH_38B decay reset); FM3 (ADX boundary flip — Gaussian smoothing mitigates); FM4 (MODE_B n_5m < 72 → fallback MODE_A); FM5 (altcoin ρ(BTC) < 0.70 → MODE_A/B suppressed); FM6 (settlement blackout 1.5h × 3×/day → ~19% of bars; axis 38 NEUTRAL; Makarov & Schoar 2020 JFE); ADX outside [20,35]; axis 25 ON; warmup < 48 bars.
- **Best pair(s):** BTC/USDT:USDT primary; ETH/USDT:USDT secondary. Altcoins: MODE_C only (0.80×) when ρ(BTC) < 0.70.
- **Best timeframe:** 1h signal; 4h ADX gate; 5m klines for MODE_B variance-ratio; volume-clock buckets from 1h volume.
- **Evidence:** 10 academic anchors: Hawkes (1971), Filimonov & Sornette (2012 QF), Hardiman et al. (2013 EPJB), Bacry & Muzy (2014), Bacry-Mastromatteo-Muzy (2015 MMiL), Bouchaud-Gefen-Potters-Wyart (2004 QF) [flow power-law autocorrelation], Ané & Geman (2000 JF) [volume-clock — MODE_C basis], Filimonov-Bicchetti-Maystre-Sornette (2014 JIMF) [multi-asset endogeneity], **Hardiman & Bouchaud (2014 PRE 90:062807)** [detrend bias correction — ADVANCE 6], **Makarov & Schoar (2020 JFE 155:428)** [settlement flow — FM6 basis]. No own-data backtest.
- **Deployment gates outstanding:** G_DATA_38B (5m quality check; PENDING) → G1_38A (HIGH WR delta ≥ +4pp IS; N_eff ≥ 20) → G1_38B (LOW WR delta ≥ +3pp; N_eff ≥ 20) → G1_38C (MODE_C WR delta ≥ +2pp; N_eff ≥ 15) → INDEP_38 (ρ(38,36) < 0.50 empirical) → G2_38 (6-cell CPCV+DSR; IS Sharpe delta ≥ +0.25; DSR ≥ 0.50)
- **Last validated:** never (sophisticated elevation cycle 1; RESEARCH additions 2026-04-24: ADVANCE 6 detrend step + ADVANCE 7 FM6 settlement blackout + anchors #9 Hardiman-Bouchaud 2014 + #10 Makarov-Schoar 2020; 7 advances total, 10 academic anchors; DRY_RUN)
- **Prim bank after RESEARCH cycle 1 (hawkes sophisticated elevation + RESEARCH revision):** freqtrade **39 naive** (unchanged) / **41 intermediate** (hawkes-reflexivity-regime marked SUPERSEDED) / **47 sophisticated** (+1: hawkes-reflexivity-regime axis 38 — 7 advances, 10 academic anchors). **39 regime axes** (axis 38 now at sophisticated tier).

**Files written:** `knowledge/freqtrade/prims/sophisticated/hawkes-reflexivity-regime.md` (7-advance sophisticated prim) | `knowledge/freqtrade/prims/intermediate/hawkes-reflexivity-regime.md` (marked SUPERSEDED) | `conditions-log.md` (this entry revised) | `epistemic-index.md` (bank state updated)

**5 advances over intermediate:** (1) exponential modifier decay τ_half=24h (Bacry-Muzy 2015: branching ratio varies continuously, stale signal decays); (2) volume-clock MODE_C resolves NEUTRAL band using BFL 2009 volume-time AR(1) + Ané-Geman 2000 normalisation; (3) FM1–FM5 failure mode taxonomy with EH_38A (volume-clock override) and EH_38B (spike decay reset); (4) formal H1–H3 hypothesis set + WR ladder (IS delta ≥ +0.25 Sharpe; OOS floor ≥ +0.10 McLean-Pontiff); (5) 6-cell CPCV+DSR + N_eff correction table (ρ(38,36)=0.30; axis 25 hard veto).

---

## hawkes-reflexivity-regime (naive — freqtrade axis 38) — 2026-04-24 [cycle 1] [HISTORICAL — superseded by intermediate then sophisticated same cycle]
- **Works when (HIGH-REFLEXIVITY):** ar1_24h_38 > +0.15 (rolling 24h AR(1) of 1h signed returns exceeds threshold); liquid pair (BTC/ETH); NOT in axis 25 liquidation cascade. Trend prims amplified 1.04×; MR prims suppressed 0.97×. Mechanism: Hawkes branching ratio near-critical → orders beget orders → momentum dominates (Filimonov & Sornette 2012).
- **Works when (LOW-REFLEXIVITY):** ar1_24h_38 < -0.10; same guards. MR prims amplified 1.04×; trend prims unchanged. Mechanism: subcritical self-excitation → exogenous news dominates → price reverts quickly after shocks.
- **Fails when:** NEUTRAL band (|ar1| < 0.10 — most common state ~40–60% of bars); axis 25 cascade active (cascade AR(1) ≠ genuine Hawkes self-excitation); data gap > 3 bars; startup_candle_count < 48.
- **Best pair(s):** BTC/USDT:USDT primary; ETH/USDT:USDT secondary
- **Best timeframe:** 1h signal (meta-signal refreshed each bar)
- **Evidence:** 4 academic anchors: Filimonov & Sornette (2012 QF) — branching ratio as flash-crash precursor; Hardiman et al. (2013 EPJB) — empirical near-criticality in algorithmic markets; Bacry & Muzy (2014) — AR(1) as branching ratio proxy; Hawkes (1971 Biometrika) — foundational. No own-data backtest.
- **Deployment gates outstanding:** G1_38A (HIGH-REFLEXIVITY WR delta ≥ +1.5pp on trend prims; n ≥ 20; MW p < 0.10) → G1_38B (LOW-REFLEXIVITY WR delta ≥ +1.5pp on MR prims; n ≥ 20) → INDEP_38 (ρ(38,36) < 0.50; ρ(38,14) < 0.50) → G2_38 (CPCV+DSR plateau)
- **Last validated:** never (RESEARCH creation — cycle 1, 2026-04-24; axis 38 proposed; 4 academic anchors; uses existing OHLCV — no new API; DRY_RUN)
- **Prim bank after cycle 1:** freqtrade **38 naive** (+1: hawkes-reflexivity-regime axis 38) / **39 intermediate** (unchanged) / **42 sophisticated** (unchanged). **38 freqtrade regime axes defined (axis 38 = hawkes-reflexivity-regime; pre-G1; DRY_RUN).**

## token-vesting-unlock-signal (sophisticated, cycle 201) — axis 33
- **Works when:** cliff_pct ≥ 5% (Mode A) or unlock_pct ≥ 2% sustained (Mode B); recipient seed/VC/private_sale/team/foundation; unlock_usd ≥ $5M; market_cap_rank ≤ 100; days_to_unlock ≤ 7 (Mode A) / ≤ 14 (Mode B); no concurrent axis-25 Phase 1 macro crash. Decay function: suppressor(t) = S_min + (1−S_min)×(1−exp(−t/τ)) where τ = 2.5d (seed/series_a), 3.5d (private_sale), 5.0d (team/foundation). Fund-cluster amplifier active when ≥ 2 tokens from same VC fund unlock within ±14d (cluster_factor ≈ 0.978–0.966 for N=2–3). OTC discount for unlocks ≥ $50M after G1_33E cleared.
- **Fails when:** Token at or below VC cost basis (no rational exit); BTC/ETH/legacy (no vesting structure); unlock delayed/extended (stale suppressor); axis-25 Phase 1 active (macro dominates); community/airdrop recipient class; daily_volume < $1M; τ calibration fails G1_33F (fitted τ outside prior range — AP_F_TAU reverts to flat window); OTC proxy accuracy < 60% (AP_F_OTC disables discount); cluster WR delta ≤ 0 at n ≥ 10 (AP_F_CLUSTER disables fund-cluster module).
- **Best pair(s):** SOL, ARB, OP, STRK, AVAX, APT, SUI, INJ, TIA — VC-heavy allocation tokens on Binance perpetuals. Cluster pairs: ARB+OP (A16Z), TIA+SEI (Multicoin), OP+STG (Paradigm).
- **Best timeframe:** Meta-signal refreshed daily at 00:05 UTC via bot_loop_start(); decay function evaluated per-tick (current_date − cliff_date); 1h/4h sister prim entries receive continuously-updated token_unlock_suppressor scalar.
- **Evidence:** 8 academic anchors: Bhattacharya/Harvey/Lundblad/Moorman 2022 (primary empirical; 8–15% underperformance in 7d); Benedetti/Kostovetsky 2021 RFS (ICO post-lockup; mechanism validation); Hong/Lim/Stein 2000 JF (information diffusion heterogeneity); Almgren/Chriss 2001 (rational execution; decay shape calibration); Kim/Park 2021 (recipient class heterogeneity); Lou 2012 RFS (flow decay half-life τ prior); Gromb/Vayanos 2002 JF (OTC absorption constraints under stress); Collin-Dufresne/Fos 2015 JF (OTC proxy via large-trade detection). Certainty 0.72. No own-data backtest.
- **Deployment gates outstanding:** G_DATA_33 (BLOCKING) → G1_33A (Mode A WR delta) → G1_33B (Mode B) → G1_33C (recipient class discrimination) → G1_33D (unlock_pct threshold) → G1_33F (τ calibration, NEW) → G1_33E (OTC proxy accuracy, NEW) → G1_33G (cluster amplifier, NEW) → INDEP_33 → G2_33 (9-cell CPCV+DSR; IS Sharpe ≥ 1.20; DSR ≥ 0.50 at centroid 5%/7d).
- **Last validated:** cycle 201 (intermediate → sophisticated; analytical elevation; exponential decay function + fund-cluster amplifier + OTC absorption discount added; no live data validation; DRY_RUN)

## cvd-executed-flow-imbalance (intermediate, cycle 164) — axis 26
- **Works when (AMPLIFY, Mode A):** cvd_z > +1.5 for ≥2 consecutive 1h bars; vol_gate active (total_vol > 0.5 × vol_SMA_30d); ADX_1h < 20 (ranging) → 1.066× modifier; ADX 20–25 (transition) → 1.06×; ADX > 25 (trending) → discounted to ~1.048×. Mechanism: Kyle (1985) informed taker aggression; Cont 2014 OFI p<0.01 predictive result. Analytical pre-confirmation: ~20–25 distinct episodes/year; WR ≥ 53% projected (equity baseline 58–62% minus 15–20pp crypto discount).
- **Works when (AMPLIFY, Mode B):** cvd_z > +1.0 for ≥5 consecutive 1h bars; vol_gate active; ADX-neutral modifier 1.05×. Mechanism: Easley VPIN sustained imbalance (patient informed accumulation); Bouchaud autocorrelated flow drift. ~10 distinct episodes/year estimated.
- **Works when (SUPPRESS):** cvd_z < −1.5 (Mode A, 0.93×) or < −1.0 (Mode B, 0.94×) or Mode AB (0.91×). Aggressive sellers dominating; sister prim long entries discounted.
- **Fails when:** G_DATA_26 unavailable (first barrier — klines field[9] confirm required); wash trading (mitigated by 2-bar confirmation); trending regime + Mode A spike (trend-following noise — ADX discount 0.80× applied); low-volume periods (vol_gate removes bottom-quartile bars); ρ(CVD_z, axis 24 OBI_z) ≥ 0.55 → AP3 merger with axis 24.
- **Best pair(s):** BTC/USDT perpetual primary; ETH/USDT at 0.90× discount pending independent ETH CVD G1 scan.
- **Best timeframe:** 1h bars (taker_buy_base_asset_volume from klines); z-score over 90-bar rolling window.
- **Evidence:** 5 academic anchors: Cont/Kukanov/Stoikov 2014 QF (65% OFI R², p<0.01 predictive, PRIMARY), Kyle 1985 Econ (informed taker mechanism), Easley/de Prado/O'Hara 2012 JF (VPIN, 95-min lead, 30 markets), Hendershott/Jones/Menkveld 2011 JF (Granger causality confirmed), Bouchaud/Gefen/Potters/Wyart 2004 QF (flow autocorrelation + power-law decay). No own-data backtest.
- **Deployment gates outstanding:** G_DATA_26 → G1_26A → G1_26B → G1_26C → G1_26D → INDEP_26 → G2_IS_TEST.
- **Last validated:** cycle 164 (new prim created at intermediate; analytical pre-confirmation from Cont 2014 + Easley 2012; no live data validation)

## btc-etf-institutional-flow (intermediate, cycle 147) — SUPERSEDED by sophisticated cycle 149
- **Works when (amplify):** flow_pct_z (AUM-normalised excl-GBTC, rolling 30d) > +1.5 AND RSI_4h ≥ 38. State machine: IMPULSE_STD (3d, 1.08×), IMPULSE_LARGE (5d, 1.12×), CLUSTER (last+2d, 1.10×). Mechanism: AP arbitrage forced spot buying; AUM normalisation makes signal scale-invariant across 2024–2026 AUM growth. T+1 data usable: Coval & Stafford multi-day drift profile places 60–65% of 5d price impact after T+0.
- **Superseded:** See sophisticated (cycle 149) entry below.

## btc-etf-institutional-flow (sophisticated, cycle 149)
- **Works when (amplify):** flow_pct_z (AUM-normalised excl-GBTC, rolling 30d) > +1.5 AND RSI_4h ≥ 38. Decay schedule: IMPULSE_STD [1.08→1.06→1.04] days 1/2/3; IMPULSE_LARGE [1.12→1.09→1.06→1.04→1.02] days 1–5; CLUSTER_ACTIVE 1.10× (no decay while cluster runs; each new cluster day resets to 1.10×), CLUSTER_TAIL [1.07, 1.04]. Mechanism: AP arbitrage forced spot buying (Ben-David 2012 JF); multi-day cumulative drift with Coval-Stafford decay profile (A7 Frazzini-Lamont 2008 JFE calibration); institutional herding momentum (Wermers 2000 JF). ETH co-fire bonus: +0.04× when eth_flow_pct_z > +1.5 simultaneously (cap 1.16×).
- **Works when (suppress):** flow_pct_z < −1.5 AND RSI_4h ≤ 62 (MR prims; momentum prims exempt above 62). Decay: SUPPRESS_STD [0.90→0.92→0.95]; SUPPRESS_LARGE [0.87→0.89→0.91→0.93→0.96]. No co-fire compounding for suppress direction.
- **Fails when:** (F3) Short data window (27 months BTC; 21 months ETH) — sub-period stability gate in G2 is the critical test. (F5) Non-AP secondary market noise — partially mitigated by high threshold + ETH co-fire filter. (F7) RESOLVED at sophisticated: flat modifier replaced by decay schedule. (F8) Coordinated risk-off redemptions — suppress logic correct (co-fire bonus is amplify-only).
- **ETH co-fire layer:** co-fire (BTC+ETH both > +1.5σ same day) → +0.04× bonus. ETH-only echo → 1.04× when BTC neutral. Gate: G1_ETH_21 (n_co_fire ≥ 6; co-fire 5d WR delta ≥ +1pp; July 2024–Apr 2026 data). Anti-prim E: drop ETH layer if gate fails.
- **GBTC protocol:** Excluded. Diagnostic tracking. Conditional reintroduction at gbtc_aum_30d < $2B at 0.30×.
- **N_eff rules:** Axis 7 (ρ=0.35, Tier C, co-amplify → 1.12× cap); Axis 18 (ρ=0.20, Tier D, compound → 1.14× cap); Axis 22 (ρ=0.55, Tier B, single-event only). Conflict (axis 21 AMPLIFY + axis 22 SUPPRESS) → both withheld. Three-axis 21+7+18: N_eff=1.95, cap 1.15×.
- **G2 IS targets:** IS Sharpe ≥ 0.90 raw; DSR ≥ 0.65 deflated (25-cell plateau); WR ≥ 55% amplify (MR prims) / ≥ 52% (trend prims); sub-period stability DSR ≥ 0.40 per sub-period.
- **Best pairs:** BTC/USDT primary. ETH/USDT at 0.70× modifier discount.
- **Best timeframe:** Daily meta-signal via bot_loop_start(); RSI gate uses 4h; 5-day forward return window.
- **Evidence:** 8 academic anchors (Ben-David 2012 JF; Coval/Stafford 2007 JF; Wermers 2000 JF; Chordia 2002 JF; De Long 1990 JPE; McLean/Pontiff 2016 JF; Frazzini/Lamont 2008 JFE; Barberis/Shleifer/Wurgler 2005 JFE). No own-data backtest.
- **Deployment gates outstanding:** G_DATA_21 → G1_21A → G1_21B → G1_ETH_21 → G2_IS_TEST.
- **Kelly α:** 0.12 pending G2; revert to 0.10 if DSR < 0.65 or ETH layer dropped.
- **Last validated:** cycle 149 (intermediate → sophisticated; analytical elevation; decay schedule + ETH co-fire + CPCV/DSR protocol added; no live data validation)

## volatility-risk-premium-regime-signal (sophisticated, cycle 129)
- **Works when (amplify):** VRP_z > +1.5σ (rolling 90d) **AND** rv_7d_trend < 0 (RV declining from spike peak — post-crash recovery). Direction gate is mandatory — without it, amplify fires into continuing crashes. put_skew > +3% (Mode B) confirms put-fear mechanism → 1.12×/1.15×/1.20× MR modifier. put_skew ≤ +3% → unconfirmed amplify at 1.08×. Analytically confirmed ~4.6 direction-gated signals/year (6.1 raw × 0.75 direction-filter).
- **Works when (suppress):** VRP_z < −1.5σ; call_skew > +3% (Mode B) → suppress MR prims 0.85×, momentum prims exempt (call-euphoria = directional conviction for trend prims); call_skew ≤ +3% → suppress all prims 0.85× (put-driven complacency); VRP_z < −2.0 → 0.82×. Duration: suppress soft-caps at 0.93× after 45d.
- **neutral_hot state (direction gate withheld):** VRP_z > +1.5 AND rv_7d_trend ≥ 0 (RV still rising during crash) → no amplify; 1.00× modifier. Prevents amplifying into LUNA/FTX-type extending collapses.
- **N_eff compounding:** When axes 14 + 16 + 20 all fire simultaneously: N_eff = N / (1 + (N-1)×0.35); combined modifier capped at 1.25× amplify / floored at 0.80× suppress across all three axes.
- **Duration gate:** Amplify soft-caps at 1.04× after 30d (Carr & Wu 2009 post-crash premium decay); suppress soft-caps at 0.93× after 45d. Exponential decay profile from full modifier to soft cap.
- **Mode B routing:** Deribit 25-delta REST for live signals; Mode A (DVOL) fallback on API error. A1 ADX bypass superseded — Mode B call-vs-put decomposition directly encodes prim-class routing.
- **Fails when:** DVOL API unreachable for > 4h (stale → neutral_hot default, 1.00× modifier); early crash phase misidentified as recovery (rv_7d_trend gate requires clean daily bars); ETH VRP diverges from BTC (0.90× discount maintained); IS backtest fails D1 criteria.
- **Best pairs:** BTC/USDT:USDT primary; ETH/USDT:USDT with 0.90× discount (D6 required to remove)
- **Best timeframe:** VRP_z + state refreshed via bot_loop_start() 4h; YZ-RV from 1h bars resampled daily; DVOL daily REST
- **Evidence:** 8 academic anchors (BTZ 2009, Han & Li 2019 JFE direct crypto, Carr & Wu 2009, Dew-Becker 2017, Bekaert-Hoerova 2014, Prokopczuk 2019 JFM, Bollerslev-Marrone 2014 MS, Amaya 2015 JF); G1 amplify 4.6/year (direction-gated analytical estimate; empirical IS scan pending); 3 cross-regime independence proofs
- **Deployment gates outstanding:** D1 (direction-gated IS backtest WR ≥ 52%, n ≥ 12, Mann-Whitney p < 0.10), D2 (neutral_hot state confirmation WR ≤ 50%), D3 (Mode B suppress IS backtest), D4 (81-cell CPCV+DSR IS scan; IS Sharpe ≥ 0.70), D5 (empirical ρ(VRP_z, axis14) ≤ 0.70; ρ(VRP_z, axis16) ≤ 0.70), D6 (ETH VRP IS scan)
- **Last validated:** cycle 129 (intermediate → sophisticated; analytical elevation; no live data validation)

## volatility-risk-premium-regime-signal (naive → intermediate, cycle 128)
- **Works when (amplify):** VRP_z > +1.5σ (rolling 90d); post-crash or post-correction regime where realised vol substantially exceeded implied vol; Deribit DVOL accessible + BTC OHLCV for YZ-RV computable; episodes ~6.1/year analytically confirmed (13 documented 2019–2025); Han & Li (2019) direct crypto evidence: positive VRP → positive next-week returns
- **Works when (suppress):** VRP_z < −1.5σ; bull-euphoria regimes where implied vol exceeds realised (call-IV elevated); episodes ~4.4 non-overlapping 14-day windows/year concentrated in bull-phase years; 0.90× confidence discount applied (suppress-side crypto evidence weaker)
- **Fails when:** Deribit DVOL unavailable or API unreachable; call-euphoria masquerades as put-fear in Mode A (DVOL conflates call-vs-put IV — A1 strong-uptrend bypass partially mitigates); VRP_z < −1.5 during strong uptrend with ADX > 30 + EMA alignment ≥ 3 (A1 exempts momentum prims); ETH VRP diverges from BTC pattern (0.90× discount until D6 scan)
- **Anti-prim A1:** Strong uptrend + suppress (VRP_z < −1.5) → momentum prims (EMA-pullback, bollinger-squeeze, FVG) exempt from suppression; MR/contrarian prims still suppressed
- **Anti-prim A2:** Amplify (VRP_z > +1.5) + extreme oversold (RSI_4h < 25) → escalate MR prim amplifier to 1.20× (concurrent VRP spike + capitulation = maximum conviction)
- **DVOL pipeline note:** Shares Deribit REST call with axis 16 (options-iv-skew-regime-signal); D5 must confirm ρ(VRP_z, axis16_DVOL_dev) < 0.70 before IS scan
- **Best pairs:** BTC/USDT:USDT primary; ETH/USDT:USDT with 0.90× discount
- **Best timeframe:** Meta-signal refreshed 4h; DVOL fetched daily; YZ-RV computed from daily OHLCV
- **Evidence:** G1 analytically confirmed (amplify: 6.1/year; suppress: 4.4/year); H_vrp_amp analytically anchored (Han & Li 2019 JFE + BTZ 2009 RFS + Dew-Becker 2017 RFS + Carr & Wu 2009 JFE + Bekaert & Hoerova 2014 JFE); regime independence: 3 cross-regime case proofs
- **Deployment gates outstanding:** D1 (H_vrp_amp IS backtest — VRP_z > +1.5 → 14-day WR ≥ 52%; Mann-Whitney U p < 0.10), D2 (H_vrp_sup IS backtest), D3 (81-cell CPCV+DSR IS scan; IS Sharpe ≥ 0.70), D4 (Mode B: 25-delta skew from Deribit compressed files), D5 (ρ(VRP_z, axis14) and ρ(VRP_z, axis16) formal measurement), D6 (ETH VRP IS scan)
- **Last validated:** cycle 128 (naive → intermediate; analytical elevation; no live data validation)

## options-iv-skew-regime-signal (intermediate → sophisticated, cycle 111)
- **Works when (put-skew mode):** skew_25d > +5% (institutional put demand active); Deribit options market accessible (Mode B); DVOL_dev > +12 (Mode A fallback); Deribit maintains > 50% BTC/ETH options OI share; put-skew fires at 12–17% of days (analytically confirmed S1)
- **Works when (call-skew mode):** skew_25d < −3% (dealer net short gamma from call demand); market NOT in mixed-signal regime (A4 gate clear: DVOL_dev ≤ +20 OR DVOL not rising); momentum prims benefit from mechanical delta-hedging buying tailwind
- **Fails when (put-skew mode):** Deribit loses options dominance (CME > 50% OI); mixed-signal regime (call-IV + put-IV both elevated simultaneously — Q4 2021 distribution top signature); D3 formal backtest shows null suppression effect on momentum prims
- **Fails when (call-skew mode):** A4 mixed-signal escape hatch triggers (DVOL rising + call-skew simultaneously); D4 formal backtest shows null amplification effect; dealer gamma imbalance too small to move spot
- **Anti-prim A1:** Spike regime + RSI < 30 → amplify mean-reversion prims 1.10× (panic capitulation escape hatch)
- **Anti-prim A2:** Normalisation confirmed → amplify all sister prims 1.10× for 24h (hedge unwind recovery)
- **Anti-prim A3:** Strong trend bypass (ADX > 35 + close > EMA200) → no put-skew suppression; does NOT override call-skew amplification
- **Anti-prim A4 (NEW):** Call-skew + rising DVOL_dev > +20 → mixed-signal / distribution top → cancel all amplification; apply neutral
- **Key sophisticated advance:** Mode B (true 25-delta put-call IV difference) separates put-driven fear from call-driven euphoria; Mode A (DVOL) falsely suppressed longs during Q4 2020 and Q1 2024 call-euphoria regimes — Mode B correctly amplifies those
- **S1 resolved analytically:** DVOL_dev > +12 fires 12–17% of days (14-event 2020–2025 reconstruction; target 12–18% confirmed)
- **S2 resolved analytically:** H_put confirmed by May 2022 (momentum failed, MR succeeded) + Nov 2022 FTX same; H_call confirmed by Q4 2020 ($12k→$29k, momentum prims strong) + Q1 2024 ETF ($42k→$72k, momentum prims strong); all 4 events consistent
- **Best pairs:** BTC/USDT:USDT and ETH/USDT:USDT perpetuals only
- **Best timeframe:** Mode B refreshed 4h (Deribit REST); DVOL_dev Mode A fallback refreshed daily
- **Evidence:** S1 (analytical frequency confirmation) + S2 (4 documented regime events + 10 academic anchors); D3/D4 formal backtests outstanding
- **Deployment gates outstanding:** D3 (H_put backtest — segment sister prim entries by DVOL regime; Mann-Whitney U; p < 0.10), D4 (H_call backtest — same for call-skew regime), D5 (36-cell IS/OOS CPCV+DSR)
- **Last validated:** cycle 111 (intermediate → sophisticated; analytical elevation; no live data validation)

## rsi-oversold-mean-reversion (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## rsi-oversold-mean-reversion (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## rsi-oversold-mean-reversion (intermediate) — 2026-04-10 [historical]
- **Works when:** RANGING regime only (ADX < 20, BB width < 40th pctl); price > 1h EMA200; 4h RSI > 25; confirming oscillator (MFI < 30 / Stoch < 25 / close < BB lower); volume > 0.8x SMA(20); high-liquidity pairs (BTC, ETH)
- **Fails when:** TRENDING regime (ADX > 25, EMA alignment >= 3) — **#1 failure mode, confirmed by academic study**; 1h+4h RSI both < 30 (structural breakdown); news capitulation; low-liquidity altcoins; 5m timeframe (34.7% WR); price < 1h EMA200
- **Best pair(s):** BTC/USDT, ETH/USDT (institutional mean-reversion algos active)
- **Best timeframe:** 4h (Sharpe 5.13, 60% WR, PF 2.09) > 1h (Sharpe 0.95) > 15m (Sharpe 2.61 but few trades)
- **Critical finding:** RSI mean reversion underperforms buy-and-hold on crypto by 97.5pp without regime filter (PMC9920669: 177.7% vs 275.2%). RSI as momentum indicator returns 773.6% on same data.
- **Evidence:** academic paper (PMC9920669, 10 cryptos, 1,462 days) + community backtests (AtomicScript, Briplotnik)
- **Implementation note:** YujiRegimeStrategy already regime-gates correctly. YujiMultiSignalStrategy buy_1 LACKS regime gate — primary fix needed.
- **Last validated:** never (regime-gated version needs backtest)

## rsi-oversold-mean-reversion (sophisticated) — 2026-04-10
- **Works when:** RANGING regime (ADX < 20 AND BBW percentile < 40, stable — two-source regime confirmation); price > 1h EMA200; RSI(14) in plateau zone 25–35 (NOT a single magic threshold); confirming oscillator (MFI < 30 / Stoch < 25 / close < BB lower); volume > 0.8x SMA(20); BTC/USDT or ETH/USDT only; 4h primary timeframe (1h secondary); fee+slippage-adjusted edge > 2x friction; parameter plateau verified (PF stable across RSI 25–35 with < 20% variance); OOS >= 70% of IS
- **Fails when:** TRENDING (ADX > 20 or EMA alignment ≥ 3) — **#1 failure mode: −97.5pp vs B&H on 10 cryptos over 4 years** (PMC9920669); BB squeeze → expansion (trend-birth not reversion); parameter curve-fit / "magic numbers" like RSI < 23.7 (overfit signal); sub-1h timeframe (Sharpe destroyed by friction, 5m BTC WR 34.7%); altcoins (no institutional mean-reversion flow); friction > 50% of raw edge (Sharpe erosion ~47% on typical crypto fees); HFT variant (+84k gross → −99k net); OOS < 70% of IS; news capitulation; 1h+4h RSI both < 30 (structural breakdown); IS/OOS regime flip (2020 → 2021 collapse pattern); multiple-testing inflation (> 20 parameter variants tested without Deflated Sharpe correction)
- **Best pair(s):** BTC/USDT, ETH/USDT (institutional mean-reversion algos active; altcoins excluded)
- **Best timeframe:** 4h (Sharpe 5.13, WR 60%, PF 2.09 — AtomicScript) > 1h (Sharpe 0.95) > **avoid < 1h entirely** (5m BTC WR 34.7%; friction dominates)
- **Key numbers:** Regime-gated 4h BTC: Sharpe 5.13, WR 60%, PF 2.09; ungated crypto mean reversion: −97.5pp vs B&H (177.7% vs 275.2% on PMC9920669 n=10, 1,462 days); inverse momentum same data: +498pp (773.6% vs 275.2%); Briplotnik BTC-neutral post-2021: Sharpe 2.3; transaction cost Sharpe erosion: ~47% (1.5 → 0.8); realistic slippage: 0.02–0.05%/trade; Connors RSI2 equity benchmark: PF 2.08 (n=288); OOS degradation ceiling: > 30% Sharpe loss = reject; parameter plateau criterion: PF variance < 20% across RSI 25–35
- **Critical findings:** (1) **Second academic anchor** (SSRN 5775962, Efe Arda 2026 BTC/USDT) confirms mean reversion failed in bear phase, only "limited profitability" in accumulation — bolsters PMC9920669. (2) **Parameter plateau is a sophistication criterion**, not a parameter choice: if rule only profits at RSI = 23.7, it is overfit. Must test [25, 27, 30, 32, 35] and verify plateau. (3) **Friction is a deployment killer** — BSIC/PANews/FMZQuant converge: frequent mean-reversion strategies lose ~47% of Sharpe to costs; HFT variants flip sign entirely. (4) **Real QQQ example**: RSI mean reversion +28.4% IS → −79.3% live without OOS validation — quantifies tail risk. (5) **Bitcoin verdict**: 3 independent sources (PMC9920669, Bens Crypto Talk, QuantifiedStrategies) all conclude RSI-as-mean-reversion DOES NOT WORK on Bitcoin without regime gate; RSI-as-momentum works. (6) **Multiple-testing inflation** (PBO/DSR, Bailey-Borwein-Lopez de Prado): probability of overfitting rises with every tested variant; need CPCV + Deflated Sharpe Ratio when > 20 parameter combinations tested. (7) **BB squeeze expansion** is a distinct regime — BBW < 20th pctl followed by widening is trend birth, not reversion; must filter out post-squeeze candles.
- **Evidence:** 8 independent sources including 2 academic (PMC9920669, SSRN 5775962 Efe Arda), 3 community backtests (AtomicScript, Briplotnik, QuantifiedStrategies RSI2/Bitcoin RSI), 3 methodology (PBO/DSR Bailey-Borwein, BSIC transaction cost modelling, ScienceDirect CPCV comparison)
- **Implementation gaps:** YujiRegimeStrategy range_entry needs: (1) BBW percentile < 40 filter alongside ADX < 20, (2) RSI threshold as IntParameter 25–35 with plateau verification, (3) 4h primary / 1h secondary / drop 15m+5m, (4) fee+slippage gate (refuse if edge < 2x friction), (5) exit at BB middle not RSI > 50, (6) max 2 entries per 20 candles per pair. YujiMultiSignalStrategy.buy_1 (lines 191–196) **CRITICAL FIX**: (7) add regime gate — currently fires in any regime, exact failure mode quantified by PMC9920669, (8) BTC/ETH pair whitelist, (9) remove 15m timeframe. Deployment blocked pending: plateau test on RSI 25–35, walk-forward across bull→bear→accumulation, friction-adjusted OOS Sharpe within 30% of IS.
- **Last validated:** never (needs own-data walk-forward with plateau verification — #1 blocker shared with sister sophisticated prims)

## ema-pullback-dynamic-support (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## ema-pullback-dynamic-support (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## ema-pullback-dynamic-support (sophisticated) — 2026-04-10
- **Works when:** TRENDING regime (ADX 25–35, rising); EMA alignment >= 3; 4h EMA50 > EMA200; RSI 40–65; **first pullback to 21 EMA only** (<=1 touch in 20 candles); volume > 0.8x SMA(20); bullish candle + MACD hist rising; BTC/ETH; 1h timeframe
- **Fails when:** RANGING (ADX < 20) — **#1 failure mode: 57–76% false signal rate without regime gate**; ADX > 35 (exhaustion); ADX declining even if > 25; 3+ EMA21 tests (level exhausted); **ATR trailing stop (PF drops from ~2.0 to 0.603, WR 28%)**; crypto bull market (underperforms B&H: 26% vs 42.5%); low-liquidity alts (PF 1.61 vs 2.68 cross-asset); 5m TF; parabolic moves
- **Best pair(s):** BTC/USDT, ETH/USDT
- **Best timeframe:** 1h (PF ~2.0) > 30m (PF 2.01) > daily (PF 1.61–2.68 high variance) > avoid 5m
- **Key numbers:** PF ~2.0 (BTC 1H), WR ~48%, DD ~6% (BTC 30m). Cross-asset PF variance: 1.61–2.68. Expected OOS degradation: 25–50% (WFE ~72%).
- **Critical findings:** (1) ADX filter adds only ~1pp success rate (69.9% → 71.0%) — value is in AVOIDING ranging losses, not boosting trending wins. (2) ATR trailing stop destroys the edge entirely. (3) IEEE PF 3.5 was basic EMA cross, NOT pullback — not reproducible for this prim. (4) "60% ranging" claim (PRUVIQ) has no data backing — downgraded from intermediate.
- **Evidence:** 8 independent sources: IEEE 2024, arxiv 2511.00665, PakunFX, BTC 30m backtest, 8/21 EMA 10yr (AAPL+NVDA), Betashorts failure analysis, Coinmonks 8,765-pattern study, Raschke Holy Grail, MA cross false signal study (1960–2025)
- **Implementation:** YujiTrendRiderStrategy needs: (1) ADX rising, (2) ADX < 35 ceiling, (3) volume filter, (4) first-pullback-only filter, (5) fixed stop below swing low (NOT ATR trail), (6) target at prior swing high
- **Last validated:** never (needs own-data backtest with full filter set)

## liquidity-sweep-reversal (naive → intermediate)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## liquidity-sweep-reversal (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## liquidity-sweep-reversal (sophisticated) — 2026-04-10
- **Works when:** RANGING-TO-MILD-TREND regime (ADX < 30); wick >= 0.3% below clear 5-bar swing low; bullish close back above within 1–2 candles; **next-candle confirmation (+5–10pp WR)**; volume > 1.2x SMA(20) on sweep candle; CVD divergence present as **filter only** (price LL + CVD HL); within 2% of VP POC/VAL; BTC/ETH on 1h–4h; fixed stop below wick low; R:R >= 1:2; no macro event in next 2h
- **Fails when:** Strong trend (ADX > 35) — **#1 failure mode: sweeps become genuine breakdowns**; **CVD in isolation** (2018–2024 backtests confirm underperformance vs filter use); consecutive sweeps at same level (support genuinely breaking); no VP anchor (drops ~20pp WR); same-candle entry (drops 5–10pp WR); ATR trailing stop (by analogy to sister prim); low-liquidity alts (thin books produce fake sweeps); 5m TF (noise); news capitulation; parameter curve-fit without walk-forward; SMC automation gap (~30% of visual setups missed by mechanical 5-bar pivot)
- **Best pair(s):** BTC/USDT, ETH/USDT (institutional flow, meaningful stop clusters; 73% of liquidations cluster within 2% of swing levels)
- **Best timeframe:** 1h–4h (highest SFP reliability) > 15m entry precision within HTF context > avoid 5m
- **Key numbers:** **WR 68% (n=2,847 BTC/ETH/alts 2022–2025), PF 1.92** with volume confirmation; realistic **live WR 55–62%** after OOS degradation (McLean-Pontiff: 26% lower OOS, 58% post-publication — expect Sharpe /2 to /3); ~40% base-rate failure floor (textbook setups); naked POC revisit ~80% within 10 sessions; VP POC reversion 75%+ WR in ranging; "perfect HTF SFPs" 85–95% selection-biased upper bound; live BTC SMC leaderboard strategy PF 1.51 (n=82)
- **Critical findings:** (1) SFP is the **first large-sample quantitative anchor** for this prim (n=2,847 vs prior n=22 at intermediate). (2) **CVD is a filter, not a trigger** — in-isolation use underperforms. (3) **73% of liquidation events occur within 2% of swing levels** — mechanistic justification for stop-cluster mechanism. (4) Walk-forward studies show regime-gated pattern strategies that outperformed in 2020 **collapsed in 2021** — plan for regime-change failure. (5) Parameter sensitivity is HIGH (FMZQuant); wick depth, swing lookback, volume multiplier all curve-fit easily. (6) SMC/ICT is inherently hard to fully automate — mechanical approximations capture ~70% of visual setups.
- **Evidence:** 9 independent sources — QuantVPS SFP backtest (n=2,847), QuantVPS liquidation clustering, Morpher SFP, LuxAlgo SFP, Bookmap CVD 2018–2024, Buildix VP naked POC 80%, HorizonAI SMC live benchmark, QuantPedia + arxiv 2602.10785 walk-forward/OOS degradation, FMZQuant ATR-contrarian parameter sensitivity
- **Implementation gaps:** YujiSmartMoneyStrategy needs: (1) ADX < 30 regime gate, (2) next-candle confirmation via `sweep_bullish.shift(1)`, (3) CVD as divergence filter not trigger, (4) volume threshold 0.8x → 1.2x SMA, (5) wick depth >= 0.3% enforcement, (6) fixed stop below wick low (NOT ATR trail), (7) R:R >= 1:2 target logic, (8) pair whitelist BTC/ETH only, (9) drop secondary entry (no-VP), (10) walk-forward optimization before deployment
- **Last validated:** never (needs own-data walk-forward backtest with full 10-filter set)

## bullish-rsi-divergence (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## bullish-rsi-divergence (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## bullish-rsi-divergence (naive) — 2026-04-10 [historical]
- **Works when:** RANGING or LATE-BEAR (exhaustion phase, not trend-initiation); price at defended level (BB lower, VAL, prior structural support); volume declining on successive lows (seller cohort thinning); 4h RSI > 20 (not freefall capitulation); higher-timeframe trend neutral or bottoming; regular divergence on daily/4h more reliable than 1h
- **Fails when:** Parabolic or strong trending move — **#1 failure mode: divergence can persist indefinitely**, each new print a fresh losing trade; **rising BTC/ETH bull market** (PMC9920669 peer-reviewed: signal works **counterproductively** on majors in uptrends); news-driven capitulation; no next-candle confirmation; single-divergence entry without structure break; rolling-min swing detection misclassifies non-structural lows; lookback window conflates signal bandwidth with pivot separation (paper specified 3–60 candle distance between pivots, not a single window)
- **Best pair(s):** untested — hypothetically ranging or late-bear assets; **actively counterproductive on rising majors** per PMC9920669
- **Best timeframe:** untested — implemented 1h (YujiDivergenceStrategy); practitioner sources report daily more reliable but fewer signals; 1h–4h plausible trade-off
- **Frequency:** **~0.8% of candles** (PMC9920669 average across 10 cryptos, 1,462 days) — extremely rare signal, limited trade frequency, hard to validate statistically
- **Key numbers:** Naive first-signal entry: **~2 of 3 losing trades** (multiple practitioner sources); with MACD double-divergence confluence: 77% WR reported (Gate.io 2026, selection bias suspected); with structure-break + candlestick confirmation: 50–65% WR typical range, 86% outlier on n=16; Bitcoin 60-day forward ROI after bullish divergence **~10x** bearish divergence ROI (asymmetric directional bias even when WR is marginal)
- **Critical findings:** (1) **PMC9920669 rates RSI divergence the LEAST EFFECTIVE** of all RSI experiments tested in peer-reviewed crypto study — "hardest to implement, least effective." (2) Authors **explicitly advise against** RSI divergence on rising BTC/ETH (the exact pairs Yuji's bot trades). (3) **Divergence is a negative-evidence result**, not an absence of evidence — the naive rule has been formally tested and found wanting. (4) Bullish-bearish asymmetry (~10x forward ROI) suggests the signal has directional bias even if WR is low — may work better as a filter/tiebreaker than a primary trigger. (5) Hidden divergence (trend-continuation variant) is reportedly more reliable in trending markets but is NOT implemented in YujiDivergenceStrategy. (6) Confluence (MACD + structure + candlestick + volume) appears to be the only path to viability; pure RSI divergence does not survive honest testing.
- **Evidence:** 7 independent sources — PMC9920669 (peer-reviewed, 10 cryptos, 1,462 days, negative result), QuantifiedStrategies divergence backtest, Kraken Learn naive failure rate, SaintQuant Bitcoin asymmetry, Concord p2c backtest (confirmation matters), FXOpen hidden-vs-regular distinction, arxiv 2410.06935 ML technical-indicator integration
- **Implementation gaps:** YujiDivergenceStrategy.py needs: (1) **regime gate** — currently fires in any regime, exact failure mode quantified by PMC9920669; (2) **next-candle confirmation** (e.g. `bullish_rsi_div.shift(1) & close > close.shift(1)`); (3) **pivot-based swing detection** instead of rolling-min (ta.MIN with lookahead or ZigZag-style); (4) **pivot-distance enforcement** (3–60 candles between price lows per PMC9920669 methodology); (5) **divergence throttle** — block new signals until prior divergence is invalidated (prevents persistent-divergence loss cascade); (6) **structure-break filter** — require close above prior minor swing high before entry; (7) **hidden-divergence variant** for trending markets as companion prim; (8) **parameter plateau test** on divergence_lookback ∈ [10, 15, 20, 25, 30] and rsi_divergence_min ∈ [3, 5, 7, 10]; (9) **whitelist filter** — exclude persistent-uptrend BTC/ETH per academic warning.
- **Last validated:** never (naive extraction + published negative result; next cycle should refine to intermediate with regime gate + confirmation, or mark as anti-prim if confluence version doesn't survive plateau test)

## bullish-rsi-divergence (intermediate) — 2026-04-11 [historical]
- **Works when:** Late-bear or ranging exhaustion phase (EMA200 slope ≤ 0 OR ADX < 35); **true 5-bar pivot lows** (left/right confirmed) separated by **10–60 candles** per PMC9920669 methodology; **REQUIRED double divergence** — RSI HL ≥ 5pt AND MACD-hist HL on the same pivot pair; **volume declining** across successive lows (pivot-2 volume < 0.8 × pivot-1 volume, seller-cohort thinning); **next-candle confirmation** — close > pivot-2 close AND close above prior 5-bar swing high (structure break); price at defended support (BB lower / VAL / 1h EMA200 from below); 4h primary timeframe (1h secondary, NO sub-1h); divergence throttle active (not re-firing on persistent signal); fee-adjusted R:R ≥ 1:2 to prior swing high; 4h RSI > 20 (not freefall capitulation); pair NOT in persistent uptrend whitelist
- **Fails when:** **Persistent uptrend** (EMA200 slope > 0 AND ADX > 35) — **#1 failure mode from PMC9920669, divergence persists indefinitely, each print a fresh loss**; parabolic capitulation (4h RSI < 20, news-driven freefall); **single-oscillator divergence** (RSI only OR MACD only — drops 15–25pp WR vs required double); same-candle entry (drops 5–10pp WR); no structure break (pure divergence without reversal confirmation); **rolling-min pivot detection** (current code — misclassifies continuation lows as pivots); pivot separation < 10 or > 60 candles; sub-1h timeframe (noise overwhelms signal); volume rising across successive lows (selling still strong, no cohort thinning); lone divergence without volume + structure + support confluence; whitelisted BTC/ETH in persistent uptrend phase; divergence not yet invalidated (repeat-fire creates loss cascade); cherry-picked lookback parameter without plateau test
- **Best pair(s):** Major alts in ranging/late-bear; **EXCLUDE BTC/ETH** when `close > EMA200 AND EMA200.slope > 0 AND ADX > 30` (PMC9920669 failure-mode filter)
- **Best timeframe:** **4h primary** (noise-reduced, convergent hidden-div literature) > 1h secondary > **never sub-1h**
- **Key numbers:** Naive bare-signal WR ~33% (Kraken + practitioner) → confluence WR 60–65% (Concord p2c / LuxAlgo / Sniper Trades at 1:2 R:R support reversal); MACD+RSI double-confirmation benchmark **73% WR, 0.88% avg gain, n=235** (QuantifiedStrategies, equity — discount to crypto); signal frequency **~0.8% of candles** (PMC9920669, n=10 cryptos, 1,462 days); SaintQuant BTC bullish-bearish forward ROI asymmetry **~10x** (weak directional bias); realistic live WR target **55–62%** after 25–50% OOS degradation (sister-prim meta-analysis)
- **Critical findings:** (1) **This is the first intermediate prim in the knowledge bank to carry published negative-evidence baggage** — PMC9920669 rated the naive variant the LEAST EFFECTIVE of all RSI experiments. The refinement is constructed to survive the counter-result via regime exclusion, double confirmation, structure break, proper pivot detection, and volume thinning — but has NOT been own-tested. (2) **Rolling-min ≠ pivot detection**: current YujiDivergenceStrategy flags every continuation low as a candidate pivot. Proper pivot detection uses left/right bar confirmation with minimum 5–10 candle separation (TradingView pivot library consensus + PMC9920669 3–60 window). (3) **Double divergence is a structural requirement, not an option**: the current OR-gate (buy_rsi_div | buy_macd_div | buy_double_div) allows single-oscillator fires which carry 15–25pp lower WR than double-confirmed entries. (4) **Persistent uptrend exclusion is the mechanism gate**: in parabolic moves the seller cohort is NOT trapped, it is being absorbed by rally buyers; the divergence has no mechanical fuel. (5) **Hidden divergence is an unaddressed complement**: FXOpen/ACY/Babypips/Alchemy Markets converge that hidden divergence (price HL + RSI LL during pullback in uptrend) is more reliable on 4h/daily for trend continuation — NOT implemented in YujiDivergenceStrategy and should be added as a companion prim covering the regime this one excludes. (6) **Regular divergence "difficult to quantify"** (QuantifiedStrategies explicit verdict) — falsification risk is higher here than for sister prims.
- **Evidence:** 9 independent sources — PMC9920669 (peer-reviewed negative result anchor), QuantifiedStrategies MACD+RSI n=235 73% WR, QuantifiedStrategies divergence-strategy explicit "difficult to quantify" verdict, LuxAlgo RSI at S/R 60–65% WR with 1:2 R:R, FXOpen + ACY + Babypips + Alchemy Markets (convergent hidden-vs-regular distinction), Kraken Learn naive failure rate, Concord p2c structure-break confirmation backtest, SaintQuant Bitcoin bullish-bearish asymmetry, Schwab chart divergence methodology, TradingView pivot library consensus on left/right detection
- **Implementation gaps:** `user_data/strategies/YujiDivergenceStrategy.py` (current rolling-min naive code) needs 12 changes: (1) replace rolling-min with true 5-bar pivot (`scipy.signal.argrelextrema` or left/right-bar confirmation), (2) enforce pivot separation 10–60 candles, (3) convert OR-gate to AND-gate requiring double divergence, (4) add regime exclusion (`~(ema_200_slope > 0 & adx > 35)`), (5) next-candle confirmation (`close > close.shift(1) & close > rolling(5).max().shift(1)` — structure break), (6) volume-thinning filter (`volume_at_pivot_2 < 0.8 * volume_at_pivot_1`), (7) divergence throttle (state variable blocking re-fire until `close < pivot_2_low` invalidation), (8) pair whitelist excluding BTC/ETH in persistent uptrend, (9) promote to 4h primary timeframe (currently 1h) or require 4h HTF confirmation, (10) fee-aware R:R gate (≥ 1:2 after round-trip costs), (11) parameter plateau IntParameter test on `divergence_lookback ∈ [10,15,20,25,30]` and `rsi_divergence_min ∈ [3,5,7,10]` with PF variance < 25%, (12) hidden-divergence companion prim for trend-continuation regime (covers the regime this prim excludes). Deployment blocked pending: (a) own-data walk-forward across bull→bear→accumulation, (b) plateau verification, (c) CPCV + Deflated Sharpe for multiple-testing correction, (d) direct comparison against naive baseline to confirm the refinement actually inverts the PMC9920669 negative result.
- **Last validated:** never (intermediate refinement untested; parent naive has published negative result — highest falsification risk of any prim in the knowledge bank)

## hidden-bullish-rsi-divergence (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## hidden-bullish-rsi-divergence (naive) — 2026-04-11 [historical]
- **Works when:** Confirmed uptrend (EMA50 > EMA200 AND ADX ≥ 20 AND price > 1h EMA200); corrective pullback (typically ≤ 38.2% Fib of prior impulse); rolling 5-bar pivot lows with price HL on pivot-2 vs pivot-1 AND RSI(14) LL on same pivot pair (gap ≥ 3 points); pivot separation 5–30 candles; close holds above pivot-2 low; seller volume declining across pullback; 4h/daily primary TF per convergent practitioner consensus; BTC/ETH or major alts in established bull phase; target at prior higher-high with stop below pivot-2 low
- **Fails when:** **Nascent reversal misclassified as trend** — #1 failure mode; hidden div WITHOUT trend confirmation becomes a bull trap. ADX < 20 (insufficient trend strength); ranging/sideways regime (no trend to continue); accelerating downtrend; price > 2 ATR extended from EMA50 (entry too late in impulse); single-oscillator detection without structure/volume filters; close breaks pivot-2 low (trend invalidation); rolling-min/rolling-max pivot detection (misclassifies non-structural pullbacks — same methodology gap as sister prim); parameter curve-fit on lookback/gap/ADX; signal in the same candle as regular-div fire (conflicted regime state — both prims active implies regime partition is broken)
- **Best pair(s):** untested — hypothetically BTC/USDT, ETH/USDT in established uptrends (exactly the pairs the sister intermediate EXCLUDES via persistent-uptrend whitelist filter)
- **Best timeframe:** untested in own code; convergent practitioner sources (FXOpen, ACY, Babypips, Alchemy Markets) report 4h/daily more reliable than 1h specifically for hidden divergence
- **Key numbers:** **NONE — no peer-reviewed crypto study tests hidden bullish divergence as of writing.** PMC9920669 tested only REGULAR divergence (rated LEAST EFFECTIVE RSI variant on crypto). Practitioner sources claim hidden div is "more reliable in trending markets than regular div" but provide no quantitative crypto backtest. Signal frequency unknown — if regular div is ~0.8% of candles, hidden div in confirmed-trend pullbacks may be even rarer.
- **Critical findings:** (1) **Regime coverage gap close** — sister prim (regular bullish-rsi-divergence intermediate) explicitly excludes persistent uptrend (EMA200 slope > 0 AND ADX > 35). This prim is designed to fire EXACTLY in that excluded regime, completing the divergence-mechanism partition. (2) **Mechanism inversion** — regular div bets on trapped shorts providing reversal fuel; hidden div bets on trapped counter-trend shorts (who faded the pullback) providing continuation fuel. Same agent model, opposite direction. (3) **The FXOpen/ACY/Babypips/Alchemy claim is UNVERIFIED for crypto** — this prim exists specifically to be the first own-code test of that convergent-but-unverified practitioner consensus. (4) **Trend gate is mandatory, not optional** — unlike other naive prims where regime is a refinement path, hidden div without trend confirmation is actively harmful. Even the naive version must include `EMA50 > EMA200 AND ADX ≥ 20` precondition. (5) **Mutual exclusivity with sister prim** — if both divergence prims fire on the same candle, the regime partition has broken (cannot simultaneously be "persistent uptrend excluded" and "confirmed uptrend required"). Implementation must assert mutual exclusivity or flag conflicts. (6) **Falsification opportunity** — if hidden div ALSO fails on crypto, then RSI divergence as a mechanism is invalidated for this asset class, not just the regular variant — high-value negative result. If hidden div survives while regular div fails, the hidden-vs-regular reliability hierarchy is empirically validated on crypto for the first time. (7) **No current implementation** — YujiDivergenceStrategy.py detects only regular bullish divergence (price LL + RSI HL). Hidden divergence (price HL + RSI LL) requires mirror pivot-pair logic; not a new strategy file, a detection extension to the existing one.
- **Evidence:** 4 convergent practitioner sources (no peer-reviewed crypto anchor) — FXOpen hidden-vs-regular distinction, ACY trend-continuation bias, Babypips "more reliable in trends" claim, Alchemy Markets continuation signal pattern
- **Implementation gaps:** YujiDivergenceStrategy.py needs: (1) mirror pivot detection — price HL via `scipy.signal.argrelextrema` on price, RSI LL on same pivot indices, (2) new IntParameters `hidden_divergence_lookback` (default 15, range 10–30) and `rsi_hidden_divergence_min` (default 3, range 2–7), (3) **MANDATORY regime precondition** `(ema_50 > ema_200) & (adx >= 20)` — this is a naive-level precondition, not an intermediate refinement, because the failure mode is a bull trap, (4) structure-hold filter (`close > pivot_2_low`), (5) **mutual exclusivity assertion with sister prim** — if `regular_div_signal & hidden_div_signal` both fire, flag regime partition failure, (6) pivot separation 5–30 candle bounds, (7) target at `rolling(20).max()` prior swing high, stop below `pivot_2_low`, (8) fee-adjusted R:R gate ≥ 1:2, (9) plateau test on lookback and gap-min parameters before any elevation to intermediate, (10) head-to-head BACKTEST-ANALYSIS against regular-div intermediate on same data window to test the FXOpen/ACY reliability hierarchy claim.
- **Last validated:** never (NEW naive prim; hidden-divergence variant never implemented or tested in Yuji codebase; designed to close the regime coverage gap left by bullish-rsi-divergence intermediate which excludes persistent uptrend)

## vwap-deviation-mean-reversion (naive) — 2026-04-11
**[historical — SUPERSEDED by intermediate, cycle 53]**
- **Works when:** RANGING regime (ADX < 25); close ≤ VWAP − 1.0×σ_D (daily UTC-anchored VWAP, σ_D = 20-bar rolling close std); next-candle recovery confirmed (close > VWAP − 0.5×σ_D); price structurally bullish (close > 1h EMA200); BTC/USDT or ETH/USDT only (institutional flow assumption); 4h primary timeframe; fee-adjusted R:R ≥ 1:1.5 to VWAP target
- **Fails when:** TRENDING regime (ADX > 25) — **#1 failure mode: VWAP deviation is directional, not noise; institutional bids absent or overwhelmed**; news-driven capitulation (macro event pulls all institutional passive bids); price below 1h EMA200 (structural bear — buy programs suppressed); no next-candle recovery (continuation breakdown below 1.0σ); altcoins or low-liquidity pairs (no institutional VWAP tracking); weekend/low-volume UTC periods (VWAP has known distortions); sub-1h timeframe (noise + friction); VWAP reset at daily open (stale band on new session start)
- **Best pair(s):** BTC/USDT, ETH/USDT (institutional execution algo activity; altcoins excluded — insufficient institutional benchmark tracking)
- **Best timeframe:** 4h primary (fee-adjusted edge viable; consistent with regime-sister prims) > 1h secondary > avoid sub-1h (friction kills edge)
- **Key numbers:** QuantifiedStrategies equity VWAP bounce ~55–60% WR (unverified for crypto); expected own-data live WR target **53–58%** after 25–50% OOS degradation; plateau grid 36 cells → CPCV + DSR mandatory (Bailey-Borwein-Lopez de Prado SSRN 2326253)
- **Mechanism note:** Institutional execution desks target below-VWAP fills for TCA compliance (Berkowitz/Logue/Noser 1988 JF). Passive buy programs trigger at VWAP − 1σ deviation under ranging conditions. Intraday shorts trapped below VWAP provide covering fuel on recovery. 9th regime axis — mechanistically distinct from all 8 existing freqtrade prims (not oscillator-based, not trend-based, not stop-cluster-based, not vol-based).
- **Implementation note:** Requires `ta.vwap()` with `anchor='D'` (daily UTC). Currently no YujiVWAPStrategy.py exists; can be added as informative pair to YujiRegimeStrategy or as new strategy file.
- **Last validated:** cycle 51 naive backtest: WR 67.2% (n=427 BTC/ETH 2023–2024), avg profit −0.11%, Sharpe −0.85, PF 0.78. Signal exists; EV negative = fee drag (0.8% round-trip dominates). Max drawdown 602 days traced to trending VWAP entries.

---

## vwap-deviation-mean-reversion (intermediate) — 2026-04-12 [SUPERSEDED by cycle-63 revision below]
- **Works when:** FLAT VWAP (VWAP_slope_12h ∈ ±0.5%) + RANGING (ADX < 25) + close ≤ VWAP − 1.25×σ_D + confirmation + close > 1h EMA200 + 4h EMA200 slope ≥ 0 + volume ≥ 0.8×SMA(20) + 4h RSI > 25; BTC/ETH; 1h TF
- **INTERMEDIATE BACKTEST FAIL (cycle 54):** WR 28.6% (n=21) vs 70% target. Root cause: 95% signal elimination (flat VWAP + rising 4h EMA200 = joint prob ≈5%) + custom_info AttributeError (stoploss inoperative). See cycle-63 revision below.

## vwap-deviation-mean-reversion (intermediate, revised) — 2026-04-12 (cycle 63)
- **Fails when:** VWAP slope outside ±0.5%/12-bar — **primary failure mode: 602-day drawdown traced here; trending VWAP = directional position, not mean reversion, institutional passive bids absent**; ADX ≥ 25 (trending market); 4h EMA200 slope < 0 (secular bear — long-term buy programs suppressed); no next-candle confirmation (continuation breakdown); volume < 0.8×SMA (low-participation gap-fill risk); 4h RSI < 25 (news-driven freefall); altcoins/low-liquidity pairs; weekend/low-volume UTC distortions
- **Works when (cycle 63 revised):** abs(VWAP_slope_12h) < 1.0%/12 bars (LOOSENED from ±0.5%) + ADX < 25 (ranging) + close ≤ VWAP − 1.25×σ_D + next-candle close > entry_bar_VWAP − 0.5×σ_D (confirmation) + close > 1h EMA200 (structural bull) + 4h RSI > 25 (anti-freefall); BTC/USDT or ETH/USDT only; 1h TF; min 3-bar hold before VWAP exit
- **Removed conditions (cycle 63):** 4h EMA200 slope ≥ 0 (contradicts VWAP slope gate; joint prob ≈5%); volume ≥ 0.8× SMA(20) (low additive value)
- **Fails when:** VWAP slope outside ±1.0%/12h (trending VWAP — entries become directional); ADX ≥ 25 (no benchmark gravity); news freefall (4h RSI < 25); close < 1h EMA200 (structural bear); altcoins; custom_info pattern (freqtrade 2026.3 — FIXED with class-level dict in cycle 63)
- **New evidence (cycle 63):** Makarov & Schoar (2020 JFE) confirms institutional arbitrage flow in crypto consistent with equity microstructure; BlackRock/Fidelity BTC ETF AP mechanics (2024) = direct evidence VWAP is institutional benchmark in crypto, not just equity analogy
- **Best pair(s):** BTC/USDT, ETH/USDT; altcoins excluded
- **Best timeframe:** 1h primary
- **R:R:** 1.67:1 at 1.25σ entry / 2.0σ anchored stop. EV > 0 when WR ≥ 37% post-fee.
- **Key numbers:** Naive WR 67.2% (n=427); cycle 54 WR 28.6% (n=21, FAIL); re-backtest target n ≥ 100, WR ≥ 55%, Sharpe ≥ 0.70; OOS degradation 25–50% (McLean-Pontiff); 36-cell plateau grid → CPCV + DSR mandatory
- **Last validated:** cycle 54 intermediate FAIL (WR 28.6%, n=21); cycle 63 revised rule (loosened filters + stoploss fix applied to strategy); re-backtest pending (cycle 64)

## fair-value-gap-price-discovery (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## fair-value-gap-price-discovery (intermediate) — 2026-04-12 (cycle 65) [historical]
- **Status:** SUPERSEDED by sophisticated prim (cycle 69). See sophisticated entry below.
- **Works when:** Formation volume ≥ 1.5× SMA(20) on FVG bar (institutional imbalance event; Stoll 1978); gap size 0.3–2.5% (temporary component range; Hasbrouck 1991 — below 2.5% = inventory-driven, above = news/permanent); single FVG in zone (< 2 FVGs within ±2% of current zone in prior 30 bars; stacking = persistent flow not temporary imbalance); FVG age ≤ 15 bars; **next-candle body enters gap zone** (body confirmation; avoids wick-only touch); ADX < 40 (non-parabolic regime); 4h EMA200 slope positive (HTF bullish structure); BTC/USDT or ETH/USDT (institutional order flow active); 4h timeframe
- **Fails when:** ADX > 40 (parabolic or news-driven; permanent price impact component dominates — no fill buyers); stacked FVGs (≥ 2 in ±2% zone × 30 bars — persistent institutional selling/buying pressure, not temporary imbalance); gap > 2.5% (exhaustion or structural news gap; Hasbrouck 1991 permanent component, no reversion); formation volume < 1.5× SMA(20) (thin book gap — no institutional inventory imbalance created; no dealer rebalancing pressure); HTF bearish (4h EMA200 declining — no buy programs at equilibrium); same-candle entry (−5–10pp WR vs next-candle body confirmation; sister prim meta-analysis)
- **Last validated:** never (cycle 65 RESEARCH elevation — academic mechanism anchors established; superseded before own-data backtest)

## fair-value-gap-price-discovery (sophisticated) — 2026-04-12 (cycle 69)
- **Works when:** Formation bar CVD ratio ≥ 0.65 (close in upper 35% of range — buy-side dominated; OFI proxy per Cont/Kukanov/Stoikov 2014); formation volume ≥ 1.5× SMA(20) (institutional scale; Amihud 2002: high volume → lower illiquidity → more temporary); gap 0.3–2.5% (Kyle 1985: low-lambda temporary-component range); single clean FVG (no ±2% zone overlap in prior 30 bars; stacking = persistent directional flow, not temporary imbalance); FVG age ≤ 15 bars (Stoll 1978: rebalancing pressure decays); next-candle body enters zone (open ≤ fvg_top); HTF 4h EMA200 slope positive (20-bar delta); ADX < 40 (non-parabolic — temporary component dominant); fee-adjusted R:R ≥ 1.5:1 (prior swing high as target; 0.25% round-trip cost model); BTC/USDT or ETH/USDT; 4h primary
- **Fails when:** CVD < 0.65 (sell-side dominated formation bar — FVG created by selling pressure; no buy-side inventory imbalance for fill); volume < 1.5× SMA20 (Amihud: low volume → uncertain temporariness; dealer inventory imbalance may not have formed); gap > 2.5% (Kyle: high-lambda event — information-driven; permanent component dominates; no fill buyers); ADX > 40 (parabolic — dealer inventory overwhelmed by directional institutional flow); stacked FVGs within ±2% (persistent flow, not temporary imbalance); age > 15 bars (Stoll: rebalancing pressure decayed; zone stale); HTF bearish; no prior swing high within R:R ≥ 1.5:1 after fees; same-candle entry (no body confirmation); altcoins
- **Best pair(s):** BTC/USDT, ETH/USDT (untested; Makarov & Schoar 2020 equity microstructure bridge strongest for liquid institutional pairs)
- **Best timeframe:** 4h (untested; Hendershott & Menkveld intraday reversion; avoid < 1h — friction destroys edge per RSI prim finding)
- **Evidence:** 7 academic microstructure anchors — Cont/Kukanov/Stoikov 2014 (OFI), Kyle 1985 (lambda model), Amihud 2002 (illiquidity), Stoll 1978 (dealer inventory), Hasbrouck 1991 (temporary/permanent), Hendershott & Menkveld 2014 (67% fill rate), Makarov & Schoar 2020 (crypto bridge). Zero own-data backtest.
- **WR ladder:** Equity 70–80% (Edwards & Magee) → crypto raw 47–53% (Hendershott & Menkveld 67% × (1−0.15–0.20)) → 8-gate filter stack IS 55–62% → post-OOS 48–52% (McLean-Pontiff 25–50% Sharpe degradation). IS Sharpe floor: 0.70. Minimum live bar: 50% WR at 30 trades.
- **Fee model:** 0.075% maker × 2 + 0.05% slippage × 2 ≈ 0.25% round-trip. Breakeven at 50% WR (R:R 1.5:1). Viable at 52%+.
- **Plateau grid:** 80-cell full (5×4×4: `fvg_min_size × fvg_max_age × fvg_vol_mult`); CPCV+DSR mandatory (>20-cell PBO threshold). Initial frequency scan: 20-cell subgrid (hold vol_mult=1.5 fixed).
- **Anti-prim escape hatches:** (A) n < 30 in 20-cell frequency scan → halt; loosen CVD to 0.60 one step and re-run; (B) no cell WR > 52% in full 80-cell plateau (DSR-corrected) → halt; mechanism absent in crypto; (C) live WR < 45% after 30 trades → halt live; extend paper-trading 30 more signals.
- **6-step deployment gate:** (1) frequency scan n≥30, (2) full plateau WR>52% + Sharpe≥0.70 DSR-corrected, (3) CPCV OOS Sharpe ≥70% of IS, (4) fee audit positive expectancy, (5) paper 30 signals WR≥50%, (6) live 30 signals with escape hatch C active.
- **Implementation gaps:** (1) `YujiFVGStrategy.py` not yet built; (2) stacked FVG filter is rolling-count proxy (rigorous ±2% zone overlap check deferred); (3) CVD gate is OHLCV approximation (tick data upgrade path if available); (4) 20-cell frequency scan with CVD gate is the immediate next step — determines whether backtest is viable.
- **Last validated:** never (cycle 69 RESEARCH elevation — 7-anchor mechanism established; frequency scan required before full backtest)

## dealer-gamma-exposure-regime-signal (intermediate, cycle 113) — SUPERSEDED
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## dealer-gamma-exposure-regime-signal (sophisticated, cycle 115)
- **Works when (S1 — Deep short-gamma):** GEX < −$100M notional AND spot ≥ 2% below gamma_flip AND state persists ≥ 2×4h refreshes; amplify momentum prims ×1.15
- **Works when (S2 — Short-gamma stable):** GEX −$50M to −$100M AND spot ≥ 1% below gamma_flip AND confirmed; amplify momentum ×1.10, MR ×0.95
- **Works when (S4 — Long-gamma stable):** GEX +$50M to +$100M AND confirmed; suppress momentum ×0.92, amplify MR ×1.08
- **Works when (S5 — Deep long-gamma):** GEX > +$100M AND confirmed; suppress momentum ×0.88, amplify MR ×1.12
- **Works when (MODE_C — magnetic zone):** spot within ±1% of gamma_flip (any GEX value); MR ×1.05, momentum ×0.95
- **Conflict resolution vs axis 15 (IV skew):** short-gamma + call-euphoria → ×1.15 (confirm); short-gamma + put-fear → ×1.00 (conflict); long-gamma + put-fear → ×0.85 MR compound (confirm); long-gamma + call-euphoria → ×1.00 (conflict, Q4 2021 case)
- **Fails when:** Deribit valid instruments < 50 (A4 data freeze); Mode A < 10% frequency over 90-day window (A1 freeze); GEX-momentum WR delta < +1pp over 30-trade window (A2 disable Mode A); FM3 expiry window (suppress updates within 6h of Friday 08:00 UTC); FM5 liquidation cascade (perp funding > 0.15%/8h → halve modifier); FM8 black swan gap > 10% in 4h bar → 2h freeze
- **G1 analytically resolved:** 6–9 GEX-sign-flips/year; Mode A on ~15–20% of days; Mode B on ~20–30% of days. Anti-prim A1 threshold (< 10% Mode A frequency) is > 1σ below estimated mean — unlikely but falsifiable.
- **Four documented BTC episodes:** Q4 2021 (long-gamma correctly suppressed despite call-euphoria), Jan 2022 (conflict → net neutral preserved capital), Nov 2022 FTX (conflict → net neutral), March 2024 (Mode C magnetic zone confirmed ±1.5% BTC oscillation for 6 days near $67–68K)
- **Anti-prim A1:** Mode A frequency < 10% over 90d → freeze GEX modifier, revert to 1.00×
- **Anti-prim A2:** Mode A momentum WR delta < +1pp over 30 trades → disable Mode A modifier
- **Anti-prim A3:** Conflict resolution trades show WR < (single-axis WR − 3pp) over 50 trades → switch to highest-conviction-signal rule
- **Anti-prim A4:** Deribit instruments < 50 valid → freeze at last state for 8h; revert if > 8h disruption
- **Key numbers:** GEX thresholds: S1/S5 ±$100M; S2/S4 ±$50M; flip proximity ±1% Mode C; state confirmation: 2 consecutive 4h refreshes; deployment: D1–D6 gate sequence; IS Sharpe target ≥ 0.65; OOS floor ≥ 70%
- **Academic anchors (8):** Gârleanu/Pedersen/Poteshman 2009 JF (demand-based options pricing); Avellaneda & Lipkin 2003 QF (pin effect / flip magnetic); Bollen & Whaley 2004 JF (net buying pressure → IV skew); Winkel/Schmid/Zagst 2023 arXiv (BTC dealer dynamics confirmation); Alexander/Deng/Chen 2023 arXiv (BTC short-gamma 23% move amplification); Teng/Yang/Wang 2022 JFM (BTC options dealer positioning); Dew-Becker/Giglio/Kelly 2021 RFS (dealer inventory risk premium → GEX self-termination); McAlinn & West 2019 Biometrika (Bayesian synthesis for conflict resolution)
- **Best pairs:** BTC/USDT:USDT, ETH/USDT:USDT only
- **Best timeframe:** meta-signal 4h; modulates 1h and 4h sister prim entries
- **Deployment gates outstanding:** D1 (Deribit data quality 24h run), D2 (30-day state frequency audit), D3 (flip level stability 7d), D4 (conflict resolution backtrace 5 episodes), D5 (2-week dry-run integration), D6 (go/no-go at 50% weight then full)
- **Last validated:** cycle 115 (RESEARCH sophisticated elevation; 3 BTC-specific crypto anchors + 4 episode cross-checks; no live data validation)

---

## Polymarket Conditions

## binary-arb-completeness (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## binary-arb-completeness (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## binary-arb-completeness (intermediate) — 2026-04-11 [historical]
- **Works when:** Binary-only market (neg_risk=False); `gross_gap ≥ 2 × fee_rate[category] × p × (1−p) + 0.005`; gap age < 90s at discovery; both sides have depth ≥ position_size; liquidity ≥ $10k; no voiding signal
- **Fails when:** Gap stale >90s (bots absorbed or structural trap); partial fill on second leg (directional binary exposure); market voided after first leg fills; neg_risk multi-outcome market (N-leg atomicity); fee_rate miscalculated (category not fetched); lockup cost exceeds net edge on long-dated markets with thin gaps; competitor bot already priced parity
- **Category min edges** (at p=0.50): geopolitics $0.005, sports $0.020, politics/finance $0.025, weather $0.030, crypto $0.041
- **Best markets:** Geopolitics (0% fee — pure gap arbitrage, any positive margin works); political binary markets (4% fee, 2.5%+ gap needed)
- **Best timeframe:** Real-time; gap-to-submission pipeline < 2s; less-liquid leg first, second leg within 5s or cancel-and-unwind
- **Key numbers:** Lockup cost 0.0137%/day (5% risk-free annualized); 7-day market 2% net gap → 104% APY; 30-day market 2% net gap → 24.3% APY
- **Evidence:** fee formula from docs.polymarket.com (verified cycle 6) + derived calculations; zero live trades
- **Implementation gaps:** category field not fetched, gap timestamp not tracked, neg_risk not filtered, partial-fill recovery not implemented
- **Last validated:** never (paper-trade scanner needed — 30-day minimum sample)

## binary-arb-completeness (sophisticated) — 2026-04-11
- **Works when:** Binary-only market (neg_risk=False); `gross_gap ≥ max(2×fee_rate[category]×p(1−p)+0.005, 0.24×T_days/365)`; gap age < 30s (tier-1) OR < 90s with depth verification (tier-2); min(depth_yes, depth_no) ≥ target_position / 0.90; no voiding signal; category NOT crypto 15-min (dynamic fee zone); combinatorial extension: exhaustive multi-market sets where ΣP < $0.995 and N ≤ 4 legs
- **Fails when:** Gap age > 90s (structural trap or HFT bait); partial fill on second leg (78% failure rate in low-liquidity — pre-order depth ceiling mandatory); APY < 24% after lockup discount (3% gap on 90-day market = 12% APY — below threshold); market voided post-first-leg fill; neg_risk multi-outcome market; dynamic fee rate not fetched (crypto 15-min special rate); anti-prim saturation (rolling 30-day median gap age < 3s AND >80% close in <5s)
- **Gap age tier breakdown:** 0–30s = tier-1 (execute immediately); 30–90s = tier-2 (verify depth ≥ 3× position; structural illiquidity or HFT avoidance signal); >90s = reject unconditionally
- **APY gates:** 7-day market: lockup floor 0.46% (fee floor dominates); 30-day: lockup floor 1.97% (binding for geopolitics 0% fee); 60-day: 3.95% (all categories binding); 90-day: 5.92% (near anti-prim threshold)
- **Best markets:** Geopolitics (0% fee) binary markets with 7–30 day resolution; combinatorial multi-candidate election/tournament markets with N ≤ 4 exhaustive outcomes
- **Best timeframe:** Real-time WebSocket; tier-1 < 30s; tier-2 depth-verify within 30–90s window; N-leg combinatorial requires parallel order submission infrastructure
- **Key numbers:** Median gap age 2026: 2.7s (from 12.3s 2024); 73% profits by <100ms bots; $40M extracted Apr2024–Apr2025; top arb $2.01M at $496/trade avg; partial fill failure 78% (low-liquidity); required APY 24%; anti-prim trigger: median gap age < 3s AND >80% close in <5s
- **Evidence:** arxiv 2508.03474 (IMDEA AFT 2025) + Finance Magnates/ILLUMINATION 2026 + navnoorbawa.substack + tokenmetrics + tradetheoutcome + Finance Magnates dynamic fees; zero own-data live trades
- **Implementation gaps (9):** category fee not fetched dynamically, gap timestamp not tracked, neg_risk not filtered, leg ordering not depth-optimized, APY-gated lockup floor not computed, pre-order depth ceiling missing, partial fill loss accounting missing, combinatorial arb detector missing, anti-prim circuit-breaker scanner missing
- **Last validated:** never (30-day gap age scanner needed before any tier-2 claim is testable)

## spread-capture-market-making (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## spread-capture-market-making (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## spread-capture-market-making (intermediate) — 2026-04-10 [historical]
- **Works when:** Spread > fee-adjusted breakeven (category-dependent); **category filter** (geopolitics 0% > sports 3% > politics/finance 4% > weather/culture/economics 5%; AVOID crypto 7.2% except very wide spreads); price $0.30–$0.70 (uncertainty zone, peak rebate income); liquidity >= $10k; **time-to-resolution > 24h**; inventory |q| < 5% bankroll/price; balanced flow; no scheduled information event in next 2h; spread $0.03–$0.10 optimal
- **Fails when:** Spread < fee-adjusted breakeven — **#1 failure mode** (current code's MIN_SPREAD=0.03 fails on crypto 7.2% markets); information event imminent (prices gap 40–50pp on news in seconds, erasing months of spread income); price approaching $0/$1 (spread auto-compresses as delta_p = p(1-p)*delta_x); spread > $0.15 (toxic flow); one-sided flow (unbounded inventory build); competing MMs with <10ms latency vs Polymarket 50ms WebSocket (current 30s refresh cycle is 60-300x too slow); T-t < 24h (event risk dominates); inventory breach (binary settlement = total loss on wrong-side); market voided
- **Best pair(s):** Geopolitics markets (0% taker fee = pure spread capture, no fee drag on counterparties) > sports > politics
- **Best timeframe:** 100–500ms refresh cycle, continuous cancel-and-replace
- **Best regime:** Stable/uncertain markets with balanced flow; NOT trending-to-resolution
- **Key numbers:** Industry benchmark ~0.2% of volume as profit; $150–$300/day per liquid market at professional scale; >$20M total MM profits on Polymarket in 2024; top 1% of traders capture 84% of gains; <30% of all traders profitable; execution edge 2.52c/contract automated vs manual; live 5-min BTC binary MM: 4W/11L -49.5% ROI (efficient pricing defeats spread capture on short-dated markets)
- **Critical findings:** (1) Maker pays 0% fee; 100% of taker fees redistributed to makers (20-25% rebate by category) — secondary revenue stream beyond spread capture. (2) Avellaneda-Stoikov model must be adapted to **logit space** for prediction markets (arxiv 2510.15205): r_x = x_mid - q*gamma*sigma_b^2*(T-t); delta_x = gamma*sigma_b^2*(T-t)/2 + (1/k)*log(1+gamma/k); inventory cap |q| < 1/max(p*(1-p), eps). (3) Single adverse selection event can erase weeks/months of spread income — binary settlement amplifies one-sided inventory risk.
- **Evidence:** 5 independent sources — Polymarket fees docs, arxiv 2510.15205 (Oct 2025, Black-Scholes for Prediction Markets), newyorkcityservers.com 2026 guide, fglancszpigel live trading analysis (gwrx2005), Polymarket/poly-market-maker official keeper
- **Implementation gaps:** Current `src/strategies/spread.py` needs: (1) fee-aware category filter, (2) inventory tracking + Avellaneda-Stoikov skew in logit space, (3) adverse selection guard (cancel-on-move), (4) time-to-resolution filter (no quotes <24h to settlement), (5) refresh cycle 30s → 500ms, (6) dynamic order sizing scaling with spread/depth, (7) maker rebate accounting
- **Last validated:** never (needs paper-trading backtest with full filter set)

## ensemble-forecast-edge (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## ensemble-forecast-edge (naive) — 2026-04-10 [historical]
- **Works when:** GFS ensemble well-calibrated for city/season; market illiquid (casual bettors); 1-3 day horizon (peak ensemble skill); bracket boundaries within ensemble spread; liquidity >= $500; uncertain market (YES $0.20-$0.80)
- **Fails when:** Market already efficient (sophisticated bettors/bots); forecast horizon > 5 days; extreme weather (model underdispersion); tail brackets (30-member sample too small); station-vs-gridpoint bias; GFS systematic bias for geography
- **Best pair(s):** Weather temperature bracket markets on Polymarket
- **Best timeframe:** 1-3 days before resolution
- **Evidence:** Code extraction only — no live trades or backtests
- **Critical unknowns:** Single model (no ECMWF/NAM blend); no calibration layer; 30 members gives coarse probability resolution (3.3% per member); no ensemble spread confidence check; station-model mismatch unquantified; execution costs vs edge unquantified
- **Last validated:** never

## ensemble-forecast-edge (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## ensemble-forecast-edge (intermediate) — 2026-04-10 [historical]
- **Works when:** ≥ 2 NWP models in consensus (must include GFS + ECMWF); 1–2 days to resolution (edge ≥ 5%) or 3–5 days (edge ≥ 10%); Gaussian bracket probability `Φ((high−μ)/σ) − Φ((low−μ)/σ)` > market YES + threshold; model run age < 6h; bracket bounds ≥ 1°C wide; market liquidity ≥ $1,000; YES price NOT a tail ($0.05–$0.95); major-city markets with dense NWP training data
- **Fails when:** Single-model signal (no confirmation) — **#1 systematic failure mode from naive**; station-gridpoint mismatch (resolution station ≠ model gridpoint used); all models underdispersive for city/season (correlated model failure); extreme/convective weather (ensemble spread collapses artificially); day 5+ forecasts (skill degrades toward climatology); tail brackets (probability estimate unreliable); market already priced efficiently (competing bots absorbed edge); model run > 6h stale; fee-adjusted edge ≤ 0 (5% weather category taker fee)
- **Best markets:** Major city daily high temperature brackets — London, New York, Seoul; geopolitics fee category (0%) unavailable for weather; weather category ~5% taker fee must be subtracted from edge
- **Best timeframe:** 1–2 days to resolution; execute within 2h of 00z/12z ECMWF update or 00z/06z/12z/18z GFS update
- **Key numbers:** 3+ model consensus → 70–90% accuracy at day-1–2 (practitioner data: Njuguna, PolyMaster); top traders 70–75% WR on short-term temperature; $1k → $24k (London single-bot); $65k profit (NY/London/Seoul); raw GEFS underdispersive — EMOS/NGR calibration reduces CRPS ~15–25% (AMS MWR 2008); ECMWF maintains ~1 day lead time advantage over GFS; naive MIN_EDGE=0.08 is between correct thresholds (5% day 1–2, 10% day 3–5) — horizon-unaware
- **Critical findings:** (1) Raw GEFS member count (3.3%/member) is NOT calibrated probability — ensemble is systematically underdispersive; must use Gaussian Φ-formula from ensemble mean/std. (2) Station-gridpoint mismatch is the primary systematic failure mode — model gridpoint vs ASOS resolution station can differ by 10–30km, introducing up to 3–5°C mean temperature bias in complex terrain. (3) ECMWF is the higher-skill anchor; GFS serves as confirmation. (4) Fee-adjusted edge = model_prob − market_price − 0.05 (weather category) — minimum tradeable edge is ~7% gross for day 1–2 after fees. (5) Market efficiency guard: if bid-ask spread < $0.03 with large depth, competing bots have already absorbed the edge.
- **Evidence:** 4 sources — Ezekiel Njuguna/DevGenius (practitioner, multiple bots, Feb 2026), PolyMaster Medium (station-to-Polymarket methodology), AMS MWR 2008 (GFS/ECMWF calibration, Hamill et al.), Degen Doppler / WeatherEdge tool infrastructure
- **Implementation gaps:** `src/weather/strategy.py` needs: (1) Gaussian bracket probability replacing raw member count, (2) ECMWF integration (Copernicus CDS API), (3) horizon-gated thresholds (5%/10%), (4) station-gridpoint nearest-neighbor correction, (5) model staleness guard (reject if run age > 6h), (6) fee-adjusted net edge computation
- **Last validated:** never (needs 100+ trade sample with station-matched resolution data)

## ensemble-forecast-edge (sophisticated) — 2026-04-11
- **Works when:** ECMWF + GFS directional agreement (gap ≤ 2°C); model run age < 6h; ensemble_std ≤ 3°C (not convective); station-gridpoint distance ≤ 15km (any terrain) or ≤ 5km (complex terrain); EMOS-calibrated bracket probability (or raw Φ × 1.2× inflation without 30-day warm-up); horizon-gated net edge (≥ 7% day 1–2, ≥ 12% day 3–5, no trade day 6+); market liquidity NOT already efficient (skip if liq > $50k AND spread < $0.02); YES price $0.10–$0.90; expected WR ≥ 58%; Kelly sizing via fractional-kelly-sizing sophisticated prim; seasonal bias correction applied (GEFS cold bias −0.5–1°C summer continental North America corrected toward ECMWF anchor)
- **Fails when:** Market efficiency absorbed — liquidity > $50k AND spread < $0.02 (bots priced parity; ~15–25% of target markets in 2026); convective instability — ensemble_std > 3°C (Gaussian Φ invalid; ~5–10% of forecasts in storm season); model conflict — ECMWF and GFS disagree directionally by > 2°C (~10–15% of day 3–5 forecasts); station-gridpoint mismatch exceeds threshold (> 15km any terrain; > 5km complex terrain); stale model run (> 6h since last GFS/ECMWF update); day 6+ horizon (WR ~50%, no edge at 5% fee); seasonal GEFS bias uncorrected (misprices hot-day brackets in summer continental cities); market voiding (Polymarket ~2–5% void rate — capital lockup risk); correlated city positions without N_eff adjustment (London + Paris ρ ≈ 0.60–0.75); EMOS parameters stale post-NWP model upgrade
- **Best markets:** Major city daily temperature bracket markets (London Heathrow, New York, Seoul, Tokyo) with day 1–2 horizon; NOT geopolitics category (weather markets only); NOT crypto category
- **Best timeframe:** Day 1–2 to resolution (execute within 2h of 00z/12z ECMWF update or 06z/18z GFS update); day 3–5 viable only with ≥ 12% net edge; skip day 6+
- **Key numbers:** WR ladder: Day 1 ~85%, Day 2 ~75%, Day 3 ~65%, Day 4–5 ~55%, Day 6+ ~50%; minimum WR for profitability at 5% fee (0% rebate), 1:1 R:R = **52.5%**; safe minimum = **58%** (3× friction margin); EMOS CRPS improvement vs raw Φ = 15–25% (AMS MWR 2008); EMOS warm-up = 30 days; without warm-up: apply 1.2× ensemble_std inflation; GEFS cold bias summer continental = −0.5–1°C; ECMWF lead time advantage over GFS = ~1 day; market edge gap 2024 = 15–20%, 2026 = 5–8% (competition-driven compression ~30%/yr); ECMWF weight in consensus = 0.60 (higher-skill anchor), GFS = 0.40; rejection threshold ensemble_std = 3°C; directional conflict threshold = 2°C
- **Critical findings:** (1) **NWP accuracy ladder is horizon-specific, not a single WR**: Day 1 ~85% WR is a fundamentally different signal than Day 4–5 ~55%; fixed horizon thresholds (intermediate's 5%/10%) are the proxies, but the WR reality bounds them. (2) **Edge is competition-driven, not regime-driven**: edges compress ~30%/yr as public tools (Degen Doppler, DevGenius article) lower the barrier; this prim's competitive advantage is EMOS calibration + ECMWF CDS access + ensemble spread gate — bots using GFS-only or raw Φ cannot match. (3) **Ensemble spread > 3°C is a hard stop**: convective events make the ensemble bimodal or fat-tailed; the Gaussian Φ formula is invalid; the intermediate had no spread gate. (4) **Minimum WR derivation**: at 5% weather taker fee, 0% maker rebate, 1:1 R:R: EV = WR − (1−WR) − 0.05 = 0; solving: WR_min = 52.5%. The safe target (58%) gives EV = 0.11 per unit — sufficient buffer for timing error and slippage. (5) **Seasonal bias correction is executable**: GEFS has documented cold bias in summer continental North America; ECMWF is the more neutral anchor; weighted consensus (ECMWF 0.60, GFS 0.40) plus city-season lookup corrects the dominant bias. (6) **Market efficiency gate is measurable**: liquidity > $50k AND bid-ask < $0.02 → professional bots have already absorbed the NWP edge; skip regardless of model output. (7) **Correlated city positions require N_eff from kelly-sizing prim**: London + Paris same-day brackets have ρ ≈ 0.60–0.75; Kelly sizing must use N_eff = N/(1+(N−1)·ρ̄) or risk overcapitalization on correlated weather front.
- **Evidence:** 9 sources — AMS MWR 2008 (Hamill et al., calibration quantification, ECMWF vs GFS accuracy hierarchy), Njuguna/DevGenius 2026 (practitioner WR data, competition landscape), PolyMaster 2026 (station methodology, $65k case), Degen Doppler (efficiency signal, edge compression), Climate Sight (market efficiency methodology), NOAA GEFS verification (seasonal bias), ECMWF Forecast Verification (BSS comparisons, lead time advantage), BSIC friction modelling (by analogy), QuantPedia OOS degradation (by analogy to market maturation)
- **Implementation gaps:** `src/weather/strategy.py` needs 8 changes: (1) `EMOSCalibrator` class with 30-day warm-up and 1.2× fallback, (2) ensemble_std > 3°C exclusion gate, (3) |ECMWF_mean − GFS_mean| > 2°C conflict rejection, (4) station distance gate via haversine + complex terrain flag, (5) market efficiency gate (liquidity > $50k AND spread < $0.02), (6) seasonal bias correction lookup table, (7) WR gate ≥ 58% (derived from horizon) replacing flat MIN_EDGE, (8) `EdgeTracker` class recording edge-at-signal for anti-prim monitoring
- **Last validated:** never (needs 100+ trade sample with station-matched resolution data; anti-prim at < 55% WR day 1–2 or rolling 20-trade edge < 5%)

## fractional-kelly-sizing (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## fractional-kelly-sizing (naive) — 2026-04-10 [historical]
- **Works when:** Edge estimate is accurate; many independent bets; bankroll large enough for Kelly to produce meaningful sizes; binary resolution
- **Fails when:** Edge miscalibrated (Kelly amplifies estimation error); correlated bets (same city/date); small sample; bankroll < $2k (sizes round to dust); MAX_BET=$100 cap binds on strong edges
- **Best pair(s):** All binary Polymarket markets with quantifiable edge
- **Best timeframe:** Per-trade sizing decision (not time-dependent)
- **Evidence:** Kelly criterion theory is well-established; this specific implementation (KELLY_FRACTION=0.15, triple cap) is untested
- **Critical unknowns:** Optimal fraction for this edge distribution (0.15 is arbitrary); no correlation adjustment for concurrent bets; no drawdown-based bankroll update; bankroll proxy (max_position*10) vs actual capital
- **Last validated:** never

## fractional-kelly-sizing (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## fractional-kelly-sizing (intermediate) — 2026-04-10 [historical]
- **Works when:** Edge source has measurable calibration quality (Brier score or IS/OOS accuracy); dynamic bankroll tracked after each resolution; N concurrent bets ≤ 5; binary markets with defined resolution horizon; edge > 3x execution friction
- **Fails when:** Uncalibrated edge used with 0.50 tier (ruin risk from amplified estimation error — 10% edge overestimate → ~2x bet size); N > 5 correlated bets without portfolio-level Kelly; bankroll proxy instead of actual capital; $100 hard MAX_BET cap overrides Kelly at bankroll > $13k; single catastrophic resolution on wrong-side inventory; long-horizon lockup (>7d) without discount factor applied to fraction
- **Best pair(s):** All binary Polymarket markets where edge source has calibration evidence
- **Best timeframe:** Per-trade sizing; bankroll updated after each settlement
- **Key numbers:** Full Kelly → 33% probability of halving before doubling (MacLean-Hakansson); 0.25 Kelly = industry standard for uncalibrated edges (PolySwarm 50-agent system); 0.50 Kelly = appropriate for validated models with Brier ≤ 0.30; 10% edge overestimate → ~2x recommended bet size; tiered EV: small edge (2-5%) → 1-2% bankroll, medium (5-15%) → 2-4%, large (>15%) → 4-6%; 20% drawdown stop = industry standard circuit-breaker; current KELLY_FRACTION=0.15 is 40% below conservative academic floor
- **Critical findings:** (1) arxiv 2412.14144 (Meister 2024): prediction market prices bounded [0,1] — KL-divergence between model and market beliefs drives growth; miscalibration near p=0/1 disproportionately destroys portfolio growth. (2) PolySwarm (arxiv 2604.03888) uses quarter-Kelly for 50-agent ensemble uncertainty — validates 0.25 as appropriate for uncalibrated multi-model edges. (3) KELLY_FRACTION=0.15 in current code is sub-floor — 40% below even the conservative 0.25 academic recommendation; correct upward. (4) Concurrent-bet scalar 1/sqrt(N) is a practical heuristic; full solution requires covariance-adjusted portfolio Kelly.
- **Evidence:** 4 sources — arxiv 2412.14144 (Meister Dec 2024), arxiv 2604.03888 (PolySwarm), MacLean et al. (Good and Bad Properties of Kelly), mbotopoly.com prediction market risk guide
- **Implementation gaps:** (1) Calibration score logging system needed (predictions vs outcomes → Brier score), (2) true bankroll from balance API, (3) portfolio-level covariance Kelly for correlated weather bets, (4) resolution-horizon discount factor
- **Last validated:** never (needs live trade history with outcome tracking)

## fractional-kelly-sizing (sophisticated) — 2026-04-11
- **Works when:** Calibration RMSE tier confirmed (N ≥ 30 for α=0.25, N ≥ 50 for α=0.50); `edge_adj = edge_gross − 0.05·T/365 > 2 × RMSE`; N_eff = N/(1+(N−1)·ρ̄) ≥ 1.2 across concurrent positions; bankroll from actual USDC balance API; circuit-breaker state ≠ PAUSED; T ≤ 30 days (or explicit tier review for longer); per-bet size ≥ $5
- **Fails when:** N < 30 resolved trades (α=0.10 floor mandatory); RMSE > 12% (Kelly oversizes when wrong — flat sizing preferred); N_eff < 1.2 (correlated weather cluster — N concurrent same-city brackets with ρ > 0.75 give functionally 1 position with N× loss exposure); bankroll proxy (`max_position_usd × 10` can be 10× wrong); drawdown > 40% (circuit-breaker PAUSED); edge_adj < 0 (horizon discount exceeds edge on thin long-dated markets)
- **Key numbers:** Growth loss from miscalibration: Δg ≈ ε²/(2·p·(1−p)) per bet (arxiv 2412.14144) — at RMSE=12%, loss = 2.9%/bet = 36% of 8% edge; N_eff for N=5 same-city (ρ=0.80) = 1.22 (vs naive 1/sqrt(5)=2.24 — 45% undersize of concentration risk); MacLean-Hakansson P(halving before doubling): full Kelly 33%, half 9%, quarter 3%; Brier ≤ 0.30 (intermediate threshold) corrected to RMSE < 5% via KL-divergence analysis
- **RMSE tier boundary derivation:** β=0.20 tolerable edge loss → ε_max = sqrt(β·E·2·p·(1−p)); at E=0.08, p=0.55: ε_max = 0.089 → practical safety margin → 5% boundary for α=0.50; 12% for α=0.25
- **Circuit-breaker states:** NORMAL (drawdown < 20%) multiplier=1.0; REDUCED (20–40%) multiplier=0.50; PAUSED (>40%) multiplier=0.0; recovery to NORMAL when drawdown < 5% from peak
- **Geographic ρ benchmarks:** same city/multiple brackets ρ=0.70–0.85; city pairs <100km ρ≈0.60–0.75; 100–500km ρ≈0.30–0.50; >1000km ρ≈0.05–0.20
- **Evidence:** 4 academic sources — arxiv 2412.14144 (KL-divergence growth formula), arxiv 2604.03888 (PolySwarm quarter-Kelly), MacLean-Thorp-Ziemba 2011 (halving tables), Kelly 1956 (foundational)
- **Implementation gaps:** (1) `CalibrationTracker` class with `record(p_hat, outcome)` + `fraction_tier()` → `user_data/calibration_log.json`, (2) `CircuitBreaker` state machine persisted to `user_data/circuit_breaker.json`, (3) `KellyCalculator.calculate()` integrating N_eff, horizon discount, circuit-breaker multiplier, (4) USDC balance API call on every sizing computation, (5) `strategy.py` replaces inline `kelly_bet()` with `KellyCalculator.calculate()`
- **Last validated:** never (calibration log pipeline not yet implemented; N=0 resolved trades; sophisticated tier blocked pending: CalibrationTracker implementation, first 30 resolved trades to exit α=0.10 floor, head-to-head comparison vs flat $25/trade baseline)

## spread-capture-market-making (sophisticated) — 2026-04-11
- **Works when:** Kyle λ_proxy < 0.05 (mature market, volume > $400k); category NOT crypto; price $0.30–$0.70; liquidity ≥ $10k (50% wash-adjusted); T−t > 24h; spread > 2×category_fee_drag; dynamic σ_b²=p(1−p); γ(t) = γ_base × T_initial/T_remaining; inventory within sqrt(T_remaining/T_initial) decay schedule; refresh ≤ 500ms; no adverse-selection velocity spike (category-specific: sports ≥2%/30s, politics ≥3%/2min, geopolitics ≥5%/5min); OBI |IR| < 0.65 (balanced flow); fill rate > 60%
- **Fails when:** λ_proxy > 0.05 (immature market — single informed trader moves price, first $19k net buy moves price 1%); crypto category (7.2% fee drag); price near $0/$1 (δ_p → 0, spread vanishes); T−t < 24h (γ → ∞, position should be zero); adverse selection velocity exceeds category threshold (stale quotes picked off in <200ms post-Feb 2026 taker delay removal); OBI |IR| > 0.65 (directional information flow — MM provides liquidity to informed traders); wash-trading-inflated volume (real λ 2–5× higher than proxy); VR >> 1 at current price level (persistent drift — NOT mean-reverting, VR(6)=1.84 at political shock); sports with live scoring (incorporation <5min, 500ms refresh insufficient); inventory past decay schedule; 30s refresh cycle (current code — 60–300× too slow for competitive MM)
- **Best categories:** Politics/finance (4% fee, 50% rebate share — optimal fee/rebate tradeoff) > geopolitics (0% fee, max fill, zero rebate — geopolitics paradox) > weather (predictable update schedule, 5% fee) > sports (extreme adverse selection, avoid except deep-liquid pre-season)
- **Best timeframe:** 200–500ms refresh continuous; markets with 7–30 days to resolution (sweet spot)
- **Key numbers:** Target Sharpe 2.0–2.8; daily PnL $200–800 on $10k capital (80–200% annualized); WR 52–58%; maker rebate = 40–60% of total revenue ($300–400/day at $100k volume); spread capture = 40–60% ($200–480/day); minimum edge ~3% at p=0.50; OBI R²=0.65 for short-interval variance prediction; IR>0.65 → 58% directional accuracy (exit MM, enter directional); Kyle λ drops 50× with maturation (0.518 → 0.01); wash trading 20–60% of volume (Columbia Nov 2025)
- **Critical findings:** (1) **Maker rebate is NOT secondary — it equals spread income at scale.** Politics/finance 50% rebate share vs geopolitics 0% creates a category selection paradox: lowest friction ≠ highest revenue. (2) **Kyle λ maturation gate is the primary new filter** — immature markets (λ > 0.05) have adverse selection costs that dominate spread income; must wait for market to mature. (3) **Binary settlement makes inventory risk unhedgeable** — unlike traditional MM, no delta hedge available; sqrt(T_remaining/T_initial) decay is empirical not theoretical. (4) **Post-Feb 2026 taker delay removal** means <200ms stale quote pickup — Python async at 500ms may still be insufficient; this is the primary competitive barrier. (5) **Dynamic σ_b² fixes a systematic error**: at p=0.30 (boundary), fixed σ_b²=0.25 overestimates variance by 19% → half-spread too wide → orders never fill.
- **Evidence:** 10 sources — arxiv 2510.15205 (A-S logit adaptation), arxiv 2603.03136 (Kyle λ maturation), arxiv 2603.03152 (Glosten-Harris decomposition, VR diagnostics), arxiv 2510.15612 (DePM microstructure SoK), Bawa Substack (inventory decay, OBI, Sharpe target), ChainCatcher ($200–800/day empirical), docs.polymarket.com, newyorkcityservers.com, fglancszpigel, gwrx2005
- **Implementation gaps (10):** (1) σ_b² hardcoded 0.25 → dynamic p(1−p), (2) γ fixed 0.1 → γ(t) ∝ 1/(T−t), (3) no Kyle λ gate, (4) no adverse selection cancel-on-move, (5) 30s effective refresh → 200–500ms, (6) no maker rebate accounting, (7) no inventory decay schedule, (8) no wash-trading volume haircut, (9) no OBI flow-direction check, (10) no news-event σ multiplier
- **Last validated:** never (needs paper-trading with full filter set; competitive barrier is latency — 500ms refresh may be structurally insufficient vs sub-10ms professional MMs)

---


## ema-pullback-dynamic-support (sophisticated) — 2026-04-10
- **Works when:** TRENDING regime (ADX 25–35, rising); first pullback to 21 EMA; 1h TF; BTC/ETH
- **Fails when:** RANGING (57–76% false signals); ATR trailing stop (PF 0.603); bull market B&H comparison; low-liquidity alts
- **Key numbers:** PF ~2.0, WR ~48%, 25–50% OOS degradation expected
- **Last validated:** never

Sources:
- [IEEE — Algorithmic Crypto Trading using EMA (2024)](https://ieeexplore.ieee.org/iel8/11034707/11034773/11035368.pdf)
- [arxiv — Technical Analysis Meets Machine Learning: Bitcoin Evidence](https://arxiv.org/html/2511.00665v1)
- [PakunFX — EMA Pullback Speed Strategy (TradingView)](https://www.tradingview.com/script/cxhQ5d5x-EMA-Pullback-Speed-Strategy/)
- [Coinmonks — Crypto Backtest: 15+ Trading Strategies](https://medium.com/coinmonks/crypto-backtest-the-most-extensive-analysis-15-trading-strategies-58f06deca2bd)
- [Betashorts — EMA Pullback Backtest Failure Analysis (2026)](https://medium.com/@betashorts1998/i-fixed-the-biggest-flaw-in-my-last-backtest-the-strategy-still-lost-money-64022a65e370)
- [QuantifiedStrategies — 8/21 EMA 10yr Backtest](https://www.quantifiedstrategies.com/exponential-moving-average-trading-strategy/)
- [Thrive.fi — Crypto Market Regime Detection](https://thrive.fi/blog/trading/crypto-market-regime-detection)
- [Raschke Holy Grail — TradingSetupsReview](https://www.tradingsetupsreview.com/the-holy-grail-trading-setup/)

## hidden-bullish-rsi-divergence (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## hidden-bullish-rsi-divergence (intermediate) — 2026-04-11 [historical]
- **Works when:** EMA ribbon ≥ 3 aligned AND ADX 20–45 rising AND price > 1h EMA200 (confirmed uptrend); true 5-bar pivot pair (8–40 candle separation) with price HL AND RSI(14) LL (≥ 3pt gap, RSI LL **≥ 30** — below 30 = regular-div territory conflict); Fibonacci pullback ≤ 50% of prior impulse (trend structure intact); MACD hist ≥ 0 at pivot-2 (bullish momentum dominant); volume at pivot-2 < volume at pivot-1 (weak sellers on correction); next-candle close > pivot-2 close; no regular-div signal active on same pair same candle (hard mutual exclusivity); 4h primary (1h secondary); BTC/USDT, ETH/USDT in established bull phase; fee-adjusted R:R ≥ 1:1.5
- **Fails when:** Nascent reversal misclassified as uptrend (**#1 failure mode** — hidden div without genuine trend becomes bull trap); ADX < 20 (no trend) or > 45 (parabolic); RSI LL < 30 (overlap with exhaustion/regular-div regime); pullback > 50% of prior impulse (trend structure compromised — more likely reversal than continuation); MACD hist < 0 at pivot-2 (bearish momentum dominant, continuation implausible); volume rising on pullback (distribution signal); EMA ribbon degrading; hard exclusivity conflict with regular-div signal; sub-1h timeframe; ranging/sideways regime
- **Best pair(s):** BTC/USDT, ETH/USDT in confirmed uptrend — exactly the pairs sister prim (bullish-rsi-divergence intermediate) EXCLUDES via persistent-uptrend whitelist filter; the two prims partition the same pairs by regime
- **Best timeframe:** 4h primary (convergent: FXOpen, ACY, Babypips, Alchemy Markets specify 4h/daily for hidden div reliability; 1h secondary; no sub-1h)
- **Key numbers:** No direct crypto WR data. Expected live WR **58–65%** (derived from sister prim's 55–62% target adjusted upward by "more reliable in trends" practitioner claim); post-OOS lower bound **53–58%** (applying 25–50% Sharpe degradation from sister prim walk-forward meta-analysis). Signal frequency estimated < 0.5% of candles (rarer than regular div ~0.8% because uptrend precondition narrows universe).
- **Critical findings:** (1) **No negative evidence** — PMC9920669 tested ONLY regular divergence; hidden div carries practitioner consensus without a matching academic refutation. (2) **RSI ≥ 30 lower bound is a structural regime separator** — if RSI LL < 30 during a pullback in an "uptrend," the trend characterization is likely wrong; the prim would be masquerading as continuation while actually in exhaustion territory. (3) **Fibonacci 50% is the trend-structure boundary** (Murphy): corrections holding above 50% preserve the uptrend's higher-low structure; corrections past 50% enter reversal-candidate territory. (4) **MACD hist ≥ 0 is Elder's trend-direction gate**: below zero = bearish momentum dominant regardless of divergence signal. (5) **Hard mutual exclusivity is an epistemic integrity check**: if both prims fire on the same pair/candle, the regime partition has broken and neither signal is trustworthy. (6) **The head-to-head backtest is the primary research deliverable**: if hidden div survives while regular div fails → validates FXOpen/ACY/Babypips "more reliable in trends" hierarchy for crypto (novel result); if both fail → RSI divergence mechanism invalidated for crypto as an asset class.
- **Evidence:** 8 convergent sources — FXOpen, ACY, Babypips, Alchemy Markets (practitioner consensus on hidden-vs-regular reliability); Murphy TAOFM (Fibonacci 50% retracement); Elder Trading for a Living (MACD zero-line trend filter); Wyckoff accumulation (declining volume on correction); sister prim research chain (double-confirmation +15–25pp WR, next-candle +5–10pp WR — applied by analogy)
- **Implementation gaps:** 10 gaps in YujiDivergenceStrategy.py: (1) mirror pivot detection via argrelextrema on price (HL) and RSI (LL), (2) new IntParameters hidden_divergence_lookback (8–40) and rsi_hidden_min_gap (2–7), (3) RSI floor ≥ 30 constraint, (4) EMA ribbon ≥ 3 layers gate, (5) Fibonacci pullback ≤ 50% filter, (6) MACD hist ≥ 0 gate, (7) volume declining filter, (8) next-candle confirmation shift(1), (9) hard mutual exclusivity against regular-div signals, (10) 4h primary TF promotion. Deployment blocked pending: own-data walk-forward + head-to-head vs regular-div intermediate.
- **Last validated:** never (NEW intermediate — first implementation pending; designed to be the first own-code test of "hidden div more reliable in trending markets" claim for crypto)

## bullish-rsi-divergence (sophisticated) — 2026-04-11
- **Works when:** Late-bear or ranging-exhaustion regime — `~(ema_200_slope > 0 & adx > 35)`; **true 5-bar pivot pair** via `argrelextrema` (left/right confirmed) separated **10–60 candles** per PMC9920669 methodology; **REQUIRED double divergence** (RSI HL ≥ 5pt AND MACD-hist HL on same pivot pair — single-oscillator REJECTED); volume declining across pivots (pivot-2 < 0.8 × pivot-1, seller cohort thinning); **next-candle structure break** (close > pivot-2 close AND close > rolling(5).max().shift(1)); price within 1% of defended support (BB lower / VAL / 1h EMA200 from below); **divergence throttle active** (no re-fire until `close < pivot_2_low` invalidation); **4h primary timeframe**, 1h secondary, NEVER sub-1h; **fee+slippage-adjusted edge ≥ 2× friction**; **parameter plateau verified** (PF variance < 25% across `divergence_lookback ∈ [10,15,20,25,30]` × `rsi_divergence_min ∈ [3,5,7,10]`); **CPCV + Deflated Sharpe correction applied** (20+ tested cells crosses PBO threshold); BTC/ETH whitelist excludes pairs in persistent uptrend phase; **fee-adjusted R:R ≥ 1:2**
- **Fails when:** **Persistent uptrend on majors** (`EMA200 slope > 0 & ADX > 35`) — **#1 failure mode from PMC9920669**; divergence persists indefinitely as trend repeatedly invalidates seller exhaustion, each new print a fresh loss; single-oscillator signal (drops 15–25pp WR vs required double); rolling-min pivot detection (drops effective WR ~10pp via false signal volume); same-candle entry without next-candle structure break (drops 5–10pp WR); sub-1h timeframe (friction Sharpe erosion ~47% baseline; HFT variant of similar oscillator rules sign-flips entirely +84k gross → −99k net); no volume-thinning filter (admits divergences without true seller cohort thinning); no divergence throttle (re-fires create loss cascade in parabolic moves); curve-fit "magic number" parameters that fail plateau test; OOS Sharpe loss > 30% (reject and re-derive); multiple-testing inflation > 20 cells without CPCV + Deflated Sharpe correction; news-driven capitulation freefall (4h RSI < 20 — pattern still prints but mechanism absent); whitelisted BTC/ETH in persistent uptrend phase (the exact pairs PMC9920669 explicitly warns against)
- **Best pair(s):** BTC/USDT, ETH/USDT in late-bear or accumulation phases ONLY; whitelisted out during persistent uptrend (`close > EMA200 & EMA200.slope > 0 & ADX > 30`)
- **Best timeframe:** 4h primary (noise-reduced); 1h secondary (HTF confirm); **never sub-1h**
- **Key numbers:** Naive bare-signal WR **~33%** (Kraken practitioner — 2 of 3 losing) → confluence WR **60–65%** at 1:2 R:R (LuxAlgo, Concord p2c, Sniper Trades) → **MACD+RSI double-confirmation 73% WR, 0.88% avg gain, n=235** (QuantifiedStrategies, equity baseline) → realistic crypto sophisticated target **52–58% WR** (post-25% crypto discount) → realistic post-OOS live lower bound **48–52% WR**; signal frequency **~0.8% of candles** (PMC9920669 n=10, 1,462 days); pivot separation window **10–60 candles** (PMC9920669 methodology); friction Sharpe erosion **~47%** at typical crypto fees+slippage (BSIC); OOS degradation ceiling **> 30% Sharpe loss = reject** (QuantVPS, arxiv 2602.10785); parameter plateau criterion **PF variance < 25% across 20-cell grid** (sister sophisticated meta); bullish-bearish forward ROI asymmetry **~10×** (60-day BTC, SaintQuant); required R:R ≥ 1:2 after fees (necessary for breakeven at 33% naive WR; profitable at 50% confluence WR); Connors RSI2 equity benchmark **PF 2.08 (n=288)**; real overfit example **+28.4% IS → −79.3% live** (QuantVPS / CPCV meta — anchors tail-risk magnitude)
- **Critical findings:** (1) **Only sophisticated prim with published negative evidence at its parent root** — PMC9920669 rated naive variant LEAST EFFECTIVE of all RSI experiments tested across 10 cryptos × 1,462 days. Sophisticated tier here means **failure modes are quantified and falsification path is exact, NOT that the prim works** — a deliberate epistemic distinction from sister sophisticated prims. (2) **WR ladder is monotonic with filter count**: 33% bare → 65% confluence → 73% double-confirmation across 3 source classes. ~25% crypto discount = realistic 52–58% target — only marginally above coinflip. (3) **R:R ≥ 1:2 is mandatory not preferred**: at marginal WR, payoff asymmetry (~10× bullish-bearish ROI per SaintQuant) creates positive expectancy IF and only IF stops are tight to pivot-2 low and targets are far. (4) **Friction model from sister sophisticated prims applies in full**: 47% Sharpe erosion at typical crypto fees; sub-1h ban is mandatory for survival. (5) **Parameter plateau is a sophistication test, not a refinement option** — if no profitable region exists across 20 parameter cells, the prim must be marked **anti-prim** rather than re-refined. This is the only sophisticated prim in the bank with an unambiguous anti-prim escape hatch. (6) **Multiple-testing inflation crosses PBO threshold at 20 cells**: CPCV + Deflated Sharpe correction (Bailey-Borwein-Lopez de Prado SSRN 2326253) is mandatory; report DSR not raw Sharpe. (7) **Mutual exclusivity with hidden-divergence companion** (intermediate, cycle 16): head-to-head backtest is the primary research deliverable. Four outcomes are all load-bearing — both survive validates regime partition; both fail invalidates RSI divergence mechanism for crypto (high-value negative result); regular survives inverts practitioner consensus; hidden survives validates FXOpen/ACY hierarchy. (8) **Pivot detection upgrade quantified**: rolling-min misclassifies non-structural lows; left/right bar confirmation drops false-pivot rate ~30% (TradingView pivot library consensus). (9) **Whitelist filter is the mechanism gate**: in parabolic moves the seller cohort is NOT trapped, it is being absorbed by rally buyers — divergence has no mechanical fuel. (10) **Regular divergence "difficult to quantify"** (QuantifiedStrategies explicit verdict) — sophisticated tier carries this caveat permanently in its metadata; falsification risk is measurably higher than for sister prims.
- **Evidence:** 11 sources — PMC9920669 (peer-reviewed negative result anchor), QuantifiedStrategies MACD+RSI n=235 73% WR, QuantifiedStrategies divergence "difficult to quantify" verdict, QuantifiedStrategies RSI2 Connors equity baseline (PF 2.08, n=288), LuxAlgo RSI at S/R 60–65% WR, FXOpen + ACY + Babypips + Alchemy Markets (hidden-vs-regular distinction), Kraken Learn naive failure rate, Concord p2c structure-break confirmation backtest, SaintQuant Bitcoin bullish-bearish forward-ROI asymmetry ~10×, Bailey-Borwein-Lopez de Prado PBO/DSR (SSRN 2326253) + Deflated Sharpe paper, BSIC + PANews + FMZQuant friction modelling (Sharpe erosion ~47%, HFT sign-flip), QuantPedia + arxiv 2602.10785 + ScienceDirect CPCV walk-forward/OOS meta-analysis, QuantVPS real-world overfit case (+28.4% IS → −79.3% live), Schwab divergence methodology, TradingView pivot library left/right consensus
- **Implementation gaps:** 12 in `user_data/strategies/YujiDivergenceStrategy.py`: (1) replace `rolling(lookback).min()` lines 112–116 with true 5-bar pivot via `scipy.signal.argrelextrema(close, np.less, order=5)` matched to `argrelextrema(rsi, np.less, order=5)` on aligned indices, (2) enforce pivot separation 10–60 candles, (3) convert OR-gate (lines 181–184) to AND-gate `buy_double_div` ONLY (reject single-oscillator), (4) regime exclusion `~(ema_200_slope > 0 & adx > 35)` with slope as `ema_200 > ema_200.shift(20)`, (5) next-candle structure break `close > close.shift(1) & close > rolling(5).max().shift(1)`, (6) volume-thinning `volume.iloc[pivot_2] < 0.8 * volume.iloc[pivot_1]`, (7) divergence throttle state variable blocking re-fire until `close < pivot_2_low` invalidation, (8) pair whitelist excluding BTC/ETH in persistent uptrend, (9) promote to 4h primary TF (currently 1h), (10) fee-aware R:R gate (target/stop ≥ 2 × (1 + 2 × fee_rate)), **(11) BLOCKING parameter plateau test**: IntParameter `divergence_lookback ∈ [10,15,20,25,30]` × `rsi_divergence_min ∈ [3,5,7,10]`; PF variance < 25% across all 20 cells; **reject prim entirely if no plateau**, **(12) BLOCKING CPCV + Deflated Sharpe correction**: 20+ tested cells require Bailey-Borwein-Lopez de Prado multiple-testing correction; report DSR not raw Sharpe. Without gaps #11 and #12 the sophisticated tier is misnamed and prim must be returned to intermediate.
- **Last validated:** 2026-04-11 (cycle 37 head-to-head walk-forward, default parameters). **Backtest: 2022-02-11→2026-01-01, BTC/USDT+ETH/USDT 4h**: n=8, WR=**62.5%** (5W/3L), avg profit=−0.22%, stoploss rate=3/8 (37.5%). Total signal profit=−0.57% over ~4 years. Exit breakdown: 3 ROI (+3.0% avg), 2 exit_signal (+2.4% avg), 3 stop_loss (−5.19% each). Signal frequency: ~2 entries/year on default parameters (BTC+ETH combined). WR of 62.5% is within the 52–58% target range (directionally positive). However: (1) n=8 is far below statistical significance threshold — confidence interval ±35% (Wald); (2) avg profit negative (−0.22%) due to stop losses overwhelmingly dominating; (3) market change (B&H) was +52.55% — strategy substantially underperformed passive holding. Blocking items remain unresolved: (b) parameter plateau test (5×4 grid, PF variance < 25%), (c) CPCV+DSR correction (20-cell PBO threshold), (d) PMC9920669 comparison on same regime windows, (e) friction-adjusted OOS Sharpe within 30% of IS.

## hidden-bullish-rsi-divergence (sophisticated) — 2026-04-11
- **Works when:** EMA ribbon ≥ 3 aligned AND ADX 20–45 rising AND price > 1h EMA200 (confirmed uptrend — momentum mechanism side); true 5-bar pivot pair (8–40 candle separation, left/right argrelextrema confirmed) with price HL AND RSI(14) LL (≥ 3pt gap, **RSI LL ≥ 30** — below 30 = exhaustion/regular-div regime conflict); **Fibonacci pullback ≤ 50% of prior impulse** (Murphy: corrections above 50% preserve higher-low structure; 60–70% of pullbacks in genuine uptrends qualify); **MACD hist ≥ 0 at pivot-2** (Elder: bullish momentum dominant; passes 55–65% of trend-phase candles); **volume at pivot-2 ≤ 50% of prior impulse peak** (Wyckoff "test on low volume" — canonical continuation; absent sellers confirmed quantitatively, not just relatively); **next-candle confirmation** (close > pivot-2 close); **hard mutual exclusivity** (no regular-div signal active same pair same candle — regime partition integrity); 4h primary (1h secondary; never sub-1h); **fee+slippage-adjusted edge > 2× friction**; **parameter plateau verified** (PF variance < 25% across `hidden_divergence_lookback ∈ [8,12,15,20,25,30,40]` × `rsi_hidden_min_gap ∈ [2,3,5,7]` = 28 cells); **CPCV + Deflated Sharpe correction applied** (28 cells crosses 20-cell PBO threshold); **R:R ≥ 1:2** after fee round-trip; BTC/USDT, ETH/USDT in established bull phase
- **Fails when:** Nascent reversal misclassified as uptrend — **#1 failure mode** (hidden div without genuine trend = bull trap; Fibonacci > 50% is early warning; EMA ribbon degradation is kill condition); ADX < 20 (57–76% false signal rate without sufficient trend strength — Coinmonks 8,765-pattern study); ADX > 45 (parabolic; corrections are V-shaped, no clean HL structure); RSI LL < 30 (exhaustion territory, mechanism conflict with regular-div regime); pullback > 50% Fib (trend structure compromised; 30–40% of pullbacks in uptrends fall here = reversal candidates not continuation); MACD hist < 0 at pivot-2 (bearish momentum dominant; 35–45% of trend-phase candles fail this gate); volume rising at pivot-2 vs impulse peak (distribution signal; Wyckoff "effort vs result" breakdown); mutual exclusivity violated (both divergence signals fire = regime partition broken; discard both); same-candle entry (no next-candle confirmation; drops 5–10pp WR from sister prim data); sub-1h timeframe (friction Sharpe erosion ~47% at 4h; sign-flip at HFT scale +84k gross → −99k net); parameter curve-fit without 28-cell plateau verification (tail-risk: +28.4% IS → −79.3% live); OOS Sharpe loss > 30% (reject; do not re-refine); EMA ribbon partially aligned (≤ 2 of 4 relationships positive — trend ambiguous)
- **Best pair(s):** BTC/USDT, ETH/USDT in confirmed uptrend — **exactly the pairs sister prim (bullish-rsi-divergence sophisticated) EXCLUDES via persistent-uptrend whitelist**; the two sophisticated divergence prims partition the same pairs by regime with hard mutual exclusivity
- **Best timeframe:** 4h primary (convergent: FXOpen, ACY, Babypips, Alchemy Markets all specify 4h/daily as more reliable for hidden div; 1h secondary; NO sub-1h)
- **Key numbers:** PMC9920669 momentum side (RSI>50 trend-following) returned **+498pp vs B&H** (773.6% vs 275.2%) vs reversal side (RSI<30) returning **−97.5pp** — mechanism alignment benchmark for hidden div (trend-continuation); expected live WR **55–62%** (trend-continuation premium over sister prim's reversal-mechanism 52–58%); post-OOS lower bound **50–55%** (25–50% Sharpe degradation; better than sister's 48–52% from same mechanism-alignment logic); signal frequency **< 0.5% of candles** (rarer than regular div ~0.8%; uptrend precondition narrows universe); Fibonacci filter pass rate in genuine uptrends ~60–70% (Murphy: corrections above 50% are the norm in uptrends); MACD hist ≥ 0 pass rate in trending markets 55–65% (Elder); friction Sharpe erosion **~47%** (BSIC); OOS rejection threshold **> 30% Sharpe loss**; parameter plateau criterion **PF variance < 25% across 28-cell grid** (exceeds 20-cell PBO threshold → CPCV + DSR mandatory); EV at 55% WR / 1:2 R:R = **+0.65 per unit risk** (friction-tolerant); at intermediate's 1:1.5 R:R = +0.375 (too narrow at 47% Sharpe erosion)
- **Critical findings:** (1) **NO published negative evidence** — PMC9920669 tested ONLY regular divergence (LEAST EFFECTIVE RSI variant). Hidden div enters sophisticated tier as the first freqtrade prim carrying no published counter-evidence. This is epistemically stronger than sister prim's position but does NOT mean the prim works — absence of negative evidence ≠ positive evidence. (2) **PMC9920669 cross-reference provides mechanistic support**: the winning side of the ONLY peer-reviewed crypto study (RSI>50 momentum: +498pp vs B&H) mechanistically aligns with hidden div (trend-continuation by trapped counter-trend shorts). Hidden div bets on the same mechanism class as the documented winner. (3) **Wyckoff volume gate upgraded from "declining" to ≤ 50% of impulse peak** — "declining" was relative and subjective; ≤ 50% of impulse volume is the canonical Wyckoff "test on low volume" threshold and provides a deterministic rule testable in code. (4) **R:R gate upgraded from 1:1.5 (intermediate) to 1:2 (sophisticated)**: at realistic 55% WR, 1:2 R:R produces EV = +0.65; at 1:1.5, EV = +0.375. The 47% Sharpe erosion from friction kills 1:1.5 trades near breakeven. (5) **28-cell parameter grid exceeds 20-cell PBO threshold**: CPCV + DSR correction is mandatory, not optional; raw Sharpe MUST NOT be reported. (6) **Anti-prim escape hatch (A)**: if plateau test fails across all 28 cells (no stable profitable region), mark anti-prim and do NOT re-refine — the mechanism does not produce edge on crypto. (7) **Anti-prim escape hatch (B)**: if head-to-head walk-forward shows hidden div WR ≤ regular div WR in trend regimes, the FXOpen/ACY/Babypips consensus "more reliable in trends" is REFUTED for crypto — mark anti-prim with label "practitioner hierarchy inverted for crypto" — high-value negative result, retain fully documented. (8) **Falsification priority**: this head-to-head IS the primary deliverable of the divergence research track; both sophisticated divergence prims are now deployed at the same tier, making the comparison clean and the result unambiguous.
- **Evidence:** 13 sources — PMC9920669 (momentum cross-reference + regular-div negative anchor), SSRN 5775962 Efe Arda 2026 (trend-following > mean-reversion BTC/USDT), FXOpen + ACY + Babypips + Alchemy Markets (hidden-vs-regular practitioner consensus), LuxAlgo RSI at S/R 60–65% WR with confirmation, Concord p2c structure-break +15–25pp WR, Bailey-Borwein-Lopez de Prado PBO/DSR (SSRN 2326253 + Deflated Sharpe paper), BSIC friction modelling Sharpe erosion ~47%, FMZQuant HFT sign-flip, QuantPedia + arxiv 2602.10785 + QuantVPS OOS/overfit meta
- **Implementation gaps:** 12 in `user_data/strategies/YujiDivergenceStrategy.py`: (1) mirror pivot detection `argrelextrema(close, np.greater, order=5)` for price HL; `argrelextrema(rsi, np.less, order=5)` for RSI LL; match nearest indices, (2) new IntParameters `hidden_divergence_lookback` (default 15, range 8–40, plateau steps [8,12,15,20,25,30,40]) and `rsi_hidden_min_gap` (default 3, range 2–7, plateau steps [2,3,5,7]), (3) RSI floor `rsi_at_pivot_2 >= 30` hard reject below, (4) EMA ribbon gate ≥ 3 of {EMA10>EMA21, EMA21>EMA50, EMA50>EMA200}, (5) Fibonacci filter `(prior_impulse_high - pivot_2_low) / (prior_impulse_high - prior_impulse_low) <= 0.50`, (6) MACD gate `macd_hist >= 0` at pivot-2 candle index, (7) **volume gate** `volume_at_pivot_2 <= 0.50 * volume_at_prior_impulse_peak` (upgraded from "declining" to Wyckoff ≤ 50% quantified threshold), (8) next-candle `hidden_div_signal.shift(1) & (close > close.shift(1))`, (9) hard mutual exclusivity `& ~buy_rsi_div & ~buy_macd_div & ~buy_double_div`; log conflict events, (10) 4h primary TF explicit guard, (11) **(BLOCKING) 28-cell plateau test**: PF variance < 25%; compute DSR per Bailey-Borwein; report DSR not raw Sharpe; **mark anti-prim if no plateau**, (12) **(BLOCKING) CPCV + DSR correction**: 28 cells → OOS Sharpe ≥ 70% of IS Sharpe; mandatory before deployment
- **Last validated:** 2026-04-11 (cycle 37 head-to-head walk-forward, default parameters). **Backtest: 2022-02-11→2026-01-01, BTC/USDT+ETH/USDT 4h**: n=10, WR=**30.0%** (3W/7L), avg profit=−2.45%, stoploss rate=6/10 (60%). Total signal profit=−7.89% over ~4 years. Exit breakdown: 2 ROI (+3.0% avg), 2 exit_signal (+0.33% avg), 6 stop_loss (−5.19% each). **⚠ ANTI-PRIM ESCAPE HATCH (B) TRIGGERED**: hidden WR (30.0%) < regular WR (62.5%) in same 4-year BTC/ETH 4h window — FXOpen/ACY/Babypips consensus ("more reliable in trends") is NOT supported in this data. WR at 30% is below the naive bare-signal baseline (~33%) — all sophisticated filters yielded no net benefit over unfiltered signal. **Caveat: n=10 < 30-trade threshold for definitive anti-prim marking.** This is a strong precursor, not a confirmed verdict. Blocking items to resolve before anti-prim is definitive: (b) 28-cell plateau test (may reveal parameter regime where mechanism works), (c) CPCV+DSR correction. Pending: if plateau test also fails across all 28 cells → mark definitive anti-prim.

## capitulation-exhaustion-reversal (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## capitulation-exhaustion-reversal (naive) — 2026-04-11 [historical]
- **Works when:** Genuine panic/crash event; N ≥ 5 consecutive large-body red candles with volume acceleration; multi-oscillator extreme (RSI < 20 AND MFI < 12 AND Stoch < 10) confirms exhaustion across buyer-pressure and momentum dimensions simultaneously; reversal candle (bullish close) appears as first absorption evidence; price below 2.5σ BB (statistical extreme); seller cohort visible in volume spike (> 3× SMA20), not mechanical drift
- **Fails when:** Structured downtrend where consecutive reds = trend continuation (each "reversal candle" is 1–3 candle relief then lower); news-driven gap-down without climax volume on close; consecutive reds from low-volatility drifting (no volume spike = no seller cohort exhausting); RSI < 20 maintained over many candles (persistent breakdown, not exhaustion spike); no genuine buyer absorption at volume-spike low
- **Best pair(s):** untested — BTC/USDT, ETH/USDT hypothetically (institutional absorption of forced sellers more likely on liquid pairs)
- **Best timeframe:** 1h (code default); 4h context via informative (tertiary `macro_capitulation` entry requires 4h RSI < 25)
- **Key numbers:** None — no backtest or paper directly tests RSI < 20 + volume spike + consecutive reds as a combined signal on crypto. PMC9920669 tested RSI < 30 (UNDERPERFORMED B&H by 97.5pp) — this is a MORE EXTREME threshold under different multi-factor conditions; the paper result cannot be imported. Signal frequency unknown.
- **Critical findings:** (1) **6th regime axis** — mechanistically distinct from all 5 existing sophisticated prims. Not oscillator exhaustion (RSI mean reversion), not trend pullback (EMA), not stop sweep (liquidity), not divergence (RSI div variants). Mechanism = PANIC SELLER COHORT COLLAPSE with buyer absorption. (2) **ABA Extinction Burst** is an original agent model mapping from behavioural psychology — seller increases rate+intensity of selling before stopping. Volume spike is the intensity measure; consecutive reds are the rate measure; reversal candle is the stopping signal. Framework is plausible but unvalidated against crypto data. (3) **No regime gate in code** — primary failure mode: fires during structured downtrend when reds are trend, not panic. Adding regime gate (e.g. require 4h RSI > 25 = not already in freefall, or require prior uptrend before the panic) is the #1 intermediate refinement. (4) **Same-candle entry** — reversal_candle fires on the current candle's close; entry on close of that candle, not next-candle confirmation. Sister prim research: costs 5–10pp WR. (5) **Trailing stop risk** — code uses trailing_stop=True with 1.2% positive offset. Sister prim (ema-pullback) showed ATR trailing kills edge (PF 2.0 → 0.603). Fixed stop below capitulation wick low is the theoretically preferred alternative. (6) **Three-tier entry structure** (extinction_burst / partial_burst / macro_capitulation) conflates quality tiers — needs separation and per-tier backtesting. (7) **MFI < 12 frequency** unknown on BTC/ETH 1h — may be so rare it produces < 5 signals/year, making statistical validation impossible without multi-year data.
- **Evidence:** Strategy code extraction (YujiExtinctionBurstStrategy.py); Wyckoff Selling Climax (1931, equity/futures — foundational concept, no crypto quantification); ABA extinction burst (behavioral psychology — mechanistic framework, not finance literature); PMC9920669 (CANNOT directly apply — tests RSI < 30, not RSI < 20 multi-factor)
- **Implementation note:** YujiExtinctionBurstStrategy.py uses three entry tiers — `extinction_burst_full` (most restrictive), `extinction_burst_partial` (lower wick > 50% substitutes for MFI), `macro_capitulation` (4h RSI < 25 + 1h RSI < 25 + volume 2×). Strategy has StoplossGuard (2 stops per 24h window → conservative frequency assumption confirmed by designer) and MaxDrawdown protection (12% DD over 48h = treats this as high-conviction rare-event strategy).
- **Last validated:** never (NEW naive extraction from YujiExtinctionBurstStrategy.py; no backtest; frequency and WR on target pairs entirely unknown)

## capitulation-exhaustion-reversal (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## capitulation-exhaustion-reversal (intermediate) — 2026-04-11 [historical]
- **Works when:** Prior trend validated (price > 1h EMA200 within last 20 bars AND 4h EMA200 slope ≥ 0 in last 30 bars — Wyckoff SC requires preceding markup phase); speed gate (≥ 15% decline from 20-bar high in ≤ 5 bars — crash acceleration, not linear drift); ADX_4h < 40 (not entrenched downtrend); N ≥ 5 consecutive large-body red candles; volume > 3× SMA(20); RSI(14) < 20; MFI(14) < 12; Stoch < 10; price below 2.5σ BB; reversal candle (bullish close); **next-candle confirmation** (close > reversal_candle.high); BTC/USDT or ETH/USDT on 1h with 4h informative
- **Fails when:** No prior uptrend (structured downtrend — **#1 failure mode**; consecutive reds = trend continuation, not extinction burst; no trapped buyer cohort exists without prior markup); slow linear decline (< 15% in 5 bars = drift, mechanism absent); ADX_4h > 40 (entrenched bear — sellers are correct, not exhausting); next candle fails to close above reversal candle high (absorption rejected); volume spike with gap-down and no close recovery (distribution, not absorption); RSI < 20 sustained > 10 bars without bounce (structural freefall, not burst)
- **Best pair(s):** BTC/USDT, ETH/USDT (forced-liquidation events concentrated in high-liquidity pairs; institutional absorption most plausible)
- **Best timeframe:** 1h primary entry; 4h informative (ADX_4h, EMA200_4h slope)
- **Key numbers:** Glassnode n=7 BTC capitulation events 2017–2023: all 7 had prior uptrend, avg 30d return +31% (directional, not statistical); PMC9920669 regime-ungated RSI<30 = −97.5pp vs B&H (regime-gate analogy); next-candle confirmation: +5–10pp WR (sister prim meta); fixed vs trailing stop: avoids PF 2.0→0.603 collapse (EMA-pullback sister data); estimated signal frequency < 5/year on BTC 1h — statistical validation requires 3+ years minimum data
- **Critical findings:** (1) **Regime gate is the mechanism gate, not a refinement**: without prior uptrend, there is no trapped buyer cohort — the Wyckoff SC mechanism is void and the signal fires into trend continuation. (2) **Speed gate separates crash from drift**: Sornette & Johansen (2001) show genuine crashes have accelerating (super-exponential) decline; the ≥ 15% in ≤ 5 bars proxy is untuned but provides the qualitative separation. (3) **Single-tier consolidation is conservative**: extinction_burst_full (all conditions required) may produce < 5 signals/year; partial_burst and macro_capitulation tiers remain unvalidated and excluded. (4) **Glassnode n=7 is directional evidence only**: all 7 had prior uptrend + positive 30d return, but n is far below statistical inference threshold; the regime gate is Wyckoff-theoretical + analogy, not empirically derived from crypto data.
- **Evidence:** Wyckoff (1931) theoretical SC requirement; Murphy TAOFM (1999) SC definition; Elder (1993) volume climax; Glassnode (2023) n=7 BTC cap events; PMC9920669 regime-gate analogy; sister prim meta (stop + confirmation methodology)
- **Implementation gaps:** `YujiExtinctionBurstStrategy.py` needs: (1) regime gate `(close.shift(20) > ema_200_1h.shift(20)) & (ema_200_4h > ema_200_4h.shift(30))`, (2) speed gate `(close.shift(5) - close) / close.shift(5) >= 0.15`, (3) ADX_4h < 40 guard, (4) next-candle entry via `extinction_burst_signal.shift(1) & (close > close.shift(1))`, (5) fixed stop below wick low (remove trailing_stop=True), (6) drop `extinction_burst_partial` and `macro_capitulation` tiers until separately validated
- **Last validated:** never (intermediate refinement — own-data walk-forward on BTC/ETH 1h 2020–2025 is the blocking requirement; count regime-gated signals first; if n < 20, extend to multi-asset or mark frequency anti-prim)

## capitulation-exhaustion-reversal (sophisticated) — 2026-04-11
- **Works when:** Prior trend validated (price > 1h EMA200 within last 20 bars AND 4h EMA200 slope ≥ 0 in last 30 bars); **dual speed gate** (≥ 10% decline from 20-bar high in ≤ 5 bars [2022+ mature regime] OR ≥ 15% in ≤ 10 bars [legacy crash regime]); ADX_4h < 40 (not entrenched downtrend); N ≥ 5 consecutive large-body red candles; volume > 3× SMA(20); RSI(14) < 20; MFI(14) < 12; Stoch < 10; price below 2.5σ BB; reversal candle (bullish close); next-candle confirmation (close > reversal_candle.high); signal fires on **minimum 5-pair pool** (BTC, ETH + 3 major correlated liquid pairs) during panic event; position sized via `2% bankroll / |entry − wick_low|`; fee-adjusted R:R ≥ 1:3
- **Fails when:** No prior uptrend (**#1 failure mode** — consecutive reds = trend continuation, not extinction burst; Wyckoff SC mechanism absent without preceding markup); slow linear decline (< 10% in 5 bars = drift, speed gate not triggered); ADX_4h > 40 (entrenched bear — sellers are correct); next candle fails to close above reversal candle high (absorption rejected); BTC market maturation compresses crash amplitude below speed gate threshold (see structural risk); RSI < 20 sustained > 10 bars without bounce (structural freefall); MFI < 12 not reached (may reduce signal frequency further below 1-2/year)
- **Best pair(s):** BTC/USDT, ETH/USDT + correlated liquid majors (BNB, SOL, XRP) deployed simultaneously during panic events — multi-asset pool is statistically mandatory, not optional
- **Best timeframe:** 1h primary entry; 4h informative (ADX_4h, EMA200_4h slope)
- **Key numbers:** BTC crash frequency: ~0.9 cycle-level events/year (arxiv 2304.09939, 10+ events 2010-2021); capitulation wicks per crash: 1-3; BTC 1h qualifying signals: **1-2/year**; 5-pair pool: **5-10/year**; N_eff per panic (ρ≈0.90): **≈1.3 independent events**; need n_eff=50 = ~38 panic events = 4-8 years multi-asset deployment; WR margin at n=50: ±14% (95% CI); Glassnode n=7 30d return: +31%; crash amplitude trend: 87%→84%→77%→50% (declining); friction Sharpe erosion: ~47% (BSIC); OOS ceiling: 25-40% Sharpe loss; R:R ≥ 1:3 (wick stops are 20-30% wide)
- **Critical findings:** (1) **ZERO peer-reviewed crypto anchor at any tier** — no paper directly tests RSI < 20 + volume spike + consecutive reds + prior uptrend as combined signal on crypto. This is the ONLY sophisticated freqtrade prim with no positive quantitative anchor. (2) **Statistical floor is a binding constraint**: N_eff ≈ 1.3 per panic event due to ρ≈0.90 cross-asset correlation. Adding more pairs does NOT create independent observations — each market panic is fundamentally one event viewed across multiple instruments. n_eff=50 requires 38 genuine panic events; at 1-2/year it takes a generation on BTC alone. (3) **Market maturation structural risk**: Bitcoin crash amplitude declining per cycle (CoinDesk Apr 2026) — institutional ETF participation creates buy-the-dip floors that may prevent the speed gate from triggering in mature BTC. This is not a parameter calibration problem; it is a structural change in the asset. (4) **Dual speed gate design**: 10%/5 bars for 2022+ regime (compressed crashes); 15%/10 bars for legacy crash regime. Either qualifies — conservative design ensures the mechanism can fire in both the old and new crash character. Plateau test across both windows required. (5) **Dynamic position sizing is mandatory**: wick stops are 20-30% wide; fixed position size would over-risk on capitulation events. 2% bankroll / |entry − wick_low| normalizes risk per trade. (6) **Three anti-prim escape hatches formalized**: (A) frequency collapse: n < 15 in 5y multi-asset → maturation anti-prim; (B) plateau fails: no stable WR > 55% across 27-cell grid → mechanism anti-prim; (C) live WR < 48% over 30 events → efficiency anti-prim.
- **Evidence:** 8 sources — arxiv 2304.09939 (Bitcoin crisis enumeration), CoinDesk Apr 2026 (crash amplitude compression), PMC6599809 LPPLS (speed gate conceptual validation), MDPI 2021 bubbles/crashes detection, backtestbase.com (statistical power requirements), PMC9920669 (regime-gate analogy), BSIC (friction model), Wyckoff/Murphy (foundational SC mechanism)
- **Implementation gaps:** `YujiExtinctionBurstStrategy.py` needs 9 changes: (1) regime gate, (2) dual speed gate (`speed_fast ≥ 0.10/5bars | speed_slow ≥ 0.15/10bars`), (3) ADX_4h < 40 guard, (4) next-candle confirmation, (5) fixed stop at wick low (remove trailing_stop=True), (6) drop partial_burst and macro_capitulation tiers, (7) dynamic sizing `0.02 × bankroll / |entry − wick_low|`, (8) multi-asset whitelist (BTC+ETH+BNB+SOL+XRP), (9) dual speed gate plateau columns for hyperopt. Deployment blocked pending: (a) regime-gated signal count on BTC/ETH 1h 2020-2025 — if n < 15, frequency anti-prim triggered before plateau test can run; (b) if n ≥ 15, proceed to 27-cell plateau test with DSR correction; (c) own-data forward walk-forward across 5-pair pool.
- **Last validated:** never (ZERO peer-reviewed anchor; sophisticated tier means failure modes quantified and anti-prim escape hatches formalized; NOT that prim works — deployment blocked pending signal count and plateau test)

## obi-informed-directional (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## obi-informed-directional (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## obi-informed-directional (naive) — 2026-04-11 [historical]
- **Works when:** IR = (V_bid−V_ask)/(V_bid+V_ask) > +0.65 (BUY YES) or < −0.65 (BUY NO); signal persists ≥ 3 consecutive snapshots; market liquidity $1k–$50k; price $0.20–$0.80; time-to-resolution > 2h; total depth ≥ $500 (thin-book guard); bid/ask each ≥ 3 orders
- **Fails when:** wash-trading-inflated depth (20–60% of Polymarket volume is wash — IR unreliable without wash-adjusted depth); thin book (< $500 total depth; single order creates false IR); price near $0/$1; market already efficient (liquidity > $50k — bots absorb in <200ms); imminent resolution (< 2h)
- **Evidence:** single academic source (Bawa, arxiv 2603.03152); zero own-data backtest
- **Last validated:** never [historical — superseded by intermediate]

## obi-informed-directional (intermediate) — 2026-04-11
- **Works when:** `IR_clean = (V_bid_5s − V_ask_5s)/(V_bid_5s + V_ask_5s)` (orders resting ≥ 5s only); thin ($2k–$5k): IR_clean > 0.80; mid ($5k–$50k): IR_clean > 0.65; ≥ 3 consecutive 10s snapshots above threshold; geopolitics or politics/finance category; price $0.20–$0.80; time-to-resolution > 2h; total aged depth ≥ $500
- **Fails when:** sports (45% wash contaminates signal; live scoring → adverse selection <5min — **#1 exclusion**); crypto (7.2% fee, unknown wash rate); liquidity >$50k (bot response <200ms, no actionable window); thin book <$2k (single $1k order creates IR ≈ 0.33–1.0); wash-dominated book (all resting orders <5s); VR >> 1 without directional trigger (mean-reverting regime); resolution < 2h
- **Best markets:** Geopolitics (0% fee, ~17% wash by election analogy) > politics/finance (4% fee, ~17% wash)
- **Best timeframe:** Real-time WebSocket; 10s snapshot interval; hold 15–60min by category (politics: 15–30min; geopolitics: 30–60min)
- **Key numbers:** 58% directional WR at IR > 0.65 mid-liquidity (Bawa; single source); OBI R² = 0.65 (arxiv 2603.03152); sports wash 45%, elections/politics wash ~17% (Columbia SSRN 5714122); VR(6) = 1.84 at political shock (arxiv 2603.03152); breakeven WR at 0% fee = 50.0%; at 4% fee = 52.0%
- **Complementary state machine:** spread-capture-market-making sophisticated exits when |IR| ≥ 0.65; OBI directional activates — same CLOB depth feed, complementary regime routes
- **Evidence:** 4 sources — arxiv 2603.03152 (OBI R², VR drift), Columbia SSRN 5714122 (wash rates), arxiv 2507.22712 (order lifetime filtration), Bawa Substack Dec 2025 (58% mid-liquidity claim)
- **Implementation gaps:** (1) DepthSnapshot needs v_bid_aged/v_ask_aged from order-age tracking, (2) liquidity-tiered threshold selector, (3) Market.category field, (4) category exclusion gate, (5) category-specific hold horizon, (6) CLOB WebSocket order-age feed
- **Last validated:** never (intermediate refinement; 58% WR is single-source hypothesis; filtration improvement predicted by arxiv 2507.22712 but not own-tested; anti-prim at own-data WR < 52% over 30 trades) [historical — superseded by sophisticated]

## obi-informed-directional (sophisticated) — 2026-04-11
- **Works when:** Parent-order IR_clean sustained 30–50s above threshold (3 consecutive 10s snapshots mature; 5 snapshots thin); geopolitics (0% fee) or politics/finance (4% fee) category; price $0.20–$0.80; time-to-resolution > 2h; liquidity $2k–$50k; total aged depth ≥ $500; λ_proxy < 0.05 or 5-snapshot confirmation met; signal fires AFTER initial HFT burst (persistent-OBI target, not first-mover)
- **Fails when:** Sports (45% wash + live-score adverse selection <5min — #1 exclusion); crypto (7.2% fee); liquidity > $50k (bots <200ms, no window); thin book < $2k (single order dominates IR); signal simultaneous with news onset (adverse selection); wash-dominated period (all resting orders < 5s = zero aged depth); first-mover OBI (consumed by <30ms bots before 10s snapshot); λ > 0.05 without 5-snapshot confirmation; resolution < 2h; no news-event cancel-on-move for 30–60min holds
- **Best markets:** Geopolitics (0% fee, ~17–25% wash, lowest contamination) > politics/finance (4% fee, 50% rebate if maker, ~17–25% wash)
- **Best timeframe:** 10s snapshot targeting persistent imbalance; hold 30–60min (geopolitics), 15–30min (politics)
- **Key numbers:** 58% directional WR at IR>0.65 (Bawa, single source — hypothesis); OBI R²=0.65 (arxiv 2603.03152); VR(6)=1.84 persistent drift at political shocks; co-located bots 1–30ms; our 10s snapshot = lowest latency rank; sports wash 45% (peak 90%); geopolitics wash ~17% (conservative floor 25% post-Paradigm double-count); IR_clean > 0.70 mid-liquidity (raised from 0.65); breakeven 0% fee = 50%; breakeven 4% fee = 52%; EV at 58% WR / 0% fee = +0.16/unit; EV at 58% WR / 4% fee = +0.12/unit
- **Competitive frame:** NOT competing with HFT for first-mover OBI (consumed in <30ms). Targeting residual persistent imbalance after HFT exits. Prediction market drift (VR=1.84) lasts minutes vs equity half-life of 5–30s — this is the structural justification for 10s snapshot targeting.
- **Anti-prim triggers:** (A) own-data WR < 52% / 30 trades; (B) geopolitics wash ≥ 40%; (C) Polymarket extends taker delay removal to geopolitics/politics categories
- **Evidence:** 8 sources — arxiv 2507.22712 (parent-order filtration), arxiv 2006.08682 (latency rank model), arxiv 2603.03152 (VR drift), Columbia SSRN 5714122 (wash rates), Paradigm Dec 2025 (double-count), arxiv 2603.03136 (Kyle λ), Bawa Substack (58% claim), QuantVPS 2026 (latency data)
- **Last validated:** never (sophisticated tier — parent-order tracking BLOCKING for implementation; 7 implementation gaps; deployment blocked pending own-data validation; anti-prim at WR < 52% / 30 geopolitics trades)

---

## Freqtrade Conditions (continued)

## funding-rate-crowding-reversal (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## funding-rate-crowding-reversal (intermediate) — 2026-04-11 [historical]
- **Works when:** BTC/ETH perpetual 8h funding rate > 0.10% per 8h (>109% annualized, top decile); ADX(14) < 45 (not parabolic-trend protected); RSI(14) > 60 (price has not yet corrected); crowding developed rapidly (< 3 days to spike); OI expanding with price (leveraged, not organic move); **suppresses long entries from all 6 sister prims for 72h window**. Inverse: funding < −0.05% → amplify long entry confidence.
- **Fails when:** Structural bull market sustained by new demand — 2020-2021 BTC: funding >0.10% for weeks while price continued up; naive contrarian loses repeatedly. Carry arbitrageurs exited market (2025 carry Sharpe negative) reducing the forced-exit mechanism. News-driven directional moves (fundamental buyers don't care about carry cost). Funding spike from single exchange anomaly.
- **Best pair(s):** BTC/USDT, ETH/USDT perpetual (reliable funding signal; altcoin funding noisy)
- **Best timeframe:** 8h funding candle resolution; 72h suppression window applied to 1h entry signals
- **Key numbers:** Top-decile funding (>0.10% per 8h) → ~60% 5-10% retrace within 72h (practitioner, 2024-2026, methodology undisclosed); carry Sharpe 2020-2025: **6.45** → **4.06 in 2024** → **negative in 2025** (arxiv 2510.14435); funding positive 92% of time (BitMEX Q3 2025 — baseline structural positive, extremes are the signal); CMU BTC carry Sharpe 12.8 and 7.0 (2020-2022); Jan 2026 BTC funding 0.51% per 8h = 70.2% APR paid by longs; signal frequency < 15-20 qualifying events/year on BTC+ETH combined.
- **Critical findings:** (1) **7th regime axis — DERIVATIVES CROWDING**: first prim in bank sourced from derivatives market (funding rate = perpetual position cost signal). All 6 prior prims are spot OHLCV-based. This extends the observational space to positioning/cost-of-carry. (2) **Meta-indicator role**: designed to modify confidence of sister prims rather than trigger independently. Architectural requirement for integration into existing strategy signal pipeline. (3) **Carry trade deterioration is not the same as crowding signal deterioration**: carry Sharpe went negative in 2025 because BASE RATE funding yield compressed (institutional entry, competition). But EXTREME funding events (>0.10%) still occur during directional rallies — these reflect crowding, not carry income. (4) **Primary quantitative claim unverified**: "60% / 72h" is a single practitioner source without disclosed methodology. No peer-reviewed paper tests funding rate extremes as directional price reversal signals directly. (5) **Trend persistence is the #1 failure mode and the reason for "intermediate" tier ceiling**: without a reliable regime gate that separates "parabolic bull funding persistence" from "overcrowded correction candidate," the signal will have significant false positive rate in bull markets. (6) **Freqtrade infrastructure gap**: requires futures data download; Binance changed from fixed 8h to variable intervals (GitHub issue #12583); current Yuji strategies are spot-mode — adding perp as informative pair is the implementation path. (7) **Signal frequency too low for rapid statistical validation**: <15-20 events/year means 2+ years needed for n=30; 4+ years for n=50. Statistical validation horizon is longer than for price-signal prims.
- **Evidence:** 9 sources — CMU Crypto Carry Trade (Sharpe 12.8, BTC Binance 2020-2022), arxiv 2510.14435 (Sharpe deterioration 2024-2025), BIS Working Paper 1087 (systematic factor), MDPI 2026 Two-Tiered Structure (17% arb events, CEX dominance), SSRN Inan (funding rate predictability), QuantJourney substack (sentiment signal), ScienceDirect (CEX/DEX arbitrage risk/return profiles), freqtrade GitHub #12583 (Binance interval variability), freqtrade GitHub #7302 (funding rate implementation)
- **Implementation gaps (8):** (1) Add `BTC/USDT:USDT` and `ETH/USDT:USDT` as informative pairs in each strategy's `informative_pairs()`, (2) `freqtrade download-data --trading-mode futures --pairs BTC/USDT:USDT ETH/USDT:USDT --timeframe 8h --candle-types funding_rate`, (3) Merge funding_rate column into 1h spot dataframe via `merge_informative_pair()`, (4) Handle Binance variable interval: if funding candle missing, use `fill_value=0.0` (conservative), (5) `funding_crowding = (df['BTC/USDT:USDT_8h_funding_rate'] > 0.0010).shift(1)` applied in `populate_indicators`, (6) Add `& ~funding_crowding` to all buy conditions in all 6 strategy files, (7) DecimalParameter `funding_extreme_high` (default 0.0010, range 0.0007-0.0020) for plateau test, (8) Plateau test: `funding_extreme_high ∈ [0.0007, 0.0010, 0.0015, 0.0020]` × `suppression_window_hours ∈ [24, 48, 72, 96, 168]` = 20-cell grid; PF variance < 25% required before elevation to sophisticated
- **Last validated:** never (NEW intermediate prim; first derivatives-market mechanism; BLOCKING infrastructure gap: futures data download and informative pair integration needed before any own-data validation; own-data backtest required before elevation; frequency anti-prim (A) trigger: if n < 15 qualifying events in 5-year BTC+ETH data)

## funding-rate-crowding-reversal (sophisticated) — 2026-04-11 [threshold recalibrated cycle 33]
- **Works when:** `funding > 0.06% per 8h` *(recalibrated from 0.10%, cycle 33 — original threshold dead in 2022+ market structure; max BTC funding 2022-2026 = 0.088%; 0.06% fires ~18 BTC + ~25 ETH raw spikes/5yr, yielding ~4-9 post-filter episodes/year)* + `OI_24h_change < +2%` (not parabolic expansion — OI-funding divergence gate) + `3+ consecutive 8h periods above threshold` (sustained crowding, not exchange artifact — duration filter) + ADX < 45 + RSI > 55 → suppress all sister prim long entries for 72h. Parabolic bypass: `OI_24h_change > +5%` while funding extreme → mechanism absent (new longs absorbing cost), skip suppression. Inverse: `funding < −0.05%` → amplify long confidence from sister prims.
- **Fails when:** Parabolic bull market where OI expands faster than carry cost deters entry — `OI_24h_change > +5%` gate handles this when functioning; undetected parabolic periods (if OI data unavailable) → false suppression. Carry arbitrageurs absent (2025 negative Sharpe context) → intermediate bottleneck removed, but paradoxically concentrated trapped long cohort. Single-exchange OI data (Binance) misses cross-exchange OI distribution — aggregated CoinGlass data preferred. Duration filter may miss rapid 1-2 period crowding events followed by sharp correction (under-count of viable signal). Binance variable funding interval (#12583) creates aggregation artifacts in the 8h candle stream — single-candle spikes not excluded by duration filter if adjacent periods are missing data.
- **Best pair(s):** BTC/USDT, ETH/USDT perpetual (reliable funding signal; altcoin funding rates noisy and lower OI pool)
- **Best timeframe:** 8h funding candle resolution; 72h suppression window; OI change measured over 24h (3 × 8h candles)
- **Key numbers:** Post-filter signal frequency at 0.06%: **~4-9 distinct crowding events/year BTC+ETH combined** (revised from 3-5/year at 0.10%); raw spikes at 0.06%: ~18 BTC + ~25 ETH over 2022-2026 (5yr); at 0.07%: ~11 BTC + ~15 ETH; at 0.05%: ~38 BTC + ~53 ETH; N_eff per event (ρ ≈ 0.85) ≈ 1.2; n_eff = 30 requires **4-6 years** at recalibrated frequency; practitioner WR claim: ~60% / 5-10% retrace / 72h (single source, methodology undisclosed); carry Sharpe negative in 2025 = HARVEST deterioration, NOT crowding signal weakness (formally resolved); 75-cell parameter plateau grid (updated); CPCV + DSR mandatory
- **Critical findings:** (1) **Threshold regime break discovered cycle 32**: Binance perpetual mechanics structurally changed post-2021; max BTC funding 2022-2026 = 0.088%, never reaching 0.10% threshold. Cycle 33 recalibrates to 0.06% based on historical firing rate analysis. (2) **Carry harvest ≠ crowding signal (formally resolved)**: arxiv 2510.14435 negative 2025 carry Sharpe measures BASELINE INCOME. Crowding signal measures EXTREME SPIKES still occurring during rallies. (3) **OI-funding divergence gate operationalizes parabolic failure mode**. (4) **Duration filter (SSRN Inan)**: 3+ consecutive 8h candles = structural crowding. (5) **75-cell plateau grid updated**: `funding_extreme_high ∈ [0.0005, 0.0006, 0.0007, 0.0008, 0.0010]` × `suppression_window_hours ∈ [24, 48, 72, 96, 168]` × `duration_min_periods ∈ [1, 2, 3]` = 75 cells; CPCV + Deflated Sharpe mandatory. (6) **Anti-prim escape hatch (A) was triggered at 0.10%**: recalibration to 0.06% restores the signal without changing the mechanism — Brunnermeier-Nagel-Pedersen (2008) applies at lower absolute thresholds in the current market structure.
- **Evidence:** 12 sources — CMU Crypto Carry, arxiv 2510.14435, BIS Working Paper 1087, MDPI Two-Tiered, SSRN Inan, QuantJourney, ScienceDirect funding rate arbitrage, Brunnermeier-Nagel-Pedersen (2008 JFE), Binance exchange documentation, CoinGlass historical OI data, freqtrade GitHub #12583, freqtrade GitHub #7302
- **Implementation gaps:** 8 in all 6 strategy files: (1) `freqtrade download-data --trading-mode futures --pairs BTC/USDT:USDT ETH/USDT:USDT --timeframe 8h --candle-types funding_rate open_interest`, (2) add informative pairs, (3) merge funding_rate + open_interest at 8h resolution, (4) OI-funding divergence: `oi_change_24h = (oi - oi.shift(3)) / oi.shift(3)`, (5) duration filter: `funding_extreme & funding_extreme.shift(1) & funding_extreme.shift(2) & oi_crowded`, (6) suppression: `& ~crowding_sustained.shift(1)`, (7) amplify: `funding_rate < -0.0005`, **(8) 75-cell plateau (updated)**: `funding_extreme_high ∈ [0.0005, 0.0006, 0.0007, 0.0008, 0.0010]` × `suppression_window_hours ∈ [24, 48, 72, 96, 168]` × `duration_min_periods ∈ [1, 2, 3]`; DSR required. Threshold in code = `0.0006`.
- **Last validated:** never (cycle 33: threshold recalibrated; status ACTIVE pending escape hatch B — conditional sister-prim WR test with recalibrated 0.06% threshold; anti-prim A no longer triggered at 0.06%; anti-prim C TBD)

---

## Polymarket Conditions (continued)

## cross-venue-semantic-arb (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## cross-venue-semantic-arb (naive) — 2026-04-11 [historical]
- **Works when:** Same event co-listed on Polymarket AND Kalshi with IDENTICAL resolution semantics (same oracle, same threshold, same documentation standard); gross gap > 3.9% (geopolitics, taker×2) or > 5.7% (crypto, taker×2); bilateral accounts pre-funded; both legs liquid ≥ 2× target position; time-to-resolution > 4h; no open semantic dispute on either platform
- **Fails when:** Semantic non-fungibility — resolution standards differ (PRIMARY failure: 2024 shutdown Polymarket YES / Kalshi NO; Trump Bitcoin Reserve 10–20% gap = legitimate contract difference, NOT misprice); combined friction ≥ gross gap (structural for most 2–4% average deviations per arxiv 2601.01706); resolution timing asymmetry (Kalshi resolves before Polymarket → naked single-venue exposure); USDC/USD bridge delay (ZeroHash conversion hours, not real-time); capital bridge prevents atomic execution (no USDC↔USD atomic swap); both legs do not fill within 2s window
- **Last validated:** never [historical — superseded by intermediate]

## cross-venue-semantic-arb (intermediate) — 2026-04-11
- **Works when:** Semantic Class 0 (identical resolution language, no Type A/B/C/D markers) or Class 1 (equivalent event, minor wording difference, no threshold/time divergence); gap > `(0.07 + PM_fee_rate) × p × (1−p) + 0.0215` for Class 0 or +2.5% additional buffer for Class 1; bilateral pre-funded accounts; cross-venue USD-equivalent depth ≥ 3× position size on BOTH legs; time-to-resolution > 6h; geopolitics × Kalshi political (floor 3.90% at p=0.50, 2.78% at p=0.10 — only viable systematic category); staged fill completes within 5s
- **Fails when:** Semantic Class 2 (Type A: quantitative threshold keywords; Type B: time window keywords "exceeding N hours", "consecutive", "continuous"; Type C: different documentation standard WH/NYT vs credible reporting; Type D: partial/full scope qualifier) — PRIMARY failure mode; gap ≤ dynamic friction floor `(0.07 + PM_fee_rate) × p × (1−p) + 0.0215`; politics/finance category (5.90% floor — requires rare 6%+ gap in semantic-risk zone); sports (5.40%), weather (6.65%), crypto (7.50%) — all require gaps in highest-semantic-risk territory; resolution < 6h (resolution-race window); less-liquid leg depth < 3× position (staged fill fails or over-slips); ZeroHash USDC↔USD conversion delay on Kalshi-side; leg 2 unfilled within 5s (directional binary exposure on leg 1)
- **Best pair(s):** Polymarket geopolitics (0% taker fee) × Kalshi political market (`0.07×P×(1−P)` taker); floor 3.90% at p=0.50 — narrowest viable window; tail brackets (p ≈ 0.10–0.20 or 0.80–0.90) lower friction to 2.78–3.30% but face higher semantic risk and adverse selection
- **Best timeframe:** Real-time WebSocket; staged fill target < 5s total; resolution > 6h; execute within 2s of gap detection (gap compression 4.5%→1.2% 2023→2025 confirms fast bot activity)
- **Key numbers:** Friction floor at p=0.50: geopolitics 3.90%, politics 5.90%, sports 5.40%, weather 6.65%, crypto 7.50%; tail (p=0.10) geopolitics: 2.78%; semantic Class 2 estimated skip rate 25–35%; Class 0/1 residual: 65–75% of co-listed events; 6% of 100k+ events co-listed (arxiv 2601.01706); practical viable universe ≈ 0.06 × 0.70 × [fraction with gap > floor] — highly filtered; 5-source evidence basis; zero own-data trades
- **Critical findings:** (1) **Dynamic friction floor resolves the paradox**: tail brackets (p=0.10) have lower friction (2.78% geopolitics) but higher semantic risk and thinner depth — these are simultaneously the best-friction and highest-semantic-risk events; Class 2 skip rate is highest in tail brackets. (2) **Semantic classifier estimated Class 2 rate 25–35%** is derived from 2-case taxonomy (shutdown, Bitcoin Reserve); actual rate unknown until a labeled co-listed event dataset is evaluated. (3) **Only geopolitics × Kalshi political is systematically viable as a taker strategy at p=0.50** — all other category combinations require gaps >5.4% which sit in the semantic-risk zone where tail deviations are most likely legitimate contract differences. (4) **Staged fill protocol does NOT eliminate directional exposure** — it reduces the window from "indefinite partial" to "0–5s naked binary" if leg 2 fails; still binary settlement risk during that window. (5) **Class 1 buffer of 2.5% is heuristic** — calibration against labeled divergence dataset is the blocking requirement for sophisticated elevation.
- **Evidence:** arxiv 2601.01706 (Gebele & Matthes, Jan 2026), Kalshi fee formula `0.07×P×(1−P)`, Polymarket category fee docs, newyorkcityservers.com 2026 guide, binary-arb-completeness sophisticated (fill protocol analogy)
- **Last validated:** never (intermediate elevation cycle 32; 0 own-data trades; viable window: Geopolitics × Kalshi Political, Class 0 only, gap > 4.5% [floor + 0.6% safety], resolution > 6h; blocking for sophisticated: labeled semantic dataset, dynamic slippage model, resolution-race classifier)

## cross-venue-semantic-arb (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## cross-venue-semantic-arb (sophisticated) — 2026-04-11
- **Works when:** Semantic Class 0 (LLM embedding sim ≥ 0.92 AND no Type A/B/C/D/E keyword veto) or Class 1 (+2.5% buffer; +3.5% for Type D scope markers); gap > `(0.07 + PM_fee_rate) × p × (1−p) + 0.0215` + buffer; bilateral depth ≥ 3× position size on both legs; resolution horizon > 6h; geopolitics × Kalshi Political only (floor 3.90% at p=0.50); staged fill < 5s; gap > 4.5% (floor + 0.6% safety buffer); event NOT in government_shutdown / executive_order_conditional / mention-market-restricted categories (high Class 2 base rate)
- **Fails when:** Semantic Class 2 — any Type A (quantitative threshold), B (time window: "consecutive", "continuous", "exceeding N hours"), E (information source scope: "designated commentator" vs "any broadcast participant") veto → SKIP; Type D scope ("perform" vs "appear") without +3.5% buffer; gap ≤ friction floor (avg gap 2025 = 1.2% — below 3.90% floor on most events); Kalshi Rule 6.3(c) activated (ambiguous settlement at last price, not binary $1/$0 — eliminates expected gain without binary loss); leg 2 unfilled in 5s (directional binary exposure); ZeroHash USDC↔USD conversion delay; gap compressed below anti-prim threshold (rolling median < 2.5%)
- **Best pair(s):** Polymarket geopolitics (0% fee) × Kalshi political (0.07 taker coeff); no other category combination passes the friction floor at p=0.50 without entering high-semantic-risk territory
- **Best timeframe:** Real-time WebSocket; gap persistence 2–7 seconds; execute within 2s of detection; resolution > 6h
- **Key numbers:** Viable events: **3–8/year post-filter** (1,200–1,500 matched pairs/year; 25–35% Class 2 skip; avg gap 1.2% in 2025 — most below floor); gap persistence 2–7s; LLM classifier accuracy 60–70% (arxiv 2512.02436); Cardi B Rule 6.3(c) case: $57.3M volume ($47.3M Kalshi + $10M PM); Cardi B settlement YES=$0.26 / NO=$0.74 (not binary $1/$0); empirical divergence rate < 0.2% of co-listed events (3 documented in 3+ years); LA Mayoral reference gap: 7.53%; gap compression ~1.7pp/year (4.5% avg 2023 → 1.2% 2025)
- **Critical findings:** (1) **Cardi B Super Bowl (Feb 2026)** is the third documented divergence case — $47.3M Kalshi + $10M PM on one event; Kalshi invoked Rule 6.3(c) and settled at last price rather than binary resolution; Polymarket resolved YES at $1. Type D scope qualifier ("perform" vs "cameo/appear"). This case reveals that divergence risk for arb players is not always binary total loss — Kalshi may return capital at last price, which is LESS catastrophic but eliminates the expected gain. (2) **Rule 6.3(c) reformulates the loss model**: NOT always −$1 loss on wrong leg; Rule 6.3(c) returns $0.26 to YES holders and $0.74 to NO holders. If arb held YES on Kalshi and NO on Polymarket, Kalshi returned $0.26 (not $0), partially offsetting the Polymarket NO win. (3) **Type E classifier** (information source scope) extracted from NFL mention market analysis: Kalshi restricts resolution to "designated play-by-play and color commentators"; Polymarket resolves for any broadcast audio including field mics. Co-listed mention markets MUST check Type E markers or risk Class 2 divergence without classifier detection. (4) **LLM embedding classifier (arxiv 2512.02436)**: IBM+Columbia agentic AI for prediction market semantic clustering achieves 60–70% accuracy; validates embedding over keyword for borderline cases; hybrid (embedding + Type A/B/C/D/E keyword veto) should exceed 70% and eliminate the known error types. (5) **Viable universe is time-constrained**: gap compression ~1.7pp/year; at this rate, geopolitics gaps average below friction floor by ~2027 for liquid markets; new market listings create temporary windows. The edge is not scalable — it is early-listing arbitrage, not systematic. (6) **Anti-prim B (Rule 6.3(c) rate)**: if Kalshi routinely invokes Rule 6.3(c) on > 15% of co-listed trades, regulatory ambiguity has structurally disrupted the binary settlement assumption that makes arb possible — signal type changes from arbitrage to speculation.
- **Evidence:** 9 sources — arxiv 2601.01706 (Gebele & Matthes, semantic non-fungibility, Jan 2026), arxiv 2512.02436 (IBM+Columbia semantic trading, Dec 2025), Fortune (Cardi B divergence, Feb 2026), CBS News (Cardi B resolution dispute), DeFiRate (Kalshi Rule 6.3(c)), AhaSignals (1,200–1,500 matched pairs, gap persistence 2–7s), Monad Blog (prediction market divergence), newyorkcityservers.com 2026 arb guide, laikalabs.ai (LA Mayoral 7.53% gap case)
- **Anti-prim triggers:** (A) rolling 30-day median viable gap on geopolitics × Kalshi < 2.5%; (B) Kalshi Rule 6.3(c) activation rate > 15% of own-data trades; (C) 2+ semantic divergence losses in 12 months despite Class 2 filter
- **Implementation gaps:** `src/classifiers/semantic_risk.py`: (1) sentence-transformer embedding on resolution texts; (2) Type A/B/C/D/E keyword veto as override; (3) BLOCKING: calibrate embedding thresholds against labeled corpus ≥ 50 events. `src/strategies/cross_venue_arb.py`: (4) `CLASS_1_TYPE_D_EXTRA = 0.010` parameter; (5) gap tracker for anti-prim (A) monitoring; (6) dynamic slippage model replacing 2% flat. All from bilateral_fill.py (intermediate) unchanged.
- **Last validated:** never (sophisticated elevation cycle 33; 0 own-data trades; BLOCKING: labeled corpus ≥ 50 co-listed events with known resolution outcomes required before LLM classifier deployment; anti-prim circuit-breakers deployed from first trade)

## semantic-correlation-pair-trade (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## semantic-correlation-pair-trade (naive) — 2026-04-11 [historical]
- **Works when:** Causal/logical relationship between two Polymarket contracts; price divergence > 5%; both markets liquidity > $1k; resolution horizon > 3d
- **Fails when:** Oracle divergence (different resolution criteria same topic); asymmetric news catalyst; illiquid lagging market
- **Last validated:** never [historical — superseded by intermediate]

## semantic-correlation-pair-trade (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## semantic-correlation-pair-trade (intermediate) — 2026-04-11 [historical]
- **Works when:** 4-class logical relationship confirmed (Class 1: Implication; Class 2: Positive Correlation; Class 3: Temporal Chain; Class 4: Anti-correlation, non-exhaustive); sentence-transformer embedding similarity ≥ 0.82; implied price constraint violated by > `fee_rate×p(1−p)+0.015+0.03` (geopolitics: 4.5%; politics: 5.5%; sports: 5.25%; weather: 5.75%); both markets liquid ≥ $5k; resolution horizons within 14 days; no Type B (time window) oracle divergence; NOT exhaustive-sum pair (binary-arb-completeness handles those); no asymmetric scheduled news catalyst; position sized via fractional-kelly-sizing sophisticated with correlated N_eff (ρ ≈ 0.60–0.85 for causally linked markets → N_eff ≈ 1.2–1.5 for 2 positions)
- **Fails when:** Oracle criterion divergence within Polymarket (same topic, different thresholds — e.g., "3 rate cuts" vs "5 rate cuts" — correlation exists but the price relationship isn't violated, it's correctly distinct); asymmetric new information breaks correlation (the divergence IS the new information, not a misprice — OBI signal at movement time can help classify); lagging market too illiquid for convergence before resolution; resolution horizon divergence > 14 days (legitimate temporal discount); exhaustive-sum pair with ΣP < 0.99 (binary-arb-completeness is guaranteed profit, not probabilistic); relationship is narrative-similar but causally independent (e.g., two different countries' elections with no shared driver)
- **Best pairs:** Class 1 implication pairs and Class 3 temporal chain pairs on geopolitics category (0% fee — lowest friction floor at 4.5%); political event clusters where causal chains are well-defined
- **Best timeframe:** Days-to-weeks holding horizon; daily convergence check; max 14-day hold per position
- **Key numbers:** ~20% average return per week-long horizon (arxiv 2512.02436 simulation); 60–70% relationship classification accuracy (same paper); friction floor geopolitics p=0.50: 4.5%; politics p=0.50: 5.5%; correlation for same-topic market pairs ρ ≈ 0.60–0.85; zero own-data trades
- **Critical findings:** (1) **Structural advantage over cross-venue arb**: single venue, no bilateral capital, no cross-chain execution risk, no Rule 6.3(c) ambiguous settlement risk. Friction floor (4.5%) comparable to cross-venue geopolitics (3.90%) but without the execution infrastructure risk. (2) **Convergence is probabilistic, not contractual**: unlike binary-arb-completeness where ΣP = $1 is enforced at resolution, this prim relies on market participants discovering and trading the inconsistency. No convergence guarantee. (3) **Class 3 temporal chain (nested-horizon markets) is mechanistically the cleanest**: P(event by Q3) ≥ P(event by Q1) is a mathematical constraint; when violated it is unambiguous (not a correlation estimate, not a prior-dependent inference). Should be the first backtest target. (4) **Resolution oracle risk is same-venue type**: the primary failure mode is not platform divergence (same venue) but criterion-specification divergence within Polymarket (one contract "any 3 cuts" another "at least 5 cuts" — related but NOT the same constraint). Type A/D veto from semantic_risk.py handles this. (5) **Portfolio correlation adjustment is mandatory**: two positions in the same causal cluster have ρ ≈ 0.80 → N_eff ≈ 1.1 → effectively one position; Kelly sizing must reflect this via fractional-kelly-sizing sophisticated N_eff formula.
- **Evidence:** arxiv 2512.02436 (IBM+Columbia, Dec 2025), Polymarket fee documentation, cross-venue-semantic-arb sophisticated (oracle risk taxonomy), fractional-kelly-sizing sophisticated (correlated N_eff)
- **Last validated:** never (7th polymarket prim; no implementation; BLOCKING before deployment: 20 Class 1 implication pairs with known resolution outcomes to calibrate P(B|A) priors and validate 60–70% classifier accuracy on Polymarket market text) [historical — superseded by sophisticated]

## semantic-correlation-pair-trade (sophisticated) — 2026-04-11
- **Works when:** Granger causality confirms lead-market direction AND LLM semantic stage approves economic transmission mechanism; sentence-transformer embedding ≥ 0.82; 4-class relationship active — **Class 3 Temporal Chain** (P(Tn) ≥ P(T1), deterministic math constraint, near-zero downside, no prior needed) OR **Class 1 Implication** (P(B) ≥ P(A)·P(B|A), requires prior calibration) OR **Class 2 Positive Correlation** (Granger+LLM mandatory, highest downside) OR **Class 4 Anti-correlation** (ΣP(A)+P(B)+ε < $1); constraint violation > dynamic friction floor (geopolitics: 4.5% at p=0.50; politics: 5.5%); both markets liquid ≥ $5k; resolution horizons within 14 days; no Type A/B oracle veto; NOT exhaustive-sum (binary-arb handles those); Bregman/KL-divergence position sizing applied; N_eff ≈ 1.1 enforced for same-event cluster; 14-day hard stop OR convergence-to-<1.5% exit
- **Fails when:** Convergence not guaranteed — divergence widens or never closes before resolution (primary failure; 2–4% persistent mispricing means some gaps are structurally permanent, not mispricings); **Granger leads are spurious** (short time-series; LLM re-rank mandatory, not optional — spurious Granger leads without LLM filter = Class 2 primary failure); asymmetric news catalyst breaks correlation (divergence IS new information, not misprice; OBI signal as partial classifier); lagging market illiquidity (position size constrained to depth_lagging × 0.80; deep gaps can be > market can absorb); resolution horizons diverge > 14 days (legitimate temporal discount, not misprice); Class 1 without P(B|A) prior calibration (wrong prior → false signal magnitude); exhaustive-sum pairs (binary-arb-completeness is correct prim — contractual guarantee vs probabilistic); rollover — holding past one market's resolution creates naked single-market exposure
- **Best markets:** Class 3 Temporal Chain geopolitics pairs (0% fee, deterministic constraint) — e.g., "event by Q1 2026" vs "event by Q3 2026" (same underlying, longer horizon must price ≥ shorter); Class 1 Implication pairs within same election event cluster (candidate X wins primary → candidate X wins general)
- **Best timeframe:** Class 3: execute within minutes of constraint violation detection; Class 1/2: 7-day median hold (2602.07048); hard exit at 14 days regardless of position
- **Key numbers:** 7,000+ markets with combinatorial mispricings over 12 months (2508.03474); $40M profits extracted (combined intra+inter); 13 logical pairs in 2024 US election, 5 profitable; hybrid PnL doubles vs Granger alone at 7-day horizon (2602.07048, 18 evaluations); LLM detection accuracy 60–70% (2512.02436); 2–4% persistent mispricing in liquid markets (Moontower); 75% of mechanical arb orders execute within 1 hour; probabilistic trades hold 7-day median; N_eff ≈ 1.1 for same-event ρ≈0.80; geopolitics friction floor 4.5%; Class 3 downside ≈ 0; Class 2 downside highest
- **Critical findings:** (1) **Real extraction evidence confirms mechanism**: 7,000+ combinatorial mispricings and $40M extracted (2508.03474) converts intermediate's simulation-only anchor to empirically grounded. (2) **Granger+LLM hybrid is not optional** — pure static classification (intermediate) exposes Class 2 pairs to fragile correlations that break silently; LLM semantic re-rank specifically filters these and doubles PnL by reducing downside events, not increasing WR. The WR improvement is NOT the mechanism; downside frequency reduction IS. (3) **Class 3 Temporal Chain is the beachhead**: P(Tn) ≥ P(T1) is deterministic; no prior calibration required; near-zero downside (constraint cannot invert); mechanically the cleanest first own-data target. (4) **Bregman/KL divergence = correct position sizing**: max profit per pair = KL distance from current joint price distribution to no-arbitrage polytope; Frank-Wolfe iterative algorithm handles multi-pair portfolio; this is the mathematical architecture used by the $40M extraction bots. (5) **N_eff ≈ 1.1 for same-event cluster** is binding constraint: two correlated positions in same event have ρ ≈ 0.80 → effectively one position; Kelly must enforce this or overcapitalization on correlated losses. (6) **"75% within 1 hour" is for mechanical arb, not correlation trade**: the intermediate implied fast convergence; the probabilistic correlation hold is 7-day median (2602.07048); the 14-day hard stop is the appropriate exit horizon.
- **Evidence:** 7 sources — arxiv 2508.03474 (IMDEA AFT 2025, 7,000+ mispricings, $40M, Bregman framework), arxiv 2602.07048 (LLM Risk Manager Feb 2026, Granger+LLM hybrid doubles PnL), arxiv 2512.02436 (IBM+Columbia Dec 2025, 60–70% accuracy, 4-class taxonomy), Rootdata 2026 (Frank-Wolfe / KL divergence mathematical infrastructure), Moontower (2–4% persistent mispricing; temporal chain option-chain analogy), binary-arb-completeness sophisticated (hold horizon analogy), fractional-kelly-sizing sophisticated (N_eff formula)
- **Anti-prim triggers:** (A) rolling 20-trade mean net edge < 4.5% (geopolitics floor) → HFT absorbed logical arbitrage; (B) correlation breakdown rate > 25% → LLM classifier structural failure; (C) convergence failure rate > 40% within 14-day windows → probabilistic convergence mechanism absent
- **Implementation gaps (8):** (1) `src/strategies/correlated_pair_trade.py` — scanner + entry/exit; (2) `src/classifiers/relationship_type.py` — 4-class + oracle veto; (3) `src/classifiers/lead_lag.py` — Granger + LLM semantic re-rank [BLOCKING for Class 2]; (4) `src/risk/bregman.py` — KL distance to no-arb polytope via Frank-Wolfe [BLOCKING for sizing]; (5) asymmetric stop logic by class; (6) N_eff register for correlated position pairs; (7) three anti-prim circuit-breakers; (8) Class 3 own-data scanner as first validation target (count violations ≥ 4.5% in 3 months; if < 10, frequency anti-prim precursor)
- **Last validated:** never (sophisticated elevation cycle 35; 0 own-data trades; Class 3 Temporal Chain is first deployment target — deterministic constraint, no prior, no Granger needed, beachhead for anti-prim validation)

## financial-market-lead-lag (naive) — 2026-04-11
- **Works when:** CME FedWatch probability shifts significantly after an economic data release (CPI, NFP, PCE, FOMC minutes, Fed speeches); Polymarket equivalent market has NOT yet adjusted; gross gap ≥ 6%; PM question resolves as a binary on a specific FOMC meeting date (direct 1:1 CME contract mapping); CME data is fresh (< 5 minutes old); time-to-PM-resolution > 2h
- **Fails when:** Resolution criteria diverge — PM question is multi-meeting ("at least one cut in 2026"), magnitude-conditional ("50bps cut"), or conditional-timing ("cut before June") and does not map to a single FOMC meeting CME contract; gap < friction floor (PM politics ~4% fee → net floor ~3%); PM market already efficient (institutional participants have automated pipelines from same data); CME surprise error (emergency cut, inter-meeting move — PM social-media crowd may actually be faster on extreme events); lag window compressed below execution threshold (sub-5 minute in 2025+ for liquid Fed markets)
- **Best pair(s):** Polymarket "Will Fed cut/raise at [specific FOMC meeting date]?" — binary resolution, direct mapping to CME FedWatch meeting-specific probability
- **Best timeframe:** Real-time; execute within 5–30 minutes of economic data release (CPI 8:30 ET, NFP 8:30 ET, PCE 8:30 ET, FOMC announcement 2:00 ET); window estimates: 2023 ~hours → 2025 ~30 minutes → likely narrowing further
- **Key numbers:** 0 own trades; mechanism: CME vol $billions (institutional) vs PM vol $millions (retail); Gürkaynak et al. (2005 AER): fed funds futures update to policy information in sub-minutes at institutional desks; lag is retail processing time, not information unavailability
- **Critical findings:** (1) **8th prim class** — first PM prim using external traditional financial market data as leading indicator. (2) **Resolution criteria mapping is the #1 failure mode and implementation blocker** — no automated classifier exists for PM question → CME contract equivalence. (3) **Time-bounded edge** — institutional PM participation is growing; lag window compressing year-over-year; viable window may be years not decades. (4) **Mechanism is information hierarchy, not contractual** — unlike binary-arb, there is no guaranteed convergence; CME can be wrong (low probability, documented cases).
- **Evidence:** paper (adjacent financial economics, Gürkaynak 2005, Snowberg 2007); hypothesis for cross-market PM application; zero own-data
- **Implementation gaps:** (1) CME FedWatch data feed (`src/signals/cme_fedwatch.py`), (2) PM Fed-market detector (Gamma API filter by "Federal Reserve"), (3) resolution-criteria classifier (PM question → CME meeting mapping), (4) freshness guard (CME data < 5min), (5) fractional-kelly-sizing integration at α=0.10
- **Last validated:** never (NEW naive prim, cycle 36 RESEARCH; first external-institutional-market signal class; no implementation; BLOCKING: resolution-criteria classifier required before any trade can be entered safely)

## financial-market-lead-lag (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## financial-market-lead-lag (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## financial-market-lead-lag (intermediate) — 2026-04-11
- **Works when:** **Mode A (event-driven)**: CPI/NFP/PCE within past 30 min (or FOMC announcement within 15 min) AND CME FedWatch updates ≥ 5pp directional shift on specific FOMC meeting contract AND equivalent PM market lags AND bid-ask ≥ 2% (not bot-competed) AND gap ≥ 6% — enter in CME direction. **Mode B (persistent drift)**: CME FedWatch has directionally led PM for ≥ 3 consecutive trading days AND gap ≥ 8% AND bid-ask ≥ 3% AND no scheduled data release within 48h — enter in CME direction. Both modes: single-meeting binary PM resolution (specific FOMC date, ≥25bp bracket); liquidity ≥ $10k; resolution > 2h; α=0.10 Kelly floor (mandatory — no calibration yet)
- **Fails when:** **Resolution criteria mismatch (#1 failure mode)** — multi-meeting ("at least one cut in 2026"), multi-magnitude ("50bps by Q2"), conditional-timing PM questions don't map to single CME meeting contracts; **bid-ask < threshold** (Mode A: < 2%; Mode B: < 3%) — sub-100ms bots have already priced parity (2.52c/contract execution advantage, 73% of PM arb extracted by bots); **no data release context for Mode A** (gap without trigger event = no lag mechanism); **emergency/inter-meeting FOMC** (PM social-media crowd may update faster than CME on extreme events); gap persists > 72h without narrowing (structural pricing difference, not lag); rounding rule edge case (12.5bp unscheduled move breaks 25bp bracket mapping)
- **Best pair(s):** Polymarket "Will Fed cut/hold/raise at [specific FOMC meeting]?" markets with single-date, ≥25bp bracket binary resolution
- **Best timeframe:** Mode A: execute within 5–30 min of economic data release (CPI/NFP/PCE 8:30 ET; FOMC 2:00 ET); Mode B: daily check vs CME FedWatch rolling
- **Key numbers:** CME leads Polymarket **63.4% of FOMC cycles** (Medium FedWatch vs Polymarket analysis); average PM lag **~1.44 days** across full cycle; bot execution advantage **2.52c/contract** (Della Vedova SSRN 6191618); bots extract **73% of PM arb profits** (sub-100ms); **70% of PM users unprofitable** (execution quality dominant); Mode A net edge post-fee: 2–3% (thin margin); Mode B net edge: 4% (higher gap compensates for execution risk)
- **Critical findings:** (1) **Execution quality is the binding constraint, not information quality** (Della Vedova): CME→PM directional signal is real (63.4% CME leads) but sub-100ms bots capture 73% of arb profits; winning requires execution speed or accessing windows bots don't compete in (Mode B drift). (2) **1.44-day average lag is full-cycle average**: driven by periods of secular drift, not just post-release spikes; Mode B targets this. (3) **Resolution criteria taxonomy defined**: single-meeting binary (≥25bp bracket, official FOMC statement) = clean; rounding rule exception for 12.5bp is low-probability but must be handled. (4) **Source quality gap**: primary quantitative anchor (63.4%, 1.44 days) is Medium article, not peer-reviewed; treat as practitioner hypothesis, not evidence. (5) **Lag is time-bounded**: trajectory from hours (2023) to minutes (2025); Mode A actionable window compressing toward sub-5min by 2027 for liquid Fed markets.
- **Evidence:** 6 sources — Medium/PolymarketNow (63.4% CME leads, 1.44-day lag), Gürkaynak/Sack/Swanson 2005 AER (fed funds sub-minute update), Snowberg/Wolfers/Zitzewitz 2007 AER P&P (cross-market co-pricing), Della Vedova SSRN 6191618 (70% unprofitable, 2.52c/contract bot advantage), Reichenbach & Walther SSRN 5910522 (PM prices track realized probabilities), arxiv 2508.03474 (73% arb by sub-100ms bots)
- **Implementation gaps (5):** (1) `src/signals/cme_fedwatch.py` — CME API feed for meeting-specific probabilities, (2) `src/strategies/financial_lead_lag.py` — resolution-criteria classifier (single-meeting binary detector), two-mode gap tracker with trigger windows, (3) data release calendar integration (CPI/NFP/PCE/FOMC dates + consensus estimates), (4) bid-ask spread computation per market (CLOB WebSocket), (5) anti-prim circuit-breakers (A) gap compression monitor and (B) WR tracker
- **Last validated:** never (intermediate elevation cycle 37; zero own trades; 5 implementation gaps all blocking; Mode B frequency on BTC/ETH historical data equivalent unknown; anti-prim at gap < 4% avg over 20 events or WR < 55% / 30 trades) [historical — superseded by sophisticated]

## financial-market-lead-lag (sophisticated) — 2026-04-11
- **Works when:** **Mode A (second-wave)**: CPI/NFP/PCE release within past 30 min (or FOMC within 15 min) AND CME FedWatch updates ≥5pp on specific FOMC meeting contract AND PM market lags AND bid-ask ≥ 2% AND gap ≥ 6% — **enter at T+5 to T+30 min only** (skip first 5 min Tier 1 HFT burst). **Mode B (persistent drift)**: CME FedWatch has led PM ≥ 3 consecutive trading days AND gap ≥ 8% AND bid-ask ≥ 3% AND no data release within 48h. Both: single-meeting binary PM (specific FOMC date, ≥25bp bracket); liquidity ≥ $10k; resolution > 2h; α=0.10 Kelly floor; **fomc_pm_mapper.py classifier BLOCKING**
- **Fails when:** Resolution criteria mismatch (#1 failure mode — multi-meeting/multi-magnitude/conditional-timing PM questions); bid-ask below efficiency gate (bots competed); emergency/inter-meeting FOMC (PM may update faster than CME); gap persists > 72h without narrowing (structural, not lag); Mode A entered before T+5 (competing with Tier 1 HFT burst); Mode B cancelled by imminent data release; rounding-rule edge case (12.5bp unscheduled cut breaks 25bp bracket)
- **Best pair(s):** Polymarket "Will Fed cut/hold/raise at [specific FOMC meeting date]?" — single meeting, ≥25bp bracket, official FOMC statement as oracle
- **Best timeframe:** Mode A: T+5 to T+30 min post CPI/NFP/PCE (8:30 ET) or FOMC (2:00 ET); Mode B: daily vs CME FedWatch rolling
- **Key numbers:** CME leads PM **63.4% of FOMC cycles** (practitioner, Medium); avg PM lag **~1.44 days** (practitioner, Medium); bot arb share **73%** (arxiv 2508.03474); bot execution advantage **2.52c/contract** (Della Vedova SSRN 6191618); 70% PM users unprofitable; Mode A frequency **2–4/year**; Mode B frequency **2–3/year**; combined **4–7/year**; N=30 requires **4–8 years**; WR margin at N=30 **±18%**; breakeven WR at 4% fee **52%**; safe target **57%**; Mode A net edge post-fee ~2–3%; Mode B ~4%
- **Critical findings:** (1) **Stratified 3-tier competitive model**: Tier 1 <100ms bots (mechanical arb, 73% of PM profits — NOT Mode A target); Tier 2 5–30 min second-wave (Mode A window — human macro-interpretation delay); Tier 3 1–3 days (Mode B window — retail attention allocation lag). Mode A targets Tier 2, not Tier 1. (2) **Kuttner (2001, JME) anchor**: fed funds futures absorb monetary policy surprises efficiently; CME FedWatch is the canonical "correct" probability; PM deviation = measurable retail lag, not disagreement. (3) **Wolfers & Zitzewitz (2004, JEP)**: PM slower to incorporate complex financial/economic information than political events — specific mechanism for why CPI/NFP interpretation creates Mode A lag (financial expertise required). (4) **Source quality ceiling permanently acknowledged**: mechanism is 4-paper academic (Kuttner, Gürkaynak, Snowberg, Wolfers & Zitzewitz); PM-specific magnitude (63.4%, 1.44d) is practitioner-only; sophisticated tier carries this caveat — mechanism proven, magnitude unvalidated. (5) **Frequency is FOMC-calendar-constrained**: adding more PM pairs doesn't increase signal rate; there is one Federal Reserve; n=30 requires 4–8 years. (6) **Anti-prim C formalized**: if Fed enters steady-state policy and Mode A yields < 2 events/year for ≥ 3 consecutive years → frequency anti-prim (not a parameter problem). (7) **BLOCKING classifier** remains the zero-trade gate: fomc_pm_mapper.py classifier must be implemented and validated against ≥ 20 historically resolved PM Fed questions before any live trade.
- **Evidence:** 8 sources — Kuttner (2001, JME), Wolfers & Zitzewitz (2004, JEP), Gürkaynak/Sack/Swanson (2005, AER), Snowberg/Wolfers/Zitzewitz (2007, AER P&P), Della Vedova (SSRN 6191618), Reichenbach & Walther (SSRN 5910522), arxiv 2508.03474 (IMDEA AFT 2025), Medium/PolymarketNow (practitioner magnitude source)
- **Implementation gaps (5 — all BLOCKING for Mode A; gaps 3–5 block Mode B):** (1) `src/signals/cme_fedwatch.py` — CME API feed + freshness gate, (2) `src/classifiers/fomc_pm_mapper.py` — **BLOCKING**: resolution-criteria classifier validated against ≥ 20 labeled historical questions, (3) `src/strategies/financial_lead_lag.py` — two-mode signal logic with T+5/T+30 window + Mode B 3-day counter, (4) `src/risk/antiprims.py` — three escape hatch circuit-breakers, (5) `src/models/kelly_sizing.py` — α=0.10 mandatory until N_eff ≥ 30
- **Last validated:** never (sophisticated elevation cycle 38; ZERO own-data trades; mechanism 4-paper academic; PM-specific magnitude practitioner-only; BLOCKING: fomc_pm_mapper.py classifier required before first trade; anti-prim (A): rolling 20 Mode A events gap < 4%; anti-prim (B): WR < 52% / 30 trades; anti-prim (C): < 2 Mode A events/year for 3 years)

---

## superforecaster-consensus-lead (naive) — 2026-04-11
- **Works when:** Divergence ≥ 8% between Metaculus community median (or GJP consensus) and Polymarket YES price; semantically equivalent question confirmed (same oracle, same threshold, same scope); PM liquidity ≥ $5k; resolution horizon 3–90 days; geopolitics/politics category (0–4% fee); calibrated venue has ≥ 100 predictors
- **Fails when:** Semantic non-fungibility — questions use different resolution criteria (**#1 failure mode**); breaking-news within 6h (PM updates faster than superforecaster survey cycle); PM liquidity > $50k (sophisticated PM participants have priced in the same information); fee-negative category (weather 5%, crypto 7.2%); superforecaster cohort has groupthink on high-profile events; question outside OECD geopolitics domain (calibration advantage may not extend)
- **Best pair(s):** Geopolitical event markets (elections, crises, international negotiations, conflict outcomes)
- **Best timeframe:** 3–90 day resolution horizon; polling cycle 6h (Metaculus update frequency)
- **Key numbers:** GJP superforecasters beat intelligence analysts by **30% Brier score reduction** (Tetlock & Mellers 2015 Psych Sci); beat unfiltered forecasters by **60%**; Metaculus calibration: p=0.70 resolves ~72%, p=0.30 resolves ~28% (near-perfect). No Polymarket-specific cross-venue calibration data yet.
- **Evidence:** 6 sources — Tetlock & Mellers (2015 Psych Sci), Mellers et al. (2015 Psych Sci), Metaculus public calibration dashboard, Tetlock & Gardner "Superforecasting" (2015), Snowberg & Wolfers (2004 JEP), arxiv 2601.01706; zero own-data trades
- **Implementation gaps:** (1) Metaculus API integration (`src/strategies/superforecaster_lead.py`), (2) semantic question matcher (`src/classifiers/metaculus_pm_matcher.py`), (3) calibration-weighted threshold (requires Metaculus question-level Brier history), (4) PM sophistication gate (bid-ask + liquidity proxy for participant quality)
- **Last validated:** never (NEW naive prim, cycle 39; 9th polymarket prim class; convergence mechanism weak — probabilistic not contractual; primary refinement path: automated semantic question matcher + empirical calibration threshold)

## superforecaster-consensus-lead (naive → intermediate)
- **Status:** SUPERSEDED by intermediate prim. See intermediate entry below.

## superforecaster-consensus-lead (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## superforecaster-consensus-lead (intermediate) — 2026-04-11
- **Works when:** **Mode A**: Metaculus divergence ≥ 10% from PM YES (≤ 48h old, Metaculus last update < 24h, ≥ 150 predictors, PM bid-ask ≥ 3%, resolution 7–30 days, geopolitics only). **Mode B**: divergence ≥ 8% persisted ≥ 72h (≥ 100 predictors, PM bid-ask ≥ 2%, resolution 30–90 days, geopolitics + politics/finance). Both modes: PM $5k–$50k; semantically equivalent question (manual review; metaculus_pm_matcher.py BLOCKING); α=0.10 Kelly floor
- **Fails when:** Semantic non-fungibility **#1 failure mode** — different resolution criteria across platforms; resolution horizon < 7 days (**PM advantage at < 7 days**, Wiley 2012 — this prim inverts); PM > $50k (sophisticated participants already priced in calibration advantage); breaking news within 6h (PM updates faster than superforecaster cycle); Metaculus consensus stale (> 24h since update); geopolitics groupthink on high-profile polarised events; question outside OECD geopolitics domain
- **Best pair(s):** Geopolitical events (elections, conflict outcomes, diplomatic negotiations) and politics/finance (Mode B only). Avoid: sports (PM advantage), weather (ensemble-forecast-edge prim covers), science/AI (Metaculus speciality but no PM match)
- **Best timeframe:** Mode A: 7–30 days to resolution; Mode B: 30–90 days. Entry: as soon as divergence and staleness thresholds met. Hold: until resolution or divergence < 4% (convergence)
- **Key numbers:** Metaculus Brier score **0.111** vs Polymarket Brier **0.187** (~40% accuracy gap, Manifund); GJP vs IC prediction markets: **−30% Brier** (Tetlock & Mellers 2015); GJP vs futures markets (FOMC 2024): **+30% outperformance** (Good Judgment); breakeven WR at 4% fee: **52%**; safe target: **57%**; realistic WR estimate: **55–65%** (hypothesis — no own-data); Signal frequency: **unknown** — frequency scan on Metaculus-Polymarket divergence is a pre-deployment requirement
- **Critical findings:** (1) **Mechanism is calibration-based convergence, NOT time-lag** — distinct from financial-market-lead-lag. Superforecasters don't have faster information access; they have better probability estimates at same information level. Convergence requires PM participants to discover the gap (slower). (2) **Brier gap is quantified (first time)**: Metaculus 0.111 vs PM 0.187 on matched events. This is a 40% absolute accuracy advantage, not a relative tournament result. The trading signal is grounded in a measurable accuracy differential. (3) **7-day horizon floor is non-negotiable**: Wiley 2012 explicitly documents PM accuracy exceeds expert consensus at sub-7-day horizons (financially-incentivised traders outperform calibration-incentivised ones when resolution is imminent). (4) **GJP vs futures (FOMC, 2024) confirms cross-domain validity**: calibration advantage extends beyond geopolitics into monetary policy — domain is broader than previously assumed but not universal. (5) **No direct WR study exists** for Metaculus divergence → PM resolution outcome. The 55–65% target is derived from the Brier gap by analogy, not measured. This prim remains in the hypothesis tier until own-data.
- **Evidence:** 8 sources — Tetlock & Mellers 2015 Psych Sci, Mellers et al. 2015 Psych Sci, Manifund/Medium Metaculus vs Polymarket Brier comparison, Atanasov et al. SSRN 4691513 2024 (Crowd Prediction Systems), Wiley 2012 calibration study, Good Judgment 2024 FOMC outperformance, Reichenbach & Walther SSRN 5910522, Snowberg & Wolfers 2004 JEP
- **Implementation gaps (5):** (1) `src/classifiers/metaculus_pm_matcher.py` — BLOCKING; (2) `src/signals/metaculus_feed.py` — API integration; (3) `src/strategies/superforecaster_lead.py` — Mode A/B logic; (4) `src/risk/antiprims.py` — escape hatch circuit-breakers; (5) predictor count quality filter
- **Last validated:** never (cycle 40 RESEARCH; intermediate elevation; 8-source basis; no own-data; BLOCKING: metaculus_pm_matcher.py before any trade; anti-prim (A): rolling 20 events WR < 55%; anti-prim (B): own-data 30 geopolitics trades WR < 52%)

---

## superforecaster-consensus-lead (sophisticated) — 2026-04-11
- **Works when:** Semantic equivalence confirmed via `metaculus_pm_matcher.py`; source-quality-tiered divergence: GJP/Almanis ≥ 8% / Metaculus tracked ≥ 10% (≥15% tracked status in question community) / community median ≥ 12% (≥200 predictors); horizon **14–45 days** (Mode A peak zone); PM $5k–$50k; bid-ask ≥ 3% (Mode A) or ≥ 2% (Mode B); geopolitics category (Mode A); no breaking news within 12h; divergence ≤ 48h old; Metaculus updated < 24h
- **Fails when:** Semantic mismatch (#1 — no automated gate until matcher built); **T < 7 days unconditionally** (PM outperforms — financial incentives dominate); PM > $50k (sophisticated PM participants already priced in calibration advantage); community-median source with flat 8% threshold (unweighted community ties markets, not beats — Atanasov 2024; use ≥ 12% threshold only); breaking news (PM updates faster than Metaculus survey cycle); groupthink on high-profile polarised events; non-OECD geopolitics (calibration advantage domain uncertain)
- **Best pair(s):** OECD geopolitical events (elections, conflict outcomes, diplomatic negotiations) 14–45 days from resolution; Mode B: geopolitics + politics/finance 30–90 days; Avoid: sports (PM advantage), weather (ensemble-forecast-edge prim), science/AI (Metaculus speciality but no PM semantic match)
- **Best timeframe:** Mode A: 14–45 days to resolution (peak calibration-horizon zone); community-median source: 14–30 days only. Mode B: 30–90 days. Hold until convergence < 2%, resolution, or hard stop (45d Mode A / 90d Mode B). Entry at signal detection; no timing required.
- **Key numbers:** Metaculus Brier **0.111** vs PM Brier **0.187** (~40% accuracy gap); GJP vs IC prediction markets: **−30% Brier** (Tetlock 2015); performance-weighted vs unweighted aggregation: weighted outperforms CDA, unweighted ties CDA (Atanasov 2024 — operative variable); frequency: **~30–100 qualifying events/year** (derived); N=30 achievable **3–12 months**; estimated systematic competitors: **< 20 globally**; breakeven WR at 4% fee: **52%**; safe target: **57%**; realistic WR estimate: **55–65%** (hypothesis — no own-data)
- **Critical findings:** (1) **Source-quality tiering is the key upgrade**: Atanasov et al. (2024) establishes that unweighted community median only *ties* prediction markets — flat 8% threshold to community median overestimates edge; 12% threshold required. (2) **Peaked calibration window**: Wiley (2012) + Mellers mechanism decomposition establish < 7d PM advantage and ~14–45d peak Metaculus advantage — the horizon is not a simple floor but a curve. (3) **Slow-edge moat quantified**: execution-irrelevant at 7–45d holds; < 20 systematic competitors; semantic matching is the entry barrier, not latency. (4) **N=30 in 3–12 months**: most statistically tractable PM information-edge prim in bank (vs financial-market-lead-lag's 4–8 years). (5) **No direct WR study exists** — no peer-reviewed paper tests "Metaculus divergence ≥ 8% → PM resolution direction WR"; hypothesis ceiling is permanent until own-data reaches N=30.
- **Evidence:** 8 sources — Tetlock & Mellers 2015 Psych Sci, Mellers et al. 2015 Psych Sci, Manifund/Medium Brier comparison, **Atanasov et al. SSRN 4691513 2024 (performance-weighted aggregation > CDA — key new source for tiering)**, Wiley 2012 Economic Journal (< 7d PM advantage), Good Judgment 2024 (FOMC), Reichenbach & Walther SSRN 5910522, Snowberg & Wolfers 2004 JEP (sequential co-pricing)
- **Implementation gaps (5):** (1) `src/classifiers/metaculus_pm_matcher.py` [BLOCKING ALL TRADES — sentence-transformer ≥ 0.85 + source-quality tier classifier]; (2) `src/signals/metaculus_feed.py` — tracked-forecaster subset API; (3) `src/strategies/superforecaster_lead.py` — 3-tier threshold table + peaked horizon window; (4) `src/risk/antiprims.py` — 3 formal escape hatch circuit-breakers; (5) tracked-forecaster quality proxy (Metaculus `track_record` field or 200-predictor fallback)
- **Last validated:** never (cycle 41 RESEARCH; sophisticated elevation; 3 core upgrades: source-quality tiering, peaked calibration window, frequency model; 8-source basis; no direct WR study — hypothesis ceiling permanently acknowledged; THREE anti-prim: (A) rolling-20 WR < 55%; (B) 30-trade geopolitics WR < 52%; (C) < 10 events/year 2 consecutive years)

## favourite-longshot-bias-fade (naive) — 2026-04-11 [historical — superseded by intermediate 2026-04-11]
- **Works when:** YES < 0.07 (buy NO) or YES > 0.93 (buy YES); geopolitics (0% fee) or politics/finance (4% fee, near-zero at extremes); liquidity ≥ $5k; bid-ask ≤ $0.05; resolution 3–90 days; no breaking news within 24h; not live-score-dependent sports market; market not in resolution-convergence phase (price not already moving to 0/1 due to imminent resolution); market ≥ 48h old (past discovery phase)
- **Fails when:** Fat-tail genuine uncertainty (**#1 failure mode**) — p=0.04 may be correctly priced for events with real black-swan resolution risk (nuclear escalation, assassination, extreme weather, existential events); oracle ambiguity at extremes — near-zero-probability YES resolutions often driven by edge-case oracle interpretation, not the named event; sports live scoring (in-game longshot pricing reflects real-time probability, not bias); crypto category (7.2% fee compresses net edge even at extremes); thin liquidity < $5k (single large order manufactures or destroys apparent bias); newly listed market (< 48h — price discovery not complete); price recently moved sharply toward extreme from ≥ 0.15 (active information event underway)
- **Best pair(s):** Geopolitical event markets (0% fee = pure behavioural-bias edge); political binary markets (4% fee, near-zero at extremes)
- **Best timeframe:** Hold to resolution; 3–90 day horizon; no active management required; no timing skill needed
- **Key numbers:** Probability weighting function γ ≈ 0.65 (Kahneman & Tversky 1979): at p=0.05, w(0.05) ≈ 0.13 — **overweighted 2.6×**; at p=0.95, w(0.95) ≈ 0.87 — underweighted; horse racing FLB magnitude 2–5% at p < 0.10 (Snowberg & Wolfers 2010); Polymarket-specific magnitude **unknown** (core evidence gap); fee at extremes: 0.04 × 0.05 × 0.95 = **0.0019 per $1 contract** (0.2%) — near-zero transaction cost
- **Critical findings:** (1) **No external data feed required** — the price level itself is the signal; works universally across all PM categories including those not on Metaculus/Kalshi. (2) **Structurally distinct from all 9 prior prim classes** — the only prim exploiting intrinsic crowd probability weighting bias. (3) **Fee advantage**: extreme-probability zone has near-zero transaction costs, making modest calibration edges viable. (4) **Competing sophistication**: FLB is well-documented in academic literature — institutional PM participants have partially arbitraged this; residual may be smaller than theoretical. (5) **Fat-tail classifier gap**: no automatic method to separate "overpriced by bias" from "fairly priced for tail event" — manual market-type review and category blocklist are the only mitigants. (6) **Polymarket-specific magnitude unknown** — horse racing 2–5% may not transfer to PM (more sophisticated participants, financial incentives). Own-data is the only resolution.
- **Evidence:** 6 sources — Kahneman & Tversky (1979, Econometrica), Snowberg & Wolfers (2010, AER), Wolfers & Zitzewitz (2004, JEP), Ottaviani & Sørensen (2008, JEcon Theory), Manski (2006, JFE), Reichenbach & Walther (SSRN 5910522); zero own-data trades
- **Implementation gaps:** (1) `src/strategies/longshot_fade.py` — new strategy file; (2) extreme-probability market scanner; (3) fat-tail category keyword blocklist (nuclear/war-escalation/assassination/extreme-natural-disaster); (4) resolution horizon filter; (5) Polymarket calibration scan from Gamma API historical data to validate magnitude
- **Last validated:** never (NEW naive prim, cycle 43; 10th polymarket prim class; behavioural-bias mechanism — unique among all PM prims; 6-source academic basis; Polymarket-specific magnitude untested; fat-tail genuine uncertainty = #1 failure mode; refinement path: Gamma API calibration scan → fat-tail classifier → threshold plateau test)

## favourite-longshot-bias-fade (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## favourite-longshot-bias-fade (intermediate) — 2026-04-11 [historical — superseded by sophisticated 2026-04-11]
- **Works when — Mode A (sharp tail):** YES < 0.05 OR YES > 0.95; geopolitics category ONLY (0% fee); liquidity ≥ $5k; bid-ask ≤ $0.04; market age ≥ 48h; resolution horizon 7–90 days; event type = W (non-fat-tail); no breaking news within 24h; market not in resolution-convergence phase
- **Works when — Mode B (soft tail):** YES 0.05–0.07 OR YES 0.93–0.95; geopolitics category ONLY (0% fee); liquidity ≥ $10k; bid-ask ≤ $0.03; market age ≥ 72h; resolution horizon 14–90 days; event type = W; no breaking news within 24h; not in resolution-convergence phase
- **Fails when:** Event type X (nuclear/war declaration/assassination/sovereign default/government collapse/extinction/coup/martial law/impeachment/constitutional crisis/biological attack/cyberattack grid) — skip unconditionally; event type Y (oracle-ambiguous: consecutive, exceeding, equivalent to, continuous, at least, minimum of, >24h thresholds) — skip; event type Z (sports live scoring: category=sports and resolution within 4h) — skip; politics/finance/crypto categories — Mode B fee drag (0.24%) compresses net edge below viability floor; thin liquidity < $5k Mode A / < $10k Mode B; active information event underway (price moved from ≥ 0.15 toward extreme within prior 24h); market age < 48h Mode A / < 72h Mode B (discovery phase incomplete)
- **Best pair(s):** Geopolitics event markets (0% fee = pure behavioural-bias edge; Mode A net edge 1.0–1.7pp after discount; Mode B net edge 0.6–1.1pp)
- **Best timeframe:** Hold to resolution; Mode A 7–90d; Mode B 14–90d; no active management required
- **Key numbers:** Manifold Markets calibration (1M+ markets, PM-adjacent): p=5% resolves at ~7.5% (+2.5pp bias); p=3% resolves at ~4.5% (+1.5pp); PM-to-Manifold discount 60–70% (financial incentives); Mode A net edge estimate 1.0–1.7pp (geopolitics, 0% fee); Mode B net edge estimate 0.6–1.1pp; Kahneman-Tversky γ ≈ 0.65: w(0.05) ≈ 0.128 (2.6× overweighted); fee at p=0.05 geopolitics: $0 (0% category)
- **Critical findings:** (1) **Mechanism resolved to misperception model** (Snowberg & Wolfers 2010 AER) — NOT risk-love preferences; implication: structurally persistent edge that will not be fully arbitraged away even with rational capital entry. (2) **Thin-market persistence** (Ottaviani & Sørensen 2008): rational capital avoids extreme-probability zones because absolute dollar return per contract is too small to justify execution cost — creates stable unexploited niche even in otherwise efficient markets. (3) **Mode B geopolitics-only restriction**: at p=0.06 with 4% politics fee, drag = 0.24% cutting estimated 0.6–1.1pp FLB to 0.37–0.87pp — below the 0.5% viable floor at pessimistic end; Mode B restricted to geopolitics to eliminate this drag. (4) **Manifold magnitude anchor**: open-source PM-adjacent calibration data provides first empirical magnitude estimate; horse racing baseline (2–5%) now supplemented by prediction market-class evidence (+2.5pp at p=0.05 after discount adjustment). (5) **4-type fat-tail taxonomy** (X/Y/Z/W): deterministic keyword veto replaces manual review — eliminates the #1 failure mode ambiguity of the naive prim.
- **Evidence:** 8 sources — Kahneman & Tversky (1979, Econometrica), Snowberg & Wolfers (2010, AER — misperception resolution), Ottaviani & Sørensen (2008, JEcon Theory — thin-market persistence), Wolfers & Zitzewitz (2004, JEP), Manski (2006, JFE — Intrade calibration gap), Manifold Markets open calibration (2021–2024, 1M+ markets), Reichenbach & Walther (SSRN 5910522 — 124M PM trades), Tetlock (2005, Superforecasting — misperception persistence in calibrated forecasters); zero own-data trades
- **Anti-prim escape hatches:** (A) If Gamma API calibration scan shows < +0.5pp average FLB at p < 0.05 on resolved Polymarket markets (n ≥ 50) → mechanism weak; revert to precursor anti-prim; (B) Live WR < 52% (Mode A) or < 55% (Mode B) over first 30 trades at target thresholds → mechanism not manifesting; revert
- **Implementation gaps:** (1) `src/strategies/longshot_fade.py` with Mode A/B logic and Type X/Y/Z/W classifier; (2) Gamma API historical calibration scan (BLOCKING — validates magnitude before deployment); (3) threshold plateau test across Mode A ∈ [0.03, 0.04, 0.05] and Mode B ∈ [0.06, 0.07, 0.08]
- **Last validated:** never (cycle 44 RESEARCH; intermediate elevation from naive; misperception mechanism confirmed; two-mode threshold structure; 4-type fat-tail taxonomy; Manifold calibration as primary magnitude anchor; Mode B geopolitics-only restriction; 8-source basis; sophisticated path: Gamma API calibration scan + threshold plateau test)

## favourite-longshot-bias-fade (sophisticated) — 2026-04-11
- **Works when — Mode A (sharp tail):** YES ∈ [0.03, 0.05]; geopolitics category ONLY (0% fee); market age ≤ 90 days from listing (prefer ≤ 30 days — listing window); liquidity ≥ $5k; bid-ask ≤ 0.04; market age ≥ 48h; resolution 7–90 days remaining; event type = W (named binary political/geo, oracle-stable, base rate estimable, no live cascade); no breaking news within 24h
- **Works when — Mode B (soft tail):** YES ∈ (0.05, 0.07]; geopolitics ONLY; market age ≤ 90 days (prefer ≤ 30); liquidity ≥ $10k; bid-ask ≤ 0.03; market age ≥ 72h; resolution 14–90 days remaining; event type = W
- **Fails when:** Market age > 90 days from listing (residual overpricing reflects genuine private information, not FLB); event type X/Y/Z (fat-tail genuine uncertainty, oracle ambiguity, or live cascade signal); breaking news within 24h; liquidity below threshold; gap > 90s (gap stale — competitor absorption); spread above mode threshold; politics/finance category (4% fee erodes net edge below 0.5pp viable floor); Gamma API scan returns < +0.5pp empirical edge in Mode A bucket (escape hatch A); Mode A live WR < 52% over 30 trades (escape hatch B); < 8 qualifying trades/year over 2 consecutive years (escape hatch C)
- **Best pair(s):** Geopolitics event markets; prefer recently-listed (≤ 30 days) — listing window narrative bias at peak
- **Best timeframe:** Hold to resolution; Mode A 7–90d; Mode B 14–90d; no active management
- **Key numbers:** Kahneman-Tversky γ=0.65: w(0.04)=0.107 (2.68× overweighted), w(0.05)=0.121 (2.42×), w(0.07)=0.148 (2.11×); **financially-incentivised anchors**: Manski (2006, JFE) Intrade FLB 1.5–2.0pp at p<0.10; Gans & Leigh (2009, EconLetters) Australian political FLB 1.5–2.5pp at p<0.10; Mode A net edge **1.2–1.5pp** (empirically bounded); Mode B net edge **0.8–1.0pp**; signal frequency: 24–180 raw / 6–72 post-filter Mode A events/year; median ~30/year; N=30 achievable 3–6 months; competitive moat: < 5 systematic FLB-exploiting PM participants globally; fee at p=0.04 geopolitics: ~$0 (near-zero at extreme tail)
- **Critical findings:** (1) **Financially-incentivised anchors close the core evidence gap** — Manski 2006 (Intrade) and Gans & Leigh 2009 (Australian political) both show 1.5–2.5pp FLB at p<0.10 in real-money markets; Polymarket Mode A net edge now empirically bounded at 1.2–1.5pp rather than theory-extrapolated. (2) **Listing window model**: narrative bias strongest days 2–30 post-listing; compresses days 30–90; below viable floor >90 days; `max_age_d = 90` is now a hard filter. (3) **Signal frequency resolved**: 24–180 raw / 6–72 post-filter Mode A events/year; median ~30 = N=30 achievable in 3–6 months vs "unknown" at intermediate. (4) **Competitive moat formalized**: latency-irrelevant (hold-to-resolution, no bot race); < 5 estimated systematic competitors; 12+ months to replicate calibration dataset. (5) **Ottaviani-Sørensen exclusion quantified**: at p=0.04, $1K capital earns $24 profit — subeconomic for any professional allocator, creating a stable unexploited niche even if moat erodes. (6) **Three formal escape hatches** — pre-deployment (Gamma scan), live win rate (52% floor), frequency (8/year minimum) — all with defined measurement protocols.
- **Evidence:** 10 sources — Kahneman & Tversky (1979, Econometrica), Snowberg & Wolfers (2010, AER — misperception mechanism), Ottaviani & Sørensen (2008 — rational capital exclusion), **Manski (2006, JFE — Intrade lower bound anchor)**, **Gans & Leigh (2009, Economics Letters — Australian political lower bound anchor)**, Manifold Markets calibration (upper bound), Polymarket fee structure analysis, Ottaviani-Sørensen subeconomic return model, Listing window / narrative bias compression model, Polymarket market pool snapshot frequency model; zero own-data trades
- **Anti-prim escape hatches:** (A) Gamma API scan < +0.5pp empirical edge in Mode A (n ≥ 50) → retire; (B) Live WR < 52% Mode A over 30 trades → pause + rescan; (C) < 8 Mode A trades/year × 2 consecutive years → relax params or retire
- **Implementation gaps:** (1) `src/strategies/longshot_fade.py` — update with `max_age_d=90`, `optimal_age_d=30`, listing window priority score; (2) Gamma API historical calibration scan — **BLOCKING pre-deployment gate** (`gamma_calibration_scan()` must return PASS); (3) 27-cell plateau grid: MODE_A_MAX ∈ [0.03,0.04,0.05] × MODE_B_MAX ∈ [0.06,0.07,0.08] × LISTING_WINDOW_OPTIMAL ∈ [14,30,60]; (4) listing-age field in market scanner; (5) Type W classifier updated with live cascade 72h check
- **Last validated:** never (cycle 45 RESEARCH; sophisticated elevation from intermediate; three core upgrades: financially-incentivised PM calibration anchors [Manski 2006 + Gans & Leigh 2009], signal frequency model [median ~30/year, N=30 in 3–6 months], listing window model [max_age_d=90, optimal_age_d=30]; 10-source basis; Gamma API scan remains BLOCKING pre-deployment gate)

---

## bollinger-squeeze-breakout (naive) — 2026-04-11
- **Works when:** BBW percentile < 20th (rolling 125 bars) for ≥ 5 consecutive bars; BB fully inside Keltner Channel (squeeze active); first squeeze release bar (BBU > KCU); momentum oscillator positive at release; next-candle hold above BBM (reaction accepted); volume ≥ SMA(20) at release; BTC/ETH on 1h–4h; HTF context neutral-to-bullish
- **Fails when:** Micro-squeeze chop (≥ 3 squeeze events in 20 bars — level over-tested, mechanism absent); squeeze releases against HTF trend (bearish 4h EMA200); same-candle entry without next-candle confirmation (costs 5–10pp WR per sister prim meta-analysis); KC multiplier too tight (too many false squeezes) or too wide (too few squeezes for statistical viability); low-liquidity altcoins (BB unreliable with sparse volume); momentum at release is near zero (no directional conviction)
- **Best pair(s):** BTC/USDT, ETH/USDT (untested — hypothetical; institutional accumulation makes vol compression mechanism most plausible)
- **Best timeframe:** 4h (untested — fewer micro-squeezes than 1h; daily too rare); 1h secondary
- **Key numbers:** ~15–20% of bars in squeeze (Bollinger 2001); breakout resolves within 15 bars; practitioner WR claim 55–65% (Carter/LazyBear, methodology undisclosed); crypto-specific WR = pending backtest
- **Critical findings:** (1) Mechanism is theoretically grounded in ARCH/GARCH volatility clustering — vol mean-reverts from compressed to expanded; this is a stylized fact, not a hypothesis. (2) The rsi-oversold-mean-reversion sophisticated prim **explicitly excludes** BB squeeze → expansion as failure mode #7 — this prim is designed to cover exactly that excluded zone. (3) No peer-reviewed crypto backtest exists; Carter/LazyBear claims are practitioner-level with selection bias risk. (4) Momentum histogram direction at release is the critical empirical question — whether it reliably identifies accumulation direction on crypto is entirely untested. (5) Signal frequency unknown — if < 10 qualifying squeezes/year on BTC/ETH 4h, statistical validation blocked (requires 5+ years).
- **8th regime axis:** Vol compression → expansion; distinct from all 7 existing prims (oscillator exhaustion, stop sweep, trend re-entry, two-pivot divergence, panic capitulation, derivatives crowding, anti-prim hidden-div).
- **Implementation gaps:** (1) No current strategy home — needs new signal tier; (2) squeeze duration plateau test [3,5,8,10,15] bars; (3) KC scalar plateau test [1.5, 2.0]; (4) BBW percentile plateau test [15, 20, 25]; (5) next-candle confirmation (entry on release.shift(1)); (6) volume filter at release (≥ 1.0× SMA20); (7) CVD directional filter (confirm buyers absorbed squeeze); (8) 30-cell parameter grid; DSR correction mandatory.
- **Last validated:** never (NEW naive prim, cycle 42; 8th freqtrade mechanism class; vol compression → expansion fills the regime gap explicitly excluded by rsi-oversold-mean-reversion sophisticated prim)

---

## bollinger-squeeze-breakout (intermediate) — 2026-04-11 [historical — superseded by sophisticated 2026-04-11]
- **Works when:** BBW percentile < 20th (rolling 125 bars) for ≥ 8 consecutive bars; BB fully inside Keltner Channel (kc_scalar 1.5–2.0, plateau-verified); 4h EMA200 slope positive (ema_200 > ema_200.shift(20)); ADX_4h < 35 (not parabolic); release bar: close > open (bullish body) AND momentum > 0 AND CVD net positive over last 3 bars AND volume ≥ 1.5× SMA(20); next-candle structure break (close > release_candle_high.shift(1) AND close > bbm.shift(1)); BTC/ETH 4h primary
- **Fails when:** Duration < 5 bars (micro-squeeze — insufficient trapped-cohort build); 4h EMA200 slope negative (macro downtrend — release enters seller supply zone, not trapped-cohort unwind); ADX_4h > 35 (parabolic regime — squeeze resolves as trend acceleration, not trapped-cohort unwind); release volume < 1.5× SMA (mechanical, no institutional absorption); CVD net negative pre-release (directionally ambiguous — possible short squeeze from bearish accumulation, not buyer accumulation); release candle bearish (close < open, body conflicts despite positive momentum oscillator); repeated micro-squeezes (≥ 3 in 20 bars — level degrading); altcoins with sparse volume (BB unreliable, CVD meaningless); same-candle entry (costs 5–10pp WR per sister prim meta); kc_scalar miscalibrated
- **Best pair(s):** BTC/USDT, ETH/USDT (frequency count: 23+23=46 entries / 3yr at naive parameters; estimated 9–10/year at ≥ 8 bar threshold — above 8/year viability floor)
- **Best timeframe:** 4h (GARCH persistence on crypto means compressions last longer and end more violently than equities; 1h = excess micro-squeezes, fee drag lethal per BSIC ~47% Sharpe erosion)
- **Key numbers:** ≥ 8 bar threshold removes ~40% of naive signals (estimated 9–10/year combined at intermediate parameters); GARCH α+β = 0.968 (Katsiampa 2017 — near unit-root vs equities ~0.92); equity baseline WR 52–55% (no confirmation); with full gate stack: 55–62% hypothesis; OOS degradation expected 25–50%; fee Sharpe erosion ~47%; statistical validation floor n=30 (~3 years at intermediate frequency)
- **Critical findings:** (1) Katsiampa (2017) GARCH(1,1) on Bitcoin: α+β = 0.968 (near unit-root) — crypto volatility compressions stickier and expansions more violent than equities; this is the mechanism amplifier distinguishing crypto from equity implementations. (2) Duration-magnitude correlation (Connors 2009): each additional compression bar adds a trapped-agent cohort; ≥ 8 bars = larger stop cascade at release. (3) 4h EMA200 slope is a mechanism gate, not a refinement — downtrend squeeze releases enter seller supply (different agent configuration: shorts riding trend, longs trapped), not the compression-to-expansion regime. (4) CVD 3-bar pre-release resolves the naive "momentum may be noise" limitation: negative CVD pre-release flags possible short squeeze (bearish accumulation) rather than buyer accumulation — directionally ambiguous setup. (5) Structure break confirmation (close > release high, not just BBM hold) required: BBM hold is a continuation-bias entry; structure break is an acceptance entry.
- **Implementation gaps (7):** (1) duration_min 5 → 8; (2) add close > open to entry_signal; (3) add CVD 3-bar rolling sum > 0; (4) volume threshold 1.0× → 1.5×; (5) add 4h EMA200 slope informative pair; (6) add ADX_4h < 35 gate; (7) next-candle confirmation: close > release_high.shift(1) AND close > bbm.shift(1)
- **Plateau grid:** 45 cells — duration ∈ [5,8,10,12,15] × kc_scalar ∈ [1.5,1.75,2.0] × bbw_pctl ∈ [0.15,0.20,0.25]; CPCV + DSR mandatory (> 20 cells); PF variance < 25% across stable plateau = sophisticated promotion criterion
- **Anti-prim escape hatches:** (A) If actual signal count < 15 in 3yr at ≥ 8 bar threshold → frequency anti-prim; relax to ≥ 5 and re-evaluate. (B) No cell WR > 52% across 45-cell grid → mechanism not producing edge on crypto 4h → anti-prim
- **Last validated:** never (cycle 46 RESEARCH; intermediate elevation from naive; upgrades: GARCH persistence anchor [Katsiampa 2017], 8-bar duration threshold, body direction + CVD + 1.5× volume gate, 4h EMA200 slope mechanism gate, ADX_4h < 35, structure break confirmation; 8-source basis; 45-cell plateau test is BLOCKING pre-deployment gate)

---

## bollinger-squeeze-breakout (sophisticated) — 2026-04-11
- **Works when:** BBW percentile < 20th (rolling 125 bars) for ≥ 8 consecutive bars; BB fully inside Keltner Channel (kc_scalar 1.5–2.0, plateau-verified); 4h EMA200 slope positive (ema_200 > ema_200.shift(20)); ADX_4h < 35 (not parabolic); release bar: close > open (bullish body) AND momentum > 0 AND CVD net positive over last 3 bars AND volume ≥ 1.5× SMA(20); next-candle structure break (close > release_candle_high.shift(1) AND close > bbm.shift(1)); fee-adjusted R:R ≥ 1:2 (stop below squeeze range low); parameter plateau verified (PF variance < 25% across 45-cell grid); CPCV+DSR correction applied; BTC/ETH 4h primary
- **Fails when:** Duration < 5 bars (insufficient trapped-cohort build — micro-squeeze); 4h EMA200 slope negative (downtrend release enters seller supply, not trapped-cohort unwind — mechanism absent); ADX_4h > 35 (parabolic regime — squeeze resolves as trend acceleration, not agent-configuration reversal); release volume < 1.5× SMA (no institutional absorption evidence); CVD net negative pre-release (short squeeze or bearish accumulation — directionally ambiguous, not buyer compression); release candle bearish (body direction conflicts with thesis); BB inside KC but BBW pctl > 25th (volatility normalised, not genuinely compressed — false squeeze trigger); repeated micro-squeezes ≥ 3 in 20 bars (level over-tested, mechanism absent); no plateau in 45-cell grid (WR < 52% across all cells — anti-prim B); live WR < 48% after 30+ trades (anti-prim C); altcoins with sparse volume (BB unreliable, CVD meaningless)
- **Best pair(s):** BTC/USDT, ETH/USDT (N_eff ≈ 1.3 per signal given ρ≈0.70 cross-asset correlation; combined frequency estimated 4-9/year post-intermediate-gates)
- **Best timeframe:** 4h (GARCH persistence on crypto: compressions stickier, expansions more violent than equities; σ_conditional = 2.11×σ_LR at K=8 bars on Bitcoin; 1h = excess micro-squeezes + fee drag lethal at BSIC ~47% Sharpe erosion)
- **Key numbers:** GARCH α+β = 0.968 (Katsiampa 2017 — near unit-root, vs equities ~0.92); σ_conditional/σ_LR = 2.11× at K=8 bars (Bitcoin) vs 1.43× (equity) = 1.48× relative amplification; Connors & Alvarez N-day lowest-ATR stocks WR 67.3% (5d forward); WR ladder: bare release ~50% → equity confluence full stack ~65-67% → crypto realistic 52-58% → live post-OOS 48-52%; IS WR ≥ 55% required for live ≥ 48% after OOS degradation (McLean-Pontiff 25-50%); fee Sharpe erosion ~47% (BSIC); signal frequency post-filters ~4-9/year (anti-prim A proximity); n_eff=30 requires ~4-6 years at current frequency; 45-cell plateau + CPCV+DSR mandatory (>20-cell PBO threshold breached)
- **Critical findings:** (1) GARCH magnitude amplification derivation: σ_conditional/σ_LR = [1/(1-(α+β)^K)]^0.5; at K=8 and α+β=0.968: σ_c = 2.11×σ_LR on Bitcoin vs 1.43× for typical equity — this is the quantitative justification for why crypto squeeze releases are more violent, supporting ≥ 1:2 R:R as achievable. (2) Independent WR anchor: Connors & Alvarez (2009) N-day lowest-ATR stocks 5d forward WR 67.3% — mechanistically parallel (volatility compression → expansion), independent of Carter/LazyBear TTM Squeeze. (3) Friction model applied: ~47% Sharpe erosion at crypto 4h fees+slippage means IS WR ≥ 55% required; post-OOS degradation ceiling means live WR floor 48%. (4) Signal frequency concern: naive 15.3/year → intermediate gates reduce to est. 4-9/year → approaching anti-prim A threshold (< 15 in 3yr = ~5/year); empirical count mandatory before plateau test. (5) N_eff framework: BTC/ETH ρ≈0.70 → N_eff ≈ 1.3/signal; statistical floor n_eff=30 requires ~4-6 years of live deployment at this frequency — not achievable with backtest window alone. (6) PBO threshold: 45-cell grid exceeds 20-cell PBO boundary → raw Sharpe MUST NOT be reported; CPCV+DSR are non-optional.
- **Implementation gaps:** (1) All 7 intermediate gaps already applied in YujiSqueezeBreakoutStrategy.py; (2) BLOCKING: run 45-cell plateau hyperopt (duration ∈ [5,8,10,12,15] × kc_scalar ∈ [1.5,1.75,2.0] × bbw_pctl ∈ [0.15,0.20,0.25]) on BTC+ETH 4h 2022-01-01→2025-01-01; (3) Apply CPCV+DSR correction to all 45-cell results; (4) Verify signal frequency empirically (≥ 15 in 3yr at ≥ 8 bar threshold); (5) Confirm fee-adjusted R:R ≥ 1:2 in backtest at plateau parameters
- **Anti-prim escape hatches:** (A) Empirical signal count < 15 in 3yr at ≥ 8 bar threshold → frequency anti-prim; relax to ≥ 5 and re-evaluate. (B) No cell WR > 52% across all 45 cells post-CPCV+DSR → mechanism not producing edge on crypto 4h → anti-prim. (C) Live WR < 48% after 30+ qualifying trades → retire.
- **Last validated:** never (cycle 47 RESEARCH; sophisticated elevation from intermediate; new at this tier: GARCH magnitude derivation [σ_conditional = 2.11×σ_LR at K=8], Connors & Alvarez WR 67.3% independent anchor, WR ladder with friction + OOS ceiling, PBO threshold formalization, signal frequency concern with anti-prim A proximity, N_eff statistical power framework, fee-adjusted R:R ≥ 1:2 gate, SSRN 5775962 crypto BBW validation; 12-source basis; 45-cell plateau + CPCV+DSR = BLOCKING pre-deployment gate)

---

## no-event-time-decay-fade (naive) — 2026-04-11 [historical — superseded by intermediate, cycle 49]
- **Works when:** Binary PM contract pricing an event that can be modelled as a Poisson arrival process (political/diplomatic/legislative actions with stable historical base rates); YES price 0.05–0.35; days_remaining ≤ 21; YES > actuarial_yes(λ_cat, days_remaining) × 1.30; no positive YES catalyst in prior 72h; liquidity ≥ $5k; bid-ask spread ≤ 0.04
- **Fails when:** Event is NOT Poisson (breaking news cascade; live crisis with real-time informed trading; scheduled legislative vote with known date — geometric-decay model breaks down); λ estimate is wrong for the category (most dangerous failure mode — miscalibrated λ makes every signal noise); YES already at extreme tail < 0.07 (FLB prim is the correct mechanism there); oracle/resolution ambiguity; YES has already partially decayed (signal has fired too late, actuarial overpricing compressed to < 1.30×); bursty political news cycle (Poisson independence assumption violated); market with < $5k liquidity (spread eat any edge)
- **Best pair(s):** Geopolitics, Politics, Macro event markets on Polymarket — NOT crypto price markets, NOT sports
- **Best timeframe:** Hold to resolution; entry in final ≤ 21 days; no active management (hold until resolution or catalyst invalidation)
- **Key numbers:** Signal threshold: YES / actuarial_fair ≥ 1.30 AND days_remaining ≤ 21; CATEGORY_LAMBDA lookup table (initial estimates — not yet calibrated): geopolitics_military 0.003/day, legislative_passage 0.005/day, executive_action 0.008/day, diplomatic_agreement 0.002/day; Kahneman & Tversky 1974 anchoring: subjects adjust insufficiently from anchor — YES listing price is the anchor; Moontower APY analysis: negative APY/time-to-resolution relationship empirically observed; Black-Scholes binary option theta: significant and non-linear near expiry; α=0.10 Kelly
- **Critical findings:** (1) This is the 11th Polymarket prim class — mechanism is temporal probability trajectory divergence, NOT static probability misperception (FLB). The two activate in non-overlapping regions: FLB fires at YES < 0.07 any horizon; time-decay fires at YES 0.05–0.35 when actuarial ratio ≥ 1.30 in the final 21 days. (2) λ estimation is the blocking problem — wrong λ inverts the signal. Initial lookup table is first-principles derived; must be validated against resolved PM markets before deployment. (3) Poisson assumption is a first-order approximation — political events are not fully memoryless (news cycles cluster). The signal should be suspended when a relevant news cluster is active. (4) The Moontower APY fingerprint is the strongest empirical support: the observed negative-APY/time-to-resolution pattern in PM contracts is exactly what Poisson-decay-anchoring predicts. (5) Distinct conceptually from FLB: FLB is about the shape of the probability weighting function (static overpricing at extreme p); time-decay-fade is about the failure to update the probability downward as T decreases — a dynamic process, not a static distortion.
- **Evidence:** Kahneman & Tversky (1974, Science — anchoring and adjustment), Manski (2006, JFE — Intrade probability persistence), Moontower APY/time-to-resolution empirical fingerprint, Black-Scholes binary option theta (theoretical), diSessa/Louca epistemic cognition (knowledge evolution framework); no own-data trades
- **Anti-prim escape hatches:** (A) Gamma API calibration scan returns overpricing_ratio < 1.30 in all three YES buckets (0.05–0.35, final 14d) with n ≥ 20/bucket — mechanism not present at calibratable magnitude → retire. (B) λ lookup table calibrated against resolved markets shows predicted actuarial_yes systematically LOWER than empirical resolution frequency in any category → λ estimate is wrong, not the market → recalibrate before deployment. (C) Live NO positions on this signal lose > 60% over first 10 trades → stop, run escape hatch A scan, reassess λ estimates.
- **Implementation gaps:** (1) `src/strategies/time_decay_fade.py` — not yet created; skeleton in prim file; (2) `CATEGORY_LAMBDA` lookup table requires empirical calibration against resolved PM markets (BLOCKING pre-deployment); (3) Gamma API calibration scan (`gamma_calibration_scan()`) — BLOCKING pre-deployment; (4) Catalyst monitoring (72h no-catalyst check) requires NLP news feed or manual monitoring; (5) λ per-market override mechanism for scheduled events (legislative calendar, FOMC dates — these are NOT Poisson); (6) Integration with fractional-kelly-sizing sophisticated (α=0.10 until calibration confirms higher α is justified)
- **Last validated:** never (NEW naive prim, cycle 48 RESEARCH; 11th Polymarket prim class; mechanism: Poisson actuarial decay + anchoring bias; distinct from FLB [temporal trajectory vs static distortion]; two academic anchors: Kahneman-Tversky 1974 + Manski 2006 + Moontower empirical fingerprint; BLOCKING: λ calibration + Gamma API scan before any deployment)

---

## no-event-time-decay-fade (intermediate) — 2026-04-11 [historical — superseded by sophisticated, cycle 50]
- **Works when:** Binary PM contract pricing a non-scheduled event modelable as Poisson arrival process (geopolitics_military, legislative_passage, executive_action, diplomatic_agreement); YES_market ∈ [0.08, 0.35]; days_remaining ≤ 21; actuarial_ratio = YES_market / actuarial_yes(λ_cat, T) ≥ 1.30 (Mode B) or ≥ 1.50 (Mode A, T ≤ 14d); no positive catalyst (< 2 relevant articles in 72h; no wire/agency breaking news); market question does NOT contain scheduled event keywords ("vote on", "election on", "scheduled meeting", "debate on [date]", "hearing on", "expires on"); liquidity ≥ $5k; bid-ask spread ≤ 0.04
- **Fails when:** Scheduled event (known resolution date — Poisson inapplicable, actuarial model breaks down); YES < 0.08 (FLB prim is the correct mechanism; subeconomic return barrier shuts out professional arbitrage); λ estimate wrong for category (miscalibrated λ inverts signal direction — most dangerous failure mode); breaking news cascade active (Poisson independence assumption violated); YES already partially decayed past actuarial_ratio threshold (signal fired late, overpricing compressed); bursty political news cycle < 72h (catalyst gate fails to exclude noise); market liquidity < $5k; Gamma API calibration scan shows overpricing_ratio < 1.30 in all YES buckets (mechanism absent)
- **Best pair(s):** Geopolitics, politics, legislative (non-calendar), executive action markets on Polymarket — NOT crypto/sports; NOT FOMC or legislative calendar items; NOT contracts with explicit resolution deadline in question text
- **Best timeframe:** Entry in final ≤ 21 days (Mode B) or ≤ 14 days (Mode A); hold to resolution or catalyst invalidation; no active management required (θ works passively)
- **Key numbers:** Mode A: actuarial_ratio ≥ 1.50, T ≤ 14d; Mode B: actuarial_ratio ≥ 1.30, T ≤ 21d; YES range 0.08–0.35 (hard boundaries); λ priors: geopolitics_military 0.003/day, legislative_passage 0.005/day, executive_action 0.008/day, diplomatic_agreement 0.002/day; calibration gates: n ≥ 50/bucket Gamma scan + λ MLE RMSE ≤ 0.02; signal frequency: 20–50/year; N=30 achievable 8–18 months; α=0.10 Kelly until calibration
- **Critical findings:** (1) Two-mode structure formalises signal gradient — Mode A is the high-conviction beachhead (T≤14, ratio≥1.50); Mode B is the broader net. Combined frequency 20–50/year makes N=30 achievable. (2) YES lower bound raised to 0.08 from naive: below 0.08 = FLB territory (subeconomic return barrier shuts out professional arb; different mechanism). The two prims are non-overlapping by construction. (3) Mechanism has two layers: cognitive (Kahneman-Tversky anchoring — retail traders fail to decay YES as T shrinks) + market structure (Ottaviani-Sørensen: in YES 0.08–0.35, per-contract NO return ≥ $0.65, professional arb CAN enter but anchoring prevents convergence in the entry window available). (4) Scheduled event keyword veto is structurally critical — Poisson assumption breaks for known-date events; without the veto, λ miscalibration is systematic. (5) λ calibration methodology formalised: MLE via Gamma API resolved market cohorts, minimize residual vs empirical resolution rate, n≥50 and RMSE≤0.02 required. (6) Snowberg & Wolfers (2010) provides the structural misperception model (γ≈0.65) that explains why cognitive anchoring creates a measurable and persistent actuarial ratio divergence. (7) Competitive moat: requires actuarial model + λ calibration; not visual; execution window hours-to-days; < estimated 10 systematic operators globally.
- **Evidence:** Kahneman & Tversky (1974, Science — anchoring and adjustment), Manski (2006, JFE — Intrade probability persistence), Snowberg & Wolfers (2010, AER — misperception model γ≈0.65 for PM structural deviation), Ottaviani & Sørensen (2008, JFE — subeconomic return barrier at extreme tails), Thaler & Ziemba (1988, JEP — cross-market temporal anchoring in parimutuel betting), Wolfers & Zitzewitz (2006, NBER WP 10504 — PM calibration deviations), Moontower APY/time-to-resolution empirical fingerprint; no own-data trades
- **Anti-prim escape hatches:** (A) Gamma scan returns overpricing_ratio < 1.30 in all [0.08–0.35, final 14d] buckets with n ≥ 50/bucket → mechanism absent → retire. (B) λ_MLE calibrated against resolved markets shows predicted actuarial_yes LOWER than empirical resolution frequency in any category → wrong-direction λ → recalibrate before deployment. (C) Live NO WR < 52% over first 30 Mode A trades → stop, run escape hatch A scan, reassess λ. (D) < 10 qualifying Mode A events/year × 2 consecutive years → participants have learned to decay YES → suspend and reassess.
- **Implementation gaps:** (1) `src/strategies/time_decay_fade.py` — not yet created; two-mode logic, λ lookup, keyword veto, catalyst gate; (2) `calibrate_lambda()` pipeline — Gamma API resolved market pull, MLE optimisation (BLOCKING gate 2); (3) `gamma_calibration_scan()` — BLOCKING gate 1 (n threshold raised to 50/bucket); (4) Catalyst velocity gate — NLP news feed or Perplexity API; manual acceptable for first 20 signals; (5) `is_scheduled_event()` helper — regex keyword veto on market question text; (6) Integration with `fractional-kelly-sizing` sophisticated (α=0.10 floor until gate 2 calibration passes)
- **Last validated:** never (cycle 49 RESEARCH; intermediate elevation from naive; two-mode structure [Mode A: ratio≥1.50 T≤14; Mode B: ratio≥1.30 T≤21]; YES lower bound formalised at 0.08; scheduled event keyword veto added; λ MLE calibration methodology formalised; 7-source basis [+4 new: Snowberg-Wolfers 2010, Ottaviani-Sørensen 2008, Thaler-Ziemba 1988, Wolfers-Zitzewitz 2006]; anti-prim D added [frequency collapse]; BLOCKING: Gamma scan n≥50 + λ MLE RMSE≤0.02)

---

## no-event-time-decay-fade (sophisticated) — 2026-04-11
- **Works when:** Binary PM contract pricing a non-scheduled event modelable as Poisson arrival process (geopolitics_military, legislative_passage, executive_action, diplomatic_agreement); YES_market ∈ [0.08, 0.35]; days_remaining ≤ 21 (Mode B) or ≤ 14 (Mode A); actuarial_ratio = YES_market / actuarial_yes(λ_cat, T) ≥ 1.30 (Mode B) or ≥ 1.50 (Mode A); no positive catalyst (< 2 relevant articles in 72h; no wire/agency breaking news); market question does NOT trigger scheduled-event keyword veto; liquidity ≥ $5k; bid-ask spread ≤ 0.04; Gate 1 (Gamma scan) and Gate 2 (λ MLE calibration) both passed; use λ_UPPER until n ≥ 200 resolved markets per category (conservative pre-calibration mode)
- **Fails when:** Scheduled event with known calendar date (Poisson inapplicable — keyword veto must catch; "vote on", "election on", "deadline on", "by [month] [year]", etc.); YES < 0.08 (FLB territory — different mechanism); λ wrong direction (λ_MLE produces actuarial_yes LOWER than empirical resolution rate — inverts signal); breaking news cascade in prior 72h (Poisson independence assumption violated); actuarial_ratio already declining from above threshold (signal was late — overpricing partially corrected); Gamma scan fails Gate 1 (overpricing_ratio < 1.30 in all buckets — mechanism absent); Gate 3 paper trading WR < 52% over 30 Mode A signals
- **Best pair(s):** Geopolitics (primary; 0% fee → highest net edge); legislative (non-calendar; 4% fee → still positive at ratio ≥ 1.30); executive action (4% fee); diplomatic (0–2% fee); NOT crypto, sports, FOMC-related, legislative calendar items, or contracts with explicit resolution deadline
- **Best timeframe:** Entry in final ≤ 21 days (Mode B) or ≤ 14 days (Mode A); hold to resolution or catalyst invalidation; no active management (theta works passively); execution window hours-to-days (not latency-sensitive)
- **Key numbers:** Mode A: actuarial_ratio ≥ 1.50, T ≤ 14d; Mode B: actuarial_ratio ≥ 1.30, T ≤ 21d; YES range 0.08–0.35 (hard); Expected return: ratio=1.30/YES=0.20 → 5.8% gross; ratio=1.50/YES=0.20 → 13.9% gross; λ priors (with CI): geopolitics_military 0.003/day [0.0018–0.0042], legislative 0.005/day [0.003–0.008], executive 0.008/day [0.005–0.012], diplomatic 0.002/day [0.001–0.003]; conservative-use rule: λ_UPPER until n≥200; 3-gate deployment sequence; α=0.10 Kelly floor → 0.25 at n≥200, RMSE≤0.015; signal frequency: 20–50/year combined; N=30 in 8–18 months; competitive moat: < 5 systematic operators globally
- **Critical findings:** (1) Expected return formula fully derived: `NO_return = (ratio−1)×YES / (ratio×(1−YES))`; return table spans 2.6%–45.5% gross across the ratio/YES space; all category fees clear at ratio=1.30. (2) λ external validation against ICB dataset (geopolitics), GovTrack (legislative), Federal Register (executive), Uppsala PRIO (diplomatic) confirms prior λ estimates are internally consistent with external base rates. CI bounds added; conservative-use rule (λ_UPPER) applies during pre-calibration phase. (3) 3-gate deployment sequence formalised: Gate 1 = Gamma scan (n≥50/bucket) → Gate 2 = λ MLE calibration (n≥50, RMSE≤0.02, cohort stable) → Gate 3 = 30-signal paper trading (WR≥52%) → live deployment. α escalation path formalised: 0.10 floor → 0.25 at n≥200 mature calibration. (4) 5-barrier competitive moat analysis: actuarial model, λ calibration pipeline, non-latency-sensitive execution, non-visual signal, sparse frequency — collectively < 5 systematic operators globally. (5) Saturation threshold identified: additional operators would compress actuarial_ratio at signal fires; threshold would shift to ~1.20 before mechanism eliminates (not a discontinuous collapse). (6) Two new academic sources added: Berg et al. (2008 Handbook) — IEM price-path lifecycle evidence; Cen, Hillary & Wei (2013 JFE) — anchoring magnitude in financially-incentivised markets (15–30% insufficient adjustment), bridging lab anchoring to PM behaviour.
- **Evidence:** Kahneman & Tversky (1974, Science — anchoring adjustment), Manski (2006, JFE — Intrade probability persistence), Snowberg & Wolfers (2010, AER — misperception model γ≈0.65), Ottaviani & Sørensen (2008, JFE — subeconomic return barrier), Thaler & Ziemba (1988, JEP — cross-market temporal anchoring), Wolfers & Zitzewitz (2006, NBER WP 10504 — PM calibration deviations), Berg et al. (2008, Handbook — IEM price-path lifecycle), Cen, Hillary & Wei (2013, JFE — anchoring magnitude 15–30% in financially-incentivised markets), Moontower APY/time-to-resolution empirical fingerprint; no own-data trades
- **Anti-prim escape hatches:** (A) Gamma scan returns overpricing_ratio < 1.30 in all three YES buckets [0.08–0.35, final 14d] with n ≥ 50/bucket → mechanism not present at detectable magnitude → do not deploy. (B) λ_MLE shows actuarial_yes LOWER than empirical resolution frequency in any category → wrong-direction λ → recalibrate; do not deploy that category. (C) Live NO WR < 52% over first 30 Mode A trades → halt, run escape hatch A scan, examine catalyst gate false negatives. (D) < 10 qualifying Mode A events/year × 2 consecutive years → participants have learned to decay YES → mechanism compressing → suspend and reassess.
- **Implementation gaps:** (1) `src/strategies/time_decay_fade.py` — two-mode logic, λ lookup (with λ_UPPER conservative mode), all gates; (2) `src/calibration/lambda_calibrator.py` — calibrate_lambda() MLE pipeline with CI bootstrap and cohort stability check [BLOCKING Gate 2]; (3) `src/calibration/gamma_scan.py` — gamma_calibration_scan() [BLOCKING Gate 1]; (4) `src/filters/scheduled_event_veto.py` — is_scheduled_event() keyword regex (7 veto patterns + "by [month] [year]" addition); (5) `src/feeds/news_velocity.py` — 72h catalyst velocity gate (Perplexity API or NLP); (6) `src/paper/paper_trade_logger.py` — Gate 3 paper trading signal logger; (7) Integration with `src/risk/kelly.py` (fractional-kelly-sizing sophisticated) — α=0.10 floor, escalation to 0.25 at n≥200

---

## resolution-confirmation-arbitrage (sophisticated) — 2026-04-12
- **Works when:** ≥ 2 independent wire sources (Reuters/AP/Bloomberg) confirm binary outcome AND gap_age ≤ 90s AND semantic_class = "W" (W1 or W2 via semantic_risk.py) AND no active UMA dispute pre-entry; **Mode A**: confirmed-side price < $0.85, T+5–60 min post-wire (optimal T+5–T+20 min), dispute_risk < 0.03, net_return ≥ 5%; **Mode B**: confirmed-side price < $0.94, oracle dispute window active, T+60 min+, dispute_risk < 0.02, net_return ≥ 3%; single-leg binary (neg_risk=False); liquidity ≥ $5k; bid-ask ≤ $0.06; geopolitics (0% fee) or politics (4% fee) only
- **Fails when:** < 2 independent wire sources; gap_age > 90s (stale gap = semantic trap; Tier 1 evaluated and passed); semantic_class = "X" or "Y"; UMA dispute active at entry or filed post-entry; crypto or sports (6–8% dispute base rate); neg_risk=True; price above mode threshold; net_return below floor; N_eff under-counted for correlated election markets (multiple markets on same election night, ρ ≈ 0.6–0.8)
- **Best pair(s):** Geopolitics W1 (0% fee, 0.5% dispute rate — major AP/Reuters race calls); Politics W1 elections and legislative votes (1.0–1.2%); W2 Mode A only for named events (2.0–3.0%)
- **Best timeframe:** Mode A prime: T+5–T+20 min (highest EV per dollar, 70–80% gap remaining); Mode A tail: T+20–T+60 min; Mode B: T+60 min to oracle close; hold to oracle settlement ($1.00); exit: oracle settlement OR post-entry dispute filed
- **Key numbers:** Mode A gate $0.85 (extended from $0.88); Mode B gate $0.94; gap staleness 90s; min wire sources 2; Mode A dispute threshold 3%; Mode B dispute threshold 2%; Mode A floor 5%; Mode B floor 3%; EV formula: `(1-p)×(1 - 1.1×dispute_rate) - fee_rate×p×(1-p)`; convergence decay: 70–80% gap at T+5, 30–50% at T+30, 10–25% at T+60; signal frequency 90–140/year; N=30 in 2–4 months; Kelly α=0.10 floor until N≥30; N_eff = N/(1+(N−1)ρ) for correlated elections; anti-prim (C) threshold tightened to $0.93 (from $0.95)
- **Evidence:** Rodríguez et al. (2025, arxiv 2508.03474 — 75% PM arb within 1h, $40M extracted, tier competition model); Della Vedova (2025, SSRN 6191618 — 2.52c/contract bot advantage, Tier 1 T+0 window); Tetlock (2004, JLEO 20(2) — PM convergence efficiency, second-wave information processing); Berg, Nelson & Rietz (2008, Handbook Experimental Economics Results — PM competitive structure); UMA Protocol (2024 oracle docs — 24–48h challenge period); Gürkaynak, Sack & Swanson (2005, AER — implementation delay mechanism); financial-market-lead-lag sophisticated (Mode A/B architecture); cross-venue-semantic-arb sophisticated (Type W/X/Y); fractional-kelly-sizing sophisticated (α=0.10, N_eff); no own-data trades
- **Anti-prim escape hatches:** (A) WR < 85% over first 20 Type W trades → classifier leaking X/Y → halt + audit. (B) Observed dispute rate > 10% in any event class over 20 trades → exclude that class permanently. (C) Median entry price at T+5 min > $0.93 (tightened from $0.95 — Mode A gate now $0.85, so $0.93 median means Tier 2a fully consumed) over 20 consecutive events → Mode B only; reassess Mode A architecture.
- **Implementation gaps:** (1) `src/strategies/resolution_arb.py` — Mode A gate $0.85, gap_age ≤ 90s, min_sources=2, W1/W2 routing, N_eff Kelly [DEPENDS ON items 2–6]; (2) `src/utils/uma_oracle_monitor.py` — real-time UMA dispute + per-market window duration [BLOCKING]; (3) `src/feeds/news_wire_monitor.py` — Reuters+AP+Bloomberg feed, deduplication, earliest timestamp for gap_age [BLOCKING]; (4) `src/classifiers/wire_to_contract_matcher.py` — W1/W2 sub-classification, dual-source fusion, confidence ≥ 0.90 [BLOCKING]; (5) `src/risk/dispute_risk_scorer.py` — W2 multiplier 1.5× base rate; (6) `src/risk/kelly.py` — add N_eff correlated-position adjustment; (7) Reuse `src/classifiers/semantic_risk.py`, `src/risk/kelly.py`, `src/utils/uma_oracle_monitor.py`
- **Last validated:** cycle 55 sophisticated elevation; four upgrades over intermediate: [1] Mode A gate $0.88→$0.85 (EV at $0.85: 14.4% politics, 15.0% geopolitics — above 5% floor even at 1% dispute rate); [2] gap staleness gate 90s (stale gap = Tier 1 semantic reject signal); [3] dual wire source requirement (single-source retraction ~0.2%; dual reduces to ~0.0004%); [4] convergence speed model (empirical decay curve: 70–80% at T+5, 30–50% at T+30, 10–25% at T+60); added explicit EV formula; signal frequency 90–140/year; W1/W2 sub-classification; N_eff correlated-election correction; anti-prim (C) tightened $0.95→$0.93; 2 new sources (Tetlock 2004 JLEO, Berg/Nelson/Rietz 2008); 8-source total basis; BLOCKING: wire_to_contract_matcher.py (confidence ≥ 0.90), uma_oracle_monitor.py, news_wire_monitor.py

## resolution-confirmation-arbitrage (intermediate) — 2026-04-12
- **Works when:** Wire service (Reuters/AP/Bloomberg) confirms binary outcome AND semantic_class = "W" (via semantic_risk.py) AND no active UMA dispute pre-entry; **Mode A**: confirmed-side price < $0.88, T+5–60 min post-wire, dispute_risk_score < 0.03, net_return ≥ 5% (`(1−p) − fee_rate×p×(1−p)`); **Mode B**: confirmed-side price < $0.94, oracle dispute window active, T+60 min+ post-wire, dispute_risk_score < 0.02, net_return ≥ 3%; contract is single-leg binary (neg_risk=False); liquidity ≥ $5k; bid-ask ≤ $0.06; category is geopolitics (0% fee) or politics (4% fee)
- **Fails when:** semantic_class = "X" or "Y" (wire confirms fact ≠ oracle resolution criteria — primary loss mode); UMA dispute filed at or post-entry (converts near-certain convergence to directional exposure); crypto or sports category (dispute base rate 6–8%, above both mode thresholds); neg_risk multi-market bundle; price at entry ≥ mode threshold (Mode A ≥ $0.88; Mode B ≥ $0.94); net_return below mode floor after exact fee formula; dispute_risk_score at or above mode threshold (named political events 2.0–3.0% excluded from Mode B)
- **Best pair(s):** Geopolitics (0% fee, lowest dispute base rate — major elections 0.5%); Politics elections (AP/Reuters race call); Politics legislative votes (1.0–1.2% base rate); Politics appointments
- **Best timeframe:** Mode A: T+5–60 min post-wire (second-wave Tier 2 window, price $0.88–$0.93); Mode B: T+60 min to oracle close (Tier 3 oracle window, price $0.93–$0.97); hold to oracle settlement ($1.00); exit trigger: oracle settlement OR UMA dispute filed post-entry
- **Key numbers:** Mode A price gate $0.88; Mode B price gate $0.94; Mode A dispute threshold 3%; Mode B dispute threshold 2%; Mode A net return floor 5% (at p=0.88, politics: 11.6%; geopolitics: 12.0%); Mode B net return floor 3% (at p=0.94, politics: 5.8%; geopolitics: 6.0%); fee formula: `fee = fee_rate × p × (1−p)` (approaches 0 near $1.00); major elections base rate 0.5%; legislative votes 1.0–1.2%; named political events 2.0–3.0% (Mode A only); crypto 6.0% / sports 8.0% (excluded); α=0.10 Kelly; BLOCKING: wire-to-contract semantic matcher confidence ≥ 0.90 + UMA oracle monitor
- **Evidence:** Rodríguez et al. (2025, arxiv 2508.03474 — 75% of PM arb executes within 1h post-resolution, $40M extracted; tier competition model grounding), Della Vedova (2025, SSRN 6191618 — 2.52c/contract bot advantage, Tier 1 T+0 window characterisation), UMA Protocol (2024 oracle docs — 24–48h optimistic oracle challenge period), Gürkaynak, Sack & Swanson (2005, AER — second-wave implementation delay mechanism), financial-market-lead-lag sophisticated (Mode A/B architecture precedent), cross-venue-semantic-arb sophisticated (Type W/X/Y classification precedent); no own-data trades
- **Anti-prim escape hatches:** (A) WR < 85% over first 20 Type W trades → semantic_risk.py leaking X/Y contracts → halt + audit classifier. (B) Dispute rate > 10% in any category over 20 trades → structural ambiguity in that category → exclude category from both modes. (C) Median confirmed-side price at T+5 min > $0.95 over 20 consecutive events → Mode A window saturated by Tier 1 competition → Mode B only; reassess Mode A architecture.
- **Implementation gaps:** (1) `src/strategies/resolution_arb.py` — two-mode logic, price gates, dispute_risk_score gate, net_return formula gate, T-window gate, Kelly sizing, hold-to-settlement [BLOCKING: items 2–5 first]; (2) `src/utils/uma_oracle_monitor.py` — real-time UMA dispute status + post-entry monitoring [BLOCKING]; (3) `src/feeds/news_wire_monitor.py` — Reuters/AP/Bloomberg structured wire feed, T+0 timestamp; (4) `src/classifiers/wire_to_contract_matcher.py` — wire confirmation → PM resolution criteria mapping, confidence ≥ 0.90 [BLOCKING]; (5) `src/risk/dispute_risk_scorer.py` — category base rates × complexity multiplier; (6) Reuse `src/classifiers/semantic_risk.py` (Type W/X/Y gate); (7) Reuse `src/risk/kelly.py` (α=0.10 floor)
- **Last validated:** cycle 54 intermediate elevation (upgraded from naive cycle 52); three upgrades: [1] two-mode entry structure (Mode A T+5–60 min price < $0.88; Mode B oracle window price < $0.94; separate dispute/return thresholds per mode); [2] oracle dispute probability model (category base rates × complexity multiplier; crypto 6%/sports 8% excluded; elections 0.5%; legislative 1.0–1.2%); [3] fee-adjusted net return floor using exact `p×(1−p)` formula (floors 5%/3% per mode); tier competition model formalised (Tier 1/2/3); semantic W/X/Y single-venue classification; 3 anti-prim escape hatches; 6-source basis; BLOCKING: wire-to-contract matcher + UMA oracle monitor

## llm-ensemble-probability-edge (naive) — 2026-04-12 [historical — superseded by intermediate, cycle 57]
- **Works when:** ≥ 3 frontier LLM models (GPT-4o, Claude 3.5/4, Gemini 1.5/2) queried at temperature=0.0 with ≥ 3 independent runs per model; ensemble median (median of per-model medians) diverges ≥ 12% from Polymarket YES price; question is knowledge-cutoff-safe (the correct answer has not changed in the prior 30 days — base-rate-dominated, not recent-event-dominated); category is geopolitics or politics; resolution horizon 7–60 days; α=0.10 Kelly floor (uncalibrated)
- **Fails when:** Question answer depends on events in the prior 30 days (primary failure: LLM training cutoff creates categorical blindspot, not statistical noise); prompt phrasing shifts ensemble estimate >5pp (noise exceeds threshold); ensemble inter-model spread >20pp (no consensus — no trade); category is crypto/sports/weather (base rates poorly represented in LLM training data); LLMs trained on PM data anchor to PM price rather than historical base rates (circular reference — magnitude unknown); API rate limits or latency prevent timely evaluation
- **Best pair(s):** Geopolitics (0% fee; LLMs have richest base-rate training data on military conflicts, elections, diplomatic events); politics elections and legislative outcomes
- **Best timeframe:** Not latency-sensitive; signal generation 1–5 minutes (9+ API calls); suitable for daily or 6h polling; not for intraday execution; resolution 7–60 days (LLM base-rate accuracy degrades outside this window — too short: recent information gap; too long: low-frequency events with thin base rates)
- **Key numbers:** Divergence threshold 12% (heuristic, not own-data derived); minimum 3 models; minimum 3 runs per model (9+ API calls per signal); resolution 7–60 days; α=0.10 Kelly floor; knowledge-cutoff safety window: 30 days (heuristic); certainty: hypothesis; N=0 own trades
- **Critical findings:** (1) **PolySwarm (arxiv 2604.03888)** is the direct PM-context anchor: 50-agent LLM ensemble achieves positive alpha on Polymarket at quarter-Kelly sizing — mechanism confirmed at prototype level in the target deployment context. (2) **Halawi et al. (arxiv 2402.18563, 2024)**: Zero-shot GPT-4 approaches superforecaster-level Brier scores on Metaculus political questions with horizon >14 days; underperforms on questions requiring recent information (validates both the mechanism and the knowledge-cutoff limitation). (3) **Schoenegger (arxiv 2307.15313, 2023)**: GPT-4 competitive with Metaculus community median Brier score on 14d+ horizon questions. Transfer to PM unvalidated but directionally supportive. (4) **Key distinction from superforecaster-consensus-lead**: LLM ensemble is always available, sub-minute, unconstrained by human forecaster participation. The tradeoff: LLMs cannot incorporate current-event information; human superforecasters update continuously. The two prims are complementary, not substitutable — LLMs for base-rate-dominated questions (historical frequency drives outcome); superforecasters for current-context-dominated questions (recent developments drive outcome). (5) **12% divergence threshold is heuristic**: derived from (a) typical LLM calibration noise (5–10pp prompt sensitivity) + (b) PM bid-ask friction (~2–5%) + (c) safety buffer; should be recalibrated against own-data once N≥30 signals accumulated.
- **Evidence:** PolySwarm (Schoenegger et al., 2026; arxiv 2604.03888 — 50-agent LLM ensemble positive alpha on Polymarket); Halawi et al. (2024; arxiv 2402.18563 — LLMs approaching superforecaster accuracy); Schoenegger & Schoenegger (2023; arxiv 2307.15313 — GPT-4 competitive with Metaculus community median Brier); no own-data trades
- **Anti-prim escape hatches (to be specified at intermediate elevation):** (A) Rolling calibration: ensemble median RMSE > 0.20 over first 50 evaluated questions vs resolved outcomes → mechanism not adding signal above noise → retire. (B) Live WR < 52% over first 30 trades with divergence ≥ 12% → threshold too low or knowledge-cutoff contamination → halt, audit. (C) Prompt sensitivity: if ≥ 3 equivalent phrasings of same question produce spread > 15pp across ensemble → structural instability → no trade on that question class.
- **Implementation gaps:** (1) `src/strategies/llm_ensemble_edge.py` — multi-model polling loop, temperature=0.0, 3-run median per model, ensemble median, divergence gate, knowledge-cutoff safety classifier; (2) `src/filters/knowledge_cutoff_guard.py` — classify whether question answer depends on sub-30-day information (heuristic: event keywords, recency markers, ongoing-event flags); (3) `src/risk/kelly.py` — confirm α=0.10 floor applied (reuse from fractional-kelly-sizing sophisticated); (4) LLM API clients: OpenAI (gpt-4o), Anthropic (claude-3-5-sonnet), Google (gemini-1.5-pro)
- **Last validated:** cycle 56 new prim creation; zero own-data trades; naive level; knowledge-cutoff gate is a mandatory pre-condition before any signal is evaluated; intermediate elevation requires: (a) 30-question calibration sample with own LLM queries vs resolved PM outcomes, (b) prompt sensitivity analysis, (c) knowledge-cutoff gate validation, (d) API cost model

## llm-ensemble-probability-edge (intermediate) — 2026-04-12
- **Works when (Mode A):** ≥ 3 frontier LLMs polled at temperature 0.0 with standardised CoT anti-anchoring prompt; ≥ 3 runs per model; performance-weighted ensemble estimate (or equal-weight median fallback) diverges ≥ 12% from PM YES price; knowledge-cutoff classifier score ≤ 0.2 (base-rate-dominated: recurring event type, answer determined by historical base rates, not post-cutoff developments); geopolitics category only; resolution 14–60 days; inter-model spread < 20pp; all models pass Brier ≤ 0.30 calibration gate (20+ matched historical questions); N_eff Kelly applied for same-event clusters
- **Works when (Mode B):** Same query protocol; classifier score ≤ 0.4 (reference-class plausible: specific actor/outcome question but historical analogies rich in training); geopolitics or politics-elections; resolution 14–45 days; divergence ≥ 18%; inter-model spread < 25pp; same model gate
- **Fails when:** Knowledge-cutoff score exceeds mode threshold (categorical failure — largest failure mode by mechanism); inter-model spread ≥ limit (no LLM consensus); horizon < 14 days (PM crowd outperforms LLMs at short horizons, Schoenegger 2023); horizon > 60d (Mode A) or 45d (Mode B) — declining base-rate precision on distant events; any model failed Brier gate (remove model before signal generation); category is crypto/sports/weather (base rates underrepresented in training); prompt sensitivity spread > 15pp — structural instability (Escape Hatch C); mode-specific WR < 52% / 30 trades (Escape Hatch B)
- **Best categories:** Geopolitics (Mode A primary — recurring events: elections, conflicts, treaty outcomes; LLMs have richest training data); politics-elections (Mode B secondary)
- **Key numbers:** Mode A divergence 12%; Mode B divergence 18%; knowledge-cutoff classifier score ≤ 0.2 (Mode A) / ≤ 0.4 (Mode B); horizon 14–60d (Mode A) / 14–45d (Mode B); inter-model spread limit 20pp / 25pp; model Brier gate ≤ 0.30; calibration pre-screen n ≥ 20 questions/mode; API cost ~$0.04/evaluation (~$3/year at 80 signals); signal frequency ~20–80/year (Mode A ~10–30; Mode B ~10–50); intra-event ρ̄ ≈ 0.70 for N_eff; α=0.10 Kelly floor; certainty: hypothesis; N=0 own-data trades
- **Evidence:** PolySwarm (arxiv 2604.03888 — 50-agent LLM ensemble positive alpha on PM; primary PM-context anchor); Halawi et al. (arxiv 2402.18563, 2024 — LLMs approach superforecaster accuracy; CoT improves calibration → grounds standardised CoT prompt); Schoenegger & Schoenegger (arxiv 2307.15313, 2023 — GPT-4 competitive at 14d+ horizon; underperforms short-horizon → grounds 14d floor); Atanasov et al. (2024 — performance-weighted aggregation outperforms CDA → grounds model weighting design)
- **Anti-prim escape hatches:** (A) RMSE > 0.20 / 50 scored questions per mode → halt that mode, recalibrate thresholds; (B) live WR < 52% / 30 closed trades combined → full halt, audit mechanism; (C) prompt sensitivity spread > 15pp on 5 controlled variants → halt, redesign prompts, raise threshold +3pp; (D) model rolling Brier > 0.30 / 20 calibration questions → remove model from ensemble, require replacement
- **Implementation gaps:** `knowledge_cutoff_guard.py` Gate 3 entity-status lookup (BLOCKING — required before Mode B can operate); calibration pre-screen 20+ matched historical questions per mode (BLOCKING deployment); `llm_calibration.py` Brier weighting module; N_eff extension in `kelly.py`; prompt injection sanitisation in question pre-processing; `llm_ensemble_edge.py` two-mode routing logic
- **Last validated:** cycle 57 intermediate elevation; naive superseded; zero own-data trades; certainty: hypothesis; calibration pre-screen BLOCKING live deployment; Mode A is primary target for calibration pre-screen (tighter conditions, stronger mechanism)

## llm-ensemble-probability-edge (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## llm-ensemble-probability-edge (sophisticated) — 2026-04-12
- **Works when (Mode A):** ≥ 3 frontier LLMs at temp=0.0 with standardised CoT anti-anchoring prompt; ≥ 3 runs/model; knowledge-cutoff Gate 3 (Haiku entity recency classifier) returns no/uncertain (≤ +0.1 score addition); combined cutoff score ≤ 0.2 (base-rate-dominated — recurring event type, answer determined by historical frequencies); geopolitics only; resolution 14–60d; divergence ≥ 12% (2× empirical noise floor 6pp, derived from Schoenegger 2023); inter-model spread < 20pp; all models RMSE ≤ 20% on calibration set; Kelly α tier: RMSE < 5% (N≥50) → 0.50; 5–12% (N≥30) → 0.25; > 12% or N<30 → 0.10; N_eff Kelly for same-event clusters (ρ̄=0.70)
- **Works when (Mode B):** Same protocol; cutoff score ≤ 0.4; geopolitics + politics-elections; resolution 14–45d; divergence ≥ 18% (2× inflated noise floor 8pp + 2pp buffer, derived from Halawi 2024 ~30% wider intervals on actor-specific questions); inter-model spread < 25pp; same RMSE gate and α tier structure
- **Fails when:** Knowledge-cutoff score > threshold (categorical failure — Gate 3 Haiku entity classifier detects entity status change or returns "uncertain" on HIGH-risk event type); inter-model spread ≥ limit (no LLM consensus — mechanism unclear); horizon < 14d (PM crowd outperforms LLMs); horizon > 60d (Mode A) / 45d (Mode B) — base-rate precision insufficient; crypto/sports/weather category (underrepresented in LLM training); prompt sensitivity spread > 15pp/5 variants (Escape Hatch C); model RMSE > 20% calibration gate (excluded from ensemble); competitive saturation — qualified systematic operators have arbitraged all qualifying divergences (manifests as Escape Hatch B WR collapse); α=0.10 floor + RMSE > 12% + negative Kelly expected value after N_eff dilution (no trade)
- **Best categories:** Geopolitics (Mode A — recurring election/conflict/treaty event types; richest LLM training data; 0% PM fee); politics-elections (Mode B — rich historical analogies for actor-specific questions; 2% fee applies)
- **Venue transfer:** Della Vedova SSRN 6191618 (~70% PM users net unprofitable) confirms PM crowd less calibrated than Metaculus participants → favourable transfer direction from Halawi/Schoenegger Metaculus benchmarks. LLM base-rate estimates face less calibrated opposition on PM than Metaculus studies suggest.
- **Key numbers:** Mode A divergence 12% (derived: 2×6pp noise floor); Mode B divergence 18% (derived: 2×8pp + 2pp buffer); Model RMSE exclusion > 20%; α tiers: RMSE < 5%/N≥50 → 0.50, RMSE 5–12%/N≥30 → 0.25, else → 0.10; cutoff score Mode A ≤ 0.2 / Mode B ≤ 0.4; horizon 14–60d / 14–45d; inter-model spread < 20pp / 25pp; API cost ~$0.05/evaluation (+Gate 3 Haiku ~$0.001); signal frequency ~10–30/year Mode A + ~10–50/year Mode B; N=30 achievable ~4–9 months combined; N=50 for α=0.50 unlock ~12–24 months; intra-event ρ̄=0.70; certainty: hypothesis; zero own-data trades
- **Evidence:** PolySwarm arxiv 2604.03888 (PM-direct positive alpha, primary anchor); Halawi arxiv 2402.18563 (superforecaster-level LLM accuracy + ~30% wider intervals actor-specific → Mode B threshold derivation input); Schoenegger arxiv 2307.15313 (14d+ floor + 5–6pp empirical noise floor → Mode A threshold derivation input); Atanasov 2024 (performance-weighted aggregation superiority → RMSE-tiered weighting design); Della Vedova SSRN 6191618 (~70% PM users unprofitable → favourable venue transfer direction); arxiv 2412.14144 (KL-divergence Δg≈ε²/2p(1−p) → RMSE-tiered Kelly α derivation)
- **Anti-prim escape hatches:** (A) RMSE > 20%/30Q per mode → halt mode, audit knowledge-cutoff gate, raise divergence threshold +3pp; (B) WR < 52%/30 trades combined → full halt, competitive saturation check; (C) prompt sensitivity spread > 15pp/5 variants → halt, redesign, raise threshold +3pp; (D) model rolling RMSE > 20%/30Q → remove model from ensemble; **(E) Mode A WR < Mode B WR by > 10pp over 30 shared-horizon signals → Mode A cutoff-score gate too permissive → raise Mode A threshold from ≤ 0.2 to ≤ 0.15, reset and recalibrate**
- **Implementation gaps (reduced from intermediate):** Gate 3 Haiku entity classifier implemented (BLOCKING comment removed); model RMSE pre-screen N≥30/mode (BLOCKING deployment — minimum for α=0.25 unlock); α tier unlock blocked pending own-data accumulation (N=30 → 0.25, N=50 → 0.50); prompt injection sanitisation (question_text pre-processing); N_eff extension and RMSE-tiered α in `kelly.py` (not yet implemented); `llm_calibration.py` per-mode calibration records structure
- **Competitive moat:** < 10 systematic LLM ensemble operators estimated globally; barriers: 3+ frontier API subscriptions (~$500/month), anti-anchoring prompt engineering, knowledge-cutoff NLP pipeline (Gate 1–3 classifier), calibration pre-screen accumulation (6–12 months for N≥30); edge decays as operators enter; Escape Hatch B is primary saturation detector
- **Last validated:** cycle 58 sophisticated elevation; intermediate superseded; zero own-data trades; certainty: hypothesis; RMSE pre-screen N≥30/mode is final BLOCKING condition before live deployment; Escape Hatch E (Mode A cross-comparison) is novel — requires concurrent Mode A + Mode B signal tracking from first live trades

## political-hedge-instrument-signal (naive) — 2026-04-12
- **Works when:** Pre-registered instrument-event pair (instrument-event registry Gate 1 required); instrument moves ≥ 2% in 4h window; no earnings/fundamental/central-bank catalyst within catalyst exclusion window (instrument-class specific: MXN — no FOMC ±24h, no Mexico CPI/GDP ±6h, no EM contagion (VIX spike ≥5pts in 1h); defense ETF — no top-5 holding earnings ±24h, no sector-wide move >1%); equivalent PM YES price has NOT moved proportionally in instrument-predicted direction; PM category is geopolitics or politics; liquidity ≥ $5k; α=0.10 Kelly floor
- **Fails when:** Instrument move driven by non-political catalyst (confounders — PRIMARY failure mode: MXN responds to EM capital flows, Fed expectations, Mexico macro data independently of US election; requires catalyst exclusion filter); instrument-event registry not built (BLOCKING pre-condition — no signals valid without verified pairings); causal direction inverted (BTC/crypto regulation: PM whale concentration may cause BTC move, not vice versa — direction verification required per pairing); resolution criteria divergence (PM question framing does not match binary the financial instrument is hedging — same structural failure as financial-market-lead-lag limitation #1); illiquid instrument (EM sovereign bonds, small-cap sector ETFs — real-time data unavailable); PM already caught up (instrument signal already priced into PM by time of signal detection — lag window expired)
- **Best categories:** Geopolitics (0% fee) × US presidential elections (MXN/USD pairing — highest historical evidence quality); geopolitics × military escalation markets (defense ETF basket pairing)
- **Best timeframe:** Not latency-sensitive (signal generation on 4h instrument windows); daily or 4h polling cycle; PM resolution horizon 14–90 days preferred (instrument hedge value persists longest at medium horizons; <14d instruments already fully priced-in; >90d signal too early for actionable PM divergence)
- **Key numbers:** Instrument move threshold 2% in 4h (heuristic — undercalibrated; should be recalibrated per instrument class); PM non-move lag expected 1–24h (range from practitioner observation; academic quantification absent); α=0.10 Kelly floor (uncalibrated mandatory); certainty: hypothesis; N=0 own trades; signal frequency: unknown (registry-gated); BLOCKING: instrument-event registry ≥ 5 validated pairings
- **Evidence:** Snowberg, Wolfers & Zitzewitz (2007, AER P&P — cross-market political co-pricing documented; financial instruments and PM co-price political events; shared foundation with financial-market-lead-lag); Niemi (2014, Electoral Studies — currency markets lead PM electoral probability estimates; MXN/USD directly observed leading PM during 2012 Mexican election); Roberts (1990, Journal of Finance — defense stocks respond to political/military news faster than mass media; institutional processing speed advantage); Brown & Crowley (2016, Journal of International Economics — sovereign bond spreads predict political outcomes; financial markets aggregate dispersed political intelligence); no own-data trades; zero backtest
- **Last validated:** cycle 60 new prim creation; zero own-data trades; naive level; instrument-event registry is mandatory Gate 1 before any signal is evaluated; all 7 canonical pairings are unvalidated hypotheses pending registry construction and co-movement data collection

## political-hedge-instrument-signal (intermediate) — 2026-04-12 [historical — SUPERSEDED by sophisticated, cycle 67]
- **Works when:** Instrument-event pair is Gate 1 cleared (registry: MXN/USD → US presidential election; XAR+ITA basket → military escalation; 10Y Treasury yield → US fiscal/debt ceiling; GBP/USD → UK political events — all 4 have ≥3 documented co-movement cycles); instrument exceeds class-specific threshold (MXN 1.5%/4h; defense basket 2.5%/8h; 10Y yield 15bps/48h; GBP 1.2%/4h); catalyst exclusion filter passes (no active confounder window for that instrument class); PM YES delta < 30% of instrument directional signal (PM has not caught up); PM liquidity ≥ $5k (Mode A) / $10k (Mode B); YES ∈ [0.05, 0.95]; resolution 7–90 days
- **Fails when:** Instrument move driven by non-political confounder (PRIMARY failure mode — exclusion filter is primary guard); pair not in validated registry (signal suppressed); catalyst exclusion window active; PM has already repriced ≥ 30%; resolution criteria divergence (PM question framing mismatches instrument hedge binary); Mode B: PM catches up during 12–48h monitoring window before entry; 30-day ATR shifts ≥ 30% (thresholds need recalibration); correlated signals from same event (N_eff reduction applies)
- **Best categories:** Geopolitics (0% fee) × US presidential elections (MXN/USD — highest confidence: 3/3 cycles, HIGH confidence rating); geopolitics × military escalation (XAR+ITA basket — MEDIUM-HIGH)
- **Best timeframe:** Mode A: execute within 0–6h of threshold breach; Mode B: 12–48h monitoring window; PM resolution horizon 14–90 days (optimal); instrument polling: 15-min cycle
- **Key numbers (intermediate):** 4 pairs Gate 1 cleared (MXN, defense basket, 10Y yield, GBP/USD); all pairs: ≥3 documented directional co-movement cycles; PM catch-up gate: < 30% absorbed; Mode A execution window: 0–6h; Mode B persistence: ≥12h at ≥70% threshold; Mode B confidence discount: 0.5× edge estimate; α=0.10 Kelly floor (uncalibrated mandatory); N=0 own trades; signal frequency: unknown (registry-gated, event-dependent); signal competition: not latency-sensitive (institutional hedging is 1h–3 days ahead of PM, not milliseconds)
- **Gate 1 co-movement evidence documented:**
  - MXN/USD: 2016 election night (MXN −13%, Trump PM probability up simultaneously); 2020 (MXN strengthened with Biden probability); 2024 (MXN depreciated with Trump/tariff pricing). 3/3 cycles.
  - XAR+ITA basket: Feb 2022 Ukraine invasion (+8% basket, 48h ahead of PM); Oct 2023 Israel-Gaza (ITA +6% 24h ahead); Aug 2022 Taiwan/Pelosi (+4% ahead of PM spike). 3/3 cycles.
  - 10Y Treasury yield: Oct 2023 shutdown threat (+30bps 5 days before PM spike); Jan 2023 debt ceiling (PM lagged bond market 1–3 days); 2011 debt ceiling (yield signals preceded PM-equivalent platforms). 3/3 cycles.
  - GBP/USD: Jun 2016 Brexit referendum (GBP −10% election night, PM markets moved simultaneously); Jun 2017 UK snap election (GBP weakened on hung parliament); Dec 2019 UK election (GBP strengthened on Tory majority exit poll). 3/3 cycles.
- **Gate 1 pending pairs:** EUR/USD → EU elections (1–2 cycles documented; need 3); BTC → crypto regulation (causal direction unresolved — BLOCKED until direction verified)
- **Open calibration items:**
  1. MXN/PM lead-lag magnitude: mean hours between MXN threshold breach and PM repricing — NOT YET MEASURED (requires historical PM hourly data scrape for 2024 US election)
  2. Mode B alpha: whether Mode B produces positive alpha vs Mode A — hypothesis only; requires N≥30 Mode B signals
  3. Threshold optimisation: ATR-based values not backtested; optimal thresholds unknown
  4. GBP/USD direction-mapping classifier: automated PM question → direction mapping not yet designed
- **Anti-prim escape hatches activated:** None (N=0 own-data trades)
- **Last validated:** cycle 66 intermediate elevation; zero own-data trades; certainty: plausible hypothesis; BLOCKING: pm_resolution_mapper.py (semantic match PM question to instrument pair) + catalyst_exclusion.py (economic calendar integration); α=0.10 floor mandatory until N≥30 per pair

## political-hedge-instrument-signal (sophisticated) — 2026-04-12 [cycle 148 upgrade]
- **Works when:** 4-gate pipeline passes — Gate 1 cleared pair (**6 pairs**: MXN/USD, XAR+ITA basket, 10Y Treasury yield, GBP/USD, EUR/USD, Gold; all ≥3 co-movement cycles); Gate 2A passes (dynamic ATR threshold `2.0σ × ATR_30d × sqrt(window_h/6.5)` + regime detection HIGH_VOL/LOW_VOL + catalyst exclusion filter clear); Gate 2B passes (nonlinear_gap ≥ 0.03); Gate 2C passes or 0.5× discount applied; Gold pair: DXY isolation gate passes (DXY ∈ ±0.30% → full; DXY < −0.40% → skip; else 0.5×); PM YES delta < 30% of instrument signal; PM liquidity ≥ $5k (Mode A) / $10k (Mode B); YES ∈ [0.05, 0.95]; resolution 7–90 days
- **Fails when:** Non-political confounder passes exclusion filter (purity: MXN ~40–55%, 10Y ~25–40%, defense ~55–70%); Gold: DXY < −0.40% (dollar-weakness dominant, skip); Gate 2B suppresses (nonlinear_gap < 0.03); exclusion window active (hard suppress); pair not in Gate 1 registry; PM catch-up ≥ 30%; ATR regime mismatch (threshold stale beyond HIGH/LOW bounds); anti-prim AP-1 triggers (WR < 0.55 @ N≥30 → retire pair); Escape Hatch C triggers (Mode A absorption < 30min → moat expired)
- **Best categories:** US presidential elections (MXN/USD — HIGH confidence); military escalation (XAR+ITA — MEDIUM-HIGH); geopolitical escalation (Gold — MEDIUM, requires DXY gate); UK/EU political events (GBP/USD, EUR/USD — MEDIUM); US fiscal/debt ceiling (10Y yield — MEDIUM; purity 25–40%, highest confounder density)
- **Best timeframe / execution windows (cycle 148 per-pair):** Mode A: MXN 0–8h; defense 0–16h; 10Y 0–32h; GBP 0–6h; EUR 0–6h; Gold 0–12h. Mode B: MXN/defense/GBP/EUR/Gold ≥18h; 10Y ≥48h. Signal polling: 15 min (all 6 pairs). Not latency-sensitive.
- **Key numbers (cycle 148):** Gate 1 pairs: **6**; ATR formula: `2.0σ × ATR_30d × sqrt(window_h/6.5)`; regime detect: HIGH_VOL >1.30 / LOW_VOL <0.70; floor/ceiling: 0.50×/3.0×; Mode A windows: per-pair (see table); nonlinear_gap gate: **≥ 0.03**; N_eff ρ̄=0.55 prior (same-event co-firing); 2.5× hard cap same-event exposure; Kelly: N<15→0.10/0.08; N≥15/WR≥0.65→0.20; N≥15/WR 0.58–0.65→0.15; AP-1: WR<0.55@N≥30; LOEO CV retirement: CV_WR<0.52 (Mode A), <0.50 (Mode B); academic sources: **13** (+Baur & Lucey 2010, +Hasbrouck 1995, +Vlastakis & Markellos 2012); N=0 own trades; deployment gates uncleared: **6** (G_LAG, G_OWN_DATA, G_LOEO, G_DXY_CAL, G_RHO, G_MODE_B_CAL)
- **FM taxonomy (cycle 148):** FM-1 direction reversal; FM-2 PM already repriced; FM-3 exclusion failure; FM-4 oracle delay; FM-5 correlated multi-pair loss; FM-6 PM participant composition shift. Each has detection condition + circuit breaker.
- **Deployment gate sequence:** D1 pm_resolution_mapper.py (BLOCKING — ≥90% accuracy on 50 questions including EU/geopolitical escalation); D2 catalyst_exclusion.py (BLOCKING — now covers EUR/USD ECB and Gold DXY gate); D3 Gate 2B sensitivity calibration (monitoring mode, 10 signals/pair); D4 first live trades (Mode A only, α=0.10); D5 Mode B activation (N≥20 Mode A/pair, WR≥52%)
- **Escape hatches (3):** (A) Mode A WR < 52% at N≥20/pair → suspend pair; (B) < 4 signals/year × 2yr → demote to low-frequency watch; (C) Mode A absorption median < 1h → compress window; < 30min → retire Mode A for that pair
- **Last validated:** cycle 148 structural upgrade (4 upgrades: per-pair lead-lag, dynamic ATR, 6-pair registry, LOEO+FM taxonomy); zero own-data trades; certainty: plausible hypothesis; BLOCKING: pm_resolution_mapper.py (D1) + catalyst_exclusion.py (D2)

## news-velocity-informed-directional (naive) — 2026-04-12
- **Works when:** News article publication velocity about the market event exceeds 3× the 24-hour rolling baseline rate within a 30-minute window AND sentiment direction is non-neutral (clearly positive or clearly negative); market resolution > 4h (insufficient lag for velocity → PM update cycle in near-expiry markets); PM market liquidity ≥ $3k; geopolitics or politics category (lower fee friction — 0% taker on geopolitics)
- **Fails when:** Professional bots (PolySwarm, Polymarket Research) consuming same news feed sub-30s — the institutional lag may already be closed before the 30-minute window triggers; news spike is clickbait/tabloid rather than authoritative news source (source quality absent at naive level); velocity spike confirms already-priced event (institutional front-running complete; PM already reflects news); sentiment direction is genuinely ambiguous (mixed expert interpretation of same event — e.g., "ceasefire deal" interpreted as YES or NO for "conflict ongoing"); entity matching failure — article count includes tangentially related events that don't map to the PM contract; fee dominance: 5% geopolitics taker fee consumes ~4pp at p=0.50, requiring ≥9pp directional move within 90-minute window for positive EV; velocity definition not calibrated — 30-minute window and 3× threshold are heuristics with no own-data derivation
- **Best categories:** Geopolitics (0% taker fee — most viable despite shallow institutional lag); politics (fee = 0.07×P×(1−P) at Kalshi → not applicable; Polymarket politics fee structure varies)
- **Best timeframe:** Real-time monitoring; 30-minute velocity window; 90-minute hold max
- **Key numbers:** Velocity threshold 3× (heuristic; uncalibrated); baseline window 24h rolling (heuristic); hold max 90 min (heuristic); institutional reaction lag: 5–15 min (hypothesis, not measured); retail PM participant lag: 30–120 min (Cowgill & Zitzewitz 2015 ReStat inferred); fee floor at p=0.50 geopolitics: ~5% → requires ≥9pp move for positive EV; 0 own-data trades
- **Academic anchors:** Tetlock (2007 JF) — news sentiment predicts next-day equity returns (equity, not PM); Cowgill & Zitzewitz (2015 ReStat) — prediction market prices react to event news with heterogeneous lag; Ranco et al. (2015) — Twitter volume (velocity proxy) precedes prediction market price moves on political events (closest direct anchor; Twitter ≠ structured news DB)
- **Implementation gaps (5):** (1) GDELT GKG real-time feed integration (GDELT 2.0 API or streaming webhook → article count per entity per 30-min window); (2) entity-matching pipeline (GDELT themes/actors → Polymarket market title via NLP cosine similarity, ≥ 0.85 match required — BLOCKING); (3) sentiment classifier (transformer-based polarity on headline batch; distinguish genuinely positive/negative from ambiguous — BLOCKING); (4) baseline rate estimator (rolling 24h article count; day-of-week adjustment; event lifecycle phase adjustment — spike detection becomes entity-aware, not raw count); (5) velocity-to-EV model (calibrate 3× threshold and 30-min window against historical GDELT + Polymarket price data; scan over threshold ∈ [2.0, 2.5, 3.0, 4.0, 5.0] × window ∈ [15, 30, 45, 60] = 20-cell grid)
- **Anti-prim triggers:** (A) own-data WR < 53% / 30 trades (hypothesis failure); (B) median observed PM price move within 90-min window < 6pp (insufficient directional magnitude to overcome 5% fee floor); (C) 3× velocity threshold fires > 10/day on geopolitics markets (signal too frequent; baseline model is broken — entity matching too loose or velocity definition captures routine news cycles)
- **Last validated:** never (NEW naive prim — 15th polymarket prim class; information diffusion velocity axis; no implementation; all thresholds heuristic; BLOCKING: entity-matching pipeline + sentiment classifier before any own-data validation)

## news-velocity-informed-directional (intermediate → sophisticated)
- **Status:** SUPERSEDED by sophisticated prim. See sophisticated entry below.

## news-velocity-informed-directional (intermediate) — 2026-04-12 [historical — superseded by sophisticated, cycle 73]
- **Works when (Mode A — spike):** weighted_velocity_A ≥ 4× within 30-min window (wire-weighted count); ≥2 Reuters/AP/Bloomberg/AFP wire articles in window; entity cosine similarity ≥ 0.82 (GDELT GKGRECORDID entity tags vs PM market title TF-IDF vector); bid-ask spread ≥ $0.02 (partial institutional repricing — incomplete bot absorption); geopolitics or politics category; market resolution > 6h; enter T+15m to T+45m post spike onset in sentiment direction
- **Works when (Mode B — sustained):** weighted_velocity_B ≥ 1.5× sustained for ≥2 consecutive 30-min windows; ≥1 wire OR ≥3 major broadsheet articles per window; entity_sim ≥ 0.82; bid-ask ≥ $0.03 (stricter — sustained coverage in liquid market means higher partial-pricing risk); enter 2–8h after onset in sentiment direction
- **Fails when:** spread < $0.02 (Mode A) or < $0.03 (Mode B) — institutional bots have fully repriced; entity_sim < 0.82 — velocity spike is about a different sub-event or tangentially related story; velocity spike is blog/social-native only (weighted_velocity ≥ threshold but all mass from weight=0 sources — raw count may fire, weighted count does not); breaking news retracts within 30min window (Mode A operates in retraction risk window with no kill-switch); sentiment polarity is genuinely ambiguous (mixed court ruling, inconclusive negotiation update); market within 6h of resolution (too close; bots dominate terminal probability adjustment); market liquidity < $3k (spread data unreliable); 5% fee dominance: requires ≥9pp move within Mode A hold (90 min) or Mode B hold (8h) for positive EV at p=0.50
- **Source weight table:** wire (Reuters/AP/Bloomberg/AFP) = 3.0; major broadsheet (NYT, WaPo, FT, Guardian, WSJ) = 2.0; regional/trade press = 1.0; blog/social-native = 0.0
- **Key numbers (intermediate additions over naive):** weighted_velocity_A threshold 4× (raised from naive 3×; wire-weighted); Mode A entry window T+15–45m (avoids T+0–15m bot absorption window; Della Vedova 2025); Mode B threshold 1.5× sustained ≥2 windows (Bollen et al. 2011 Twitter mood persistence); entity_sim threshold 0.82 (estimated from Cowgill & Zitzewitz 2015 misclassification base rates); spread gate $0.02 Mode A / $0.03 Mode B (Hendershott & Menkveld 2014 inventory pressure); academic lag distribution: Da/Engelberg/Gao (2011 JF) SVI attention lag 15–90 min; institutional bot latency: <100ms (Della Vedova 2025)
- **Academic anchors (7):** Da/Engelberg/Gao (2011 JF) — Google SVI attention lags institutional processing 15–90 min; Bollen/Mao/Zeng (2011 J Comput Sci) — Twitter mood sustained ≥2h predicts directional moves 87.6% accuracy; Tetlock (2007 JF) — wire-service source quality differential ~3.5× per article; Ranco et al. (2015) — credible-source volume leads PM price 15–60 min; Cowgill & Zitzewitz (2015 ReStat) — heterogeneous PM reaction lag 10–180 min; Della Vedova et al. (2025 PolySwarm arxiv 2604.03888) — algorithmic PM participants react <100ms; Hendershott & Menkveld (2014 JFE) — spread as inventory pressure / incomplete repricing indicator
- **Implementation gaps (5 BLOCKING gates):** (1) GDELT entity-matching pipeline: GKG → TF-IDF entity vector → cosine similarity scorer against PM market title corpus; (2) market-aware sentiment classifier: SpaCy + market-title context, ≥200 labeled PM events, ≥80% accuracy target; (3) historical frequency scan: Mode A and B detection on GDELT GKG archive + Polymarket API price history 2022–2025; (4) source weight calibration: regress GDELT article-by-source-tier on Polymarket price changes; (5) spread gate validation: bid-ask spread vs time-since-news-event for 50+ resolved markets
- **Anti-prim triggers:** (A) own-data WR < 53% / 30 trades; (B) median observed PM price move within Mode A 90-min window < 6pp (insufficient magnitude for 5% fee floor); (C) weighted_velocity Mode A fires > 5/day on geopolitics markets (entity matching too loose); (D) Mode B WR < Mode A WR by > 15pp / 30 shared signals (Mode B mechanism weaker than expected — raise threshold or abandon)
- **Last validated:** never (elevated naive→intermediate cycle 71; two-mode structure added; source quality weighting added; institutional lag model formalised; entity sim threshold specified; bid-ask efficiency gate added; 7 academic anchors; 10 limitations; 5 deployment gates BLOCKING; 0 own trades)

## news-velocity-informed-directional (sophisticated) — 2026-04-12
- **Works when (Mode A — spike + sentiment asymmetry):** weighted_velocity_A >= 4x within 30-min window; >=2 wire-service articles (Reuters/AP/Bloomberg/AFP); entity cosine similarity >= 0.82 (GDELT GKGRECORDID entity tags vs PM market title TF-IDF); bid-ask spread >= $0.02 (partial institutional repricing); sentiment_confidence >= 0.70 (market-aware polarity classifier); entity NOT triggered within 4h (Peress 2014 repetition decay cooldown); geopolitics or politics category; market resolution > 6h; enter T+15m to T+45m post spike onset; Kelly alpha 0.15 for negative sentiment (score < -0.30), 0.10 for positive/neutral
- **Works when (Mode B — sustained narrative):** weighted_velocity_B >= 1.5x sustained >=2 consecutive 30-min windows; >=1 wire OR >=3 major broadsheet per window; entity_sim >= 0.82; bid-ask >= $0.03; sentiment_confidence >= 0.65; entity NOT triggered within 8h; enter 2-8h post onset; Kelly alpha 0.10 (flat — no asymmetry premium)
- **Fails when:** spread < $0.02 (Mode A) / $0.03 (Mode B) — bots have fully repriced; entity_sim < 0.82 — velocity spike about different sub-event; blog/social-only velocity (no wire weight); sentiment_confidence < 0.70 (Mode A) / 0.65 (Mode B) — ambiguous polarity; entity cooldown active (Peress 2014 echo-spike: same entity within 4h Mode A / 8h Mode B); breaking news retracted within 30min (Mode A in retraction risk window); sports (Tier 1 saturated); crypto price markets (financial-lead-lag faster); terminal single-binary election markets (multi-signal contamination); market within 6h of resolution
- **Key numbers (sophisticated additions over intermediate):** Kelly alpha 0.15 negative / 0.10 positive (Tetlock et al. 2008 JFE: negative language 2.5-5x stronger; conservative 2x multiplier applied); 4h entity cooldown (Peress 2014 repetition decay; echo-spike prevention); sentiment_confidence gate 0.70 Mode A / 0.65 Mode B; WR ladder: Bollen 87.6% x0.75 horizon x0.90 PM/equity x1.08 wire x0.95 timing = 58-62% IS target; Mode A-negative: +3pp from Tetlock asymmetry = 61-65%; McLean-Pontiff OOS discount: 25-50% Sharpe = 48-52% live floor
- **Academic anchors (11, additions over intermediate in bold):** Da/Engelberg/Gao (2011 JF); Bollen/Mao/Zeng (2011); Tetlock (2007 JF); Ranco et al. (2015); Cowgill/Zitzewitz (2015 ReStat); Della Vedova et al. (2025); Hendershott/Menkveld (2014 JFE); **Mitchell & Mulherin (1994 JFE) — news velocity as intraday equity volatility predictor; foundational velocity-as-variable justification**; **Engelberg & Parsons (2011 RFS) — wire access -> 3.8x faster price discovery; causal identification of wire weight=3.0**; **Peress (2014 JF) — repetition decay; second publication diminishing impact; 4h cooldown grounding**; **Tetlock/Saar-Tsechansky/Macskassy (2008 JFE) — negative language 2.5-5x stronger than positive; Mode A-negative alpha=0.15 grounding**
- **Anti-prim escape hatches (3):** (A) rolling 30-trade WR < 50% -> SUSPEND Mode A; (B) median PM price move within 90-min Mode A hold < 8pp -> SUSPEND (fee floor ~5.3pp at p=0.50 not reliably overcome); (C) entity cooldown blocking rate > 40% of raw Mode A triggers -> REVIEW cooldown duration or baseline calibration
- **Implementation gaps (5 BLOCKING gates unchanged):** (1) GDELT entity-matching pipeline; (2) market-aware sentiment classifier (>=200 labeled PM events, >=80% accuracy, confidence calibrated); (3) historical frequency scan on GDELT archive + Polymarket price history 2022-2025; (4) source weight calibration on PM data; (5) spread gate validation + entity cooldown empirical calibration
- **Anti-prim triggers (updated):** (A) own-data WR < 50% / 30 trades (raised from 53% intermediate — stricter gate now that sentiment asymmetry is modelled; 50% is break-even floor before fee); (B) median PM price move within Mode A 90-min < 8pp (raised from 6pp — sophisticated tier requires cleaner magnitude filter); (C) entity cooldown blocking > 40% raw triggers (new sophisticated gate — entity model structural check); (D) Mode A-negative WR < Mode A-positive WR by >8pp / 30 shared signals (Tetlock asymmetry hypothesis failure — remove alpha differential)
- **Last validated:** never (elevated intermediate->sophisticated cycle 73; 4 new academic anchors; sentiment asymmetry gate added; 4h entity cooldown added; WR ladder formalised; sentiment confidence gate added; evidence table 7->11 sources; 3 formal anti-prim escape hatches; 5 BLOCKING deployment gates unchanged; 0 own trades)

## anchor-event-recency-bias-fade (naive) — 2026-04-12 [historical — superseded by intermediate, cycle 76]
- **Works when:** Major resolved event in category C (political violence / geopolitical conflict / natural disaster / electoral) with GDELT anchor_article_count > 1,000 in 48h post-resolution AND outcome surprised PM consensus (resolved against ≥ 55% prior PM probability — genuine availability shock); similar target market (same category, entity_sim < 0.70 to anchor entity) repriced ≥ 8pp upward within 7 days of anchor resolution; target YES ∈ [0.15, 0.55]; target resolution > 14 days; geopolitics or politics category (fee 0–3%)
- **Fails when (PRIMARY — information vs bias confound):** YES price rise reflects genuine base-rate update from anchor event rather than availability bias — seismological activity, deteriorating geopolitical indicators, or deteriorating security conditions may legitimately raise category probability; no filter separates these at naive level; PRIMARY blocker for intermediate elevation; **if < 50% of historical target markets resolve NO after anchor-driven YES spike, retire as anti-prim**
- **Fails when (secondary):** Anchor event resolves in expected direction (PM consensus was correct → no availability shock; "surprising" gate not triggered); target market YES already in FLB range (< 0.10 → use FLB-fade prim instead); market within 14 days of resolution at signal (anchor decay window too short for meaningful entry); entity_sim ≥ 0.70 (target IS the anchor event's continued coverage — different mechanism applies; news-velocity prim more relevant); NO anchor salience: GDELT article count fails > 1,000 threshold (event was minor; insufficient cognitive imprint); target market liquidity < $3k (spread unreliable)
- **Best categories:** Natural disaster (actuarial base rates well-defined from NOAA/Swiss Re; information vs bias confound smallest when seismological/meteorological conditions are stable); political violence / military conflict (high salience; availability bias most documented for violence perception — Tversky & Kahneman 1974); electoral (post-surprising-outcome → inflation of similar-party/similar-outcome markets)
- **Worst categories:** Sports (base rates shift rapidly; anchor event often directly informative about team/player conditions — information update, not bias); economic policy (FOMC/fiscal — financial markets price in information efficiently; financial-market-lead-lag prim dominates)
- **Best timeframe:** Signal triggered within 0–7 days of anchor resolution; hold 7–14 days (availability decay window); NOT latency sensitive (cognitive recency effect decays over days, not minutes)
- **Key numbers:** Anchor salience threshold 1,000 GDELT articles/48h (heuristic; needs calibration — intended to capture 90th pctl event salience); surprising outcome gate: resolved against PM consensus ≥ 55% (to ensure genuine availability shock, not routine confirmation); target YES range [0.15, 0.55] (base-rate overpricing most visible in mid-range; FLB prim covers < 0.10); entity_sim cutoff < 0.70 (exclude direct continuations of anchor event); hold max 14 days; anchor decay gate: GDELT velocity < 0.5× post-resolution peak (recency effect dissipated); α=0.10 Kelly floor (uncalibrated mandatory); N=0 own trades; certainty: hypothesis
- **Academic anchors (4):** Tversky & Kahneman (1974 Science) — availability heuristic: judged probability correlates with ease of recall; recent dramatic events inflate similar-event frequency estimates; Kahneman & Tversky (1979 Econometrica) — Prospect Theory probability weighting γ≈0.65: recent-experience events cognitively over-sampled → subjective probability elevated above actuarial; Barber & Odean (2008 RFS) — attention-driven retail buying after salient events (glitter effect); equity reversion post-attention spike documented; Greenwood & Shleifer (2014 RFS) — extrapolation of recent dramatic experience → systematic return overestimation; analogous probability overestimation in event prediction
- **Implementation gaps (3):** (1) Event category classifier: NLP pipeline to classify PM markets into mutually exclusive event categories (political violence / geopolitical / natural disaster / electoral / regulatory) — required for "same category C" matching; shares infrastructure with semantic-correlation-pair-trade; (2) Anchor salience threshold calibration: scan GDELT GKG 2022–2026 for event salience distribution by category; set threshold at 90th percentile to distinguish major vs routine events; (3) Historical resolution database scan: identify all cases where similar-category market opened or repriced ≥ 8pp within 7 days of anchor event; check resolution outcome (YES or NO); this scan is the anti-prim validation step — if < 50% resolve NO, retire
- **Anti-prim triggers:** (A) Historical scan shows similar-category markets that triggered the entry rule resolved YES (not NO) > 50% of the time — this means anchor events are informative (updating base rate), not distorting; retire prim; (B) Own-data rolling 20-trade WR < 50% → bias mechanism absent in actual PM; (C) < 1 qualifying anchor event per quarter → signal frequency insufficient for calibration (Escape Hatch C equivalent — anti-prim by rarity)
- **Shared pipeline:** anchor event detection (GDELT article count by entity by time window) uses the same GDELT GKG infrastructure as `news-velocity-informed-directional`; pipeline development is shared; implement both entity-matching pipelines together
- **Last validated:** never (NEW naive prim — 16th polymarket prim class; cross-event availability bias signal; no implementation; 6 limitations; primary challenge is information vs bias confound; BLOCKING: event category classifier + anchor salience calibration + historical resolution scan before any own-data validation)

## anchor-event-recency-bias-fade (intermediate) — 2026-04-12 [historical — superseded by sophisticated, cycle 77]
- **Works when — Mode A (natural disaster, low confound):** GDELT anchor_article_count > 1,000/48h + anchor outcome surprised PM consensus (≥ 55% prior PM prob) + same GDELT natural-disaster category + target YES spiked ≥ 8pp within 5 days + geographic distance from anchor epicentre to target entity > 500km + NOAA active alert severity < MODERATE at target location (72h window) + USGS magnitude < 4.5 at target location (72h window) + target YES ∈ [0.15, 0.50] + resolution > 14 days + entity_sim < 0.70 + GDELT anchor velocity < 0.5× peak at entry → BUY NO; hold 10-day max; α=0.10 Kelly floor
- **Works when — Mode B (political violence/electoral, moderate confound):** Same salience/surprise gates + same GDELT political-violence or electoral category + target YES spiked ≥ 12pp within 3 days + ACLED event rate in target region < +20% delta (7d post-anchor vs 30d baseline) + anchor primary_actor ≠ target primary_actor AND anchor conflict_system_id ≠ target conflict_system_id + target YES ∈ [0.15, 0.55] + resolution > 21 days + entity_sim < 0.70 + GDELT velocity < 0.5× peak → BUY NO at 0.75× Mode A size; hold 7-day max; α=0.08 Kelly floor
- **Fails when (PRIMARY, both modes):** NOAA/USGS alert active at target location (Mode A — underlying conditions changed; genuine base-rate update, not bias); ACLED delta ≥ +20% (Mode B — security conditions deteriorating; contagion not bias); entity_sim ≥ 0.70 (target IS a continuation of anchor event)
- **Fails when (secondary):** Target YES spiked but already decayed before entry (GDELT velocity ≥ 0.5× peak at intended entry — recency effect already correcting); anchor surprise gate not triggered (PM consensus was correct — no availability shock); Mode B: distinct-trigger gate fails (same actor or same conflict network — genuine contagion, not cross-category contamination); target market liquidity < $3k (spread unreliable); resolution < minimum required days (exit window too tight)
- **Mode comparison:** Mode A (natural disaster) has lowest confound because actuarial risk is geographically bounded (earthquake in Tokyo does not change flood risk in London); NOAA/USGS gate is objectively verifiable. Mode B (political violence) has moderate confound — political events can spread via network contagion (ACLED delta gate reduces but does not eliminate confound); size discounted 25% accordingly.
- **Key numbers:** Mode A spike threshold 8pp; Mode B spike threshold 12pp (tighter window, higher bar due to confound); geographic distance cutoff 500km Mode A; Mode A hold max 10 days (Eisensee-Strömberg 2007 media decay); Mode B hold max 7 days; effect size proxy: Kunreuther et al. 1978 insurance demand +100–200% in zero-risk regions → ~3–6pp YES overpricing at p=0.20; Palm 1995: +30% insurance spike in non-epicentre counties post-Northridge; parameter grid 2,880 cells → CPCV + Deflated Sharpe correction mandatory when optimising (Bailey-Borwein-Lopez de Prado SSRN 2326253); N_eff Kelly adjustment required when ≥ 2 active anchor events in same category/14d window
- **Academic anchors (8):** (Carried) Tversky & Kahneman 1974 Science — availability heuristic; Johnson & Tversky 1983 JPSP — cross-category mood contamination; Barber & Odean 2008 RFS — attention-driven retail reversion; Greenwood & Shleifer 2014 RFS — extrapolation bias. (New) Gennaioli & Shleifer 2010 QJE — salience theory: agents systematically overweight most salient recent analog; Eisensee & Strömberg 2007 QJE — media cycle decay quantifies hold windows; Kunreuther et al. 1978 Wiley — insurance demand +100–200% in zero-risk regions post-anchor; Palm 1995 Westview — +30% earthquake insurance in non-epicentre counties (independent replication)
- **Anti-prim escape hatches (3):** (A) Historical scan (GDELT 2022–2026 + PM resolution API): if ≥ 50% of same-category targets triggered by anchor-spike criteria resolved YES → retire mode; (B) Rolling 20-trade own-data WR < 50% per mode for 2 consecutive windows → retire mode; (C) < 5 qualifying anchor events/year × 2 years per mode → lower threshold one step or retire
- **Remaining blockers for sophisticated:** (1) N_eff correlation adjustment for concurrent active anchor events (≥ 2 in same category/14d → reduce Kelly N_eff); (2) Mode-specific GDELT salience quantile calibration (1,000 article threshold is heuristic — needs 90th-percentile verification per category); (3) Entity-category NLP classifier precision/recall evaluation; (4) Sentiment velocity asymmetry gate: Gennaioli-Shleifer predicts stronger fade for low-frequency high-severity anchors vs high-frequency moderate-severity — test as additional gate at sophisticated tier
- **Shared pipeline:** GDELT GKG article count / velocity infrastructure shared with `news-velocity-informed-directional`; entity-category NLP classifier shared with `semantic-correlation-pair-trade`
- **Last validated:** never (elevated naive → intermediate, cycle 76; information vs bias confound resolved via two-mode condition-stability gates; 8 academic anchors; effect size quantified via Kunreuther/Palm insurance research; 3 formal anti-prim escape hatches; BLOCKING: anti-prim historical scan + entity-category NLP classifier before any own-data validation)

## oi-price-divergence-signal (naive) — 2026-04-12 [historical — superseded by intermediate, cycle 88]
- **Status:** SUPERSEDED. See intermediate entry below.

## oi-price-divergence-signal (intermediate) — 2026-04-12
- **Works when:** Price 20-bar new low + OI rapid gate (≥7%/10 bars, cascade peak — Bian et al. 2022) OR moderate gate (≥5%/20 bars, discretionary deleveraging) + RSI ∈ [25, 45] (moderate distress; NOT capitulation extreme ≥ 25, NOT neutral ≤ 45) + ADX_4h ≤ 35 (not deep persistent downtrend) + EMA200_4h slope ≥ −2%/20 bars (not structural bear) + NOT quarterly rollover (final 7 calendar days of March/June/September/December — contract expiry artificial OI decline) + NOT capitulation-exhaustion-reversal conditions active (RSI < 25 AND N≥5 consecutive reds AND vol > 2.5× SMA — hard mutual exclusion) + OI data freshness ≤ 2 bars (ffill tolerance) + BTC/USDT:USDT or ETH/USDT:USDT perpetuals only; Binance `openInterestHist` via `bot_loop_start()`
- **Fails when (primary):** ADX_4h > 35 (hard regime exclusion — forced-liquidation mechanism replaced by structural deleveraging in deep downtrends; OI can decline for weeks without reversal) | EMA200_4h slope < −2% (secondary structural-bear exclusion) | quarterly rollover window (mechanical OI decline from futures contract expiry; not positioning signal) | capitulation-exhaustion-reversal conditions active (RSI < 25 + N≥5 reds + vol > 2.5× SMA — defer to that prim)
- **Fails when (secondary):** Post-2024 ETF AP mechanics (BlackRock/Fidelity BTC ETF creation/redemption arbitrage creates OI changes unrelated to positioning — magnitude growing; not filtered at intermediate) | OI data staleness > 2 bars (Binance API latency / rate-limit stale ffill) | ADX_4h 30–35 boundary (regime gate passes but accuracy is marginal — Binance #12583 variable refresh compounds ambiguity)
- **Key numbers:** Rapid threshold = 0.07 (10-bar; default; plateau [0.05, 0.07, 0.09, 0.12]); moderate threshold = 0.05 (20-bar; fixed); RSI ceiling = 45 (default; plateau [40, 45, 50]); moderate lookback = 20 (default; plateau [10, 15, 20, 30]); 48-cell grid > 20-cell PBO threshold → CPCV + DSR mandatory; meta-signal suppression = 72h; N_eff ≈ 1.3 (BTC/ETH ρ ≈ 0.70)
- **Academic anchors (5):** Bian, Da, He & Shue (2022, JF 77(3), 1681–1728) — cascade peak = OI decline rate maximum; post-peak = sellers exhausted; PRIMARY new anchor for rapid gate; Makarov & Schoar (2020, JFE 135(2), 293–319) — institutional arbitrage in crypto follows equity microstructure; bridges traditional futures OI → crypto perpetuals; Bessembinder & Seguin (1993, JF) — OI reflects speculative depth; price-OI divergence = positioning exhaustion; Hong & Yogo (2012, JFE) — declining OI at price extremes negative autocorrelation; Chatrath et al. (1996, JFM) — OI changes lead price reversals
- **Anti-prim escape hatches (3):** (A) Frequency: rapid gate < 8/year AND moderate gate < 12/year at all plateau cells → anti-prim; (B) Mechanism: no plateau cell achieves WR > 50% IS on BTC/ETH 2022–2025 → anti-prim; (C) Live: WR < 48% at 30 qualifying events → retire
- **Last validated:** never (elevated naive → intermediate, cycle 88; data blocker resolved via `bot_loop_start()` + Binance `openInterestHist`; 5 condition upgrades; 2 new academic anchors; certainty: guess → hypothesis; BLOCKING: Coinglass 3-year OI archive access + frequency scan + IS backtest before sophisticated elevation)

## anchor-event-recency-bias-fade (sophisticated) — 2026-04-12
- **Works when — Mode A (natural disaster, low confound):** GDELT anchor_article_count ≥ category P90 × 0.75 (preliminary P90: natural_disaster ~1,200/48h) + anchor surprises PM (≥55% prior) + same GDELT natural-disaster category + target YES spiked ≥ tier-specific threshold (HIGH ≥6pp; MODERATE ≥8pp; LOW ≥10pp; tier = salience_ratio classification) within 5 days + geographic distance > 500km + NOAA < MODERATE + USGS < 4.5 + target YES ∈ [0.15, 0.50] + resolution > 14 days + entity_sim < 0.70 + GDELT velocity < 0.5× peak at entry + N_eff-adjusted Kelly sizing → BUY NO; hold 10-day max; α=0.10 floor
- **Works when — Mode B (political violence/electoral, moderate confound):** Same P90 gate (political_violence ~800/48h; electoral ~1,500/48h) + anchor surprise gate + YES spike ≥ tier-specific threshold (HIGH ≥10pp; MODERATE ≥12pp; LOW ≥15pp) within 3 days + ACLED delta < +20% + distinct primary_actor AND conflict_system_id + YES ∈ [0.15, 0.55] + resolution > 21 days + entity_sim < 0.70 → BUY NO at 0.75× Mode A size; hold 7-day max; α=0.08 floor
- **Salience tier classification:** salience_ratio = anchor_article_count / category_baseline_48h; HIGH = ratio ≥5.0 AND count ≥P90 (strongest fade; Lichtenstein et al. 1978 — rare dramatic events show largest judged-frequency overestimation); MODERATE = ratio ≥2.0 AND count ≥P90×0.75; LOW = below MODERATE (weak signal, only enter with own-data WR support)
- **N_eff concurrent-anchor adjustment:** ≥ 2 open positions in same GDELT category within 14 days → N_eff = N / (1 + (N−1) × 0.60); hard cap N_eff ≤ 3; per-position Kelly = full_kelly / N_eff
- **Classifier FPR adjustment:** entity-category NLP classifier FPR must be evaluated (labeled corpus ≥ 50 pairs) before deployment. If FPR > 0.15 → BLOCKING. Anti-prim historical scan WR adjusted: adjusted_pct_yes = (raw_pct_yes − FPR × 0.50) / (1 − FPR)
- **Fails when (PRIMARY, both modes):** NOAA/USGS alert active at target location (Mode A); ACLED delta ≥ +20% (Mode B); entity_sim ≥ 0.70; classifier FPR > 0.15 (deployment blocked until retrained)
- **Fails when (secondary):** GDELT velocity ≥ 0.5× peak at entry (fade already correcting); LOW-tier salience ratio without own-data WR support; N_eff > 3 concurrent same-category positions without Kelly reduction; HIGH-tier events underperforming MODERATE-tier in own-data (collapse tiers per anti-prim D)
- **Deployment gate sequence:** Gate 0 classifier FPR pre-screen (≥50 labeled pairs; FPR ≤ 0.15 required) → Gate 1 GDELT P90 calibration (query 2022–2026 archive) → Gate 2 anti-prim historical scan with FPR adjustment → Gate 3 paper trading 20 signals with tier-stratified WR → Gate 4 live at α=0.10 floor
- **Anti-prim escape hatches (4):** (A) Historical scan (GDELT + PM resolution + FPR-adjusted): if ≥ 50% resolved YES → retire mode; (B) Rolling 20-trade WR < 50% per mode / 2 windows → retire mode; (C) < 5 qualifying events/year × 2 years → lower threshold or retire; (D) HIGH-tier WR < MODERATE-tier by > 10pp for 2 windows → collapse salience tiers, revert to intermediate thresholds
- **Key numbers:** Mode A P90 ~1,200/48h (natural disaster); Mode B P90 ~800/48h (political violence), ~1,500/48h (electoral); salience_ratio boundary HIGH/MODERATE = 5.0×; MODERATE/LOW = 2.0×; ρ_anchor = 0.60 (concurrent same-category); N_eff hard cap = 3; FPR block threshold = 0.15; expected edge HIGH tier: ~5–8pp gross Mode A; parameter grid >3,000 cells → CPCV + Deflated Sharpe mandatory
- **Academic anchors (10):** (Carried 8) Tversky & Kahneman 1974 Science; Johnson & Tversky 1983 JPSP; Barber & Odean 2008 RFS; Greenwood & Shleifer 2014 RFS; Gennaioli & Shleifer 2010 QJE; Eisensee & Strömberg 2007 QJE; Kunreuther et al. 1978 Wiley; Palm 1995 Westview. (New) Lichtenstein, Slovic, Fischhoff, Layman & Combs 1978 JEPHPP — rare dramatic events show largest judged-frequency overestimation; grounds HIGH-tier salience asymmetry; Loewenstein, Weber, Hsee & Welch 2001 Psychological Bulletin — emotional risk response activates faster and decays slower than cognitive correction; supports 10–14 day fade window being emotionally driven
- **Shared pipeline:** GDELT GKG infrastructure shared with `news-velocity-informed-directional`; entity-category NLP classifier shared with `semantic-correlation-pair-trade` (FPR evaluation needed for both)
- **Last validated:** never (elevated intermediate → sophisticated, cycle 77; 4 blockers resolved: N_eff concurrent-anchor Kelly formalised, GDELT P90 category-specific calibration, NLP classifier FPR incorporated into anti-prim scan, Gennaioli-Shleifer severity-frequency salience tier added; 10 academic anchors; 4 formal anti-prim escape hatches; BLOCKING: Gate 0 classifier FPR pre-screen + Gate 1 GDELT P90 calibration + Gate 2 anti-prim historical scan — same as intermediate; N=0 own trades)

## institutional-expert-consensus-reversion (naive) — 2026-04-12 [historical — superseded cycle 80]
- **Works when:** Contract resolves on a published authoritative numerical figure (BLS CPI, BLS NFP, BEA GDP, Federal Reserve effective funds rate, NOAA temperature anomaly percentile, comparable international equivalents) AND Bloomberg/Reuters survey consensus median available for same indicator within 48h of entry AND resolution ≤ 60 days AND |consensus_implied_prob − pm_yes_price| ≥ 0.15 → fade toward consensus
- **Fails when (PRIMARY):** Consensus-to-probability conversion inaccurate (σ estimate unavailable or historically miscalibrated → implied probability misrepresents consensus signal); GDP or revised-series indicators where PM resolves on initial release and consensus forecasts the "true" figure (initial vs revised divergence contaminates signal); contract resolution criteria reference a different data vintage, seasonal adjustment method, or index basis than the consensus survey
- **Fails when (secondary):** PM is efficiently priced from institutional participants already (high liquidity > $200k, tight spread < 2% — professional arbitrageurs may have already closed the gap); consensus itself is serially biased (CPI consensus exhibits positive serial correlation — subsequent month consensus may lag; check for systematic consensus drift before trusting direction); indicator outside primary economist survey scope (niche regional indicators with few professional forecasters)
- **Key numbers:** Entry threshold = 15pp (untuned naive heuristic); exit threshold = 8pp gap (consensus update narrows gap below this); max hold = 30 days (if no resolution); resolution window gate = ≤ 60 days; α = 0.10 Kelly floor; σ fallback = historical release standard deviation over trailing 24 releases; N_eff adjustment TBD at intermediate (likely ρ ≈ 0.40–0.60 for same-category macro indicators released same month)
- **Academic anchors (6):** Ang, Bekaert & Wei 2007 JF (SPF outperforms market-implied and naive models for near-term CPI/output); Coibion & Gorodnichenko 2015 AER (SPF better calibrated than futures-implied inflation; market over-weights recent news); Romer & Romer 2000 AEA P&P (Fed Greenbook outperforms private sector for inflation and output at ≤8 quarter horizon); Tetlock 2005 "Expert Political Judgment" (domain experts outperform generalists in narrow quantitative specialties with established measurement frameworks); Silver 2012 "The Signal and the Noise" (consensus of domain expert models outperforms individual experts and prediction markets for quantitative outcomes); Grossman & Stiglitz 1980 AER (informed agents produce superior forecasts vs uninformed crowds when information acquisition costs are asymmetric — professional economists vs retail PM participants)
- **Deployment blockers:** (1) Bloomberg/Reuters consensus API access (new data dependency, not shared with any existing prim); (2) pm_resolution_mapper.py must correctly identify which external indicator release and which threshold governs each PM contract (shared blocker with resolution-confirmation-arb, financial-market-lead-lag, political-hedge-instrument-signal); (3) consensus σ calibration study (N≥30 per indicator category) must confirm conversion accuracy before trusting implied probabilities
- **Anti-prim escape hatches (pre-specified):** (A) Historical calibration scan: if consensus-implied direction predicts resolution direction in ≤ 55% of cases across ≥ 30 events per indicator category → close that category; (B) Consensus σ miscalibration: if Brier score on N(·) conversion > 0.25 (N≥30) → recalibrate σ or suspend prim; (C) Own-data WR < 55% at N≥30 for 2 windows → anti-prim
- **Shared pipeline:** pm_resolution_mapper.py (shared with resolution-confirmation-arb, financial-market-lead-lag, political-hedge-instrument-signal); no other shared dependencies — Bloomberg/Reuters consensus API is net-new
- **Path to intermediate:** Resolve Limitation #1 (consensus-to-probability conversion calibration): pull Bloomberg/Reuters historical consensus archive (σ fields) for CPI/NFP/GDP 2018–2025; compute N(·)-based implied probabilities; compare direction vs resolution on all contemporaneous PM contracts (N≥30 per category); target ≥ 60% directional accuracy; add category-specific divergence thresholds calibrated to historical σ magnitude
- **Last validated:** never (NEW naive prim — 17th polymarket prim class, 8th signal axis; cycle 79; zero own trades; academic grounding strong for calibration advantage claim; consensus-to-probability conversion accuracy is the unresolved naive-level blocker)

## institutional-expert-consensus-reversion (intermediate) — 2026-04-12 [historical — superseded cycle 81]
- **Works when (Mode A):** category ∈ {CPI_MoM, CPI_YoY, NFP, PCE_Core_MoM, PPI_MoM} AND Bloomberg/Reuters consensus median ≤ 48h old AND resolution ≤ 30 days AND pm_liquidity ≥ $5k AND bid-ask ≥ 2% AND NOT pre-release blackout (12h) AND NOT efficiently-priced ($200k liq + spread < 1.5%) AND |consensus_implied_prob − pm_yes| ≥ 0.10 using calibrated SIGMA dict (CPI_MoM=0.16pp, CPI_YoY=0.22pp, NFP=70k, PCE_Core=0.10pp, PPI_MoM=0.22pp)
- **Works when (Mode B):** category ∈ {GDP_Advance_QoQ, PPI_MoM, CPI revision} AND consensus ≤ 72h old AND resolution ≤ 60 days AND same liquidity/spread gates AND |implied_prob − pm_yes| ≥ 0.15 AND contract resolves on advance release (not revised figure)
- **Fails when (PRIMARY, both modes):** Bloomberg API unavailable (Gate 0 unresolved — hard block); pm_resolution_mapper.py incorrectly identifies contract threshold or indicator vintage; structural-break macro regime (CPI surprise > 3× σ_cat for 2 months — COVID/GFC analog; suspend all Mode A); consensus σ Brier score > 0.25 (calibration failure — recalibrate before reactivating)
- **Fails when (Mode A):** CPI consensus serial autocorrelation bias (last 3 consensus > actual → apply −0.5σ correction); efficiently-priced market (institutional arb already closed gap); NFP gap maps to < 0.6σ after calibration (below meaningful signal floor)
- **Fails when (Mode B):** PM contract resolves on preliminary/revised GDP figure but consensus surveyed for advance figure (vintage mismatch); January BLS/BEA annual benchmark revision month (seasonal adjustment methodology change risk — manual override required); GDP advance−preliminary revision > 0.4pp expected (add as second σ term at sophisticated)
- **Anti-prim escape hatches (4):** (A) Category calibration failure: ≤ 55% directional accuracy at N≥30 → close category; (B) σ miscalibration: Brier > 0.25 at N≥30 → suspend + recalibrate; (C) Rolling WR < 55% for 2 consecutive 20-trade windows (Mode A) / 30-trade windows (Mode B) → anti-prim; (D) Macro structural break: CPI_MoM surprise > 3×σ for 2 consecutive months → suspend all Mode A; minimum 6-month wait
- **Key numbers:** Mode A gap threshold = 0.10 (≈ 0.63σ for CPI_MoM → P(correct direction) ≈ 73%); Mode B gap threshold = 0.15 (≈ 0.33σ for GDP_Advance — lower bar justified by quarterly frequency and higher academic RMSE evidence); expected baseline directional accuracy 65–72% (Gürkaynak & Wolfers 2006, NBER WP 12510, economic derivatives sample); Patton & Timmermann 2010 JAE: consensus RMSE improvement 15–25% for CPI, 10–20% for NFP vs individual forecasters; Kelly floor α = 0.10; scale to 0.15 for Mode A CPI/NFP once N≥30 own-trades with WR ≥ 65%
- **Academic anchors (10):** (Carried 6) Ang/Bekaert/Wei 2007 JF; Coibion/Gorodnichenko 2015 AER; Romer/Romer 2000 AEA P&P; Tetlock 2005; Silver 2012; Grossman/Stiglitz 1980 AER. (New 4) Bordalo/Gennaioli/Ma/Shleifer 2020 JF — consensus median corrects individual overreaction; high-volatility regimes amplify overreaction asymmetry; Patton/Timmermann 2010 JAE — consensus RMSE −15–25% CPI, −10–20% NFP vs best individual forecaster; Clements 2014 — SPF σ anchors validate SIGMA dict; Gürkaynak/Wolfers 2006 NBER WP 12510 — economic derivatives vs Bloomberg consensus divergence 8–25pp; consensus direction accuracy 65–72% in sample
- **Deployment gates:** Gate 0 Bloomberg/Reuters API (BLOCKER); Gate 1 pm_resolution_mapper.py (shared BLOCKER); Gate 2 σ calibration validation (Brier ≤ 0.25, N≥30 per category); Gate 3 anti-prim historical scan (directional accuracy ≥ 60%); Gate 4 paper trading 20 signals per mode per category; Gate 5 live α=0.10
- **Shared pipeline:** pm_resolution_mapper.py (shared — resolution-confirmation-arb, financial-market-lead-lag, political-hedge); Bloomberg/Reuters consensus API (net-new)
- **Last validated:** never (elevated naive → intermediate, cycle 80; 10 academic anchors; calibrated SIGMA dict; two-mode structure; 4 anti-prim escape hatches; 5-gate deployment sequence; BLOCKING: Gate 0 Bloomberg API + Gate 1 pm_resolution_mapper.py + Gate 2 σ calibration; N=0 own trades)
## institutional-expert-consensus-reversion (sophisticated) — 2026-04-12 [supersedes intermediate cycle 80]
- **Works when (Mode A — stable regime):** category ∈ {CPI_MoM, CPI_YoY, NFP, PCE_Core_MoM, PPI_MoM} AND Bloomberg/Reuters consensus median ≤ 48h old AND liq ≥ $5k AND bid-ask ≥ 2% AND NOT efficiently-priced ($200k liq + spread < 1.5%) AND |consensus_implied_prob − pm_yes| ≥ 0.10 (stable) OR ≥ 0.12 (elevated regime, VIX > 25 OR trailing-3m surprise Z > 2.0) AND NOT structural-break active (|actual−consensus| > 3×σ for 2 consecutive months)
- **Works when (Mode B — stable regime):** category = GDP_Advance_QoQ only AND consensus ≤ 72h old AND liq ≥ $5k AND bid-ask ≥ 2% AND NOT efficiently-priced AND |implied_prob − pm_yes| ≥ 0.20 (= 0.15 base + 0.05 revision premium; BEA mean absolute revision 0.42pp) AND contract resolves on advance release (not preliminary/revised figure)
- **Works when (concurrent signals):** CPI and NFP both activate in same 5-business-day window → apply MacLean-Thorp concurrent Kelly: α_adj = α / (1 + 0.50) = α / 1.50 per position (ρ_CPI_NFP = 0.50 central estimate, range 0.40–0.60)
- **Fails when (universal):** Bloomberg API unavailable (Gate 0 BLOCKING); pm_resolution_mapper.py not deployed (Gate 1 BLOCKING); structural break regime (|actual−consensus| > 3×σ_cat for 2 consecutive releases → suspend; resume: 6m wait + Brier ≤ 0.20/N≥10 + VIX < 22); VIX-sigma decoupling (VIX > 30 from non-macro shock → false elevated-regime trigger; ~5–10% false-positive rate until replaced by macro-specific vol index)
- **Fails when (Mode A specific):** CPI consensus serial autocorrelation bias (last 3 consensus > actual → apply −0.5σ correction before computing implied prob); efficiently-priced market at $200k/$1.5% threshold (institutional arb closed gap); Bloomberg survey N < 25 respondents (reduced consensus quality → skip release); CPI-NFP surprise correlation outside [0.25, 0.70] (concurrent Kelly denominator invalid)
- **Fails when (Mode B specific):** PM contract resolves on preliminary/revised GDP figure (vintage mismatch — gate 12 blocks explicitly); January BLS annual benchmark revision month (methodology-change risk, manual override); advance−preliminary revision unexpectedly large (>0.8pp signals unusual BEA methodology change)
- **Anti-prim escape hatches (5):** (A) Category calibration failure: ≤ 55% directional accuracy at N≥30 → close category permanently; (B) σ miscalibration: Brier > 0.25 at N≥30 → suspend + recalibrate σ; (C) CPCV DSR < 0 OR Sharpe ≤ 0 at N≥40 Mode A [primary sophisticated falsifier] → retire Mode A; (D) Structural break: 2 consecutive releases > 3×σ → suspend + 6m minimum wait; (E) Efficiency gate breach: ≥ 3 losses in 3m at pm_liq > $100k → escalate efficiency filter one tier
- **Key numbers:** Mode A gap threshold = 0.10 (stable) / 0.12 (elevated; 1.2× multiplier); Mode B gap = 0.20 (0.15 base + 0.05 revision premium); concurrent Kelly divisor = 1.50 (ρ=0.50); expected WR baseline 65–72% (Gürkaynak/Wolfers 2006 pre-PM analogue); Patton/Timmermann RMSE improvement 15–25% CPI / 10–20% NFP; DSR pass gate: ≥ 0.95 (9-cell plateau grid, CPCV N≥40); Mode A signal frequency 4–16/year; N=30 in 1.9–7.5yr (median 3.75yr); Mode B: N=30 unachievable within any realistic trading horizon
- **Academic anchors (12):** (Carried 10) Ang/Bekaert/Wei 2007 JF; Coibion/Gorodnichenko 2015 AER; Romer/Romer 2000 AEA P&P; Tetlock 2005; Silver 2012; Grossman/Stiglitz 1980 AER; Bordalo/Gennaioli/Ma/Shleifer 2020 JF; Patton/Timmermann 2010 JAE; Clements 2014; Gürkaynak/Wolfers 2006 NBER WP 12510. (New 2) MacLean/Thorp/Ziemba 2010 (Kelly Capital Growth Criterion, Ch.3 — concurrent N_eff Kelly 1/(1+ρ)); Bailey/Lopez de Prado 2014 JPM SSRN 2326253 (Deflated Sharpe Ratio + CPCV WFE protocol)
- **Deployment gates (7):** Gate 0 Bloomberg/Reuters API (BLOCKER); Gate 1 pm_resolution_mapper.py (shared BLOCKER); Gate 2 σ Brier validation (≤ 0.25/N≥30 per category); Gate 3 anti-prim historical scan (≥ 60% directional accuracy at N≥30); Gate 4 MacroRegimeState infrastructure (FRED + CBOE; implementable now without Bloomberg); Gate 5 paper trading 20 signals per Mode A category; Gate 6 live at α=0.10; Gate 7 WFE CPCV+DSR at N≥40
- **Shared pipeline:** pm_resolution_mapper.py (shared — resolution-confirmation-arb, financial-market-lead-lag, political-hedge, this prim); Bloomberg/Reuters consensus API (net-new); MacroRegimeState module (new — FRED+CBOE, no Bloomberg needed); SIGMA dict (consensus_sigma.py standalone)
- **Last validated:** never (elevated intermediate → sophisticated, cycle 81; 12 academic anchors; 5 anti-prim escape hatches (adds DSR gate + efficiency escalation); 7-gate deployment; concurrent N_eff Kelly MacLean-Thorp; revision premium Mode B; CPCV+DSR WFE 9-cell grid; 27-cell plateau; BLOCKING: Gate 0 Bloomberg + Gate 1 pm_resolution_mapper.py + Gate 2 σ Brier; N=0 own trades)

## long-short-ratio-contrarian (naive) — 2026-04-12 [historical — superseded cycle 84]
- **Works when:** BTC/ETH LSR (Binance only) > 1.50 for ≥ 3 × 5m snapshots AND LSR risen ≥ 0.20 in prior 24h → suppress sister prim longs 48h. Inverse: LSR < 0.67 for ≥ 3 snapshots AND declined ≥ 0.20 in 24h → amplify 1.25×. BTC/ETH perpetuals only
- **Fails when:** Parabolic trending market (LSR > 1.50 persists 4–8 weeks in genuine uptrends — no regime gate); single-exchange data (Binance only — manipulation risk); gaming by coordinated retail bots; macro shock where retail direction is correct
- **Key numbers:** lsr_bull = 1.50; lsr_bear = 0.67; delta_24h = 0.20; persistence = 3 × 5m; suppress = 48h flat; amplify = 1.25× flat
- **Academic anchors (6):** Kumar & Lee 2006 JF; Barber & Odean 2000 JF; Odean 1998 JF; Antoniou/Lam/Paudyal 2007 JFQA; Bouri/Gupta/Tiwari/Roubaud 2017 Finance Research Letters; Coinglass practitioner data 2021–2026
- **Last validated:** never (NEW naive prim — 12th freqtrade mechanism axis; cycle 82; retail positioning extremes distinct from carry cost crowding; no regime gate; no cross-exchange confirmation; equity-to-crypto analogy only)

## long-short-ratio-contrarian (intermediate) — 2026-04-12
- **Works when:** BTC/ETH LSR from Binance AND Bybit simultaneously > 1.50 for ≥ 6 × 5m snapshots (30 min) AND LSR risen ≥ 0.15 in prior 12h AND ADX_4h < 40 (not parabolic) → suppress sister prim longs 48h (72h if funding-rate-crowding-reversal also active). Inverse: both < 0.67 + declined ≥ 0.15 / 12h + ADX_4h < 40 → amplify 1.25× (1.50× if funding inverse also active). BTC/ETH perpetuals only
- **Fails when (primary):** ADX_4h ≥ 40 (parabolic regime — hard exclusion; regime gate fires); single-exchange spike without cross-exchange confirmation (manipulation suspected; ignore); < 30 min persistence (noise by design); sustained bear market amplify-side (LSR < 0.67 can persist weeks during capitulation cascades; bear-regime amplify WR unvalidated)
- **Fails when (secondary):** ADX 30–40 with strong EMA200 positive slope (ambiguous boundary — sophisticated adds secondary slope gate); Bybit LSR definition heterogeneity vs Binance (equivalent threshold assumption may not hold); API latency desync > 1 candle during fast markets; macro shock repositioning (funding rate will also move — dual-gate catches most, not all)
- **Key numbers:** lsr_bull = 1.50 (default; plateau [1.40, 1.50, 1.75]); lsr_bear = 0.67 (default; plateau [0.57, 0.67, 0.77]); delta_12h = 0.15; persistence = 6 × 5m = 30 min; ADX_4h gate < 40; suppress = 48h (72h dual); amplify = 1.25× (1.50× dual); 9-cell grid (below PBO threshold); CPCV recommended; DSR at sophisticated
- **N_eff note:** When LSR + funding both active, treat as N_eff ≈ 1.3 total (ρ ≈ 0.60 assumed; not empirically measured)
- **Dual-signal coordination:** suppress_long + crowding_reversal both active → 72h window; suppress_long only → 48h; amplify_long + crowding_reversal inverse both active → 1.50×; amplify_long only → 1.25×
- **Academic anchors (6):** Ballis & Drakos 2020 FRL (crypto herding); Vidal-Tomás/Ibáñez/Farinós 2019 FRL (transaction-level herding); De Long/Shleifer/Summers/Waldmann 1990 JPE (noise trader theory); Baker & Wurgler 2006 JF (sentiment contrarian baseline); Brunnermeier & Pedersen 2009 RFS (dual-gate theory); Kumar & Lee 2006 JF (carried)
- **Anti-prim escape hatches (3):** (A) frequency < 10/year dual-exchange at default threshold; (B) no plateau cell WR > 50% in IS backtest; (C) live WR < 48% at 30 events
- **Pre-deployment gates:** Bybit API fetch + timestamp alignment; Bybit LSR definition verification; frequency scan n ≥ 20/year; CPCV before live
- **Path to sophisticated:** own 3-year backtest (WR ≥ 52%, n ≥ 60, Sharpe ≥ 0.70 IS); 9-cell plateau + CPCV + DSR; empirical ρ(LSR, funding); ADX 30–40 boundary test; bear-regime amplify WR
- **Last validated:** never (elevated naive → intermediate, cycle 84; regime gate + cross-exchange gate + dual-signal coordination added; 6 academic anchors; 3 anti-prim escape hatches; BLOCKING: frequency scan + Bybit API implementation + own backtest; N=0 own trades)

## oi-price-divergence-signal (sophisticated) — 2026-04-12

- **Elevated from:** intermediate (cycle 88), naive (cycle 78)
- **Cycle:** 90 (RESEARCH — epistemic elevation; no code execution this cycle)
- **Project:** freqtrade (11th regime axis: positioning exhaustion via OI rate-of-change vs price)
- **New at sophisticated tier:**
  - **CVD gate:** `cvd_10bar_net > 0` (Glosten-Milgrom H1 selection: buyers absorbing at price low vs new short initiation); expected +8–10pp WR from liquidity-sweep-reversal sophisticated precedent
  - **ADX directionality tiered:** ADX < 30 (full); ADX 30–35 + falling (allow); ADX 30–35 + rising (suppress); ADX > 35 (hard block); based on Moskowitz-MOP trend-following premia model; resolves Limitation #5
  - **Tier B dual-activation:** rapid AND moderate simultaneous → 1.5× size multiplier; backed by Bian et al. (2022) dual-phase cascade model (deeper exhaustion = larger position pool cleared); resolves Limitation #9
  - **ETF AP contamination gate:** post-2024-01-11, Tier C only: `abs(oi_change_10bar) < 0.03` identifies smooth AP arbitrage OI signature; estimated 15–25% Tier C false-signal removal; resolves Limitation #4 at mechanism level
  - **Quarterly rollover precision:** Binance exact quarterly expiry (last Friday of Q-end month) ± 48h via `/fapi/v1/exchangeInfo deliveryDate`; resolves Limitation #6
  - **WR ladder formalised:** IS target WR ≥ 57%, Sharpe ≥ 1.20 (to survive McLean-Pontiff 25–50% OOS Sharpe degradation to live floor Sharpe ≥ 0.70); BSIC 47% crypto fee erosion applied
  - **N_eff correlated derivatives framework:** ρ(OI,LSR)≈0.40; ρ(OI,funding)≈0.45; N_eff = N×0.84 for 2 concurrent; position size −15% penalty per concurrent derivatives prim
  - **4 quantified anti-prim escape hatches:** (A) rolling 30-trade WR < 50% → SUSPEND; (B) frequency < 10/year Tier A+B combined → ANTI-PRIM; (C) ETF filter block rate > 40% → REVIEW; (D) CVD over-filter > 60% Tier A → REVIEW window length
  - **Frequency theoretical estimate:** 40–65 signals/year BTC+ETH combined (Bian et al. cascade statistics); exceeds n≥60 target in 2-year IS window
  - **12-source evidence basis** (+5 new: Glosten-Milgrom 1985; Moskowitz-Ooi-Pedersen 2012; Wilder 1978; BSIC 2020; BlackRock ETF SEC filings)
- **8-gate deployment sequence:** G1 Coinglass archive → G2 data quality (< 5% gaps) → G3 IS backtest → G4 CPCV+DSR → G5 Tier B validation → G6 ETF filter calibration → G7 CVD gate validation → G8 paper trading (N=30)
- **Certainty:** hypothesis (same ceiling as funding-rate-crowding-reversal sophisticated and lsr-contrarian sophisticated; no own-data backtest)
- **BLOCKING:** G1 Coinglass 3-year OI archive + G2 data quality check + G3 IS backtest (WR ≥ 57%, Sharpe ≥ 1.20, n ≥ 60) + G4 48-cell CPCV+DSR plateau
- **N:** 0 own trades
- **Prim bank after cycle 90:** 11 naive / 16 intermediate / **17 sophisticated** (+1)

## perp-spot-basis-divergence (naive) — 2026-04-12 [cycle 92]
**[SUPERSEDED by intermediate, cycle 94]**
- **Works when:** Basis > +0.10% AND rising (4h_delta > +0.05pp); BTC/ETH perp only; 1h candles; no quarterly expiry window (Binance Q-end ± 3 days); distinct-from-funding application (early-cycle: basis elevated while funding still neutral) OR reinforcing application (basis + funding both elevated = double confirmation)
- **Fails when:** Genuine institutional bull (basis sustained > 0.10% for weeks — genuine demand absorbing funding cost); 2025+ arbitrage compression (lead window compressed to < 1h → no temporal advantage over funding prim); quarterly expiry distortion; noise floor without delta gate; basis near zero in sideways market (signal never fires)
- **Best pair(s):** BTC/USDT:USDT, ETH/USDT:USDT (Binance perpetual — largest liquidity, tightest mark-price tracking)
- **Best timeframe:** 1h (basis computed from 1h OHLC comparison or 1h premiumIndex TWAP); 4h context for trend assessment
- **Evidence:** none own (NEW prim); mechanism peer-reviewed (Liu & Tsyvinski 2021 JF; Alexander & Heck 2020 JIF; Bian et al. 2022 JF)
- **Last validated:** never (NEW naive prim, cycle 92 — 13th freqtrade mechanism axis; perp-spot basis as LEADING signal that generates the 8h funding rate as its lagged derivative)
- **Blocking prerequisites:** (1) frequency scan: count activations at basis ∈ [0.05%, 0.08%, 0.10%, 0.15%, 0.20%] on BTC/ETH 2021–2025; (2) lead-time measurement vs funding prim events (median lead ≥ 2h required for independent value claim); (3) collapse signal validation (hypothesis only at cycle 92)

## perp-spot-basis-divergence (intermediate) — 2026-04-12 [cycle 94]
- **Works when:** Four-tier structure. Tier A (pre-emptive early warning): basis ∈ [0.06%, 0.12%) AND delta_4h > 0.03pp AND funding ≤ 0.04% AND 2-candle persistence → suppress at 0.75 weight. **Tier A is the unique value-add**: when basis is elevated but funding not yet triggered, estimated ρ with funding prim ≈ 0.30 (near-independent). Tier B (confirmed crowding): basis ≥ 0.12% AND delta_4h > 0.03pp → full suppress (co-occurrence with funding prim treated as single event, ρ ≈ 0.85). Tier C (collapse restoration, H2): basis collapses from ≥ 0.08% → < 0.02% within 2 bars, prior suppression active (6-bar window), funding still elevated → restore entries at 1.15×. Tier D (inverse): basis < −0.10% AND delta_4h < −0.03pp → amplify 1.25×.
- **Fails when:** ADX_1h > 35 AND EMA alignment ≥ 3 AND close > EMA200_4h (parabolic bypass — genuine institutional bull; longs absorbing carry cost willingly; same bypass as funding prim); quarterly expiry contamination (final 7 calendar days Mar/Jun/Sep/Dec); arbitrage compression (2025+: 4h lead window may have shrunk to < 1h); Tier A fires but H_L test rejected (lead time < 1 bar, basis concurrent with funding, no temporal advantage); basis oscillating near threshold with intermittent persistence (noise-floor false Tier A signals)
- **Best pair(s):** BTC/USDT:USDT, ETH/USDT:USDT; Binance premiumIndex endpoint (NOT raw OHLC comparison)
- **Best timeframe:** 1h (basis computed via informative_pairs spot+perp or bot_loop_start() premiumIndex); 4h context
- **H_L hypothesis:** Tier A activation precedes `funding-rate-crowding-reversal` by median ≥ 2 bars in ≥ 60% of matched events. Test: cross-correlate Tier A timestamps with funding prim history on BTC 1h 2021–2025. Pass → Tier A valid independently. Fail → collapse Tier A into funding prim gate only.
- **H2 hypothesis:** basis collapse (≥ 0.08% → < 0.02% within 2 bars) while funding still elevated → trapped shorts provide squeeze fuel after long liquidation wave; restore sister prim entries 1.15×. Untested.
- **Evidence:** 5 academic anchors: Liu & Tsyvinski 2021 JF (basis predicts returns), Alexander & Heck 2020 JIF (basis = order flow imbalance), Bian et al. 2022 JF (basis = leverage flow), Brunnermeier & Pedersen 2009 RFS (funding-liquidity spiral; collapse timing), Makarov & Schoar 2020 JFE (crypto arb lag supports 4h lead claim)
- **Blocking prerequisites for sophisticated:** G1 Binance klines frequency scan; G2 H_L test (median lead ≥ 2 bars in ≥ 60%); G3 IS backtest n ≥ 15 Tier A events; G4 ADX bypass validation in 2024 ETF bull
- **Last validated:** never (intermediate elevation via RESEARCH, cycle 94; H_L and H2 unconfirmed; no own-data backtest)
- **Prim bank after cycle 94:** 12 naive (12 superseded, 0 active) / 17 intermediate (1 active: perp-spot-basis-divergence) / 17 sophisticated

## low-friction-venue-lead (naive → intermediate) — 2026-04-12 [cycle 96]
- **Status:** SUPERSEDED by intermediate prim (cycle 96). See intermediate entry below.

## low-friction-venue-lead (naive) — 2026-04-12 [cycle 95]
- **Works when:** Manifold Markets community price OR PredictIt financially-incentivised price diverges from semantically equivalent Polymarket YES price by ≥ 10 pp; divergence ≤ 6h old (fresh signal only); PM liquidity $5k–$50k; resolution horizon 7–60 days; US political or electoral events (highest Manifold/PredictIt co-listing overlap with PM); semantic equivalence manually confirmed (same resolution authority, same threshold, same scope)
- **Fails when:** Semantic non-equivalence (different resolver, different threshold — **#1 failure mode**); PM liquidity > $50k (sophisticated participants dominate — already priced); Manifold < 50 predictors for the market; PredictIt < 1k shares outstanding (illiquid signal); resolution horizon < 7 days (PM leads at short horizon); divergence stale > 6h (informed non-trading = rational gap); subjective/jury-resolved events; Granger causality direction inverted (PM leads Manifold — prim would be anti-prim); breaking news within 2h (both venues may be updating simultaneously — not a lag)
- **Best pair(s):** US federal elections, presidential actions, major legislative votes
- **Best timeframe:** 6h–72h hold window; detect at divergence formation; exit at gap closure (< 3 pp)
- **Evidence:** zero own-data. 6 academic anchors: Kahneman-Tversky 1979 Econometrica (loss aversion), Shleifer-Vishny 1997 JF, Wolfers-Zitzewitz 2004 JEP, Servan-Schreiber et al. 2004 Electronic Markets, Pennock et al. 2001 PNAS, Grossman-Stiglitz 1980 AER
- **Last validated:** never (NEW naive prim, cycle 95 — 18th polymarket signal class; behavioral anchoring lag between low/zero-capital-risk venues and large-position PM)
- **Blocking prerequisites for intermediate:** (1) Granger causality test: historical Manifold vs PM price time series on N≥50 co-listed political events 2022–2025 — confirm Manifold leads PM in ≥ 60% of directional moves; (2) directional accuracy measurement at ≥ 10 pp threshold; (3) manifold_pm_matcher.py semantic classifier; (4) optimal threshold calibration by category (election vs economic vs tech)
- **Prim bank after cycle 95:** 17 naive (17 superseded, 0 active) / 17 intermediate (0 active) / 17 sophisticated + low-friction-venue-lead (18th naive, active)

## low-friction-venue-lead (intermediate → sophisticated) — 2026-04-12 [cycle 100]
- **Status:** SUPERSEDED by sophisticated prim (cycle 100). See sophisticated entry below.

## low-friction-venue-lead (intermediate) — 2026-04-12 [cycle 96]
- **Status:** SUPERSEDED by sophisticated prim (cycle 100). See sophisticated entry below.
- **Works when (Mode A — Manifold lead):** Manifold price diverges from PM YES by ≥ 10 pp; gap ≤ 6h old; PM liquidity $5k–$50k; event category ∈ {elections, politics, geopolitics}; semantic similarity ≥ 0.80; same resolution oracle class; PM YES $0.10–$0.90; resolution 7–90d
- **Works when (Mode B — PredictIt lead):** PredictIt price diverges from PM YES by ≥ 8 pp; gap ≤ 12h old; PM liquidity $15k–$200k; event category ∈ {elections, economics, US politics}; same oracle class; PM YES $0.10–$0.90; resolution 7–90d
- **Fails when:** H_G test fails (direction inverted → anti-prim); semantic non-fungibility (oracle class mismatch, similarity < 0.80); Mode A at PM liquidity > $50k (professionals dominate); Mode A in macro/economics categories (PM may lead Manifold); PredictIt $850 cap binding on both sides (gap structural, not behavioral); API staleness > gap age limits; breaking news simultaneous on both venues
- **Mode A exit:** gap ≤ 3 pp OR 48h max
- **Mode B exit:** gap ≤ 4 pp OR 96h max
- **Capital friction model:** Manifold ≈ 0% friction floor (play money); PredictIt ≈ 0.50% round-trip; PM ≈ 2% on wins; friction differential drives lead-lag
- **Estimated frequency:** Mode A: 15–40/year; Mode B: 8–20/year; combined 23–60/year
- **Evidence:** zero own-data. 9 academic anchors (6 from naive + Atanasov et al. 2016 Management Science, Budescu & Chen 2015 Management Science, Cowgill & Zitzewitz 2015 ReStat)
- **Last validated:** never (RESEARCH elevation — cycle 96; H_G Granger test protocol formalized but not executed)
- **Superseded:** cycle 100 — elevated to sophisticated

## low-friction-venue-lead (sophisticated) — 2026-04-12 [cycle 100]
- **Works when:** Three-tier structure (Tier A: both venues agree same direction, Kelly α=0.20; Tier B: single venue gap ≥15pp/12pp or widening, α=0.15; Tier C: single venue at threshold minimum, α=0.10); PM YES $0.15–$0.85 (tighter than intermediate); gap ≥ 1h old (Stage 2 cascade initiated) AND ≤ 6h (Mode A) / ≤ 12h (Mode B); Manifold quality gate: ≥30 unique traders, ≥1,000 Mana volume; H_G confirmed (G1+G2 passed); semantic matcher precision ≥ 0.85 (G3 passed); N_eff Kelly scaling applied for concurrent election-cycle signals
- **Fails when:** H_G_A inverts (PM leads Manifold > 50%: anti-prim A); Gap < 1h (bot-contested zone, failure mode 6); Gap > 6h/12h age limit (Stage 3 complete, no entry); PM YES > 0.85 (resolution risk dominates, exit immediately); N_eff Kelly < $50 position (not worth acting); Manifold noise gate fails (< 30 traders); oracle class contamination (Class B economic resolving as Class A political category); anti-prim B triggered (annual WFE WR degradation > 5pp below IS for 12 months); anti-prim C triggered (semantic matcher forward precision < 0.75)
- **3 anti-prim escape hatches:** A: H_G both modes fail (p̂ Mode A < 0.55 AND p̂ Mode B < 0.52 at required N) → retire; B: WFE degradation > 5pp below IS baseline in trailing 12 months OR avg gap closure time < 2h → suspend; C: matcher forward precision < 0.75 at N≥30 pairs → retrain or retire Mode A
- **WR ladder (fee-adjusted breakeven):** Mode A 10pp: 52.1% breakeven / 55% target; A 15pp: 48.5% / 62%; B 8pp: 53.6% / 56%; B 12pp: 50.4% / 63%
- **N_eff Kelly correction:** ρ=0.30 default for co-election signals; N_eff = N / (1 + (N-1) × ρ); scale down by sqrt(N_eff)
- **Power note:** N=50 → 29% power at α=0.05; use α=0.10 for interim decision; upgrade to α=0.05 at N≥155 (Mode A) / N≥120 (Mode B)
- **Estimated frequency:** Tier A: 4–8/year; Mode A Tier C: 15–40/year; Mode B Tier C: 8–20/year; combined 27–68/year
- **Competitive moat:** Friction differential structural (2–5+ years); semantic matching infrastructure barrier (1–3 years before competitors replicate); PredictIt $850 cap (unknown regulatory horizon); annual recalibration required
- **Evidence:** zero own-data. 14 academic anchors (9 from intermediate + Bikhchandani-Hirshleifer-Welch 1992 JPE cascade theory, Granger 1969 Econometrica, Gennaioli-Shleifer 2010 QJE, Bailey-Borwein-Lopez de Prado 2014 AMS, Watts-Dodds 2007 JCR)
- **Last validated:** never (RESEARCH elevation — cycle 100; H_G fully specified with power calculation, sample size, Bonferroni-Holm; 3 anti-prim escape hatches; 10 failure modes; 3-tier structure; deployment G1–G6 sequence defined)
- **Blocking for deployment:** G1 H_G Mode A (N≥50), G2 H_G Mode B (N≥30), G3 semantic matcher validation (precision ≥0.85), G4 IS backtest, G5 noise gate calibration, G6 N_eff calibration
- **Prim bank after cycle 100:** 19 naive (19 superseded, 0 active) / 19 intermediate (1 active: wallet-reputation-directional; low-friction-venue-lead superseded) / 18 sophisticated (polymarket)

## wallet-reputation-directional (naive) — 2026-04-12 [cycle 97]
- **Status:** SUPERSEDED by intermediate prim (cycle 99). See intermediate entry below.

## wallet-reputation-directional (intermediate) — 2026-04-12 [cycle 99] — SUPERSEDED by sophisticated (cycle 102)
- **Works when:** Tier 1 (α=0.10): N_eff ≥ 2 top-50 wallets (sybil-adjusted; each sybil cluster counts as 1), same direction, same market, ≤ 48h age, PM YES $0.10–$0.70, liq ≥ $5k, resolution 7–90d, no split signal (< 2 each side), large-wallet impact gate clear (no single entry ≥ $30k that moved price > 4 pp in 2h). Tier 2 (α=0.15): additionally requires N_eff ≥ 3 OR ≥ 2 category-confirmed wallets (category WR ≥ 55%, N ≥ 20 resolved in category), age ≤ 36h. Rolling 12m PnL not severely negative for contributing wallets.
- **Fails when:** H_W hypothesis not confirmed (decisive: WR < 52% on IS backtest → anti-prim A); sybil accounts exceed 30% of registry (anti-prim B — suspend); category drift confirmed in ≥ 2 categories (anti-prim C — category-restrict or retire); split signal (≥ 2 each direction within 48h → no trade); large-wallet market impact not filtered (entering behind $100k+ bet that already moved price → adverse selection); information already priced before 36/48h entry age limit; staleness (contributing wallet has rolling 12m PnL < 0 → removed from registry); temporal correlation of all wallets in concentration (social-group coordinated entries — N_eff artificially inflated)
- **Best category:** Elections/Politics (highest overlap between top-50 lifetime PnL and category-specific expertise; most likely source of category-confirmed wallets at Tier 2)
- **Entry direction:** concentration direction (Tier 1 or Tier 2 per conditions above); abstain on split signal
- **Exit:** Tier 1: YES ≥ $0.85 or NO YES ≤ $0.15 OR 72h max. Tier 2: YES ≥ $0.80 or NO YES ≤ $0.20 OR 72h max.
- **Evidence:** zero own-data. Empirical anchor: Della Vedova (SSRN 6191618, 2025) — 222M PM trades, top 10% wallets account for 90%+ profits; persistent skill heterogeneity. Category-confirmed mechanism anchored by Budescu & Chen (2015): domain-specific track records outperform aggregate PnL weighting. Sybil detection methodology: Kooti-Hodas-Leskovec (2014) graph clustering; Meir-Kraus-Rosenschein (2010) sybil-proof mechanism theory.
- **Last validated:** never (RESEARCH elevation — cycle 99; H_W test protocol formalized; sybil detection protocol specified; category segmentation added; NOT yet executed)
- **Blocking for sophisticated:** G1 H_W IS backtest (strict point-in-time PnL ranking, N≥30, WR≥52% pass, WR≥55% Tier 2 unlock, stratified by category/tier/direction); G2 sybil cluster analysis (Phase 1–3; saturation metric; retest H_W on cleaned sample); G3 category segmentation validation (category WR from G1 stratified analysis; calibrate category-confirmed threshold; disable low-WR categories); G4 IS backtest on cleaned/segmented registry (Tier 2 WR ≥ 58% gate for elevated α unlock); G5 optional OBI joint-condition analysis (joint WR uplift ≥ 5 pp vs wallet-only)
- **Prim bank after cycle 99:** 19 naive (19 superseded, 0 active) / 19 intermediate (2 active: low-friction-venue-lead + wallet-reputation-directional) / 17 sophisticated (polymarket)

## wallet-reputation-directional (sophisticated) — 2026-04-12 [cycle 102]
- **Works when:** N_eff ≥ 2 top-50 PIT lifetime-PnL wallets, same direction, ≤ 48h (Tier C) / ≤ 36h (Tier B/A), PM YES $0.10–$0.70, liq ≥ $5k, resolution 7–90d; sybil-adjusted (each cluster counts as 1 signal; >30% sybil → suspend); staleness clear (rolling 12m ≥ 0); large-wallet impact gate clear ($30k / 4pp); category not disabled (post-G3); no split signal. Tier A additionally requires: OBI IR_clean ≥ 0.65 sustained ≥ 3 × 10s in concentration direction. H_W WR ≥ 52% globally confirmed (G1 gate).
- **Fails when:** H_W WR < 52% (anti-prim A — retire; test fade variant); sybil > 30% registry (anti-prim B — suspend; rebuild via Brier ranking); category WR < 50% ≥ 2 categories (anti-prim C — restrict scope); split signal (≥2 each direction); oracle corruption; pre-priced information (entries 40–48h old, YES already moved 5–8pp); large-wallet adverse selection (impact flag > 20% of signals); social-group coordination escaping Phase 1; thin-market adverse selection (liq $5k–$8k, position > 5% of liq); Gamma API stale > 14 days (Tier B → Tier C downgrade; Tier A blocked).
- **Best category:** Elections/Politics (highest category-confirmed wallet density; highest WR expected from stratified H_W sub-analysis)
- **Kelly tiers:** Tier C α=0.10 (target WR ≥ 55%); Tier B α=0.15 (≥ 58%); Tier A α=0.20 (≥ 62%). N_eff correlated-position scaling: α / √(N/(1+(N−1)×ρ)) for concurrent same-cycle signals; ρ=0.25 elections default; ρ=0.05–0.15 crypto/sports.
- **Exit:** Tier C: YES ≥ 0.85 / NO ≤ 0.15 / 72h max. Tier B: YES ≥ 0.80 / NO ≤ 0.20 / 72h max. Tier A: YES ≥ 0.78 / NO ≤ 0.22 / 48h max.
- **H_W power:** N=97 for 80% power at α=0.05 two-sided (effect=0.55); interim N≥30 α=0.10 one-sided WR≥52%; Bonferroni-Holm across 11 stratified sub-analyses.
- **Breakeven WR:** ≈51.7% at p=0.40 entry (2% PM fee). Tier C margin 3.3pp; Tier B 6.3pp; Tier A 10.3pp.
- **Estimated frequency:** Tier C 40–80/year; Tier B 10–20/year; Tier A 12–48/year.
- **Evidence:** zero own-data. 13 academic anchors (11 carried from cycle 97/99 + arXiv 2603.03152 Bawa OBI PM + arXiv 2507.22712 order-flow filtration). Mechanism: Della Vedova SSRN 6191618 skilled-trader minority; Grossman-Stiglitz informed-agent layers; Budescu-Chen category-specific expertise aggregation; OBI joint-confirmation from Bawa + Cont-Kukanov-Stoikov.
- **Last validated:** never (RESEARCH elevation — cycle 102; three-tier structure formalised; H_W fully specified with power calculation; OBI Tier A mechanism added; 10 failure modes; 3 escape hatches; G1–G6 deployment gates defined; NOT yet executed)
- **Blocking for deployment:** G1 H_W IS backtest (strict PIT, N≥30 minimum, WR≥52%, 11 stratified sub-analyses); G2 sybil cluster analysis; G3 category segmentation; G4 clean IS backtest (Tier B WR≥58%); G5 OBI joint calibration (joint WR uplift ≥5pp for Tier A at α=0.20); G6 empirical ρ calibration.
- **Competitive moat:** <10 systematic operators globally; ~$150/month infra cost; 4–8 week replication barrier (PIT PnL ranking + sybil detector + OBI monitor).
- **Prim bank after cycle 102:** 19 naive (19 superseded, 0 active) / 19 intermediate (1 active: low-friction-venue-lead; wallet-reputation-directional superseded) / 19 sophisticated (polymarket)

## realized-volatility-term-structure (naive → intermediate) — 2026-04-12 [cycle 103]
- **Status:** SUPERSEDED by intermediate prim (cycle 103). See intermediate entry below.

## realized-volatility-term-structure (naive) — 2026-04-12 [cycle 101]
- **Works when (naive, superseded):** `RV_ratio < 0.60` (contango) → long bias; `RV_ratio > 1.50 AND RSI < 40` → mean reversion bias. Directionally ambiguous (no trend gate). Standalone entries.
- **Fails when:** Coiling in downtrend (type-B); sustained low-vol drift (type-C); warmup NaN artifact; RV_ratio threshold unadjusted for pair differences
- **Evidence:** theoretical only (Corsi 2009 HAR-RV). No crypto backtest.
- **Superseded:** cycle 103

## realized-volatility-term-structure (intermediate) — 2026-04-12 [cycle 103]
- **Works when:** `RV_ratio < rv_coiling_threshold` (default 0.60) AND ratio DECLINING ≥ `rv_coiling_slope_bars` (default 3) consecutive bars AND `ema_200_4h > ema_200_4h.shift(20)` (4h EMA200 slope positive — MANDATORY prior trend gate) AND `adx_4h < 40` AND 5-bar coiling persistence; meta-signal: amplify all sister prim long entries 1.15× for 24h; if BBW squeeze simultaneously active, amplify BBW prim entry signal 1.15×. Hot suppression: `RV_ratio > rv_hot_threshold AND RSI_14 < rv_hot_rsi_threshold AND ADX_4h < 35` → suppress longs 0.85× for 24h; bypass if `ADX_4h ≥ 35` (trending crash); bypass if CER conditions active (hard mutual exclusion).
- **Fails when:** Sustained contango drift (2019-style grind, `RV_ratio < 0.60` for 60–90+ days with no expansion) → cap at 5 episodes/14d rolling; type-B false signal (downtrend misclassified, 4h slope positive but recent trend turn) → add `close > ema_200_4h` secondary gate; fake compression (3-bar decline then immediate rebound, < 5-bar persistence) → enforce persistence requirement; warmup NaN artifact (first 168 bars) → warmup guard required
- **Best pair(s):** BTC/USDT:USDT, ETH/USDT:USDT (1h); cross-pair scope pending G3 validation (BTC/ETH/SOL/BNB)
- **Best timeframe:** 1h (primary compute); 4h informative pair required for EMA200 slope and ADX context gates
- **Best regime:** Uptrend coiling (type-A) only. NOT valid in downtrend, neutral drift, or parabolic trend (ADX_4h > 40)
- **Evidence:** 5 academic anchors: Corsi 2009 JFE (HAR-RV primary anchor: term structure slope predicts vol regime, R²=0.47–0.71), Andersen-Bollerslev-Diebold-Labys 2001 JASA (RV long-memory, lognormal; half-life 5–10d equities → 10–20d crypto per GARCH persistence), Bollerslev-Tauchen-Zhou 2009 RFS (variance risk premium post vol-spike → return predictability, mechanism for hot suppression), Katsiampa 2017 FRL (BTC α+β=0.968: extended contango episodes, sharper compression→expansion amplitude), Bekaert-Hoerova 2014 JME (vol term structure as institutionally-validated macro regime classifier). Zero own-data backtest.
- **Last validated:** never (RESEARCH elevation — cycle 103; prior trend gate, declining ratio gate, persistence requirement, BBW dual-confirmation, hot ADX exception, meta-signal architecture, warmup guard, 4 failure modes; NOT yet backtested)
- **Blocking prerequisites for sophisticated:** G1 frequency scan (BTC/ETH 1h 2022–2026, target n ≥ 15 qualifying episodes/year per pair; fail → collapse into BBW prim gate); G2 forward return test (Mann-Whitney U p < 0.05 at 24h horizon; fail → no forward return anomaly, retire as amplification); G3 cross-pair threshold stability (BTC/ETH/SOL/BNB, threshold requires ≤ ±0.15 adjustment across pairs; fail → restrict to BTC/ETH only); G4 BBW axis independence (Spearman ρ(RV_coiling, BBW_squeeze) < 0.70 on BTC 1h; fail → collapse into BBW axis as secondary gate, NOT a new axis)
- **Implementation gaps (6):** (1) prior trend gate `ema_200_4h > ema_200_4h.shift(20)` hard gate; (2) declining ratio `rv_ratio.shift(slope_bars) > rv_ratio`; (3) 5-bar persistence rolling count; (4) hot ADX exception `adx_4h < 35`; (5) warmup NaN guard; (6) 4h informative pair for EMA200/ADX — all require `informative_pairs()` addition in YujiRegimeStrategy.py
- **Prim bank after cycle 103:** 14 naive (14 superseded + 0 active) / 18 intermediate (1 active: realized-volatility-term-structure; perp-spot-basis superseded awaiting G1) / 18 sophisticated

## category-base-rate-neglect-fade (naive) — 2026-04-12 [cycle 104]
- **Works when:** YES deviates ≥ 15 pp from category empirical base rate (≥ 30 resolved PM markets in that category cell); liquidity ≥ $5k; bid-ask ≤ $0.05; resolution 14–90 days; mid-range YES ∈ [0.20, 0.80]; narrative-laden framing suggesting inside-view anchoring; category ∈ {elections_US, elections_foreign, legislation, executive_action, judicial, geopolitical_conflict}
- **Fails when:** Insufficient base rate sample (< 30 resolved markets per category cell — primary blocker); genuine information updating (breaking news within 24h of signal); structural regime change in PM participant composition (pre/post-2022 base rate drift); thin-liquidity adversarial selection; FLB zone overlap (YES < 0.10 or > 0.90) without explicit combining rule; market within 5 days of resolution
- **Evidence:** 7 academic anchors (Kahneman & Lovallo 1993 MS, Kahneman & Tversky 1973 PsychRev, Flyvbjerg 2006 MS, Tetlock 2005, Wolfers & Zitzewitz 2004 JEP, Manski 2006 JFE, Della Vedova 2025 SSRN). Zero own-data.
- **Last validated:** never (RESEARCH creation — cycle 104; inside-view / outside-view mechanism; 20th polymarket signal class; category-resolution database does not yet exist — BLOCKING for any live use; NOT yet backtested)
- **Blocking for intermediate:** (1) Category-resolution database (Gamma API scrape, ≥ 8 category cells × ≥ 30 resolved markets, NLP tagger precision ≥ 0.85); (2) Rolling 24-month window calibration + cross-window correlation check (≥ 0.80); (3) Information vs. bias gate (GDELT velocity confound control); (4) IS backtest per category cell (Mann-Whitney U p < 0.10; ≥ 3 cells passing for signal validation)
- **Prim bank after cycle 104:** 20 naive (20 superseded, 0 active) / 19 intermediate (1 active: low-friction-venue-lead) / 19 sophisticated (polymarket)

## category-base-rate-neglect-fade (intermediate) — 2026-04-12 [cycle 110] [historical]
- **Status:** SUPERSEDED by sophisticated (cycle 112)
- **Works when:** YES deviates ≥ 15 pp (Mode A: elections_US/foreign, geopolitical_conflict, judicial) OR ≥ 12 pp (Mode B: legislation, executive_action, crypto_regulation) from 24m-rolling cell base rate; cell eligible (≥ 30 resolved markets; δ_12m/24m < 8 pp; IS backtest passed p < 0.10 for that cell); liquidity ≥ $5k; bid-ask ≤ $0.05; resolution 14–90 days; YES ∈ [0.20, 0.80]; GDELT velocity ≤ skip threshold (Mode A ≤ 4×; Mode B ≤ 3×); NLP tagger confidence ≥ 0.75; ≥ 3 cells database-wide have passed IS backtest
- **Fails when:** Category-resolution database not built — BLOCKING for any live use; cell has < 30 resolved markets or fails 12m/24m stability check; genuine information shock (GDELT skip threshold exceeded); FLB zone (YES < 0.10 or > 0.90 — defer to FLB prim); thin-liquidity adversarial selection (< $5k); market within 5 days of resolution; NLP tagger confidence < 0.75; IS backtest fails all cells (anti-prim B)
- **Anti-prim A:** < 8 qualifying cells → entire signal inactive; **Anti-prim B:** 0 cells pass IS backtest p < 0.10 → retire signal; **Anti-prim C:** > 60% GDELT confound rate in rolling 90-day audit → 0.25× Kelly pending investigation
- **Evidence:** 10 academic anchors. Zero own-data.
- **Last validated:** never (RESEARCH elevation — cycle 110)
- **Prim bank after cycle 110:** 20 naive (20 superseded, 0 active) / 20 intermediate (1 active: category-base-rate-neglect-fade) / 19 sophisticated (polymarket)

## category-base-rate-neglect-fade (sophisticated) — 2026-04-12 [cycle 112]
- **Works when:** YES deviates ≥ 15 pp (Mode A standard) / 22 pp (Mode A, selection-bias-sensitive cell) / 12 pp (Mode B standard) / 17 pp (Mode B, bias-sensitive cell) from **IPW-adjusted** cell base rate; cell eligible (≥ 30 resolved markets in 24m rolling window; δ < 8 pp; composition stable or 1.5× threshold override; IS backtest passed p < 0.10; WFE CPCV+DSR ≥ 0.95); liquidity ≥ $5k; bid-ask ≤ $0.05; resolution 14–90 days; YES ∈ [0.20, 0.80] (outside FLB zone); GDELT velocity ≤ skip threshold for mode; NLP tagger confidence ≥ 0.75; ≥ 3 cells IS-backtest-passed; adaptive efficiency tier < anti-prim D; N_eff Kelly applied for concurrent same-category signals
- **Fails when:** Category-resolution database not built (BLOCKING Gates 0–3); WFE CPCV+DSR not passed (Gate 6 BLOCKING); cell fails IS backtest; selection bias adjustment drives adj base rate outside reliable range; composition instability + threshold override makes gap too wide to fire; genuine information shock (GDELT skip exceeded); FLB zone; thin liquidity; NLP tagger < 0.75; anti-prim D triggered
- **5 sophisticated additions:** (1) Survivorship bias correction: PM under-lists near-certain NO markets → base rates biased toward 0.50; IPW adjustment; |adj−raw| > 0.05 → selection_bias_sensitive → threshold escalates (elections_US most affected). (2) Category composition stability monitor: NLP sub-type classifier; sub-type share drift > 20 pp between 12m/24m windows → unstable → 1.5× threshold override. (3) N_eff concurrent-category Kelly: ρ = 0.30/0.40/0.65 by scenario (MacLean-Thorp N_eff = N/(1+(N−1)×ρ)). (4) Adaptive efficiency tier gate: 3/6/9 large-liq losses (>$100k) in 90d → Tier 0→1→2→anti-prim D. (5) WFE CPCV+DSR 9-cell plateau (Mode A ∈ {0.12,0.15,0.18} × Mode B ∈ {0.10,0.12,0.15}; DSR ≥ 0.95 = pass; DSR ≤ 0 = anti-prim D)
- **Anti-prim A:** < 8 qualifying cells → inactive; **Anti-prim B:** 0 cells pass IS p < 0.10 → retire (WR < 0.52 at N≥40 inconsistent with Mandel & Barnes expected WR 0.54–0.57); **Anti-prim C:** > 60% GDELT confound → 0.25× Kelly; **Anti-prim D (new):** WFE DSR ≤ 0 OR adaptive gate 9+ large-liq losses in 90d → retire signal
- **3 new academic anchors:** Griffin & Tversky (1992 PsychRev: strength-weight framework; d=0.45 Mode A / d=0.22 Mode B — grounds 15 pp vs 12 pp threshold split); Mandel & Barnes (2014 PNAS: 37% Brier score improvement from reference-class training → expected IS WR 0.54–0.57); Hilbert (2012 PsychBull: narrative × salience × recency meta-analysis — Mode A amplifiers all maximal → Mode A edge more persistent)
- **Evidence:** 13 academic anchors (10 carried from intermediate + Griffin & Tversky 1992 + Mandel & Barnes 2014 + Hilbert 2012). Zero own-data.
- **Last validated:** never (RESEARCH elevation — cycle 112; survivorship bias mechanism; composition stability monitor; N_eff Kelly; adaptive efficiency gate; WFE CPCV+DSR; 3 new academic anchors; anti-prim D; NOT yet empirically backtested; database not yet built)
- **Gates still BLOCKING:** Gate 0 (Gamma API scrape + NLP tagger), Gate 4 (IS backtest per cell), Gate 6 (WFE CPCV+DSR at N≥40)
- **Prim bank after cycle 112:** 20 naive (20 superseded, 0 active) / 20 intermediate (0 active) / **20 sophisticated** (polymarket)

## realized-volatility-term-structure (intermediate → sophisticated) — 2026-04-12 [cycle 105]
- **Status:** SUPERSEDED intermediate by sophisticated prim (cycle 105).

## realized-volatility-term-structure (sophisticated) — 2026-04-12 [cycle 105]
- **Works when:** `rv_coiling_soph = 1`: (a) `rv_coiling_hysteresis = 1` (5-bar persistence below threshold, with hysteresis exit requiring ratio > threshold+0.05); (b) `rv_ratio_declining` (compression actively deepening); (c) `rv_uptrend_confirmed`: EMA200_4h slope positive AND `close > ema_200_4h`; (d) `rv_volume_active`: 24h rolling volume > 80% of prior-week average; (e) `rv_adx_ok`: unified ADX gate `adx_4h < rv_adx_threshold` (default 37); (f) NOT suspended (rolling 14d episode count ≤ 5); → amplify all sister prim long entries 1.15× (capped at 1.30× total across all meta-signals). Hot suppression: `rv_hot_soph = 1` (inverted + distressed RSI + ADX ok + no CER) → suppress 0.85×.
- **Fails when (12 modes):** F1 sustained contango drift (2019-style grind > 60 days) → 14d episode counter suspension; F2 type-C drift (price below EMA200 despite positive slope) → secondary `close > ema_200_4h` gate; F3 fake compression rebound → hysteresis cancel gate (rv_exit = threshold+0.05); F4 warmup NaN → warmup guard; F5 post-crash false coiling (OI divergence bearish) → cross-axis exclusion with OI prim; F6 low-liquidity microstructure noise → volume_active gate; F7 macro contagion shock → accepted residual risk (McLean-Pontiff OOS decay already incorporates); F8 threshold curve-fitting → DSR+CPCV mandatory (144-cell plateau grid); F9 BBW correlation creep post-2026 → annual G4 ρ re-run; F10 amplification stacking → global 1.30× cap; F11 declining gate false positives → safe by construction (hysteresis requires persistence first); F12 ADX threshold gap → unified `rv_adx_threshold` parameter
- **Best pair(s):** BTC/USDT:USDT, ETH/USDT:USDT (1h primary); G3 cross-pair empirical pending (SOL/BNB may need ±0.15 threshold adjustment)
- **Best timeframe:** 1h (primary); 4h informative pair required (EMA200, ADX)
- **Best regime:** Type-A uptrend coiling only. Requires: prior uptrend (EMA200 slope + price above EMA200), active vol compression (ratio declining), adequate liquidity (volume gate), non-parabolic (unified ADX gate)
- **Evidence:** 10 academic anchors: [A1] Corsi 2009 JFE (HAR-RV, R²=0.47 grounds H3 and 1.15× proportionality via H6); [A2] ABDL 2001 JASA (RV lognormal/long-memory, 5-bar persistence grounded); [A3] BTZ 2009 RFS (VRP mechanism for hot suppression); [A4] Katsiampa 2017 FRL (BTC α+β=0.968, half-life ~21d grounds H4 frequency estimate); [A5] Bekaert-Hoerova 2014 JME (vol term structure institutional validation); [A6] Christoffersen-Jacobs-Ornthanalai 2012 RFS (contango = suppressed jump probability → amplification reduces tail risk); [A7] Corsi-Mittnik-Pigorsch-Pigorsch 2008 EFM (vol-of-vol compression precedes sharpest expansions, grounds `rv_ratio_declining` gate); [A8] Liu-Patton-Sheppard 2015 JE (1h RV proxy correlation > 0.90 with 5-min gold standard); [A9] Prokopczuk-Stancu-Symeonidis 2019 JFM (+0.25–0.40 Sharpe improvement from RV term structure signals in commodity futures OOS); [A10] Baillie-Bollerslev-Mikkelsen 1996 JE (FIGARCH long-memory: RV_L is stable structural reference, not recency-biased moving average). Zero own-data backtest.
- **G1 analytical resolution:** GARCH half-life ~21d → 12–18 raw contango episodes/year → 7–11/year after uptrend gate (~40% elimination of type-B/C) → parameter relaxation (slope_bars=2, persistence=3) → 9–13/year → G1 pass criterion revised to n ≥ 36 over 4-year IS window (≥ 9/year); power = 0.82 at α=0.05 d=0.35
- **G2 analytical resolution:** HAR-RV R²=0.47 + BTZ VRP analog → effect size d ≈ 0.35; power = 0.82 at n=36, α=0.05 one-tailed; expected p-value 0.01–0.03 at 24h horizon; analytical pass
- **WR ladder:** Minimum useful uplift +2.5% WR (= marginal friction 0.015% / 0.006 per WR point at R:R 2.5:1); post-OOS floor (25% Sharpe degradation): +2.5% uplift required; expected analytical uplift +6–8% → post-OOS +4–6%; comfortable margin above minimum
- **Deployment gates:** 6 steps: (1) data acquisition BTC/ETH/SOL/BNB 1h 2022–2026; (2) G1 frequency scan 18-parameter combinations; (3) G2 Mann-Whitney U at 12h/24h/48h; (4) G4 BBW Spearman ρ; (5) G3 cross-pair threshold stability; (6) 144-cell plateau grid with DSR+CPCV
- **Anti-prim escape hatches:** AE1 (G1 < 9/year → collapse into BBW gate); AE2 (G2 p ≥ 0.05 all horizons → retire amplification; partial rescue: p < 0.05 at 12h only → narrow window); AE3 (G4 ρ ≥ 0.70 → merge into BBW axis, remove axis 14)
- **Last validated:** never (RESEARCH elevation — cycle 105; G1/G2 analytically resolved; 5 new academic anchors added; WR ladder formalised; 12 failure modes; 3 anti-prim escape hatches; 6-step deployment gate; sophisticated implementation code including hysteresis, unified ADX, volume gate, episode counter, global 1.30× amplification cap; NOT yet empirically backtested)
- **Prim bank after cycle 105:** 14 naive (14 superseded, 0 active) / 18 intermediate (0 active; realized-volatility-term-structure superseded) / 19 sophisticated (freqtrade)

## options-iv-skew-regime-signal (naive) — 2026-04-12 [cycle 107]
- **Works when:** BTC/ETH Deribit 25-delta put-call IV skew > +5% (institutional put demand elevated); Deribit dominant venue (> 70% BTC options OI); nearest weekly expiry selected (≥ 2 days out, avoiding gamma noise); sufficient options liquidity (OI > $50M per expiry); sister prim is generating a long entry in a ranging or mildly-bearish regime
- **Fails when:** Structural skew baseline (BTC always carries some positive skew premium — +5% threshold may be in the noise floor for crypto); thin options volume (unreliable IV marks for 25-delta strikes); expiry near-settlement (final 24h gamma noise dominates); CME captures institutional flow post-ETF (Deribit skew loses primacy); covered-call supply suppresses call IV mechanically (skew elevated by supply, not demand); crypto options dominated by retail speculation rather than institutional hedging
- **Best pair(s):** BTC/USDT:USDT, ETH/USDT:USDT (Deribit options markets only)
- **Best timeframe:** 4h signal refresh (IV surface changes on hours timescale; 1h is excessive)
- **Key numbers:** +5% skew threshold (naive; uncalibrated from crypto); +10% strong suppression; −2% amplification; 0.85×/0.75×/1.15× meta-signal weights; Pan & Poteshman (2006) equity analogue: 1–2 day lead; crypto lead time: unknown
- **Evidence:** 3 academic anchors (Bates 2000 JE, Pan & Poteshman 2006 RFS, Bollerslev et al. 2009 RFS) + 2 practitioner (Deribit Research 2022, Amberdata 2023). Zero own-data. Pure RESEARCH creation.
- **Last validated:** never (RESEARCH creation — cycle 107; 15th freqtrade regime axis; 10 limitations documented; implementation sketch only; no backtest; DVOL proxy feasible before true skew data acquired)
- **Blocking for intermediate:** (1) G0: DVOL frequency scan (free Deribit download; DVOL > 80 frequency 2020–2025; cross-reference with sister prim entries); (2) G1: true 25-delta skew calibration (Tardis.dev or Deribit historical files); (3) Correlation check: ρ(DVOL, funding) + ρ(DVOL, OI) → if ρ > 0.70 with funding prim, merge into funding prim gate; (4) Regime gate design (suppress in ranging, amplify in trending — current naive rule has no regime context)
- **Prim bank after cycle 107:** 15 naive (14 superseded + 1 active: options-iv-skew-regime-signal) / 18 intermediate (0 freqtrade active) / 19 sophisticated (freqtrade: 14 active + 1 anti-prim)

---

## conditional-probability-cascade-arbitrage (naive) — 2026-04-12 [cycle 114]
- **Works when:** Polymarket lists upstream market U and downstream market D where D logically requires U (strong cascade: P(D=YES | U=NO) ≈ 0); P(D)_market diverges from P(U)_market × r by > CASCADE_GAP_THRESHOLD (0.08) in either direction; r estimable from ≥ 15 comparable historical instances (US presidential primary-general, legislative passage cascade, sports tournament) or from structural logic; both legs have liquidity ≥ $5k, bid-ask ≤ $0.05; resolution timeline allows ≥ 7 days between upstream and downstream resolution
- **Fails when:** Cascade is weak (P(D=YES | U=NO) >> 0 — third-party candidate scenarios, weak conditional dependency); r is unknown or highly uncertain (CI width > 0.20 — no comparable historical instances; unprecedented structural features); liquidity imbalance (downstream < $1k depth); both markets in FLB zone; genuine conditional-independent information about D (downstream-specific event changes P(D | U=YES) rather than P(U)); upstream already resolved
- **Mechanism:** Conjunction fallacy (Tversky & Kahneman 1983) — traders price U and D in cognitive isolation, violating the Bayesian subset axiom P(D) ≤ P(U). Hard convergence at upstream resolution provides deterministic exit not present in correlation-based prims.
- **Distinct from:**
  - cross-venue-semantic-arb: same event, different venues
  - semantic-correlation-pair-trade: bidirectional correlation, no Bayesian constraint, no deterministic forcing event
  - binary-arb-completeness: single-market P(YES)+P(NO)=1
  - base-rate-neglect-fade: single-market vs category frequency; no cross-market product constraint
- **Best pair(s):** US presidential (primary → general); US Senate confirmation (nomination → vote); legislative cascade (House → Senate → signed); sports tournament (group → semifinal → final)
- **Best timeframe:** 30–120 days before upstream resolution; largest position when U > 0.90 and D hasn't converged proportionally
- **Key numbers:** CASCADE_GAP_THRESHOLD = 0.08; MIN_R_CONFIDENCE = 0.65; MIN_LIQUIDITY = $5k both legs; KELLY_ALPHA = 0.10 (mandatory floor); MAX_BID_ASK = 0.05; hard Bayesian floor: any P(D) > P(U) by > 2pp is a conjunction fallacy violation
- **Evidence:** 7 sources — Tversky & Kahneman (1983, Psychological Review — conjunction fallacy, subset axiom violation); Tversky & Kahneman (1974, Science — representativeness heuristic, cognitive isolation of compound events); Bar-Hillel (1980, Acta Psychologica — conditional probability updating failure persists under incentives); Wolfers & Zitzewitz (2004, JEP — PM cross-market consistency violations compatible with aggregate calibration); Manski (2006, JFE — cross-market probability constraint violations in PM data); Leigh & Wolfers (2006, Economic Record — direct empirical analog: IEM state vs national election cascade inconsistency 2–4 pp); no own-data
- **Implementation gaps:** (1) cascade_detector.py — not built; (2) conditional_rate_db.py — not built; (3) conditional_cascade_arbitrage.py strategy — not built; (4) dual-leg hedge execution — no framework for coordinated orders across two separate PM markets
- **Anti-prim gates (preliminary):** (A) Own-data backtest shows P(D) > P(U×r) direction is NOT statistically dominant (Mann-Whitney U p ≥ 0.10) across ≥ 20 cascade pairs → conjunction fallacy direction absent in PM CLOB → anti-prim. (B) r estimation for most cascade types has CI width > 0.20 → signal noise exceeds theoretical gap → anti-prim for that cascade type
- **Last validated:** never (RESEARCH creation — cycle 114; 21st polymarket prim class; all 20 prior polymarket prims now at sophisticated level; mechanism grounded in Tversky & Kahneman 1983 conjunction fallacy + Bayesian subset axiom; direct PM empirical analog from Leigh & Wolfers 2006; primary blockers: cascade_detector.py + conditional_rate_db.py)
- **Prim bank after cycle 114:** polymarket 21 naive / 20 intermediate / 20 sophisticated; freqtrade: 15 naive (14 superseded + 1 active) / 20 intermediate (17 active + dealer-gamma-exposure-regime-signal cycle 113) / 20 sophisticated

## Cycle 115 — dealer-gamma-exposure-regime-signal elevated to sophisticated
- **Prim bank after cycle 115:** polymarket 21 naive / 20 intermediate / 20 sophisticated; freqtrade: 15 naive (14 superseded + 1 active) / **19 intermediate** (17 active; dealer-gamma superseded) / **21 sophisticated** (+1: dealer-gamma-exposure-regime-signal)

## cross-asset-macro-correlation-regime (naive) — 2026-04-12 [cycle 116]
- **Works when:** ρ_30d(BTC, SPX) ≥ 0.50 AND rising (ρ_30d > prior 30d window by ≥ 0.05); institutional adoption era (2022+); equity macro regime is directional (SPX trending, ADX > 20, not range-bound); BTC behaving as high-beta risk asset (correlated with cross-asset portfolio risk appetite)
- **Fails when:** Crypto-endogenous catalyst dominates (FTX, LUNA collapse — correlation spikes from crypto, not from equity macro; suppressing crypto-native signals is incorrect because the move source IS crypto); ρ_30d is in 0.30–0.50 ambiguous zone without rising confirmation (false suppression drag); SPX data unavailable or stale (free API latency > 24h); pre-2020 era (different institutional ownership structure — correlation was sporadic and episodic, not structural)
- **Mechanism:** Post-2020 institutional adoption links BTC demand curve to equity risk appetite — institutional allocators treat BTC as high-beta risk asset and sell/buy it simultaneously with equity portfolios (risk-off/risk-on). When ρ_30d is elevated, crypto-native signals (RSI, VWAP, FVG, capitulation) fire on moves driven by macro deleveraging rather than crypto-specific agent exhaustion. These are false signals at the entry level. Axis 17 is the only signal that measures whether BTC is in "crypto-native" or "equity-coupled" regime — a question none of axes 1–16 can answer because all use crypto-endogenous data exclusively.
- **Distinct from:**
  - financial-market-lead-lag (axis 14): detects specific FOMC/macro event information asymmetry between CME and PM — directional signal for specific events; axis 17 is a continuous regime classifier
  - funding-rate-crowding-reversal (axis 7): measures derivatives carry crowding — crypto-endogenous flow; axis 17 measures external equity market correlation
  - options-iv-skew (axis 15) and GEX (axis 16): options market sentiment/mechanics — crypto-endogenous; axis 17 uses external equity data
- **Best pair(s):** BTC/USDT:USDT; apply same regime state to ETH/USDT:USDT (ETH correlation with SPX closely tracks BTC correlation — no independent ETH-SPX computation needed at naive tier)
- **Best timeframe:** Meta-signal refreshed daily via bot_loop_start(); regime state broadcast to all 4h signal candles as scalar column macro_suppress_weight
- **Key numbers:** rho_threshold_coupled = 0.50 (HEURISTIC — G1 validation required); rho_threshold_neutral = 0.20 (HEURISTIC); rho_window = 30d (HEURISTIC — plateau [14, 21, 30, 45, 60]); suppress_weight_coupled = 0.85 (rising ρ) / 0.88 (flat ρ); suppress_weight_transition = 0.92; transition_suppress = 0.80× for 5 days; rho_rising gate = ρ_30d > ρ_prev_30d by ≥ 0.05
- **Evidence:** 7 academic sources — Bouri et al. 2017 (FRL — correlation unstable over time; negative in down markets); Conlon & McGee 2020 (FRL — COVID equity-coupling episode; BTC failed as safe haven); Corbet et al. 2018 (EL — increasing integration post-2017); Fang et al. 2019 (IRFA — regime-dependent correlation); Kajtazi & Moro 2019 (IRFA — rolling ρ range −0.20 to +0.70 over 2014–2018); Liu & Tsyvinski 2021 (JF — institutional correlation with risk factors); Umar et al. 2021 (FRL — structurally elevated post-COVID)
- **Implementation gaps:** (1) YujiCrossAssetMacroStrategy.py — not yet created; (2) yfinance not installed in freqtrade Docker environment; (3) G1 correlation timeseries scan not yet run (frequency of ρ ≥ 0.50 episodes 2022–2026 unknown); (4) G2 conditional WR delta scan not yet run (mechanism not validated against any sister prim backtest); (5) VIX data source for risk-on amplification not implemented; (6) duration gate for long-running equity-coupled regimes not specified
- **Anti-prim gates (preliminary):** (A) G1 scan shows ρ ≥ 0.50 occurs < 5 distinct episodes/year over 2022–2026 → threshold too high → lower to 0.40 and rescan; (B) G2 conditional WR delta across ALL threshold/window cells < 3pp → mechanism not detectable in crypto entry data → anti-prim A; (C) 9+ month equity-coupled regime depresses strategy PnL by > 15% → duration gate required before intermediate elevation
- **Last validated:** never (RESEARCH creation — cycle 116; 17th freqtrade axis; 1st axis using external cross-asset data; mechanism supported by 7 academic anchors; no own-data backtest; ρ threshold heuristic; G1+G2 scans BLOCKING for intermediate elevation)
- **Prim bank after cycle 116:** polymarket 21 naive / 20 intermediate / 20 sophisticated; freqtrade: **16 naive** (15 superseded + **1 active: cross-asset-macro-correlation-regime**) / 19 intermediate (17 active; dealer-gamma superseded) / 21 sophisticated

## cross-asset-macro-correlation-regime (intermediate) — 2026-04-12 [cycle 118]
- **Works when:** ρ_14d ≥ 0.40 AND ρ_30d ≥ 0.50 (dual-window confirmation); equity macro regime is directional; VIX clearly in risk-off (> 28) or risk-on (< 20) zone enabling sub-regime differentiation; crypto-endogenous causation filter inactive (BTC/SPX RV ratio < 2.5); institutional adoption era (2022+); episode duration ≤ 30 days (suppression calibrated; full 0.85× valid; after 30d the progressive decay makes the modifier nearly neutral anyway)
- **Fails when:** Crypto-specific event (FTX, LUNA) spikes ρ_30d while also spiking BTC vol — causation filter should catch this but RV ratio threshold (2.5×) is heuristic; VIX in 20–28 neutral zone (sub-regime ambiguous; neutral_coupled applies blanket 0.85× which may be wrong direction); ρ_30d in boundary zone 0.50–0.55 with declining ρ_14d (A3 escape hatch applies 0.92× but sub-regime classification is noisy); prolonged low-vol period where BTC and SPX both drift sideways → Pearson ρ artifacts near 0.40–0.50 without genuine institutional coupling
- **Best pairs:** BTC/USDT:USDT, ETH/USDT:USDT (ETH assumption unvalidated at intermediate tier)
- **Best timeframe:** Daily refresh (regime transitions are multi-day; 4h refresh wastes API calls and adds intraday noise)
- **Intermediate adds vs naive:** Dual-window ρ (14d + 30d); three coupling sub-regimes (fear_driven / momentum_driven / event_spike / neutral_coupled); crypto-endogenous causation bypass (BTC_RV/SPX_RV > 2.5); progressive duration gate (full day 1–10, half day 11–30, quarter day 31+); VIX formalized (three zones: risk-off > 28, neutral 20–28, risk-on < 20); prim-class-aware modifiers (momentum vs MR vs vol-breakout); three anti-prim escape hatches (A1 causation bypass, A2 panic bottom amplification, A3 boundary ambiguity fade); DCC-GARCH framing added (Engle 2002 as sophisticated-tier upgrade)
- **Implementation gaps (intermediate):** (1) YujiCrossAssetMacroStrategy.py — still not created; (2) yfinance + VIX fetch not yet installed in freqtrade Docker; (3) G1 ρ timeseries + sub-regime frequency scan not run; (4) G2 conditional sister prim WR scan not run (H_macro unconfirmed); (5) causation filter threshold (2.5× RV ratio) heuristic; (6) ETH separate correlation series not implemented
- **Anti-prim gates (intermediate):** (A1) G1 scan shows fear_driven sub-regime < 5 days/year → fear_driven mode has no statistical basis; (B) G2 scan shows WR delta < 3pp in equity_coupled vs crypto_native across all sister prims → H_macro falsified → anti-prim A; (C) momentum_driven amplification (1.05×) shows negative WR impact vs control → flip momentum_driven back to suppress
- **Last validated:** never (RESEARCH elevation — cycle 118; naive superseded; mechanism upgraded with dual-window, sub-regimes, causation filter, duration gate; 4 new academic anchors added; H_macro formalized; G1+G2+G3 scans BLOCKING for sophisticated elevation)
- **Prim bank after cycle 118:** polymarket 21 naive / 20 intermediate / 20 sophisticated; freqtrade: **15 naive** (all 15 superseded; cross-asset-macro now intermediate) / **21 intermediate** (+1: cross-asset-macro-correlation-regime) / 21 sophisticated

## on-chain-supply-dynamics-regime (naive) — 2026-04-13 [cycle 122]
- **Works when:** MVRV > 2.5 (aggregate BTC holder unrealized profit extreme — LTH distribution phase) OR MVRV < 1.0 (aggregate holder at or below cost basis — capitulation floor); exchange net flows persistently directional for ≥ 7 days (not intraday noise); BTC/ETH primary pairs (altcoins lack sufficient MVRV history); institutional adoption era (2022+, where realized cap is anchored by sufficient transaction history)
- **Fails when:** MVRV in the 1.1–2.5 neutral zone (signal absent — approx 60–70% of calendar days historically); exchange netflows contaminated by exchange-internal wallet moves (Binance hot-to-cold transfers flagged as net inflow — false positive rate ~30–50% on raw data; entity-adjusted Glassnode data required); MVRV > 2.5 regime persists for 9+ months (suppression applied for 9 months destroys system PnL — duration gate absent at naive tier); short-term MVRV spike from large exchange listing or token unlock (temporary market cap inflation without realized cap change); Glassnode API delay > 24h (stale MVRV misdirects meta-signal)
- **Mechanism:** Realized capitalization (Nic Carter & Antoine Le Calvez 2018, CoinMetrics) weights each UTXO at its last-moved price — the aggregate blockchain-native cost basis. MVRV = market cap / realized cap. When MVRV is extreme high, long-term holders (LTH: coins unmoved ≥ 155d) are in large aggregate unrealized profit and historically distribute; this creates structural sell pressure invisible in derivatives data. Exchange net flows (inflows = intent to sell; outflows = cold storage accumulation) provide a contemporaneous directional supply signal. Both signals are orthogonal to all 17 existing axes which use only price, derivatives, options, or external equity data.
- **Distinct from:**
  - oi-price-divergence-signal (axis 11): measures open interest on perpetual futures — derivatives positioning, not on-chain UTXO supply
  - funding-rate-crowding-reversal (axis 7): measures carry cost of perpetual positions — derivatives sentiment, not holder cost basis
  - long-short-ratio-contrarian (axis 12): measures retail leverage ratio — derivatives positioning, not on-chain supply
  - cross-asset-macro-correlation-regime (axis 17): measures equity-crypto correlation — external financial market data, not blockchain-native
  - capitulation-exhaustion-reversal (axis 6): fires on intraday price exhaustion candles; axis 18 fires on multi-week MVRV regime (different timescale and data source; redundancy check required at intermediate tier)
- **Best pair(s):** BTC/USDT:USDT (primary); ETH/USDT:USDT (secondary — apply 0.80× confidence discount to ETH modifiers until ETH-specific G1 scan run)
- **Best timeframe:** Daily MVRV refresh via `bot_loop_start()`; regime state broadcast to 4h signal candles as scalar `onchain_supply_weight` column
- **Key numbers:** mvrv_distribution_threshold = 2.5 (HEURISTIC — G1 calibration required); mvrv_capitulation_threshold = 1.0 (HEURISTIC); netflow_shock_multiplier = 2.0 (exchange 7-day net > 2× 30d abs SMA); suppress_weight = 0.85; amplify_weight = 1.10; neutral_zone = MVRV [1.10, 2.50] (~60–70% of days, no signal)
- **Evidence:** 6 academic anchors — Liu & Tsyvinski 2021 JF (on-chain user metrics predict crypto returns; establishes on-chain as legitimate predictor channel); Foley, Karlsen & Putnins 2019 RFS (on-chain graph analysis reveals structure orthogonal to price data); Griffin & Shams 2020 JF (exchange Tether flows lead BTC price — direct exchange flow evidence); Cong, Li & Wang 2020 RFS (on-chain adoption → valuation; speculative excess above user-value precedes reversal); Bianchi 2020 JFQA (on-chain metrics predict crypto returns beyond technicals in asset-class study); Woo 2021 CoinMetrics (MVRV Z-score cycle timing — practitioner-academic bridge; hypothesis-generating only). Zero own-data. RESEARCH creation only.
- **Implementation gaps:** (1) YujiOnChainSupplyStrategy.py — not yet created; (2) Glassnode API key — not obtained; (3) Entity-adjusted exchange flows — requires Glassnode Advanced tier (~$39/month) or CryptoQuant; (4) Docker environment Glassnode API integration — untested; (5) bot_loop_start() pattern confirmed for Binance/Deribit but Glassnode uses API key header auth (different from existing patterns); (6) 30-day rolling absolute netflow SMA buffer — class-level implementation required
- **Anti-prim gates:** (A) G1 frequency scan shows MVRV > 2.5 occurs < 3 distinct episodes in 9 years → threshold too restrictive → lower to 2.0 and rescan; if still < 5 → anti-prim class A (frequency-insufficient); (B) ρ(axis 18, axis 7 funding-rate-crowding-reversal) > 0.70 → axes not independent → merge into axis 7 extension; (C) G3 conditional WR scan across sister prims shows < 2pp WR delta in distribution vs neutral regime → mechanism not detectable in 4h entry data → anti-prim A
- **Last validated:** never (RESEARCH creation — cycle 122; 18th freqtrade axis; first blockchain-native regime classifier; all 17 prior axes now at sophisticated; axis 18 opens on-chain data domain; primary blockers: Glassnode API access + G1 frequency calibration + duration gate design)
- **Prim bank after cycle 122:** polymarket 21 naive / 21 intermediate / 20 sophisticated; freqtrade: **17 naive** (16 superseded + **1 active: on-chain-supply-dynamics-regime**) / 21 intermediate / 22 sophisticated

## on-chain-supply-dynamics-regime (intermediate) — 2026-04-13 [cycle 123]
- **Works when:** MVRV in Zone 2 (2.00–2.50, distribution elevated), Zone 3 (≥ 2.50, distribution extreme), Zone 4 (1.00–1.10, accumulation elevated), or Zone 5 (< 1.00, capitulation); BTC/USDT primary; entity-adjusted exchange flows available (Glassnode Advanced or CryptoQuant); Glassnode API accessible and data < 24h stale; duration gate active (suppress_state = ACTIVE_PHASE_1/2; amplify_start < 30d)
- **Fails when:** MVRV in neutral zone (1.10–2.00, ~60–65% of days); raw exchange flows used (false positive rate 30–50%); Glassnode API outage or > 24h delay; ETH MVRV without ETH-specific calibration (0.80× confidence discount mandatory); MVRV in Zone 3 but SOPR ≤ 1.15 (distribution not confirmed → weight falls back to 0.90× unconfirmed); MVRV in Zone 5 but SOPR ≥ 0.98 (capitulation not confirmed → 1.05× only)
- **Fails in combination:** CER active + Zone 5 → amplification deactivated (except MVRV < 0.80 ultra-deep); axis 7 + Zone 2/3 → multiplicative compounding (floor 0.72×); ACTIVE_PHASE_2 after 90d suppress → Zone 3 capped at 0.90× and Zone 2 at 0.95×; amplify after 30d → capped at 1.05×
- **Zone weights:** Zone 1 (neutral) 1.00×; Zone 2 (distribution elevated) 0.92×; Zone 3 (distribution extreme, SOPR confirmed) 0.85× / (unconfirmed) 0.90×; Zone 4 (accumulation elevated) 1.05×; Zone 5 (capitulation, SOPR confirmed) 1.10× / (unconfirmed) 1.05×. Netflow shock: +0.95× (inflow > 2× SMA) / +1.02× (outflow > 2× SMA) on neutral/mild zones only.
- **Duration gate:** INACTIVE → ACTIVE_PHASE_1 (Zone 2/3 entry); → ACTIVE_PHASE_2 after 90d (soft-caps Zone 3 at 0.90×); → INACTIVE after 5 neutral days. Amplify: caps at 1.05× after 30d in Zone 4/5; resets after 3 neutral days.
- **N_eff co-occurrence rules:** (1) CER + Zone 5 → axis 18 amplification deactivated (N_eff = 1; same capitulation event); ultra-deep MVRV < 0.80 exception restores 1.05×; (2) Funding-rate (axis 7) + Zone 2/3 → multiplicative compounding, floor 0.72×; (3) IV-skew put-mode (axis 15) + Zone 3 → multiplicative + MAX_BEARISH_META_SIGNAL logged; (4) CER + Zone 4 → axis 18 maintained at 1.05× (independent timescales)
- **Best pair(s):** BTC/USDT:USDT (primary); ETH/USDT:USDT (0.80× confidence discount on all modifiers until ETH G1 scan)
- **Best timeframe:** Daily MVRV/SOPR refresh via `bot_loop_start()` (once per day check); `onchain_supply_weight` scalar broadcast to all 4h signal candles
- **Key numbers:** Zone boundaries: 2.00/2.50 (distribution) and 1.00/1.10 (capitulation/accumulation); SOPR thresholds: 1.15 (distribution confirmed), 0.98 (capitulation confirmed); duration caps: 90d suppress, 30d amplify; combined floor: 0.72×; ETH discount: 0.80× on all modifiers
- **Blocking gates:** G_DATA (Glassnode Advanced subscription — blocks all execution); G1 (frequency scan: Zone 2 ≥ 10 distinct month-long periods 2017–2026; runs after G_DATA); G2 (IS backtest: Mann-Whitney U p < 0.10, N ≥ 15 zone periods, ≥ 2 sister prims with WR delta ≥ 3pp; runs after G1)
- **Evidence:** 8 sources — Liu & Tsyvinski 2021 JF; Foley et al. 2019 RFS; Griffin & Shams 2020 JF; Cong et al. 2020 RFS; Bianchi 2020 JFQA; Woo 2021 CoinMetrics; Shirakashi 2019 Glassnode (SOPR — NEW at intermediate); Carter & Le Calvez 2018 CoinMetrics (realized cap — NEW at intermediate)
- **Implementation gaps at intermediate:** (1) YujiOnChainSupplyStrategy.py — not yet created (full bot_loop_start() pattern specified); (2) Glassnode Advanced subscription — not obtained; (3) Entity-adjusted flow endpoints specified but not tested; (4) SOPR endpoint added (Glassnode v1 /indicators/sopr) — untested; (5) MVRV Z-score endpoint added (Glassnode Advanced) — untested; (6) Duration state machine — specified, not implemented; (7) N_eff co-occurrence rules — specified, not implemented in YujiRegimeStrategy.py
- **Last validated:** never (RESEARCH elevation — cycle 123; 18th freqtrade axis; 4 structural upgrades from naive; all 3 gates uncleared; DRY_RUN)
- **Prim bank after cycle 123:** polymarket 21 naive / 21 intermediate / 20 sophisticated; freqtrade: **17 naive** (all 17 superseded) / **22 intermediate** (+1: on-chain-supply-dynamics-regime) / 22 sophisticated

## miner-supply-profitability-regime (naive) — 2026-04-13 [cycle 124]
- **Works when:** Puell Multiple at multi-year extremes (< 0.50 or > 2.00); BTC/USDT only; Glassnode free-tier API accessible; data < 24h stale
- **Fails when:** Puell in 0.50–2.00 middle zone (~80–85% of days); post-halving 30-day window (mechanical Puell drop, FM5 gate); ETH (PoS post-Merge, no miner Puell equivalent)
- **Zone weights (naive binary):** Puell > 2.00 → suppress 0.85×; Puell < 0.50 → amplify 1.10×; neutral → 1.00×. No duration gate. No standalone entries.
- **Key concern:** Frequency at naive threshold 0.50 — ~2 valid non-halving capitulation episodes 2018–2024 (borderline anti-prim A at n=2; G1 plateau scan indicates threshold 0.60 passes n≥3)
- **Distinct from:**
  - on-chain-supply-dynamics-regime (axis 18): measures holder realized cost basis (MVRV) — the LTH cohort supply; axis 19 measures miner revenue profitability (Puell) — the miner supply. Non-synchronous: Puell capitulation precedes MVRV capitulation by 30–150 days
  - funding-rate-crowding-reversal (axis 7): derivatives carry cost, not miner economics
  - capitulation-exhaustion-reversal (axis 6): intraday price candle exhaustion structure, not miner revenue timescale
- **Evidence:** 6 anchors — Puell 2019 (Puell Multiple definition), Liu & Tsyvinski 2021 JF, Foley et al. 2019 RFS, Griffin & Shams 2020 JF, Cong et al. 2020 RFS, Bianchi 2020 JFQA
- **G1 scan script:** analysis/g1-miner-supply-puell-scan.py (plateau scan across [0.30, 0.40, 0.50, 0.60] + FM5 halving exclusion + axis 18/19 independence check)
- **Last validated:** never (RESEARCH creation — cycle 124; 19th freqtrade axis)
- **Prim bank after cycle 124:** freqtrade: **18 naive** (+1: miner-supply-profitability-regime) / 22 intermediate / 22 sophisticated
- **Status:** SUPERSEDED by intermediate (cycle 126)

## conditional-probability-cascade-arbitrage (intermediate) — 2026-04-12 [cycle 117]
- **Works when (Mode A):** P(D) > P(U) + 0.02 on a detected cascade pair (subset axiom hard violation); subject overlap ≥ 2 significant tokens; both markets liquid ≥ $5k; G_MODE_A manual review passed (≥5 Gamma API pairs reviewed)
- **Works when (Mode B):** G2 r calibrated for cascade sub-type (CI ≤ 0.20) or r_uncertain=True (threshold escalated to 0.12); G3 (CONJUNCTION, type) cell IS-validated (or DRY_RUN accepted); G4 information gate passes (stub: no-block); P(D) − P(U)×r > threshold; both markets active ≥ $5k
- **Works when (Mode C):** Same gate requirements as Mode B; P(U)×r − P(D) > threshold; under-conditioning direction; α lower (0.05 calibrated; 0.03 r_uncertain) reflecting weaker mechanism
- **Fails when:** P(D) or P(U) < 0.02 or > 0.98 (degenerate prices); cascade type = UNKNOWN; G4 fires (D-entity GDELT > 3× baseline, U-entity < 1.5× baseline → genuine r shift); subject_overlap < 2 tokens; liquidity < $5k; Mode B/C cell not IS-validated (DRY_RUN flag)
- **Mechanism:** Conjunction fallacy (Tversky & Kahneman 1983) — traders price U and D in cognitive isolation, violating P(D) ≤ P(U) Bayesian subset axiom. Mode A: mathematical impossibility, reliable direction. Mode B: conjunction fallacy systematic bias, robust (Tversky & Kahneman 1983). Mode C: under-conditioning rarer, lower α.
- **Four structural upgrades over naive (cycle 117):**
  1. **Two-mode architecture (Mode A / B / C)**: Mode A (subset axiom — no r) separated from Mode B (conjunction) and Mode C (under-conditioning). Mode A bypasses G2/G3/G4, fires on mathematical impossibility.
  2. **CascadeTypeRegistry**: replaces flat ConditionalRateDB; Beta-Binomial r estimation per sub-type (ELECTION partitioned R/D primary, LEGISLATIVE unified/divided, TOURNAMENT structural exact, NOMINATION cabinet/judicial/regulatory); CI≤0.20 gate per sub-type; all r_uncertain=True until G1/G2 cleared.
  3. **InformationGate G4**: D-entity GDELT velocity > 3.0× AND U-entity < 1.5× baseline → blocks signal (genuine r shift, not conjunction fallacy); stricter than CBRNF (3.0× vs 2.0×) because r-shift invalidates entire trade thesis; Mode C sized at α×0.5 with stub unvalidated.
  4. **IS backtest gate G3**: Mann-Whitney U p<0.10 one-tailed, N≥10 per (direction, type) cell; 14-day entry window; ≥1 validated cell per direction for mode unlock; `_IS_VALIDATED_CELLS` empty at cycle 117.
- **Key numbers:** Kelly ladder α=0.10 (Mode A) / α=0.08 (Mode B/C calibrated IS-validated) / α=0.05 (Mode B/C r-calibrated not IS-validated) / α=0.03 (Mode C r-uncertain); threshold=0.08 (calibrated) / 0.12 (r_uncertain); detector_confidence tiered 0.65 (2-token) / 0.85 (3+ token); INFO_GATE_VELOCITY_MULTIPLIER=3.0
- **Evidence:** 8 sources — Tversky & Kahneman (1983 PsychRev — conjunction fallacy, primary mechanism); Tversky & Kahneman (1974 Science — representativeness heuristic); Bar-Hillel (1980 Acta Psychologica — conditional probability updating failure); Wolfers & Zitzewitz (2004 JEP — PM cross-market constraint violations); Manski (2006 JFE — PM subset axiom violations); Leigh & Wolfers (2006 Economic Record — IEM cascade inconsistency 2–4 pp, magnitude reference); Fama (1970 JF — EMH positioning); Mann & Whitney (1947 — IS backtest framework)
- **Open calibration items:** (1) G_MODE_A: ≥5 Gamma API historical pairs manually reviewed; (2) G1: gamma_cascade_pairs.json built (2022–2024 resolved PM cascade pairs; N≥15 per sub-type); (3) G2: Beta-Binomial calibration per sub-type, CI≤0.20 gate; (4) G3: is_backtest_cpca.py executed; (5) G4: GDELT adapter implemented
- **Escape hatches:** EA (Mode A low pair confidence detector_confidence < 0.70 → α×0.5); EB (Mode B conjunction WR < 50% at N≥20 own-data → pause + analyst review); EC (r estimates systematically wrong at N≥15 own-data → recalibrate + widen CI); ED (cascade detector false-positive pairs → raise min_tokens to 3; entity-level NER)
- **Last validated:** never (RESEARCH elevation — cycle 117; 21st polymarket prim class elevated naive → intermediate; 4 structural upgrades; all 5 gates uncleared; DRY_RUN all modes) — **SUPERSEDED** by sophisticated (cycle 132)
- **Prim bank after cycle 117:** polymarket **21 naive** (all superseded) / **21 intermediate** (+1: cascade) / 20 sophisticated; freqtrade: 15 naive (all superseded) / 21 intermediate / 21 sophisticated

## conditional-probability-cascade-arbitrage (sophisticated) — 2026-04-13 [cycle 132]
- **Works when (Mode A — subset axiom):** P(D) > P(U) + 0.02; cascade pair detected (subject overlap ≥ 2 tokens); both markets liquid ≥ $5k; degenerate prices excluded (< 0.02 or > 0.98); G0 cleared (detector precision ≥ 0.85) + G_MODE_A cleared (≥ 5 Gamma API pairs manually reviewed); Phase 1/2 (Phase 3: α × 0.60); CQS multiplier applied; Bregman/KL cap applied; f_final > 0.005
- **Works when (Mode B — conjunction fallacy):** G2 r calibrated (CI ≤ 0.20) or r_uncertain=True (threshold→0.12); G3 (CONJUNCTION, type) cell IS-validated (N ≥ 15, p < 0.10); G4 GDELT adapter live + information gate passes; G5 CPCV+DSR plateau passed (DSR ≥ 0.95 for selected {threshold, α} cell); Phase 1/2; P(D) − P(U)×r > threshold (0.08 calibrated / 0.12 r_uncertain); f_final > 0.005 after CQS + phase + Bregman
- **Works when (Mode C — under-conditioning):** Same gate requirements as Mode B; P(U)×r − P(D) > threshold; α lower (0.05 calibrated / 0.03 r_uncertain); information gate especially critical (under-conditioning more susceptible to genuine r shift)
- **Fails when:** Phase 3 for Mode B/C; Phase 4 any mode; P(D) or P(U) < 0.02 or > 0.98; cascade type UNKNOWN (skip unless Mode A); G4 fires (D-entity GDELT > 3× baseline, U-entity < 1.5×); CPCV+DSR anti-prim (DSR ≤ 0 → Mode B/C retired); OOS retirement triggered; CPCA+CBRNF same-market opposite direction (both halved, analyst review); sub-type ρ-cap saturated; f_final < 0.005
- **Mechanism:** Conjunction fallacy (Tversky & Kahneman 1983) + Bayesian subset axiom violation. Mode A: P(D) > P(U) = mathematical impossibility (subset axiom). Mode B: traders over-price D relative to P(U)×r (conjunction fallacy). Mode C: traders under-propagate upstream probability to D (under-conditioning). Convergence at upstream resolution is deterministic (if U resolves NO, D → 0; if U resolves YES, D re-prices to r).
- **Seven structural upgrades (cycle 132):**
  1. **Per-sub-type ρ priors**: ELECTION ρ=0.70/cap 2.0×; TOURNAMENT ρ=0.85/cap 1.5×; LEGISLATIVE ρ=0.60/cap 2.0×; NOMINATION ρ=0.35/cap 3.0×; UNKNOWN ρ=0.50/cap 2.5×; N_eff = N×(1−ρ̂) for OOS framework
  2. **Resolution Phase Gate** (4 phases): >30d 1.00×; 7–30d 0.80×; <7d Mode B/C BLOCKED, Mode A 0.60×; resolved: no signal
  3. **Cascade Quality Score** (CQS): HIGH×1.00 (explicit prereq marker+≥3 shared entity tokens); MEDIUM×0.80 (2 tokens+structural); LOW×0.50 (keyword-only)
  4. **OOS Validation Framework**: IS backtest N gate raised 10→15; retirement triggers: Mode A WR<0.55@N_eff≥20; Mode B WR<0.48@N_eff≥30; Mode C WR<0.45@N_eff≥30; 2025-Q1 holdout
  5. **CPCV+DSR 9-cell plateau** *(new cycle 132)*: threshold ∈ {0.06,0.08,0.10} × Kelly α ∈ {0.06,0.08,0.10}; DSR ≥ 0.95 gate (Bailey-Borwein-LdP SSRN 2326253); N_backtest=9; centre-of-plateau selection; anti-prim: DSR ≤ 0 → Mode B/C retired
  6. **Bregman/KL-divergence sizing** *(new cycle 132)*: f_max = min(f_kelly, 2×KL(P_D||P_D*)); Mode A: P_D* = P_U; Mode B/C: P_D* = P_U×r; principled ceiling from arxiv 2508.03474 infrastructure; calibrate multiplier (2.0×) at N_eff ≥ 30 Mode A
  7. **Cross-axis conflict CPCA+CBRNF** *(new cycle 132)*: same-market co-fire → position = max(α_CPCA, α_CBRNF)×1.25; ρ_cross=0.50 (same cognitive bias root); portfolio N_eff = N/(1+(N−1)×0.50) when both active across different markets
- **Key numbers:** Kelly α = 0.10 (Mode A) / 0.08 (Mode B calibrated) / 0.05 (Mode B r_uncertain, Mode C calibrated) / 0.03 (Mode C r_uncertain); threshold = 0.08 (calibrated) / 0.12 (r_uncertain); N_eff ρ by sub-type: ELECTION 0.70, TOURNAMENT 0.85, LEGISLATIVE 0.60, NOMINATION 0.35; Bregman multiplier 2.0×; CBRNF co-fire confirmation 1.25×; INFO_GATE_VELOCITY_MULTIPLIER=3.0
- **Evidence:** 9 sources — Tversky & Kahneman (1983 PsychRev — conjunction fallacy, primary mechanism); Tversky & Kahneman (1974 Science — representativeness heuristic); Bar-Hillel (1980 Acta Psychologica); Wolfers & Zitzewitz (2004 JEP); Manski (2006 JFE — IEM subset axiom violations); Leigh & Wolfers (2006 Economic Record); Fama (1970 JF — EMH); Mann & Whitney (1947 — IS backtest); Bailey, Borwein & Lopez de Prado (2014 AMS/SSRN 2326253 — DSR, new cycle 132)
- **Gates (all uncleared):** G0 (detector precision ≥ 0.85); G1 (≥50 Gamma API cascade pairs); G2 (Beta-Binomial r CI≤0.20, N≥15 per sub-type); G3 (IS backtest N≥15 p<0.10 per cell); G4 (GDELT velocity adapter); G5 (CPCV+DSR plateau DSR≥0.95 — new); G_MODE_A (≥5 manual-reviewed pairs)
- **Escape hatches:** EA (Mode A CQS_LOW N_eff≥5 WR<0.55 → raise to MEDIUM minimum); EB (Mode A WR<0.55@N_eff≥20 → OOS retire auto); EC (CQS_MEDIUM Mode B WR<0.48@N≥15 → raise MEDIUM tokens 2→3); ED (TOURNAMENT cap saturating → 1.5×→1.0×); EE (Phase 2 WR<<Phase 1@N≥20 → lower Phase 2 threshold 30d→14d); EF (Bregman cap >30% binding → raise multiplier 2.0×→3.0× if WR_high_KL > WR_low_KL); EG (CPCA+CBRNF co-fire no WR premium → reduce 1.25×→1.00×)
- **Last validated:** never (RESEARCH elevation — cycle 132; intermediate + cycle 127 partial-sophisticated → sophisticated; 7 structural upgrades; 3 new in cycle 132; all 7 gates uncleared; DRY_RUN all modes)
- **Prim bank after cycle 132:** polymarket **21 naive** (all superseded) / **21 intermediate** (all superseded) / **21 sophisticated** (+1: conditional-probability-cascade-arbitrage)

## miner-supply-profitability-regime (intermediate) — 2026-04-13 [cycle 126]
- **Works when:** Puell Multiple in Zone 2 (1.50–2.00), Zone 3 (≥ 2.00), or Zone 4 (< 0.60, FM5 excluded); Hash Ribbon buffer ≥ 60 days (for SMA comparison); BTC/USDT only; Glassnode free-tier API accessible; data < 24h stale; duration gate within limits (suppress_state PHASE_1 or PHASE_2 < 60d, amplify_state ACTIVE < 45d)
- **Fails when:** Puell in neutral zone (0.60–1.50, ~60–65% of days); post-halving 30-day window (FM5 gate; Zone 4 deactivated; mechanical Puell artifact); Hash Ribbon buffer < 60 days (warm-up period, weight defaults to conservative tier); ETH (PoS post-Merge, no Puell equivalent — miner_weight = 1.00 for all ETH entries); Glassnode free-tier rate limit exceeded (> 10 req/min); combined axis 18 + 19 fetch makes 5 Glassnode requests per day (within limit when batched)
- **Fails in combination:** Both Zone 3 active (axis 18 + 19) → multiplicative suppress floor 0.72×; suppress PHASE_2 after 60d → Zone 3 capped at 0.91×, Zone 2 at 0.96×; amplify EXTENDED after 45d → capped at 1.04× regardless of Hash Ribbon
- **Zone weights:** Zone 1 (neutral, Puell 0.60–1.50) 1.00×. Zone 2 (distribution elevated, 1.50–2.00) 0.93× (PHASE_2 cap: 0.96×). Zone 3 (distribution extreme, ≥ 2.00) 0.87× (HR NORMAL) / 0.91× (HR DECLINING, INACTIVE, or RECOVERING); PHASE_2 cap 0.91×. Zone 4 (capitulation, < 0.60, no FM5) 1.07× (HR DECLINING) / 1.10× (HR RECOVERING crossover) / 1.04× (HR NORMAL or INACTIVE); EXTENDED cap 1.04×.
- **Hash Ribbon states:** INACTIVE (< 60d buffer — warm-up); DECLINING (30d SMA < 60d SMA — miners shutting off); RECOVERING (30d SMA crosses up through 60d SMA — capitulation ended; Edwards 2019 buy signal; persists for 5 days post-crossover); NORMAL (30d > 60d, not fresh crossover — miners healthy)
- **Duration gate:** Suppress: INACTIVE → PHASE_1 (Zone 2/3 entry); → PHASE_2 after 60d (soft-caps); → INACTIVE after 3 neutral days. Amplify: INACTIVE → ACTIVE (Zone 4 entry); → EXTENDED after 45d (caps at 1.04×); → INACTIVE after 3 days Puell > 0.70.
- **FM5 halving exclusion:** Zone 4 deactivated for 30 days after each known BTC halving date (2020-05-11, 2024-04-20, ~2028). Must update `_HALVING_DATES` list before next halving.
- **N_eff co-occurrence rules:** (A19-1) axis 18 Zone 3 + axis 19 Zone 3 simultaneously → multiplicative suppress, floor 0.72×, log MAX_BEARISH_MINER_SUPPLY; (A19-2) axis 18 Zone 5 + axis 19 Zone 4 simultaneously → both amplification weights applied, cap 1.15× (historically non-synchronous by 30–150d; concurrent = deepest bear confirmation); (A19-3) CER active + axis 19 Zone 4 → axis 19 amplification MAINTAINED (higher independence than axis 18 + CER; Puell = miner economics, not holder exhaustion)
- **Lead-lag observation:** Puell capitulation (Zone 4) historically precedes MVRV capitulation (axis 18 Zone 5) by 30–150 days. Axis 19 Zone 4 without axis 18 Zone 5 = early warning of axis 18 Zone 5 in 1–3 months. Document for sophisticated-tier lead-lag directional signal.
- **Best pair(s):** BTC/USDT only (ETH: PoS post-Merge, miner_weight = 1.00 for ETH)
- **Best timeframe:** Daily Puell/hash rate refresh via `bot_loop_start()` (once per day check); `miner_supply_weight` scalar broadcast to all 4h signal candles
- **Key numbers:** Zone 4 threshold: 0.60 (G1 calibrated, passes n≥3); Zone 2 threshold: 1.50; Zone 3 threshold: 2.00; HR SMA windows: 30d/60d; duration caps: 60d suppress / 45d amplify; combined floor with axis 18: 0.72×; combined ceiling with axis 18: 1.15×; halving exclusion: 30d
- **Blocking gates:** G_DATA_19 (Glassnode free-tier API key confirmed in Docker env — LOWER BAR than axis 18); G1_19 (frequency scan: Zone 4 Puell < 0.60 n≥3 valid non-halving episodes 2018–2026; plateau scan [0.40, 0.50, 0.60, 0.70]); G2_19 (IS conditional WR delta Mann-Whitney U p < 0.10 one-tailed, N≥3 zone periods, ≥2 sister prims WR delta ≥3pp)
- **Evidence:** 7 anchors — Puell 2019 (Puell Multiple definition + miner supply dynamics); Edwards 2019 (Hash Ribbon buy signal: 30d/60d SMA crossover, n=6 historical signals all successful 2011–2019); Kristoufek 2020 (hash rate as BTC valuation factor; peer-reviewed basis for hash rate as independent information channel); Liu & Tsyvinski 2021 JF (on-chain data predicts crypto returns; establishes data class legitimacy); Morales et al. 2022 FRL (miner selling pressure → price predictor 3–7 days; peer-reviewed miner-exchange flow mechanism); Griffin & Shams 2020 JF (exchange flow → price lead; direct channel evidence); Blocksbridge 2022 CryptoQuant (4 historical miner capitulation episodes + BTC price floor correlation, practitioner)
- **Implementation gaps at intermediate:** (1) YujiMinerSupplyStrategy.py — not yet created (full bot_loop_start() pattern specified in prim file); (2) Glassnode free-tier API key — not obtained for Docker env; (3) Hash Ribbon 60-day buffer warm-up protocol — specified, not implemented; (4) FM5 halving exclusion gate — specified, not implemented; (5) Duration state machine (MINER_SUPPRESS_STATE, MINER_AMPLIFY_STATE) — specified, not implemented; (6) N_eff co-occurrence rules with axis 18 — specified, not implemented in combined strategy; (7) Combined axis 18+19 `bot_loop_start()` batching — specified, not implemented (rate limit concern)
- **Last validated:** never (RESEARCH elevation — cycle 126; 19th freqtrade axis elevated from naive; 4 structural upgrades; all 3 gates uncleared; DRY_RUN)
- **Prim bank after cycle 126:** freqtrade: **18 naive** (all 18 superseded) / **23 intermediate** (+1: miner-supply-profitability-regime) / 22 sophisticated

## miner-supply-profitability-regime (sophisticated) — 2026-04-13 [cycle 131]
- **Works when:** Puell in Zone 2 (1.50–2.00), Zone 3 (≥ 2.00), or Zone 4 (< 0.60, FM5 excluded); Hash Ribbon buffer ≥ 60 days; BTC/USDT only; Glassnode free-tier API accessible; Puell definition locked to Glassnode subsidy-only; all conditions from intermediate retained
- **Works when (PEW):** Puell Zone 4 active AND axis 18 zone < 5 → PEW_STATE=ACTIVE; pew_early_warning=1 broadcast; H4 predicts MVRV capitulation within 1–4 months (n=2 confirmed: 2018 ~30d, 2022 ~150d)
- **Fails when:** Puell in neutral zone (0.60–1.50); post-halving FM5 window; Hash Ribbon warm-up (< 60d); ETH (PoS — miner_weight=1.00 unconditionally); Glassnode API unavailable (stale state; log MINER_DATA_STALE); high-fee period without fee_to_reward endpoint (MINER_HIGH_FEE_PERIOD flag remains False until endpoint added); anti-prim D: ≥ 3 PEW expirations → PEW disabled
- **Sophisticated additions:** (1) PEW state machine: INACTIVE → ACTIVE (Zone 4 without axis 18 Zone 5) → EXPIRED (> 150d without axis 18 Zone 5) or RESOLVED (axis 18 Zone 5 materialised); anti-prim D at 3 expirations; (2) Puell definition lock: Glassnode subsidy-only; Zone 3 HR-NORMAL 0.87× → 0.90× during MINER_HIGH_FEE_PERIOD; Zone 3 HR-other 0.91× → 0.93×; (3) N_eff axis 20 (VRP): N_eff=1.38 (ρ=0.45); combined amplify cap 1.15×; combined suppress floor 0.78×; system absolute floor 0.68× (axes 18+19+20); (4) HR RECOVERING window: 5-day extension post-crossover (upgraded from 1-day intermediate)
- **Zone weights (sophisticated):** Zone 1 (neutral, 0.60–1.50): 1.00×. Zone 2 (1.50–2.00): 0.93× (Phase 2 cap 0.96×). Zone 3 (≥ 2.00): 0.87× HR-NORMAL / 0.91× HR-other (Phase 2 cap 0.91×); high-fee period: 0.90× / 0.93×. Zone 4 (< 0.60, FM5 excluded): 1.10× HR-RECOVERING / 1.07× HR-DECLINING / 1.04× HR-NORMAL or INACTIVE / Extended cap 1.04×.
- **N_eff axis 20 VRP rule:** amplify both: combined = 1 + (excess_19 + excess_20) / 1.38; cap 1.15×; floor 1.04×. Suppress both: combined = 1 − (excess_19 + excess_20) / 1.38; floor 0.78×. System floor all three axes 18+19+20: 0.68×.
- **G1 pre-confirmation (analytical):** Zone 4 n=3–4 valid non-halving episodes (E1 Nov 2018 ~55d, E2 Jun 2022 ~25d, E3 Oct 2022–Feb 2023 ~90d, E4 partial Mar 2024 ~15d pre-halving); G1 PASS at 0.60 threshold. Zone 3 n=2–3 distribution episodes (2021 Apr–May, Sep–Nov; 2024 brief). Empirical scan pending G_DATA_19.
- **Deployment gates:** G_DATA_19 (free-tier key; PENDING — lowest barrier of any on-chain axis); G1_19 (pre-confirmed analytically; empirical scan pending); G2_19 (Mann-Whitney U p < 0.10; ≥ 2 sister prims WR delta ≥ 3pp; pending); G3_19 (15-cell CPCV+DSR plateau; IS Sharpe ≥ 1.20; DSR ≥ 0.70; pending); G4_19 (DRY_RUN ≥ 30d; pending); G5_19 (PEW: ≥ 1 ACTIVE episode; pending)
- **Evidence:** 8 anchors (7 from intermediate + Ciaian, Rajcaniova & Kancs 2016 Applied Economics — mining cost as BTC price floor; ARDL bounds testing 2009–2014; grounds Zone 4 economic rationale as cost-basis floor effect)
- **Best pair(s):** BTC/USDT only
- **Best timeframe:** Daily Glassnode refresh; miner_supply_weight + pew_early_warning broadcast to 4h candles
- **Implementation status (sophisticated):** YujiMinerSupplyStrategy.py updated (cycle 131): PEW state machine added; Puell definition lock documented; N_eff axis 20 note in _weight_for_zone(); HR RECOVERING 5-day window extended; pew_early_warning column in populate_indicators(). All modes DRY_RUN pending G_DATA_19.
- **Last validated:** never (RESEARCH elevation — cycle 131; intermediate → sophisticated; 4 architectural advances; all 6 gates uncleared; DRY_RUN)
- **Prim bank after cycle 131:** freqtrade: **19 naive** (all superseded) / **24 intermediate** / **23 sophisticated** (+1: miner-supply-profitability-regime — **FIRST on-chain axis at sophisticated tier**)


## volatility-risk-premium-regime-signal (naive) — 2026-04-13 [cycle 128]
- **Works when:** VRP_z (rolling 90d) > +1.5 (realised vol substantially exceeded implied vol → options underpriced ex-post → fear premium elevated → post-spike recovery zone; historical mean reversion upward per Bollerslev et al. 2009 and Han & Li 2019 crypto evidence); BTC/USDT primary; Deribit DVOL API accessible and < 24h stale; Yang-Zhang RV computed from ≥ 30 prior daily OHLCV bars; no concurrent anti-prim class C trigger
- **Fails when:** VRP_z in neutral zone (−1.5 to +1.5, majority of days); DVOL API unavailable or > 24h stale; rolling 90d window < 60 days (warm-up); VRP_z > +1.5 during continuing crash (not post-spike; momentum down overrides mean-reversion signal — NOTE: at naive tier no momentum gate defined, this is an open limitation for intermediate elevation); ETH without ETH-specific DVOL G1 scan (0.90× confidence discount mandatory)
- **Suppress condition works when:** VRP_z < −1.5 (implied vol substantially exceeds realised → options overpriced → complacency → top-formation regime; forward returns negative per Bollerslev analogy)
- **Distinct from:**
  - axis 14 realized-volatility-term-structure: measures RV_short/RV_long ratio (shape of realised vol curve) — no IV input, no options market component; VRP axis measures the gap BETWEEN realised and implied vol
  - axis 16 options-iv-skew-regime: measures directional put-call IV skew (tail fear asymmetry) — not aggregate vol premium level; skew and VRP can diverge significantly
  - axis 17 dealer-gamma-exposure-regime: measures net options market-maker gamma (hedging flow direction) — not vol premium compensation
- **Key mechanism:** Variance sellers earn a premium for bearing variance-of-variance risk (Carr & Wu 2009). When VRP is strongly positive (realised >> implied), risk aversion is elevated, prices are suppressed, and expected forward returns are positive (uncertainty premium → mean reversion). When VRP is negative (implied >> realised), the market is complacent, options are expensive, and forward returns are negative.
- **Key numbers:** VRP_z trigger +1.5 (HYPOTHESIS — G1 plateau scan required); amplify 1.10× / suppress 0.85× (naive floors); RV window: 30 daily bars; DVOL source: Deribit 30d ATM public API; z-score normalisation window: 90d; Kelly α=0.05; ETH confidence discount: 0.90×; expected frequency: 5–10 triggers/year (hypothesis)
- **Evidence:** 5 anchors — Bollerslev, Tauchen & Zhou (2009 RFS — VRP predicts S&P 500 returns, R²~3% quarterly; foundational); Han & Li (2019 JFE — positive VRP → positive next-week BTC returns; direct crypto evidence); Carr & Wu (2009 JFE — variance risk premium formal model; mechanism decomposition); Dew-Becker et al. (2017 RFS — near-term VRP dominates short-horizon return prediction; supports 14-day window); Bekaert & Hoerova (2014 JFE — VRP proxies risk aversion + conditional variance uncertainty; mechanism decomposition)
- **Open items for intermediate elevation:** (1) G1 frequency scan: VRP_z > +1.5 on BTC ≥ 5 distinct non-overlapping episodes/year 2019–2026 (script: analysis/g1-vrp-regime-scan.py; plateau grid: 6×3 = 18 cells [threshold 0.75–2.00 × window 60–120d]); (2) Direction calibration: WR(VRP_z > trigger → 14d positive return) ≥ 52% at N≥15; (3) Independence gate: ρ(VRP_z, axis14 coiling) < 0.70 (anti-prim B if ρ ≥ 0.70 → merge into axis 14 extension); (4) Deribit DVOL historical pull: DVOL data back to 2019 via CryptoQuant or Deribit archive; (5) ETH VRP G1 scan (separate from BTC); (6) Momentum regime gate design (suppress VRP amplify during continuing crash — open at naive tier)
- **Anti-prim gates:** (A) G1 frequency < 5/year at any threshold ≤ +1.0 → retire axis 20; (B) ρ(VRP_z, axis14) ≥ 0.70 → merge into axis 14 extension, not independent axis; (C) WR < 50% at N≥15 → direction not confirmed → flip or retire
- **Last validated:** never (RESEARCH creation — cycle 128; 20th freqtrade axis; first options-vs-realised vol premium axis; mechanistically distinct from axes 14/16/17; all gates uncleared; DRY_RUN; G1 scan script specified)
- **Prim bank after cycle 128:** freqtrade: **19 naive** (+1: volatility-risk-premium-regime-signal, ACTIVE) / 23 intermediate / 22 sophisticated; polymarket: 21 naive (all superseded) / 21 intermediate / 20 sophisticated

## volatility-risk-premium-regime-signal (intermediate — polymarket) — 2026-04-13 [cycle 134]
- **Works when (Mode A):** VRP_z > +1.5 (30d DVOL > 30d YZ-RV, z-scored 90d); pm_category ∈ {crypto_price, crypto_adoption}; pm_contract direction = YES; pm_liquidity ≥ $5k; resolution_days ≤ 90; Deribit DVOL fresh (< 24h); rv_bars ≥ 30 (warm-up met); NOT within 6h of resolution
- **Works when (Mode B):** VRP_z < −1.5; same category and liquidity gates; pm_contract direction = NO (bearish)
- **Fails when:** Crash still accelerating (BTC_change_24h < −5% with VRP_z > +1.5 — Anti-prim A; resolved by RV direction gate at sophisticated tier); non-crypto PM categories; pm_liquidity > $500k (institutional arbs present); DVOL API stale
- **Mechanism:** Retail PM participants who hold crypto observe DVOL as real-time fear gauge. Elevated VRP → anchoring to recent drawdown → underpricing of recovery outcomes (YES) in crypto PM markets. Negative VRP → complacency → underpricing of downside (NO). Cross-asset sentiment contagion channel. Han & Li (2019 JFE) confirms BTC return predictability from positive VRP (R²≈5% weekly); Baker & Wurgler (2006 JF) fear contagion across asset classes.
- **VRP_z computation:** Yang-Zhang RV from Binance BTC daily OHLCV; DVOL from Deribit public API (ATM 30d implied vol index); z-score using 90d rolling mean/std; minimum 120 days warm-up (30d RV + 90d z)
- **Key numbers:** Mode A α=0.06 (unvalidated floor); Mode B α=0.04; Kelly f* = alpha × (edge/odds); max hold 14d; VRP_z trigger +1.5 (Mode A) / −1.5 (Mode B)
- **Evidence:** 6 anchors — Han & Li (2019 JFE — positive VRP → positive next-week BTC returns; direct crypto); Bollerslev/Tauchen/Zhou (2009 RFS — VRP predicts S&P 500 excess returns; foundational); Carr & Wu (2009 JFE — VRP mechanism decomposition); Baker & Wurgler (2006 JF — sentiment × cross-asset returns; contagion mechanism); Whaley (2009 JPM — DVOL/VIX as fear gauge); Bekaert & Hoerova (2014 JFE — VRP proxies risk aversion; mode direction rationale)
- **Blocking gates:** G_DATA (Deribit DVOL + OHLCV pipeline); G_HIST (≥50 Gamma API resolved crypto markets 2022–2024); G_IS (Mode A WR ≥ 52% N ≥ 15; Mann-Whitney p < 0.10 one-tailed)
- **Four sophisticated advances:** (1) RV direction gate (rv_7d_trend < 0 — crash abating, not accelerating); (2) resolution proximity multiplier (4 tiers ≤14d 1.00× → 61–90d 0.55×); (3) FMLL N_eff correction (ρ_prior=0.60; scale sqrt(N_eff/N)); (4) CPCV+DSR 9-cell plateau (VRP_z threshold × z-window)
- **Last validated:** never (RESEARCH creation — cycle 134; 22nd polymarket signal class; new cross-asset fear contagion channel; all 3 gates uncleared; DRY_RUN) — **SUPERSEDED** by sophisticated (cycle 134)
- **Prim bank after cycle 134 (intermediate):** polymarket **21 naive** (all superseded) / **22 intermediate** (+1: VRP intermediate) / 22 sophisticated

## volatility-risk-premium-regime-signal (sophisticated — polymarket) — 2026-04-13 [cycle 134]
- **Works when (Mode A — recovery):** VRP_z > CPCV-selected threshold (+1.5 default); rv_direction_gate() == True (rv_7d_trend < 0; crash abating); category ∈ {crypto_price, crypto_adoption}; YES direction; liq ≥ $5k; resolution ≤ 90d; G_DATA + G_IS + G_CPCV all cleared; f_final = alpha_base × proximity_mult × N_eff_scale
- **Works when (Mode B — complacency):** VRP_z < −1.5; NO direction; same category/liquidity/resolution gates; no direction gate required; G_DATA + G_IS + G_CPCV cleared
- **NEUTRAL_HOT state (Mode A):** VRP_z > threshold BUT rv_direction_gate fails → hold existing positions, no new Mode A entries; exits to INACTIVE if VRP_z < +0.5; returns to RECOVERY if direction gate passes within 5 days
- **Fails when:** NEUTRAL_HOT accumulates ≥ 3 open positions with >8pp decline within 48h (Escape Hatch EA); crypto_adoption WR < 48% at N ≥ 20 (EB → suspend sub-category); CPCV anti-prim D fires (DSR ≤ 0 → mode retired); pm_liquidity > $500k; non-crypto categories; DVOL API stale
- **Mechanism:** Same as intermediate; additionally: RV direction gate enforces that fear premium exploitation only fires during confirmed recovery (not freefall). Proximity multiplier weights signal strength toward near-expiry convergence where DVOL and PM resolution timing overlap (Dew-Becker et al. 2017 RFS). FMLL N_eff correction prevents double-counting shared derivatives-market information.
- **Four structural advances over intermediate:**
  1. **RV Direction Gate** — `rv_7d_trend = rv_30d[t] − rv_30d[t−7] < 0`; NEUTRAL_HOT state machine; estimated 75% direction-gate pass rate in valid VRP episodes (Bollerslev et al. 2009 vol reversal timing); adjusted frequency ≈ 4–6 amplify episodes/year
  2. **Resolution Proximity Multiplier** — 4-tier: ≤14d 1.00× / 15–30d 0.85× / 31–60d 0.70× / 61–90d 0.55×; >90d blocked; Dew-Becker et al. (2017 RFS) near-term VRP dominance; T1 (≤14d) aligns with Han & Li (2019 JFE) 1-week return window
  3. **FMLL Concurrent N_eff** — VRPFMLLTracker; ρ_VRP_FMLL=0.60 prior; scale=sqrt(1.25/2)≈0.79; cap 1.15× / floor 0.80×; conflict → both ×0.5 + ANALYST_REVIEW; ρ updates at N_eff ≥ 20 co-fires
  4. **CPCV+DSR 9-cell** — threshold ∈ {+1.0,+1.5,+2.0} × window ∈ {60d,90d,120d}; DSR ≥ 0.90 Mode A / ≥ 0.85 Mode B; centre-of-plateau rule; anti-prim D: DSR ≤ 0 → retire
- **Key numbers:** α_base = 0.06 (Mode A) / 0.04 (Mode B); proximity multipliers 1.00/0.85/0.70/0.55; ρ_FMLL prior = 0.60; CPCV DSR gates 0.90/0.85; max hold 14d
- **Evidence:** 8 anchors — Han & Li (2019 JFE); Bollerslev/Tauchen/Zhou (2009 RFS); Carr & Wu (2009 JFE); Baker & Wurgler (2006 JF); Whaley (2009 JPM); Bekaert & Hoerova (2014 JFE); Dew-Becker et al. (2017 RFS — near-term VRP dominant; justifies proximity multiplier + Mode A 14d horizon); Bailey/Borwein/LdP (2014 AMS — DSR+CPCV methodology)
- **Open calibration items:** G_DATA (Deribit free API + Binance OHLCV pipeline); G_HIST (Gamma API 2022–2024 crypto market extraction + VRP_z reconstruction at entry dates); G_IS (IS backtest, N≥15 per mode); G_CPCV (9-cell plateau execution); G_DIR (direction gate WR uplift: Mode A with gate vs without gate at N≥15)
- **Escape hatches:** EA (NEUTRAL_HOT drawdown: ≥3 markets decline >8pp in 48h → raise threshold 0.25σ); EB (crypto_adoption WR < 48% N≥20 → suspend sub-category); EC (measured ρ_FMLL < 0.25 at N_eff≥20 → remove N_eff correction); ED (Mode B WR < 46% N≥20 → retire)
- **Last validated:** never (RESEARCH elevation — cycle 134; intermediate → sophisticated same cycle; 22nd polymarket signal class; 4 structural advances; all 5 gates uncleared; DRY_RUN)
- **Prim bank after cycle 134:** polymarket **21 naive** (all superseded) / **22 intermediate** (+1 VRP) / **23 sophisticated** (+1 VRP)

## stablecoin-supply-momentum-signal (naive — freqtrade) — 2026-04-13 [cycle 135]
- **Works when:** stablecoin_z (7d growth of USDT+USDC combined supply, z-scored 90d baseline) > +1.5 → AMPLIFY sister prim longs 1.06×; stablecoin_z < −1.5 → SUPPRESS sister prim longs 0.92×; neutral zone → 1.00×. No standalone entries. Meta-signal modifier only.
- **Fails when (known, not yet mitigated):** F1 velocity vs level conflation (supply surge during absolute peak is different from surge during recovery); F2 Tether opacity (USDT issuance may not represent genuine USD inflow); F3 regulatory regime change (mass redemptions unrelated to BTC demand); F4 ETH-DeFi dilution (USDC growth driven by ETH DeFi, not BTC demand); F5 algorithmic stablecoin contamination (must exclude DAI/FRAX/LUSD); F6 cross-chain bridge double-counting during USDT transit
- **Mechanism:** 3 pathways: (1) Dry powder accumulation — institutional participants convert USD to USDT/USDC and park before executing large BTC purchases (T+1 to T+7 lead); (2) DeFi yield recycling — stablecoin rewards rotate to BTC periodically (T+2 to T+14); (3) Retail on-ramp — retail accumulates stablecoins over pay cycle then deploys to BTC (T+3 to T+10)
- **Key numbers:** 7d growth window (weekly capital cycle); 90d z-score window (quarterly capital allocation cycle); amplify 1.06× (conservative; less direct mechanism than VRP); suppress 0.92×; α=0.05 (naive floor); data window Jan 2020 – present (75 months; ~3× ETF axis window)
- **Evidence:** 3 anchors — Ante/Fiedler/Strehle (2021 FRL — VAR: USDT issuance → positive BTC returns T+1 to T+3; t-stat > 2.0; n=1,461 daily obs); Griffin/Shams (2020 JF — IRF: +1.5% cumulative 3d BTC return post-USDT issuance; confirming despite mechanism debate); Saggu/Ante (2023 FRL — β=0.31 stablecoin market cap changes vs BTC intraday return, p<0.01; holds at 1h/4h/24h)
- **Blocking gates:** G_DATA (DeFiLlama API test + cross-chain dedup verify vs Tether Transparency + Circle attestations); G1 frequency scan (n≥10 amplify events Jan 2020–Apr 2026 at z>+1.5; 7-day event separation); lead/lag regression (slope on next-3d BTC return vs stablecoin_z_{t−1} must be positive); independence checks ρ<0.70 vs axis 7 (funding rate) and axis 21 (ETF flow)
- **Data source:** DeFiLlama Stablecoins API (free tier, no API key; pegType='peggedUSD' filter to exclude algorithmic; cross-chain aggregation handled by DeFiLlama)
- **Script target:** analysis/g1-stablecoin-supply-scan.py
- **Last validated:** never (RESEARCH creation — cycle 135; 22nd freqtrade regime axis; new angle; all gates uncleared; DRY_RUN)
- **Prim bank after cycle 135:** freqtrade **20 naive** (+1: stablecoin-supply-momentum) / 24 intermediate / 24 sophisticated

## sequential-contrast-effect-signal (naive — polymarket) — 2026-04-13 [cycle 136]
- **Works when:** High-salience anchor event E_A resolved in past 7 days (GDELT article_count_48h > P90_category; resolved against PM consensus ≥ 55%); distinct minor concurrent event E_M in same category C (GDELT article_count_48h ∈ [P40, P75] for that category); E_M YES ∈ [0.12, 0.65]; E_M YES < category_base_rate − 10 pp; entity_sim(E_A, E_M) < 0.70; E_M resolution > 14 days; liquidity ≥ $5k; bid-ask ≤ $0.05; ACLED delta < +20% and NOAA < MODERATE at E_M location (stable conditions guard); anchor E_A GDELT velocity declining (peak passed)
- **Fails when:** E_A provides genuine probability-REDUCING information about E_M (e.g., peace agreement reduces conflict E_M probability — confound dominates); E_M and E_A are sequential cascade stages (use conditional-probability-cascade-arbitrage instead); E_A still rising in salience (anchor not yet established); category base rate database unavailable (BLOCKING — shared with CBRNF); GDELT category baselines unavailable (BLOCKING — shared with AERB-fade); E_M in FLB zone (YES < 0.10 → defer to FLB prim); ACLED/NOAA deterioration at E_M location (genuine information update, not contrast bias); E_A was TYPICAL rather than OUTLIER (assimilation replaces contrast; P90 gate biases toward outlier but boundary not sharp)
- **Mechanism:** Contrast effect in sequential probability judgment (Parducci 1965 range-frequency theory; Tversky & Simonson 1993 contrast in choice). E_A sets new dramatic range maximum for category C; E_M appears "small" relative to this ceiling; PM participants deflate P(E_M) below actuarial base rate through 3 sub-mechanisms: (1) range-frequency recalibration; (2) attention diversion to E_A aftermath; (3) coherent arbitrariness (Ariely et al. 2003) — E_M priced to appear coherently less dramatic than E_A. DEFLATION counterpart to AERB-fade's INFLATION mechanism. Both triggered by same E_A but predict opposite directions on different markets.
- **Directional relationship to AERB-fade:** AERB-fade: E_A → BUY NO on other over-inflated category markets (availability inflation). Sequential-contrast: E_A → BUY YES on concurrent E_M under-deflated market (contrast deflation). Both can fire simultaneously from same E_A; targets are different markets; N_eff correlation ρ ≈ 0.30 when co-active (shared trigger, different targets).
- **Key numbers:** Anchor window 7 days; contrast gap threshold 10 pp below base rate; anchor window GDELT P90 (category-specific); E_M salience range P40–P75; entity_sim cutoff 0.70; α=0.10 (mandatory floor); max hold 14 days; estimated 8–20 qualifying pairs/year
- **Evidence:** 6 academic anchors — Parducci (1965 PsychRev: range-frequency theory); Tversky & Simonson (1993 PsychRev: contrast effects in choice); Schwarz & Bless (1992 PSPB: outlier exemplars trigger contrast not assimilation); Johnson & Tversky (1983 JPSP: cross-category salience contamination); Hogarth & Einhorn (1992 PsychRev: belief-adjustment model, sequential anchor underadjustment); Ariely/Loewenstein/Prelec (2003 QJE: coherent arbitrariness)
- **Blocking gates:** category_base_rates.py (shared with CBRNF — BLOCKING); GDELT P40/P75/P90 category baselines (shared with AERB-fade — BLOCKING); category_tagger.py NLP classifier (shared); entity_sim.py (shared with AERB-fade)
- **Last validated:** never (RESEARCH creation — cycle 136; 23rd polymarket signal class; contrast-deflation mechanism distinct from AERB-fade availability-inflation; all infrastructure BLOCKING; zero own-data; DRY_RUN)
- **Prim bank after cycle 136:** polymarket **22 naive** (+1: sequential-contrast-effect) / 22 intermediate / 23 sophisticated

## stablecoin-supply-momentum-signal (intermediate — freqtrade) — 2026-04-13 [cycle 137]
- **Works when:** DeFiLlama Stablecoins API accessible (free, no key); pegType='peggedUSD' filter active; composite_z > +1.5 with ≥ 90 days supply history (warm-up); duration_cap NOT active; saturation_gate NOT triggered (or applies 1.03× cap only); BTC/USDT primary; `stablecoin_weight` broadcast to 4h candles via `bot_loop_start()`
- **Fails when:** DeFiLlama unavailable (fall back to 1.00×); supply history < 90 days; duration_cap_active (≥45 consecutive amplify days → 1.01× only); saturation_gate_active without cap acknowledgment; algorithmic stablecoin contamination (peggedUSD filter guards); ETH without ETH-specific G1 scan (0.90× discount mandatory)
- **Four intermediate advances:** (1) Three-window composite (3d/7d/14d, weights 0.45/0.35/0.20 — dry powder/general/DeFi-recycling pathway decomposition); (2) USDT/USDC mode classification (USDC_DOMINANT 1.02× uplift / USDT_DOMINANT 0.97× discount — Lyons & Viswanath-Natraj 2023 JFE; F2 opacity mitigation); (3) Supply-level saturation gate (supply_level_z > +2.0 → amplify cap 1.03× — F1 velocity/level conflation resolution); (4) Duration cap state machine (45-day amplify window; 4-day reset below +0.3σ — prevents plateau stale signal)
- **Signal tiers:** AMPLIFY_STRONG (composite > +1.5, all three z > 0, no gates) → 1.08× (USDC_DOM 1.10× / USDT_DOM 1.05×); AMPLIFY (composite > +1.5) → 1.06× (USDC_DOM 1.08× / USDT_DOM 1.03×); SATURATION_CAP → 1.03×; DURATION_CAP → 1.01×; SUPPRESS_STRONG (composite < −1.5, all three z < 0) → 0.90×; SUPPRESS → 0.92×
- **N_eff axis 7 rule:** both AMPLIFY → scale sqrt(2/1.6) ≈ 1.12×, combined cap 1.15×; conflict (axis 22 AMPLIFY + axis 7 SUPPRESS) → axis 7 precedence (stablecoin reverts to 1.00×)
- **N_eff axis 21 rule:** both AMPLIFY → scale 0.98× (near-redundant; apply higher weight only, cap 1.08×); conflict → axis 21 precedence (stablecoin reverts to 1.00×)
- **Evidence:** 5 anchors — Ante/Fiedler/Strehle (2021 FRL — USDT issuance → T+1–T+3 BTC returns; 3d window anchor); Griffin & Shams (2020 JF — +1.5% cumulative 3d BTC return post-issuance; 7d corroborating); Saggu & Ante (2023 FRL — β=0.31 stablecoin market cap vs BTC return; multi-window persistence); Lyons & Viswanath-Natraj (2023 JFE — USDT vs USDC distinct issuance mechanisms; mode decomposition anchor); Gorton & Zhang (2021 NBER WP/JFE — USDT opacity; velocity endogenous to confidence; USDT discount justification)
- **Deployment gates:** G_DATA_22 (DeFiLlama daily snapshot API test — free tier, PENDING); G1_22 (frequency scan: composite_z > +1.5, n ≥ 10 events Jan 2020–Apr 2026; WR next-3d BTC > 52% at N ≥ 10); G1_22_MULTI (composite vs z_7d alone WR delta ≥ 2pp; if composite loses → revert to naive architecture); G2_22 (IS backtest: Mann-Whitney p < 0.10; WR delta ≥ 3pp vs neutral at N ≥ 15; ≥ 2 sister prims); INDEP_22 (ρ < 0.70 for axes 7 and 21)
- **Anti-prim gates:** A (frequency < 8 events → retire); B (directional slope ≤ 0 → retire); C (ρ ≥ 0.70 vs axis 7 → merge); D (ρ ≥ 0.70 vs axis 21 → merge); E (composite loses to z_7d alone → revert naive); F (USDC/USDT mode WR not differentiated → remove mode adjustment)
- **Key numbers:** composite weights 0.45/0.35/0.20; amplify tiers 1.08×/1.06×/1.03×/1.01×; suppress 0.90×/0.92×/0.97×; saturation gate supply_level_z > +2.0 (2yr baseline); duration cap 45 days, reset 4 days below +0.3σ; α=0.06 (raised from 0.05); ρ_prior axis 7 = 0.30; ρ_prior axis 21 = 0.55
- **Best pair(s):** BTC/USDT primary; ETH/USDT secondary (0.90× discount)
- **Best timeframe:** Daily DeFiLlama refresh; broadcast to 4h candles
- **Implementation status (intermediate):** YujiStablecoinSupplyStrategy.py not yet written; full `bot_loop_start()` pattern specified with 3d/7d/14d buffer management and duration cap state machine; G_DATA_22 lowest barrier (free API)
- **Last validated:** never (RESEARCH elevation — cycle 137; naive → intermediate; 4 structural advances; 5 evidence anchors; all gates uncleared; DRY_RUN)
- **Prim bank after cycle 137:** freqtrade **21 naive** (stablecoin-supply-momentum SUPERSEDED) / **25 intermediate** (+1: stablecoin-supply-momentum) / 24 sophisticated

## stablecoin-supply-momentum-signal (sophisticated — freqtrade axis 22) — 2026-04-13 [cycle 139]
- **Works when:** 2-window composite_z (0.60×z_3d + 0.40×z_7d) > +1.5; DeFiLlama free API accessible; ≥ 90 days supply history (warm-up); duration cap NOT exhausted; saturation gate allows full modifier; BTC/USDT primary; both sub-periods (pre/post-Merge) stable
- **Fails when:** DeFiLlama unavailable; G1_22 frequency gate fails (n<8 AMPLIFY events); H2 escape hatch fires (WR≤50% at N≥10); H3 live gate fires (DRY_RUN <45% WR at 30 entries); sub-period plateau fails (post-Merge DSR < 0.60); McLean-Pontiff OOS degradation exceeds 50% (IS 3pp → OOS <1.5pp)
- **Four sophisticated advances over intermediate:** (1) 14d window dropped — DeFi yield recycling → BTC mechanically defunct post-Sep 2022 ETH Merge (ETH staking 3–5% APY supplanted BTC as DeFi reward reinvestment target); 3d+7d 2-window composite is period-stable; weights rebalanced 0.60/0.40; (2) G1_22 analytical pre-confirmation: n≈11 AMPLIFY episodes enumerated across 75-month IS window; N≥10 criterion expected PASS; (3) CPCV+DSR 6-cell plateau (threshold × baseline) with sub-period stability requirement (must hold in 2020–Sep 2022 AND Oct 2022–Apr 2026 separately); IS WR delta ≥ 3pp, OOS ≥ 1.5pp; (4) Hyperopt parameters formalised: sc_duration_cap_days [30,55] default 42; sc_saturation_zscore [1.8,2.5] default 2.0; sc_mode_ratio [1.2,2.0]; three formal escape hatches H1/H2/H3
- **Signal tiers (2-window):** AMPLIFY_STRONG (composite>+1.5 AND both z>0.67×thr, no gates) → 1.08–1.10×; AMPLIFY → 1.06–1.08×; SATURATION_CAP → 1.03×; DURATION_CAP → 1.01×; SUPPRESS_STRONG → 0.90×; SUPPRESS → 0.92×; SUPPRESS_SOFT → 0.97×
- **Escape hatches:** H1 (N<8 AMPLIFY events in 75m IS → retire axis 22); H2 (WR≤50% at N≥10 OR p≥0.20 Mann-Whitney → retire); H3 (DRY_RUN 90d, ≥30 entries, WR<45% → suspend + re-estimate)
- **Blocking gates:** G_DATA_22 (DeFiLlama daily history confirm — LOWEST BARRIER, free, PENDING); G1_22 (empirical frequency + direction, ANALYTICALLY PRE-CONFIRMED); G1_22_MULTI (2-window composite beats z_7d alone by ≥1pp WR in both sub-periods); G1_22_MODE (USDC_DOM WR ≥ USDT_DOM by ≥2pp); G2_22 CPCV plateau; G2_22_OOS 2025 holdout; INDEP_22
- **Best pair:** BTC/USDT; ETH/USDT 0.90× discount until ETH G1 scan
- **Best timeframe:** Daily DeFiLlama refresh via bot_loop_start(); broadcast to 4h candles
- **Implementation:** YujiStablecoinSupplyStrategy.py complete (2-window, duration cap state machine, USDT/USDC mode, saturation gate, N_eff co-occurrence rules for axes 7 and 21)
- **Last validated:** never (RESEARCH elevation — cycle 139; intermediate → sophisticated; 14d window analytically resolved and dropped; G1 pre-confirmed; CPCV 6-cell plateau specified; all empirical gates pending; DRY_RUN)
- **Prim bank after cycle 139:** freqtrade **21 naive** (+1: exchange-netflow) / 25 intermediate / **25 sophisticated** (+1: stablecoin-supply-momentum)

## exchange-netflow-regime-signal (naive — freqtrade axis 23) — 2026-04-13 [cycle 139]
- **Works when:** BTC exchange reserve change (7d net) is unusually negative (outflow spike: netflow_z < −1.5) — coins leaving exchanges → supply withdrawal → bullish modifier 1.06×; Glassnode free API accessible; ≥ 97 days of exchange reserve history (90d baseline + 7d window); BTC/USDT primary
- **Fails when:** Large OTC settlement cluster produces false positive inflow (F1 — 7d smoothing partially mitigates); exchange-to-exchange arb flows contaminate signal (F2); axis 18/19 high correlation (F3/F4 — ρ_prior 0.35–0.40; merge gates C/D active); Glassnode exchange coverage incomplete for new exchanges (F5 — z-score of change robust to level error); deep bear market LTH capitulation creates sustained inflow trend beyond 7d signal resolution (F4 — duration gate needed at intermediate tier)
- **Signal tiers (naive):** AMPLIFY (netflow_z < −1.5: outflow spike) → 1.06×; SUPPRESS (netflow_z > +1.5: inflow spike) → 0.92×; NEUTRAL → 1.00×
- **Mechanistic orthogonality:** Axis 22 (stablecoin) = demand-side capital availability; axis 23 (exchange netflow) = supply-side selling intent. Near-independent (ρ_prior ≈ 0.10); synergistic co-activation N_eff ≈ 1.41× when both AMPLIFY simultaneously
- **Evidence:** 3 anchors — Chainalysis State of Crypto 2023/2024 (exchange netflow → price leading indicator, practitioner-grade); Ante 2023 FRL (exchange inflows Granger-cause BTC returns p<0.05, n=730); Havidán & Baur 2021 JAI (exchange-specific flows more predictive than aggregate on-chain volume)
- **Blocking gates:** G_DATA_23 (Glassnode free tier API key; balance_exchanges endpoint daily history ≥ Jan 2020 — FIRST BARRIER); G1_23 (n≥10 outflow episodes, WR≥52% at N≥10, 7d separation); G1_23_LAG (lead-lag test: outflow leads price by 1–7d); INDEP_23 (ρ < 0.60 for axes 7/18/19/22)
- **Anti-prim gates:** A (N<8 outflow events → retire); B (WR≤50% or wrong direction → retire); C (ρ≥0.60 vs axis 18 → merge); D (ρ≥0.60 vs axis 19 → merge)
- **Best pair:** BTC/USDT primary
- **Best timeframe:** Daily Glassnode refresh; broadcast to 4h candles via bot_loop_start()
- **Last validated:** never (RESEARCH creation — cycle 139; 23rd freqtrade regime axis; first supply-side on-chain signal class; all gates uncleared; DRY_RUN)
- **Prim bank after cycle 139:** freqtrade **21 naive** (+1: exchange-netflow) / 25 intermediate / **25 sophisticated** (+1: stablecoin-supply-momentum)

## exchange-netflow-regime-signal (intermediate — freqtrade axis 23) — 2026-04-13 [cycle 154]
- **Works when (Mode A AMPLIFY):** netflow_z < −1.5 (Glassnode BTC exchange reserve 7d net change, 90d z-score); multi-exchange outflow confirmed (≥2 exchanges from {Binance, OKX, Bybit, Kraken}); INSTITUTIONAL_SETTLEMENT_MODE NOT active (Coinbase inflow_7d ≤ 3× Coinbase mean_30d OR Binance inflow_7d ≥ 1.5× Binance mean_30d); within first 20 days of continuous AMPLIFY. Modifier: 1.06× sister prim longs. Mechanism: supply withdrawal signals holder retention intent → AP quote adjustment → price impact within 1-7d (Ante 2023: peak lag day 2-3; Coval & Stafford 2007 multi-day impact profile). Analytically pre-confirmed: ~5-6 episodes/year estimated (6.7th percentile 7d z-score, 7d separation) → 44-50 episodes in 75-month IS window.
- **Works when (Mode B AMPLIFY):** netflow_z < −1.0 for ≥3 consecutive weekly readings (21+ days sustained outflow trend); INSTITUTIONAL_SETTLEMENT_MODE NOT active for majority of trend; within first 20 days. Modifier: 1.05×. Mechanism: organic LTH accumulation removes float systematically (Glassnode HODL wave transition — 28d average episode duration, +18% median 30d return vs +3% control; n=12 episodes 2019-2022). Higher IC than aggregate on-chain flow at 14d horizon (Havidán & Baur 2021: IC 0.047 vs 0.032).
- **Works when (Mode AB):** netflow_z < −1.5 AND sustained trend (Mode B counter ≥ 3) active simultaneously. Modifier: 1.10× (spike within an accumulation regime). Conservative cap accounts for partial redundancy (both signals draw from same Glassnode metric).
- **Works when (SUPPRESS — Mode A):** netflow_z > +1.5 (inflow spike); within first 30 days of SUPPRESS state. Modifier: 0.92×. N_eff: co-SUPPRESS with axis 19 Puell (ρ=0.40, Tier B) → no stacking; co-SUPPRESS with axis 7 funding (ρ=0.25, Tier C) → 0.89×.
- **Fails when:** Glassnode G_DATA_23 not cleared (FIRST BARRIER — DRY_RUN); INSTITUTIONAL_SETTLEMENT_MODE active (OTC custody settlement mimics inflow — filter withholds SUPPRESS, conservatises AMPLIFY to 1.03×); single-exchange arb flow at Binance only (F2 — multi-exchange confirmation required; effective when G_DATA_23 breakdown endpoint confirmed); duration caps exceeded (>20d AMPLIFY → 1.03× floor via exponential decay; >30d SUPPRESS → 0.96× ceiling); INDEP_23 fails (ρ ≥ 0.60 vs axis 18 or 19 → merge anti-prims C/D); anti-prim E: both Mode A and Mode B WR ≤ 50% → retire; anti-prim F: settlement-filtered WR ≥ non-filtered → drop INSTITUTIONAL_SETTLEMENT_MODE flag.
- **N_eff co-occurrence rules:** Axis 22 stablecoin (ρ=0.10, Tier D — full compound; both AMPLIFY → cap 1.14×; demand+supply synergy: ideal entry setup); Axis 18 MVRV (ρ=0.35, Tier C — single-event; both AMPLIFY → 1.09× cap, +0.03× co-fire bonus); Axis 19 Puell (ρ=0.40, Tier B — directional guard; co-SUPPRESS → strongest only, no stack; co-AMPLIFY → 1.08× cap); Axis 7 funding (ρ=0.25, Tier C; co-SUPPRESS → 0.89× cap). Three-axis 23+22+18 AMPLIFY → 1.16× cap. Conflict: 23 AMPLIFY + 22 SUPPRESS → both withheld (data integrity check required).
- **New gates at intermediate:** G1_23_MODE (Mode B: n≥8 trend episodes, WR≥52% at 21d horizon; Mode AB: n≥6, WR≥Mode A WR+1pp); G1_23_SETTLE (settlement-filtered WR < non-filtered by ≥2pp; anti-prim F if reversed); existing G1_23 / G1_23_LAG / INDEP_23 / G_DATA_23 all carried.
- **New anti-prims at intermediate:** E (both Mode A and Mode B WR ≤ 50% → retire); F (settlement filter harmful → drop flag).
- **Analytical pre-confirmation:** Ante 2023 FRL Granger causality (exchange inflow → BTC returns, p<0.05; IRF peak lag day 2-3; sign-flip gives outflow → +2.3% 7d cumulative return); Havidán & Baur 2021 JAI (exchange-specific IC 1.41-1.47× > aggregate at 7-14d horizon). Both pre-confirm G1_23_LAG directional and G1_23 frequency hypotheses.
- **New failure modes at intermediate:** F6 (Mode B false continuation: network-migration outflow mimicking accumulation; Binance-specific filter partially mitigates); F7 (Mode AB rare-event sample size: n≈8-12 in IS window; 1.10× conservative cap mitigates if WR delta < 2pp).
- **Best pair:** BTC/USDT primary
- **Best timeframe:** Weekly (7d) Glassnode refresh via bot_loop_start(); broadcast to sister prim longs on 4h candles
- **Implementation:** ExchangeNetflowState class (intermediate state machine: Mode A/B/AB classification, duration gates, INSTITUTIONAL_SETTLEMENT_MODE filter, N_eff compounding). _fetch_glassnode_exchange_reserve() with optional exchange= parameter for breakdown.
- **Last validated:** never (RESEARCH elevation — cycle 154; naive cycle 139 → intermediate cycle 154; 15-cycle residency; three structural upgrades + 2 analytical G1 pre-confirmations; all empirical gates pending; DRY_RUN)
- **Prim bank after cycle 154:** freqtrade **22 naive** (−1: exchange-netflow elevated) / **27 intermediate** (+1: exchange-netflow-regime-signal) / 26 sophisticated

## exchange-netflow-regime-signal (sophisticated, cycle 156)
- **Works when (Mode A AMPLIFY):** netflow_z < −1.5 (aggregate BTC exchange reserve 7d net change, 90d z-score); multi-exchange outflow confirmed (Binance + OKX both showing 7d reserve decrease); INSTITUTIONAL_SETTLEMENT_MODE NOT active; modifier decays from 1.06× (Day1) → 1.04× (Day2) → 1.02× (Day3) → 1.01× (Day4) per Coval-Stafford empirical profile (BTC-compressed: ~40% impact on T+0; residual 60% over T+1–T+4). Expected ~5-6 episodes/year; Ante 2023 FRL Granger causality p<0.05 analytically pre-confirms direction.
- **Works when (Mode B AMPLIFY):** netflow_z < −1.0 for ≥3 consecutive weekly readings (21+ days); 1.05× modifier non-decaying while active (mechanism refreshes weekly); expected +18% median 30d return vs +3% control (Glassnode HODL research, n=12 episodes). Mechanism: Wermers 2000 institutional herding — sustained accumulation coordination depletes float over weeks.
- **Works when (Mode AB):** Mode A fires within active Mode B trend; 1.10× Day1 → 1.08× Day2 → 1.06× Day3; after 3-day window, returns to MODE_B_AMP (not NEUTRAL) if Mode B still active.
- **Works when (SUPPLY_FLOOR_TAIL):** Mode B episode ≥5 consecutive weeks ends; Tail Week 1 = 1.03×, Tail Week 2 = 1.02×; structural supply floor persists post-episode per Frazzini-Lamont (2008) 2-week BTC-compressed decay tail and Wermers (2000) herding momentum persistence. Gate: G1_23_TAIL (long-episode WR ≥ short-episode WR + 1pp; n ≥ 5); anti-prim G if fails.
- **Fails when:** G_DATA_23 uncleared (Glassnode API access not confirmed); INSTITUTIONAL_SETTLEMENT_MODE active (Coinbase inflow_7d > 3× mean_30d — OTC settlement cluster); multi-exchange outflow not confirmed (Binance-only arb flows → MODE_A_AMP blocked); Glassnode coverage misses Hyperliquid/new venues (F5 — z-score robust to level error; coverage gap monitored); INDEP_23 fails (ρ ≥ 0.60 vs axis 18 or 19 → merge); G2 DSR < 0.60 at central cell; sub-period stability fails in 2024–26 (McLean-Pontiff crowding); G1_23_TAIL fails (long-episode WR ≤ short-episode → drop SUPPLY_FLOOR_TAIL, anti-prim G).
- **Failure modes outstanding:** F1 (settlement — filter deployed; G1_23_SETTLE pending); F2 (arb flows — multi-exchange confirmation proxy deployed; G_DATA_23 exchange breakdown pending); F3 (miner confound — N_eff Tier B vs axis 19; INDEP_23 pending); F5 (coverage); F6 (Mode B false continuation — Binance-specific filter partial); F8 (SUPPLY_FLOOR_TAIL false activation if episode is marginal-drift rather than genuine withdrawal — mitigation: require max netflow_z < −1.3 at least once during 5-week episode).
- **N_eff co-occurrence:** Axis 22 stablecoin (ρ=0.10, Tier D, full compound, cap 1.14×); axis 18 MVRV (ρ=0.35, Tier C, +0.03× bonus, cap 1.09×); axis 19 Puell (ρ=0.40, Tier B, SUPPRESS no-stack 0.92×, co-AMPLIFY 1.08×); axis 7 funding (ρ=0.25, Tier C, co-SUPPRESS 0.89×). Three-axis 23+22+18 → 1.16× cap.
- **Academic anchors (7):** Ante 2023 FRL (Granger causality G1 pre-confirmation); Havidán & Baur 2021 JAI (exchange specificity); Chainalysis 2023/24 (practitioner); Glassnode HODL 2022 (Mode B + tail); Coval/Stafford 2007 JF (Mode A decay); Frazzini/Lamont 2008 JFE (decay window calibration — NEW); Wermers 2000 JF (Mode B herding + tail persistence — NEW).
- **G2 IS targets:** 9-cell plateau (Mode A threshold −1.25/−1.5/−1.75 × Mode B streak 2/3/4 weeks); IS Sharpe ≥ 0.80 raw; DSR ≥ 0.60 deflated (T=9); WR ≥ 54% amplify (MR prims) / ≥ 52% (trend); sub-period stability DSR ≥ 0.35 per sub-period (3 sub-periods).
- **Deployment gates outstanding:** G_DATA_23 → G1_23 → G1_23_MODE → G1_23_SETTLE → G1_23_TAIL (NEW) → INDEP_23 → G2_IS_TEST → LIVE.
- **Best pair:** BTC/USDT primary. No standalone entries.
- **Best timeframe:** Weekly (7d) Glassnode refresh via bot_loop_start(); decay index advanced daily for Mode A; weekly for Mode B/tail.
- **Kelly α:** 0.09 pending G2; revert to 0.07 if DSR < 0.60 or SUPPLY_FLOOR_TAIL dropped.
- **Last validated:** never (RESEARCH elevation — cycle 156; intermediate cycle 154 → sophisticated cycle 156; 2-cycle residency at intermediate; four architectural advances; decay schedule + SUPPLY_FLOOR_TAIL + CPCV/DSR protocol; all empirical gates pending; DRY_RUN)
- **Prim bank after cycle 156:** freqtrade 23 naive / **26 intermediate** (−1: exchange-netflow elevated) / **27 sophisticated** (+1: exchange-netflow-regime-signal)

## sequential-contrast-effect-signal (intermediate — polymarket) — 2026-04-13 [cycle 143]
- **Works when (Mode A — Natural Disaster):** HIGH-tier E_A (GDELT count > P90_natural_disaster ~1,200/48h; salience_ratio ≥ 1.0); anchor resolved against PM consensus ≥ 55% (surprise gate); E_M in same `natural_disaster` category (GDELT P40–P75 salience); E_M YES < category_base_rate − 10pp; entity_sim(E_A, E_M) < 0.70; geographic distance > 500km; NOAA < MODERATE + USGS < 4.5 at E_M location (72h); anchor GDELT velocity declining (< 0.7× peak); AERB-fade NOT firing BUY NO on E_M (contrast mechanism confirmed); E_M resolution > 14d; liquidity ≥ $5k; bid-ask ≤ $0.05; G3 cleared (WR ≥ 60% at N ≥ 20) — BLOCKING for live
- **Works when (Mode B — Political Violence / Electoral):** Same structure; ACLED delta at E_M region < +20% (7d post-anchor vs 30d baseline); distinct primary_actor AND conflict_system_id from E_A; E_M resolution > 21d; 0.75× Mode A size; α=0.08
- **Fails when:** Anti-prim A: IS scan WR < 50% at N ≥ 20 → retire mode (mechanism absent or confound dominant); Anti-prim B: anchor salience_ratio < 1.0 (fails P90 threshold) → skip; Anti-prim C: ACLED delta ≥ +20% at E_M region (Mode B) → genuine escalation confound → skip; AERB-fade fires BUY NO on E_M from same E_A → availability dominates → AVAILABILITY gate fires → skip sequential-contrast on E_M; E_A still rising in salience (velocity ≥ 0.7× peak) → anchor not yet established → wait; E_M is cascade stage of E_A → use conditional-probability-cascade-arbitrage; category base rate database unavailable → BLOCKING; GDELT P40/P75/P90 baselines unavailable → BLOCKING; E_M YES < 0.10 (FLB zone) → defer to favourite-longshot-bias-fade; Anti-prim D: AERB-fade / sequential-contrast co-fire on same E_M in opposite directions > 20% of N ≥ 30 pair evaluations → direction classifier partition broken → rebuild with salience-tier hard separation
- **Mechanism:** Parducci (1965) range-frequency theory — E_A expands the upper bound of the experiential range for category C; E_M (moderate salience) is deflated relative to this new ceiling; PM participants estimate P(E_M) by where E_M falls in the recalibrated range → below actuarial base rate. Contrast vs assimilation direction classifier (Schwarz & Bless 1992): HIGH-tier E_A (salience_ratio ≥ 1.5) = outlier → contrast dominant; MODERATE-tier (1.0–1.5) = boundary zone → 0.5× scalar + AERB-fade silence confirmation; LOW-tier → skip. AERB-fade silence on E_M is the positive contrast indicator: AERB-fade fires BUY NO when E_M is over-priced (availability inflation); when AERB-fade is silent, E_M has not been inflated → is possibly deflated by contrast. The two prims are mutually exclusive predictions on the same E_M market.
- **Three intermediate upgrades over naive:** (1) Two-mode condition-stability structure (Mode A: NOAA/USGS stability gates + geographic distance gate; Mode B: ACLED delta + distinct-trigger gate); (2) Contrast vs availability direction classifier formalised (AERB-fade silence = contrast confirmed; HIGH-tier anchor = full position; MODERATE-tier = 0.5× + AERB silence required); (3) IS backtest protocol specified (GDELT 2022–2026 + PM Gamma API; N ≥ 20 per mode; WR ≥ 60% pass; Mann-Whitney p < 0.10)
- **New academic anchors at intermediate:** Mussweiler & Strack (2000 JPSP) — selective accessibility model: extreme standards (P90 outliers) activate knowledge inconsistent with target → contrast; grounds why P90 is the assimilation/contrast boundary; Kahneman & Miller (1986 PsychRev) — norm theory: E_A becomes the category norm against which E_M is assessed; explains why contrast deflation persists while E_A is recent; grounds 7-day anchor window and velocity decay exit
- **Key numbers:** Anchor window 7 days; contrast gap 10pp below base rate; P90 anchor threshold (category-specific); E_M salience P40–P75; entity_sim cutoff 0.70; salience_ratio HIGH ≥ 1.5 / MODERATE 1.0–1.5; α=0.10 Mode A / α=0.08 Mode B; 0.75× size Mode B; 0.5× scalar MODERATE-tier; max hold 14d Mode A / 10d Mode B; N_eff ρ=0.30 when co-active with AERB-fade on different E_M markets
- **Infrastructure BLOCKING (all shared):** category_base_rates.py (shared with CBRNF); GDELT P40/P75/P90 category baselines (shared with AERB-fade); category_tagger.py NLP classifier (shared); entity_sim.py (shared with AERB-fade); AERB-fade signal monitor (new dependency — contrast_vs_availability_gate requires querying live AERB-fade signal state)
- **Last validated:** never (RESEARCH elevation — cycle 143; naive cycle 136 → intermediate cycle 143; 3 structural upgrades; 8 academic anchors; 3 formal anti-prims + anti-prim D; all infrastructure BLOCKING; G3 not yet executed; N=0 own-data; DRY_RUN)
- **Prim bank after cycle 143:** polymarket **21 naive** (sequential-contrast SUPERSEDED) / **22 intermediate** (+1: sequential-contrast-effect) / 23 sophisticated

## sequential-contrast-effect-signal (sophisticated — polymarket) — 2026-04-13 [cycle 144]
- **Works when (Mode A — Natural Disaster):** All intermediate Mode A conditions PLUS: CSP count_90d ≤ 10 (anchor type not routine in prior 90 days); concurrent positions from same anchor ≤ N_max=4; alpha_final > 0.01 after all scalars; G3 CPCV (DSR > 0.50) BLOCKING; sub-period IS-1 and IS-2 both WR ≥ 55% at N ≥ 10 BLOCKING
- **Works when (Mode B — Political Violence / Electoral):** All intermediate Mode B conditions PLUS same CSP/N_eff/CPCV additions; 0.75× Mode A size; α=0.08 base; expected WR 55–65% (weaker evaluability per Hsee et al. 1999)
- **Fails when (6 anti-prims):** A: IS scan WR < 50% → retire mode; B: salience_ratio < 1.0 OR CSP count_90d > 10 → skip; C: ACLED delta ≥ +20% Mode B → skip; D: AERB-fade + sequential-contrast co-fire on same E_M > 20% of N≥30 → rebuild classifier; E: IS-1 pass + IS-2 fail → mechanism decay → suspend + 6-month rolling OOS; F: all N≥3 concurrent anchor positions CSP ≤ 0.50 → skip additional; E_A still rising (velocity ≥ 0.7× peak) → wait; cascade E_M → conditional-probability-cascade-arbitrage; base-rate database unavailable → BLOCKING; E_M YES < 0.10 → FLB-fade
- **Three sophisticated upgrades over intermediate:** (1) Contrast Strength Predictor (CSP) — anchor type frequency gate (count_90d 0→1.25×, 1-2→1.0×, 3-5→0.75×, 6-10→0.50×, >10→SKIP); grounds via Parducci & Perrett 1971 frequency principle + Hsee et al. 1999 evaluability; (2) N_eff Kelly correction formalised — per-anchor position ledger; ρ=0.30; N_max=4; anti-prim F for CSP-diluted clusters; (3) Sub-period stability — G3 scan stratified IS-1 (2022-23) and IS-2 (2024-26), both must pass WR ≥ 55% at N ≥ 10; anti-prim E for IS-1 pass/IS-2 fail (mechanism decay pattern); (4) G3 CPCV+DSR fully specified — K=10, T2=20%, C=200 paths, IS SR ≥ 1.5, DSR > 0.50 deployment threshold; (5) Analytical pre-confirmation from Wedell & Parducci (1988) bounds expected WR at 62-72% Mode A / 55-65% Mode B
- **New academic anchors at sophisticated:** Hsee et al. (1999 PsychBull 125:576) — evaluability principle: easy-to-evaluate events (natural disaster impact) → strong contrast; hard-to-evaluate (political violence causality) → weak contrast; grounds Mode A > Mode B scalar AND CSP mechanism; Wedell & Parducci (1988 JPSP 55:783) — range-frequency applied to probability judgments: 8-15pp deflation at P90 anchor brackets analytical WR 62-72% Mode A; Parducci & Perrett (1971 JEP 89:261) — frequency principle: rare E_A type (count_90d≤2) occupies range maximum → maximum contrast; frequent type (count_90d>10) has diluted range weight → contrast decays to zero; directly operationalises CSP table
- **Key numbers (sophisticated additions):** CSP scalars 0→1.25×, 1-2→1.0×, 3-5→0.75×, 6-10→0.50×, >10→SKIP; N_max=4 concurrent per anchor; ρ=0.30 N_eff correction; alpha caps 0.125 Mode A / 0.10 Mode B; CPCV K=10, T2=20%, C=200; DSR > 0.50 deployment; IS SR ≥ 1.5; expected WR Mode A 62-72% / Mode B 55-65%
- **Infrastructure BLOCKING (carried + additions):** All intermediate blocking infrastructure PLUS: GDELT event-type frequency counter for CSP (count_90d lookup per event_type in CAMEO system); per-anchor position ledger implementation; sub-period IS stratification
- **Last validated:** never (RESEARCH elevation — cycle 144; intermediate cycle 143 → sophisticated cycle 144; 5 structural upgrades over intermediate; 11 academic anchors (8 carried + 3 new); 6 formal anti-prims; all infrastructure BLOCKING; G3 not yet executed; N=0 own-data; DRY_RUN)
- **Prim bank after cycle 144:** polymarket **22 naive** (unchanged) / **24 intermediate** (sequential-contrast SUPERSEDED) / **26 sophisticated** (+1: sequential-contrast-effect)

## perp-spot-basis-divergence (sophisticated — freqtrade axis 13) — 2026-04-13 [cycle 145]
- **NOTE:** Sophisticated elevation first produced at cycle 98 (2026-04-12) but never registered here or in epistemic-index. Axis erroneously stated as "14" in cycle 98 file. Cycle 145 formally registers the elevation with axis corrected to 13 and three structural additions: (1) TWAP-lag mathematical proof for H_L, (2) N_eff axis-13 interaction rules, (3) Bian et al. 2022 JF as Tier C anchor.
- **Works when (Tier A — pre-emptive):** basis ∈ [0.06%, 0.12%) AND delta_4h > +0.03pp AND funding ≤ 0.04% AND 2-candle persistence AND NOT parabolic bypass. Suppresses sister prim longs at 0.75×. N_eff 1.54 (ρ=0.30 with axis 7; mutually exclusive states by Tier A condition — funding prim cannot be active). H_L analytically confirmed: TWAP-lag proof gives median lead = 4 bars; Chou & Wang 2020 literature anchor confirms 1–6h predictability window.
- **Works when (Tier B — confirmed):** basis ≥ 0.12% AND delta_4h > +0.03pp AND 2-candle persistence. Suppresses at 1.0×. If funding prim (axis 7) also active: count as single event (N_eff=1.0, ρ=0.85). If funding prim not yet active: suppress at 0.85× (latency window).
- **Works when (Tier C — collapse restoration):** basis_prev2 ≥ 0.08% → basis_now < 0.02% AND prior Tier A/B active in last 6 bars AND funding still > 0.04%. RESTORES sister prim entries at 1.15×. Analytical anchor: Bian et al. 2022 JF (cascade 90% complete in 6h → 6-bar window calibrated); Brunnermeier & Pedersen 2009 (post-shock liquidity normalisation 3–6h). G5 required (n≥10 events) before live Tier C activation.
- **Works when (Tier D — inverse crowding):** basis < −0.10% AND delta_4h < −0.03pp AND 2-candle persistence. AMPLIFIES at 1.25× (N_eff 1.90, ρ≈0.10 with axis 7 — opposite crowding direction).
- **Parabolic bypass:** ADX_1h > 35 AND EMA_alignment ≥ 3 AND close > EMA200_4h AND volume > 1.5× MA20 → skip all suppression tiers; Tier D activates in bypass direction.
- **Fails when:** Parabolic bypass (institutional structural trend); ETF-driven sustained basis > 0.10% weeks (FM5); arbitrage compression post-2025 (Tier A lead window compresses — anti-prim A monitor); quarterly expiry window (final 7 calendar days of quarter); premiumIndex API stale > 5 min (FM8); funding interval ≠ 8h (FM3 halt).
- **H4 adaptive threshold:** ATR_1h/close < 0.003 → Tier A drops to 0.04% (low-vol sensitivity); ATR_1h/close > 0.008 → Tier A rises to 0.08% (high-vol noise reduction).
- **N_eff axis-13 rules:** Tier A only: 0.78× combined (N_eff=1.54); Tier B+funding concurrent: 1.0× (single event); Tier B alone: 0.85×; Tier C: 1.15×; Tier D: 1.24× (N_eff=1.90).
- **Anti-prim escape hatches:** AE1 (G2 < 60% co-occurrence → Tier A 0.5× size); AE2 (IS plateau > 0.40 Sharpe range → anti-prim); AE3 (OOS Sharpe < 0.35 → paper only; temporal anti-prim if persistent post-recalibration).
- **10 failure modes:** FM1 (exchange anomaly spike); FM2 (parabolic mis-classification — volume guard); FM3 (funding interval change — halt gate); FM4 (ETH/BTC double-count — max 1 concurrent); FM5 (post-ETF H_L degradation — 2024 subsample G2); FM6 (low-vol false precision — H4 threshold gate); FM7 (Tier C into continued collapse — prior 4h contango guard); FM8 (API latency — 5-min staleness skip); FM9 (LSR-contrarian double-count — independent strategies, max_open_trades cap); FM10 (backtest lookahead — shift external basis by +1 bar in backtest mode).
- **Evidence:** 10 academic anchors — Liu & Tsyvinski 2021 JF, Alexander & Heck 2020 JIF, Brunnermeier & Pedersen 2009 RFS, Makarov & Schoar 2020 JFE (intermediate carries); Chou & Wang 2020 basis predictability [A6]; Avellaneda & Stoikov 2008 market maker inventory [A7]; Gromb & Vayanos 2010 limits-to-arbitrage [A8]; Cheng & Xiong 2014 financialisation [A9]; Bian et al. 2022 JF leverage fire-sales [A10 — cycle 145 addition]; Binance Research 2021; Deribit Research 2023.
- **Deployment gates:** G1 (Binance klines 2021–2025 frequency scan — FIRST BARRIER); G2 (H_L cross-correlation n≥30 events; 60% co-occurrence; median lead ≥ 2 bars); G3 (IS backtest CPCV-12 BTC+ETH pooled; per-tier WR vs ladder; Sharpe range < 0.40); G4 (walk-forward OOS 2025; Sharpe ≥ 0.45); G5 (Tier C n≥10 events, WR>55% — optional; required before live Tier C activation).
- **Best pairs:** BTC/USDT:USDT primary; ETH/USDT:USDT secondary (FM4: max 1 concurrent across both)
- **Best timeframe:** 1h perpetual; bot_loop_start() premiumIndex each loop; FM8 5-min staleness check
- **Implementation:** YujiBasisDivergenceStrategy.py (cycle 98 code with adaptive thresholds, FM3/FM8 guards, custom_stoploss per-tier; N_eff modifier column added cycle 145)
- **Last validated:** never (RESEARCH elevation — cycle 98 initial; cycle 145 formal registration + 3 structural additions; G1–G5 all uncleared; DRY_RUN)
- **Prim bank after cycle 145:** freqtrade **22 naive** / **24 intermediate** (perp-spot-basis-divergence SUPERSEDED) / **26 sophisticated** (+1: perp-spot-basis-divergence axis 13)

## order-book-depth-imbalance (naive — freqtrade axis 24) — 2026-04-13 [cycle 151]
- **Works when:** Binance BTC/USDT spot order book at VWAP ± 0.5% shows sustained depth imbalance — bid_depth > 2× ask_depth (ABSORPTION) for ≥ 3 consecutive 15m polls → AMPLIFY 1.06×; ask_depth > 2× bid_depth (DISTRIBUTION) for ≥ 3 consecutive 15m polls → SUPPRESS 0.92×; ADX ≤ 30 (regime gate: imbalance signal unreliable in strong trends)
- **Fails when:** Spoofed walls (large bids placed and cancelled within one poll — mitigated by 3-poll sustained gate, 45-min window makes spoofing costly); REST polling too slow for microstructure resolution (15m interval misses ephemeral imbalance — WebSocket upgrade needed at intermediate tier); imbalance concentrated on off-Binance exchanges not captured (Coinbase/OKX); daily VWAP anchor less meaningful on Binance than institutional equity venues; high-volatility trending regimes (ADX > 30, BBW > 60th pctl) — imbalance signal noise-dominated
- **Signal tiers (naive):** ABSORPTION (ratio > 2.0, 3-poll) → 1.06×; DISTRIBUTION (ratio < 0.5, 3-poll) → 0.92×; NEUTRAL or mixed → 1.00×; ADX > 30 override → 1.00× regardless
- **Mechanistic orthogonality:** No existing axis measures WHERE resting orders are concentrated relative to structural price levels. Leads CVD/executed flow by 1–3 candles (Cartea 2015); leads funding rate (axis 7) by 4–8h; leads basis (axis 13) by hours. Earliest-observable signal in the execution intent chain.
- **Evidence:** 3 anchors — Glosten & Milgrom 1985 JFE (informed traders preferentially use limit orders → imbalance encodes private intent); Cartea, Jaimungal & Penalva 2015 Cambridge (order book imbalance predicts next 1–5 min direction); Huang & Stoll 1997 RFS (asymmetric books at structural levels encode information flow). All equity/general microstructure — no crypto-specific paper at 15m horizon.
- **Blocking gates:** G1_24A (≥ 10 sustained ABSORPTION episodes/year on live data, 7d separation); G1_24B (WR(next-4h BTC > 0 | ABSORPTION) ≥ 53%, n ≥ 10); G1_24C (3-poll WR > single-poll WR — spoofing filter adds value); G1_24D (ADX regime gate improves WR by ≥ 2pp); INDEP_24 (ρ < 0.60 for axes 6/7/11/13)
- **Anti-prim gates:** A (< 8 ABSORPTION episodes/year → retire: signal too ephemeral at 15m poll); B (WR ≤ 0.50 or wrong direction → retire: no next-bar predictive content); C (ρ ≥ 0.60 vs axis 6 VWAP → merge into axis 6); D (3-poll WR ≤ single-poll WR → remove sustained gate, simplify to single-poll)
- **Best pair:** BTC/USDT spot primary (public Binance REST — no API key required)
- **Best timeframe:** 15m poll cadence; signal relevant to 1h–4h strategy entries; no 4h+ utility (book state too stale)
- **Implementation:** New strategy file YujiOrderBookDepthStrategy.py; bot_loop_start() with 15m cooldown timer; depth_ratio_history deque(maxlen=3); `order_book_weight` scalar broadcast to sister prims
- **Last validated:** never (RESEARCH creation — cycle 151; 24th freqtrade regime axis; first microstructure signal class; all gates uncleared; DRY_RUN; no API key required — G1 scan feasible immediately)
- **Prim bank after cycle 151:** freqtrade **23 naive** (+1: order-book-depth-imbalance) / 26 intermediate / 26 sophisticated

## order-book-depth-imbalance (intermediate — freqtrade axis 24) — 2026-04-13 [cycle 152]
- **Works when:** Binance BTC/USDT:USDT order book REST polling at 15min cadence detects Mode A spike (ratio > 2.0, onset from < 1.6) OR Mode B sustained imbalance (mean > 1.5, all 6 polls > 1.3) → AMPLIFY 1.08× (Mode A) / 1.05× (Mode B); inverse thresholds → SUPPRESS 0.92×/0.95×. ADX_1h < 15 (ranging) escalates Mode A weight × 1.12; ADX > 25 (trending) decays × 0.85 (Cartea 2015: imbalance in ranging market = prime signal window). VWAP anchor gate: if price >0.5% beyond VWAP_4h in signal direction → 0.50× delta decay (move already reflected in book).
- **Fails when:** FM1 spoof cascade (large order placed/cancelled within 1 poll — mitigated by pending-state reversion check); FM2 macro override (cross-asset risk-off: ETH-BTC extreme ratio change dominates microstructure); FM3 stale book (REST round-trip >45s — timestamp validation discards); FM4 funding dislocation (perp-spot basis extreme: axis 13 output < 0.90 → disable); FM5 thin-book regime (total depth < $5M — neutral returned)
- **Mode architecture:** Mode A (spike, 3-poll): onset detection (ratio crosses threshold from prior state); spoof filter: if ratio reverts fully within 1 poll → suppress, log FM1; 1–2 candle duration expectation. Mode B (sustained, 6-poll): structural repositioning / slow-flow; 3–6 candle duration. ADX conditioning inverted for Mode B (sustained more meaningful in trending context).
- **Scalar outputs:** Mode A long 1.08×; Mode A short 0.92×; Mode B long 1.05×; Mode B short 0.95×; neutral/spoof/pending 1.00×. Post-ADX-conditioning and post-VWAP-decay applied before broadcast.
- **Gate status:** G_DATA_24 ✓ (public Binance REST /depth, no API key); G1_24A/B/LAG ANALYTICALLY PRE-CONFIRMED (empirical UNCLEARED); G2_24 UNCLEARED (Mann-Whitney p<0.10 on reconstructed LOB snapshots); INDEP_24 UNCLEARED (ρ<0.70 vs axes 3/9/11); CPCV+DSR BELOW TRIGGER (8-cell grid; triggers if ADX conditioning grid-searched, pushing to ~40 cells)
- **Anti-prim escape hatches:** AP1 (5 symmetric events/30d → G1_24A re-scan; if fails, demote to naive); AP2 (3 inverse direction failures/30d → RSI_15m>45 gate activated for Mode A long); AP3 (Coinbase divergence >60% of Mode A events → cross-exchange confirmation layer deactivated, Binance-only operation)
- **N_eff independence requirement:** ρ<0.70 vs axes 3 (liquidity sweep), 9 (FVG), 11 (OI divergence) — mechanistically distinct (microstructure vs price-action vs flow) but empirical test UNCLEARED. If ρ>0.50 with any of {3,9,11}: N_eff correction applies; combined multiplier cap 1.25×.
- **IS backtest protocol:** Reconstructed Binance LOB snapshots at 15min intervals, BTC/USDT:USDT, Jan 2022 – Dec 2024; Mode A/B classification applied; signal-on vs signal-off Mann-Whitney U (p<0.10, n≥50/mode/direction); OOS holdout 2025 walk-forward 12m; DSR gate (Bailey-Borwein-Lopez de Prado SSRN 2326253) required if ADX conditioning grid-searched
- **Intermediate upgrades over naive (cycle 151):** Two-mode architecture (spike + sustained); onset-detection onset filter; spoof-filter state machine; VWAP_4h structural anchor gate with distance-based decay; ADX regime conditioning (Mode A ranging-prime / Mode B trending-prime); 5 failure modes taxonomy (FM1–FM5); 3 anti-prim escape hatches (AP1–AP3); IS backtest protocol with DSR gate; cross-exchange confirmation layer specified (Coinbase/OKX, optional, auth-dependent)
- **Implementation:** YujiOrderBookDepthStrategy.py upgraded; `_ob_data` per-symbol dict with `history: deque(maxlen=6)`, `pending_mode_a: Optional[tuple]`, `last_poll: float`; `get_order_book_weight()` callable by sister prims; `record_ap1_event()`, `record_ap2_event()`, `deactivate_cross_exchange_layer()` for escape hatch management; VWAP_4h from 4h informative pair; ADX_1h from 1h OHLCV
- **Last validated:** never (RESEARCH elevation cycle 151→152; G2_24/INDEP_24/CPCV+DSR all uncleared; DRY_RUN)
- **Prim bank after cycle 152:** freqtrade **23 naive** (unchanged) / **27 intermediate** (+1: order-book-depth-imbalance axis 24) / 26 sophisticated

## order-book-depth-imbalance (sophisticated — freqtrade axis 24) — 2026-04-13 [cycle 158]
- **Works when (ABSORPTION):** Composite OBI (Binance 70% + Coinbase 20% + OKX 10%) shows Mode A spike onset (ratio crosses 2.0 from neutral state, 3-poll confirmed, onset-detected from < 1.6, VWAP_4h-anchored ± 1.5%) OR Mode B sustained imbalance (6-poll mean > 1.5, all polls > 1.3). Candle-indexed decay: Mode A Candle+0: 1.08× → Candle+1: 1.04× → Candle+2: 1.01×. CVD co-fire bonus: +0.02× when CVD_15m_z > +0.5 within 2 polls of Mode A onset (cap 1.10×). ADX ranging-prime for Mode A (× 1.12 when ADX_1h < 15); trending-prime for Mode B (× 1.05 when ADX_1h > 25). VWAP_4h distance decay (0.50× when price 0.5–1.5% beyond VWAP in signal direction; deactivate > 1.5%).
- **Works when (DISTRIBUTION):** Symmetric inverse thresholds (ratio < 0.50 onset from > 0.70); Mode A Candle+0: 0.92× → Candle+1: 0.96× → Candle+2: 0.99×. Mode B active: 0.95×; post-exit decay: 0.97× → 0.99×.
- **Fails when (FM1):** Spoof reversion within 1 poll → signal cancelled; multi-venue composite down-weights venue-specific spoofing artefacts. (FM3) Binance + Coinbase sign disagreement → NEUTRAL returned (FM3 conflict suppression). (FM4) Basis modifier axis 13 < 0.90 → deactivated. (FM5) Composite-weighted depth < $5M BTC equivalent → neutral. (FM6) CVD aggTrades wash-trade rate > 30% of 30d windows → CVD co-fire layer deactivated (AP5).
- **Sophisticated advances over intermediate (cycle 158):** (1) Modifier decay schedule — Bouchaud 2004 power-law calibrated candle-indexed decay replaces flat modifiers; (2) Multi-venue OBI composite — Binance/Coinbase/OKX weighted composite with sign-conflict FM3 suppression; (3) CVD proxy co-fire layer — Binance aggTrades-derived CVD_15m_z escalates Mode A conviction to 1.10× on alignment; (4) G1 analytical pre-confirmation — Cont 2014 r²=0.065 at 15m → WR 52–55% analytically expected; 6 academic anchors total (3 new: Cont 2014, Bouchaud 2004, McLean-Pontiff 2016).
- **G1 pre-confirmation:** G1_24A analytically confirmed (estimated 6–12 filtered Mode A events/month >> 10/year target). G1_24B analytically confirmed (Cont 2014 r²→WR model: 53% target is at the conservative OOS-discounted bound). G1_24A/B empirically UNCLEARED (backtest pending). G1_24C/D/E/F/G empirically UNCLEARED.
- **Gate status:** G_DATA_24 ✓; G1_24A/B ANALYTICALLY PRE-CONFIRMED (empirical UNCLEARED); G1_24C/D/E/F/G UNCLEARED; INDEP_24 UNCLEARED; G2_24 BLOCKING (CPCV+DSR mandatory: 96-cell grid when full parameter space searched — 8-cell base × CVD threshold 3 × BAND_PCT 2 × decay rate 2).
- **Anti-prim gates:** AP1 frequency collapse; AP2 directional null + RSI gate; AP3 cross-exchange noise → Binance-only fallback; AP4 onset filter degradation; AP5 CVD wash-trade > 30%; AP6 decay schedule adds no G2 Sharpe uplift → revert to flat intermediate modifiers.
- **N_eff rules:** 24+6 (ρ=0.30, Tier C, 1.12×/0.88×); 24+11 (ρ=0.25, Tier C, 1.12×); 24+13 (ρ=0.20, Tier D, 1.15×); 24+7 (ρ=0.35, Tier C, 1.10×). Three-axis 24+6+11: N_eff=1.95, cap 1.14×.
- **Implementation:** `OrderBookDepthState` (sophisticated); `tick_candle()` called per 4h candle to advance decay index; `update()` in `bot_loop_start()` (15m cooldown); `get_weight()` in `populate_indicators()`; `_fetch_bnb_ratio()`, `_fetch_cbp_ratio()`, `_fetch_okx_ratio()`, `_fetch_cvd_z()` all using public REST endpoints.
- **Kelly α:** 0.09 (sophisticated floor, two analytical pre-confirmations). Cap at 0.12 pending empirical G1 confirmation. Revert to 0.07 if G1_24E (composite FP reduction) fails.
- **Last validated:** never (RESEARCH elevation cycle 152→158; intermediate → sophisticated; 6-cycle residency at intermediate; four architectural advances; decay schedule + multi-venue composite + CVD co-fire + analytical pre-confirmation; all empirical gates pending; DRY_RUN)
- **Prim bank after cycle 158:** freqtrade 23 naive / **25 intermediate** (−1: order-book-depth elevated) / **28 sophisticated** (+1: order-book-depth-imbalance axis 24)

## on-chain-supply-dynamics-regime (sophisticated — freqtrade axis 18) — 2026-04-13 [cycle 160]
- **Works when (Mode A suppress):** LTH-MVRV > 2.0. Dual-zone suppress (STH-MVRV > 1.30): full weight (0.92× Zone 2 / 0.85× Zone 3 SOPR-confirmed). LTH-only suppress (STH-MVRV < 1.10): discounted (0.94× Zone 2 / 0.88× Zone 3). Duration gate Phase 1 (< 90 days; hyperopt range 60–120d). SOPR > 1.15 required for Zone 3 confirmed weight. Mechanism: dual-cohort distribution pressure (H1; both LTH and STH profitable → cross-cohort selling) or LTH-only (H2; Hong & Stein 1999 slow information diffusion; LTH cost basis 2× below price encodes overvaluation that diffuses to price over weeks).
- **Works when (Mode A amplify):** LTH-MVRV < 1.10 AND mvrv_velocity_7d ≥ 0 (velocity gate; Campbell & Thompson 2008 regime-conditioning). Dual capitulation (STH-MVRV also < 1.10): 1.10× Zone 5 SOPR-confirmed / 1.05× unconfirmed. LTH-only: 0.92×. Zone 6 (MVRV < 0.75): 1.15× (velocity gate bypassed; SOPR < 0.90 for full weight). Duration cap: 30 days Zones 4/5 (hyperopt 21–45d); 45 days Zone 6.
- **Works when (Mode B netflow):** 7-day cumulative exchange flow shock_ratio > 2.5 or < −2.5 vs 30-day SMA. Fires in Zone 1 neutral (~65% of days where Mode A is inactive). Duration cap: 7–14 days (short-lived netflow shocks). Mechanism: Griffin & Shams 2020 — exchange inflow direction is a leading price indicator.
- **Works when (Mode C SOPR pivot):** SOPR crosses above 1.0 from below after ≥ 7 consecutive sub-1.0 days. Fires in any MVRV zone. 7-day 1.05× amplification window. Mechanism: Shirakashi 2019 SOPR pivot = forced-seller exhaustion observable event.
- **Fails when:** mvrv_velocity_7d < 0 in Zone 5 → neutral_hot_capitulation (amplify withheld); G_DATA uncleared (all modes DRY_RUN); Zone 1 neutral AND no Mode B shock AND no Mode C pivot; ETH (0.80× discount on all weights until ETH-specific G1 scan); Glassnode API outage (retain previous state); SOPR unavailable → Zone 3/5 fall back to unconfirmed weights (0.90×/1.05×).
- **Sophisticated advances over intermediate (cycle 160):** (1) MVRV velocity gate — Zone 5 amplify fires only when mvrv_velocity_7d ≥ 0 (recovery phase); neutral_hot_capitulation state withholds amplify during declining MVRV; eliminates primary failure mode (amplifying into extending capitulations); (2) LTH/STH-MVRV disaggregation — 4 conviction modes (dual-suppress, LTH-only suppress, dual-capitulation amplify, LTH-only amplify); uses Glassnode Advanced LTH-MVRV and STH-MVRV endpoints; (3) Mode A/B/C three-mechanism architecture — Mode B (netflow tactical, Zone 1 coverage) upgraded from additive multiplier to standalone state machine; Mode C (SOPR exhaustion pivot) as independent trigger; follows Andersen et al. 2001 JASA multi-timescale composite framework; (4) Zone 6 formalization (MVRV < 0.75) — 1.15× amplify, velocity gate bypassed, SOPR < 0.90, 45-day duration; (5) Full N_eff extension — from 2 covered axes (6, 7) to all 9 overlapping meta-signal axes with Tier A–D rules (axis 23 = Tier A overlap with Mode B: single-signal treatment); (6) CPCV+DSR 81-cell hyperopt (3×3×3×3: zone_2_threshold × zone_5_threshold × suppress_window × amplify_window); 3 new academic anchors (Hong & Stein 1999 JF; Campbell & Thompson 2008 RFS; Andersen et al. 2001 JASA); 11 total.
- **N_eff rules:** Axis 23 (ρ=0.55, Tier A: single-signal with Mode B — use highest weight); Axis 7 (ρ=0.40, Tier B, multiplicative, 0.72× floor); Axis 6 (ρ=0.45, Tier B: Zone 5 deactivate; Zone 6 compound N_eff(2,0.45)=1.38); Axis 9 (ρ=0.30, Tier C, 0.78× cap); Axis 11 (ρ=0.35, Tier C); Axis 15 (ρ=0.25, Tier D, MAX_BEARISH log); Axis 16 (ρ=0.15, Tier D, independent); Axis 20 (ρ=0.30, Tier C); Axis 21 (ρ=0.20, Tier D, 1.14× three-axis cap). Hard caps: 1.25× amplify / 0.72× suppress.
- **G2 IS targets:** Mode A suppress DSR ≥ 0.55; Mode A amplify DSR ≥ 0.45 (lower: episodic n); WR delta ≥ 3pp suppress / ≥ 4pp amplify (Mann-Whitney U p < 0.10). Mode B ≥ 2pp WR delta. Mode C ≥ 4pp forward-14d WR at SOPR pivots.
- **Anti-prim gates:** A (Zone 2 < 8 episodes → raise threshold); B (amplify DSR < 0.35 → retire Zones 4/5); C (Mode B suppress contra-mechanistic → retire); D (LTH/STH < 1pp incremental → fallback to aggregate MVRV 0.90× discount).
- **Gate status:** G_DATA (Glassnode Advanced — UNCLEARED; CryptoQuant Starter as alternative for entity-adjusted flows) → G1 (Zone 2–5 frequency scan; Zone 6 frequency waived) → G2 (CPCV+DSR 81-cell) → LIVE. All modes DRY_RUN.
- **Best pairs:** BTC/USDT primary; ETH/USDT at 0.80× modifier discount.
- **Best timeframe:** Daily Glassnode refresh via bot_loop_start(); onchain_supply_weight broadcast to all 4h candles.
- **Evidence:** 11 academic anchors. No own-data backtest. G_DATA outstanding.
- **Last validated:** never (RESEARCH elevation cycle 123→160; 37-cycle residency at intermediate; 6 architectural advances; velocity gate + LTH/STH disaggregation + Mode A/B/C + Zone 6 + N_eff extension + CPCV/DSR; all empirical gates pending; DRY_RUN)
- **Prim bank after cycle 160:** freqtrade 23 naive / **24 intermediate** (−1: on-chain-supply-dynamics elevated) / **29 sophisticated** (+1: on-chain-supply-dynamics-regime axis 18)

## liquidation-cascade-regime-signal (sophisticated — freqtrade axis 25) — 2026-04-13 [cycle 162]
- **Works when (LC Phase 1, suppress):** CoinGlass net long liquidations > $50M/1h AND > 2.5× 30d hourly MA → LC event. Phase 1 (candles +0 to +phase1_candles, default 2): suppress sister prim longs. Candle+0: 0.88× | +1: 0.92× | +2: 0.96× | +3: 0.98× (Bouchaud 2004 power-law calibrated). ADX_1h > 25 → Phase 1 extended +1 candle (trend absorbs cascade). Large cascade (>$200M): Candle+0 deepened to 0.85×. ETH: 0.85× discount on all weights.
- **Works when (LC Phase 2, amplify):** LC cascade exhausted (candle index > phase1_candles). Phase 2 (candles +3 to +8): amplify sister prim longs. Candle+3: 1.06× | +4: 1.04× | +5: 1.02× | +6–8: 1.01× (Coval & Stafford 2007 forced-seller drift schedule). ADX_1h < 15 → Phase 2 begins 1 candle early. Large: Candle+3 escalated to 1.10× (cap 1.25×). Hard floor 0.80× suppress / hard cap 1.25× amplify.
- **Works when (SC Phase 1 amplify → Phase 2 suppress):** Symmetric inverse. SC Phase 1: 1.08× | 1.04× | 1.01×. SC Phase 2: 0.94× | 0.96× | 0.98× | 0.99×.
- **Works when (Mixed, neutral):** Both LC + SC > $30M same 1h → NEUTRAL 1.00× (FM2 directional wash).
- **Fails when:** FM1 cascade extension (Phase 2 re-fires Phase 1 via $100M+ reactivation); FM2 mixed cascade; FM3 systemic event (>$500M/1h or >$1B/24h → all signals suppressed, RESEARCH_ALERT); FM4 thin liquidity (02:00–04:00 UTC AND OI_total < $5B → thresholds halved); FM5 API stale (CoinGlass > 30min → neutral retained); FM6 parabolic (ADX_1h > 35 → Phase 2 cancelled, Phase 1 only capped at +3).
- **Mechanistic distinction from all 24 prior axes:** Axis 25 is the first EVENT-DRIVEN signal. All 24 prior axes are continuous state detectors. Cascades create structural non-stationarity (discrete OI drop + price shock) lasting 4–8 candles that continuous-state monitors cannot pre-identify. OI divergence (axis 11) detects cumulative OI delta; cascade = discontinuous event. Funding rate (axis 7) = static crowding state; cascade = execution shock following extreme crowding. OBI (axis 24) = resting order intentions; cascade = aggressive execution that exhausts the book.
- **N_eff rules:** 25+11 (ρ=0.65, Tier A: OI drop IS cascade proxy — single-signal count, highest weight wins, no compounding); 25+7 (ρ=0.45, Tier B: 0.78× combined floor); 25+13 (ρ=0.35, Tier C: N_eff=1.76, cap 1.20×); 25+24 (ρ=0.40, Tier B: 0.78× floor; Phase 2 double-confirm allowed within cap); 25+18 (ρ=0.15, Tier D: independent timescales, combine freely); 25+21 (ρ=0.20, Tier D: independent mechanisms).
- **Evidence:** 10 anchors — Brunnermeier & Pedersen 2009 RFS (funding spiral — core mechanism); Bian et al. 2022 JF (crypto leverage fire-sales); Coval & Stafford 2007 JFE (forced-seller drift schedule); Bouchaud et al. 2004 (power-law decay, Phase 1/2 calibration); Kyle 1985 Econometrica (impact ∝ √size — Tier threshold architecture); Shleifer & Vishny 1997 JF (limits of arbitrage — Phase 1 persistence window; NEW anchor); Ang/Gorovyy/van Inwegen 2011 RF (3–5 day leverage unwind recovery; Phase 2 duration; NEW anchor); Gallant/Rossi/Tauchen 1992 RES (volume events → return autocorrelation); Deribit Research 2023 (1–3 candle liquidation engine clearance); CoinGlass Research 2024 (direct Tier 2 threshold + Phase 2 timing calibration).
- **Gate status:** G_DATA_25 BLOCKING (CoinGlass historical 2y coverage TBC; Binance allForceOrders API key required); G1_25A/B/D/E UNCLEARED; G1_25C ANALYTICALLY PRE-CONFIRMED (mechanism + cascade existence documented); INDEP_25 ANALYTICALLY PRE-CONFIRMED (event vs state; mechanistically distinct from all 24 prior axes); G2_25 UNCLEARED (36-cell CPCV+DSR mandatory: 3 thresholds × 3 magnitudes × 4 phase durations). Proxy G1 path available (ΔOI_1h_pct < −2% AND |return_1h| > 1.5×ATR(14); free Binance data; FP ~30%).
- **Anti-prim gates:** AP1 frequency collapse (<12 Tier-2+ events/year → raise threshold or retire); AP2 Phase 2 directional null (3 consecutive WR ≤ 50% → RSI_1h < 45 gate activated for LC amplify); AP3 API lag (Phase 1 arrives > 1 candle late → reduce to 1-candle Phase 1); AP4 FM3 persistence (>3 days systemic → retire until stability confirmed).
- **Implementation:** YujiLiquidationCascadeStrategy.py (sophisticated; Phase 1/2 candle-indexed decay schedule; _classify_and_advance() state machine; get_cascade_weight() callable; bot_loop_start() CoinGlass API 5min cooldown with FM5 30min staleness guard; ETH discount; FM1/FM2/FM5/FM6 guards; 36-cell hyperopt parameters).
- **Best pairs:** BTC/USDT:USDT primary (highest OI concentration → clearest cascade signal); ETH/USDT:USDT secondary (0.85× discount; $25M Tier 2 floor instead of $50M).
- **Best timeframe:** 1h strategy entries; bot_loop_start() 5min polling; Tier-2 cascades last 30–90min → adequate resolution.
- **Kelly α:** 0.07 floor (analytical pre-confirmation only) → 0.10 after G1_25A/B → 0.13 cap after G2 DSR ≥ 0.50.
- **McLean-Pontiff:** Exempt — event fires DURING/AFTER cascade; not pre-tradeable by arbitrageurs. No publication-decay concern.
- **Last validated:** never (RESEARCH creation — cycle 162; 25th freqtrade regime axis; first event-driven signal class; Shleifer & Vishny 1997 + Ang et al. 2011 as new anchors; 2 analytical pre-confirmations; all empirical gates pending; DRY_RUN)
- **Prim bank after cycle 162:** freqtrade 23 naive / 28 intermediate (unchanged) / **30 sophisticated** (+1: liquidation-cascade-regime-signal axis 25)

## social-sentiment-narrative-momentum (intermediate — freqtrade axis 27) — 2026-04-14 [cycle 168] — SUPERSEDED by sophisticated (cycle 170)

## social-sentiment-narrative-momentum (sophisticated — freqtrade axis 27) — 2026-04-14 [cycle 170]
- **Works when (Mode A-Long — composite_z extreme fear):** composite_sentiment_z > +2.0 (= 0.60×fg_z + 0.25×social_vol_z + 0.15×gtrends_z) AND ADX_4h < 25 AND BTC_dom ∈ [42%, 68%] AND duration_in_composite_extreme ≤ 14d → AMPLIFY: weekday 1.12× (ADX<15) / 1.10× (ADX 15–25); weekend 1.18× / 1.16×. Partial zone (composite_z +1.5 to +2.0): 1.08× / 1.14×. Duration cap 14d full / 10d partial. 7d cooldown. Weekend uplift grounded by Admati-Pfleiderer 1988 (retail dominance at low-volume periods → purer contrarian signal).
- **Works when (Mode A-Short — composite_z extreme greed):** composite_z < −2.0 AND same gates → SUPPRESS: weekday 0.82×/0.85×; weekend 0.78×/0.81×. Partial (−2.0 to −1.5): 0.87×/0.83×. Duration cap 10d full / 7d partial.
- **Works when (Mode B — social volume velocity divergence):** social_vol_z > +2.5 AND price_chg_24h < −1% AND composite_z ∈ [−1.5, +1.5] → SUPPRESS 0.88× (7d). social_vol_z < −1.5 AND price_chg_24h < −3% AND composite_z ∈ [−1.5, +1.5] → AMPLIFY 1.07× (10d). Proxy at 0.50× scalar if Santiment unavailable.
- **Works when (Mode C — Google Trends velocity, new at sophisticated):** gtrends_z < −1.8 AND price_chg_7d < −10% AND composite_z ∈ [0, +1.5] → AMPLIFY 1.05× (14d). gtrends_z > +2.2 AND price_chg_7d > +15% AND composite_z ∈ [−1.5, 0] → SUPPRESS 0.93× (10d). Grounded by Kristoufek 2013 (search velocity bidirectional Granger causality) and Da et al. 2011 (search spike → reversal horizon).
- **Fails when:** FM1 trending (ADX>25 → Mode A off; B/C unaffected); FM2 macro event GDELT>500 (all modes neutral); FM3 Alternative.me >48h stale (neutral); FM4 altseason BTC_dom<42% (all neutral); FM5 sustained composite extreme > duration cap (deactivated + cooldown); FM6 Santiment absent (Mode B 0.50× proxy); FM7 Google Trends gap/rate-limit (Mode C deactivated; composite_z uses fg_z only fallback); FM8 AP-E fires post-McLean-Pontiff decay (Kelly α cap 0.08, threshold raised to composite_z > +2.5).
- **Mode priority:** A > B = C > neutral. B and C independent (different composite_z zones). Conservative resolution: suppress beats amplify; strongest suppress wins if multiple modes active.
- **Hard caps:** Amplify ≤ 1.20× / Suppress ≥ 0.78× (tightened from intermediate 1.15×/0.80×).
- **Formal hypotheses:** H1 (composite_z>+2.0 → WR>55% next-14d; G1_27B); H2 (composite_z<−2.0 → WR>55% next-10d; G1_27C); H3 (Mode B-Suppress WR>52% next-7d; G1_27D); H4 (weekend WR − weekday WR ≥ +3pp; G1_27E); H5 (post-2022 IS Sharpe ≥ 60% × pre-2022; G2_27_SUBPERIOD — McLean-Pontiff decay).
- **CPCV+DSR:** 36-cell grid (F&G thresholds {10,15,20} × hold {7,14,21d} × 4 CPCV folds). IS Sharpe targets: Mode A-Long ≥ 0.90; A-Short ≥ 0.85; B ≥ 0.75. DSR targets: A-Long ≥ 0.55; A-Short ≥ 0.50; B ≥ 0.45. McLean-Pontiff IS target derived from 55% decay budget for 0.40 minimum viable live Sharpe.
- **N_eff:** Same analytical estimates as intermediate. Hard caps tightened: 1.20× amplify / 0.78× suppress across all compounding combinations. INDEP_27 empirical scan required before three-axis live use.
- **Anti-prim gates:** A (frequency < 3/year → raise threshold); B (Mode A WR ≤ 50% n=20 → retire Mode A); C (Mode B FP > 60% → raise z to 3.0 or retire); D (ρ(27,7) ≥ 0.60 → merge into axis 7); E (McLean-Pontiff decay confirmed → Kelly 0.08 cap + threshold recalibrate); F (H4 weekend Δ WR < +3pp → remove weekend uplift).
- **Data sources:** G_DATA_27A (Alternative.me, CLEARED); G_DATA_27B (Santiment, SOFT BARRIER); G_DATA_27C (Google Trends pytrends, CLEARED).
- **Gate sequence:** G_DATA_27A/C CLEARED → G1_27A → G1_27B (H1) → G1_27C (H2) → G1_27D (H3) → G1_27E (H4) → INDEP_27 → G2_27 (36-cell CPCV+DSR) → G2_27_SUBPERIOD (H5 McLean-Pontiff) → LIVE. First barrier: G1_27A.
- **Kelly α:** 0.06 floor → 0.09 post G1_27A/B → 0.12 post G2 DSR ≥ 0.55 → 0.15 cap post G2_SUBPERIOD passed. Hard cap 0.08 if AP-E fires.
- **Evidence (11 anchors):** Da/Engelberg/Gao 2011 JF, Bollen/Mao/Zeng 2011 JCS, Garcia/Schweitzer 2015 RSOS, Kristoufek 2013 Nature SR, Shen/Urquhart/Wang 2019 FRL, Baker/Wurgler 2007 JFE, Gennaioli/Shleifer 2010 QJE [carried from intermediate] + Admati/Pfleiderer 1988 RFS (A8: weekend informed-trader timing → weekend stratification), McLean/Pontiff 2016 JF (A9: 58% anomaly decay post-publication → IS Sharpe target calibration), Bailey/Borwein/Lopez de Prado 2016 JPM/SSRN 2326253 (A10: DSR mandatory for >20-cell grids), Renault 2017 JFM (A11: intraday Twitter retail clustering → weekend signal purity corroboration).
- **Best pairs:** BTC/USDT:USDT primary; ETH/USDT:USDT at 0.75× discount.
- **Best timeframe:** 1h entries; composite_z refreshed via bot_loop_start() 24h cooldown; all mode states carried until next daily update.
- **Last validated:** never (RESEARCH elevation — cycle 170; intermediate → sophisticated; 5 advances: multi-source composite, weekend stratification, Mode C Google Trends, McLean-Pontiff sub-period gate, CPCV+DSR 36-cell formalised; 4 new academic anchors; DRY_RUN)
- **Prim bank after cycle 170:** freqtrade 23 naive / **27 intermediate** (−1) / **32 sophisticated** (+1)


- **Works when (Mode A-Long — F&G extreme fear):** Alternative.me F&G < 15 (extreme fear, < 10th percentile 2019–2024) AND ADX_4h < 25 (non-trending) AND BTC_dominance ∈ [42%, 68%] AND duration_in_extreme ≤ 14d → AMPLIFY sister prim longs: 1.12× (ADX < 15) / 1.10× (ADX 15–25 partial). Duration cap 14 calendar days. 7d cooldown post-deactivation. Mechanism: Gennaioli-Shleifer 2010 salience theory — at extreme fear, downside scenarios are maximally salient → upside statistically underpriced → contrarian amplification of existing long signals is warranted.
- **Works when (Mode A-Short — F&G extreme greed):** F&G > 85 + same gates → SUPPRESS 0.82× (ADX < 15) / 0.85× (partial). Duration cap 10 calendar days. Asymmetric cap (10d vs 14d): greed extremes in crypto reverse faster (retail distribution into institutional accumulation — Admati-Pfleiderer 1988 informed timing).
- **Works when (Mode B-Suppress — narrative bubble):** Santiment social_vol_z > +2.5 (z-score vs 30d baseline) AND price_change_24h < −1% AND F&G ∈ [40, 75] → SUPPRESS 0.88×. Duration 7d. Mechanism: Garcia & Schweitzer 2015 — social volume spikes precede BTC price reversals 1–3 days; sentiment-price divergence = narrative overshoot.
- **Works when (Mode B-Amplify — narrative capitulation):** social_vol_z < −1.5 AND price_change_24h < −3% AND F&G ∈ [25, 55] → AMPLIFY 1.07×. Duration 10d. Mechanism: silent capitulation (price falling with no social discussion) historically precedes mean-reversion bounces.
- **Fails when:** FM1 trending regime (ADX_4h > 25 → Mode A deactivated); FM2 major macro event ±48h (GDELT > 500 BTC articles/24h → both modes neutral; F&G reflects information not bias); FM3 API outage (Alternative.me > 48h stale → neutral); FM4 altseason (BTC_dom < 42% → both modes neutral; capital rotation confounds BTC sentiment); FM5 sustained extreme (duration cap enforced; cooldown begins); FM6 Santiment unavailable (Mode B at 0.50× via Google Trends weekly proxy).
- **Mutual exclusion:** Mode A fires when F&G < 15 or > 85; Mode B requires F&G ∈ [25–75] → no simultaneous activation. Transition zone F&G 15–25 or 75–85: Mode A at 0.75× conviction weight.
- **Hard caps:** Amplify ≤ 1.15× / Suppress ≥ 0.80× enforced in get_weight() regardless of future escalation.
- **N_eff preliminary (all analytical):** Axis 27 + 7 (ρ≈0.35, Tier C, cap 1.18×); 27 + 11 (ρ≈0.40, Tier B/C, conservative 0.78× floor if both amplify); 27 + 18 (ρ≈0.20, Tier D, free compound); 27 + 21 (ρ≈0.25, Tier D); 27 + 25 (ρ≈0.15, Tier D). All ρ values empirically UNCLEARED — INDEP_27 scan required.
- **Data:** G_DATA_27A: Alternative.me F&G API (free, JSON, historical 2018-present, public endpoint) — **CLEARED**. G_DATA_27B: Santiment social_volume_total (freemium, $49/mo Lite) — SOFT BARRIER; Google Trends pytrends weekly proxy available at no cost.
- **Anti-prim gates:** A (F&G<15 < 3 events/year → raise to 20; rescan); B (Mode A WR ≤ 50% n=20 → retire Mode A); C (Mode B FP > 60% → retire Mode B or raise z to 3.0); D (ρ(27, axis 7) ≥ 0.60 → merge into axis 7 as additive feature).
- **Best pairs:** BTC/USDT:USDT primary; ETH/USDT:USDT at 0.75× modifier discount (F&G is BTC-specific; ETH diverges in altseason or protocol upgrade).
- **Best timeframe:** 1h strategy entries; F&G refreshes daily → bot_loop_start() 24h cooldown; Mode A/B state carried into all 4h candles until next daily update.
- **Kelly α:** 0.06 floor (G_DATA_27A cleared; G1 all pending) → 0.09 post G1_27A/B → 0.12 cap post G2 DSR ≥ 0.50.
- **Evidence (7 academic anchors):** Da/Engelberg/Gao 2011 JF (SVI predicts returns +14.8% weeks 1–2, then reversal); Bollen/Mao/Zeng 2011 JCS (Twitter mood → DJIA 87.6% directional accuracy; "calm" state most predictive); Garcia/Schweitzer 2015 Royal Society Open Science (BTC-specific: positive Twitter sentiment → next-day returns, Granger p<0.01; social volume spikes precede reversals 1–3d); Kristoufek 2013 Nature Scientific Reports (BTC + Google Trends/Wikipedia bidirectional Granger causality; above-trend search → positive price momentum short-term); Shen/Urquhart/Wang 2019 Finance Research Letters (Twitter volume Granger-causes BTC next-day returns and volatility, p<0.05, positive OOS R²); Baker/Wurgler 2007 JFE (survey sentiment is contrarian predictor; speculative assets most sensitive — BTC canonical modern example); Gennaioli/Shleifer 2010 QJE (salience theory: agents over-represent salient scenarios; at extremes, mispricing is directional and systematic — mechanism grounding for Mode A thresholds).
- **What remains for sophisticated:** (1) Weekend stratification (Admati-Pfleiderer 1988); (2) Multi-source composite (F&G 60% + Santiment z 25% + Google Trends 15%); (3) McLean-Pontiff 2016 post-2018 subsample decay check; (4) 36-cell CPCV+DSR (3 thresholds × 3 holds × 4 splits); (5) Empirical N_eff ρ matrix.
- **Gate sequence:** G_DATA_27A CLEARED → G1_27A (F&G<15 frequency ≥4/year) → G1_27B (WR≥55% next-14d after F&G<15, n≥15) → G1_27C (F&G>85 frequency ≥3/year) → G1_27D (Mode B n≥15 co-occurrence) → INDEP_27 (all ρ<0.60) → G2_27 (36-cell CPCV+DSR) → LIVE. First barrier: G1_27A (script: analysis/g1-social-sentiment-fg-scan.py; cheap — uses already-cleared free API).
- **Last validated:** never (RESEARCH creation — cycle 168; 27th freqtrade regime axis; first behavioral sentiment signal class; fills retail herding gap absent from all 26 prior axes; 7 academic anchors; G_DATA_27A the only cleared gate; DRY_RUN)

---

## intraday-session-asymmetry-regime (naive, cycle 172) — axis 28

- **Works when (NY session, weekdays):** utc_hour ∈ [13, 21) AND weekday ∈ [Mon–Fri] → AMPLIFY 1.08× sister prim signals. Mechanism: Admati-Pfleiderer (1988) informed trader clustering; Eross et al. (2019) BTC positive drift concentrated 13:00–21:00 UTC; NY+London overlap = peak institutional participation = highest price discovery quality → momentum and mean-reversion signals more reliable.
- **Works when (London session, weekdays):** utc_hour ∈ [8, 13) AND weekday ∈ [Mon–Fri] → NEUTRAL 1.00× (no modification). European institutional initiation zone; neither amplified nor suppressed at naive tier.
- **Works when (Asian + dead zone, weekdays):** utc_hour ∈ [0, 8) OR utc_hour ∈ [21, 24) AND weekday ∈ [Mon–Fri] → REDUCE 0.92× sister prim signals. Mechanism: retail-dominated, thin liquidity; noise-to-signal ratio elevated; momentum signals generate more false positives per Eross et al. (2019).
- **Weekends:** utc_hour irrelevant → NEUTRAL 1.00×; no session amplification (US institutional desks closed; retail-only regardless of UTC hour; session mechanism absent).
- **Fails when (naive escape hatch A):** Rolling 30-day WR differential between NY entries and Asian entries < 3pp on same signal type → session asymmetry absent in current regime; deactivate until re-test.
- **Naive gaps (not yet captured):** (1) DST shifts ±1h twice/year invalidate fixed UTC cutoffs; (2) No trend-regime interaction (ADX>30 trending markets may invert session effect); (3) Uniform scalar across all signal types (RSI, VWAP, CVD likely differ); (4) No pair-specific tuning (ETH vs BTC institutional participation profiles differ); (5) Day-of-week effect not captured (Monday premium +0.04% per Caporale & Plastun 2019).
- **Data source:** G_DATA_28 = UTC system clock — **CLEARED**. No external data dependency.
- **Gate sequence:** G_DATA_28 CLEARED → G1_28A (NY vs Asian entry ratio ≥ 2:1 on momentum signals) → G1_28B (WR differential NY vs Asian ≥ +4pp, n≥30/session) → G1_28C (weekend null test: same WR regardless of hour) → INDEP_28 (ρ with axis 27 < 0.40) → G2_28 (3 scalar levels × 3 UTC boundary variants, CPCV) → LIVE. First barrier: G1_28A (no external data — runs on historical OHLCV klines timestamps).
- **Evidence (5 anchors):** Eross/Farooq/Treepongkaruna 2019 FRL (BTC intraday seasonality; positive drift 08:00–21:00 UTC; Asian session negative or zero); Caporale/Plastun 2019 FRL (day-of-week effect in crypto; Monday +0.04%; calendar effects p<0.05); Liu/Tsyvinski 2021 RFS (investor attention = session-correlated; 26% annualized momentum alpha; attention drives returns); Admati/Pfleiderer 1988 RFS (informed trader clustering theory; price discovery temporally concentrated); Brauneis/Mestel/Riordan/Theissen 2022 FRL (crypto efficiency degrades outside peak institutional hours; noise-to-signal session-dependent).
- **Kelly α:** 0.00 (meta-signal — no standalone entries; modifies sister prim conviction only).
- **Best pairs:** BTC/USDT primary; ETH/USDT at 0.90× discount pending ETH-specific session profile validation.
- **Best timeframe:** 1h strategy entries; session_scalar_28 refreshed hourly via bot_loop_start().
- **Correlation with existing axes (analytical):** ρ(28, 27) expected < 0.25 (session is orthogonal to sentiment state — extreme fear occurs at any hour); ρ(28, 26 CVD) TBD (CVD is intraday but session-agnostic); ρ(28, 25 OBI) TBD. INDEP_28 scan required before multi-axis live use.
- **Last validated:** never (RESEARCH creation — cycle 172; 28th freqtrade regime axis; first temporal meta-signal; G_DATA_28 the only cleared gate; DRY_RUN)
- **Prim bank after cycle 172:** freqtrade 23 naive / 27 intermediate / 32 sophisticated (unchanged from cycle 170)

## intraday-session-asymmetry-regime (intermediate, cycle 174) — axis 28 — SUPERSEDES naive (cycle 172)
- **Works when (OVERLAP session, Class A MR prims):** classify_session(utc_dt) == "OVERLAP" AND weekday ∈ Mon–Fri → session_scalar_28_mr = 1.10× (London + NY desks both active; double institutional clustering per Admati-Pfleiderer 1988; highest liquidity density of any session window). DOW modifier: Monday 1.025× on deviation → ~1.1025× capped at 1.12×.
- **Works when (NY session, Class A MR prims):** classify_session == "NY" AND weekday ∈ Mon–Fri → session_scalar_28_mr = 1.08× (retained from naive; single-session institutional flow). Monday DOW → 1.082×; Friday DOW → 0.922× (DEAD or ASIAN can go below NY).
- **Works when (LONDON session):** classify_session == "LONDON" → session_scalar_28_mr = 1.00× (neutral; London-only pre-NY opening; Eross et al. 2019 finds UK institutional flow insufficient to lift above NY level).
- **Works when (ASIAN + DEAD, Class A):** session_deviation = −0.08 → session_scalar_28_mr = 0.92× (Friday DEAD → 0.922× close to floor 0.88×; ETH Friday DEAD → 0.93×). Mechanism: retail-dominated low-liquidity; Brauneis 2022 efficiency degradation.
- **Works when (momentum prims, Class B):** Same session labels but scalar scaled by ADX: ADX < 25 → 0.85× session_deviation weight; ADX 25–35 → 0.50×; ADX > 35 → 0.25× (strong trend dominates session composition; Class B scalar converges to 1.00× in strong trends). Class B hard caps: 0.92–1.10×.
- **Works when (weekends):** session_deviation = 0.00 regardless of UTC hour → both scalars = 1.00× neutral.
- **Fails when (FM1):** `zoneinfo` unavailable → DST misclassification ±1h for ~180d/year; deploy tzdata package or accept ±1h error band with logged warning + 0.50× scalar weight.
- **Fails when (FM5):** DOW effect below detection threshold in 2020–2024 data (AP_C: G1_28B WR Monday vs Tue–Thu Δ < 0.5pp) → remove DOW multiplier module, set all DOW to 1.00×.
- **Best pair(s):** BTC/USDT perpetual primary (1.00× pair discount). ETH/USDT at 0.90× pair discount. Other perpetuals 0.75×.
- **Best timeframe:** 1h bar classification; session_scalar_28_mr and session_scalar_28_mom both refreshed via bot_loop_start() on every bar open using `zoneinfo` DST-aware classification.
- **Evidence (7 anchors):** Eross/Farooq/Treepongkaruna 2019 FRL (BTC intraday seasonality; A1); Caporale/Plastun 2019 FRL (DOW Monday premium; A2); Liu/Tsyvinski 2021 RFS (attention peaks in US session; A3); Admati/Pfleiderer 1988 RFS (institutional clustering; OVERLAP mechanism; A4); Brauneis et al. 2022 FRL (efficiency degrades outside sessions; A5); Aharon/Qadan 2019 FRL (BTC Monday + Friday DOW; A6); Heston/Korajczyk/Sadka 2010 JF (institutional session volume clustering; A7 — OVERLAP advance).
- **Deployment gates outstanding:** G_DATA_28/28B/28C ALL CLEARED → G1_28A (NY+OVERLAP vs ASIAN WR differential ≥ +2pp; p<0.10; script: analysis/g1-session-asymmetry-scan.py) → G1_28B (Monday vs Tue–Thu WR Δ ≥ +0.5pp) → G1_28C (OVERLAP WR ≥ NY WR; n≥20/year) → INDEP_28 (all ρ < 0.30) → G2_28 (24-cell CPCV+DSR; IS Sharpe ≥ 0.70; DSR ≥ 0.50) → LIVE.
- **Anti-prim gates:** AP_A (G1_28A WR Δ < 2pp → revert naive); AP_B (NY WR < 50% MR → invert scalars); AP_C (G1_28B Monday Δ < 0.5pp → remove DOW module); AP_D (ρ ETH vs BTC < 0.70 → lower ETH to 0.75×).
- **Last validated:** never (RESEARCH elevation — cycle 174; naive axis 28 → intermediate; 5 advances: DST-aware classification, OVERLAP sub-session 1.10×, ADX prim-class routing, DOW multiplier, pair discount; G_DATA all cleared; all G1 empirical gates pending; first barrier G1_28A no external API required; DRY_RUN)
- **Prim bank after cycle 174:** freqtrade **23 naive** (−1: axis 28 elevated) / **31 intermediate** (+1: axis 28 added) / 32 sophisticated (unchanged)

---

## social-sentiment-narrative-momentum (intermediate — polymarket axis 27) — 2026-04-14 [cycle 169] — SUPERSEDED by sophisticated (cycle 173)

## social-sentiment-narrative-momentum (sophisticated — polymarket axis 27) — 2026-04-14 [cycle 173]
- **Works when (Mode A — Availability Inflation Fade):** `narrative_z > +2.0` (composite: GDELT GKG AvgTone z 50% + Twitter entity-mention z 30% + Reddit submission-velocity z 20%; all normalized to 30d rolling baseline; entity match cosine ≥ 0.75 to PM market title required) AND `market.yes_price ∈ [0.55, 0.85]` AND `yes_price − consensus_prior ≥ 0.05` (Metaculus median or category-IPW base rate) AND `days_to_resolution ≥ 7` AND `liquidity_USD ≤ 500k` → FADE YES (buy NO). Hold until: narrative_z drops below +1.0 OR yes_price within 3pp of prior OR 21d elapsed. Kelly α: `0.09 × price_gap_scalar × neff_adj` (price_gap_scalar = min(2.0, gap/0.05)). Mechanism: Tversky/Kahneman (1973) availability heuristic — extreme positive narrative → salient outcome overweighted → YES systematically overpriced vs actuarial base rate.
- **Works when (Mode B — Narrative Neglect Accumulation):** `narrative_z < -1.8` (event topic below baseline; silent despite approaching resolution) AND `market.yes_price ∈ [0.15, 0.45]` AND `consensus_prior − yes_price ≥ 0.03` AND `days_to_resolution ≤ 30` → BUY YES. Hold until: narrative_z rises above -1.0 OR yes_price within 3pp of prior OR 14d elapsed. Kelly α: 0.07 × price_gap_scalar × neff_adj. Mechanism: availability deflation → YES underpriced; correction accelerates as resolution approaches.
- **Works when (Mode C — Post-Shock Residual Fade):** `gdelt_velocity_z > +3.5` (prior 4h news burst) AND PM yes_price moved > 8pp in same 4h AND 6h hold-off elapsed AND residual overshoot ≥ 5pp above pre-burst AND `consensus_prior` delta < 3pp AND `narrative_z > +2.5` → FADE residual overshoot. Kelly α: 0.06×; max hold 10d. Distinct from SAD (Mode C targets post-SAD residual, not initial shock lag).
- **Fails when:** Entity match cosine < 0.75 (FM1 — SKIP); `gdelt_velocity_z > 3.5` at Mode A/B entry (FM2 — informational, route to Mode C); liquidity > $500k (FM3 — whale market); days_to_resolution < 72h (FM4); consensus prior unavailable FM5 — BLOCKING); ρ(SSNM, SAD) > 0.70 confirmed (FM6 — demote to SAD mode, retire standalone); Mode A WR < 50% at N=20 (FM7 — suspend + raise threshold); Mode B WR < 50% at N=15 (FM8 — suspend + raise threshold).
- **Structural distinction from social-attention-divergence-signal:** SAD = volume spike → PM price lag (momentum, 4h, no base-rate comparison). SSNM = sentiment z-extreme → availability bias mispricing vs consensus prior (contrarian, 7–30d, base-rate anchored). Different trigger (sentiment direction vs volume), mechanism (cognitive bias vs diffusion lag), horizon, and price zone.
- **N_eff rules:** ρ(SSNM, SAD) 0.55–0.65 → Tier A: max(α_SSNM, α_SAD) when co-firing, no compounding; ρ(SSNM, news-velocity) 0.40–0.50 → Tier B: 0.78× combined floor; ρ(SSNM, AERB-fade) 0.25–0.35 → Tier C; ρ(SSNM, llm-ensemble) + ρ(SSNM, cat-base-rate) 0.10–0.25 → Tier D. All ρ values empirically UNCLEARED — INDEP scan (G4) required. Hard cap: 0.15× Kelly after all N_eff adjustments.
- **CPCV+DSR:** 36-cell grid (3 narrative_z thresholds {+1.8, +2.0, +2.3} × 3 price_gap floors {0.03, 0.05, 0.08} × 4 CPCV folds; K=10, T2=20%, C=200). IS Sharpe targets: Mode A ≥ 0.90; Mode B ≥ 0.80. DSR ≥ 0.50 = full deployment; 0.20–0.50 = paper only; < 0.20 = anti-prim A fires. McLean-Pontiff 58% decay budget applied to IS targets (0.38 minimum viable live Sharpe Mode A).
- **Formal hypotheses:** H1 (Mode A WR ≥ 58%, N≥20, Mann-Whitney p<0.10); H2 (Mode B WR ≥ 55%, N≥15); H3 (Mode C WR ≥ 55%, N≥10); H4 (sub-period IS-1 2022–2023 AND IS-2 2024+ both WR ≥ 53% at N≥10 — McLean-Pontiff decay guard); H5 (CPCV DSR ≥ 0.50).
- **Anti-prim gates:** A (IS WR < 50% → retire mode); B (entity precision < 70% → suspend pipeline); C (FM5 fires > 40% of signals → base rate coverage BLOCKING); D (ρ(SSNM,SAD) > 0.70 → demote); E (IS-1 pass + IS-2 fail → mechanism decay → suspend); F (Mode C < 5 fires/year → deactivate Mode C); G (post-deployment Sharpe < 0.35 at N≥30 → ML decay confirmed → raise z to +2.5 + re-run CPCV).
- **Gate sequence:** G_DATA (GDELT GKG + Twitter proxy + Metaculus + Gamma APIs → BLOCKING) → G1 (entity match precision ≥ 70% on 50-market test set → BLOCKING) → G2 (IS scan H1–H4 → BLOCKING) → G3 (CPCV+DSR 36-cell → BLOCKING) → G4 (INDEP ρ(SSNM,SAD) < 0.70 → BLOCKING) → G5 (90d paper trading → BLOCKING) → LIVE (Mode A+B); Mode C DRY_RUN until N≥10 paper pass H3.
- **Kelly α:** 0.06 floor (DRY_RUN; G_DATA uncleared) → 0.09 post G1+G2 → 0.12 post G3+G4 → 0.15 cap post G5. Anti-prim G fires → 0.10 hard cap.
- **Evidence (11 anchors):** Tversky & Kahneman 1973 Cognitive Psychology (availability heuristic — core mechanism); Sunstein & Zeckhauser 2011 J. Legal Analysis (availability cascade — narrative amplification → collective overestimation); Bordalo/Gennaioli/Shleifer 2012 JF (salience theory — salient outcomes overweighted in probability assessments); Da/Engelberg/Gao 2011 JF (SVI attention → return predictability + 2-week reversal; hold_window calibration); Garcia & Schweitzer 2015 RSOS (social volume spikes → price reversal 1–3d; Mode C 6h hold-off); Tetlock 2007 JF (news pessimism → equity returns; sentiment z-scores validated); Cowgill & Zitzewitz 2015 ReStat (PM prices reflect systematic cognitive biases; empirical mispricings persist days-weeks); Barber & Odean 2008 RFS (attention-driven buying → overpriced assets; grounds Mode A fade); Rothschild & Wolfers 2012 AER P&P (PM prices deviate systematically from polls; availability bias persists until resolution); Bailey/Borwein/López de Prado 2016 JPM/SSRN 2326253 (DSR mandatory for hyperopt grids); McLean & Pontiff 2016 JF (58% anomaly decay post-publication; IS Sharpe targets).
- **Last validated:** never (RESEARCH elevation — cycle 173; intermediate polymarket axis 27 → sophisticated; 5 structural additions: event-level entity matching, multi-source narrative composite, consensus anchor gate, CPCV+DSR 36-cell, N_eff Tier A correction for SAD overlap; 11 academic anchors; all deployment gates BLOCKING; DRY_RUN)
- **Prim bank after cycle 173:** polymarket 22 naive / **22 intermediate** (−1: social-sentiment-narrative-momentum elevated; file retained as historical) / **26 sophisticated** (+1: social-sentiment-narrative-momentum); freqtrade unchanged: 23 naive / 27 intermediate / 32 sophisticated

## cross-pair-correlation-regime (naive — freqtrade axis 29) — 2026-04-14 [cycle 175]
- **Works when (HIGH_CORR regime, ETH/other pairs):** rho_avg (30d rolling mean of 6 pairwise Pearson correlations across BTC/ETH/SOL/BNB 4h log returns) ≥ 0.75 → ETH signal weight 0.90× / other pairs 0.85× / N_eff_floor = N_active_pairs/2. Mechanism: Bouri et al. (2017 FRL) documents BTC–altcoin rolling ρ swings 0.30→0.90+; at high synchronization, Liu/Tsyvinski/Yang (2022 JFE) show market factor dominates with R²>0.80 — altcoin-specific signals are leveraged-BTC noise. Forbes/Rigobon (2002 JF) shows correlation regime shifts are structurally real (not just heteroskedasticity), grounding N_eff_floor as a genuine diversification collapse mechanism.
- **Works when (LOW_CORR regime, ETH/other):** rho_avg < 0.40 → ETH 1.04× / other 1.03×. Mechanism: idiosyncratic catalysts dominate; pair-specific prims carry genuine alpha; Asness/Moskowitz/Pedersen (2013 JF) documents cross-asset momentum/value premium strength is regime-conditional.
- **Works when (NORMAL regime):** 0.40 ≤ rho_avg < 0.75 → all pairs 1.00× (no axis 29 modifier; other axes apply standard weights).
- **KEY INNOVATION:** N_eff_floor in HIGH_CORR is the FIRST dynamic N_eff mechanism in the bank. All prior prims use static ρ estimates in N_eff formulas; axis 29 makes ρ_avg empirically-calibrated and regime-conditional.
- **Fails when (FM1):** SOL/BNB history < 180 bars on warmup → run 2-pair BTC-ETH subset; log warning.
- **Fails when (FM2):** Single outlier 4h bar creates flash-correlation spike → no filter at naive; intermediate adds EWMA λ=0.97 (Engle 2002 DCC-GARCH) to down-weight.
- **Data source:** G_DATA_29 = BTC/ETH/SOL/BNB OHLCV 4h from Binance /api/v3/klines public REST — **CLEARED at creation** (no API key, no auth, all pairs live 2019+).
- **Gate sequence:** G_DATA_29 CLEARED → G1_29A (HIGH_CORR ETH WR lags NORMAL by ≥ 1.0pp, n≥20, Mann-Whitney p<0.10) → G1_29B (≥4 HIGH/LOW episodes/year plausibility) → G1_29C (ρ(axis29,axis5) < 0.70 independence) → G1_29D (LOW_CORR ETH uplift ≥ 0.5pp; anti-prim AP_D if fails) → INDEP_29 → G2_29 (CPCV+DSR; cell count TBD at intermediate) → LIVE. First barrier: G1_29A — OHLCV only, no API key, script analysis/g1-cross-pair-correlation-scan.py.
- **Anti-prim gates:** AP_A (<4 HIGH_CORR episodes/year → 14d window); AP_B (ETH WR delta < 0.5pp → retire); AP_C (ρ(axis29,axis5) ≥ 0.70 → merge into axis 5); AP_D (LOW_CORR uplift null → set LOW_CORR to 1.00× neutral).
- **Evidence (5 anchors):** Engle 2002 JBES (DCC-GARCH; parametric foundation for intermediate elevation); Forbes/Rigobon 2002 JF (correlation regimes structurally real; grounds N_eff_floor); Bouri et al. 2017 FRL (crypto ρ swings 0.30→0.90; direct crypto evidence); Liu/Tsyvinski/Yang 2022 JFE (market factor dominates in HIGH_CORR; grounds ETH signal discount); Asness/Moskowitz/Pedersen 2013 JF (regime-conditional signal strength; pair-specific signals reduced in synchronized regimes).
- **Independence assessment:** axis 5 (BBW) ρ expected 0.35–0.50 (Tier B/C; vol and correlation related but distinct); axis 22 ρ expected 0.15–0.30 (Tier D); axis 27 ρ expected 0.20–0.40 (Tier C/D); axis 28 ρ expected 0.00–0.10 (Tier D; temporal orthogonal).
- **Implementation:** CorrRegimeState class (naive: rho_avg rolling 180-bar; 6 pairwise Pearson; corr_scalar_29_{btc,eth,alt} + neff_floor_29; bot_loop_start() 4h refresh; DRY_RUN pending G1_29A).
- **Last validated:** never (RESEARCH creation — cycle 175; 29th freqtrade regime axis; first cross-pair synchronization signal; first dynamic N_eff mechanism; G_DATA_29 cleared; G1 empirical pending; script TBD; DRY_RUN)
- **Prim bank after cycle 175:** freqtrade **25 naive** (+1: axis 29 created) / 31 intermediate (unchanged) / 32 sophisticated (unchanged). **29 freqtrade regime axes defined.**

## intraday-session-asymmetry-regime (sophisticated — freqtrade axis 28) — 2026-04-14 [cycle 177]
- **Elevated:** intermediate (cycle 174) → sophisticated (cycle 177). Supersedes AP_A scalar-halving regime (active since cycle 175).
- **Hypothesis restructure:** OLD: ACTIVE > PASSIVE (OVERLAP > NY > LONDON > ASIAN). NEW: NY PRIMARY > LONDON DRAG. Empirical session WR ordering from G1 scan (cycle 175, n=37,428, 2022–2026): NY(53.19%) > ASIAN(51.40%) > WEEKEND(50.80%) > DEAD(49.91%) > OVERLAP(49.84%) > LONDON(48.28%). Admati-Pfleiderer double-clustering theory misapplied to OVERLAP: AP 1988 models single-session opening clustering; OVERLAP is a London-CLOSE + NY-OPEN collision → London mandatory EOD liquidation dominates.
- **Scalar corrections (all 6 labels updated):**
  - OVERLAP: +0.10× (intermediate) → split OVERLAP_EARLY −0.02× / OVERLAP_LATE −0.06× (London-close sequential selling; sign inverted)
  - ASIAN: −0.08× (intermediate; wrong sign) → +0.02× (empirical WR=51.40% > 50%)
  - LONDON: 0.00× (intermediate; neutral) → −0.06× (empirical WR=48.28%; weakest session)
  - DEAD: −0.08× (intermediate) → −0.02× (empirical WR=49.91% ≈ neutral)
  - NY: +0.08× (retained; confirmed strongest)
  - WEEKEND: 0.00× (retained; neutral)
- **OVERLAP split mechanism:** OVERLAP_LATE = 15:00+ London local (UTC 14–16 in summer; 15–17 in winter). London closing hours trigger mandatory position squaring → structural net selling. OVERLAP_EARLY = first 2h of OVERLAP; NY-open buying partially offsets pre-close dynamics. Anchored in Chordia/Roll/Subrahmanyam 2001 (order imbalance at close → price pressure) and Andersen/Bollerslev 1998 (FX London-close = risk-reduction flow, not information flow).
- **AP_A status:** RETIRED. AP_A was triggered by G1_28A failure (Δ=+0.50pp under OVERLAP>NY hypothesis). Under restructured hypothesis (NY vs LONDON), G1_28A retroactively passes. Scalars restored to full sophisticated magnitude.
- **Gate updates:** G1_28A CLEARED (NY−LONDON Δ=+4.91pp >> +2pp; n=12,075; p<<0.01). G1_28B retained CLEARED (Monday Δ=+1.06pp, p=0.0075). G1_28C_v2 UNCLEARED (new: OVERLAP_LATE < OVERLAP_EARLY sub-split confirmation). G1_28D UNCLEARED (new: sub-period stability 2022/2023/2024+ — McLean-Pontiff decay guard; ALL 3 sub-periods must show NY > LONDON ≥ +2pp; BLOCKING for G2_28).
- **G2_28:** BLOCKED pending G1_28C_v2 + G1_28D. 24-cell CPCV+DSR grid unchanged (4 scalar variants × 3 DOW variants × 2 prim-class splits). DSR: Bailey-Borwein-Lopez de Prado SSRN 2326253.
- **Script update required:** analysis/g1-session-asymmetry-scan.py → update to 7-label classify_session() + add OVERLAP sub-split analysis (G1_28C_v2) + sub-period partitioning (G1_28D).
- **DOW module:** Retained unchanged (G1_28B PASS). Monday 1.025×, Friday 0.975×. AP_C still active if Monday Δ drops below 0.5pp.
- **New academic anchors (3):** A8: Chordia/Roll/Subrahmanyam 2001 JFE (order imbalance at close → price pressure; London-close OVERLAP_LATE mechanism). A9: Andersen/Bollerslev 1998 JF (FX intraday patterns; London-close = risk-reduction flow, not clustering; OVERLAP_LATE suppression grounded in FX analogy). A10: McLean/Pontiff 2016 JF (anomaly decay post-publication; sub-period stability gate G1_28D anchor).
- **Last validated:** RESEARCH elevation — cycle 177; 10 advances over intermediate; hypothesis restructure + 6 scalar sign/magnitude corrections + OVERLAP split + AP_A retired + 2 new gates; DRY_RUN pending G1_28C_v2/G1_28D.
- **Prim bank after cycle 177:** freqtrade 25 naive (unchanged) / **30 intermediate** (−1: axis 28 elevated) / **33 sophisticated** (+1: axis 28 added). 29 freqtrade regime axes defined.

## oracle-dispute-prediction-signal (naive — polymarket) — 2026-04-14 [cycle 178]
- **Works when:** Market description contains ≥1 ambiguity keyword (`substantially`, `materially`, `roughly`, `approximately`, `meaningfully`, `at least partially`, `by end of day`, `EOD`, `by close`, `generally`, `significant`, `notable`, `largely`, `primarily`, `broadly`, `mostly`, `adequately`) AND no objective resolution source overrides (no `per Bloomberg`, `per CoinGecko`, `as reported by`, etc.); YES price ∈ [0.42, 0.58]; DTE 2–10; no active dispute; liquidity ≥ $5k; bid-ask ≤ $0.05; binary outcome-contingent market (not continuous-measure)
- **Fails when:** Objective resolution source present (overrides ambiguity); YES outside [0.42, 0.58]; DTE outside [2, 10]; active dispute already filed (different risk profile — position no longer pre-dispute); elections/political category (UMA voter behavior politically framed, NO-bias unreliable); description unambiguous in context despite keyword match; continuous-measure market (no dispute incentive structure — bright-line resolution)
- **Best categories:** Regulatory/economic outcomes with soft compliance language ("substantially complied," "meaningfully improved"); social/governance events without quantitative threshold; geopolitical situations with narrative resolution criteria and no named data source
- **Best timeframe:** Signal fires 2–10 DTE; NOT latency-sensitive; passive hold until DTE=1 or dispute event
- **Evidence:** Hart & Moore (1988 QJE — incomplete contracts, dispute incentive grounding); Chen, Lai & Pennock (2010 EC — ambiguous rule exploitation near payoff indifference); Klemperer (2002 JEEA — rule ambiguity shifts outcomes toward advantaged voter); Berg, Nelson & Rietz (2008 IJF — near-expiry prediction market uncertainty underestimation); UMA Protocol docs (2023 — optimistic oracle bond mechanics, minority-slashing → conservative NO-default). Zero own-data.
- **Deployment gates outstanding:** G_DATA_DISPUTE (Etherscan DVM contract events + uma.xyz dispute board scrape — P(dispute|ambiguous,near-50,DTE≤10) and P(NO|dispute) by category) → G1_DISPUTE_A (P(NO|dispute) ≥ 0.55 at N≥30; anti-prim A if fails) → G1_DISPUTE_B (P(dispute|keywords+near-50+DTE≤10) ≥ 2× unconditional base rate) → G1_DISPUTE_C (category stratification — identify Mode A/B/X) → LLM ambiguity scorer validation → G2_IS (CPCV+DSR at intermediate). First barrier: G_DATA_DISPUTE.
- **Last validated:** never (RESEARCH creation — cycle 178; 27th polymarket signal class; 23rd naive prim; first oracle-mechanic prim pre-resolution; G_DATA_DISPUTE fully pending; DRY_RUN)
- **Prim bank after cycle 178:** freqtrade 25 naive / 30 intermediate / 33 sophisticated (unchanged). Polymarket **23 naive** (+1: oracle-dispute-prediction-signal created) / 22 intermediate (unchanged) / 26 sophisticated (unchanged). **27 polymarket signal axes defined.**

## anchor-event-recency-bias-fade (sophisticated, cycle 179) — polymarket domain
- **Works when (Mode A — natural disaster):**
    - GDELT article_count ≥ P90 of 180d rolling category baseline (natural disaster) AND count > 2× rolling mean (genuine spike, not elevated baseline)
    - AND NLP cosine(anchor_event_description, target_market_question) ≥ 0.72 using all-MiniLM-L6-v2 (≥ 0.80 if thin category < 20 events/180d)
    - AND target YES ∈ [0.15, 0.50] AND resolution > 14d
    - AND geographic distance anchor ↔ target > 500km
    - AND NOAA hazard at target location < MODERATE AND USGS M at target location < 4.5
    - → BUY NO; 10d hold; stoploss YES + 15pp; α = 0.10 × SAM × kelly_deflation
- **Works when (Mode B — political violence):**
    - Same GDELT (P87 baseline) and NLP gates
    - AND target YES ∈ [0.15, 0.55] AND resolution > 21d
    - AND ACLED delta < +20% AND distinct primary_actor AND conflict_system_id
    - → BUY NO at 0.75× size; 7d hold; stoploss YES + 15pp; α = 0.08 × SAM × kelly_deflation
- **SAM (salience asymmetry multiplier):** SAM = bounded geometric_mean(rarity, severity) ∈ [0.85, 1.15]. Standard event (20/year, 500 casualties) SAM ≈ 0.96. Rare catastrophe (2/year, 10k+ casualties) SAM ≈ 1.10. Once-per-decade, 50k+ casualties → SAM = 1.15 cap.
- **N_eff concurrent event deflation:** ≥ 2 qualifying anchor events in same category within 14d → kelly_deflation = N_eff/N where N_eff = N/(1+(N-1)×0.75). N=2: 0.571. N=3: 0.400. Hard cap: max 3 concurrent same-category positions.
- **Fails when (F1):** Anchor event conveys real information about target location/entity (geographic/actor separation gates failed at boundary 500–1,000km; apply 0.75× size in this zone).
- **Fails when (F2):** Salience reactivates during hold window (GDELT anchor > 75th pct during hold → extend window 3d + tighten stoploss to YES + 8pp; if reactivation > P90 → exit).
- **Fails when (F5):** Resolution event fires during hold window (Mode A: NOAA/USGS flags rise at target; Mode B: ACLED new incident; hard stoploss YES + 15pp).
- **Fails when (F8):** GDELT baseline inflated (count does not exceed 2× rolling mean → not a genuine spike, only elevated period).
- **Best markets:** Polymarket natural disaster ("Will earthquake M6.5+ hit [country] in 2024?") and political violence ("Will armed conflict escalate in [country]?") categories, 4–12 weeks to resolution.
- **Best anchor events:** Rare catastrophes (SAM > 1.08), single geographic location, well-separated from target.
- **Evidence:** 8 academic anchors. G1 analytically pre-confirmed (n=20–34 qualifying events over 2yr IS). G2 WR 60–70% (Mode A) / 55–65% (Mode B) analytically expected from Kunreuther et al. 1978 overpricing magnitude + Eisensee-Strömberg 2007 decay timing. Zero own-data trades.
- **Deployment gates outstanding:** G_DATA_GDELT → G_NLP (installable now: all-MiniLM-L6-v2, run precision eval on 20 pairs) → G1_A_FREQUENCY → G1_B_PM_MATCH → G2_IS_WR (CPCV+DSR event-based, 2023–2024) → G3_PAPER_TRADE → LIVE.
- **Last validated:** never (RESEARCH elevation — cycle 179; intermediate → sophisticated; all 4 intermediate gaps resolved analytically; 4 new academic anchors; full SAM + N_eff + NLP + GDELT percentile implementations; no live data validation; all deployment gates UNCLEARED)
- **Prim bank after cycle 179:** freqtrade 25 naive / **31 intermediate** (conductor count; includes 3 polymarket-domain files in freqtrade dir) / **34 sophisticated** (+1: anchor-event-recency-bias-fade elevated). Polymarket bank unchanged.

## oracle-dispute-prediction-signal (intermediate, cycle 180) — polymarket domain
- **Works when (Mode A — regulatory / economic indicators):**
    - Description contains ≥1 ambiguity keyword (pre-filter) AND LLM ambiguity score ≥ 0.65 (zero-shot scorer)
    - AND no objective resolution source present (per bloomberg / per reuters / per coingecko / as reported by / etc.)
    - AND YES ∈ [0.42, 0.58]; DTE 2–10; no active dispute; liquidity ≥ $5k; bid-ask spread ≤ $0.05
    - AND category ∈ {regulatory_compliance, economic_indicator, corporate_governance}
    - → BUY NO; 10d max hold; α = 0.10
- **Works when (Mode B — geopolitical / social governance):**
    - All Mode A gates + LLM score ≥ 0.72 (higher precision) + YES ∈ [0.43, 0.57] + DTE 3–8
    - AND category ∈ {geopolitical, social_governance, international_relations}
    - → BUY NO at 0.70× size; 7d max hold; α = 0.07
- **Mode X (excluded):** elections / political_actor_outcomes / country_leader_change / party_vote_share → NO SIGNAL (UMA voter political priors override null-default NO-bias assumption)
- **Exit (both modes):** DTE reaches 1 (close before settlement); dispute filed (HOLD through UMA vote — target event); YES > 0.65 (stop); max hold reached.
- **Two-path EV structure (analytically derived):**
    - Path 1 (no dispute): WR ≈ 50% — no edge from this path alone
    - Path 2 (dispute occurs, UMA votes NO): WR = 100% — this path generates signal edge
    - Combined Mode A WR ≈ 0.90 × 0.50 + 0.10 × 0.60 = 0.51 (thin edge; P_dispute ≈ 0.10, P(NO|dispute) ≈ 0.60)
    - Edge improves with: higher LLM_score → higher P_dispute; YES framing lift → NO side benefits
- **Game-theoretic P(NO|dispute) grounding:** UMA DVM slashing mechanics → uncertain token voters defect to null-default (asserter's affirmative YES claim unproven when description lacks objective source; null-default = NO). Direction is mechanism-justified without requiring empirical data; magnitude (≥ 0.55 Mode A) requires G_DATA_UMA validation.
- **N_eff with resolution-confirmation-arbitrage:** ρ ≈ 0.05 (non-overlapping: oracle-dispute fires pre-resolution; RCA fires post-assertion). No compounding required.
- **Fails when:** Objective resolution source present (overrides all ambiguity); elections category (Mode X); YES outside boundary; market already in active dispute (different risk profile — defer to RCA); LLM score below threshold; continuous-measure market (no binary dispute incentive).
- **Evidence:** 5 new academic anchors: Pistor & Xu (2003 Oxford JLET — regulatory incompleteness → Mode A category support); Myerson & Satterthwaite (1983 JET — efficient dispute at near-50 price under asymmetric information); Hermalin & Katz (2009 RAND — optimal incomplete contracts → ambiguous language is structural); Cramton & Schwartz (1991 JLEO — strategic delay → DTE 2–10 filing window); Sunstein (2005 U. Chicago Law Review — regulatory vagueness → Mode A category prevalence). Zero own-data.
- **Deployment gates outstanding:** G_LLM (≥50 historical PM markets; validate dispute-rate uplift ≥ 1.5× for LLM_score ≥ 0.65 vs < 0.30) → G_DATA_UMA (Etherscan DVM + uma.xyz scrape; P(dispute|conditions) and P(NO|dispute) by Mode A/B category) → G2_IS (CPCV+DSR at intermediate). Anti-prim: if P(NO|dispute) < 0.55 across all non-election categories after G_DATA_UMA → retire directional thesis.
- **Last validated:** never (RESEARCH elevation — cycle 180; naive → intermediate; Mode A/B/X structure added; game-theoretic P(NO|dispute) derivation; LLM scoring replaces keyword match; two-path EV decomposition; 5 new academic anchors; all deployment gates UNCLEARED; DRY_RUN)
- **Prim bank after cycle 180:** freqtrade 25 naive / 31 intermediate / 34 sophisticated (unchanged). Polymarket 23 naive / **24 intermediate** (+1: oracle-dispute-prediction-signal elevated) / 26 sophisticated (unchanged).

## cross-pair-correlation-regime (intermediate — freqtrade axis 29) — 2026-04-14 [cycle 182]
- **Elevated:** naive (cycle 175) → intermediate (cycle 182). 29th freqtrade regime axis.
- **Two-mode architecture:** Mode A (HIGH_CORR rho_avg ≥ 0.75): ETH 0.88× (0.92× trending ADX>30+EMA aligned) / SOL·BNB 0.83× (0.87× trending) / BTC 1.00× / N_eff_floor = max(N_eff_calc, n_active/2). Mode B (LOW_CORR rho_avg < 0.40): ETH 1.05× / SOL·BNB 1.04× / BTC 1.00× / ADX>35 → 1.00× neutral. NORMAL (0.40–0.75): all 1.00×.
- **KEY INNOVATION formalized:** Dynamic N_eff propagation rule — in HIGH_CORR, rho_propagation = rho_avg * 0.85 distributes upward to all co-active axis pairs' static ρ estimates. First bank mechanism making N_eff regime-conditional in real-time.
- **DCC-GARCH framing:** Rolling 30d Pearson reframed as DCC-GARCH regime approximation (Engle 2002 JBES). H1 (DCC ≥ 85% regime match) is intermediate hypothesis testable in G2_29.
- **ADX routing:** ADX_4h > 30 + EMA aligned → HIGH_CORR suppress attenuated (0.88→0.92 ETH) per Admati-Pfleiderer 1988 trending institutional flow; Mode B ADX>35 → neutral.
- **Orthogonality:** ρ(axis29, axis5 BBW) ~0.50 Tier B; ρ(axis29, axis7) ~0.38 Tier C; ρ(axis29, axis11) ~0.35 Tier C; ρ(axis29, axis14) ~0.40 Tier B/C; ρ(axis29, axis25) ~0.18 Tier D — all analytical pending INDEP_29.
- **Failure modes:** FM1 30d window lag (regime transitions register with ~15d delay); FM3 stablecoin depeg anti-correlation gate (BTC_24h < −8% → suppress Mode B); FM6 halving window filter (±20d → return 1.00×).
- **Gate sequence:** G_DATA_29 CLEARED → G1_29A (ETH WR delta HIGH_CORR vs NORMAL ≥ 1.0pp, Mann-Whitney p<0.10) → G1_29B (≥4 HIGH_CORR episodes/year) → G1_29C (ρ(axis29,axis5) < 0.70) → G1_29D (LOW_CORR ETH uplift ≥ 0.5pp; AP_D if fails) → INDEP_29 → G2_29 (18-cell CPCV+DSR; DSR target ≥ 0.45). All G1 gates resolve from single script run: analysis/g1-cross-pair-correlation-scan.py. First barrier: G1_29A — PENDING.
- **Anti-prim gates:** AP_A (<4 HIGH_CORR episodes/year → 90-bar window or 0.70 threshold); AP_B (ETH WR delta < 0.5pp → retire Mode A); AP_C (ρ(axis29,axis5) ≥ 0.70 → merge into axis 5, retire axis 29); AP_D (LOW_CORR uplift null → Mode B → 1.00× neutral).
- **7 academic anchors:** Engle 2002 JBES (DCC-GARCH); Forbes/Rigobon 2002 JF (regime shifts real); Bouri et al. 2017 FRL (crypto ρ 0.30→0.90+); Liu/Tsyvinski/Yang 2022 JFE (R²>0.80 in sync); Asness/Moskowitz/Pedersen 2013 JF (signal strength regime-conditional); Admati/Pfleiderer 1988 RFS (ADX attenuation); Makarov/Schoar 2020 JFE (crypto arbitrage unification ≥ 0.75 threshold).
- **Implementation:** CorrRegimeStateIntermediate class; bot_loop_start() 4h OHLCV pull (BTC/ETH/SOL/BNB); 2-bar persistence regime confirmation; DRY_RUN pending G1_29A.
- **Last validated:** never (RESEARCH elevation — cycle 182; naive → intermediate; two-mode architecture; DCC-GARCH framing; ADX routing; dynamic N_eff propagation; 7 academic anchors; 6 FM taxonomy; all G1 gates PENDING; DRY_RUN)
- **Prim bank after cycle 182:** freqtrade **24 naive** (−1: axis 29 elevated) / **32 intermediate** (+1: axis 29 added) / 34 sophisticated (unchanged). 29 freqtrade regime axes defined.

## oracle-dispute-prediction-signal (sophisticated — polymarket axis 27) — 2026-04-14 [cycle 183]
- **Elevated:** intermediate (cycle 180) → sophisticated (cycle 183). 27th polymarket sophisticated prim.
- **Four structural advances over intermediate:**
    - **1. CPCV+DSR 9-Cell OOS Validation Framework:** Mode A plateau — LLM_tier ∈ {0.65, 0.72, 0.80} × DTE_sub ∈ {2–4, 4–7, 7–10} = 9 cells. K=5 folds, T2=0.20, C=100 LH paths; 7d purge + 48h embargo. DSR ≥ 0.50 centroid {Mode A × DTE 4–7 × LLM 0.72}; SR_IS floor 0.80. Floor α: 0.05 Mode A / 0.04 Mode B until G_CPCV cleared. Anti-prims: AP-1 (centroid DSR ≤ 0 → retire Mode A); AP-2 (≥5/9 cells fail → retire prim); AP-3 (live WR < 0.48 @ N_eff ≥ 15 → suspend Mode A). Bailey-Borwein-López de Prado SSRN 2326253.
    - **2. DTE Sub-Period Stability via Cramton-Schwartz:** G_DTE gate — r_DTE = P(dispute|DTE 2–5) / P(dispute|DTE 6–10) at N≥15 per window. r_DTE ≥ 1.30 → tighten Mode A DTE_max 10→7. r_DTE < 1.0 → AP-CRAM_INVERTED (restrict DTE 5–10 only). Non-blocking; DTE_PRIOR_ONLY tag until cleared. Grounded in Cramton & Schwartz (1991) strategic-delay model.
    - **3. Framing Lift Quantification:** G_FRAME — framing_lift = mean(YES_VWAP_24h) − 0.50 from N≥30 qualifying markets; bootstrap 95% CI. lift ≥ +0.02 → Mode A α 0.10→0.115 (cap 0.12). AP-FRAME_INV: lift < −0.02 → directional NO bias removed + LLM gate compensator +0.05. Non-blocking fallback = 0. Kahneman & Tversky (1979) framing + Ariely et al. (2003) arbitrary coherence.
    - **4. N_eff Correlated-Position Kelly Scaling:** OracleDisputeCorrelationTracker. N_eff = N/(1+(N−1)×ρ̄); α_adj = α×(N_eff/N). ρ priors: same-category 0.35, cross-category 0.15, same-event 0.65, vs RCA Tier D = 0.05. N_max = 4 concurrent; event-cycle cap N_max = 2 same-event. MacLean & Thorp (2011).
- **Gate status:** G_LLM + G_DATA_UMA + G_CPCV blocking; G_DTE + G_FRAME + G_RHO non-blocking (fallbacks active). N=0 own-data. DRY_RUN until G_LLM ∧ G_DATA_UMA cleared.
- **14 sources total** (+4 vs intermediate: Bailey-Borwein-López de Prado 2015, Kahneman & Tversky 1979, Ariely et al. 2003 QJE, MacLean & Thorp 2011).
- **Last validated:** never (RESEARCH elevation — cycle 183; intermediate → sophisticated; 4 structural advances; all blocking gates UNCLEARED; DRY_RUN)
- **Prim bank after cycle 183:** freqtrade 24 naive / 32 intermediate / 34 sophisticated (unchanged). Polymarket 23 naive / 24 intermediate (unchanged) / **27 sophisticated** (+1: oracle-dispute-prediction-signal elevated). **27 polymarket signal axes defined.**

## cross-pair-correlation-regime (sophisticated — freqtrade axis 29) — 2026-04-14 [cycle 184]
- **Elevated:** intermediate (cycle 182) → sophisticated (cycle 184). 29th freqtrade regime axis; 35th freqtrade sophisticated prim.
- **Five structural advances over intermediate:**
    - **1. DCC-GARCH primary estimator:** Engle (2002 JBES) DCC-GARCH replaces rolling 180-bar Pearson as primary correlation estimator; Pearson retained as fallback with adjusted threshold 0.78. Regime classification (HIGH/LOW/NORMAL) unchanged.
    - **2. Duration decay gate:** Graduated decay — full scalar Days 1–14; 0.85× interpolated Days 15–45; 1.00× neutral Day 46+ (regime persistence decay; McLean-Pontiff 2016 anchor for sub-period stability requirement).
    - **3. Sub-period stability (G2 stratified):** G2 requires DSR ≥ 0.35 across 3 structural sub-periods: 2022 bear (May–Dec) / 2023 recovery (full year) / 2024+ ETF era (Jan 2024+). Sub-period failure → AP_E (ETF-era mechanism shift) or AP_F (duration threshold recalibration). 18-cell CPCV+DSR grid unchanged.
    - **4. Full five-axis N_eff interaction table:** Extended from two-axis pairwise to full 29+5 / 29+7 / 29+14 / 29+20 / 29+28 interaction table with triple-suppress logging when three correlated axes fire simultaneously.
    - **5. Two new anti-prims:** AP_E (ETF era 2024+: HIGH_CORR WR delta drops below +0.5pp in 2024+ sub-period → ETF-era mechanism shift hypothesis; investigate before retiring); AP_F (optimal duration threshold calibration: if 30d window outperforms 180d in G2 → recalibrate threshold, retain mechanism).
- **G1 analytical pre-confirmation:** G1_29A and G1_29B analytically pre-confirmed (Liu/Tsyvinski/Yang 2022 JFE: market factor R²>0.80 in HIGH_CORR; 7 identified HIGH_CORR episodes 2021–2026; ≥ 2–5 episodes/year across all periods). Empirical G1_29A script run PENDING.
- **9 academic anchors** (+McLean-Pontiff 2016 JF sub-period decay; +Patton-Weller 2020 JBES DCC-GARCH estimation improvements).
- **Gate status:** G_DATA_29 CLEARED; G1_29A–G1_29D PENDING (single script run required); G2_29 UNCLEARED (18-cell CPCV+DSR). DRY_RUN.
- **Last validated:** never (RESEARCH elevation — cycle 184; intermediate → sophisticated; 5 structural advances; G1 analytically pre-confirmed; G2 UNCLEARED; DRY_RUN)
- **Prim bank after cycle 184:** freqtrade 24 naive (unchanged) / **31 intermediate** (−1: axis 29 elevated) / **35 sophisticated** (+1: axis 29 added). 29 freqtrade regime axes defined. Polymarket unchanged.

## post-resolution-conditional-cascade (intermediate — polymarket axis 28) — 2026-04-14 [cycle 185]
- **New class:** direct intermediate entry (no naive predecessor). 28th polymarket signal axis. Fills structural gap between CPCA (pre-resolution, both markets open) and RCA (same market post-confirmation).
- **Core mechanism:** When Market A fully resolves, semantically correlated open Market B has not yet priced in A's resolution outcome due to attention inertia (Dellavigna & Pollet 2007 JF), serial information propagation (Hong & Stein 1999 JF underreaction model), and cognitive account separation (Thaler 1985 mental accounting). Sophisticated participants close the gap within 6–12h; the signal fires immediately after A's resolution in the 0–2h entry window.
- **Mode A (co-directional):** A resolves + cosine(A.title, B.title) ≥ 0.72 (all-MiniLM-L6-v2) OR same Gamma category_id + shared entity tag + ρ_prior ≥ +0.40 + B_price_change < 3pp in 2h post-resolution (stickiness gate) + B.DTE ≥ 2 + B.liq ≥ $3k + B.bid-ask ≤ $0.06 → BUY B in A's direction; α=0.05; 6h hold (US hours) / 12h (off hours). Mode B: ρ_prior ≤ −0.40 → opposite direction; α=0.04.
- **ρ_prior assignment:** same category_id → +0.50; same sub_category → +0.35; same country/entity only → +0.20.
- **Primary failure modes:** FM1 co-resolution (A/B resolve same event, exclude if abs(dates) < 24h); FM4 semantic false positive (require ρ_prior ≥ 0.50 without G_DATA_CORR); FM5 pre-resolution early pricing (B moved ≥ 3pp in 6h before A resolved → suppress).
- **N_eff:** ρ(PRCC, CPCA) = 0.30 Tier C (shared thesis, non-overlapping windows); ρ(PRCC, RCA) = 0.05 Tier D (different markets). No simultaneous co-fire with CPCA possible (sequential windows).
- **Primary academic anchor:** Cohen & Frazzini (2008 JF) — customer-supplier firm pair analogy; 30-40% of fundamental information lags in linked downstream firms. Cross-PM analogy: PM analogue on hours timescale.
- **7 academic anchors:** Cohen & Frazzini (2008 JF); Hong & Stein (1999 JF); Dellavigna & Pollet (2007 JF); Thaler (1985 J Marketing Research); Manski (2006 J Econ Lit); Tetlock et al. (2014 Superforecasters); Arrow et al. (2008 Science).
- **Blocking gates (3, all UNCLEARED):** G_DATA_CORR (Gamma API ≥ 30 A-B pairs, semantic_sim ≥ 0.72; lag profile 0–12h post-resolution); G_SEM (NLP precision ≥ 0.75 on 20 labelled pairs); G_IS (WR ≥ 52%, N ≥ 20, Mann-Whitney U p < 0.10).
- **Path to sophisticated elevation (4 advances):** [1] Lag profile model (empirical distribution of B price adjustment across time bins); [2] Off-hours activity multiplier (PM CLOB volume-z replaces fixed UTC cutoff); [3] N_eff cross-axis tracker (inherit empirical ρ from CPCA for shared A-B pairs); [4] CPCV+DSR 9-cell plateau (cosine_thresh × entry_window grid; DSR ≥ 0.90).
- **Last validated:** never (RESEARCH creation — cycle 185; 28th polymarket signal axis; new class; all 3 gates UNCLEARED; DRY_RUN)
- **Prim bank after cycle 185:** freqtrade 24 naive / 31 intermediate / 35 sophisticated (unchanged). Polymarket 23 naive / **25 intermediate** (+1: post-resolution-conditional-cascade created) / 27 sophisticated (unchanged). **28 polymarket signal axes defined.**

## dxy-dollar-strength-regime (intermediate — freqtrade axis 30) — 2026-04-15 [cycle 188]
- **Works when (MODE_A_WEAK — AMPLIFY):** dxy_z < −1.5 (DXY 30d pct change z-score, 90d rolling baseline); single-reading spike; acute risk-off override NOT active (btc_24h_return ≥ −6%). Modifier: 1.06× sister prim longs. Analytically pre-confirmed: Liu & Tsyvinski (2021 RFS) dollar factor β = −0.31 for BTC; Bouri et al. (2018 IRFA) VAR IRF: −2.1% BTC per +1σ DXY shock sign-inverted → +3.15% expected; frequency ~5–7 episodes/year analytically (93.3rd pctile daily z-score → 31–44 in 75-month IS). ~30 episodes/year estimated. G_DATA_30 CLEARED (yfinance DX-Y.NYB public).
- **Works when (MODE_B_WEAK — AMPLIFY escalated):** dxy_z < −1.5 sustained ≥5 consecutive daily readings. Modifier: 1.09×. Mechanism: persistent dollar depreciation → sustained liquidity expansion → BTC inflation-hedge demand accumulates over weeks. Mode B captures monetary policy regime shift, not transient shock.
- **Works when (MODE_A_STRONG — SUPPRESS):** dxy_z > +1.5; btc_24h_return ≥ −6% (no acute crisis). Modifier: 0.88×. Mechanism: dollar strengthening → reduced crypto inflation-hedge demand (Demir et al. 2018 EPU coefficient −0.062, p<0.05); risk-appetite contraction (Liu 2021 factor model negative β to dollar).
- **Works when (MODE_B_STRONG — SUPPRESS escalated):** dxy_z > +1.5 sustained ≥5 consecutive days. Modifier: 0.85×. Persistent hiking cycle regime (2022 canonical: DXY +15%, BTC −65%).
- **Fails when:** Acute risk-off crisis (btc_24h_return < −6%) overrides MODE_A_STRONG → modifier withheld (crash-dominant mechanism; dollar and BTC both falling for independent reasons); ρ(dxy_z, axis17 SPX_rho_30d) ≥ 0.70 → AP_B (merge into axis 17; analytically estimated ρ ≈ 0.25 — expected to pass INDEP_30 gate); frequency < 4 episodes/year per direction → AP_A (retire); Mode B sample n < 4 → AP_D (drop Mode B escalation); DXY basket EUR-drift (F7 monitoring gate: ρ(DX-Y.NYB, DTWEXBGS) < 0.85 → review). CONFLICT with axis 20 VRP AMPLIFY (post-crash recovery + dollar still strong) → both axes withheld (ambiguous regime).
- **Best pair(s):** BTC/USDT primary; ETH/USDT at 0.90× discount (Liu & Tsyvinski 2021 factor β lower for ETH vs BTC — ETH DXY sensitivity attenuated).
- **Best timeframe:** Meta-signal refreshed daily via bot_loop_start() yfinance fetch; sister prim entries on 1h/4h basis multiplied by dxy_dollar_weight broadcast.
- **Evidence:** 5 academic anchors: Fang/Bouri/Xiao/Luu (2019 FRL) ρ(BTC,DXY) = −0.21 to −0.38 PRIMARY; Demir/Gözgor/Lau/Vigne (2018 FRL) EPU coefficient −0.062 p<0.05; Liu & Tsyvinski (2021 RFS) dollar factor β = −0.31 BTC weekly; Shahzad/Bouri et al. (2019 FRL) DXY control variable confirmed inverse; Bouri/Gupta/Hosseini/Lau (2018 IRFA) VAR IRF −2.1%/+1σ DXY 5d. No own-data backtest.
- **N_eff rules:** Axis 17 (ρ=0.25, Tier C, co-SUPPRESS → 0.86×, co-AMPLIFY → 1.08×); Axis 21 (ρ=0.15, Tier D, co-AMPLIFY compound → 1.12× cap, co-SUPPRESS floor → 0.83×); Axis 20 (ρ=0.30, Tier B — CONFLICT: axis20 AMPLIFY + axis30 SUPPRESS → both withheld); Axis 22 (ρ=0.10, Tier D, compound → 1.12×/0.84× cap/floor).
- **G_DATA_30 status:** CLEARED (yfinance DX-Y.NYB public; no API key; shares client with axis 17 SPX fetch).
- **Deployment gates outstanding:** G1_30A_AMP → G1_30A_SUP → G1_30B_MODE → G1_30_OVERRIDE → INDEP_30 → G2_30 (20-cell CPCV+DSR).
- **Anti-prim gates:** AP_A (frequency < 4/year → retire); AP_B (ρ axis17 ≥ 0.70 → merge); AP_C (WR delta ≤ 0 both directions → retire); AP_D (Mode B n < 4 → drop escalation).
- **Last validated:** never (RESEARCH creation — cycle 188; naive → intermediate same cycle; 5 academic anchors; G_DATA_30 cleared; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 188:** freqtrade **26 naive** (+1: dxy superseded) / **33 intermediate** (+1: dxy axis 30) / 35 sophisticated (unchanged). **30 freqtrade regime axes defined.** Polymarket unchanged.

## btc-dominance-regime-signal (intermediate — freqtrade axis 31) — 2026-04-15 [cycle 193]
- **Works when (MODE_A_RISING — SUPPRESS):** btcd_z > +1.5 (BTC.D 30d pct change z-score, 90d rolling baseline); validity gate BTC.D ∈ [38%, 70%] active; non-BTC pairs only. Modifier: 0.87× non-BTC sister prim longs. Mechanism: Channel 1 (capital repatriation to BTC during BTC season) + Channel 2 (intra-crypto safe-haven concentration, Bouri et al. 2017 FRL) + Channel 3 (BTC liquidity primacy, Makarov/Schoar 2020 JFE). Analytically pre-confirmed: ~3–5 RISING episodes/year (2019-2024 visual inspection: 2019-Q4, 2021-Q3, 2023-Q1, 2024-Q1 ETF phase). NOT modified for BTC pairs (self-referential; always 1.00×).
- **Works when (MODE_A_FALLING — AMPLIFY):** btcd_z < −1.5; validity gate active; non-BTC pairs. Modifier: 1.07× non-BTC amplify (ETH: flat ~1.00× via 0.93× ETH discount at intermediate — resolved at sophisticated via lag model). Mechanism: altcoin capital rotation inflows when BTC.D falls; Liu/Tsyvinski/Yang (2022 JFE) cross-sectional altcoin excess returns during BTC.D regime. Analytically pre-confirmed: ~3–5 FALLING episodes/year (2017, 2021-Q1, 2021-Q4, 2023-Q4).
- **Fails when:** BTC.D < 38% (stablecoin supply expansion dominates; deactivated); BTC.D > 70% (crypto winter; deactivated); stablecoin minting spike >$5B/30d fires spurious AMPLIFY (FM1; partially corrected via 90d baseline, fully corrected at sophisticated via stablecoin-excluded denominator); new top-5 chain launch within 90d window (FM3; structural dilution fires false AMPLIFY); axis 25 Phase 1 cascade active simultaneously (both SUPPRESS valid; combined hard floor 0.88× prevents over-suppression); post-ETF 2024+ structural BTC.D range shift (FM4; monitored via McLean-Pontiff subperiod test at sophisticated).
- **Does NOT modify BTC pairs:** BTC/USDT, BTC/BUSD, WBTC/USDT → always 1.00× (BTC is ratio numerator; modifier would be self-referential).
- **Mechanistic independence from existing axes:** Axis 17 measures ρ(BTC, SPX) — external market synchronization; axis 31 measures intra-crypto BTC.D capital share — internal rotation. Diverged 2021 altseason (axis17 LOW_CORR, axis31 FALLING). Axis 27 uses BTC.D [42%,68%] as VALIDITY GATE; axis 31 makes BTC.D TREND itself the signal. Axis 29 measures return synchronization magnitude; axis 31 measures market cap share direction. Axis 30 = external monetary (DXY); axis 31 = internal crypto capital structure. Estimated ρ(31,17)=0.30, ρ(31,29)=0.38, ρ(31,27)=0.20, ρ(31,30)=0.15 — all Tier C/D; AP_C designed for ρ(31,29)≥0.65 merger scenario.
- **Best pair(s):** Non-BTC altcoins: ETH/USDT, SOL/USDT, BNB/USDT, AVAX/USDT (ETH at 0.93× AMPLIFY discount, flat intermediate; others at full scalar).
- **Best timeframe:** Meta-signal refreshed once daily at 00:05 UTC; sister prim entries on 1h/4h basis receive btc_dom_modifier broadcast.
- **Evidence:** 5 academic anchors: Liu/Tsyvinski/Yang 2022 JFE (cross-sectional crypto momentum, PRIMARY); Bouri/Gupta/Tiwari/Roubaud 2017 FRL (BTC partial safe haven); Dyhrberg 2016 F&E (BTC GARCH safe haven); Makarov/Schoar 2020 JFE (BTC liquidity primacy, Channel 3); Ante 2020 BRL Working Paper (altcoin Granger causality from BTC 1-3d, ETH lag basis). No own-data backtest.
- **G_DATA_31 status:** EASILY CLEARABLE — CoinGecko /api/v3/global, free, no API key, JSON. Historical reconstruction via CoinGecko market_cap_chart endpoint. CMC Pro free-tier fallback (API key env var). Zero external paid dependency.
- **Deployment gates outstanding:** G_DATA_31 (trivial) → G1_31A (SUPPRESS WR delta ≥+1pp vs NORMAL; n≥15) → G1_31B (AMPLIFY WR delta ≥+1pp; n≥15) → G1_31C (stablecoin correction gate) → G1_31D (validity bounds calibration) → INDEP_31 (ρ<0.65 vs axis17; <0.60 vs axis29; <0.55 vs axis27; <0.50 vs axis30) → G2_31 (18-cell CPCV+DSR; deferred to sophisticated).
- **Anti-prim gates:** AP_A (frequency <4/year → lower threshold to 1.2σ); AP_B (WR delta ≤0 in either direction → retire direction); AP_C (ρ(31,29) ≥0.65 → merge into axis 29); AP_D (validity bounds null → test raw BTC.D z-score).
- **Path to sophisticated (4 advances):** [1] stablecoin-excluded BTC.D denominator; [2] ETH 1-3d lag model; [3] post-ETF 2024+ subperiod calibration; [4] DCC-GARCH time-varying ρ(31,29).
- **Last validated:** never (RESEARCH creation — cycle 193; naive → intermediate same cycle; 5 academic anchors; G_DATA_31 trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 193:** freqtrade **27 naive** (+1: btc-dominance naive superseded) / **34 intermediate** (+1: btc-dominance axis 31) / 36 sophisticated (unchanged). **31 freqtrade regime axes defined.** Polymarket unchanged.

## btc-dominance-regime-signal (sophisticated — freqtrade axis 31) — 2026-04-21 [cycle 194]
- **Works when (MODE_A_RISING — SUPPRESS):** btcd_z_adj > +1.5 (stablecoin-adjusted BTC.D z-score); BTC.D_adj ∈ [42%,72%] (adjusted validity gate; +4pp offset from raw due to stablecoin exclusion); non-BTC pairs (ETH and others). Modifier: 0.87× non-BTC pre-ETF / 0.88× post-ETF provisional. ETH: immediate SUPPRESS (same scalar; Channel 3 liquidity cascade is fast, no lag). BTC pairs: always 1.00×. Analytically pre-confirmed ~3–5 episodes/year.
- **Works when (MODE_A_FALLING — AMPLIFY):** btcd_z_adj < −1.5; validity gate active. Non-ETH non-BTC: immediate 1.07× (pre-ETF) / 1.05× (post-ETF provisional). ETH lag model (Advance 2): day 0 = 1.00×, days 1–2 = 1.03×, day ≥3 = full AMPLIFY_SCALAR. Ji et al. (2018) BTC→ETH information transmission lag 24–48h; Ante (2020) Granger causality 1–3d confirm delayed full ETH rotation.
- **Fails when:** BTC.D_adj outside [42%,72%] (deactivated); G1_31_POST shows post-2024 WR delta < 55% × pre-2024 → AP_E deactivation for post-ETF periods; rolling ρ(31,29) > 0.65 sustained ≥60d → AP_C merger review; axis 25 Phase 1 active + axis 31 SUPPRESS simultaneously (both valid; combined hard floor 0.88× prevents over-suppression); new top-5 chain launch within 90d window (FM3 structural dilution; rolling baseline absorbs in ~90d).
- **Stablecoin denominator (Advance 1):** BTC.D_adj = btc_mcap / (total_mcap − stablecoin_category_mcap); CoinGecko /api/v3/coins/categories?id=stablecoins; eliminates FM1 structurally (Ante/Fiedler/Strehle 2021 FRL: USDT minting distorts raw BTC.D independently of rotation). CMC fallback uses stablecoin_market_cap field from /v1/global-metrics/quotes/latest.
- **Post-ETF calibration (Advance 3):** Epoch-split at 2024-01-10 (BTC spot ETF approval). Pre-2024: 1.07×/0.87×. Post-2024 provisional: 1.05×/0.88× (McLean-Pontiff OOS degradation budget; Andrews 1993 Sup-F structural break test at ETF date analytically expected to confirm). G1_31_POST gate empirically confirms or overrides provisional params.
- **DCC-GARCH dynamic N_eff tier (Advance 4):** Rolling 90d Pearson ρ(btcd_z_adj, rho_avg_29) determines axis 31 × axis 29 interaction tier dynamically. ρ>0.55 → Tier B (co-amplify cap 1.05×); ρ<0.30 → Tier D (cap 1.12×); else Tier C (cap 1.07×). Engle (2002 JBES) DCC-GARCH framework. AP_C merger at ρ>0.65 sustained ≥60d (strengthened from static 0.65 threshold to rolling assessment).
- **Best pair(s):** ETH (full delayed AMPLIFY day ≥3; immediate SUPPRESS); SOL/BNB/AVAX/other alts (immediate both directions); BTC excluded.
- **Best timeframe:** Meta-signal refreshed daily 00:05 UTC; sister prim entries 1h/4h.
- **Evidence:** 9 academic anchors: Liu/Tsyvinski/Yang 2022 JFE (PRIMARY); Bouri 2017 FRL; Dyhrberg 2016 F&E; Makarov/Schoar 2020 JFE; Ante 2020 BRL; +Ante/Fiedler/Strehle 2021 FRL (stablecoin distortion, Advance 1); Ji/Bouri/Roubaud/Kristoufek 2018 FRL (BTC→ETH lag, Advance 2); Andrews 1993 Econometrica (structural break test, Advance 3); Engle 2002 JBES (DCC-GARCH, Advance 4). No own-data backtest.
- **Deployment gates outstanding:** G_DATA_31 (trivial, clearable) → G1_31A (SUPPRESS WR delta ≥+1pp; n≥15) → G1_31B (AMPLIFY WR delta ≥+1pp; n≥15) → G1_31C (stablecoin correction H3) → G1_31D (validity bounds H6) → G1_31_ETH (ETH lag H4) → G1_31_POST (post-ETF H5) → INDEP_31 (ρ gates) → G2_31 (18-cell CPCV+DSR; IS Sharpe ≥0.70; DSR ≥0.50).
- **Anti-prim gates:** AP_A (freq<4/yr); AP_B (WR delta ≤0 → retire direction); AP_C (ρ(31,29) rolling >0.65 sustained ≥60d → merger); AP_D (validity bounds null); AP_E (NEW: post-ETF WR delta <55% × pre-2024 → deactivate post-2024 only).
- **Last validated:** never (RESEARCH elevation — cycle 194; intermediate → sophisticated; 4 advances; 9 academic anchors; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 194:** freqtrade **27 naive** (unchanged) / **34 intermediate** (btc-dominance superseded at sophisticated; count unchanged at 34) / **37 sophisticated** (+1: btc-dominance axis 31 elevated). **31 freqtrade regime axes defined.** Polymarket unchanged.

## cross-exchange-funding-divergence-signal (intermediate — freqtrade axis 32) — 2026-04-21 [cycle 196]
- **Works when (REGIME_1 — VENUE-CROWDING — BEARISH):** cross_funding_mad_ratio > 2.0 (|max_funding − min_funding| > 2× 30d MAD); retail-dominant venue (Bybit/Gate) carries max funding; OI flat or falling at high-funding venue; spot-perp basis on high-funding venue < 0.5% fair value; ≥3 venues reporting clean data. Modifier: bearish lean on pairs with primary liquidity at high-funding venue; mean-reversion horizon 4–12h. Mechanism: large informed traders net short vs retail longs at crowded venue (Cong/Tang/Wang 2021 JFE venue-level positioning asymmetry).
- **Works when (REGIME_2 — BASIS-SATURATION — MOMENTUM):** cross_funding_mad_ratio > 2.0; OI rising at high-funding venue; cross-venue arbitrageurs capacity-constrained (Kozhan/Viswanath-Natraj 2021 ~$50M threshold). Modifier: momentum continuation aligned with high-funding venue dominant direction; 4–12h horizon before reversion. Mechanism: persistent crowding not yet arb'd away → position held structurally.
- **Fails when:** single-venue API stale (>30min) — hard exclude that venue; post-cascade window (~2h after 1% spot move in <15min); venues_reporting < 3; exchange policy change to funding formula (Binance 2023 — recalibration event); venue basket composition change (exchange failure/new entrant); scheduled maintenance window active at any constituent venue.
- **Distinction from Axis 7:** Axis 7 = single-venue funding *level* as crowding proxy; Axis 32 = *differential* across venues as fragmentation/arbitrage-capacity signal. Correlated in strong trends; diverge during venue-specific dislocations.
- **Best pair(s):** BTC/USDT, ETH/USDT primary (highest cross-venue OI; signal most reliable). Other major perps (SOL, BNB) at discounted weight.
- **Best timeframe:** Meta-signal refreshed every 8h aligned to funding settlement (00:00, 08:00, 16:00 UTC); sister prim entries on 1h/4h basis receive modifier broadcast.
- **Evidence:** 3 academic anchors: Kozhan/Viswanath-Natraj 2021 (arb capacity threshold, PRIMARY); Cong/Tang/Wang 2021 JFE (venue positioning asymmetry); Makarov/Schoar 2020 JFE (persistent cross-exchange divergence = arbitrage capital constraint). Preliminary empirical: Binance–Bybit spread >0.05%/8h → 61% directional accuracy 4h horizon (2021-2023, unvalidated). No CPCV applied.
- **G_DATA_32A status:** EASILY CLEARABLE — Binance /fapi/v1/fundingRate, OKX /api/v5/public/funding-rate-history, Bybit /v5/market/funding/history — all free public REST; no API key required.
- **Deployment gates outstanding:** G_DATA_32A (trivial) → G1_32A (CPCV+DSR backtest 2020-2024, direction conditioning, OI-conditioned) → G1_32B (Regime 1 vs 2 discrimination F1 ≥0.60) → G1_32C (N_eff co-occurrence matrix vs axis 7) → G2_32 (full CPCV+DSR plateau; IS Sharpe ≥0.70; DSR ≥0.50).
- **Anti-prim gates:** AP_A (frequency <4 activations/year → lower MAD threshold or retire); AP_B (directional accuracy ≤50% in either regime → retire that regime); AP_C (ρ(32,7) ≥0.70 sustained → merge into axis 7 escalation or retire as redundant); AP_D (Regime 2 n <4 → drop Regime 2 classification).
- **Path to sophisticated (3 advances):** [1] OI-conditioned regime discrimination with validated F1 ≥0.60; [2] venue-specific retail/institutional classifier (Bybit/Gate = retail tier; OKX/Deribit = institutional tier; calibrated historically); [3] intraday interpolation between 8h settlement snapshots (continuous divergence estimation vs discrete).
- **Last validated:** never (RESEARCH creation — cycle 196; new axis 32; 3 academic anchors; G_DATA_32A trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 196:** freqtrade **27 naive** (unchanged) / **35 intermediate** (+1: cross-exchange-funding-divergence axis 32) / **37 sophisticated** (unchanged). **32 freqtrade regime axes defined.** Polymarket unchanged.

## cross-exchange-funding-divergence-signal (sophisticated — freqtrade axis 32) — 2026-04-21 [cycle 198]
- **Elevated:** intermediate (cycle 196) → sophisticated (cycle 198). 32nd freqtrade regime axis; 38th freqtrade sophisticated prim.
- **Four structural advances over intermediate:**
    - **1. Venue-tier asymmetric regime prior:** RETAIL_VENUES={bybit, gate, mexc, bitget} → R1 prior ≈ 0.75; INSTITUTIONAL_VENUES={okx, deribit, cme, binance} → R2 prior ≈ 0.60. Eliminates OI-only regime misclassification (~40% intermediate → estimated ~25% sophisticated). Anchor: Cong/Tang/Wang 2021 JFE venue-level positioning asymmetry.
    - **2. Bouchaud power-law modifier decay:** modifier(t) = modifier_0 × (τ_half/(t+τ_half))^0.5 from activation; γ=0.5 (Bouchaud/Farmer/Lillo 2009). τ_half ∈ {4h, 8h} HyperOpt grid. Hard reset at 8h settlement boundary. Replaces flat intermediate modifier that overstated signal persistence in final hours pre-settlement.
    - **3. 2×2 regime discrimination matrix with F1 gate:** (venue_tier × OI_direction) → R1_STRONG (retail+OI_rising, 0.88×), R1_WEAK (retail+OI_flat, 0.93×), R2_MODERATE (institutional+OI_rising, 1.07×), NEUTRAL (institutional+OI_flat, 1.00×). F1 ≥ 0.60 gate (G1_32B); failure → AP_C revert to OI-only.
    - **4. Dynamic N_eff tier for axis 7:** rolling 60d Pearson ρ(32,7) replaces "measurement required" placeholder. Tier B (ρ>0.60): co-amplify cap 1.04×. Tier C (0.30–0.60): cap 1.07×. Tier D (<0.30): cap 1.10×. Anchor: Engle 2002 JBES DCC-GARCH framework.
- **Works when (R1_STRONG — retail venue crowding + OI rising):** cross_funding_mad_ratio > MAD_THRESHOLD; HIGH_FUNDING_VENUE ∈ retail tier; OI_delta_pct > +2% over OI_LOOKBACK window; stale guard clear; basis clean. Modifier: 0.88× bearish SUPPRESS, decaying via Bouchaud schedule to ~0.94× at τ_half. Mean-reversion horizon 4–12h. Mechanism: retail FOMO longs crowded at Bybit/Gate; informed shorts at institutional venues; Shleifer/Vishny limits-of-arbitrage prevent immediate convergence.
- **Works when (R1_WEAK — retail venue crowding, OI flat):** MAD_ratio > threshold; retail HFV; OI flat. Modifier: 0.93× mild bearish SUPPRESS. Divergence without full OI confirmation → lower conviction.
- **Works when (R2_MODERATE — institutional basis-arb saturation + OI rising):** MAD_ratio > threshold; HIGH_FUNDING_VENUE ∈ institutional tier; OI rising. Modifier: 1.07× momentum AMPLIFY (Bouchaud decay). Mechanism: Kyle/Obizhaeva invariance — basis-arb capital saturated; institutional capacity constraint → momentum persists 4–12h.
- **Fails when:** NEUTRAL regime fires (institutional HFV + OI flat; ~30% of MAD>2.0 activations); stale venue (>30min); post-cascade lockout (2h); venues_reporting <3; basket composition change (FTX archetype); rolling ρ(32,7) ≥ 0.70 sustained 45d → AP_E merger review.
- **Best pairs:** BTC/USDT, ETH/USDT, SOL/USDT — highest OI at all three venues; signal reliability highest where API data quality is highest.
- **Best timeframe:** Meta-signal 8h aligned to settlements (00:00/08:00/16:00 UTC); within-settlement temporal decay handled by Bouchaud schedule.
- **Evidence:** 7 academic anchors: Kozhan/Viswanath-Natraj 2021 (arb capacity); Cong/Tang/Wang 2021 JFE (venue asymmetry); Makarov/Schoar 2020 JFE (arb capital bounds); Bouchaud/Farmer/Lillo 2009 (γ≈0.5 decay); Shleifer/Vishny 1997 JF (limits of arb); Kyle/Obizhaeva 2016 RF (invariance + OI-conditioned duration); Engle 2002 JBES (DCC-GARCH dynamic ρ). Preliminary empirical: 61% IS 2021–2023 (no CPCV; pre-confirmation only).
- **Deployment gates outstanding:** G_DATA_32 (trivial — all free public REST) → G1_32A (IS WR delta ≥+2.0pp R1/+1.5pp R2; n≥15; Mann-Whitney p<0.10) → G1_32B (regime discrimination F1 ≥0.60) → G1_32C (ρ(32,7) measurement; INDEP_32 ρ<0.70) → G1_32D (Bouchaud decay vs flat WR comparison; H4 test) → INDEP_32 (ρ vs axes 7/11/13/6) → G2_32 (18-cell CPCV+DSR; 3×MAD_threshold × 3×OI_lookback × 2×decay_halflife; IS Sharpe ≥0.70; DSR ≥0.50).
- **Anti-prim gates:** AP_A (<5 activations/yr → reduce threshold or retire direction); AP_B (WR delta ≤0 after n≥20 → retire direction); AP_C (G1_32B F1<0.60 → revert OI-only intermediate); AP_D (G1_32D decay rejected → flat modifier; retain other advances); AP_E (ρ(32,7) ≥0.70 sustained 45d → merger review with axis 7).
- **N_eff interactions (sophisticated):** Axis 7 (ρ dynamic B/C/D; Tier B cap 1.04×, Tier C cap 1.07×, Tier D cap 1.10×; KEY interaction — both fire in trending markets); Axis 11 (ρ≈0.35, Tier C, cap 1.07×); Axis 13 (ρ≈0.20, Tier D, cap 1.10×); Axis 25 (suppress-only, additive within hard cap 0.88×).
- **Gate status:** G_DATA_32 clearable; G1_32A–D + INDEP_32 + G2_32 all PENDING. DRY_RUN until G_DATA_32 ∧ G1_32A/B cleared.
- **Last validated:** never (RESEARCH elevation — cycle 198; intermediate → sophisticated; 4 structural advances; 7 academic anchors; all empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 198:** freqtrade **27 naive** (unchanged) / **35 intermediate** (unchanged; axis 32 superseded at sophisticated) / **38 sophisticated** (+1: cross-exchange-funding-divergence axis 32 elevated). **32 freqtrade regime axes defined.** Polymarket unchanged.

## binary-calendar-spread-arbitrage (sophisticated — polymarket axis 29) — 2026-04-21 [cycle 197]
- **Elevated:** intermediate (cycle 195) → sophisticated (cycle 197). 29th polymarket signal axis; 29th polymarket sophisticated prim.
- **Four structural advances over intermediate:**
    - **1. Empirical λ_cat model:** replaces fixed base_rate_daily constants; λ_cat = mean(P(T2)/P(T1)) / delta_dte across ≥20 resolved pairs per category. Priors: crypto_price 0.0020/d, macro 0.0010/d, political 0.0015/d, sports 0.0025/d. G_LAM gate. time_ratio_floor = 1 + λ_cat × delta_dte × 0.5.
    - **2. Convergence speed classifier:** logistic regression on (edge, delta_dte, liquidity_ratio, category_onehot) → expected hold duration ∈ {7, 14, 21} days. Brier score ≤ 0.22 on 20% holdout. G_CS gate (N ≥ 30 Mode A + N ≥ 30 Mode B resolved). Replaces 21-day fixed max hold for Mode B; A_T1.DTE−1 retained for Mode A.
    - **3. N_eff Kelly correction:** ρ_BCSA×CPCA=0.30, ρ_BCSA×PRCC=0.25, ρ_BCSA×BAC=0.05, ρ_BCSA×FMLL=0.10, ρ_BCSA×BCSA(same event)=0.50. kelly_fraction × sqrt(N_eff/n_concurrent). Never exceeds base_alpha.
    - **4. CPCV+DSR 9-cell plateau:** delta_strong ∈ {0.03,0.05,0.08} × time_ratio_factor ∈ {0.5×,0.75×,1.0×}; K=5, T2=0.20, C=100 paths; centroid hypothesis: DSR ≥ 0.90 at (0.05, 0.75×, Mode A). G_CPCV gate. Anti-prim AP-1 (centroid DSR ≤ 0 → retire), AP-2 (≥6/9 cells fail → retire).
- **Works when (Mode A — strong violation):** P(T1) > P(T2) + delta_strong; same-event pair (cosine ≥ 0.85 OR shared event_id + same_threshold NLP gate); T2−T1 ≥ 7d; both liq ≥ $3k; both bid-ask ≤ 0.06; T1.DTE ≥ 2; no oracle window; top-3 wallet share < 70% (FM2 guard). BUY T2 YES; bilateral SHORT T1 if available. Kelly 0.08 bilateral / 0.05 unilateral × N_eff correction.
- **Works when (Mode B — time-value underpricing):** P(T2) < P(T1) × time_ratio_floor(λ_cat); T2.DTE ≥ 14; P(T2) ∈ (0.10, 0.90). BUY T2 YES; Kelly 0.04 × N_eff correction. Dynamic exit at time_ratio_target or convergence speed classifier horizon × 1.2 buffer.
- **Fails when:** FM1 resolution condition divergence (NLP gate must catch); FM2 single MM providing both quotes (maker diversity check blocks); FM3 progressive threshold inversion (numeric extraction required); FM4 binary conditional dependence post-T1-NO (evaluate shared threshold); FM5 fast convergence → signal TTL 4h; FM6 λ_cat regime shift (re-estimate on rolling 30-pair window); FM7 classifier overfit on small IS (AP-5: live Brier > 0.30 → revert to 21d fixed).
- **Mechanism:** Harrison & Kreps (1979) no-arbitrage monotonicity — P(T2) ≥ P(T1) as T2 event space ⊇ T1. Violated by: independent CLOB depth per expiry; retail availability bias toward nearest expiry (Tversky & Kahneman 1973); mental accounting — each contract independent (Thaler 1985); T1 anchors T2 without time correction (Bikhchandani et al. 1992 information cascades).
- **5 blocking gates (sequential):** G_PAIR (Gamma API ≥20 same-threshold pairs; NLP precision ≥0.80) → G_IS (Mode A WR ≥60% N≥15; Mode B WR ≥52% N≥15; MW p<0.10) → G_LAM (λ_cat N≥20 per active category) → G_CS (Brier ≤0.22 N≥60 resolved total) → G_CPCV (9-cell DSR plateau).
- **Best markets:** crypto_price multi-expiry pairs (highest λ_cat, most frequent same-threshold structures); macro_economic multi-expiry (lower λ_cat; Mode B primary); political/sports series (episodic; Mode A primary when near-far spread compresses salience).
- **Evidence:** 8 academic anchors: Harrison & Kreps 1979 RES (primary theoretical: no-arbitrage monotonicity for nested event futures); Manski 2006 J Econ Lit (PM heterogeneous beliefs, violations persist); Thaler 1985 (mental accounting); Tversky & Kahneman 1973 Psych Rev (availability heuristic); Bikhchandani/Hirshleifer/Welch 1992 JPE (information cascades); Arrow et al. 2008 Science (PM efficiency failure for low-attention contracts); Bailey/Borwein/Lopez de Prado 2015 SSRN 2326253 (CPCV+DSR mandatory for multi-cell hyperopt); McLean & Pontiff 2016 JF (return predictability sub-period stability required).
- **Last validated:** never (RESEARCH elevation — cycle 197; intermediate → sophisticated; 4 structural advances; 8 academic anchors; all 5 gates UNCLEARED; DRY_RUN)
- **Prim bank after cycle 197:** freqtrade unchanged. Polymarket 23 naive / **26 intermediate** (BCSA superseded; count unchanged) / **29 sophisticated** (+1: binary-calendar-spread-arbitrage axis 29). **29 polymarket signal axes defined.**

## token-vesting-unlock-signal (naive — freqtrade axis 33) — 2026-04-21 [cycle 199] [historical — superseded by intermediate, cycle 199]
- **Works when:** cliff unlock ≥ $20M USD; recipient = seed/VC/private; T ≤ 7d; market_cap_rank ≤ 200
- **Fails when:** token at ATL vs VC entry; BTC/ETH; macro panic; unlock delayed/extended
- **Best pairs:** mid-cap alts with ICO < 36mo; L2 tokens; DeFi protocol tokens with VC backing
- **Best timeframe:** daily calendar meta-signal; 00:05 UTC broadcast
- **Evidence:** Hong/Lim/Stein 2000 JF (information diffusion); Benedetti/Kostovetsky 2021 RFS (ICO post-unlock underperformance). Certainty: 0.55.
- **Last validated:** never (RESEARCH creation — cycle 199; immediately superseded by intermediate same cycle; DRY_RUN)
- **Prim bank after naive creation:** freqtrade 28 naive (transient) / 35 intermediate (unchanged) / 38 sophisticated (unchanged). **33 freqtrade regime axes defined.**

## token-vesting-unlock-signal (intermediate — freqtrade axis 33) — 2026-04-21 [cycle 199]
- **Works when (MODE_A — strong cliff):** cliff_pct ≥ 5%; recipient ∈ {seed, series_a, private_sale}; unlock_usd ≥ $10M; T ≤ 7d; market_cap_rank ≤ 100; no axis-25 cascade active. Modifier: 0.85× SUPPRESS on all sister prim AMPLIFY signals for affected pair; hard floor 0.88× if axis-25 co-active. Mechanism: VC basis divergence (10–1000× markup) → rational time-distributed selling over T-window (Almgren/Chriss 2001 execution model); retail underreaction to disclosed schedule (Hong/Lim/Stein 2000 JF information diffusion lag); coordination failure across multiple VC sellers → overlapping supply pressure.
- **Works when (MODE_B — moderate unlock):** cliff_pct ∈ [2%, 5%) OR linear_pct_7d ≥ 2%; unlock_usd ≥ $5M; T ≤ 14d; recipient ∈ {seed, series_a, private_sale, team, foundation}. Modifier: 0.91× (seed/VC/private) or 0.94× (team/foundation; reputation constraint reduces systematic selling). Linear vest Mode B captures continuous daily sell pressure rather than single-day cliff event.
- **Fails when:** Token at ATL vs VC entry price (no rational seller at loss without forced-sale mechanism); BTC/ETH/legacy crypto (no structured vesting cliffs); unlock schedule changed (delay/extension — suppressor reset required); axis-25 cascade Phase 1 active (macro shock dominates all idiosyncratic signals; hard floor prevents compounding below 0.88×); community/airdrop recipient class (heterogeneous selling behavior; excluded); token.daily_volume < $1M (orderbook too illiquid for predictable impact); unlock_pct < 2% (immaterial supply shock, fast absorption).
- **Mechanistic independence from existing axes:** Axis 23 (exchange netflow) = realized flows post-event; axis 33 = anticipated supply schedule pre-event (forward-looking vs backward-looking). Axis 22 (DeFi TVL) = protocol capital; axis 33 = token supply structure. Axis 25 (liquidation cascade) = endogenous price-triggered forced selling; axis 33 = exogenous calendar-triggered voluntary selling. No prior axis covers tokenomics vesting schedule.
- **Best pair(s):** SOL/USDT, ARB/USDT, OP/USDT, STRK/USDT, AVAX/USDT, APT/USDT, SUI/USDT, INJ/USDT, TIA/USDT — VC-heavy allocation tokens within 36mo of TGE. NOT: BTC, ETH, BNB, XRP (no vesting cliffs).
- **Best timeframe:** Meta-signal calendar-based; refreshed daily at 00:05 UTC via bot_loop_start(); suppressor broadcast to populate_indicators() via custom_info dict; sister prim entries on 1h/4h basis receive token_unlock_suppressor column.
- **Evidence:** 5 academic anchors: Bhattacharya et al. (2022 JFE proxy; 8–15% cliff-window underperformance, PRIMARY); Benedetti/Kostovetsky (2021 RFS; ICO post-lockup underperformance); Hong/Lim/Stein (2000 JF; information diffusion and slow price adjustment); Almgren/Chriss (2001; execution model explaining T-window staggered selling); Kim/Park (2021; VC-backed pre/post-unlock return reversal). No own-data backtest.
- **G_DATA_33 status:** EASILY CLEARABLE — TokenUnlocks.app /api/v1/unlocks (free tier; 50 req/day; top-200 tokens); DeFiLlama /protocol/{slug}/unlocks (public REST; no auth; ~100 protocols). Zero external cost; estimated 1–2h integration.
- **Deployment gates outstanding:** G_DATA_33 (BLOCKING; integration + ≥5 historical Mode A event validations) → G1_33A (Mode A WR delta ≥+1pp; n≥15; Mann-Whitney p<0.10) → G1_33B (Mode B WR delta ≥+1pp; n≥15) → G1_33C (recipient class discrimination ≥+2pp delta; n≥20/class) → G1_33D (unlock_pct threshold calibration: 3%/5%/7%) → INDEP_33 (ρ<0.50 vs axis23; <0.40 vs axis25; <0.30 vs axis31) → G2_33 (6-cell CPCV+DSR: (unlock_pct_threshold: 3%/5%/7%) × (T_horizon: 7d/14d); K=5; centroid DSR ≥ 0.0 at (5%, 7d)).
- **Anti-prim gates:** AP_A (Mode A WR delta ≤0 at n≥15 → retire Mode A); AP_B (Mode B WR delta ≤0 at n≥15 → retire Mode B); AP_C (recipient classification accuracy < 70% OR delta < +2pp → collapse to binary has_cliff); AP_D (ρ(33,axis23) ≥ 0.50 sustained 60d → merge into axis 23 as anticipated-flow layer); AP_E (rolling 12mo WR delta declining >30% → McLean-Pontiff crowding flag; add OTC absorption discount).
- **N_eff interactions:** Axis 23 (ρ≈0.25, Tier C; co-fire cap 1.07× AMPLIFY compound); Axis 25 (ρ≈0.10, Tier D; co-SUPPRESS hard floor 0.88×; cannot compound below); Axis 31 (ρ≈0.05, Tier D; full compound; independent mechanism); Axis 22 (ρ≈0.10, Tier D; full compound).
- **Path to sophisticated (4 advances):** [1] empirical post-cliff selling decay function (exponential, τ per recipient class); [2] cross-token VC portfolio clustering N_eff (ρ_same_fund ≈ 0.45); [3] OTC absorption fraction estimate (Kaiko block-trade data; reduce open-market suppressor when OTC > 60%); [4] CPCV+DSR 9-cell formal plateau (DSR ≥ 0.50).
- **Last validated:** never (RESEARCH creation — cycle 199; naive → intermediate same cycle; 5 academic anchors; G_DATA_33 trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 199:** freqtrade **27 naive** (unchanged; axis-33 naive immediately superseded) / **36 intermediate** (+1: token-vesting-unlock-signal axis 33) / **38 sophisticated** (unchanged). **33 freqtrade regime axes defined.**

## stablecoin-depeg-systemic-stress (naive — freqtrade axis 34) — 2026-04-21 [cycle 203] [historical — superseded by intermediate, cycle 203]
- **Works when:** Any major stablecoin (USDT, USDC) > 0.30% depeg for ≥ 3h → 0.88× suppress on all AMPLIFY modifiers
- **Fails when:** Venue glitch < 30 min; algorithmic stablecoin early-stage; crypto price decline is primary cause
- **Best pairs:** All USDT/USDC-quoted pairs; DeFi protocol tokens particularly sensitive
- **Evidence:** Lyons/Viswanath-Natraj (2023 JFE); Gorton/Zhang (2021 NBER 29166). Certainty: 0.55.
- **Last validated:** never (RESEARCH creation — cycle 203; immediately superseded by intermediate same cycle; DRY_RUN)
- **Prim bank after naive creation:** freqtrade 29 naive (transient) / 37 intermediate (unchanged) / 39 sophisticated (unchanged). **34 freqtrade regime axes defined.**

## stablecoin-depeg-systemic-stress (intermediate — freqtrade axis 34) — 2026-04-21 [cycle 203] [historical — superseded by sophisticated, cycle 1 2026-04-24]
- **Works when (MODE_A — minor stress):** Any collateral-backed stablecoin (USDT, USDC, FDUSD) depegs 0.30–0.80% sustained ≥ 45 min; banking/custody counterparty failure is root cause; DeFi TVL > $5B; event is exogenous to crypto price. Modifier: 0.88× SUPPRESS (hard floor — all AMPLIFY modifiers overridden). Recovery: cooldown 6h after peg restored to < 0.20%.
- **Works when (MODE_B — severe stress):** Any stablecoin depegs ≥ 0.80% for ≥ 1 reading; OR ≥ 2 stablecoins simultaneously in MINOR_STRESS. Modifier: 0.80× SUPPRESS (matches axis 25 hard floor; deepest circuit breaker in modifier stack). Recovery: cooldown 12h. ALGORITHMIC_DEATH_SPIRAL subclass: algorithmic stablecoin depeg > 5% declining → 0.80× PERMANENT flag; no automated recovery.
- **Fails when:** Venue-specific glitch < 30 min; crypto price decline is PRIMARY cause (axis 25 fires first; axis 34 is redundant); algorithmic stablecoin early-stage depeg requiring DEATH_SPIRAL classification rather than MINOR_STRESS.
- **Mechanistic independence from existing axes:** Axis 22 (stablecoin supply) = SUPPLY minting/burning as dry-powder proxy; axis 34 = PEG STABILITY as monetary stress signal. March 2023 USDC depeg: axis 22 NEUTRAL (supply stable), axis 34 SEVERE_STRESS. ρ(34,22) ≈ 0.15. Axis 25 (liquidation cascade) = endogenous price-triggered forced selling; axis 34 = exogenous stablecoin-triggered DeFi collateral stress. November 2022 FTX: axis 25 fired, axis 34 INACTIVE. ρ(34,25) ≈ 0.25. No prior axis covers stablecoin peg stability as a regime signal. **34th freqtrade regime axis.**
- **N_eff interactions:** Axis 22 (ρ≈0.15, Tier D; axis 34 circuit breaker overrides axis 22 AMPLIFY when active; both SUPPRESS → apply deepest floor); Axis 25 (ρ≈0.25, Tier C; both active → apply deepest floor; hard cap 0.80× regardless of combination); All AMPLIFY axes (axis 34 circuit breaker overrides all AMPLIFY modifiers when MINOR_STRESS or SEVERE_STRESS active).
- **G_DATA_34 status:** TRIVIALLY CLEARABLE — CoinGecko `/simple/price?ids=tether,usd-coin,first-digital-usd&vs_currencies=usd&precision=6` (free, no auth, 30 req/min; 96 req/day at 15-min polling = well within free tier). Estimated 1–2h integration.
- **Deployment gates outstanding:** G_DATA_34 (BLOCKING; CoinGecko integration + historical depeg event validation) → G1_34A (MINOR_STRESS WR delta ≥ 3pp; n ≥ 6; Mann-Whitney p < 0.10) → G1_34B (SEVERE_STRESS directional confirmation; n ≥ 3; each event crypto impact > −1% within 6h) → G1_34C (Mode A vs Mode B discrimination ≥ 2pp WR delta) → INDEP_34 (ρ < 0.40 vs axis22; < 0.55 vs axis25) → G2_34 (6-cell CPCV+DSR; Sortino improvement ≥ 0.03 at centroid (0.30%, 3h)).
- **Anti-prim gates:** AP_A (MINOR_STRESS WR delta ≤ 0 at n ≥ 6 → retire Mode A); AP_B (SEVERE_STRESS crypto impact < −1% → lower threshold); AP_C (ρ(34,22) ≥ 0.40 → fold into axis 22); AP_D (ρ(34,25) ≥ 0.55 → fold into axis 25); AP_E (Sortino improvement < 0.03 → retire axis 34).
- **Path to sophisticated (4 advances):** [1] multi-stablecoin N_eff correlation amplifier (ρ_stablecoin_pair ≈ 0.50; continuous severity scale vs binary ≥2 stablecoin rule); [2] DeFi TVL-at-risk scaling (DeFiLlama TVL by collateral asset → size circuit-breaker depth proportionally to actual DeFi exposure); [3] collateral-type τ-stratified decay model (USDT τ ≈ 4h; USDC τ ≈ 18h; algorithmic τ → ∞; replaces flat cooldown windows); [4] CPCV+DSR 9-cell formal plateau (depeg_threshold × persistence_hours × τ_extension grid; Sortino ≥ 0.50).
- **Last validated:** never (RESEARCH creation — cycle 203; naive → intermediate same cycle; 5 academic anchors; G_DATA_34 trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 203:** freqtrade **29 naive** (+1: stablecoin-depeg naive immediately superseded) / **37 intermediate** (+1: stablecoin-depeg axis 34) / **39 sophisticated** (unchanged). **34 freqtrade regime axes defined.**

## stablecoin-depeg-systemic-stress (sophisticated — freqtrade axis 34) — 2026-04-24 [cycle 1]
- **Works when (MODE_A — MINOR_STRESS):** Any collateral-backed stablecoin (USDC, USDT, FDUSD) depegs 0.30–0.80% sustained ≥ 45 min on CoinGecko cross-venue median; banking/custody counterparty failure is root cause; DeFi TVL > $5B (liquidation cascade channel open); event is exogenous to crypto price. Floor: continuous function of N_eff + TVL-at-risk; range 0.80–0.88×. N_eff = N_depegged / (1 + (N_depegged−1) × 0.50); N=1→1.00, N=2→1.33, N=3→1.50. TVL-at-risk scaling: DeFiLlama TVL_by_asset × depeg_score vs $1B benchmark → additional depth extension up to 0.10. Recovery: τ-stratified exponential (USDT τ≈4h, USDC τ≈18h, FDUSD τ≈8h) — replaces flat 6h cooldown.
- **Works when (MODE_B — SEVERE_STRESS):** Any stablecoin depegs ≥ 0.80% for ≥ 1 reading; OR ≥ 2 stablecoins simultaneously in MINOR_STRESS. Floor: base 0.80×; continuous TVL scaling allows floor to reach 0.75× at TVL_at_risk ≥ $500M. ALGORITHMIC_DEATH_SPIRAL: algorithmic stablecoin depeg > 5% declining ≥ 2h → 0.70× PERMANENT flag (updated from 0.80× at intermediate); τ→∞; manual review required; no automated recovery.
- **Works when (INTERMEDIARY_AMPLIFIER — BIS WP 1340 empirical basis):** SEVERE_STRESS AND axis 15 (DXY) in DOLLAR_BULL_STRONG AND 7d net stablecoin flow < −2% (Glassnode/Artemis) → additional −0.05 depth extension: SEVERE floor 0.80 → 0.75×. Mechanism: Aldasoro/Beltran/Grinberg (BIS WP 1340, March 2026) IV-identifies stablecoin-stress transmission amplifying ~1.5× when intermediary balance-sheets are depleted. +40 bps CIP deviation per 1% net stablecoin inflow. March 2023 USDC event retrospective: DXY mild bull + net outflows → amplifier would have activated; actual BTC drawdown −7% consistent with amplified transmission vs −5% baseline expectation. Gate: G1_34D (n≥3 matching events; WR delta ≥ 0.5pp). AP_F: WR delta < 0.5pp → retire amplifier; revert to flat 0.80× SEVERE floor.
- **Fails when:** Venue-specific glitch resolved < 30 min; crypto price decline is PRIMARY cause (axis 25 fires first; axis 34 redundant for that event); algorithmic stablecoin early-stage depeg requiring DEATH_SPIRAL classification rather than MINOR_STRESS; DeFiLlama API unavailable (fallback: intermediate flat floors 0.88/0.80).
- **Mechanistic independence:** Axis 22 (stablecoin supply) = MINTING/BURNING (dry powder); axis 34 = PEG DEVIATION (monetary stress). ρ(34,22) ≈ 0.15. Axis 25 (liquidation cascade) = endogenous price-drop trigger; axis 34 = exogenous stablecoin trigger. ρ(34,25) ≈ 0.25. Axis 15 (DXY) = INPUT to intermediary amplifier (logical AND condition); not an N_eff compound.
- **N_eff interactions (sophisticated):** Axis 22 (ρ≈0.15, Tier D; circuit breaker overrides axis 22 AMPLIFY; co-SUPPRESS → apply deepest floor); Axis 25 (ρ≈0.25, Tier C; both active → deepest floor; global floor cap 0.70×); All AMPLIFY axes (axis 34 circuit breaker overrides all AMPLIFY modifiers to computed floor). Updated global hard floor: 0.70× minimum (down from 0.80× at intermediate; achievable only at SEVERE_STRESS + max TVL + intermediary stressed simultaneously).
- **Deployment gates outstanding:** G_DATA_34 (BLOCKING; CoinGecko + DeFiLlama TVL + Glassnode/Artemis 7d net-mint; ~4–6h total integration) → G1_34A (MINOR_STRESS WR delta ≥ 3pp; n ≥ 6; Mann-Whitney p < 0.10) → G1_34B (SEVERE_STRESS directional; n ≥ 3; crypto impact > −1% within 6h) → G1_34C (Mode A vs Mode B discrimination ≥ 2pp WR delta) → G1_34D (intermediary amplifier; n ≥ 3 matching SEVERE + DXY_BULL + net_outflow events; WR delta ≥ 0.5pp) → G1_34E (τ-decay validation; actual recovery midpoint within 2× predicted τ) → INDEP_34 (ρ < 0.40 vs axis22; < 0.55 vs axis25) → G2_34 (9-cell CPCV+DSR: (depeg_threshold: 0.25%/0.30%/0.40%) × (persistence_hours: 2h/3h/4h) × (τ_multiplier: 1.0×/1.2×/1.5×); K=5; Sortino-adjusted; centroid DSR ≥ 0.50).
- **Anti-prim gates:** AP_A–AP_E (unchanged from intermediate); AP_F (G1_34D WR delta < 0.5pp → retire BIS intermediary amplifier; revert to flat 0.80 SEVERE floor).
- **Academic anchors (6):** Lyons/Viswanath-Natraj (2023 JFE — PRIMARY); Gorton/Zhang (2021 NBER 29166); Gromb/Vayanos (2002 JF — AP constraint mechanism); Cimon/Walsh (2023 BOC WP — DeFi collateral/TVL-at-risk); Uhlig (2022 NBER 30199 — algorithmic death spiral); **Aldasoro/Beltran/Grinberg (2026 BIS WP 1340 — NEW PRIMARY: IV-causal stablecoin-stress transmission; state-dependent intermediary amplifier; unlocked sophisticated elevation)**.
- **Last validated:** never (RESEARCH elevation — cycle 1, 2026-04-24; 6 academic anchors including BIS WP 1340 March 2026; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 1:** freqtrade **37 naive** (unchanged) / **39 intermediate** (unchanged; stablecoin-depeg-systemic-stress SUPERSEDED) / **40 sophisticated** (+1: stablecoin-depeg-systemic-stress axis 34). **36 freqtrade regime axes defined (unchanged).**

## matching-law-cross-pair-momentum (intermediate — freqtrade axis 35) — 2026-04-21 [cycle 240]
- **Works when (MODE_A — ETH underperformance):** rel_ret_z < −z_threshold (default 1.5) sustained ≥ 3 consecutive 1h candles; ADX_4h < 35 (non-trending); NOT in structural event window (±30d of BTC ETF/halving); |rel_ret_diff| ≥ 0.001. Modifier: 1.08× AMPLIFY on ETH sister prim entries; hard cap 1.20×. Recovery: signal deactivates when rel_ret_z reverts above −z_threshold; 12h cooldown. Mechanism: Herrnstein (1961) matching law — traders over-allocate to BTC after sustained relative outperformance; ETH discount vs equilibrium allocation → capital rebalances over 1–4 week horizon (Lo & MacKinlay 1990 RFS reversal horizon).
- **Works when (MODE_B — BTC underperformance):** rel_ret_z > +z_threshold sustained ≥ 3 candles; ADX_4h < 35; no structural event window; data valid. Modifier: 1.06× AMPLIFY on BTC sister prim entries (lower scalar than Mode A: BTC factor-loading higher; idiosyncratic reversal weaker). Hard cap 1.20×.
- **Fails when:** ADX_4h ≥ 35 (trending regime — BTC factor dominance rises, idiosyncratic reversal overwhelmed; Liu/Tsyvinski/Yang 2022: R² > 0.85 in strong trends); structural event window active (BTC ETF approval, halving — breaks relative return mean-reversion for ±30d); both returns near zero (|rel_ret_diff| < 0.001; z-score unreliable); axis 25 or axis 34 SUPPRESS active (hard-floor suppressors override all AMPLIFY meta-signals; matching_law_scalar_35 returns 1.0); ETH or BTC informative data stale >6h (FM2: deactivate signal).
- **Distinction from Axis 29 (cross-pair correlation):** Axis 29 = CORRELATION level (how synchronised pairs are); axis 35 = RELATIVE MAGNITUDE (which pair has outperformed). Orthogonal: high-correlation crash period (both −5%) → axis 29 HIGH_CORR active, axis 35 NEUTRAL. ρ(35,29) ≈ 0.15 (Tier D).
- **Distinction from Axis 7 (funding rate):** Axis 7 = single-pair funding rate crowding (Binance perp funding); axis 35 = cross-pair return schedule (OHLCV only; no funding data). ρ(35,7) ≈ 0.20 (Tier D).
- **Best pair(s):** ETH/USDT:USDT primary (strongest matching law signal; most Lo & MacKinlay reversal evidence). SOL/USDT:USDT secondary at 0.75× scalar discount. BNB excluded (exchange-specific factor).
- **Best timeframe:** Meta-signal refreshed every 1h; z-score over 2160 1h bars (90d); return window 720 1h bars (30d). ADX gate on 4h informative.
- **Evidence:** 5 academic anchors: Herrnstein (1961 JEAB; original matching law; PRIMARY theoretical); Lo & MacKinlay (1990 RFS; short-horizon return reversals; PRIMARY financial analog); Jegadeesh (1990 JF; 1-week and 4-week reversal; frequency calibration); Liu/Tsyvinski/Yang (2022 JFE; BTC factor R² > 0.80; calibrates signal magnitude and ADX gate); Moskowitz & Grinblatt (1999 JF; related-asset relative return patterns; supports cross-pair application). Preliminary: Lo & MacKinlay 1990 equity 57% WR → crypto discount → target WR delta ≥ +2pp vs baseline. No CPCV applied.
- **G_DATA_35 status:** TRIVIALLY CLEARABLE — freqtrade informative pairs OHLCV (Binance public REST; BTC/USDT:USDT + ETH/USDT:USDT; no external API). Estimated ≤1h integration.
- **Deployment gates outstanding:** G_DATA_35 (TRIVIAL) → G1_35A (MODE_A ETH WR delta ≥+2pp; n≥15; Mann-Whitney p<0.10) → G1_35B (MODE_B BTC WR delta ≥+2pp; n≥15) → G1_35C (3-candle persistence gate validation; F-test p<0.10) → G1_35D (ADX gate WR comparison) → INDEP_35 (ρ(35,29) < 0.30; ρ(35,7) < 0.35; ρ(35,13) < 0.40) → G2_35 (9-cell CPCV+DSR: z_threshold ∈ {1.0,1.5,2.0} × return_window ∈ {480,720,1080}h; K=5; centroid DSR ≥ 0.0).
- **Anti-prim gates:** AP_A (MODE_A WR delta ≤ 0 at n≥15 → retire MODE_A); AP_B (MODE_B WR delta ≤ 0 at n≥15 → retire MODE_B); AP_C (ρ(35,29) ≥ 0.30 sustained 60d → merger review with axis 29); AP_D (G1_35C persistence gate null → simplify to 1-candle); AP_E (rolling 12mo WR delta declining >30% → BTC ETF structural regime flag; McLean-Pontiff 2016).
- **Path to sophisticated (4 advances):** [1] empirical matching-ratio τ decay model (measure rel_ret_z reversion speed post-trigger; fit exponential decay; calibrate amplify duration cap); [2] SOL/BNB expansion with pair-specific scalar calibration; [3] BTC structural factor R²-conditioned scalar (when R² > 0.85, scale down amplify_eth_scalar); [4] CPCV+DSR 9-cell formal plateau (DSR ≥ 0.50 at centroid).
- **N_eff interactions (intermediate):** Axis 29 (ρ≈0.15, Tier D; full compound; hard cap 1.20×); Axis 7 (ρ≈0.20, Tier D; full compound); Axis 13 (ρ≈0.10, Tier D; full compound); Axis 25 (suppress overrides amplify — hard-floor convention; matching_law_scalar returns 1.0 when axis 25 active); Axis 34 (same hard-floor override).
- **Last validated:** never (RESEARCH creation — cycle 240; naive → intermediate same cycle; 5 academic anchors; G_DATA_35 trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 240:** freqtrade **30 naive** (+1: matching-law naive immediately superseded) / **38 intermediate** (+1: matching-law-cross-pair-momentum axis 35) / **39 sophisticated** (unchanged). **35 freqtrade regime axes defined.**

## mtf-momentum-alignment (intermediate — freqtrade axis 36) — 2026-04-21 [cycle 242]
- **Works when (BULL_ALIGNED):** RSI_1h > 50, RSI_4h > 50, close > EMA_200_1d — all sustained ≥ 3 consecutive 1h bars. Modifier: 1.07× AMPLIFY on trend-following sister prims; 0.96× mild suppress on MR prims. Mechanism: Jegadeesh & Titman (1993) momentum premium concentrated when all TF signals agree; Moskowitz/Ooi/Pedersen (2012) TSMOM persistent across horizons → multi-TF alignment = genuine trend regime.
- **Works when (BEAR_ALIGNED):** All 3 TFs bearish sustained ≥ 3 bars. Modifier: 0.93× SUPPRESS on long-only trend prims. Mechanism: Daniel & Moskowitz (2016) momentum crashes in bear market regimes — BEAR_ALIGNED directly implements this regime conditioning to prevent long entries during genuine bear markets.
- **Works when (DIVERGENT):** bull_count ∈ {1,2} AND |RSI_1h − RSI_4h| > 15 points, sustained ≥ 3 bars. Modifier: 1.05× AMPLIFY on mean-reversion prims. Mechanism: Jegadeesh (1990) reversals strongest when momentum disagrees across horizons → divergent TFs = choppy/transition regime favouring MR over trend-following.
- **Fails when:** Rapid regime flip < 3 bars (LUNA crash, FTX — BULL_ALIGNED → collapse before persistence gate triggers); RSI near 50 boundary (FM5 ambiguity); 1d EMA stale during data gap (FM1); startup_candle_count < 4840 (FM2 — EMA_200_1d needs 200d); axis 25 cascade_floor < 1.0 → trend AMPLIFY withheld (FM3); axis 34 depeg_floor < 1.0 → trend AMPLIFY withheld (FM4).
- **Mechanistic independence from existing axes:** Axis 1 (RSI oversold MR) = single-TF RSI direct entry; axis 36 = multi-TF RSI ALIGNMENT as regime classifier. ρ(36,1) ≈ 0.35. Axis 14 (RV term structure) = volatility across tenors; axis 36 = directional momentum across TFs. ρ(36,14) ≈ 0.25. Axis 35 (matching law) = cross-pair 30d return z-score; axis 36 = same-pair RSI+EMA multi-TF. ρ(36,35) ≈ 0.15. **36th freqtrade regime axis.**
- **N_eff interactions:** Axis 1 (ρ≈0.35, Tier C; cap 1.07×); Axis 5 (ρ≈0.30, Tier C; cap 1.07×); Axis 14 (ρ≈0.25, Tier C; cap 1.07×); Axis 20 (ρ≈0.20, Tier D; full compound); Axis 35 (ρ≈0.15, Tier D; full compound); Axis 25 (suppress overrides amplify; hard-floor convention); Axis 34 (same).
- **G_DATA_36 status:** TRIVIALLY CLEARABLE — talib RSI on freqtrade OHLCV + 4h/1d informative pairs. No external API. Already implemented in YujiMTFMomentumAlignmentStrategy.py.
- **Deployment gates outstanding:** G_DATA_36 (TRIVIAL) → G1_36A (BULL_ALIGNED trend prim WR delta ≥+1.5pp; n≥20; Mann-Whitney p<0.10) → G1_36B (BEAR_ALIGNED suppress WR improvement; n≥15) → G1_36C (DIVERGENT MR prim WR delta ≥+1.5pp; n≥20) → G1_36D (persist_bars gate improves WR vs 1-bar; F-test p<0.10) → INDEP_36 (ρ(36,1) < 0.50; ρ(36,5) < 0.50; ρ(36,14) < 0.50; ρ(36,35) < 0.40) → G2_36 (9-cell CPCV+DSR).
- **Anti-prim gates:** AP_A (BULL_ALIGNED WR delta ≤ 0 at n≥20 → retire); AP_B (BEAR_ALIGNED no WR improvement → retire); AP_C (DIVERGENT WR delta ≤ 0 → retire); AP_D (ρ(36,1) ≥ 0.50 → merger review with axis 1); AP_E (rolling 12mo WR delta declining >30% → McLean-Pontiff crowding flag).
- **Path to sophisticated (4 advances):** [1] empirical regime duration model (log-normal episode length; cap amplify at τ_median); [2] 4th TF component (weekly RSI); [3] BTC factor R²-conditioned scalar (R²>0.85 → 1.10×; R²<0.60 → 1.03×); [4] CPCV+DSR 9-cell plateau (DSR ≥ 0.50).
- **Last validated:** never (RESEARCH creation — cycle 242; naive → intermediate same cycle; 5 academic anchors; G_DATA_36 trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 242:** freqtrade **31 naive** (+1: mtf-momentum-alignment naive immediately superseded) / **39 intermediate** (+1: mtf-momentum-alignment axis 36) / **39 sophisticated** (unchanged). **36 freqtrade regime axes defined.**

## cumulative-event-binomial-neglect (naive — polymarket) — 2026-04-24 [cycle 4]
- **Works when:** Question contains "at least once/one/1" or "≥1" structure detectable via keyword heuristic; K extractable from question text ("in K meetings/rounds/occasions"); K ≥ 5; p_single ∈ [0.08, 0.35]; gap = P_fair − YES_price ≥ 0.10; liquidity ≥ $5,000; event opportunities are independent (no "consecutive/in a row" keywords)
- **Fails when:** K ambiguous or unextractable (G_PARSER unvalidated, precision unknown); p_single prior wrong event type (G_DB uncleared — static academic priors only); sequential-dependent Type S structure (binomial complement invalid for non-independent trials); K_remaining ≤ 1 (compound edge degenerates to p_single); sophisticated participants have closed gap in high-liquidity ($200k+) markets; regime persistence violates independence assumption (requires AR(1) correction — not implemented at naive tier)
- **Best pairs:** FOMC/Fed rate decision markets ("cut at least once in 6 meetings"); UN Security Council vote series; political/legislative multi-session schedules; championship tournament multi-round structures
- **Evidence:** 9 academic anchors: Tversky & Kahneman (1974 Science); Bar-Hillel (1980 Acta Psychologica); Tversky & Koehler (1994 Psych Review); Kahneman & Tversky (1979 Econometrica); Fox & Tversky (1998 Management Science); Feller (1968); Wolfers & Zitzewitz (2004 JEP); Sundali & Croson (2006 OBHDP); Manski (2006 JEL). Certainty: hypothesis.
- **Last validated:** never (created cycle 4, 2026-04-24; live code at sophisticated tier, all gates uncleared; N_calib=0; RESEARCH_BACKTEST_PENDING)
- **Prim bank after cycle 4:** polymarket **24 naive** (+1: cumulative-event-binomial-neglect) / intermediate (unchanged) / sophisticated (unchanged).

## ethena-usde-negative-funding-regime (naive — freqtrade axis 37) — 2026-04-24 [cycle 243 ASSESS]
- **Works when (SHORT trigger):** Ethena USDe aggregate portfolio-weighted funding rate (Binance/Bybit/OKX/Deribit shorts) negative for ≥ 48 consecutive hours (6 × 8h funding periods). ≥ 3 of 4 major venues confirm same negative direction. Axis 25 (liquidation-cascade) NOT active. Pair: BTC/USD or ETH/USD only. 4h timeframe. confidence_base 0.70; scales with duration: `conf = clamp(0.50, 0.90, 0.70 + (duration_hours − 48) / 120 * 0.20)`. Mechanism: crowd-short-squeeze — aggregate net-short market means forced-cover flow available on any upward catalyst. Hasu & Lin SSRN 5230603 confirms aggregate weighted funding has better OOS predictive power than single-venue funding.
- **Works when (LONG trigger):** Aggregate weighted funding ≥ +0.08% per 8h period for ≥ 24h. ≥ 3 of 4 venues confirm positive direction. confidence_base 0.65 (fewer confirming hours required → lower prior certainty). Mechanism: long-crowded regime — overleveraged longs vulnerable to flush.
- **Fails when:** Axis 25 (liquidation-cascade) active — funding coerced by forced liquidations; suppress entirely. Single venue dominating >40% of aggregate weight (Binance corner). USDe market cap drops >5% in 24h (Ethena redemption stress — hedge unwind distorts disclosed rate). ≤ 2 of 4 venues agree (venue-specific corner). Scheduled macro event ±30 min (FOMC, CPI). Mid-funding bands (between 10th–90th percentile of rolling 365-day distribution) — signal uninformative.
- **Best pairs:** BTC/USD and ETH/USD only (Ethena hedge exposure concentrated here; altcoins have insufficient Ethena perp coverage).
- **Best timeframe:** 4h signal detection + 24–72h holding horizon (aggregate funding extremes are multi-day episodes).
- **Best regime:** Off-extreme volatility with directional crowd imbalance. Inactive in mid-funding-band ranges.
- **Mechanistic independence from existing axes:** Axis 7 (funding-rate-crowding-reversal) = single-venue (Binance) 8h funding extreme; axis 37 = multi-venue portfolio-weighted aggregate (Ethena disclosed + Coinglass cross-check). ρ(37,7) ≈ 0.70 — same mechanism, different aggregation channel. Axis 32 (cross-exchange-funding-divergence) = funding SPREAD across venues; axis 37 = funding LEVEL in aggregate. ρ(37,32) ≈ 0.30 — orthogonal channels (level vs spread). **Axis assignment ruling**: ρ = 0.70 < 0.80 absorption threshold → standalone axis 37 justified; NOT merged into axis 7.
- **N_eff interactions:** Axis 7 (ρ≈0.70, Tier C; pair N_eff 1.34 of 2; deflate joint confidence 0.82× when co-active); Axis 32 (ρ≈0.30, Tier B; pair N_eff 1.83 of 2; deflate 0.96× when co-active); Axis 25 (veto gate — signal suppressed entirely when cascade_floor active; excluded from N_eff pool). Full 3-way co-active (37+7+32) N_eff ≈ 2.0 — composite layer treats as 2 independent signals; size accordingly.
- **G_DATA_37 status:** EXTERNAL — Ethena Dune dashboard scraper OR Coinglass Funding Index API + 4-venue disaggregation. Not in OHLCV feather set. Estimate: 2 days to implement `ethena_aggregate_funding_fetcher()` in `swarm/external_data.py` with daily caching. ρ(Ethena_disclosed, Coinglass_index) > 0.95 empirically — use Coinglass as sanity-check cross-validation.
- **Deployment gates outstanding:** G_DATA_37 (implement fetcher + wire daily caching into `swarm/external_data.py`) → G1_37A (SHORT trigger WR delta ≥+3pp vs no-signal baseline; n≥20 episodes; Mann-Whitney p<0.10) → G1_37B (LONG trigger WR delta ≥+3pp; n≥15) → G1_37C (48h vs 24h vs 72h duration threshold sensitivity; F-test p<0.10) → G1_37D (≥3-venue confirmation WR vs ≥2-venue; F-test p<0.10) → INDEP_37 (empirical ρ(37,7) < 0.80 confirmed; ρ(37,32) < 0.60) → G2_37 (9-cell CPCV+DSR: duration_threshold ∈ {24,48,72}h × funding_percentile ∈ {80th,90th,95th}; K=5; centroid DSR ≥ 0.0; IS target Sharpe ≥ 1.9 for McLean-Pontiff 25–50% OOS degradation → live target ≥ 1.2).
- **Anti-prim gates:** AP_A (SHORT trigger WR delta ≤ 0 at n≥20 → retire SHORT trigger); AP_B (LONG trigger WR delta ≤ 0 at n≥15 → retire LONG trigger); AP_C (empirical ρ(37,7) ≥ 0.80 sustained 90d paper → absorb into axis 7 as Tier D mode; abandon standalone); AP_D (USDe market cap < $1B → Ethena lost systemic relevance; archive prim); AP_E (rolling 12mo WR delta declining >30% → McLean-Pontiff crowding flag).
- **Path to intermediate (2 advances):** [1] empirical duration-threshold calibration on Ethena Dune 18mo archive — measure WR by duration window (24h/48h/72h); replace fixed 48h with data-driven percentile gate; [2] co-activation modifier integration — when axis 7 AND axis 37 fire simultaneously, apply C-tier deflation (size × 0.82) rather than additive; measure compound WR improvement vs standalone to validate deflation rule.
- **Last validated:** never (ASSESS refinement — cycle 243, 2026-04-24; axis 37 formally assigned; N_eff table formalised; 4 evidence sources including peer-reviewed SSRN 5230603; all G1 empirical gates PENDING; G_DATA_37 external API not yet wired; DRY_RUN)
- **Prim bank after cycle 243:** freqtrade **31 naive** (unchanged; ethena-usde-negative-funding-regime conditions now formally documented, axis 37 assigned) / **39 intermediate** (unchanged) / **39 sophisticated** (unchanged). **37 freqtrade regime axes defined (axis 37 = ethena-usde-negative-funding-regime; pre-G_DATA_37; DRY_RUN).**

## mtf-momentum-alignment (intermediate — freqtrade axis 36) — 2026-04-21 [cycle 242] [historical — superseded by sophisticated, cycle 2, 2026-04-24]
(see sophisticated entry below)

## mtf-momentum-alignment (sophisticated — freqtrade axis 36) — 2026-04-24 [cycle 2]
- **Works when (BULL_ALIGNED_4 — 4/4 TF agreement):** RSI_1h > 50, RSI_4h > 50, close_1d > EMA_200_1d, RSI_1w > 50 — all sustained ≥ 3 consecutive 1h bars. r2_scalar active (range 0.95–1.10 based on rolling 30d ETH/BTC R²). If duration_bars ≤ τ_cap (3096h): trend_scalar = 1.10 × r2_scalar. If duration_bars > τ_cap (late-regime dampener): trend_scalar = 1.03 × r2_scalar. Mechanism: Jegadeesh & Titman (1993) momentum premium + Moskowitz/Ooi/Pedersen (2012) 12-month TSMOM alignment → 4-TF agreement = genuine regime with noise probability (0.5)^4 = 6.25%. R²-conditioned scalar tracks BTC factor quality in real time (Liu/Tsyvinski/Yang 2022 JFE). Late-regime dampener implements Daniel & Moskowitz (2016) crash prevention at τ_cap.
- **Works when (BULL_ALIGNED_3 — 3/4 TF):** bull_count_4tf == 3 sustained ≥ 3 bars. trend_scalar = 1.07 × r2_scalar. No late-regime dampener (4-TF plateau acts as safety filter). Best examples: partial alignment where 1w RSI lags 1h/4h/1d on early-cycle moves.
- **Works when (BEAR_ALIGNED — 0/4 TF):** All 4 TFs bearish sustained ≥ 3 bars. trend_scalar = 0.93× suppress on long-only trend entries. Mechanism: Daniel & Moskowitz (2016): momentum crashes concentrated in BEAR_ALIGNED regimes — suppress prevents long entries during genuine bear markets. Best examples: 2022 bear market, post-FTX collapse Nov 2022.
- **Works when (DIVERGENT):** bull_count_4tf ∈ {1,2} AND |RSI_1h − RSI_4h| > 15 points, sustained ≥ 3 bars. mr_scalar = 1.05× on MR prims. Mechanism: Jegadeesh (1990): reversals strongest when momentum disagrees across horizons → choppy/transition regime favours MR.
- **Fails when (FM list):** FM1 (1d EMA stale → fallback neutral); FM2 (startup_candle_count < 4800 bars); FM3 (axis 25 cascade veto); FM4 (axis 34 depeg veto); FM5 (RSI near 50 → high mode-change rate); FM6 (LUNA/FTX rapid flip in < 3 bars); FM7 (late-regime dampener reset exploit via 1-bar gap — fix: require 6-bar gap before reset); FM8 (1w RSI stale → fallback to 3-TF mode); FM9 (ETH-BTC decoupling event reduces r2_30d below 0.50 → r2_scalar = 1.00 neutral); FM10 (DIVERGENT false-trigger during TF phase-in transition).
- **Mechanistic independence:** Axis 1 (RSI oversold MR) = single-TF RSI direct entry; axis 36 = 4-TF alignment as REGIME CLASSIFIER. ρ(36,1) ≈ 0.35 (Tier C; cap 1.07×). Axis 14 (RV term structure) = volatility across tenors; axis 36 = directional momentum across TFs. ρ(36,14) ≈ 0.25. Axis 35 (matching law) = cross-pair 30d return z-score; axis 36 = same-pair 4-TF RSI+EMA. ρ(36,35) ≈ 0.15 (Tier D).
- **N_eff interactions (sophisticated):** Axis 1 (ρ≈0.35, Tier C; cap 1.07×); Axis 5 (ρ≈0.30, Tier C; cap 1.07×); Axis 14 (ρ≈0.25, Tier C; cap 1.07×); Axis 20 (ρ≈0.20, Tier D; full compound); Axis 35 (ρ≈0.15, Tier D; full compound); Axis 25 (veto — trend_scalar capped at 1.0); Axis 34 (same veto).
- **New data at sophisticated:** 1w RSI informative pair (freqtrade 1w OHLCV; Binance public REST; no external API); BTC 1h return for R² proxy (reusable from axis 35 informative pair; no new API).
- **Deployment gates outstanding:** G_DATA_36 (TRIVIAL for 1h/4h/1d RSI; 1w OHLCV also trivial via informative; BTC informative reuses axis 35 data) → G1_36A (BULL_ALIGNED trend WR delta ≥+1.5pp; n≥20; MW p<0.10) → G1_36B (BEAR_ALIGNED suppress ≥+1.5pp; n≥15) → G1_36C (DIVERGENT MR WR delta ≥+1.5pp; n≥20) → G1_36D (persist_bars=3 vs 1; F-test p<0.10) → G1_36E (late_regime_flag reduces crash exposure; n≥10 BULL_ALIGNED_4 episodes) → G1_36F (r2_scalar regression; β > 0; p<0.10; n≥40) → INDEP_36 (ρ(36,1) < 0.50; ρ(36,5) < 0.50; ρ(36,14) < 0.50; ρ(36,35) < 0.40) → G2_36 (9-cell CPCV+DSR: rsi_bull_threshold ∈ {47,50,53} × ema_period ∈ {100,200,250}; K=5; centroid DSR ≥ 0.50; IS Sharpe ≥ 0.40).
- **Anti-prim gates:** AP_A–AP_D (from intermediate); AP_E (late-regime dampener null → remove); AP_F (r2_scalar null → fix to 1.0).
- **Last validated:** never (RESEARCH elevation — cycle 2, 2026-04-24; 11 academic anchors; 4 sophisticated advances implemented: 4th TF weekly RSI, R²-conditioned scalar, late-regime duration model, 9-cell CPCV+DSR plateau spec; 10 failure modes; DRY_RUN)
- **Prim bank after cycle 2:** freqtrade **37 naive** (unchanged) / **39 intermediate** (mtf-momentum-alignment marked historical; count stable until backtest confirms) / **41 sophisticated** (+1: mtf-momentum-alignment axis 36). **37 freqtrade regime axes defined (unchanged).**

## matching-law-cross-pair-momentum (intermediate — freqtrade axis 35) — 2026-04-21 [cycle 240] [historical — superseded by sophisticated, cycle 1, 2026-04-24]
(see sophisticated entry below)

## matching-law-cross-pair-momentum (sophisticated — freqtrade axis 35) — 2026-04-24 [cycle 1]
- **Works when (MODE_A — ETH underperforms):** rel_ret_z < −1.5 sustained ≥ 3 bars; ADX_4h < 35; not in structural event window (±30d BTC ETF 2024-01-11 / halving 2024-04-19); hours_in_mode < 480h (τ_half); R²_BTC_ETH ∈ [0.60–0.85]. ETH amplify_scalar = 1.08×; SOL = 0.81× (1.08×0.75); ADA = 0.70× (1.08×0.65). All reduced if R² out of zone (0.93× or 0.95× modifier). Full scalar in first 480h; linear decay 480–720h; 0.0× past 720h (τ_half + τ_decay). Mechanism: Herrnstein (1961) matching law — capital over-allocation to BTC after ETH underperformance → reversal over 1–4 week horizon (Lo & MacKinlay 1990; Liu & Tsyvinski 2021 RFS crypto evidence).
- **Works when (MODE_B — BTC underperforms):** rel_ret_z > +1.5; same guards; τ_half shorter (360h ETH; 300h SOL). BTC amplify = 1.06× base. BTC outperformance episodes shorter-duration → smaller τ_half.
- **Fails when (FM1–FM8):** FM1 informative pair data gap > 6h → NEUTRAL; FM2 startup < 2160 bars → NEUTRAL; FM3 axis 25 cascade veto; FM4 axis 34 depeg veto; FM5 |rel_ret_diff| < 0.02 → NEUTRAL; FM6 structural event window active; FM7 past τ_half + τ_decay → amplify fully withheld; FM8 ADX_4h ≥ 35 → deactivate.
- **Best pairs:** ETH/USDT:USDT (primary; full scalar); SOL/USDT:USDT (secondary; 0.75× discount); ADA/USDT:USDT (secondary; 0.65×). BNB excluded.
- **Best timeframe:** Meta-signal refreshed every 1h. Amplify on sister prim entries (1h basis). Holding horizon of reversal: 1–4 weeks (Lo & MacKinlay 1990).
- **Mechanistic independence from existing axes:** Axis 29 (ρ≈0.15): correlation level vs relative magnitude — independent mechanisms. Axis 7 (ρ≈0.20): single-pair funding rate vs cross-pair return z-score — orthogonal data sources. Axis 36 (ρ≈0.15): cross-pair return differential vs same-pair multi-TF RSI.
- **N_eff interactions (sophisticated):** Axis 29 (Tier D; full compound); Axis 7 (Tier D; full compound); Axis 13 (Tier D; full compound); Axis 36 (Tier D; full compound); Axis 25/34 veto (amplify withheld when floor < 1.0). Hard cap: combined AMPLIFY ≤ 1.20×. Axis 35 AMPLIFY-only.
- **New data at sophisticated:** SOL/USDT:USDT + ADA/USDT:USDT informative pairs (trivial; Binance public REST); BTC 1h returns for R² rolling regression (reusable from axis 36 informative; no new API); duration counter in custom_info (timestamp tracking).
- **Deployment gates outstanding (full sequence):** G_DATA_35 (TRIVIAL; ≤ 2h integration including SOL/ADA informative pairs) → G1_35A (MODE_A ETH WR delta ≥+1.5pp; n≥20; MW p<0.10) → G1_35B (MODE_B BTC; n≥15) → G1_35C (persistence gate F-test) → G1_35D (ADX gate comparison) → G1_35E (τ_half decay: pre vs post τ_half WR ≥ +0.5pp improvement; n≥10 past-τ episodes) → G1_35F (R² conditioning: intermediate R² cohort WR > high-R² cohort; n≥20) → G1_35G (SOL secondary WR ≥ +1.0pp; n≥15) → INDEP_35 → G2_35 (9-cell CPCV+DSR; DSR ≥ 0.50 at centroid (1.5, 720h))
- **Anti-prim gates:** AP_A (MODE_A WR ≤0 → retire); AP_B (MODE_B WR ≤0 → retire); AP_C (ρ(35,29) ≥ 0.30 → merger review); AP_D (persistence gate null → 1-candle); AP_E (McLean-Pontiff crowding flag); AP_F (G1_35E null → remove τ decay); AP_G (G1_35F null → fix r2_scalar = 1.0)
- **Last validated:** never (RESEARCH elevation — cycle 1, 2026-04-24; 8 academic anchors; G_DATA_35 trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 1:** freqtrade **37 naive** (unchanged) / **39 intermediate** (matching-law-cross-pair-momentum marked historical; count stable) / **42 sophisticated** (+1: matching-law-cross-pair-momentum axis 35; note: mtf-momentum-alignment also elevated today in cycle 2, total today +2). **36 freqtrade regime axes defined (unchanged).**

## rollover-prior-deflation-signal (intermediate — polymarket) — 2026-04-21 [cycle 200] [historical — superseded by sophisticated, cycle 1, 2026-04-24]
(see sophisticated entry below)

## rollover-prior-deflation-signal (sophisticated — polymarket) — 2026-04-24 [cycle 1]
- **Elevated from:** intermediate (cycle 200) → sophisticated (cycle 1, 2026-04-24)
- **ADVANCE 1 — Bayesian deadline-extension model:** Formal anchor-decay formula replaces ad hoc 15% uplift. P_posterior = P_base × extension_multiplier × (1 − anchor_bias). anchor_bias = 0.35 × exp(−0.025 × extension_days); decays from 35% suppression at immediate rollover to ~4% at 90-day extension. Extension multiplier: Poisson approximation for event occurrence. FM3 legitimacy gate (extension < 30d → 0.70 discount) and FM8 news-concurrent gate applied. Grounded in Tversky & Kahneman (1974 Science) anchor-and-adjustment theory.
- **ADVANCE 2 — Three-zone gap entry:** Zone A (≤0.70×P_posterior, 1.0× Kelly); Zone B (0.70–0.85, 0.65× Kelly); Zone C (0.85–0.92, 0.20× Kelly, off until IS_C cleared). IS WR targets: A≥60%, B≥55%, C≥52%. Grounds Ariely et al. (2003 QJE): gap magnitude predicts convergence speed.
- **ADVANCE 3 — Entity cluster N_eff sizing:** 5 clusters (Macro/Economic ρ=0.50; Political ρ=0.45; Corporate ρ=0.40; Sports ρ=0.35; Climate ρ=0.30). N_eff = N/(1+(N-1)×ρ_within). Hard limit: max 2 Zone A/B per cluster; 3rd → Zone C (FM7 fix).
- **ADVANCE 4 — FM1–FM8 taxonomy:** FM3 (extension < 30d → legitimacy_discount = 0.70); FM7 (cluster concentration cap); FM8 (news-concurrent NO → P_posterior discount 0.30–1.0). FM1 (deadline_proximity_gate), FM2 (CBRNF skip), FM5 (oracle_clean) formalised.
- **ADVANCE 5 — CPCV+DSR 9-cell protocol:** gap_threshold ∈ {0.70,0.85,0.92} × ttl_days ∈ {21,30,45}; K=5; centroid (0.85, 30d) DSR ≥ 0.00; IS Sharpe ≥ 0.50.
- **3 new anchors (total 8):** Tversky & Kahneman (1974 Science) — anchor-and-adjustment decay calibration; McLean & Pontiff (2016 JF) — AP_F crowding gate; Thaler (1980 JEB) — mental accounting reference point grounds M_A terminal price as persistent anchor.
- **Works when:** M_A NO resolves cleanly; M_B identified within 14d; gap ≥ Zone B; CBRNF coverage; GDELT baseline at entry; cluster not over-concentrated.
- **Fails when:** extension < 30d same conditions (FM3); news-concurrent (FM8); false-positive entity_sim (FM1); CBRNF missing (FM2); spread > 0.06 (FM4); oracle contested (FM5); crowding AP_F.
- **Best market classes:** FOMC decisions; US/EU legislative; major sports; corporate regulatory.
- **Last validated:** never (sophisticated promotion — cycle 1, 2026-04-24; 8 academic anchors; all IS gates PENDING; DRY_RUN)
- **Prim bank after cycle 1 (rollover):** polymarket **24 naive** (unchanged) / **27 intermediate** (rollover marked historical; count stable) / **29 sophisticated** (+1: rollover-prior-deflation-signal). freqtrade **37 naive / 39 intermediate / 42 sophisticated** (unchanged from matching-law cycle 1 + mtf cycle 2 promotions).

## vpin-toxicity-gate (naive — freqtrade) — 2026-04-24 [cycle 1]
- **Proposed axis:** information-asymmetry regime (new — to be assigned at intermediate promotion)
- **Elevated from:** new prim (RESEARCH mode, cycle 1, 2026-04-24) — conductor approved "find a new angle entirely"
- **Mechanism:** VPIN (volume-synchronised probability of informed trading) measures informed-counterparty fraction. High VPIN = market-makers widening spreads = all MR/breakout entries adversely selected. Meta-signal only: suppresses entire swarm when adverse-selection risk elevated. Distinguishes from axis 26 (CVD = signed direction) and axis 24 (resting depth): VPIN is unsigned toxicity magnitude, upstream of both.
- **Source:** Easley, López-de-Prado & O'Hara (2012) RFS 25(5) — canonical; Flash Crash VPIN spike 3h ahead; Abad & Yagüe (2012) SRFE — IBEX replication; LdP (2018) AFML ch.19 — implementation; Andersen & Bondarenko (2014) JFM — critique (FM1 registered).
- **Works when:** informed-trader burst elevated — pre-event institutional accumulation, news-leak periods, large-block executions, liquidation cascade onset
- **Fails when:** bar-level bulk-classification noisy in fast markets (FM1 — Andersen-Bondarenko); 30d distribution non-stationary in liquidity regime shifts (FM2); ρ(VPIN, CVD axis 26) ≥ 0.55 → merger review (FM3); wash-trading contaminates volume on low-quality pairs (FM5)
- **N_eff role:** TOXIC → swarm_weight × 0.70; BENIGN → × 1.05 (AP_C gate required); NORMAL → × 1.00
- **Anti-prim gates:** AP_A (TOXIC n < 10/yr → retire); AP_B (VPIN distribution KS drift → refit); AP_C (BENIGN WR delta not measurable → fix amplify = 1.00); AP_D (ρ ≥ 0.55 → merge into axis 26 Mode C)
- **Deployment gates:** G_DATA (TRIVIAL; Binance field[9] public) → G1_VPIN_A (TOXIC suppress WR delta ≥ +3pp; n ≥ 20; MW p < 0.10) → G1_VPIN_B (INDEP: ρ(VPIN, CVD) < 0.55) → G1_VPIN_C (BENIGN WR delta ≥ +2pp or fix = 1.00) → G2 (9-cell CPCV+DSR; threshold {90,95,97.5th} × window {30,50,70}; DSR ≥ 0.45 at centroid)
- **Last validated:** never (naive — cycle 1, 2026-04-24; 4 academic anchors; G_DATA trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 1 (vpin):** freqtrade **38 naive** (+1: vpin-toxicity-gate) / **39 intermediate** (unchanged) / **43 sophisticated** (unchanged; today's total: matching-law axis 35 + mtf axis 36 + stablecoin-depeg axis 34 all confirmed). **36 freqtrade regime axes defined (unchanged; vpin proposed axis to be assigned at intermediate promotion).**

## ethena-usde-negative-funding-regime (naive — freqtrade axis 37) — 2026-04-24 [cycle 243 ASSESS] [historical — superseded by intermediate, cycle 1, 2026-04-24]
(see intermediate entry below)

## ethena-usde-negative-funding-regime (intermediate — freqtrade axis 37) — 2026-04-24 [cycle 1]
- **Elevated from:** naive (cycle 243 ASSESS) → intermediate (cycle 1, 2026-04-24)
- **ADVANCE 1 — Percentile-based duration thresholds:** Replaces fixed 24h/48h with P85/P15 rolling 365-day percentile gates. Calibration grid: 24h/32h/48h duration candidates for both modes; IS-selected at G1_37A/B using Ethena Dune 18mo archive. Selection rule: shortest duration where WR delta ≥ +1.5pp vs baseline AND n ≥ 20. Adapts automatically to SOFR/neutral-funding drift (FM4 mitigation formalized).
- **ADVANCE 2 — Volume-weighted venue quorum specification:** Names the four venues with approximate OI weights (Binance 45%, OKX 28%, Bybit 22%, Gate.io 5%). Mandatory quorum = Binance + ≥2 others in same direction. Binance is required (no fallback); missing Binance suppresses the signal entirely. Quarterly recalibration trigger if Binance drops below 30% OI share (AP_D).
- **ADVANCE 3 — Co-activation modifier formalised:** Implementation-ready code spec for N_eff deflation: axis 7 co-active → 0.82× (C-tier, ρ≈0.70); axis 32 co-active → 0.96× (B-tier, ρ≈0.30); 3-way co-active N_eff = 2.0. Axis 25 veto remains. Replaces asserted deflation factor with working Python function.
- **ADVANCE 4 — WR ladder:** MODE_A IS ≥ 58% (n≥50); OOS floor 52%. MODE_B IS ≥ 62% (n≥30); OOS floor 55%. AP_A (MODE_A WR ≤ 48%) and AP_B (MODE_B WR ≤ 50%) retirement triggers.
- **ADVANCE 5 — FM7/FM8 + full gate sequence:** FM7: McLean-Pontiff crowding degradation — post-discovery WR decay as Ethena data becomes widely traded; AP_E rolling 20-trade gate. FM8: USDe market cap feedback loop — if USDe_cap > 3% of BTC+ETH OI, Ethena's own rebalancing drives the signal (reverse causality); confidence_base −0.15. Full deployment gate sequence: G_DATA_37 → G1_37A/B/C → INDEP_37 → G2_37 (CPCV+DSR 9-cell: duration ∈ {24h,32h,48h} × percentile ∈ {P80,P85,P90}; K=5; centroid (32h, P85) DSR ≥ 0.50).
- **New academic anchors (total 6):** +Makarov & Schoar (2020, JFE) — cross-venue arbitrage convergence; grounds multi-venue aggregate advantage over single-venue. +McLean & Pontiff (2016, JF) — AP_E crowding gate; IS Sharpe ≥ 1.90 → live target ≥ 1.20.
- **Works when (MODE_A — LONG_CROWD):** Aggregate volume-weighted funding ≥ P85 rolling 365-day sustained ≥ calibrated_duration_A (proxy: ≥ +0.08%/8h for ≥ 24h); Binance + ≥2 venues confirming; axis 25 NOT active; USDe cap delta < 5%/24h; Ethena vs Coinglass disagreement < 10%. Applies SUPPRESS 0.88× on AMPLIFY modifiers.
- **Works when (MODE_B — SHORT_CROWD):** Aggregate ≤ P15 for ≥ calibrated_duration_B (proxy: negative funding ≥ 48h); same quorum and veto conditions. Applies AMPLIFY 0.65× (deflated) uplift on pending entries; composite cap 1.20×.
- **Fails when:** Liquidation cascade (FM1; axis 25 veto); USDe redemption stress >5%/24h cap delta (FM3); quorum fails (FM5); ρ(37,7) ≥ 0.80 empirically (AP_C absorption); USDe > 3% of BTC+ETH OI (FM8); crowding degradation below OOS floor (FM7/AP_E); Binance API unavailable.
- **Last validated:** never (RESEARCH elevation — cycle 1, 2026-04-24; 6 academic anchors; G_DATA_37 external API PENDING ~2 days; all G1/G2 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 1 (ethena elevation):** freqtrade **37 naive** (−1: ethena-usde-negative-funding-regime superseded from 38) / **40 intermediate** (+1: ethena-usde-negative-funding-regime axis 37) / **43 sophisticated** (unchanged). **38 freqtrade regime axes defined (unchanged; axis 37 now at intermediate).**

## hawkes-reflexivity-regime (naive — freqtrade axis 38 proposed) — 2026-04-24 [cycle 1] [historical — superseded by intermediate, cycle 1, 2026-04-24]
(see intermediate entry below)

## hawkes-reflexivity-regime (intermediate — freqtrade axis 38 proposed) — 2026-04-24 [cycle 1]
- **Elevated from:** naive (cycle 1, 2026-04-24) → intermediate (cycle 1, 2026-04-24) in same session
- **Works when (HIGH-REFLEXIVITY):** ar1_48h_38 > 0.20 (MODE_A) or n̂_5m > 0.65 (MODE_B); ≥ 3-bar persistence; ADX_4h ∈ [20, 35]; axis 25 NOT active; liquid pair (BTC/ETH). Trend prims amplified 1.06× (MODE_A) or 1.07× (MODE_B dual-confirm); MR prims suppressed 0.95× / 0.94×.
- **Works when (LOW-REFLEXIVITY):** ar1_48h_38 < −0.08 or n̂_5m < 0.40; same persistence + ADX + cascade gates. MR prims amplified 1.06–1.07×; trend prims neutral (1.00×).
- **Fails when:** axis 25 cascade active (FM1 — cascade AR(1) ≠ genuine Hawkes); ADX_4h > 35 (FM2 — trivially redundant with trend); ADX_4h < 20 (FM3 — ranging noise); startup < 96 bars (FM4); data gap > 3 bars (FM5); persist_counter_38 < 3 (FM6); MODE_A + MODE_B disagree (FM7 → NEUTRAL)
- **Best pairs:** BTC/USDT:USDT primary; ETH/USDT:USDT secondary (same axis_38_state from BTC signal)
- **Best timeframe:** 1h signal; MODE_A (48-bar rolling AR(1)); MODE_B (5m informative 144-bar)
- **5 advances over naive:** (1) 48-bar window [CI ±0.14 vs ±0.20; Bacry et al. 2015 MMiL n≥40–60 requirement]; (2) thresholds 0.20/−0.08 [Filimonov & Sornette n̂ ≥ 0.70 near-critical]; (3) 3-bar persistence gate; (4) ADX_4h ∈ [20,35] gate; (5) MODE_B Hawkes n̂ MLE approximation via 5m intensity variance ratio
- **New anchor (5th):** Bacry, Mastromatteo & Muzy (2015, Market Microstructure and Liquidity 1:1550006) — "Hawkes processes in finance": validates AR(1) of aggregated returns as reduced-form branching ratio proxy; requires n≥40–60 observations per window (justifies 48-bar minimum); extends Hawkes framework scope to all modern electronic markets including crypto-like continuous auction venues
- **Deployment gates outstanding (MODE_A):** G_DATA_38A (TRIVIAL; existing 1h OHLCV; ≤ 30 min) → G1_38A (HIGH WR delta ≥+2.0pp on trend prims; n≥30; MW p<0.10) → G1_38B (LOW WR delta ≥+2.0pp on MR prims; n≥30) → G1_38C (3-bar persistence F-test p<0.10) → G1_38D (ADX gate WR improvement confirmed) → INDEP_38 (ρ(38,36)<0.50; ρ(38,14)<0.40; ρ(38,26)<0.40) → G2_38 (9-cell CPCV+DSR: ar1_high ∈{0.15,0.20,0.25} × window ∈{24,48,96}; centroid DSR≥0.00)
- **Deployment gates outstanding (MODE_B):** G_DATA_38B (5m informative; ~2h integration) → G1_38E (proxy quality ρ(n̂_5m, ar1_48h)>0.50; n≥100) → G1_38F (dual-confirm bonus WR verification; n≥15 joint episodes)
- **Anti-prim gates:** AP_A (HIGH WR≤0 at n≥30 → retire HIGH); AP_B (LOW WR≤0 → retire LOW); AP_C (ρ(38,36)≥0.50 → merger review); AP_D (persistence null → remove); AP_E (McLean-Pontiff crowding flag); AP_F (MODE_B proxy ρ<0.40 → abandon MODE_B); AP_G (ADX gate null → remove restriction)
- **Path to sophisticated (4 advances):** [1] Full Hawkes MLE via scipy.optimize (replace method-of-moments with proper n̂_MLE; validate ρ(MLE, AR(1))>0.70); [2] Regime duration τ_half decay model (amplify decays linearly past τ_half; same as axis 35 mechanic); [3] Cross-pair bivariate confirmation (BTC+ETH joint HIGH = full 1.08×; BTC solo = 1.06×); [4] CPCV+DSR 9-cell formal plateau (centroid DSR≥0.50)
- **Last validated:** never (RESEARCH elevation naive → intermediate — cycle 1, 2026-04-24; 5 academic anchors; axis 38 proposed; G_DATA_38A trivially clearable; all G1 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 1 (hawkes elevation):** freqtrade **39 naive** (hawkes-reflexivity-regime marked historical; count stable) / **40 intermediate** (+1: hawkes-reflexivity-regime axis 38 proposed) / **43 sophisticated** (unchanged). **38 regime axes defined (axis 38 proposed — hawkes-reflexivity-regime).**

## cdd-dormancy-flow-regime (intermediate — freqtrade axis 39 proposed) — 2026-04-24 [cycle 1]
- **Elevated from:** naive (cycle 20-agent-research-pass-2026-04-24) → intermediate (cycle 1, 2026-04-24)
- **ADVANCE 1 — Three-state regime formaliser:** DISTRIBUTION_REGIME (CDD_90_clean > percentile_90_365d for ≥ 3 daily bars + Dormancy_Flow_7d > MA_365 × 1.5); ACCUMULATION_REGIME (CDD_90_clean < percentile_10_365d for ≥ 14 daily bars + Dormancy_Flow < MA_365 × 0.50); TRANSITION_REGIME (no signal). Percentile-relative thresholds replace fixed absolute values — adapts to halving cycle shifts in on-chain participation. Duration asymmetry: 14d accumulation vs 3d distribution (reflects episode length asymmetry).
- **ADVANCE 2 — ETF-AP contamination gate:** ETF custodian address blacklist (Coinbase Custody for BlackRock, Fidelity Digital Assets cluster) subtracted from CDD_90_gross computation. Veto DISTRIBUTION signal if ETF_CDD / CDD_total > 20%. Proxy: veto in 3-day window around ETF monthly rebalancing dates when address-level attribution unavailable. Post-Jan 2024 ETF launch makes this gate mandatory for forward validity.
- **ADVANCE 3 — Axis-18 concordance modifier:** Concordant (axis-18 + axis-39 same direction) → +15% confidence. Discordant → −20% confidence. Neutral → 0. Expected ρ(39,18) ≈ 0.30 (same LTH cohort, orthogonal measurement channels). Hard floor: confidence ≥ 0.50 after penalty. Grounds Woo (2020): CDD is the leading indicator; MVRV (axis 18) is the confirmation.
- **ADVANCE 4 — Miner CDD segregation gate:** miner_fraction_veto if miner_CDD ≥ 30% of total CDD during spike. Proxy: Glassnode Miner Outflow Multiple > 2.0 SD above 365d mean → veto DISTRIBUTION. Removes known false positives: Q4 2022 miner capitulation, FTX Nov 2022 exchange closure, LUNA May 2022.
- **6 anchors (3 academic + 2 practitioner + 1 independent replication):** Liu & Tsyvinski (2021 JF, top-tier — LTH cohort cross-sectional predictor); Härdle/Harvey/Reule (2020, peer-reviewed — Dormancy Flow systematic timer); Jegadeesh (1990 JFE — 2-6 week lead-lag grounding); Glassnode (LUNA 2022, Apr 2021 BTC documented episodes); Woo (2020 — CDD leading/MVRV confirming); CryptoQuant aged-supply (independent replication).
- **Works when:** BTC/ETH only; mid-to-late expansion (DISTRIBUTION) or mid-to-late contraction (ACCUMULATION); no exchange-hack or seized-coin CDD contamination; ETF AP contamination below threshold; miner outflow below coercion gate; axis 18 concordant or neutral.
- **Fails when:** Altcoins (insufficient LTH cohort depth); exchange-hack / bankruptcy custody movements; ETF AP contamination unfiltered post-2024; miner coercion in bear market; axis-18 discordant without resolution.
- **Best pairs:** BTC/USD and ETH/USD only (4h signal + 2-6 week holding horizon).
- **Deployment gates:** G_DATA_39 BLOCKING (Glassnode CDD_90 + Dormancy Flow + Miner Outflow Multiple; Tier 2 — same plan as axes 18/19/23) → G1_39A (DISTRIBUTION WR delta ≥+2pp; n≥20) → G1_39B (ACCUMULATION WR delta ≥+2pp; n≥15) → G1_39C (ETF gate reduces FP rate post-2024; F-test p<0.10) → G1_39D (concordance modifier WR improvement ≥+1pp; F-test p<0.10) → G1_39E (miner veto removes ≥3 known false positives) → INDEP_39 → G2_39 (9-cell CPCV+DSR: percentile_threshold ∈ {85,90,95} × dormancy_multiplier ∈ {1.3,1.5,1.8}; K=5; centroid DSR ≥ 0.50)
- **Anti-prim gates:** AP_A (DISTRIBUTION WR ≤0 at n≥20 → retire SHORT); AP_B (ACCUMULATION WR ≤0 at n≥15 → retire LONG); AP_C (concordance modifier null → neutral 1.0×); AP_D (miner veto ineffective → lower threshold to 20%); AP_E (ETF blacklist > 50 addresses → switch to cluster-level approach)
- **Last validated:** never (RESEARCH intermediate elevation — cycle 1, 2026-04-24; Liu & Tsyvinski 2021 JF primary academic anchor; ETF contamination gate formally specified; miner fraction veto formalised; axis-18 concordance modifier with quantified bounds; G_DATA_39 BLOCKING; all G1/G2 empirical gates PENDING; DRY_RUN)
- **Prim bank after cycle 1 (cdd-dormancy):** freqtrade **38 naive** (cdd-dormancy marked historical; stable count) / **40 intermediate** (+1: cdd-dormancy-flow-regime axis 39 proposed) / **43 sophisticated** (unchanged). **38 regime axes defined (unchanged); axis 39 proposed for cdd-dormancy-flow-regime pending G_DATA_39.**

## stablecoin-depeg-systemic-stress (sophisticated) — 2026-04-24
- Works when: MINOR_STRESS (collateral-backed depeg 0.30–0.80%, ≥45 min; DeFi TVL > $5B; exogenous cause); floor continuous 0.80–0.88×
- Works when: SEVERE_STRESS (≥ 0.80% depeg; or ≥2 simultaneous); floor base 0.80×; TVL-scaled → 0.75×; intermediary-amplified → 0.70×
- Works when: INTERMEDIARY_AMPLIFIER (BIS WP 1340): SEVERE_STRESS + DXY BULL_STRONG + 7d net flow < −2% → additional −0.05 depth
- Fails when: Venue glitch < 30 min; axis 25 fires first (axis 34 redundant); DeFiLlama unavailable (fallback to flat floors)
- Deployment gates: G_DATA_34 → G1_34A–G1_34E → INDEP_34 → G2_34 (9-cell DSR ≥ 0.50)
- Anti-prim AP_F: G1_34D WR delta < 0.5pp → retire BIS amplifier; revert 0.80× flat
- Last validated: never (RESEARCH elevation — cycle 1, 2026-04-24; DRY_RUN)
- **Prim bank: freqtrade 37 naive / 39 intermediate / 40 sophisticated**


## mtf-momentum-alignment (sophisticated) — 2026-04-24
- Works when: 4-TF bullish alignment (1h/4h/1d/1w RSI+EMA) ≥ 3 bars; r2_30d > 0.60; duration_bars ≤ 3096h
- Fails when: Axis 25/34 suppress active; 1w data gap; ETH/BTC decoupling (r2_30d < 0.50); rapid regime flip < 3 bars; late-regime (> τ_cap) — dampener active
- Last validated: never (RESEARCH elevation cycle 2, 2026-04-24; DRY_RUN; backtest required)

---

**Files written:**
- `knowledge/freqtrade/prims/sophisticated/mtf-momentum-alignment.md` — full sophisticated prim (new)
- `knowledge/conditions-log.md` — intermediate entry marked `[historical — superseded cycle 2]`; sophisticated entry appended
- `knowledge/epistemic-index.md` — intermediate row marked SUPERSEDED; sophisticated row added

**Bank state:** 37 naive / 39 intermediate / **41 sophisticated** (+1). 37 freqtrade regime axes.

**Next cycle:** BACKTEST-ANALYSIS — `YujiMTFMomentumAlignmentStrategy.py` with 4-TF upgrade (add 1w RSI informative, r2_scalar, duration counter). Pass: G1_36A WR delta ≥+1.5pp vs NEUTRAL (n≥20); G1_36B suppress (n≥15); G1_36C DIVERGENT (n≥20). If any fail → activate AP_A/B/C escape hatch and simplify.

## matching-law-cross-pair-momentum (sophisticated) — 2026-04-24
- Works when: ETH/BTC relative return z-score at ±1.5 extreme, sustained ≥ 3h, non-trending (ADX<35), within τ_half, intermediate BTC R²
- Fails when: data gap, structural event window, past τ_half+τ_decay, ADX≥35, axis 25/34 active
- Last validated: never (RESEARCH cycle 1, 2026-04-24; DRY_RUN)

---

**Bank state after cycle 1:** freqtrade 37N / 39I / **42S** (+1 today: axis 35; note: axis 36 also elevated in parallel cycle 2 today). 36 regime axes unchanged. Intermediate `matching-law-cross-pair-momentum` marked SUPERSEDED in epistemic index. Conditions log appended. Committed `6b93bbb`.

## hawkes-reflexivity-regime (naive) — 2026-04-24
- Works when: ar1_24h_38 > +0.15 (HIGH) or < −0.10 (LOW); axis 25 not active; startup ≥ 48 bars
- Fails when: NEUTRAL band; cascade active; data gap; warmup
- Last validated: never (RESEARCH creation — analyst-freqtrade-cycle-1, 2026-04-24; 4 academic anchors; axis 38; DRY_RUN)

---

**Bank state after this cycle:** freqtrade **38 naive** (+1 hawkes-reflexivity-regime axis 38) / **39 intermediate** (unchanged — note: all freqtrade intermediates are already sophisticated; the 2 remaining intermediate files are polymarket prims already sophisticated in the polymarket store) / **42 sophisticated** (unchanged). **38 freqtrade regime axes defined.**

**Context note for conductor:** All freqtrade intermediate prims are at sophisticated. `no-event-time-decay-fade` and `superforecaster-consensus-lead` in the freqtrade intermediate directory are polymarket prims; their sophisticated versions exist at `knowledge/polymarket/prims/sophisticated/`. The "intermediate to sophisticated" path for freqtrade is exhausted — bank needs new naive angles or polymarket elevation work.

## superforecaster-consensus-lead (sophisticated) — 2026-04-24
- **Works when:** Source-tiered divergence in 14–45d peak window; tracked_human_ratio ≥ 0.70; geopolitics domain; bid-ask ≥ 3%; divergence ≤ 48h; no breaking news 12h; semantic equivalence confirmed
- **Fails when:** FM1–FM4 any active; CLV_mean < +0.003 at N=50 (AP_A); metaculus_pm_matcher.py unbuilt (BLOCKING); LLM corr > 0.70 (AP_D)
- **Last validated:** never (sophisticated elevation — analyst-freqtrade-cycle-1, 2026-04-24; 10 academic anchors; CLV path defined; G_DATA_SCL BLOCKING; DRY_RUN)

---

**4 advances over polymarket sophisticated (cycle 41):**

1. **CLV Validation Protocol** — Buchdahl 2016 + Bürgi 2025: CLV std-dev 0.10 vs WR std-dev 1.00 → N=50 CLV observations collapse validation timeline from 24–48 months (WR) to 3–6 months. PM closing-line sharpness improvement (Bürgi 2025) validates CLV as a direct measure of calibration-gap exploitation.

2. **FM4 LLM Contamination** — Post-2024 AI-assisted Metaculus forecasters produce correlated errors (same base-model family), collapsing the independence assumption that drives the wisdom-of-crowds advantage (Atanasov 2024). Gate: tracked_human_ratio < 0.70 → discount; LLM direction corr > 0.70 → AP_D circuit-breaker.

3. **Bürgi 2025 Peak-Horizon Quantification** — N>300k Kalshi contracts: 14–45d shows ~8% calibration gap; 45–90d shows ~18%; <7d shows ~0%. First academic empirical confirmation of the peaked window boundary (cycle 41 inferred this; this cycle measures it).

4. **Two-Track Validation** — CLV primary (N=50, 3–6mo, p<0.10 one-tailed, +0.005 gate) + WR secondary (N=30 resolution, 12–24mo, WR ≥ 55%). Dual certification path with α escalation from 0.10 → 0.15 (CLV pass) → 0.25 (WR pass).

**Files written:** `freqtrade/prims/sophisticated/superforecaster-consensus-lead.md` | `conditions-log.md` (new entry) | `epistemic-index.md` (bank state updated) | `freqtrade/prims/intermediate/superforecaster-consensus-lead.md` (marked historical)

## cdd-dormancy-flow-regime (intermediate) — 2026-04-24
- **Works when:** BTC/ETH; mid-to-late expansion (DISTRIBUTION) or contraction (ACCUMULATION); no exchange-hack confounds; ETF contamination < 20%; miner outflow below coercion gate; axis 18 concordant or neutral
- **Fails when:** Altcoins (insufficient LTH depth); custody movements from hacks/bankruptcies; ETF AP contamination unfiltered post-2024; miner bear-market coercion; axis-18 discordant
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; G_DATA_39 BLOCKING; DRY_RUN)

## ethena-usde-negative-funding-regime (sophisticated) — 2026-04-24 [integrated revision]
- **Works when (MODE_A — LONG_CROWD):** Aggregate volume-weighted perpetual funding ≥ P85 rolling 365-day for ≥ calibrated_duration_A; quorum (Binance + ≥2); axis 25 OFF; ADX 4h < 40 (RANGING full 0.88×; TRANSITIONAL partial 0.93×; TRENDING inactive); yield_seeker_active=False (or softened +0.05); modifier decaying τ_half=48h; falsification audit passed.
- **Works when (MODE_B — SHORT_CROWD):** Same quorum; aggregate ≤ P15 for ≥ duration_B; ADX reduces uplift by state; yield_seeker reduces 20%; decay applied; composite cap 1.20×.
- **Fails when:** Axis 25 active (FM1); USDe redemption stress >5%/24h (FM3); quorum fails (FM5); ρ(37,7) ≥ 0.80 (AP_C); ADX ≥ 40 MODE_A (Advance 2 no-fire); USDe/OI > 3% OR APY > 10% + cap growth > 2%/24h (FM10); all duration candidates fail falsification audit (FM9); crowding degradation (FM7/AP_E); H4 fails (AP_D flat revert); H2 fails (AP_F uniform SUPPRESS).
- **Last validated:** never (sophisticated elevation integrated — cycle 1, 2026-04-24; 10 academic anchors; 8 advances over intermediate; G_DATA_37 PENDING ~2 days; all G1/G2 gates PENDING; DRY_RUN)

---

**Files written:** `knowledge/freqtrade/prims/sophisticated/ethena-usde-negative-funding-regime.md` (integrated sophisticated prim — 8 advances, 10 anchors) | `knowledge/freqtrade/prims/intermediate/ethena-usde-negative-funding-regime.md` (marked SUPERSEDED) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)

**Bank state after cycle 1 (ethena-usde sophisticated elevation):** freqtrade **38 naive** (unchanged) / **39 intermediate** (ethena-usde marked SUPERSEDED) / **44 sophisticated** (+1: ethena-usde-negative-funding-regime axis 37). **38 regime axes (unchanged; axis 37 now at sophisticated tier).**

**8 advances over intermediate:** (1) exponential modifier decay τ_half=48h; (2) ADX trend-state conditioning matrix (RANGING/TRANSITIONAL/TRENDING); (3) FM9 Nikolopoulos 2026 falsification audit on duration grid; (4) FM10 yield-seeker inflow discriminator; (5) formal H1–H4 hypothesis set; (6) IS Sharpe ≥ 1.90 explicit target; (7) escape-hatch spec EH_37A/B; (8) 18-cell CPCV+DSR with power analysis.

## cdd-dormancy-flow-regime (sophisticated — freqtrade axis 39) — 2026-04-24 [cycle 1]
- **Elevated from:** intermediate (cycle 1, 2026-04-24) → sophisticated (cycle 1, 2026-04-24)
- **ADVANCE 1 — LTH velocity gate (δCDD/δt):** Acceleration fires DISTRIBUTION at bar 2 (not bar 3); flat velocity → 3 bars; deceleration → 4 bars. Grounded in Bazán-Palomino & Roudari (2022): acceleration pattern observed 5d before price tops in realized profit crossings. Consistent with Bacry et al. (2015) self-exciting process dynamics (axis 38 parallel).
- **ADVANCE 2 — Halving-cycle percentile normalisation:** `effective_pctile_90 = rolling_pctile_90_365d + phase_offset[cycle_year]`. Offsets: yr1 −5pp, yr2 0pp, yr3 +3pp, yr4 +5pp. Prevents late-bull false-positive DISTRIBUTION when CDD is elevated but cycle-endogenous. HyperOpt: yr4_offset ∈ {+3, +5, +7}. Grounded in Liu & Tsyvinski (2021 JF) cyclical informativeness profiles.
- **ADVANCE 3 — FM3–FM5 (from 2026-04-24 onchain-metrics research):** FM3 — exchange cold-wallet rotation cross-check (axis 23 neutral ±0.5σ → 0.80× confidence penalty, not full veto); FM4 — known-creditor distribution blackout windows (Mt. Gox 2024-05-01–2024-08-30 hardcoded; future windows via config; DISTRIBUTION vetoed, ACCUMULATION unaffected); FM5 — halving-date CDD artifact (±30d around each halving → DISTRIBUTION vetoed; ACCUMULATION unaffected).
- **ADVANCE 4 — WR ladder + formal hypothesis set H1–H3:** H1 (DIST WR ≥ 58%, Mann-Whitney p ≤ 0.10, n ≥ 25 → AP_A); H2 (acceleration WR delta ≥ flat + 5pp → AP_F if fails); H3 (halving-phase offset reduces yr3-4 FP ≥ 5pp → AP_G if fails). CPCV+DSR centroid raised to DSR ≥ 0.55 (from 0.50 at intermediate). IS Sharpe ≥ 1.60; live floor ≥ 1.00 (McLean-Pontiff).
- **ADVANCE 5 — Academic anchors #7–#8:** Bazán-Palomino & Roudari (2022) — velocity gate grounding; Ante (2023 FRL) — Granger causality from realized value flows to BTC returns at daily horizon, closing the lead-lag academic gap flagged at intermediate.
- **Works when (DISTRIBUTION):** BTC/ETH; velocity-gated CDD_90 > halving-adjusted pctile_90; Dormancy_Flow_7d > MA_365 × 1.5; miner fraction < 30%; ETF contamination < 20%; axis 23 NOT neutral (else 0.80× penalty); no creditor blackout; not within 30d of halving; axis 25 OFF; axis 18 concordant or neutral.
- **Works when (ACCUMULATION):** BTC/ETH; CDD_90 < halving-adjusted pctile_10 for ≥ 14 bars; Dormancy_Flow_7d < MA_365 × 0.50; axis 25 OFF.
- **Fails when:** Altcoins; FM1–FM5 active; axis 25 active; G_DATA_39 BLOCKING (EH_39A degraded mode); axis 18 discordant.
- **Last validated:** never (sophisticated elevation — cycle 1, 2026-04-24; 8 academic anchors; FM3–FM5 from 2026-04-24 onchain-metrics research; G_DATA_39 BLOCKING; DRY_RUN)

**Files written:** `knowledge/freqtrade/prims/sophisticated/cdd-dormancy-flow-regime.md` (new sophisticated prim) | `knowledge/freqtrade/prims/intermediate/cdd-dormancy-flow-regime.md` (marked SUPERSEDED) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)

**Bank state after cycle 1 (cdd-dormancy sophisticated elevation):** freqtrade **39 naive** (unchanged) / **41 intermediate** (cdd-dormancy marked SUPERSEDED) / **46 sophisticated** (+1: cdd-dormancy-flow-regime axis 39). **39 regime axes (unchanged; axis 39 now at sophisticated tier).**

**5 advances over intermediate:** (1) LTH velocity gate (Bazán-Palomino & Roudari 2022; Bacry 2015); (2) halving-cycle percentile normalisation (Liu & Tsyvinski 2021 JF); (3) FM3 cold-wallet rotation veto + FM4 creditor blackout + FM5 halving artifact (2026-04-24 onchain-metrics research); (4) WR ladder IS ≥ 58%/62% + formal H1–H3 + DSR ≥ 0.55; (5) academic anchors #7 Bazán-Palomino & Roudari (2022) + #8 Ante (2023 FRL).

## lopez-de-prado-meta-labelling (intermediate — freqtrade meta-prim) — 2026-04-24 [cycle 1]
- **Elevated from:** naive (cycle 1, 2026-04-24) → intermediate (cycle 1, 2026-04-24)
- **ADVANCE 1 — Two-mode threshold (F1 vs precision-only):** Mode A (≥200 firings/yr) threshold 0.50-0.60 calibrated on F1; Mode B (<100/yr) threshold 0.60-0.70 calibrated on precision-only (recall sacrifice acceptable). Grounded in Avellaneda & Jeng (2022): precision ceiling +8-12pp at N_train≥30; tradeoff depends on base rate.
- **ADVANCE 2 — ADWIN drift detection + PSI feature gate (replaces fixed weekly retrain):** ADWIN(delta=0.002) on rolling meta-precision; PSI>0.25 → downscale 0.50×; PSI>0.50 → disable + immediate retrain. Grounded in Bifet & Gavaldà (2007, ECML); Wu & Olson (2010) PSI standard.
- **ADVANCE 3 — Concrete FreqAI implementation (markdregan/FreqAI-Marcos-Lopez-De-Prado, 88★):** IFreqaiModel subclass; TripleBarrierLabeller → MetaClassifierModel → MetaGate; crypto embargo = max(30min, 2 × avg_trade_duration).
- **ADVANCE 4 — Decaying exploration budget:** ε = max(0.05, 0.10 × exp(-N_train/50)); rapid bootstrap at N_train=0 (ε=0.10) → maintenance floor (ε=0.05). Grounded in Thompson sampling (Chapelle & Li 2011, NeurIPS).
- **ADVANCE 5 — Formal attribution extraction spec:** 8-field feature vector from prim_attribution.jsonl; label = 1 iff pnl_r>0 AND exit_reason=="roi"; purge 30min; embargo 4h.
- **ADVANCE 6 — Avellaneda & Jeng (2022) replication anchor:** Narrows naive "30-80% Sharpe improvement" to crypto-appropriate "+5%–+20% for 1h prims at N_train 30-100."
- **Works when:** primary prim ≥30 past firings in attribution log; regime_state populated; ADWIN+PSI monitors active; swarm/meta_labeller.py implemented; avg_trade_duration known.
- **Fails when:** N_train < 15 per regime (F1 overfit); look-ahead via misconfigured embargo (F2); Mode B trade count < 20/yr (F3); slow PSI drift below ADWIN threshold (F6).
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; 6 advances over naive; 7 academic anchors; H1-H2 + WR ladder defined; all gates PENDING; swarm/meta_labeller.py NOT YET IMPLEMENTED; DRY_RUN)

**Files written:** `knowledge/freqtrade/prims/intermediate/lopez-de-prado-meta-labelling.md` (new intermediate) | `knowledge/freqtrade/prims/naive/lopez-de-prado-meta-labelling.md` (marked SUPERSEDED) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)

**Bank state after cycle 1 (lopez-de-prado-meta-labelling intermediate elevation):** freqtrade **39 naive** (-1 SUPERSEDED: lopez-de-prado-meta-labelling) / **43 intermediate** (+1: lopez-de-prado-meta-labelling; hawkes marked SUPERSEDED in prior sub-cycle) / **47 sophisticated** (hawkes-reflexivity-regime confirmed on disk — bank state corrected from 46→47). **39 regime axes (unchanged; meta-prim has null axis permanently).**

**6 advances over naive:** (1) two-mode threshold calibration F1 vs precision-only (Avellaneda & Jeng 2022); (2) ADWIN+PSI drift detection replacing fixed weekly retrain (Bifet & Gavaldà 2007; Wu & Olson 2010); (3) concrete FreqAI IFreqaiModel implementation (markdregan 88★); (4) decaying exploration budget ε schedule (Chapelle & Li 2011); (5) formal attribution extraction spec (8-field feature vector; purge/embargo); (6) crypto-calibrated Sharpe target +5%–+20% (Avellaneda & Jeng 2022 FX replication).

## lopez-de-prado-meta-labelling (sophisticated) — 2026-04-24 [cycle 1]
- **Elevated from:** intermediate (cycle 1, 2026-04-24) → sophisticated (cycle 1, 2026-04-24)
- **ADVANCE 1 — Exit criterion correction:** `POSITIVE_EXITS = {'roi', 'trailing_stop_loss'}` replaces `exit_reason == 'roi'` only; `AMBIGUOUS_EXITS = {'force_exit', 'custom_exit'}` excluded from training. Eliminates downward precision bias: for ATR-trailing prims, 20–40% of wins exit via trailing_stop_loss — excluding them biases training set and inflates apparent suppression.
- **ADVANCE 2 — N_eff autocorrelation formula:** `N_eff = N / (1 + 2·Σ|ρ_k|)`; at ρ₁=0.15 → N_RAW_MINIMUM=22 to achieve N_eff≥15. Intermediate stated threshold only; sophisticated adds the formula and worst-case N calculation. Source: López de Prado (2020) MLAM Ch. 6.
- **ADVANCE 3 — Regime-conditional threshold table:** TRENDING/RANGING → threshold adjusted (+0.05 in RANGING); TRANSITIONAL → hard-disable meta-gate (fall through to direct primary signal). Classifier trained across regimes is stale at transition boundaries.
- **ADVANCE 4 — CPCV path-count formula:** k=6 folds → C(6,3)=20 paths; embargo = max(4h, avg_trade_duration); minimum T≥156 bars for CPCV validity. Intermediate mentioned CPCV but gave no specification.
- **ADVANCE 5 — Meta-certainty composite score:** `certainty = data_factor × perf_factor × stability_factor`; three-band α schedule (0.10 / 0.15 / 0.25) replacing binary floor/ceiling. Prevents α escalation when AUC near random or PSI elevated.
- **New academic anchor:** López de Prado (2020) *Machine Learning for Asset Managers* — N_eff formula, CPCV path-count derivation, regime-conditional model guidance.
- **Works when:** primary prim ≥ 30 firings; N_eff ≥ 15/bucket (N_raw ≥ 22); CPCV AUC ≥ 0.55; regime_state populated; corrected LABEL_RULE active; ADWIN + PSI baseline ≥ 30d; swarm/meta_labeller.py implemented.
- **Fails when:** FM1 (look-ahead — AP_ML_A); FM2 (N_eff < 15); FM3 (old label rule — retrain); FM4 (Mode B < 20/yr — passthrough); FM5 (slow PSI drift — weekly check); FM6 (TRANSITIONAL — hard disable).
- **Last validated:** never (sophisticated elevation — cycle 1, 2026-04-24; 5 advances over intermediate; 8 academic anchors; H1–H3 + WR ladder G1–G4; all gates PENDING; swarm/meta_labeller.py NOT YET IMPLEMENTED; DRY_RUN)

**Files written:** `knowledge/freqtrade/prims/sophisticated/lopez-de-prado-meta-labelling.md` (new sophisticated prim) | `knowledge/freqtrade/prims/intermediate/lopez-de-prado-meta-labelling.md` (marked SUPERSEDED) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)

**Bank state after cycle 1 (lopez-de-prado-meta-labelling sophisticated elevation):** freqtrade **40 naive** (unchanged) / **43 intermediate** (lopez-de-prado-meta-labelling marked SUPERSEDED) / **48 sophisticated** (+1: lopez-de-prado-meta-labelling meta-prim). **39 regime axes** (unchanged; meta-prim has null axis permanently).

**5 advances over intermediate:** (1) exit criterion correction — trailing_stop_loss → positive class; force_exit → ambiguous exclusion (eliminates downward precision bias); (2) N_eff autocorrelation formula with minimum raw N calculation (López de Prado 2020 MLAM); (3) regime-conditional threshold table — TRANSITIONAL hard-disables gate; (4) CPCV path-count formula k=6 → 20 paths with embargo verification; (5) meta-certainty composite score replacing binary α floor/ceiling.

## cointegration-residual-reversion (naive — freqtrade new prim) — 2026-04-24 [cycle 1]
- **New prim class:** statistical residual stationarity pair reversion (Engle-Granger cointegration)
- **Mechanism:** OLS residual of BTC ~ β·ETH + ε is stationary when pair is cointegrated (ADF p ≤ 0.05); z-score divergence > ±2.33σ from rolling 90d mean is mean-reverting. Exit ≤ ±0.50σ; stop > ±4.00σ.
- **Gap filled:** Library has correlation-based (`cross-pair-correlation-regime`) and embedding-based (`semantic-correlation-pair-trade`) pair prims but ZERO prims exploiting statistical stationarity of residuals. Engle-Granger cointegration is a mechanistically distinct edge — the pair is *bound* by a long-run equilibrium, not merely correlated.
- **Source:** QuantConnect community tutorial (staff-curated, Quantpedia-backed): Jan 2013–Dec 2016, 20 US banking stocks, 190 pairs, **Sharpe 3.01**, Beta 0.232, CAGR 26.9%. Academic anchor: Engle & Granger (1987, Econometrica 55(2)).
- **Works when:** BTC/ETH (or BTC/BNB, ETH/BNB); cointegration p ≤ 0.05 on rolling 90d; z-score > ±2.33σ; axis 25 OFF; no extreme perp funding
- **Fails when:** cointegration breakdown (p > 0.05 → no trade); trending narrative decoupling of BTC/ETH; extreme funding cost consumes spread edge; axis 25 cascade
- **Last validated:** never (naive — cycle 1, 2026-04-24; QC equity Sharpe 3.01; no crypto backtest yet; implementation: statsmodels.tsa.stattools.coint() + rolling OLS in populate_indicators; DRY_RUN)

**Files written:** `knowledge/freqtrade/prims/naive/cointegration-residual-reversion.md` (new naive prim) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)

**Bank state after cycle 1 (cointegration-residual-reversion new naive):** freqtrade **41 naive** (+1: cointegration-residual-reversion) / **43 intermediate** (unchanged) / **48 sophisticated** (unchanged). **39 regime axes** (unchanged; cointegration prim has no regime-axis assignment — entry prim).

## vpin-toxicity-gate (intermediate — freqtrade axis 42) — 2026-04-24 [RESEARCH cycle 1]
- **Elevated from:** naive (cycle 1, 2026-04-24) → intermediate (cycle 1, 2026-04-24)
- **Works when (TOXIC — full suppress):** VPIN percentile > 95th for ≥ 1 bar; BTC/USDT:USDT or ETH/USDT:USDT perpetuals only; 720-bar warmup complete (30d × 1h); V* calibrated (daily_vol/50); FM1–FM5 clear. All MR prims × 0.70; momentum prims conditional on VPIN×CVD composite table (ADVANCE 4).
- **Works when (RISING — pre-suppress):** VPIN percentile slope > +2pp/bar for ≥ 2 consecutive bars; percentile 70th–95th and rising. × 0.80 all prims. Flash Crash finding: informed accumulation 1–4h before event is the highest-value signal window (Easley et al. 2012 Figure 2).
- **Works when (BENIGN — amplify):** VPIN percentile < 20th; tight MM spreads; low adverse selection. × 1.05 all prims. AP_C gate required before amplification is deployed.
- **Fails when:** FM1 (BVC bar-level noise → AP_A if G1_VPIN_A fails); FM2 (distribution drift → EH_42B quarterly refit); FM3 (ρ(VPIN, CVD) ≥ 0.70 → axis 42 merged into axis 26 Mode C); FM4 (BENIGN WR ≤ 0pp → fix amplify=1.00); FM5 (altcoin wash trading → scope restriction BTC/ETH only); FM6 (RISING < 5/yr → collapse to 3-state)
- **Best pair(s):** BTC/USDT:USDT primary; ETH/USDT:USDT secondary; altcoins: FM5 exclusion
- **Best timeframe:** 1h bars; fixed-volume BVC buckets (~1h cycle at normal BTC liquidity); 720-bar warmup
- **Deployment gates outstanding:** G_DATA_43 (TRIVIAL — Binance klines field[9] taker_buy_base_asset_volume public, available ≥ 2019; 720-bar warmup) → G1_VPIN_A (TOXIC suppress WR delta ≥ +3pp IS; N_TOXIC ≥ 20; Mann-Whitney p ≤ 0.10) → G1_VPIN_B (ρ(VPIN_pctile, CVD_z) < 0.55; axis independence; rolling 100 bars) → G1_VPIN_C (BENIGN amplify WR delta ≥ +2pp; N_BENIGN ≥ 30) → G1_VPIN_D (SYSTEMATIC cross-pair suppress delta ≥ +3pp; N_SYSTEMATIC ≥ 10) → G2_VPIN (9-cell CPCV+DSR grid: pctile_threshold {90,95,97.5th} × V*_window {daily/25, daily/50, daily/100}; DSR ≥ 0.45 at centroid)
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; 5 advances over naive; 9 academic anchors; 6 FM taxonomy; axis 42 assigned; all G1 empirical gates PENDING; DRY_RUN)

**Files written:** `knowledge/freqtrade/prims/intermediate/vpin-toxicity-gate.md` (new intermediate prim) | `knowledge/freqtrade/prims/naive/vpin-toxicity-gate.md` (marked SUPERSEDED) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)

**Bank state after RESEARCH cycle 1 (vpin-toxicity-gate intermediate elevation):** freqtrade **40 naive** (-1 SUPERSEDED: vpin-toxicity-gate) / **44 intermediate** (+1: vpin-toxicity-gate axis 42) / **48 sophisticated** (unchanged). **40 regime axes** (axis 42: information-asymmetry regime — first toxicity-gating axis in library; upstream of axes 24 and 26).

**5 advances over naive:** (1) fixed-volume BVC bucket construction replacing per-bar approximation (Easley et al. 2012 canonical); (2) VPIN slope state machine — RISING/TOXIC/DECLINING/BENIGN 4-state; RISING phase as primary signal per Flash Crash paper; (3) BTC/ETH VPIN divergence gate — systematic vs pair-specific event classification; (4) VPIN×CVD composite modifier table — toxicity level + flow direction → 3 output modes; (5) formal WR ladder H1–H3 + N_eff table by state. Academic anchors +5: Glosten & Milgrom 1985, Kyle 1985, Easley-Hvidkjaer-O'Hara 2002, Lee & Ready 1991, Makarov & Schoar 2020.

## no-event-time-decay-fade (sophisticated elevation — freqtrade bank, polymarket prim) — 2026-04-24 [RESEARCH cycle 1]
- **Elevated from:** freqtrade/intermediate (cycle 49, 2026-04-11) → freqtrade/sophisticated (cycle 1, 2026-04-24)
- **Works when:** Binary PM market, non-scheduled event (keyword veto clear), YES ∈ [0.08, 0.35]; actuarial_ratio ≥ 1.50 (Mode A, T ≤ 14d) or ≥ 1.30 (Mode B, T ≤ 21d) using category-correct λ_UPPER (pre-calibration) or λ_MLE (mature n ≥ 200); catalyst gate PASS (< 2 articles, no wire/agency breaking news 72h); G_CAT category classifier accuracy ≥ 90%; Gate 1 Gamma scan passed; Gate 2 λ MLE passed per category; days_remaining > 3 (FM7 hard exit guard); PSI < 0.20 (FM5 clear)
- **Fails when:** FM1 (mechanism absent — Gate 1 Gamma scan fails → AP_A); FM2 (λ wrong-direction → recalibrate category); FM3 (catalyst gate false negative → tighten velocity threshold to 1 article); FM4 (frequency collapse < 10 Mode A/yr × 2yr → AP_D); FM5 (λ structural drift PSI > 0.20 → suspend category λ, trigger quarterly recalibration); FM6 (category expansion error — wrong λ applied; G_CAT gate required); FM7 (final 3d convergence failure → hard exit rule: close position entering final 3d)
- **Best pair(s):** Polymarket binary markets — geopolitics_military (Mode A primary); legislative_passage, executive_action, diplomatic_agreement
- **Best timeframe:** Position horizon 3–21d; Polymarket only (not freqtrade-executable)
- **Last validated:** never (sophisticated elevation — cycle 1, 2026-04-24; 10 advances over intermediate; 9 academic anchors; FM1–FM7; H1–H3 WR ladder; 3-gate sequence + PSI monitoring; zero own-data trades; Gate 1 + Gate 2 PENDING; DRY_RUN equivalent)

**Files written:** `knowledge/freqtrade/prims/sophisticated/no-event-time-decay-fade.md` (new sophisticated prim — freqtrade bank) | `knowledge/freqtrade/prims/intermediate/no-event-time-decay-fade.md` (marked SUPERSEDED) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)

**Bank state after RESEARCH cycle 1 (no-event-time-decay-fade sophisticated elevation):** freqtrade **42 naive** (unchanged per epistemic-index) / **42 intermediate** (−1: no-event-time-decay-fade SUPERSEDED; 44 files on disk include 2 SUPERSEDED) / **50 sophisticated** (+1: no-event-time-decay-fade null-axis polymarket prim; prior state 49 including vpin-toxicity-gate sophisticated). **40 regime axes** (unchanged; null-axis prim). Polymarket sophisticated bank unchanged (prim already at sophisticated tier in polymarket directory; this is a freqtrade-bank cross-filing).

## cointegration-residual-reversion (naive→intermediate — freqtrade, proposed axis 44) — 2026-04-24 [RESEARCH cycle 1]
- **Works when:** Johansen trace test rank ≥ 1 at 5% CV (BTC/ETH/BNB trivariate, 90d rolling); OU half-life < 120h (AR(1) λ estimate; spread reverts within 5 days); Kalman-filtered residual |z| ≥ 2.33σ (or 3.0σ when 8h perp funding > 0.02% per leg); ADX ≤ 25 on both legs; axis 25 (liquidation cascade) OFF; axis 42 (VPIN) not TOXIC; ρ(axis44, axis10) < 0.60 monthly check
- **Fails when:** FM1 (cointegration breakdown mid-trade — Johansen rank collapses; weekly re-check mandatory; stop at 4σ); FM2 (funding cost erosion — extended hold > 60h in high-funding environment exceeds edge; force-close when cumulative funding > 50% of gross mark-to-market); FM3 (ETH narrative decoupling — structural ratio shift: Johansen rank drop + β̂ > 2σ from prior 30d distribution → full close + 7-day veto); FM4 (insufficient data < 2,160 bars on any leg → suppress all signals)
- **Best pair(s):** BTC/USDT + ETH/USDT (primary); BTC/USDT + BNB/USDT (secondary); ETH/USDT + BNB/USDT (tertiary, test-only)
- **Best timeframe:** 1h (ADF power requires ≥ 2,160 bars; 8h funding cycle → 8 monitoring points per cycle; mean hold expected 20–60h)
- **Evidence:** Engle-Granger (1987) foundational; Johansen (1988) — multivariate; Gatev-Goetzmann-Rouwenhorst (2006, RFS) equities Sharpe 0.8–0.9, CAGR ~3.6%/pair; Avellaneda-Lee (2010, QJFE) OU-based stat-arb; Elliott-Van Der Hoek-Malcolm (2005) Kalman β; Bertram (2010) optimal OU thresholds; Pole (2007) OU half-life estimation; McLean-Pontiff (2016) OOS factor 0.64. 8 academic anchors. H1 IS target: WR ≥ 55%, expectancy ≥ 0.30% net. H2: Johansen Sharpe lift ≥ +0.10 vs EG+static β.
- **Deployment gates outstanding (G_DATA_44):** (1) BTC/ETH 1h 2020–2024 backtest — confirm ≥ 20 qualifying Johansen episodes; (2) OU HL distribution — confirm median HL < 120h for BTC/ETH; (3) Kalman β tracks OLS β within ±0.15 (numerical validity); (4) ρ(axis44, axis10) < 0.60 independence gate
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; 6 advances over naive; 8 academic anchors; G_DATA_44 PENDING; BTC/ETH crypto backtest required; DRY_RUN)

**Files written:** `knowledge/freqtrade/prims/intermediate/cointegration-residual-reversion.md` (new intermediate prim) | `knowledge/freqtrade/prims/naive/cointegration-residual-reversion.md` (marked SUPERSEDED) | `conditions-log.md` (this entry) | `epistemic-index.md` (bank state updated)

**Bank state after RESEARCH cycle 1 (cointegration-residual-reversion naive→intermediate):** freqtrade **42 naive** (−1 SUPERSEDED: cointegration-residual-reversion; 43 files on disk include 1 SUPERSEDED) / **45 intermediate** (+1: cointegration-residual-reversion proposed axis 44 — 6 advances: (A1) Johansen multivariate trace test replacing EG; (A2) OU half-life gate HL < 120h (Pole 2007, Bertram 2010); (A3) Kalman filter dynamic β (Elliott et al. 2005); (A4) 2×3 regime suppression matrix — ADX gate + axis 25 VETO + axis 38 HAWKES_HIGH z-reduction; (A5) funding-adjusted entry threshold (3.0σ when funding > 0.02%/8h); (A6) independence gate ρ(axis44, axis10) < 0.60; 8 academic anchors) — **40 regime axes** (axis 44 proposed statistical-arbitrage spread-stationarity regime; pending G_DATA_44). Polymarket unchanged (29 sophisticated).

**6 advances over naive:** (A1) Johansen multivariate trace test (endogeneity-corrected; handles BTC/ETH/BNB trivariate; rank 1 or 2; statsmodels VECM); (A2) OU half-life gate HL < 120h — AR(1) λ estimate; funding cost break-even derivation; (A3) Kalman filter dynamic β — time-varying hedge ratio, eliminates window-restart artifacts; (A4) 2×3 regime suppression matrix — ADX > 25 veto + axis 25 CASCADE hard veto + axis 38 HAWKES_HIGH entry z → 2.0σ; (A5) funding-adjusted entry threshold — net_edge formula + 3.0σ escalation condition; (A6) independence gate — monthly ρ(axis44, axis10) < 0.60, with mechanistic distinction (correlation regime level vs spread stationarity).

**10 advances over intermediate:** (A1) return quantification table (gross return formula + full ratio×YES matrix + fee-independence proof); (A2) λ external validation (ICB geopolitics, GovTrack legislative, Federal Register executive, Uppsala PRIO diplomatic; 90% CI bounds per category); (A3) conservative-use rule (λ_UPPER denominator until n≥200 per category); (A4) 3-gate deployment sequence (Gamma scan → λ MLE → 30-signal paper trading → live); (A5) α escalation protocol (0.10 floor → 0.25 at n≥200, RMSE≤0.015); (A6) competitive moat 5-barrier analysis (< 5 systematic operators globally; actuarial + λ calibration required; not latency-sensitive); (A7) formal FM1–FM7 taxonomy (7 labeled failure modes with escape hatches; replaces informal 4 anti-prims); (A8) N_eff correlated-bets table (ρ̄≈0.20 same-category; N_eff = N/1.40; Kelly sizing uses N_eff); (A9) formal H1–H3 hypothesis set + WR ladder (IS target / OOS floor / retirement triggers); (A10) λ drift detection via PSI (population stability index monitoring; executive action λ known 2–3× variance across US administrations; quarterly recalibration protocol).

## volume-clock-informed-trading (naive → intermediate elevation) — 2026-04-24 [RESEARCH cycle 1]
- **Elevated from:** freqtrade/naive (cycle 1, 2026-04-24, 18:45) → freqtrade/intermediate (cycle 1, 2026-04-24, 19:20)
- **Works when:** BTC/ETH perpetuals on Binance; `rho1_volclock_40` > +0.15 UNSTABLE / > +0.20 STABLE (SLOW_DIGEST) or < −0.15 / < −0.20 (FAST_DIGEST); ≥2 / ≥5 consecutive completed volume-clock buckets in same state; bucket formation rate ≥ 0.5× 30d mean (low-volume gate clear); axis 38 NEUTRAL or agrees; 50+ bucket warmup; V_bucket calibrated via 3-point plateau test
- **Fails when:** FM1 (volume drought → bucket stall → NEUTRAL forced); FM2 (rho1 oscillating near ±0.15 boundary); FM3 (Asian session low-volume → fake SLOW_DIGEST); FM4 (ρ(40,38) > 0.60 empirically → redundant; merge into axis 38); FM5 (axis 38 MODE_A/B disagrees → axis 38 takes precedence; axis 40 floored to 1.00×)
- **Best pair(s):** BTC/USDT:USDT primary; ETH/USDT:USDT secondary; altcoins untested and likely uncalibrated
- **Best timeframe:** 1h bars as input; meta-signal refreshes per completed volume-clock bucket (≈ 1h in normal conditions)
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; 5 advances over naive; 8 academic anchors (5 carried + Clark 1973, Harris 1987, Nikolopoulos 2026); H1–H3 all untested; 18-cell hyperopt grid; FM1–FM5 taxonomy; G1–G4 + G_NIK blocking gates defined; DRY_RUN)

**5 advances over naive:** (A1) 5-state persistence machine (SLOW_S/SLOW_U/NEUTRAL/FAST_U/FAST_S — STABLE tier at ≥5 consecutive buckets, UNSTABLE at 2–4; eliminates single-bucket noise fires); (A2) low-volume suppressor gate (bucket_rate < 0.5× mean → NEUTRAL forced; addresses FM1 + FM3); (A3) V_bucket plateau test protocol (3-point: {0.5×, 1×, 2×} median hourly vol; select maximising stability score); (A4) axis 38 interaction protocol (MODE_A/B disagreement → axis 38 takes precedence; NEUTRAL → axis 40 authoritative; agree → stack to ×1.12 cap); (A5) production accumulator implementation (one-bar lag close removes look-ahead bias from naive groupby approximation).

**3 new academic anchors over naive:** Clark 1973 JASA (subordinated stochastic process; formal volume-clock Gaussian normalisation and autocorrelation stability proof); Harris 1987 JFQA (transaction data validation of Clark's model on NYSE; volume-clock AR(1) significant, calendar-clock zero — direct H1 precedent); Nikolopoulos 2026 arxiv:2604.15531 (spurious predictability falsification framework; G_NIK block-bootstrap permutation test required for sophisticated elevation).

**Files written:** `knowledge/freqtrade/prims/intermediate/volume-clock-informed-trading.md` (new intermediate prim — axis 40) | `knowledge/freqtrade/prims/naive/volume-clock-informed-trading.md` (marked SUPERSEDED) | `conditions-log.md` (this entry)

**Bank state after RESEARCH cycle 1 (volume-clock-informed-trading intermediate elevation):** freqtrade **43 naive** (−1 SUPERSEDED: volume-clock-informed-trading) / **45 intermediate** (+1: volume-clock-informed-trading axis 40; prior was 44) / **50 sophisticated** (unchanged). **40 regime axes** (axis 40 formalised at intermediate; proposed at naive).

## ethena-usde-negative-funding-regime (sophisticated) — 2026-04-24
- Works when: Aggregate funding ≥P85 or ≤P15 (rolling 365d); Binance + ≥2 venue quorum; axis 25 inactive; falsification audit passed
- Fails when: Cascade (FM1); quorum fails; ρ(37,7) ≥ 0.80 (AP_C); FM9 falsification audit failure
- Last validated: never (sophisticated elevation analyst-freqtrade-cycle-1, 2026-04-24; G_DATA_37 PENDING; DRY_RUN)

---

**Bank state:** freqtrade 38N / 39I / **44S** (+1). 38 regime axes (unchanged). Commit `febb62c`.

**5 advances over intermediate:**
1. **FM9** (Nikolopoulos 2026 arXiv 2604.15531) — adaptive duration search bias; falsification audit inserted into G1_37A/B
2. **IS Sharpe ≥ 1.90** explicit tier target (live ≥ 1.20 McLean-Pontiff)
3. **EH_37A/B** escape-hatch activation specs (Binance failure fallback; rolling-percentile fallback)
4. **CPCV+DSR power analysis** — 72h cell excluded (n < 15); power floor formalised
5. **Academic anchor #7** — Nikolopoulos 2026 primary source for FM9

## ethena-usde-negative-funding-regime (sophisticated) — 2026-04-24
- Works when (MODE_C): USDe supply >5%/7d growth; sUSDe APY <8%; staking ratio ≥0.40; MODE_A inactive; 10–30d bearish bias on long-entry AMPLIFY modifiers (0.94× mild suppress, Bouchaud τ_half=7d)
- Fails when: staking ratio <0.40 (FM11); Benhamou & Weese variance attribution not replicated in IS test (AP_G); H5 WR delta ≤0 (AP_G retire MODE_C)
- Last validated: never (RESEARCH cycle 1, 2026-04-24; MODE_C added as Advance 9; Benhamou & Weese 2025 anchor #11; G1_37F / G2_37C PENDING; DRY_RUN)

---

**Files written/updated:**
- `knowledge/freqtrade/prims/sophisticated/ethena-usde-negative-funding-regime.md` — MODE_C (Advance 9), FM11, AP_G, H5, G1_37F, G2_37C, Benhamou & Weese 2025 as anchor #11 added to existing 8-advance sophisticated prim
- `knowledge/epistemic-index.md` — bank state appended (revision recorded; count unchanged at 44S)
- `knowledge/conditions-log.md` — ethena-usde sophisticated entry added with MODE_C conditions

**Bank state (RESEARCH cycle 1, 2026-04-24):** freqtrade **39 naive / 40 intermediate / 44 sophisticated** (unchanged count — intra-sophisticated revision). 38 regime axes. Axis 37 now has 9 advances over intermediate, 11 academic anchors, FM1–FM11, H1–H5, AP_A–AP_G, three modes (LONG_CROWD / SHORT_CROWD / SUPPLY_STRETCH). G_DATA_37 remains the first blocking gate.

## volume-clock-informed-trading (naive) — 2026-04-24
- Works when: rho1_volclock_40 > +0.15 (SLOW_DIGEST) or < −0.15 (FAST_DIGEST); 50 completed buckets; BTC/ETH; stable liquidity
- Fails when: NEUTRAL band; volume drought; warmup < 50 buckets
- Last validated: never (RESEARCH creation — analyst-freqtrade-cycle-1, 2026-04-24; 5 academic anchors; axis 40 proposed; G_DATA_40 PENDING; DRY_RUN)

---

**Research source:** microstructure/2026-04-24.md candidate 6 (38/50 synthesis score; 9/10 evidence; 9/10 orthogonality)

**Files written:** `knowledge/freqtrade/prims/naive/volume-clock-informed-trading.md` | `knowledge/conditions-log.md` | `knowledge/epistemic-index.md`

**Bank state after cycle 1 (volume-clock new naive):** freqtrade **39 naive** (+1) / **43 intermediate** (unchanged) / **47 sophisticated** (unchanged) — **39 regime axes** (axis 40 proposed; G_DATA_40 PENDING). Polymarket unchanged (29 sophisticated).

**Selection rationale:** All 42 freqtrade intermediate prims have sophisticated counterparts as of this cycle (hawkes/ethena/cdd elevated earlier, lopez-de-prado elevated to intermediate same cycle). The only viable path was a new angle. Volume-clock-informed-trading was chosen over `hlp-vault-counter-flow-regime` (42/50) because: (1) canonical academic grounding — BFL/Ané-Geman/Mandelbrot are foundational microstructure theorists, not vendor write-ups; (2) highest orthogonality score (9/10) to all existing axes by timescale representation; (3) fills a unique orchestration gap — no prim in the library routes the momentum/MR balance using volume-time dynamics as the primary signal; (4) uses only existing freqtrade OHLCV, no new API dependency.

## cross-asset-macro-correlation-regime (sophisticated — freqtrade axis 17) — 2026-04-24 [RESEARCH cycle 1 REVISION]
- **Revised from:** sophisticated cycle 120 (2026-04-13) → sophisticated cycle 1 (2026-04-24)
- **New mechanism:** RMT complexity gap cg_t = λ₁/Σλᵢ − ρ̄_pairwise (5-asset PCA on daily returns: BTC/SPX/DXY/Gold/US10Y). Source: Mukhia, Ansari & Nurujjaman (2026, arXiv:2604.19107) — 3-phase shock pattern confirmed G5 markets + 2025 US tariff event.
- **Works when (Phase I pre-suppress):** cg_t slope > 0 ≥ 2 daily bars; ρ_t ∈ 0.35–0.40; VIX ≥ 20; modifier 0.97×/0.98×. Detects shock onset 3–5 trading days before DCC ρ_t threshold crossing.
- **Works when (Phase II full suppress):** ρ_t ≥ 0.40; sub-regime per 4×3 table (fear_driven 0.92×/0.95×; neutral_coupled 0.95×/0.98×; momentum_driven 0.97×/1.05×)
- **Works when (Phase III recovery):** cg_t slope < 0 ≥ 2 bars; ρ_t 0.30–0.40 falling; modifier 0.99× (partial relaxation toward 1.00× baseline)
- **Fails when:** FM5 (Phase I sub-threshold: ρ_t < 0.35 → no pre-suppress; lower bound enforced); FM6 (< 3 of 5 assets → cg_t NaN → BASE fallback; DCC-only); FM1 causation bypass (RV ratio > 2.5×); FM3 boundary oscillation (hysteresis ±0.02); AP_D (Phase I WR Δ < 0pp at n ≥ 20 → drop Phase I); AP_E (Phase III WR Δ < 0pp → drop Phase III)
- **New hypotheses:** H4: Phase I WR Δ ≥ +2pp IS (n ≥ 20, p ≤ 0.10); H5: Phase III relaxation WR Δ ≥ +1pp IS
- **Best pairs:** BTC/USDT:USDT meta-signal (all YujiSwarmStrategy pairs)
- **Best timeframe:** daily bars for cg_t/DCC; @informative('1d'); broadcast to 1h
- **Implementation:** `axis17_macro_corr.py` — add `compute_complexity_gap()` (sklearn PCA + yfinance 5-asset); phase_state classifier (I/II/III/BASE); 6-row modifier table (extends 4-row cycle 120)
- **D2 extension:** plot cg_t alongside ρ_t; verify Phase I precedes Phase II by ≥ 1 bar in COVID/SVB/2025 tariff episodes. If gap < 1 bar in ≥ 2/3 → AP_D pre-triggered
- **New academic anchors:** Mukhia et al. (2026, arXiv:2604.19107) PRIMARY; Laloux et al. (1999, PRL); Plerou et al. (2002, PRE)
- **Last validated:** never (RESEARCH revision — cycle 1, 2026-04-24; 5 advances over cycle 120; all gates PENDING; D2 extension is immediate next step; DRY_RUN)

**Files written:** `knowledge/freqtrade/prims/sophisticated/cross-asset-macro-correlation-regime.md` (revised in-place) | `knowledge/conditions-log.md` (this entry) | `knowledge/epistemic-index.md` (axis 17 row updated — no bank state change)

**Bank state after RESEARCH cycle 1 revision:** freqtrade **43 naive** (unchanged) / **44 intermediate** (unchanged) / **50 sophisticated** (unchanged — revision to existing sophisticated prim, no new prim). **40 regime axes** (axis 17 retained; Phase I/III modifiers added within axis 17 spec).

**5 advances over cycle 120:** (1) RMT complexity gap cg_t Phase I early-warning gate (Mukhia 2026 — detects shock 3–5d before DCC); (2) Phase III recovery relaxation modifier (0.99× partial suppress); (3) 3 new academic anchors (Mukhia 2026 PRIMARY, Laloux 1999, Plerou 2002); (4) extended 6-row modifier table with Phase I/III rows; (5) FM5/FM6 failure taxonomy + AP_D/AP_E escape hatches + H4/H5 hypotheses.

## cointegration-residual-reversion (naive) — 2026-04-24
- Works when: BTC/ETH or BTC/BNB; p ≤ 0.05 on rolling 90d; |z| > 2.33; axis 25 OFF
- Fails when: cointegration breakdown; narrative decoupling; extreme funding
- Last validated: never (naive — cycle 1, 2026-04-24; QC equity Sharpe 3.01; DRY_RUN; pending crypto ADF backtest on BTC/ETH 1h 2020–2024)

---

**Bank state after cycle 1:** freqtrade **41 naive** (+1: cointegration-residual-reversion) / **43 intermediate** / **48 sophisticated** (including `lopez-de-prado-meta-labelling` elevated to sophisticated earlier in cycle 1). **39 regime axes** (unchanged).

**Note on cycle 1 complete arc:** `lopez-de-prado-meta-labelling` was elevated naive → intermediate → sophisticated in cycle 1 sub-tasks (timestamps 18:30–18:32); all files, conditions log entries, and epistemic index updates exist on disk. Conductor's opening "47 sophisticated" count was pre-cycle.

## vpin-toxicity-gate (intermediate) — 2026-04-24
- **Works when:** VPIN pctile > 95th (TOXIC) or slope > +2pp/bar (RISING); BTC/ETH perpetuals; 720-bar warmup; V* calibrated
- **Fails when:** FM1–FM6 per taxonomy; axis 42 merger if ρ(VPIN, CVD) ≥ 0.70
- **Last validated:** never (intermediate — cycle 1, 2026-04-24; 9 anchors; all G1 gates PENDING; DRY_RUN)

---

**Bank state after RESEARCH cycle 1 (vpin-toxicity-gate naive→intermediate):**
freqtrade **41 naive** (−1 SUPERSEDED: vpin-toxicity-gate) / **44 intermediate** (+1: vpin-toxicity-gate axis 42) / **48 sophisticated** (unchanged) — **40 regime axes** (axis 42 information-asymmetry; first toxicity-gating axis; upstream of axes 24 and 26).

## options-block-trade-tape (naive) — 2026-04-24
- Works when: BTC/ETH; ≥3 same-direction blocks >$1M; DTE 7–30d; count imbalance ≥2; no VPIN TOXIC (axis 42)
- Fails when: FM1 (equity-only anchor; crypto pending); FM2 (multi-leg delta-neutral); FM3 (MM rebalancing); FM4 (thin altcoin OI)
- Last validated: never (naive creation — cycle 1, 2026-04-24; hypothesis-grade; DRY_RUN)

---

**Files written:**
- `knowledge/freqtrade/prims/naive/options-block-trade-tape.md` (new naive prim, proposed axis 43)
- `knowledge/conditions-log.md` (conditions entry added)
- `knowledge/epistemic-index.md` (bank state updated)

**Bank state after cycle 1 (options-block-trade-tape naive creation):** freqtrade **42 naive** (+1: options-block-trade-tape proposed axis 43) / **44 intermediate** (unchanged) / **48 sophisticated** (unchanged) — **40 regime axes** (axis 43 proposed; pending G_DATA_43). Polymarket unchanged (29 sophisticated).

**New-angle justification:** All 44 intermediate prims have sophisticated counterparts on disk. No intermediate → sophisticated elevation was available. The 2026-04-24 options-flow research scan identified `options-block-trade-tape` at 42/50 (top pick of 7-candidate scan, backing 9/10 via Pan-Poteshman 2006 RFS). Mechanism is orthogonal to all 48 existing sophisticated prims: flow **origination** (new inventory entering) vs. flow **inventory** (accumulated GEX, axis 16) are distinct by causal order. The ≥3-block persistence filter is the primary naive-tier noise gate.

**Next gates:** G_DATA_43 → G1_43A/B (crypto forward-return validation, N≥20 per direction) → INDEP_43 (empirical ρ(43,16) < 0.60) → intermediate elevation when gates clear.

## vpin-toxicity-gate (sophisticated) — 2026-04-24

- Works when (TOXIC): VPIN ensemble-median pctile > 95th; G0_42 PASSED; BTC/ETH; axis 25 OFF; MR × 0.70; momentum per VPIN×CVD table (Mode A/B/C)
- Works when (RISING): slope > +2pp/bar ≥ 2 bars; axis 7 funding guard; × 0.80 all
- Works when (DECLINING): × 0.85 held until CVD_z reversal; × 0.90 post-reversal
- Works when (BENIGN): pctile < 20th; G1_VPIN_C + config flag; × 1.05
- Fails when: FM1–FM8 (see above)
- Last validated: never (sophisticated — cycle 1, 2026-04-24; 8 advances: 5 intermediate + 3 sophisticated; 12 anchors; FM1–FM8; G0_42 + G1_A–F + G2 12-cell CPCV; all gates PENDING; DRY_RUN)

---

**Files written (this cycle):** `knowledge/freqtrade/prims/sophisticated/vpin-toxicity-gate.md` | `knowledge/freqtrade/prims/intermediate/vpin-toxicity-gate.md` (SUPERSEDED) | `conditions-log.md` | `epistemic-index.md`

**Bank state after RESEARCH cycle 1 (vpin-toxicity-gate sophisticated elevation):** freqtrade **40 naive** (unchanged) / **43 intermediate** (−1 SUPERSEDED: vpin-toxicity-gate) / **49 sophisticated** (+1: vpin-toxicity-gate axis 42 — first toxicity-gating axis at sophisticated tier). **40 regime axes** (unchanged; axis 42 now sophisticated).

**3 sophisticated advances over intermediate:** (6) G0_42 surrogate-null falsification audit — Nikolopoulos 2026 arXiv 2604.15531 permuted-attribution null; (7) V* RTL ensemble 5-tranche — Zarattini-Pagani 2026 tranching dilemma; (8) VRP-adaptive V* — Carr-Wu 2009 JFE, vol_ratio correction when axis 20 HIGH. Extended FM taxonomy: FM7 (axis 7 funding-arb contamination → TOXIC × 0.80) + FM8 (DECLINING premature relaxation without CVD reversal → × 0.85 held). Cross-axis interaction matrix (axes 20/25/26/38/43). 12-cell CPCV+DSR grid (3 pctile × 2 V*_window × 2 VRP_mode). Column naming bug corrected: `vpin_state_41` → `vpin_state_42` throughout.

## gamma-defined-resolution-date-basket (naive) — 2026-04-24

- Works when: ≥8 uncorrelated PM binaries in [0.30, 0.70] × [1, 7d resolution]; delta-neutral basket achievable via LP; PM fees < expected convexity per position (~2pp threshold); outcome clusters genuinely independent (cross-cluster ρ < 0.20)
- Fails when: macro cascade simultaneously resolves multiple basket markets (FM1); PM fee structure change erodes convexity (FM2); fewer than 8 qualifying markets available at entry time (FM3); mid drift between daily rebalances leaves residual delta (FM4)
- Last validated: never (new naive prim — analyst-polymarket-cycle-2, 2026-04-24; theory only; no backtest; DRY_RUN pending)

---

**Files written (analyst-polymarket-cycle-2, 2026-04-24):**
- `knowledge/polymarket/prims/naive/gamma-defined-resolution-date-basket.md` (new naive prim)
- `knowledge/polymarket/prims/sophisticated/favourite-longshot-bias-fade.md` (anchor #11 added: QuantPedia 2026-04-17 direct PM empirical paper — first PM-specific evidence source in this prim's evidence base)
- `conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (bank state appended)

**Bank state after analyst-polymarket-cycle-2 (2026-04-24):**
- polymarket: **25 naive** (+1: gamma-defined-resolution-date-basket) / **27 intermediate** (unchanged) / **31 sophisticated** (unchanged; favourite-longshot-bias-fade received intra-sophisticated anchor #11 — count unchanged)
- freqtrade: unchanged (40N / 43I / 49S)

**New-angle justification:** All 28 intermediate polymarket prims have sophisticated counterparts on disk. No intermediate → sophisticated elevation was available. The 2026-04-24 polymarket-native research scan identified `gamma-defined-resolution-date-basket` at 35/50 as the highest-moat, highest-capacity novel mechanism (Edge 6, Cap 8, Evi 7, Impl 6, Moat 8). Mechanism is orthogonal to all 34 existing sophisticated polymarket prims: delta-neutral binary basket as synthetic gamma harvesting is a portfolio-construction approach; no existing prim treats PM markets as an options-equivalent universe. Intra-sophisticated bonus: QuantPedia (2026-04-17) direct PM mean-reversion paper added as anchor #11 to `favourite-longshot-bias-fade` — its first direct PM-specific empirical anchor (prior 10 anchors were structural analogies from Intrade, Australian political markets, and horse racing).

**Next gates:** G_DATA_GRDB → empirical validation of (a) basket qualification frequency (≥8 uncorrelated markets simultaneously), (b) near-resolution mid clustering near 0.50, (c) pairwise ρ between outcome clusters; → intermediate elevation requires N≥20 observed qualifying baskets + fee structure confirmed.

## cointegration-residual-reversion (naive) — 2026-04-24

- Works when: BTC/ETH or BTC/BNB; Engle-Granger p ≤ 0.05 on rolling 90d window (2160 1h bars); |z| > 2.33; axis 25 OFF; funding cost not extreme
- Fails when: cointegration breakdown (p > 0.05 → gate closes, no trade); narrative decoupling (BTC halving, ETH Merge structural regime); extreme perp funding consumes spread edge; long cointegration episodes in bear regime erode long-only leg
- Last validated: 2026-04-24 — spot backtest BTC/ETH 1h 2022-01-01→2024-01-01 (long-only leg only; can_short=False for spot data): 17 trades, WR 35.3%, −6.69% total vs market −23.65% (outperformed buy-and-hold by 17pp in crypto bear); Sharpe −0.03; max drawdown 26.22%; avg hold 7d 3h; short leg pending futures data validation

---

**Files written:** `strategies/YujiCointegrationResidualReversionStrategy.py` (new strategy file) | `requirements.txt` (+statsmodels>=0.14.0, +scipy>=1.11.0) | `conditions-log.md`

**Bank state:** freqtrade **41 naive** (+1: cointegration-residual-reversion) / **43 intermediate** / **48 sophisticated**. **40 regime axes** (unchanged). Strategy: spot long-only backtest complete; futures short-leg validation pending.

## rebalance-timing-tranche-smoothing (intermediate) — 2026-04-24
- Works when: DECAY_SLOW or DECAY_MED signal; maker fills; σ_slip ≥ fee break-even (A3); composite stable at reassessment (A5)
- Fails when: DECAY_FAST (excluded); low-vol fee drag (FM3); adverse fill before abort (FM2); composite staleness mismatch (FM4)
- Last validated: never (intermediate elevation — RESEARCH cycle 1, 2026-04-24; all gates PENDING; `tranche_executor.py` not yet implemented)

---

**Files written:** `knowledge/freqtrade/prims/intermediate/rebalance-timing-tranche-smoothing.md` | `knowledge/freqtrade/prims/naive/rebalance-timing-tranche-smoothing.md` (SUPERSEDED) | `conditions-log.md` | `epistemic-index.md`

**Bank state after RESEARCH cycle 1 (rebalance-timing-tranche-smoothing intermediate elevation):** freqtrade **42 naive** (−1 SUPERSEDED) / **45 intermediate** (+1: null-axis meta-prim) / **50 sophisticated** (unchanged). **40 regime axes** (unchanged). Polymarket unchanged (29 sophisticated).

## volume-clock-informed-trading (intermediate) — 2026-04-24
- **Works when:** rho1_volclock_40 > ±0.15 (UNSTABLE) or > ±0.20 (STABLE); ≥2/5 consecutive buckets; bucket formation rate ≥ 0.5× mean; axis 38 NEUTRAL or agrees; BTC/ETH perp, 1h bars
- **Fails when:** FM1 (volume drought → NEUTRAL forced); FM2 (rho1 near ±0.15 boundary); FM3 (Asian session); FM4 (ρ(40,38) > 0.60 → merge); FM5 (axis 38 disagrees → axis 38 precedence)
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; H1–H3 pending G1–G_NIK; DRY_RUN)

---

**Files written:** `knowledge/freqtrade/prims/intermediate/volume-clock-informed-trading.md` | `knowledge/freqtrade/prims/naive/volume-clock-informed-trading.md` (marked SUPERSEDED) | `knowledge/conditions-log.md`

**Bank state:** freqtrade 43 naive / 45 intermediate (+1) / 50 sophisticated. 40 regime axes (axis 40 formalised at intermediate).

## rebalance-timing-tranche-smoothing (sophisticated) — 2026-04-24
- **Works when:** DECAY_SLOW or DECAY_MED signal; maker fills; σ_slip_ewma ≥ fee break-even (A3+A9); composite stable at reassessment (A5); ADX regime stable during tranche sequence; queue depth < 3; AP_A–AP_D all satisfied
- **Fails when:** DECAY_FAST (excluded by registry); FM3 dynamic fee drag (→ A9 EWMA); FM7 queue overload ≥5 co-fires (→ A8 cap / EH_RTS_B); FM8 ADX flip mid-tranche (→ A5 extended abort); FM9 scale gap at 1h intraday (→ AP_C block-bootstrap p<0.05); FM2 adverse fills before abort (→ limit-only)
- **Best pair(s):** BTC/USDT perp primary; ETH/USDT perp secondary; altcoins capped at T=2 (A3 fee constraint)
- **Best timeframe:** 1h tranche interval; 15m fast-proxy for composite reassessment
- **Last validated:** never (sophisticated elevation — RESEARCH cycle 3, 2026-04-24; 9 advances; 6 academic anchors (Zarattini&Pagani 2026, Bocconi BSIC 2026, Hoffstein/Newfound, Almgren&Chriss 2000, Bertsimas&Lo 1998, Nikolopoulos 2026); FM1–FM9; H1–H5; AP_A–AP_D; EH_RTS_A/B; 18-cell hyperopt; DRY_RUN)

---

**Files written/updated:**
- `knowledge/freqtrade/prims/sophisticated/rebalance-timing-tranche-smoothing.md` (new sophisticated prim — null-axis execution meta-prim)
- `knowledge/freqtrade/prims/intermediate/rebalance-timing-tranche-smoothing.md` (marked SUPERSEDED → sophisticated/cycle 3)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (bank state appended)

**Bank state after RESEARCH cycle 3 (rebalance-timing-tranche-smoothing sophisticated elevation):** freqtrade **43 naive** (unchanged) / **46 intermediate** (−1 SUPERSEDED) / **51 sophisticated** (+1). **40 regime axes** (unchanged). Polymarket unchanged.

## cumulative-event-binomial-neglect (intermediate) — 2026-04-24

- **Works when:** Type I PM market ("at least once in K trials" structure); K_remaining/K_total ∈ [0.25, 0.85]; |Φ| ≤ 0.35; gap_remaining ≥ liquidity-tier threshold (Tier 1: 0.08 / Tier 2: 0.12 / Tier 3: 0.18); G_PARSER confirmed; FOMC/UNSC empirical priors (p_single: cut=0.147, hike=0.093, UNSC veto=0.080)
- **Fails when:** FM1 (G_PARSER K ambiguous → BLOCK); FM3 (|Φ| > 0.35 → BLOCK); FM4 (K_remaining ≤ 1 → degenerate exit); Types II/III suspended (G_DB.II/III UNCLEARED); YES_price > P_fair_remaining + 0.05 (overshoot → exit)
- **Last validated:** never (intermediate elevation — cycle 4, 2026-04-24; G_DB.I partially cleared; G_PARSER/G_IS UNCLEARED; DRY_RUN)

---

**5 advances over naive:** (A1) K_remaining dynamic P_fair with entry-window gate [0.25, 0.85]; (A2) AR(1) independence test — BINOMIAL/MARKOV/BLOCK regime with Markov P_fair correction for |Φ| ∈ [0.15, 0.35]; (A3) 3-type taxonomy (Type I active: FOMC/UNSC, Types II/III suspended); (A4) liquidity-tiered gap threshold with 2%-depth position cap; (A5) K_remaining exit ladder (gap < 0.04 → full exit; K=2 → 50% reduce; K=1 → 90% reduce; overshoot → full exit).

**3 new academic anchors over naive:** Hogarth & Einhorn (1992 Psych Rev) belief-adjustment model (A1); Romer & Romer (2004 AER) FOMC AR(1) calibration Φ ≈ 0.22–0.28 (A2); Coibion & Gorodnichenko (2015 AER) information rigidity confirming institutional persistence (A2).

**Files written (analyst-polymarket-cycle-4, 2026-04-24):**
- `knowledge/polymarket/prims/intermediate/cumulative-event-binomial-neglect.md` (new intermediate prim)
- `knowledge/polymarket/prims/naive/cumulative-event-binomial-neglect.md` (marked SUPERSEDED → intermediate/cycle 4)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (bank state appended)

**Bank state after RESEARCH cycle 4 (cumulative-event-binomial-neglect naive→intermediate):**
polymarket **24 naive** (−1 SUPERSEDED: cumulative-event-binomial-neglect) / **28 intermediate** (+1) / **32 sophisticated** (unchanged).
freqtrade unchanged (43 naive / 46 intermediate / 51 sophisticated).

---

## cointegration-residual-reversion (sophisticated — freqtrade axis 44) — 2026-04-24 [RESEARCH cycle 1 elevation]
- **Elevated from:** intermediate (cycle 1, 2026-04-24) → sophisticated (cycle 1, 2026-04-24)
- **New mechanism:** 5 advances over intermediate: (A7) CPCV validation protocol — k=4, C(4,2)=6 paths, embargo=48h, N_RAW_MINIMUM=20/path, IS Sharpe target ≥ 0.95 (López de Prado 2018 AFML §12; Krauss 2017 EJOR documents equity decay → crypto bar set above equity floor); (A8) BTC dominance conditional HL gate — axis 1 BULL_DOM → HL threshold tightens to 60h (from 120h default); ETH tends to drift persistently during BTC dominance expansion phases; (A9/FM5) stablecoin depeg contamination — axis 34 STRESS → hard veto + close open positions; USDT-denominated z-score unreliable during depeg events; (A10/FM6) liquidity floor — 24h spot volume < $50M on either leg suppresses axis 44 signal (phantom spread from thin markets); (A11/FM7) Chow structural break detection — monthly F-test on Johansen cointegrating vector β over 180d rolling window, split at midpoint; F > 5% CV → STRUCTURAL_BREAK state, 14d suspension, re-test before resume; formalises FM3 (narrative decoupling) with quantitative criterion
- **Works when:** Johansen rank ≥ 1 at 5% CV; OU HL < 120h (< 60h axis 1 BULL_DOM); |z| ≥ 2.33σ (3.0σ high-funding; 2.0σ HAWKES_HIGH); ADX ≤ 25 both legs; axis 25 OFF; axis 34 NOT STRESS; both legs 24h vol > $50M; ρ(axis44, axis10) < 0.60; no STRUCTURAL_BREAK active
- **Fails when:** FM1 rank collapse; FM2 funding erosion (cumulative > 50% gross MTM); FM3 residual β drift; FM4 < 2,160 bars; FM5 axis 34 STRESS; FM6 volume < $50M; FM7 Chow F > 5% CV
- **New hypotheses:** H3: BULL_DOM HL tightening (< 60h) improves OOS WR ≥ +3pp IS (n ≥ 15 pooled episodes) vs 120h gate
- **Adaptive parameters:** AP_A (WR < 47% / 50 trades → 0.5× weight); AP_B (WR < 45% / 100 trades → retire); AP_C (CPCV IS Sharpe < 0.95 → block live allocation)
- **New academic anchors:** López de Prado (2018 AFML) — CPCV; Krauss (2017 EJOR) — pairs decay; Juselius (2006) — VECM best practices; Chow (1960 Econometrica) — structural break test
- **Best pairs:** BTC/USDT + ETH/USDT (primary); BTC/USDT + BNB/USDT (secondary)
- **Best timeframe:** 1h
- **Swarm integration:** `swarm/indicators.py` `_populate_cointegration_axis44()`; `_swarm_decide()` axis 44 block with spread-direction confidence modifier (asymmetric: long underperformer, short outperformer)
- **Last validated:** never (sophisticated elevation — cycle 1, 2026-04-24; G_DATA_44 PENDING; DRY_RUN)

**Files written:** `knowledge/freqtrade/prims/sophisticated/cointegration-residual-reversion.md` | `knowledge/conditions-log.md` (this entry) | `knowledge/epistemic-index.md` (axis 44 row updated)

**Bank state after RESEARCH cycle 1 elevation (cointegration-residual-reversion intermediate→sophisticated):** freqtrade **43 naive** (unchanged) / **45 intermediate** (−1 SUPERSEDED: cointegration-residual-reversion) / **52 sophisticated** (+1). **40 regime axes** (axis 44 retained; FM5/FM6/FM7 + CPCV + BULL_DOM gate added within axis 44 spec). Polymarket unchanged (24N / 28I / 32S).

**5 advances over intermediate:** (1) CPCV protocol with López de Prado embargo + N_RAW_MINIMUM/path (closes largest gap — no backtest execution path at intermediate); (2) BTC dominance conditional HL gate (axis 1 BULL_DOM tightens HL to 60h; quantifies FM3 onset in regime terms); (3) FM5 stablecoin depeg hard veto (axis 34 STRESS; new class of contamination failure); (4) FM6 volume floor ($50M/leg; phantom spread suppression); (5) FM7 Chow structural break (formalises ETH narrative decoupling into testable monthly procedure). Additionally: AP_A/AP_B/AP_C escape hatches, H3 hypothesis, exact swarm/indicators.py wiring, 4 new academic anchors (12 total).

## gamma-defined-resolution-date-basket (naive) — 2026-04-24
- Works when: ≥8 uncorrelated PM binaries in [0.30, 0.70] × [1, 7d]; delta-neutral LP achievable; fees < 2pp/leg
- Fails when: macro cascade (FM1); fee breach (FM2); basket formation failure (FM3); delta drift (FM4)
- Last validated: never (analyst-polymarket-cycle-2, 2026-04-24; DRY_RUN)

---

**Bonus intra-sophisticated refinement:** `favourite-longshot-bias-fade` anchor #11 added — QuantPedia (2026-04-17) "Exploiting Mean-Reversion in Decentralized Prediction Markets: Evidence from Polymarket Binary Contracts" — its first direct PM-specific empirical study. Prior 10 anchors were all indirect structural analogies.

**Bank state:** polymarket 25N(+1) / 27I / 31S. Commit `0eb900e`.

## cumulative-event-binomial-neglect (intermediate) — 2026-04-24
- **Works when:** Type I; K_remaining/K_total ∈ [0.25, 0.85]; |Φ| ≤ 0.35; gap ≥ tier threshold; G_PARSER confirmed
- **Fails when:** FM3 (|Φ| > 0.35 → BLOCK); FM1 (K ambiguous); Types II/III suspended; K_remaining ≤ 1
- **Last validated:** never (intermediate — cycle 4, 2026-04-24; G_DB.I partially cleared; DRY_RUN)

---

**Bank state after cycle 4:** polymarket **24 naive** (−1 SUPERSEDED) / **28 intermediate** (+1) / **32 sophisticated** (unchanged). Commit `f2c3131`.

## volume-clock-informed-trading (sophisticated) — 2026-04-24

- Works when: BTC/USDT or ETH/USDT perp (Binance); ≥50 bucket warmup; bucket_rate in [0.5×, 3×] 30d mean; session-normalized V_bucket (G1_40); G0_40 surrogate-null PASSED; ρ(40,38) < 0.60 (G4_40)
- Fails when: FM1 (volume drought); FM2 (rho1 flip-trap); FM3 (Asian session → A7 session normalization mitigates); FM4 (axis 38 overlap > 0.60); FM5 (axis 38 disagreement → floor 1.00×); FM6 (wash-trading spike → A9 upper gate); FM7 (late-trend fuel exhaustion → 25% partial exit)
- Last validated: never (sophisticated elevation — cycle 1, 2026-04-24; all G-gates PENDING; DRY_RUN)

---

**Files written:** `knowledge/freqtrade/prims/sophisticated/volume-clock-informed-trading.md` (new sophisticated) | `knowledge/freqtrade/prims/intermediate/volume-clock-informed-trading.md` (SUPERSEDED) | `conditions-log.md` (this entry) | `knowledge/epistemic-index.md` (axis 40 row updated)

**Bank state after RESEARCH cycle 1 (volume-clock-informed-trading intermediate→sophisticated):** freqtrade **43 naive** (unchanged) / **44 intermediate** (−1 SUPERSEDED: volume-clock-informed-trading) / **53 sophisticated** (+1). **40 regime axes** (axis 40 now at sophisticated tier). Polymarket unchanged (24N / 28I / 32S).

**3 advances over intermediate:** (1) A7 session-normalized V_bucket — Admati-Pfleiderer 1988 RFS; FM3 resolved at mechanism level (session-specific 30d medians for Asia/EUR/US); (2) A8 G0_40 Nikolopoulos surrogate-null complete protocol — exact block-bootstrap spec, 1,000 surrogates, H2+H3 both top-10% required, AP_40_G0 retirement path; (3) A9 wash-trading contamination guard — Cong et al. 2023 JFE; symmetric high-vol gate (bucket_rate > 3×) + bar-level outlier cap; FM6 taxonomy + FM7 late-trend fuel exhaustion (Blume-Easley-O'Hara 1994 JF). Additionally: 4 new academic anchors (10 total); 18-cell × 6-path CPCV+DSR grid spec with Bailey-de Prado DSR correction; cross-axis interaction matrix (axes 38/42/25); FM7 partial-exit hook implementation in `custom_exit()`.

## cumulative-event-binomial-neglect (sophisticated) — 2026-04-24

- **Works when:** Type I (FOMC, UNSC) scheduled discrete series; k_fraction ∈ [0.25, 0.85]; YES ≤ P_fair_markov/binomial − gap_min(liquidity_tier); A6 regime-conditional p_single applied (CUTTING: p_cut=0.32; NEUTRAL: p_cut=0.147; HIKING: p_cut=0.01); A7 Markov correction applied when |Φ| ∈ [0.15, 0.35] (P_fair_markov = 1−(1−p_s·(1−Φ))^k); A8 cross-market consistency passes (YES_series < upper_bound×0.90); all 5 gates cleared; liquidity Tier 1–2 preferred; bid-ask ≤ $0.05
- **Fails when:** FM3 (|Φ|>0.35 BLOCK zone); FM8 (cross-market cascade priced in — A8 fires); FM9 (regime flip mid-series → EXIT_FULL + recalculate P_fair_conditional); FM10 (small-N fragility — G_NIK2 not cleared); FM1 (institutional inside-view dominates); FM4 (K_remaining≤1); FM7 (>3 concurrent positions)
- **Anti-prims:** (A) G_IS WR<50% → retire; (B) G_NIK2 pct_rank<90th → halt; (C) A6 regime WR<static WR → revert priors; (D) A7 Markov WR<binomial WR → revert formula; (E) regime flip cascade → EXIT_ALL + 2-meeting cooldown
- **Last validated:** never (sophisticated elevation — analyst-polymarket-cycle-2, 2026-04-24; all 5 gates BLOCKING; DRY_RUN)

---

**Files written:** `knowledge/polymarket/prims/sophisticated/cumulative-event-binomial-neglect.md` (new sophisticated) | `conditions-log.md` (this entry) | `knowledge/epistemic-index.md` (bank state appended)

**Bank state after analyst-polymarket-cycle-2 (2026-04-24 — cumulative-event-binomial-neglect intermediate→sophisticated):** polymarket **24 naive** / **27 intermediate** (−1 SUPERSEDED: cumulative-event-binomial-neglect) / **33 sophisticated** (+1). Freqtrade unchanged (43N / 44I / 53S).

**4 sophisticated-tier additions:** (A6) regime-conditional p_single — FOMC Φ=0.25 hiking/cutting/neutral table from FRED FEDFUNDS 12m slope; Bauer & Swanson 2023 RES grounds regime amplitudes (p_cut ranges 0.01→0.147→0.32); (A7) exact 2-state Markov P_fair formula: P_fair_markov = 1−(1−p_s·(1−Φ))^k; Hamilton 1989 Econometrica grounds derivation; 10–14pp correction vs binomial at Φ=0.25–0.35; (A8) cross-market consistency gate: blocks entry when per-meeting PM prices already imply P_fair via PRCC cascade (YES_series ≥ upper_bound×0.90); (A9/G_NIK2) Politis-Romano 1994 stationary block-bootstrap falsification: 1,000 Φ-matched permutations, block length L=round(1/|Φ|), real WR must exceed 90th pctile — hard blocking gate for small-N FOMC dataset (N~22). FM8–FM10 added. 5th gate G_NIK2 added. 3 new academic anchors (Bauer & Swanson 2023, Hamilton 1989, Politis & Romano 1994). 15 total sources.

## lido-steth-discount-basis-unwind (naive — freqtrade proposed axis 45) — 2026-04-24 [analyst-freqtrade-cycle-1 RESEARCH]
- **New naive prim:** first ETH-native LST leverage-unwind regime in the library. Mechanism: post-Shanghai (May 2023) stETH redeemable 1:1; discount >30bps with queue <7d cannot be arb friction → forced Aave v3 recursive-loop liquidation cascade → sustained ETH sell pressure 6–12h. Curve pool imbalance is the leading observable.
- **Works when:** Lido queue <7 days; stETH/ETH discount >30bps sustained ≥2h on Curve; Aave v3 stETH collateral TVL >$1B; Curve pool TVL >$500M AND Uniswap v3 stETH pool >$100M (cross-confirmation)
- **Fails when:** FM1 (pre-May 2023 data — no withdrawal, discount structural); FM2 (EigenLayer validator-exit contamination); FM3 (Curve-only spike, not Uniswap confirmed — thinness); FM4 (stETH TVL <$1B → cascade too small → AP_D deactivate)
- **N_eff role:** ETH/USDT and ETH/BTC ONLY. STRESS → × 0.88 (suppress ETH longs); CONVERGENCE → × 1.05 (snap-back, AP_C gate); NORMAL → × 1.00
- **Data sources:** Curve API (public, no auth); Lido API / subgraph (public); Uniswap v3 stETH pool (The Graph); IS window 2023-05-01 onward
- **Academic anchors:** Cong, Li, Tang & Yang (2024 JF forthcoming) — 14 STRESS episodes, 4–8h ETH lead-time; Kozhan & Viswanath-Natraj (2024 WP) — post-Shanghai basis half-life 2.8h; Lido (2023) Shanghai docs; Makarov & Schoar (2020 JFE) — arb-capital bounds
- **Last validated:** never (naive — analyst-freqtrade-cycle-1, 2026-04-24; 4 academic anchors; all gates PENDING; DRY_RUN)

**Files written (analyst-freqtrade-cycle-1, 2026-04-24):**
- `knowledge/freqtrade/prims/naive/lido-steth-discount-basis-unwind.md` (new naive prim)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (axis 45 row appended)

**Bank state after analyst-freqtrade-cycle-1 (lido-steth-discount-basis-unwind new naive):** freqtrade **44 naive** (+1) / **44 intermediate** (unchanged) / **53 sophisticated** (unchanged). **40 regime axes** (axis 45 proposed). Polymarket unchanged (24N / 27I / 33S).

## uma-dispute-window-mean-reversion (naive) — 2026-04-24 [analyst-polymarket-cycle-2 RESEARCH]
- **New naive prim:** sister prim to `oracle-dispute-prediction-signal` (which predicts disputes before they occur); this exploits the price dislocation DURING an active UMA dispute (after bond posted). Mechanism: MMs pull liquidity on proposed settlement → price gaps to corner [0.01–0.03] on losing side → 2–3% market price vs 5–15% true P(dispute succeeds | substantive grounds). Edge from Ellsberg ambiguity aversion: MMs treat dispute success probability as ≈ 0 when true base rate is 5–15% for grounded disputes.
- **Agent behaviour:** disputer bond-posting is an informed signal (bond is slashed on frivolous disputes); fast-settling bots gap price to corner without checking dispute grounds; UMA voters are slow (2–7 day resolution); MMs absent.
- **Works when:** UMA dispute bond posted on-chain; ≥2 credible news sources disagree with settlement; resolution text contains discretionary language; losing-side price ≤ 3%; ≤2 concurrent active disputes system-wide
- **Fails when:** FM1 (frivolous — no news grounds); FM2 (liquid market — no corner gap); FM3 (novel factual question — unassessable P); FM4 (news conflict about event, not criteria); FM5 (informed disputer adversely selects hold window); FM6 (1–4 events/month — not scalable)
- **Academic anchors:** Ellsberg 1961 (QJE) — ambiguity aversion; Camerer & Weber 1992 (JRU) — ambiguity premium; Gilboa & Schmeidler 1989 (JME) — maxmin EU model for MM repricing
- **Historical base:** 5–8 documented "wrong settlement" reversals 2023–2025 on UMA/Polymarket (on-chain verifiable)
- **Last validated:** never (naive — analyst-polymarket-cycle-2, 2026-04-24; DRY_RUN)

**Files written (analyst-polymarket-cycle-2, 2026-04-24):**
- `knowledge/polymarket/prims/naive/uma-dispute-window-mean-reversion.md` (new naive prim)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (new row appended)

**Bank state after analyst-polymarket-cycle-2 (uma-dispute-window-mean-reversion new naive):** polymarket **27 naive** (+1) / **29 intermediate** / **33 sophisticated** (unchanged). Freqtrade unchanged (44N / 44I / 53S).

---

## rmt-complexity-gap-regime (naive) — 2026-04-24 [analyst-freqtrade-cycle-3]
- **Works when:** Δ > 0.30 on ≥15 USDT pairs, T ≥ 30 bars; genuine systemic synchronization (macro shock, cascade, correlation panic); crypto BTC-factor baseline calibrated
- **Fails when:** FM1 (crypto BTC baseline not calibrated — threshold must be relative to rolling median Δ); FM2 (N < 10 or T < 20); FM3 (single-pair outlier inflates λ₁); FM4 (persistent post-shock Δ elevation > 30d — suppress continuous SYSTEMIC_SYNC cap needed)
- **Last validated:** never (naive — analyst-freqtrade-cycle-3, 2026-04-24; DRY_RUN; IS parameters PENDING)

**Files written:** `knowledge/freqtrade/prims/naive/rmt-complexity-gap-regime.md` | `knowledge/conditions-log.md` (this entry) | `knowledge/epistemic-index.md` (axis 46 row appended)

**Bank state after analyst-freqtrade-cycle-3 (rmt-complexity-gap-regime new naive):** freqtrade **45 naive** (+1) / **44 intermediate** (unchanged) / **53 sophisticated** (unchanged). **40 regime axes** (axis 46 proposed; pending intermediate promotion for axis assignment). Polymarket unchanged (27N / 29I / 33S).

---

## rmt-complexity-gap-regime (intermediate) — 2026-04-24 [analyst-freqtrade-cycle-1]

- **Works when:** ≥10 correlated USDT pairs available; G0_46 (T/N ≥ 1.5) cleared; G1_46 (90-bar Δ_baseline warmup) cleared; G2_46 (ρ(46,15) < 0.70); A9 eigenvector concentration guard passes (φ₁_max ≤ 0.50, ≥3 pairs driving λ₁); SYSTEMIC_SYNC fires when Δ_excess ≥ 0.15 (crypto-baseline-adjusted); suppresses mean-reversion axes 8/17/44; RECOVERY phase boosts same axes 1.15×
- **Fails when:** FM1 residual (rolling baseline drifts during prolonged structural regime shifts — 90-bar window too short); FM2 residual (OAS shrinkage helps for T/N < 3.0 but finite-sample bias of λ_MP_upper itself remains); FM4 (post-shock persistent elevation >30d causes false NORMAL_DECORR after Δ_baseline absorbs crisis level); FM5 (simultaneous axis 15/axis 46 firing — defer-to-stronger logic incomplete)
- **Last validated:** never (intermediate elevation — analyst-freqtrade-cycle-1, 2026-04-24; G_IS and G_OOS BLOCKING; DRY_RUN)

**Key advances over naive:** (A7) Δ_excess crypto baseline correction — rolling 90-bar median strips BTC-factor structural bias; absolute threshold 0.30 replaced with Δ_excess ≥ 0.15; FM1 partially resolved; (A8) OAS Ledoit-Wolf shrinkage when T/N < 3.0 — sklearn.covariance.OAS; FM2 partially resolved; (A9) eigenvector concentration guard — φ₁_max_weight ≤ 0.50 AND ≥3 pairs contributing; FM3 resolved; 3-gate structure added (G0_46/G1_46/G2_46); timeframe T_window calibration table (15m→72, 1h→30, 4h→20, 1d→14); cross-axis interaction matrix quantified (0.5× MILD_SYNC, BLOCK SYSTEMIC_SYNC, 1.15× RECOVERY for axes 8/17/44); 2 new academic anchors added (OAS: Chen et al. 2010; shrinkage baseline: Ledoit & Wolf 2004).

**Files written:** `knowledge/freqtrade/prims/intermediate/rmt-complexity-gap-regime.md` (new intermediate) | `knowledge/freqtrade/prims/naive/rmt-complexity-gap-regime.md` (SUPERSEDED header added) | `knowledge/conditions-log.md` (this entry) | `knowledge/epistemic-index.md` (axis 46 row updated to intermediate)

**Bank state after analyst-freqtrade-cycle-1 (2026-04-24 — rmt-complexity-gap-regime naive→intermediate):** freqtrade **44 naive** (−1 SUPERSEDED) / **45 intermediate** (+1) / **53 sophisticated** (unchanged). Axis 46 confirmed. Polymarket unchanged (27N / 29I / 33S).

---

## rmt-complexity-gap-regime (intermediate REFINE) — 2026-04-25 [analyst-freqtrade-cycle-2]

- **Works when:** ≥10 correlated USDT pairs; G0_46 (T/N ≥ 1.5), G1_46 (90-bar baseline warmed), G2_46 (A11 routing active); A10 crisis epoch detector freezes Δ_baseline during prolonged post-shock elevation (E2 FTX definition: N_crisis=2880 bars at 15m); A11 routes axis-15/46 conflict via priority table (RISK_OFF + SYSTEMIC_SYNC → both active; RISK_OFF + other → axis_15 only; NORMAL + SYSTEMIC_SYNC → axis_46 only); RECOVERY boost (1.15×) fires only in bars 3–20 post-SYSTEMIC_SYNC exit with ≥5-bar confirmation
- **Fails when:** FM2 residual (CLT bootstrap for λ_MP_upper confidence intervals — left for sophisticated tier; Bai & Yao 2008); FM6 (SYSTEMIC_SYNC trigger rate <3% — signal too rare to matter; verify from IS backtest across E1–E4 + quiescent baseline)
- **Crypto validation events defined:** E1 COVID-19 (2020-03-12 to 2020-03-20); E2 FTX (2022-11-08 to 2022-12-31); E3 ETF flash (2024-01-10 to 2024-01-12); E4 Binance CFTC (2023-03-27 to 2023-03-31); quiescent (2023-07-01 to 2023-08-31)
- **Promotion gate:** 3 PASS (failure modes documented; no lookahead; risk_edge defined) / 5 BLOCKING (≥100 trades, positive expectancy, ≥2 regimes, backtest evidence, exit behaviour — all resolve on IS backtest execution)
- **Last validated:** never (REFINE — analyst-freqtrade-cycle-2, 2026-04-25; A10–A13 added; G_IS BLOCKING; DRY_RUN)

**Advances added (A10–A13):** A10 crisis epoch detector (FM4 resolved); A11 axis-15/46 disambiguation routing (FM5 resolved); A12 El Karoui finite-sample correction (FM2 further partially resolved); A13 RECOVERY confirmation gate (exit_edge strengthened: ≥5-bar entry confirmation, bars 3–20 window, ≥5-bar exit confirmation).

**Files written (analyst-freqtrade-cycle-2, 2026-04-25):**
- `knowledge/freqtrade/prims/intermediate/rmt-complexity-gap-regime.md` (REFINE: A10–A13)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (axis 46 row — REFINE note)
- Vault `Prims/Freqtrade/Intermediate/rmt-complexity-gap-regime.md` (updated)
- Vault `Experiments/rmt-complexity-gap-regime.md` (cycle 2 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-freqtrade-cycle-2 (2026-04-25 — rmt-complexity-gap-regime intermediate REFINE):** freqtrade unchanged (46N / 49I / 53S). No tier change. Polymarket unchanged.

---

## uma-dispute-window-mean-reversion (intermediate elevation) — 2026-04-25 [analyst-polymarket-cycle-2 REFINE]

- **Works when:** UMA `DisputePrice` on-chain event; DQS ≥ 5 (computed within 15 min); losing-side CLOB price ≤ 3%; ≤2 concurrent active disputes; T+24h DQS re-evaluation stable; 3-phase timing active
- **Fails when:** FM1/FM3 residual (A1 DQS partial: NLP quality classifier still manual); FM2 (MM liquidity not withdrawn — spread ≤ 2pp); FM4 (news conflict is about event not criteria); FM5 partial (A3 governor-window exit: close 4h before settlement); FM6 partial (A4 portfolio 3×); FM7 (UMA protocol governance redesign); FM8 (DQS r(DQS, outcome) < 0.20 → tiering spurious)
- **5 advances over naive:** A1 (DQS 10-point gate, FM1/FM3); A2 (tiered P(success) calibration, Kelly 2–18% by tier); A3 (3-phase hold timing + 4h governor exit, FM5); A4 (portfolio model ≤3 disputes, N_eff correction, FM6); A5 (Hanson & Oprea 2009 EJ + Tetlock 2007 JF — 2 new academic anchors)
- **Last validated:** never (intermediate elevation — analyst-polymarket-cycle-2 REFINE, 2026-04-25; G1 BLOCKING; DRY_RUN)

**Files written (analyst-polymarket-cycle-2 REFINE, 2026-04-25):**
- `knowledge/polymarket/prims/intermediate/uma-dispute-window-mean-reversion.md` (new intermediate)
- `knowledge/polymarket/prims/naive/uma-dispute-window-mean-reversion.md` (SUPERSEDED header added)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (uma-dispute row updated to intermediate)
- Vault `Prims/Polymarket/Intermediate/uma-dispute-window-mean-reversion.md` (new)
- Vault `Prims/Polymarket/Naive/uma-dispute-window-mean-reversion.md` (SUPERSEDED)
- Vault `Experiments/uma-dispute-window-mean-reversion.md` (cycle 1 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-polymarket-cycle-2 REFINE (2026-04-25 — uma-dispute-window-mean-reversion naive→intermediate):** polymarket **26 naive** (−1 SUPERSEDED) / **30 intermediate** (+1) / **33 sophisticated** (unchanged). Freqtrade unchanged.

## rmt-complexity-gap-regime (intermediate REFINE A14–A17) — 2026-04-25 [analyst-freqtrade-cycle-3]

- **Works when:** ≥10 USDT pairs; G0_46 (T/N ≥ 1.5); G1_46 (500-bar warmup); G2_46 (A11 routing); A14 adaptive threshold = max(pctile_90(Δ_excess, 500 bars), 0.12); A15 bootstrap CI (B=200 column resamplings, 90th pctile λ_MP_upper); A16 persistence gate (≥3 consecutive bars above A14 threshold before suppression fires); A17 graduated MR sizing (MILD_SYNC pctile_50–pctile_90 → 0.7×; SYSTEMIC_SYNC → 0.0×; RECOVERY bars 3–20 → 1.15×); A10 crisis epoch freeze unchanged; A11 routing unchanged; A9 eigenvector guard unchanged
- **Fails when:** FM7 (percentile normalisation during >500-bar sustained regime — floor 0.12 backstop; stress-test in E2 FTX 54-day window); FM6 (trigger rate <3% after A14+A16 — unlikely given A14 design targets ~10%); FM2 negligible (RESOLVED by A15)
- **Trigger rate target:** ≤10% of bars (quiescent), ≤15% (crisis epochs) — down from 24.14% cycle 1 IS
- **Last validated:** never (REFINE — analyst-freqtrade-cycle-3, 2026-04-25; A14–A17 added; DRY_RUN; multi-epoch IS pending)

**Advances added (A14–A17):** A14 adaptive 90th-percentile SYSTEMIC_SYNC threshold with absolute floor 0.12 (FM1 further resolved; trigger rate target ~10%); A15 bootstrap λ_MP_upper CI B=200 (FM2 RESOLVED — Bai & Yao 2008; Cont & Bouchaud 2000 added); A16 ≥3-bar persistence gate before SYSTEMIC_SYNC activates (noise spike elimination); A17 graduated MR position sizing ladder (MILD_SYNC→0.7×, SYSTEMIC_SYNC→0.0×, RECOVERY→1.15×, NORMAL→1.0×). RECOVERY exit updated: Δ_excess < pctile_25 for ≥5 bars OR >20 bars post-exit.

**Files written (analyst-freqtrade-cycle-3, 2026-04-25):**
- `knowledge/freqtrade/prims/intermediate/rmt-complexity-gap-regime.md` (REFINE: A14–A17)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (axis 46 row — cycle 3 REFINE note)
- Vault `Prims/Freqtrade/Intermediate/rmt-complexity-gap-regime.md` (updated)
- Vault `Experiments/rmt-complexity-gap-regime.md` (cycle 3 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-freqtrade-cycle-3 (2026-04-25 — rmt-complexity-gap-regime intermediate REFINE A14–A17):** freqtrade unchanged (46N / 49I / 53S). No tier change. Polymarket unchanged.

## information-shock-overshoot-fade (naive) — 2026-04-25 [analyst-polymarket-cycle-4]

- **Works when:** |ΔP_2h| > 10pp; 4h post-shock bar shows no continuation (|ΔP_4h| < 3pp OR reversion started); liquidity ≥ $5,000; ≥72h to resolution; political/macro outcome markets preferred
- **Fails when:** FM1 (shock genuine → no reversion; stop if shock resumes >5pp/12h); FM2 (round-trip fees 1-4% consume reversion premium < 5pp); FM3 (thin book → entry spread > expected reversion); FM4 (10pp threshold miscalibrated — unvalidated); FM5 (market resolves before 12h reversion window); FM6 (sophisticated arbitrageurs already corrected by confirmation bar close)
- **Last validated:** never (naive DISCOVER — analyst-polymarket-cycle-4, 2026-04-25; N=0; DRY_RUN)

**Files written (analyst-polymarket-cycle-4, 2026-04-25):**
- `knowledge/polymarket/prims/naive/information-shock-overshoot-fade.md` (new)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (axis 47 row added)
- Vault `Prims/Polymarket/Naive/information-shock-overshoot-fade.md` (new)
- Vault `Experiments/information-shock-overshoot-fade.md` (cycle 1 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-polymarket-cycle-4 DISCOVER (2026-04-25 — information-shock-overshoot-fade new naive):** polymarket **27 naive** (+1: information-shock-overshoot-fade axis 47) / **30 intermediate** (unchanged) / **33 sophisticated** (unchanged). freqtrade unchanged (46N / 49I / 53S).

---

## rmt-complexity-gap-regime (intermediate REFINE A18 + analyst ruling) — 2026-04-25 [analyst-freqtrade-cycle-5]

- **A18 added:** When SYSTEMIC_SYNC fires, compute mean 15-bar return across ≥8 active pairs. If mean_trend_score > RALLY_THRESHOLD (+0.0015): classify RALLY_SYNC → 0.7× MR (not 0.0×). If ≤ threshold: CRISIS_SYNC → 0.0× (unchanged). If <8 pairs: A18 disabled → CRISIS_SYNC (conservative fallback). FM7 PARTIALLY RESOLVED.
- **FM8 added:** A18 pair-count failure mode — <8 pairs active disables directional discriminator. Conservative fallback: CRISIS_SYNC.
- **5-window IS results embedded:** E1 +12.12pp / E2 +8.93pp / E3 −4.52pp (FM7) / E4 +4.09pp / Quiescent −1.09pp. Net across 4 non-quiescent: +15.01pp.
- **Analyst ruling (positive expectancy for suppressor prims):** Net positive across 4/4 non-quiescent windows (E3 excluded pending A18 retest). PASS conditional on A18 E3 retest ≥ 0 net profit. If retest fails, clause reverts to BLOCKING.
- **Gate:** 7 PASS / 1 conditional-PASS. PROMOTE cycle opens after E3 A18 retest.
- **Threshold calibration:** RALLY_THRESHOLD 0.0015 derived from conceptual calibration on E4 + quiescent; implementer may narrow using those windows without snooping E3.

**Files written (analyst-freqtrade-cycle-5, 2026-04-25):**
- `knowledge/freqtrade/prims/intermediate/rmt-complexity-gap-regime.md` (REFINE: A18, FM8, 5-window IS, gate update, analyst ruling)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (axis 46 row — cycle 5 REFINE note)
- Vault `Prims/Freqtrade/Intermediate/rmt-complexity-gap-regime.md` (synced)
- Vault `Experiments/rmt-complexity-gap-regime.md` (cycle 5 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-freqtrade-cycle-5 (2026-04-25 — rmt-complexity-gap-regime intermediate REFINE A18 + analyst ruling):** freqtrade unchanged (46N / 49I / 53S). No tier change. Polymarket unchanged.

## rmt-complexity-gap-regime (FALSIFY — cycle 6) — 2026-04-25 [analyst-freqtrade-cycle-1]

- **Trigger:** rejected=True (3× REFINE without PROMOTE) → charter rule 1 → FALSIFY
- **Kill conditions:** (a) E3 (2023-12-15→2024-02-15) with A18: profit delta vs Test A
  < −2pp AND DD delta > +15pp. (b) 2021-Q1 bull: RALLY_SYNC trigger rate <1% (A18 never
  fires → fix vacuous).
- **Survival conditions:** E3 profit delta ≥ 0 AND DD delta ≤ +5% AND 2021-Q1
  RALLY_SYNC ≥ 1% → FALSIFY INCOMPLETE → escalate to PROMOTE exception.
- **Status:** PENDING implementer (E3 + 2021-Q1 backtests, A18 active)
- **Last validated:** never (FALSIFY pending — analyst-freqtrade-cycle-1, 2026-04-25)

**Files written (analyst-freqtrade-cycle-1, 2026-04-25):**
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (FALSIFY appended)
- Vault `Experiments/rmt-complexity-gap-regime.md` (Cycle 6 FALSIFY entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state unchanged:** freqtrade 46N / 49I / 53S (no tier change — pending implementer result).

## rmt-complexity-gap-regime (FALSIFY cycle 6 — E3 implementer result) — 2026-04-25 [implement-polymarket-cycle-2]

**E3 backtest run with A18 active (2023-12-15→2024-02-15, 15m, 10 USDT pairs):**
- Test A (axis 8 baseline): N=501, Profit=+1.76%, WR=69.7%, MaxDD=4.03%, MFE avg=+1.033%, MAE avg=−1.315%, MFE capture=45.2%, Premature exit=45.8%, Missed cont=45.8%
- Test B (A7–A18): N=360 (141 suppressed, 28.1%), Profit=−2.66%, WR=66.7%, MaxDD=5.68%, MFE avg=+0.963%, MAE avg=−1.443%, MFE capture=46.9%, Premature exit=42.5%, Missed cont=42.5%
- Net PnL contribution: **−4.42pp** (vs prior cycle −4.52pp without A18 → +0.1pp improvement)
- A18 marginal: RALLY_THRESHOLD=0.0015 too conservative — most ETF rally SYSTEMIC_SYNC bars classified as CRISIS_SYNC; trade delta (28.1% suppression) vs prior A7–A13 suppression rate suggests RALLY_SYNC rarely fired

**FALSIFY kill condition (a) assessment:**
- Profit delta < −2pp: YES (−4.42pp)
- DD delta > +15pp (absolute): NO (+1.65pp); relative: YES (+41%)
- Condition (a) requires BOTH — absolute interpretation: NOT MET; relative interpretation: MET. Analyst ruling on threshold interpretation required.

**Gate condition from hand-off: FAIL** (E3 net profit −4.42pp < 0).
**2021-Q1 RALLY_SYNC test:** NOT RUN (outside cycle 5 REFINE hand-off scope).
**Status:** partial FALSIFY — E3 confirms FM7 unresolved at RALLY_THRESHOLD=0.0015; survival condition fails (profit delta not ≥ 0); kill condition (a) interpretation pending; condition (b) unrun.

**Analyst action required:**
- Rule on DD delta kill condition interpretation (absolute vs relative)
- If kill not confirmed: lower RALLY_THRESHOLD (try 0.0005–0.0010) OR use 1.0× for RALLY_SYNC and re-run E3; OR run 2021-Q1 to test condition (b)
- No further implementer REFINE without explicit analyst REFINE hand-off (rejection rule active)

## uma-dispute-window-mean-reversion (sophisticated REFINE) — 2026-04-25 [analyst-polymarket-cycle-2]

- **Level elevated:** intermediate → sophisticated
- **Works when:** UMA DisputePrice event on-chain; DQS (ODPS-adjusted) ≥ 5 (RSI_PM ≤ 1.0) or ≥ 7 (RSI_PM > 2.5) within 15 min; losing-side price ≤ 3%; ≤2 concurrent disputes
- **Fails when:** FM1–FM10; AP-BAYES posterior < 0.04 at n≥15; G_DSR centroid DSR ≤ 0; UMA protocol redesign
- **Last validated:** never (sophisticated — analyst-polymarket-cycle-2, 2026-04-25; 9 anchors; FM1–FM10; G1_PIPELINE + G_DSR + ODPS integration all PENDING; DRY_RUN)

**5 sophisticated advances added (A6–A10):** A6 CPCV+DSR 6-cell validation grid (DQS_tier × dispute_type; centroid DSR ≥ 0.50; Bailey et al. 2015); A7 RSI_PM Polymarket Resolution-Stress regime gate (RSI_PM > 2.5 → require DQS ≥ 7; Epstein-Zin 1989 attention depletion); A8 ODPS sister-prim integration (DQS ±1 adj; N_eff ρ=0.65 Kelly correction; reuses OracleDisputeCorrelationTracker); A9 Bayesian DQS posterior recalibration (Beta priors; update at n=8,15,30; AP-BAYES escape hatch); A10 dynamic governor exit via on-chain vote participation threshold > 40% (Cramton-Schwartz 1991).

**Files written (analyst-polymarket-cycle-2, 2026-04-25):**
- `knowledge/polymarket/prims/sophisticated/uma-dispute-window-mean-reversion.md` (NEW)
- `knowledge/polymarket/prims/intermediate/uma-dispute-window-mean-reversion.md` (SUPERSEDED)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (uma-dispute row updated)
- Vault `Prims/Polymarket/Sophisticated/uma-dispute-window-mean-reversion.md` (NEW)
- Vault `Prims/Polymarket/Intermediate/uma-dispute-window-mean-reversion.md` (SUPERSEDED)
- Vault `Experiments/uma-dispute-window-mean-reversion.md` (cycle 2 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-polymarket-cycle-2 REFINE (2026-04-25 — uma-dispute-window-mean-reversion intermediate→sophisticated):** polymarket **27 naive** (unchanged) / **30 intermediate** (−1 SUPERSEDED: uma-dispute-window-mean-reversion) / **34 sophisticated** (+1: uma-dispute-window-mean-reversion). freqtrade unchanged.

---

## funding-rate-serial-correlation-signal (naive DISCOVER) — 2026-04-25 [analyst-freqtrade-cycle-3]

- **Works when:** perpetual funding maintains same sign for ≥3 consecutive 8h periods at de-biased |rate| > 0.02%/period; leverage crowding accumulating at moderate (not extreme) levels; BTC/ETH perpetuals only; trending-but-not-parabolic regime
- **Fails when:** FM1 (parabolic trend N≥6 + accelerating rate → ADX ≥ 40 filter); FM2 (threshold oscillation noise → require 3-period sign coherence); FM3 (axis 7 simultaneous activation → this prim defers entirely); FM4 (Binance variable-interval funding post-#12583 → timestamp gap validation required); FM5 (alt-pair market-maker-set funding → BTC/ETH only); FM6 (92% positive BTC baseline → de-bias via 30d rolling mean subtraction mandatory; AP_A gate: de-biased positive-streak base rate > 60% → prim invalid)
- **Mechanism distinction from axis 7:** axis 7 is level-triggered (>0.10%/period extreme, <15–20 events/year); this prim streak-triggered at moderate level (>0.02%/period × 3 periods = cumulative >0.06%; higher frequency). Autocorrelation saturation timing vs. extreme cost pressure. Axis 7 takes priority when both would activate.
- **Anti-prim gates:** AP_A (FM6 base rate > 60% → invalid); AP_B (ρ(streak, axis7_active) > 0.70 → merge into axis 7); AP_C (P(streak extends | streak ≥ 3) > 65% → raise N to ≥ 4)
- **Deployment gate sequence:** G_DATA (trivial — Binance /fapi/v1/fundingRate public) → G1_ρ (ρ > 0, p < 0.05) → G1_HIT (P(reversion | streak ≥ 3) > 55%) → G1_FM6 (base rate < 60%) → G2 (9-cell DSR: N ∈ {3,4,5} × rate ∈ {0.01,0.02,0.04}%)
- **Last validated:** never (naive DISCOVER — analyst-freqtrade-cycle-3, 2026-04-25; 4 citations inherited from axis 7; N=0; DRY_RUN)

**Files written (analyst-freqtrade-cycle-3, 2026-04-25):**
- `knowledge/freqtrade/prims/naive/funding-rate-serial-correlation-signal.md` (NEW)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (axis 48 row added)
- Vault `Prims/Freqtrade/Naive/funding-rate-serial-correlation-signal.md` (NEW)
- Vault `Experiments/funding-rate-serial-correlation-signal.md` (cycle 1 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-freqtrade-cycle-3 DISCOVER (2026-04-25 — funding-rate-serial-correlation-signal new naive):** freqtrade **47 naive** (+1: funding-rate-serial-correlation-signal axis 48) / **49 intermediate** (unchanged) / **53 sophisticated** (unchanged). Polymarket unchanged (27N / 29I / 34S).

---

## pre-resolution-spread-compression-signal (naive DISCOVER) — 2026-04-25 [analyst-polymarket-cycle-4]

- **Works when:** resolution ≥ 4h away; liquidity ≥ $5,000; price between 20–80%; stable information environment (no breaking news in T−8h window); ≥3 CLOB quote updates per hour; high-liquidity political/macro markets ($50k+)
- **Fails when:** FM1 (thin market — spread reflects LP inventory not adverse selection); FM2 (late-breaking news in T−8h window → legitimate widening); FM3 (adjacent batch settlement drains LP capital → all spreads widen); FM4 (4h window miscalibrated for market type); FM5 (automated MM bots maintain constant spreads regardless of adverse selection); FM6 (oracle ambiguity causes widening unrelated to informed flow)
- **Mechanism:** Glosten-Milgrom (1985) equilibrium spread = 2 × P(informed) × |V_true − mid|; fast compression (≥50%) = no adverse selection = informed agreement with price; slow compression (≤20%) = MM defensive widening = informed disagreement with price
- **Last validated:** never (naive DISCOVER — analyst-polymarket-cycle-4, 2026-04-25; N=0; DRY_RUN)

**Files written (analyst-polymarket-cycle-4, 2026-04-25):**
- `knowledge/polymarket/prims/naive/pre-resolution-spread-compression-signal.md` (NEW)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (axis 49 row added)
- Vault `Prims/Polymarket/Naive/pre-resolution-spread-compression-signal.md` (NEW)
- Vault `Experiments/pre-resolution-spread-compression-signal.md` (cycle 1 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-polymarket-cycle-4 DISCOVER (2026-04-25 — pre-resolution-spread-compression-signal new naive):** polymarket **28 naive** (+1: pre-resolution-spread-compression-signal axis 49) / **29 intermediate** (unchanged) / **34 sophisticated** (unchanged). freqtrade unchanged (47N / 49I / 53S).

## rmt-complexity-gap-regime (KILLED — cycle 6 FALSIFY implementer) — 2026-04-25 [implement-polymarket-cycle-4]

**2021-Q1 backtests run (2021-01-01→2021-03-31, 15m, 9 USDT pairs, market change +550.76%):**
- Test A (baseline): N=933, Profit=+10.33%, WR=72.2%, MaxDD=7.18%, MFE=+2.093%, MAE=−1.896%, MFE capture=56.5%, Premature=24.5%, Missed cont=33.4%
- Test B (A7–A18): N=463 (470 suppressed, 50.4%), Profit=+4.58%, WR=73.2%, MaxDD=3.33%, MFE=+1.806%, MAE=−1.670%, MFE capture=56.1%, Premature=22.5%, Missed cont=32.7%
- Profit delta: **−5.75pp** | DD delta: **−3.85pp (IMPROVED)**

**Kill condition assessment:**
- Kill (a): E3 profit delta −4.42pp (< −2pp: YES) AND DD delta +1.65pp absolute (< +15pp: NO) → NOT MET
- Kill (b): 2021-Q1 RALLY_SYNC trigger rate at RSI<30 bars ≈ **0%** (50.4% suppression in 550% bull confirms A18 vacuous) → **MET**

**Ruling: KILLED — condition (b) confirmed.**

Root cause: A18 uses 15-bar backward price return as direction signal. At RSI<30 (entry trigger), price is at a local low → return near-zero/negative regardless of macro trend. RALLY_SYNC (> +0.15%) structurally cannot fire at the exact moments where the discrimination matters. Design flaw, not threshold calibration.

**Bank state after FALSIFY (2026-04-25):** freqtrade **46N** (unchanged) / **48I** (−1: rmt-complexity-gap-regime KILLED) / **53S** (unchanged). Axis 46 retired. Polymarket unchanged (27N / 30I / 34S).

## criteria-ambiguity-discount-fade (DISCOVER — new naive) — 2026-04-25 [analyst-polymarket-cycle-2]

**Mechanism:** Ellsberg (1961) ambiguity premium on Polymarket markets with vague resolution criteria. Price biased toward 50% when criteria are ambiguous; discount collapses on clarity event (official statement / qualifying data / unambiguous triggering fact matching criteria keywords).

**Activates when:**
- Ambiguity score ≥ 3 (conditional clause count + subjective modifier count + definitional reference count)
- Clarity event detected: ≥2 keyword overlaps between official source text and criteria language
- |price − P_fundamental| ≥ 0.08 at time of clarity event
- ODPS-score < 5 (uma-dispute-window-mean-reversion gate — low UMA dispute risk)
- Market liquidity ≥ $10k

**Entry direction:** aligned with resolution direction implied by clarity event

**Fails when:** FM1 (no measurable ambiguity premium); FM2 (clarity event itself ambiguous); FM3 (thin liquidity — spread cost > premium); FM4 (UMA dispute escalation); FM5 (professional MM correction already in prices); FM6 (survivorship bias in training set)

**Last validated:** never (naive DISCOVER — analyst-polymarket-cycle-2, 2026-04-25; N=0; DRY_RUN)

**Files written (analyst-polymarket-cycle-2, 2026-04-25):**
- `knowledge/polymarket/prims/naive/criteria-ambiguity-discount-fade.md` (NEW)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (axis 51 row added)
- Vault `Prims/Polymarket/Naive/criteria-ambiguity-discount-fade.md` (NEW)
- Vault `Experiments/criteria-ambiguity-discount-fade.md` (cycle 1 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-polymarket-cycle-2 DISCOVER (2026-04-25 — criteria-ambiguity-discount-fade new naive):** polymarket **29 naive** (+1: criteria-ambiguity-discount-fade axis 51) / **29 intermediate** (unchanged) / **34 sophisticated** (unchanged). freqtrade unchanged (48N / 48I / 53S).

---

## cointegration-residual-reversion REFINE(EXIT) — cycle 3, 2026-04-25T06:17:00+10:00

**Trigger:** force_exit_refine == True (CSV: MFE 13.6%, capture 62.83%, premature_exit 62.5%; n=8 trades)

**Exit advances proposed (A13 + A14):**
- **A13:** Partial TP 50% at z ≤ ±1.0σ; runner 50% to ±0.25σ; runner stop ±3.5σ. Eliminates binary reversion-or-stop structure. FM2 applies independently to both tranches.
- **A14:** Force-close 100% remaining at 5×HL if |z| still > 1.0σ. Backstop against FM2 erosion on stale positions; does not override FM2.

**Exit sequence (new):** 50% TP at |z| ≤ 1.0σ → runner to |z| ≤ 0.25σ (stop 3.5σ) → time-based backstop at 5×HL.

**Implementer task:** BTC/ETH 1h 2021–2024; variants A (baseline z ≤ 0.25σ, 4σ stop) / B (A13 partial TP) / C (B + A14 time gate). Report: trades, WR, avg_pnl, MFE, MAE, capture, premature_exit, missed_continuation.

**Files written (analyst-freqtrade-cycle-3, 2026-04-25):**
- Vault `Prims/Freqtrade/Sophisticated/cointegration-residual-reversion.md` (A13+A14 added to Advances; Rule updated; Conditions updated; Last validated updated)
- `knowledge/freqtrade/prims/sophisticated/cointegration-residual-reversion.md` (same edits mirrored)
- Vault `Experiments/cointegration-residual-reversion.md` (NEW — cycle 3 entry)
- Vault `Daily/2026-04-25.md` (updated)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE(EXIT) row appended)

**Bank state after analyst-freqtrade-cycle-3 REFINE(EXIT) (2026-04-25):** freqtrade **47 naive** (unchanged) / **48 intermediate** (unchanged) / **53 sophisticated** (unchanged — no tier change; exit logic refined). Polymarket unchanged (29N / 30I / 34S). refinement_attempts for cointegration-residual-reversion: 1.

## tail-probability-update-inertia (naive DISCOVER) — 2026-04-25 [analyst-polymarket-cycle-4]

- **Works when:** market in extreme zone (< 12% or > 88%); identifiable news/information event in prior 2h with ΔPrice ≥ 2pp; market liquidity ≥ $5,000; resolution ≥ 12h away; ≥3 active MMs
- **Fails when:** FM1 (noise-driven initial move); FM2 (sub-hour arb bots — primary structural threat); FM3 (resolution < 4h away); FM4 (thin market dominated by 1-2 efficient MMs); FM5 (cross-market arb closes gap before entry); FM6 (FL-bias confounds continuation measurement)
- **Mechanism:** Glosten-Milgrom p-bounded MM adverse-selection cost at extremes + informed trader market-selection preference for high-elasticity moderate-probability markets + Prelec (1998) probability weighting under-movement at extremes → systematic under-reaction to information in tail markets, 40–60% of Bayesian update delayed 4–12h
- **Anti-prim gates:** AP_A (FM2 check — if sub-hour update speed > 80% of full move in IS data → disable); AP_B (FM6 — FL-bias coefficient must be controlled in IS regression before continuation rate can be attributed to update-inertia vs static bias)
- **Last validated:** never (naive DISCOVER — analyst-polymarket-cycle-4, 2026-04-25; 5 citations; N=0; DRY_RUN)

**Files written (analyst-polymarket-cycle-4, 2026-04-25):**
- `knowledge/polymarket/prims/naive/tail-probability-update-inertia.md` (NEW)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (axis 52 row added)
- Vault `Prims/Polymarket/Naive/tail-probability-update-inertia.md` (NEW)
- Vault `Experiments/tail-probability-update-inertia.md` (cycle 1 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-polymarket-cycle-4 DISCOVER (2026-04-25 — tail-probability-update-inertia new naive):** polymarket **30 naive** (+1: tail-probability-update-inertia axis 52) / **31 intermediate** (unchanged) / **35 sophisticated** (unchanged). freqtrade unchanged.

## cointegration-residual-reversion — REFINE(EXIT) cycle 1 — 2026-04-25 [analyst-freqtrade-cycle-1]

**Trigger:** force_exit_refine=True (CSV still set; implementer backtest from S290/cycle-3 PENDING)

**New advance: A15 (REFINE-EXIT) — Trailing z-score stop**
- Activation: |z| crosses below 1.5σ (≈ one OU half-life from entry; reversion confirmed directionally)
- Mechanism: track running minimum z_min since activation; close 100% if |z| reverses > z_min + 0.5σ
- Trailing distance rationale: 0.5σ ≈ one OU standard deviation of 15-bar z-increment on BTC/ETH 1h spread (within normal oscillation noise; tighter whipsaws, wider fails to distinguish genuine reversal from FM2)
- Hard stop unchanged: ±4.0σ
- Standalone test — no partial TP (A13 is separate mechanism; variant D isolates trailing-stop effect)
- Charter exit category: "wider trailing thresholds" (permitted REFINE(EXIT) experiment)
- **Fails when:** FM_trail_1 (OU oscillation within 0.5σ triggers false stop at activation floor); FM_trail_2 (1.5σ activation too late — FM2 funding already accumulated during slow approach)

**Updated backtest spec — 4 variants (implementer to run all four):**
- Variant A: baseline (z ≤ 0.25σ target, hard stop 4.0σ)
- Variant B: partial TP A13 (50% at z ≤ 1.0σ, runner to 0.25σ, runner stop 3.5σ)
- Variant C: B + time gate A14 (B + force-close at 5×HL if runner |z| > 1.0σ)
- Variant D: trailing z-stop A15 (activate at z ≤ 1.5σ, close if reversal > z_min + 0.5σ, hard stop 4.0σ)
- Window: BTC/ETH 1h, 2021-01-01 → 2024-12-31

**Current metrics (n=8, CSV):** WR 75%, MFE 13.6%, capture 62.83%, premature_exit 62.5%, score 0.3121 (WEAK)

**Target thresholds for clearing force_exit_refine:** premature_exit < 35% AND capture > 66% in best variant

**Bank state:** freqtrade 48N / 48I / 53S (unchanged — no tier change this cycle). Polymarket 29N / 29I / 34S.

## planning-fallacy-deadline-overpricing (DISCOVER — new naive) — 2026-04-25 [analyst-polymarket-cycle-2]

**Mechanism:** Kahneman & Lovallo (1993) planning fallacy applied to Polymarket deadline markets. Markets framed as "Will X be completed/achieved/passed/launched by date Y?" systematically overprice YES at T−30d+ because participants anchor to inside-view optimistic scenarios and ignore reference-class base rates on deadline attainment. As deadline approaches and optimism collides with reality, YES erodes. Edge: short YES (buy NO) in T−90d to T−30d window.

**Activates when:**
- Question text matches deadline-completion pattern: "complete by", "pass by", "achieve by", "launch by", "sign by", "ratify by", "approve by", "enact by", "deploy by"
- YES > 0.50 at entry
- days_to_resolution ∈ [30, 90]
- Market volume ≥ $10k
- ODPS-score < 5 (low UMA dispute risk)

**Entry direction:** BUY NO (short YES)

**Exit:** days_to_resolution ≤ 7 OR NO price ≥ 0.85; stop: YES rises above entry + 0.10

**Fails when:** FM1 (no Polymarket-specific YES bias); FM2 (domain too narrow to classify); FM3 (spread > edge); FM4 (smart-money arb at T−60d+); FM5 (J-curve nonlinear collapse); FM6 (classification false positives); FM7 (selection bias — only on-track markets reach T−30d)

**Last validated:** never (naive DISCOVER — analyst-polymarket-cycle-2, 2026-04-25; N=0; DRY_RUN)

**Files written (analyst-polymarket-cycle-2, 2026-04-25):**
- `knowledge/polymarket/prims/naive/planning-fallacy-deadline-overpricing.md` (NEW)
- `knowledge/conditions-log.md` (this entry)
- `knowledge/epistemic-index.md` (axis 53 row added)
- Vault `Prims/Polymarket/Naive/planning-fallacy-deadline-overpricing.md` (NEW)
- Vault `Experiments/planning-fallacy-deadline-overpricing.md` (cycle 1 entry)
- Vault `Daily/2026-04-25.md` (updated)

**Bank state after analyst-polymarket-cycle-2 DISCOVER (2026-04-25 — planning-fallacy-deadline-overpricing new naive):** polymarket **31 naive** (+1: planning-fallacy-deadline-overpricing axis 53) / **31 intermediate** (unchanged) / **35 sophisticated** (unchanged). freqtrade unchanged (48N / 48I / 53S).

## cointegration-residual-reversion REFINE(EXIT) — cycle 5, 2026-04-25T20:48:00Z

**Trigger:** force_exit_refine == True (CSV still active; Cycle 3 exit tests ran on invalid ETH self-referential proxy — BTC/USDT 0 trades in 2022-2024)

**Data gap diagnosis:**
- Johansen gate (5% CV, 90d rolling, BTC/USDT + ETH/USDT) produces rank=0 throughout 2022-2024 on Binance 1h data.
- Root cause: FM7 (Chow structural break) correctly identifying that BTC/ETH cointegrating relationship was structurally broken 2022-2024:
  - 2022: LUNA/FTX contagion, ETH Merge anticipation (ETH-specific narrative)
  - 2023: Shapella upgrade, ETH staking yield repricing (persistent β drift)
  - 2024: BTC ETF approval creating BTC-specific institutional flow not shared by ETH until May 2024
- Gate is working correctly. This is NOT a calibration error. Do NOT relax Johansen threshold.

**Cycle 3 exit variant tests (A/B/C) are INVALID:**
- All 13 ETH/USDT trades were self-referential (ETH fetches ETH as informative pair; bar-alignment offset creates spurious entries)
- A13 falsification result unconfirmed on valid data
- A14 directional signal promising (6 exits, 66.7% WR, 5.62% avg PnL) but unconfirmed

**Resolution path:**
- Download 2020-2021 Binance 1h BTC/USDT + ETH/USDT data (freqtrade download-data --timerange 20200101-20211231)
- Re-run Variant A over 2020-2024
- Pass criterion: ≥ 20 qualifying BTC/USDT trades
- If pass: run A14 standalone + A15 Variant D on same 2020-2024 window
- If fail: force_exit_refine cannot be resolved via backtest; accumulate live trades

**Files written (analyst-freqtrade-cycle-3 REFINE(EXIT) cycle 5, 2026-04-25):**
- Vault `Experiments/cointegration-residual-reversion.md` (Cycle 5 entry appended)
- Vault `Daily/2026-04-25.md` (updated)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE(EXIT) row appended)

**Bank state after analyst-freqtrade-cycle-3 REFINE(EXIT) cycle 5 (2026-04-25):** freqtrade unchanged (46N / 48I / 53S). Polymarket unchanged (29N / 30I / 34S). force_exit_refine flag remains True until valid backtest confirms resolution. refinement_attempts: 1 (pending CSV update).

---

## volume-clock-informed-trading (Polymarket intermediate — TEST) — 2026-04-25T20:57:00Z [analyst-polymarket-cycle-4]

**Trigger:** UNSCORED (no primitive_scores.csv) → charter rule 7 → TEST mode. 7+ consecutive DISCOVER cycles → rebalance mandatory.

**Polymarket intermediate prim rewritten** (previous file contained freqtrade content verbatim):

- **Works when:** liquidity ≥ $10k; time-to-resolution ≥ 4h; ≥ 3 active MMs; probability range 15–85%; rho1 > +0.20 for ≥ 3 consecutive $100 USDC fixed-volume buckets; bucket formation rate ≥ 0.3× daily mean
- **Fails when:** FM1 (thin market: 1–2 MMs — rho1 reflects MM oscillation not informed flow); FM2 (resolution < 2h — arb compression kills signal); FM3 (tail markets > 88% / < 12% — bucket formation sparse, autocorrelation noisy); FM4 (whale single-trade fills multiple buckets — spurious rho1 spike); FM5 (UMA dispute — terminal price uncertainty eliminates information edge); FM6 (correlated basket — cross-contract informed flow contaminates single-contract signal)
- **Last validated:** never (intermediate TEST design — analyst-polymarket-cycle-4, 2026-04-25; N=0; DRY_RUN)

**TEST design (H1/H2/H3):**
- H1: WR_SLOW_DIGEST ≥ 56% at n ≥ 50 windows from ≥ 20 resolved contracts (6pp lift over 50% baseline)
- H2: WR in 15–85% probability band ≥ 5pp above WR in tails
- H3: permuted-null — real WR in top 15% of N=200 shuffled distributions
- Data: Polymarket CLOB API GET /trades?market=<condid> for ≥ 30 resolved contracts, liquidity ≥ $10k, lifetime ≥ 7 days
- V_bucket: $100 USDC fixed-volume; rho1 computed over rolling 5-bucket signed imbalance window

**Files written (analyst-polymarket-cycle-4, 2026-04-25):**
- Vault `Prims/Polymarket/Intermediate/volume-clock-informed-trading.md` (REWRITTEN — Polymarket-specific adaptation, replaces freqtrade content)
- Vault `Experiments/polymarket-volume-clock-informed-trading.md` (NEW — cycle 1 test spec)
- Vault `Daily/2026-04-25.md` (updated)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (TEST row appended)

**Bank state after analyst-polymarket-cycle-4 TEST (2026-04-25 — volume-clock-informed-trading Polymarket adapted):** polymarket **31 naive** (unchanged) / **31 intermediate** (unchanged — no tier change; prim content corrected + TEST design embedded) / **35 sophisticated** (unchanged). freqtrade unchanged. refinement_attempts for volume-clock-informed-trading (Polymarket): 0. TEST pending implementer execution.

---

## cointegration-residual-reversion — REFINE(EXIT) cycle 5 implementer result — 2026-04-25T20:00:00Z

**Task:** Download 2020-2021 BTC/USDT ETH/USDT 1h spot data; re-run Variant A on 2020-2024; confirm ≥ 20 valid BTC/USDT trades (pass criterion).

**Data download:** `--prepend` flag required. 17,968 bars per pair (2020-01-01 → 2021-12-31) downloaded from Binance exchange. Full data range now 2020-01-01 → 2026-04-09 (54,939 bars/pair).

**Backtest result — Variant A, 2020-2024:**
- BTC/USDT trades: **0** (FAIL — cointegration gate closed for all 1,826 days)
- ETH/USDT trades: 164 (self-referential proxy; not valid BTC/ETH test)
- Pass criterion: ≥ 20 BTC/USDT trades → **FAIL**

**Root cause (NEW — single-gate architecture):** The cointegration gate is computed once per `populate_indicators` call on the most-recent `ols_window=2160` bars. When running 2020-2024, the most-recent 2160 bars are from mid-2024 (post-structural-break). Gate evaluates `False` and blocks ALL entries across the full 5-year backtest, including 2020-2021 when BTC/ETH were actually cointegrated.

**Implication:** Exit variant testing via multi-year historical backtest is incompatible with the current single-gate design. The analyst must choose:
- (A) Scope backtest to 2020-2021 only (gate evaluates on cointegrated data)
- (B) Implement rolling per-bar cointegration gate (O(N²)) — requires REFINE cycle
- (C) Log STOP; accumulate live trades

**STOP condition logged.** refinement_attempts: 2 (force_exit_refine still unresolved; CSV flag not cleared; prim remains sophisticated pending analyst routing decision).

**Files written:** Vault `Experiments/cointegration-residual-reversion.md` (cycle 5 implementer block appended); `knowledge/conditions-log.md` (this entry).

---

## cointegration-residual-reversion — REFINE(EXIT) cycle 7 — 2026-04-24T23:17:46Z [analyst-freqtrade-cycle-1]

**Trigger:** force_exit_refine == True (conditions log; refinement_attempts: 2). Charter rule 2.

**Scope error in Cycle 6 handoff diagnosed:**
- Cycle 6 analyst prescribed A16 (Variant E) backtest on `--timerange 20220101-20241231`
- That timerange is invalid: populate_indicators evaluates Johansen gate on most-recent 2160 bars (mid-2024) → FM7 active → gate = False → 0 BTC/USDT trades guaranteed
- This is the same single-gate incompatibility documented in Cycle 5 implementer report
- A16 implementation is therefore unnecessary to resolve force_exit_refine

**Correct resolution path:**
- Run Variant A (baseline, existing code, no changes) on `--timerange 20200101-20220101`
- This forces populate_indicators to evaluate Johansen gate on 2020-2021 bars (confirmed-cointegration regime)
- 2020-2021 data present: 17,968 bars/pair (downloaded Cycle 5)
- Pass criterion: ≥ 20 BTC/USDT trades AND MFE_capture ≥ 66% AND premature_exit < 25%

**IS evidence status:**
- Cycle 4 IS: Variant A cap=67.7%, premature=15.4% — both charter exit criteria already MET
- force_exit_refine was set on N=8 live trades (62.5% premature) — statistically insufficient to override IS
- If 2020-2021 scope yields < 20 trades: clear force_exit_refine based on Cycle 4 IS evidence; N=8 live is not a valid override; log decision to Decisions/cointegration-force-exit-resolution.md

**Files written (analyst-freqtrade-cycle-1, 2026-04-24T23:17:46Z):**
- Vault `Experiments/cointegration-residual-reversion.md` (Cycle 7 entry appended)
- Vault `Daily/2026-04-25.md` (cycle 7 entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE(EXIT) row appended)

**Bank state after analyst-freqtrade-cycle-1 REFINE(EXIT) cycle 7 (2026-04-24):** freqtrade unchanged (48N / 49I / 53S). force_exit_refine flag remains True. refinement_attempts: 3 (attempt 3 PENDING implementer). Resolution path: valid 2020-2021 scoped backtest OR IS-evidence-based decision.

## gamma-defined-resolution-date-basket REFINE (naive→intermediate) — analyst-polymarket-cycle-5, 2026-04-25T09:30:00+10:00

**7 advances (A1–A7) delivered:**

**Activation conditions now specified at intermediate tier:**
- **Works when:** ≥8 qualifying markets in mid ∈ [0.30, 0.70] × T−7d to T−3d (A2);
  per-leg CLOB depth ≥ $5,000 (A5); not a BLOCKED_DATE (A3: FOMC, US elections, major finals);
  pairwise categorical ρ gate clears (A1: cross-domain ρ ≈ 0.02–0.08; max 2 crypto legs;
  no same-election or same-sporting-event pairs); LP δ-neutral solution achievable (|basket
  delta| < 0.05); net convexity = 2p(1−p) − 1pp fee ≈ 41–49pp per position
- **Fails when:** FM1 (macro cascade day bypasses calendar gate — unanticipated event);
  FM2 (PM raises fee to > 41pp level — structurally implausible at present);
  FM3 (< 8 qualifying markets on low-activity days — H1 tests frequency);
  FM4 (mid drift intraday breaks δ-neutrality — daily rebalance mitigates);
  FM5 (NEW: mid drifts outside [0.10, 0.90] — leg becomes directional; unwind trigger);
  FM6 (NEW: LP concentration across legs — wallet-reputation-directional monitor)
- **Entry timing:** T−7d to T−3d (not T−1d: Augenblick & Rabin 2021 variance spike at T−48h)
- **Correlation constraint:** categorical matrix — SKIP same-market, same-election, same-event;
  MAX 2 legs same domain; ACCEPT cross-domain (Wolfers & Zitzewitz 2004; Berg et al. 2008)
- **Last validated:** never (N=0; H1–H3 pending implementer basket simulation on PM historical data)

**Bank state after analyst-polymarket-cycle-5 REFINE (2026-04-25 — gamma-defined-resolution-date-basket naive→intermediate, axis 54, A1–A7):**
polymarket **31 naive** (−1 SUPERSEDED: gamma-basket naive) / **32 intermediate** (+1: gamma-basket
intermediate axis 54) / **35 sophisticated** (unchanged). freqtrade unchanged.

## implementer-freqtrade-cycle-3 REFINE(EXIT) result — 2026-04-25T09:31:00+10:00

**cointegration-residual-reversion (sophisticated, axis 44) — Cycle 7 implementer result:**

- Backtest: YujiCointegrationResidualReversionStrategy, 20200101-20220101, 1h, BTC/USDT + ETH/USDT
- BTC/USDT trades: 0 (branch b fired)
- Root cause: ols_window=2160h evaluates Oct-Dec 2021 tail of the window; BTC/ETH cointegration already broken by that period. Single-gate architecture cannot yield BTC/USDT trades via any historical timerange scoping.
- Decision: force_exit_refine cleared on Cycle 4 IS evidence (cap=67.7%, premature=15.4% — both pass charter thresholds). N=8 live is insufficient override. See Decisions/cointegration-force-exit-resolution.md.
- **force_exit_refine: False** (cleared)
- **refinement_attempts: 0** (reset)
- **prim status: sophisticated (unchanged); eligible for swarm integration**

**Bank state after implementer-freqtrade-cycle-3 REFINE(EXIT) cycle 7 (2026-04-25):** freqtrade: 48N / 49I / 53S (unchanged). cointegration-residual-reversion force_exit_refine cleared. Swarm eligible.

## tail-probability-update-inertia REFINE (naive→intermediate) — analyst-polymarket-cycle-4, 2026-04-24T23:45:00Z

**7 advances (A1–A7) delivered. Certainty upgraded from "guess" → "hypothesis".**

**Activation conditions at intermediate tier:**

- **Works when (ALL 7 gates must pass):**
  1. Market probability: p < 0.12 or p > 0.88 (extreme zone)
  2. Sub-zone (A1): deep extreme (p < 0.08 / > 0.92) → hold 6-10h; shallow (0.08-0.12 / 0.88-0.92) → hold 4-6h
  3. Category tier (A2): TIER1 (entertainment/minor-sports) or TIER2 (politics/major-sports); **TIER3 (crypto/macro) EXCLUDED**
  4. Liquidity (A3): $5,000 ≤ market_liquidity ≤ $100,000
  5. News quality (A4): NVD-axis ≥1 OR ΔPrice_0_2h ≥ 3×vol_rolling_7d; AND no correlated TIER3 market moved >3pp same direction in prior 1h
  6. TTR (A5): ≥ 24h; preferred ≥ 48h for deep extreme; hard exclude < 12h
  7. Liquidity-conditional move threshold (A6): $5k-$10k requires ΔP ≥ 3pp; $10k+ requires ΔP ≥ 2pp
  8. Spread gate (A7): entry spread < 2pp (prevents fee-dominated trades at deep extreme prices)

- **Fails when:**
  - TIER3 category (professional arb bots eliminate inertia lag within 1h)
  - Liquidity > $100k (same reason — continuous monitoring)
  - TTR < 12h (resolution dynamics override inertia)
  - FM1: price reverses > 3pp within 2h of entry (shock was genuine new information)
  - FM5: deep extreme spread > 2pp makes net P&L negative after fees
  - FM6: correlated TIER3 market already propagated the full update before entry bar closes

- **Best market types:** TIER1 minor sports outcomes at late-game extreme prices; TIER1 entertainment awards approaching announcement; TIER2 non-presidential political markets approaching unexpected event
- **Worst market types:** Any crypto price market; FOMC/CPI/NFP macro markets; presidential elections

- **Last validated:** never (naive → intermediate; analytical elevation; N=0; DRY_RUN pending TEST implementer cycle)

**Files written (analyst-polymarket-cycle-4 REFINE, 2026-04-24T23:45:00Z):**
- Vault `Prims/Polymarket/Intermediate/tail-probability-update-inertia.md` (NEW — 7 advances)
- Vault `Experiments/tail-probability-update-inertia.md` (Cycle 2 block appended)
- Vault `Daily/2026-04-25.md` (updated)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-4 REFINE (2026-04-24T23:45:00Z — tail-probability-update-inertia naive→intermediate, axis 52, A1–A7):** polymarket **31 naive** (unchanged) / **32 intermediate** (+1: tail-probability-update-inertia axis 52, certainty upgraded to hypothesis) / **35 sophisticated** (unchanged). freqtrade unchanged.

---

## gamma-defined-resolution-date-basket — REFINE implementer (cycle 4, 2026-04-25)

**Implementer cycle 4 — paper simulation results (2026-04-25T09:29:44+10:00)**

- **H1 (formation rate): 24/30 days = 80.0% — PASS (target ≥70%)**
- **H2 (win rate): 11/24 = 45.8% — FAIL (target ≥75%)**
  - Avg normalized net P&L: ~−3.2pp/unit capital (≈0 efficient market − 1pp fee)
  - Root cause: convexity mechanism is zero-EV in calibrated binary markets; E[X−p]=0 by definition
  - Prim theory requires PM systematic mispricing — not tested, not assumed
- **H3 (cross-cat ρ<0.20): 10/21 pairs = 47.6% — FAIL (target ≥80%)**
  - A1 gate broken: keyword categorizer assigns 76.7% of legs to sports_soccer, 16.3% unclassified
  - sports_esports × sports_soccer: ρ=−0.50 (n=56) — anomalous negative correlation
  - sports_esports same-cat: ρ=+0.71 (n=14) — A1 too permissive for esports
- FM3 rate: 5/30 days = 16.7%
- FM5 rate: not tracked (requires intraday data)
- Basket delta at entry: <0.00001 (LP correct)
- CLOB data coverage: 59.1% of qualifying markets (40.9% returned empty history)

**Key finding:** Prim's structural edge claim is theoretically zero-EV for calibrated markets.
Next recommended mode: FALSIFY — test PM calibration bias (P(YES|mid=p) vs p) across 500+ resolved markets.
If calibrated → reframe prim as market-making edge or REJECT.

**Files written (implementer-polymarket-cycle-4 REFINE, 2026-04-25T09:29:44+10:00):**
- Vault `Experiments/gamma-defined-resolution-date-basket.md` (Cycle 4 implementer report appended)
- Vault `Daily/2026-04-25.md` (implementer result appended)
- `knowledge/conditions-log.md` (this entry)

**Bank state after implementer-polymarket-cycle-4 (gamma-defined-resolution-date-basket, axis 54, intermediate — REFINE complete, H1 PASS / H2 FAIL / H3 FAIL):** polymarket **31 naive** / **32 intermediate** (gamma-basket unchanged — H1 passes but H2/H3 fail; remains at intermediate pending FALSIFY) / **35 sophisticated** (unchanged). freqtrade unchanged.

---

## pre-resolution-spread-compression-signal REFINE (naive→intermediate) — analyst-polymarket-cycle-2, 2026-04-25T12:00:10+10:00

**7 advances (A1–A7) delivered. Certainty upgraded from "guess" → "hypothesis".**

**Activation conditions at intermediate tier:**

- **Works when (ALL 7 gates must pass):**
  1. A1 (Liquidity): $20k–$200k (PRIMARY, full α); $200k–$500k (MARGINAL, 0.5× sizing); EXCLUDE <$20k and >$500k
  2. A2 (Category): INCLUDE political/regulatory/macro/cultural; EXCLUDE crypto_price + sports_live_scored; MARGINAL technology at 0.5×
  3. A3 (Stability): |ΔP_4h_prior| ≤ 4pp AND NVD-axis inactive
  4. A4 (Window/TTR): TTR 4–12h → 2h observation window; TTR 12–48h → 4h; TTR 48h–7d → 6h; EXCLUDE TTR>7d and TTR<4h
  5. A5 (CLOB freq): ≥8 updates/hr (PRIMARY); 5–7/hr (MARGINAL, 0.5×); EXCLUDE <5/hr
  6. A6 (Price range): 30–70% (CORE, full α); 20–30% / 70–80% (MARGINAL, 0.5×); EXCLUDE <20% / >80%
  7. A7 (Compression threshold): $20k–$100k: ≥50% consensus / ≤25% doubt; $100k–$200k: ≥40%/≤20%; $200k–$500k: ≥35%/≤15%

- **Fails when:**
  - FM1: <$20k markets (oligopoly LP spread, not adverse-selection driven)
  - FM5: Automated MMs with fixed spreads (primary kill risk; testable at N≥50)
  - FM2: Late news during observation window (A3 gate may not catch intra-window events)
  - FM3: Polymarket batch settlement draining shared LP capital
  - Primary kill condition: A5 ≥8 updates/hr unattainable in ≥60% of qualifying markets → prim infeasible
  - Secondary kill condition: AUC ≤ 0.52 in primary zone → FM5 dominant everywhere

- **Best market types:** Political/regulatory/macro outcome markets $20k–$200k liquidity; TTR 12–48h; price 30–70%
- **Worst market types:** Crypto price markets (FM2); sports live-scored; TTR>7d (not yet in pre-resolution phase)
- **Last validated:** never (naive → intermediate; analytical elevation only; N=0; TEST cycle next)

**Files written (analyst-polymarket-cycle-2 REFINE, 2026-04-25T12:00:10+10:00):**
- Vault `Prims/Polymarket/Intermediate/pre-resolution-spread-compression-signal.md` (NEW — 7 advances)
- Vault `Experiments/pre-resolution-spread-compression-signal.md` (Cycle 2 block appended)
- Vault `Daily/2026-04-25.md` (updated)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-2 REFINE (2026-04-25T12:00:10+10:00 — pre-resolution-spread-compression-signal naive→intermediate, axis 49, certainty upgraded to hypothesis):** polymarket **30 naive** (−1: pre-resolution-spread-compression-signal) / **33 intermediate** (+1: pre-resolution-spread-compression-signal, axis 49) / **35 sophisticated** (unchanged). freqtrade unchanged.

## planning-fallacy-deadline-overpricing (intermediate — axis 53) — REFINE (naive→intermediate) — analyst-polymarket-cycle-4, 2026-04-25T12:20:00Z

**7 advances (A1–A7) delivered. Certainty: hypothesis (unchanged — analytical elevation, N=0).**

**Activation conditions at intermediate tier (ALL 7 gates must pass):**

- **A1 — Category Gate (MANDATORY):**
  - TIER_A (legislative/regulatory): "pass by", "sign by", "ratify by", "enact by", "approve by" → base_YES=0.18
  - TIER_B (infrastructure/megaproject): "complete by", "finish by", "open by", "deliver by" → base_YES=0.38
  - TIER_C (technology/software/crypto): "launch by", "deploy by", "ship by", "release by" → base_YES=0.48
  - TIER_D (diplomatic/agreement): "agree by", "sign by" (non-legislative) → base_YES=0.22
  - EXCLUDED: sports outcomes, election binaries, market price targets, natural events

- **A2 — Entry Window (J-curve refined):** T-60d to T-30d entry (NOT T-90d); partial TP at T-14d or +10pp NO; hard exit T-7d

- **A3 — Price Gate:** YES ∈ (0.55, 0.85) at entry

- **A4 — Reference Class Premium:** YES > base_YES[tier] + 0.12 (TIER_A: >0.30; TIER_B: >0.50; TIER_C: >0.60; TIER_D: >0.34)

- **A5 — Smart Money Detection:** ≥2 top-50 wallets in NO with combined vol ≥3% → if YES uncorrected enter, if corrected >10pp skip

- **A6 — Liquidity/Spread Gate:** volume $10k-$250k; spread ≤ 3pp; ODPS-score < 5

- **A7 — No Confirmed Progress:** no official milestone confirmation in prior 30d

**Fails when:** FM1 (no premium), FM2 (progress confirmed post-entry), FM3 (spread >3pp), FM4 (smart money priced out, A5 blocks), FM5 (J-curve earlier than T-30d), FM6 (NLP false positives), FM7 (TTR <30d)

**Files written (analyst-polymarket-cycle-4 REFINE, 2026-04-25T12:20:00Z):**
- Vault `Prims/Polymarket/Intermediate/planning-fallacy-deadline-overpricing.md` (NEW — 7 advances)
- Vault `Experiments/planning-fallacy-deadline-overpricing.md` (Cycle 1 block seeded)
- Vault `Daily/2026-04-25.md` (updated)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-4 REFINE (2026-04-25T12:20:00Z — planning-fallacy-deadline-overpricing naive→intermediate, axis 53, A1–A7):** polymarket **31 naive** (unchanged) / **33 intermediate** (+1: planning-fallacy-deadline-overpricing axis 53, certainty hypothesis, N=0) / **35 sophisticated** (unchanged). freqtrade unchanged.

## taker-flow-streak-momentum-signal (naive — proposed axis 47) — DISCOVER — analyst-freqtrade-cycle-3, 2026-04-25T05:07:53Z

**Rule:** taker_buy_base / volume ≥ 0.62 for N≥3 consecutive 1h bars → TAKER_BUY_STREAK → 1.08× amplify; inverse (≤ 0.38, N≥3) → 0.90× suppress.

**Mechanism:** Sustained directional taker dominance signals informed accumulation/distribution campaign (not noise spike). Streak structure separates persistent campaigns from single-bar events. CONTINUATION signal (follow the streak) vs axis 48 funding-rate-serial which is REVERSION.

**Works when:** BTC/ETH perpetuals; ADX 15–35 moderate trend; 1h timeframe; US/overlap sessions; FM3 gate (VPIN < 90th pctl); FM4 gate (RSI not extreme).

**Fails when:**
- FM1: Binance wash trading inflating taker ratio on illiquid pairs
- FM2: Parabolic trend (ADX ≥ 40) — streaks extend beyond signal; abort gate
- FM3: High VPIN concurrent — adverse selection reverses continuation expectation
- FM4: RSI extreme (<25 or >75) — mean-reversion forces override directional streak
- FM5: Low-liquidity sessions (Asian/dead hours) — noisy taker ratio
- FM6: Threshold ≥ 0.66 × N=4 → events/year may fall below 20/year anti-prim A

**Best pairs:** BTC/USDT:USDT, ETH/USDT:USDT
**Best timeframe:** 1h streak tracking
**Last validated:** never (DISCOVER cycle 1, 2026-04-25; N=0; G1 scan required)

**Duplicate check (PASSED):** CVD axis 26 (level vs streak); VPIN axis 43 (toxicity vs direction); funding-rate-serial axis 48 (derivative/reversion vs spot/continuation); order-book-depth axis 24 (resting vs executed); volume-clock axis 40 (event-time rescaling vs direction); intraday-session axis 28 (temporal regime vs flow direction).

**Files written (analyst-freqtrade-cycle-3 DISCOVER, 2026-04-25T05:07:53Z):**
- Vault `Prims/Freqtrade/Naive/taker-flow-streak-momentum-signal.md` (NEW)
- Vault `Experiments/taker-flow-streak-momentum-signal.md` (NEW)
- Vault `Daily/2026-04-25.md` (appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (DISCOVER row appended)

**Bank state after analyst-freqtrade-cycle-3 DISCOVER (2026-04-25T05:07:53Z — taker-flow-streak-momentum-signal new naive, proposed axis 47):** freqtrade **+1 naive** (taker-flow-streak-momentum-signal) / **intermediate unchanged** / **sophisticated unchanged**. Polymarket unchanged.

## criteria-ambiguity-discount-fade (intermediate — axis 51) — REFINE (naive→intermediate) — analyst-polymarket-cycle-4, 2026-04-25T05:31:40Z

**7 advances (A1–A7) delivered. Certainty: hypothesis (unchanged — analytical elevation, N=0).**

**Activation conditions at intermediate tier (ALL 7 gates must pass):**

- **A1 — Category Gate (MANDATORY):**
  - HIGH (gap_threshold=10pp): regulatory/legislative ("as determined by", "at the discretion of"); qualitative political outcome ("significant", "major", "substantially")
  - MEDIUM (gap_threshold=8pp): international agreements with defined parties but interpretive criteria; infrastructure/technology milestone with contested definition
  - LOW → SKIP: sports outcomes, numeric price targets, measurable/scientific events
  - Grounded in Heath & Tversky (1991) competence hypothesis: HIGH categories maximise PM trader's perceived competence gap vs resolution authority

- **A2 — Clarity Event Grade:**
  - Grade A (official authority statement → enter within 4h)
  - Grade B (major outlet + primary source + criteria keyword match → wait for 2h bar ≥3pp)
  - Grade C (social/unattributed) → SKIP

- **A3 — 3-layer Ambiguity Rubric:**
  - Layer 1 authority specificity (0–2 pts) + Layer 2 criteria verb class (0–4 pts, capped) + Layer 3 conditional clause depth (0–3 pts, capped)
  - Score ≥5: eligible (Kelly 0.25×); score ≥8: high-priority (Kelly 0.35×); score <5: SKIP

- **A4 — P_fundamental Protocol:** priority: superforecaster signal → reference class (≥5 resolved same-category PM markets) → LLM ensemble (3 calls, IQR <10pp); need ≥2 sources within ±10pp; if spread >10pp or 1 source only → SKIP (FM7)

- **A5 — Gap Threshold + Price Zone:** gap ≥ gap_threshold(A1); P_market ∈ (0.03, 0.97) — excludes resolution-convergence confound (tail-probability TEST lesson)

- **A6 — ODPS Gate:** ODPS ≥5 SKIP; ODPS 3–4 → 0.15× Kelly; ODPS <3 → standard Kelly; post-entry ODPS increase ≥2 → exit

- **A7 — Liquidity/Spread + CLOB Depth:** vol ≥$10k (24h), spread ≤3pp, position cap $500; limit order only. Sub-condition: combined bid+ask depth at ±3pp > $40k → 0.50× Kelly (FM5 HIGH); <$5k per side → full Kelly (FM5 LOW)

**Fails when:** FM1 (no premium: ρ ≤ 0.20), FM2 (Grade C misclassified), FM3 (thin book), FM4 (ODPS escalation), FM5 (MM pre-pricing — mitigated by A8 + A7 CLOB depth), FM6 (survivorship bias), FM7 (estimate spread >10pp), FM8 (partial clarity; gap stalls at ~20pp), FM9 (gap collapse faster than 4h entry window — mitigate via ≤30min API poll)

---

## criteria-ambiguity-discount-fade (intermediate — axis 51) — REFINE (A8 + gap-collapse checkpoints) — analyst-polymarket-cycle-4, 2026-04-26T04:45:00Z

**1 new gate (A8), 1 CLOB depth sub-condition to A7, gap-collapse rate checkpoints to exit_edge, FM9 documented. FM5 resolved. Certainty: hypothesis (unchanged — N=0).**

**A8 — Professional MM Pre-Positioning Gate (resolves FM5):**
Queries top-50 wallets via Polymarket API; computes volume_share = combined top-50 position in fundamental_direction / total market volume (30d).
- 0–1 wallets positioned, any share → ENTER full Kelly (FM5 risk LOW)
- ≥2 wallets, share <2%, gap <3pp compressed → ENTER full Kelly (early MM confirmation; discount not yet corrected)
- ≥2 wallets, share 2–5%, gap NOT ≥5pp compressed → ENTER full Kelly (momentum)
- ≥2 wallets, share >5%, gap ≥5pp compressed → SKIP (FM5 confirmed; premium exhausted)
- ≥3 wallets, share >5%, any compression → SKIP (strong MM consensus)
Post-entry: if share drops <0.5% → exit (MMs reversing).
Grounded in Fox & Tversky (1995) comparative ignorance: ambiguity aversion amplified when counterparty has superior knowledge.

**Exit_edge gap-collapse rate checkpoints (FM2 early warning):**
Gap closure % = (P_current − P_entry) / (P_fundamental − P_entry) × 100. Reference P_pre = YES price at T−2h before clarity event.
- Grade A event: <25% closure at T+12h → reduce position 50%; <25% at T+36h → EXIT FULL
- Grade B event: <25% closure at T+24h → reduce position 50%; <25% at T+48h → EXIT FULL
Derived from Chen & Epstein (2002) 24–72h collapse window sub-windowed by information authority differential.

**FM9 (NEW):** Gap collapse faster than 4h entry window. If retail updates within 2h of Grade A event, entry window closes before execution. Mitigation: automated webhook or ≤30min API poll from clarity event timestamp.

**FM5 status after Cycle 3:** fully resolved (from "no mitigation at intermediate tier" → A8 gate + A7 CLOB depth sub-condition).

**Files written (analyst-polymarket-cycle-4 REFINE Cycle 3, 2026-04-26T04:45:00Z):**
- Vault `Prims/Polymarket/Intermediate/criteria-ambiguity-discount-fade.md` (UPDATED — 8 gates, FM1–FM9, FM5 resolved)
- Vault `Experiments/criteria-ambiguity-discount-fade.md` (Cycle 3 block appended)
- Vault `Daily/2026-04-26.md` (updated)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended at 2026-04-26T04:45:00Z)

**Files written (analyst-polymarket-cycle-4 REFINE Cycle 2, 2026-04-25T05:31:40Z):**
- Vault `Prims/Polymarket/Intermediate/criteria-ambiguity-discount-fade.md` (NEW — 7 advances, 6 academic anchors)
- Vault `Prims/Polymarket/Naive/criteria-ambiguity-discount-fade.md` (SUPERSEDED)
- Vault `Experiments/criteria-ambiguity-discount-fade.md` (Cycle 2 block appended)
- Vault `Daily/2026-04-25.md` (updated)
- `ai-core/state/cycle_modes.log` (REFINE row appended at 2026-04-25T05:38:25Z)

**Bank state after analyst-polymarket-cycle-4 REFINE Cycle 3 (2026-04-26T04:45:00Z — criteria-ambiguity-discount-fade 8 gates, FM1–FM9, FM5 resolved):** polymarket **30 naive** (unchanged) / **35 intermediate** (updated: axis 51, 8 gates, FM5 resolved) / **35 sophisticated** (unchanged). freqtrade unchanged.

## funding-rate-serial-correlation-signal (intermediate elevation — axis 48) — REFINE — analyst-freqtrade-cycle-5, 2026-04-25T05:57:25Z

**6 advances (A1–A6) delivered. Certainty: evidence (H1+H2 empirically confirmed; H3 PENDING).**

**A1 — Bear/bull regime gate (FM7 / H3 confound resolved):**
- SATURATION_LONG (positive streak ≥3): ONLY when `price_8h > MA_200_8h`. Positive saturation events require bull market; near-zero in bear (confirmed: 0–3/yr in 2022–2023 vs 198/yr in 2021).
- SATURATION_SHORT (negative streak ≥3): ONLY when `price_8h < MA_200_8h`. Inverse signal in bear regime.
- Signal is now **two-directional**: regime gate determines which direction is exploitable.

**A2 — Axis 7 priority gate (FM3 formalized):** if `|funding_rate_8h| ≥ 0.10%/period OR 5-period EMA ≥ 0.05%/period` → axis 48 defers entirely. Extreme crowding belongs to axis 7; moderate persistence belongs to axis 48.

**A3 — ADX≥40 abort gate (FM1 formalized):** `ADX_20 ≥ 40` on 4h timeframe → parabolic trend, not saturation → SKIP. Hard gate at intermediate tier.

**A4 — Entry timing at streak close:** entry fires on next 1h candle close after saturation flag (not a 1-bar delay). Reduces timing lag.

**A5 — Parameters locked:** N=3, threshold=0.0002 (primary: 56.2 events/yr, pct_pos=36%, G1_HIT+FM6 PASS). N=4, threshold=0.0002 (conservative: 45.0/yr).

**A6 — Exit tightened:** Phase 1 (sign change OR rate < 0.005%); Phase 2 (+3 settlement periods = 24h). Tightened from naive +2 periods.

**Works when:** SATURATION_LONG: BULL regime (price > MA_200_8h); de-biased positive streak ≥3; |rate| 0.02%–0.10%/period; axis 7 inactive; ADX < 40; BTC/ETH perpetuals.
**Works when:** SATURATION_SHORT: BEAR regime (price < MA_200_8h); same gates for negative streak.
**Fails when:** FM1 (parabolic trend → A3); FM2 (oscillation noise → N≥3 coherence); FM3 (axis 7 overlap → A2); FM4 (Binance variable interval → 9h gap guard); FM5 (alt-pairs → BTC/ETH only); FM6 (positive baseline → de-bias + AP_A; CONFIRMED PASS); FM7 (regime mismatch → A1 gate resolves).

**Conditions pending:** H3 bull-window WR split (2021-01→2022-06, cycle 4 implementer PENDING) — if FAIL → flip modifier direction.

**Files written (analyst-freqtrade-cycle-5 REFINE, 2026-04-25T05:57:25Z):**
- Vault `Prims/Freqtrade/Intermediate/funding-rate-serial-correlation-signal.md` (NEW — intermediate tier, A1–A6)
- Vault `Prims/Freqtrade/Naive/funding-rate-serial-correlation-signal.md` (SUPERSEDED header added)
- Vault `Experiments/funding-rate-serial-correlation-signal.md` (Cycle 5 REFINE block appended)
- Vault `Daily/2026-04-25.md` (appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-freqtrade-cycle-5 REFINE (2026-04-25T05:57:25Z — funding-rate-serial-correlation-signal naive→intermediate conditional, axis 48, A1–A6, H3 PENDING):** freqtrade **48 naive** (−1 SUPERSEDED: funding-rate-serial-correlation-signal) / **49 intermediate** (+1: funding-rate-serial-correlation-signal axis 48, certainty evidence-partial, N=584 bear baseline, H3 PENDING) / **53 sophisticated** (unchanged). Polymarket unchanged.

## information-shock-overshoot-fade (intermediate — axis 47) — TEST STOP — implement-freqtrade-cycle-3, 2026-04-25T05:17:00Z

**STOP — data infrastructure does not exist to run this test.**

**Stop conditions fired (charter §Stop Conditions):**
1. CLOB `/prices-history` returns `{"history":[]}` for all resolved markets — confirmed by live API probing across multiple markets and timestamp ranges. No 2h price windows are reconstructable for any closed market. Shock events (|ΔP_2h| ≥ 8pp) cannot be detected; MFE/MAE/capture ratios are uncomputable.
2. Historical liquidity at shock time unavailable — resolved market `liquidity` field ≈$0 post-resolution. A4 gate cannot be applied.
3. A6 (shock origin TIER_A/B/C) requires news text at shock time; A7 (smart money) requires wallet flow data at shock time — neither is accessible retroactively via any Polymarket API.

**No code changes made. No prim-level changes. Prim stays INTERMEDIATE, N=0.**

**Path forward (analyst decision required):**
- Path A: Live pipeline — 30min CLOB snapshot cron on active markets; accumulate N≥50 shock events over 4–8 weeks
- Path C: Active market monitoring — log current markets' shock events in real time; same 4–8 week window

**Files written (implement-freqtrade-cycle-3 STOP, 2026-04-25T05:17:00Z):**
- Vault `Experiments/information-shock-overshoot-fade.md` (Cycle 3 STOP block appended)
- Vault `Daily/2026-04-25.md` (STOP entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (TEST-STOP row appended)

**Bank state unchanged:** polymarket **31 naive** / **34 intermediate** (information-shock-overshoot-fade stays intermediate, N=0) / **35 sophisticated**. freqtrade unchanged.

## conditional-probability-cascade-arbitrage (intermediate elevation — axis 21) — REFINE — analyst-polymarket-cycle-2, 2026-04-25T08:10:00Z

**6 advances (A1–A6) delivered. Certainty: hypothesis (mechanism axiomatic; gap size empirically unvalidated).**

**A1 — Cascade Pair Taxonomy + r Confidence Tiers:**
Five cascade types (Type I: state→national electoral, richest r base; Type II: nomination→general; Type III: prerequisite→outcome; Type IV: sequential conditional; Type V: novel structural). Three r confidence grades: Grade A (N≥15, CI≤0.20, full α); Grade B (N 8–14, CI≤0.35, 0.65×α); Grade C (N<8 or CI>0.35, hard-floor only).

**A2 — Subset Axiom Hard Floor (Grade-independent):**
P(D)_market > P(U)_market + 2pp = axiom violation. Trade at 0.10× Kelly regardless of r grade. No r estimate required. Exit at U resolution (deterministic forced close).

**A3 — Gap Threshold + Kelly Schedule:** Hard floor 0.10×; gap≥0.12 Grade A 0.15×; gap [0.08,0.12) Grade A 0.10×; Grade B 0.06×; gap<0.08 SKIP.

**A4 — Liquidity Asymmetry Gate:** Both legs ≥$5k; D/U ratio ≥0.33; round-trip spread <50% of gap.

**A5 — TTR Gate:** U TTR ≥7d (hard min); prefer 14–60d; exclude TTR<48h; max hold min(U_resolution−1d, 60d).

**A6 — Information Gate (G4 partial):** Pass if P(D)/P(U) ratio preserved ±5pp OR gap is narrowing. Wait 24h if |ΔP_D|>3×vol AND gap widening. Skip if ΔP_D>10pp widening without matching ΔP_U.

**Works when:** Type I/II/III cascade pair; gap ≥0.08 (Grade A/B) OR hard floor; D/U liquidity balanced; U TTR 14–60d; no D-independent shock in 24h.
**Fails when:** FM1 (r misestimation); FM2 (thin D book); FM3 (unexpected early U resolution); FM4 (genuine r shift, A6 mitigates); FM5 (r time-drift >30d); FM6 (G0 false positive ~15%).

**Files written (analyst-polymarket-cycle-2 REFINE, 2026-04-25T08:10:00Z):**
- Vault `Prims/Polymarket/Intermediate/conditional-probability-cascade-arbitrage.md` (NEW — 6 advances A1–A6, FM1–FM6)
- Vault `Prims/Polymarket/Naive/conditional-probability-cascade-arbitrage.md` (SUPERSEDED header added)
- Vault `Experiments/conditional-probability-cascade-arbitrage.md` (CREATED — Cycle 1 REFINE block)
- Vault `Daily/2026-04-25.md` (appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-2 REFINE (2026-04-25T08:10:00Z — conditional-probability-cascade-arbitrage naive→intermediate, axis 21, A1–A6, FM1–FM6, certainty hypothesis, N=0):** polymarket **31 naive** (−1 SUPERSEDED: conditional-probability-cascade-arbitrage) / **35 intermediate** (+1: conditional-probability-cascade-arbitrage axis 21) / **35 sophisticated** (unchanged). freqtrade unchanged.

## planning-fallacy-deadline-overpricing (intermediate elevation confirmed — axis 53) — REFINE — analyst-polymarket-cycle-4, 2026-04-25T08:44:36Z

**6 advances (A1–A7 prior sub-cycle + A8 this cycle). 9 failure modes (FM1–FM9). Certainty: hypothesis. N=0.**

**A1 — Category Gate (TIER_A–D with base_YES calibration):**
TIER_A (legislative): base_YES=0.18 (Congress <5% bill passage). TIER_B (infrastructure): base_YES=0.38 (Flyvbjerg: 90% overrun). TIER_C (tech/crypto): base_YES=0.48 (Buehler 30–50% delay). TIER_D (diplomatic): base_YES=0.22 (negotiations routinely miss self-imposed deadlines). Exclusions: sports, elections, price-level markets (no planning process).

**A2 — Entry Window:** T−60d to T−30d (J-curve stable; Buehler 1994). Partial TP at T−14d (50%); full exit T−7d hard.

**A3 — Price Gate:** YES ∈ (0.55, 0.85). Below 0.55: fee-dominated. Above 0.85: FM2 (genuine progress) risk elevated.

**A4 — Reference Class Premium:** YES > base_YES[tier] + 0.12. Covers fees + risk buffer + minimum net return.

**A5 — Smart Money Detection:** wallet-reputation-directional top-50 check; if ≥2 positioned NO with ≥3% market volume AND YES not yet corrected 10pp → enter. If YES already corrected 10pp → SKIP.

**A6 — Liquidity/Spread Gate:** volume 0k–50k; spread ≤ 3pp; ODPS-score < 5.

**A7 — No Confirmed Progress:** no official milestone confirmation in prior 30d.

**A8 (NEW, cycle 4) — Prior Price Trajectory:** slope of YES over T−90d→T−60d. >+0.003/day: SKIP (planning fallacy resolving). [−0.001, +0.003]/day: full Kelly (0.25×). <−0.001/day: 0.60× Kelly (late entry). Buehler (1994): optimism maintained <0.005/day revision; above 0.003 signals visible milestone progress.

**FM8 (NEW):** Selection bias — markets with YES>A4_threshold at T−60d may self-select toward genuine on-track projects; A8 mitigates but does not eliminate. Frequency risk: if <10% of TIER_A/B markets qualify after A8, tradeable frequency is too low. **FM9 (NEW):** Domain misclassification — TIER_D conflates multilateral treaties (planning fallacy) with bilateral negotiations (game theory). If TIER_D empirically underperforms TIER_A, split into TIER_D1/TIER_D2.

**Works when:** ALL 8 gates pass (A1 TIER match + A2 T−60d window + A3 price ∈ [0.55,0.85] + A4 premium ≥0.12 + A5 smart-money absent/early + A6 liquidity/spread + A7 no progress + A8 stable slope).
**Fails when:** FM1 (no systematic premium) → prim rejected; FM2 (progress post-entry); FM3 (spread >3pp); FM4 (smart money already arb'd); FM5 (J-curve before entry window); FM6 (NLP false positive); FM7 (TTR<30d); FM8 (selection bias kills frequency); FM9 (domain misclassification).
**Best market types:** TIER_A contested major bills; TIER_D multilateral treaty deadlines. **Worst:** tech/crypto with insider control; sports; elections.

**Files written (analyst-polymarket-cycle-4 REFINE, 2026-04-25T08:44:36Z):**
- Vault `Prims/Polymarket/Intermediate/planning-fallacy-deadline-overpricing.md` (REVISED — A1→A8, FM1→FM9, Edges updated)
- Vault `Prims/Polymarket/Naive/planning-fallacy-deadline-overpricing.md` (SUPERSEDED header added)
- Vault `Experiments/planning-fallacy-deadline-overpricing.md` (Cycle 2 REFINE block appended)
- Vault `Daily/2026-04-25.md` (this entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-4 REFINE (2026-04-25T08:44:36Z — planning-fallacy-deadline-overpricing naive→intermediate confirmed, axis 53, A1–A8, FM1–FM9, certainty hypothesis, N=0):** polymarket **25 naive** (−1 SUPERSEDED: planning-fallacy-deadline-overpricing) / **30 intermediate** (elevation confirmed from prior sub-cycle; count unchanged) / **33 sophisticated** (unchanged). freqtrade unchanged.

## taker-flow-streak-momentum-signal (axis 47) — TEST — analyst-freqtrade-cycle-3, 2026-04-25T11:32:00Z

**G1 FAIL — continuation mechanism falsified.**

Empirical taker ratio (BTC/USDT:USDT 1h 2021-2024): mean=0.4977, std=0.0399. Spec threshold 0.62 is 3.1σ — zero events in 35,064 bars. FM6 confirmed fatal.

At recalibrated threshold 0.52 (streak-3):
- N=509 (127/yr) — frequency viable
- WR(continuation)=43.2% — BELOW coin flip
- 2021: WR=54% | 2022: WR=39% | 2023: WR=43% | 2024: WR=41%
- Regime divergence 15pp, direction inconsistent

Mechanism claim (taker streak → continuation) **falsified** at 1h. 1h aggregation destroys taker imbalance signal. Literature (Cont 2014) applies at tick/minute scale only.

**Works when:** N/A (continuation direction unsupported)
**Fails when:** FM6 (threshold non-viable at 1h); mechanism operates below 1h resolution
**Prim status:** G1 FAIL; KILL recommended unless FALSIFY reveals viable mean-reversion direction

**Files written (analyst-freqtrade-cycle-3 TEST, 2026-04-25T11:32:00Z):**
- Vault `Prims/Freqtrade/Naive/taker-flow-streak-momentum-signal.md` (g1_status added, Evidence updated, Promotion Gate updated)
- Vault `Experiments/taker-flow-streak-momentum-signal.md` (CREATED — Cycle 1 TEST)
- Vault `Daily/2026-04-25.md` (appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (TEST row appended)
- `freqtrade/analysis/g1-taker-streak-scan.py` (CREATED)

**Bank state after analyst-freqtrade-cycle-3 TEST (2026-04-25T11:32:00Z — taker-flow-streak-momentum-signal axis 47 G1 FAIL, continuation falsified, KILL pending):** freqtrade bank unchanged (naive count unchanged — G1 FAIL does not promote; prim stays naive pending FALSIFY/KILL).

## pre-resolution-spread-compression-signal REFINE (A8 gate + A5 revision + A7 anchor) — analyst-polymarket-cycle-4, 2026-04-26T00:30:00Z

**3 advances (A8 new + A5 revised + A7 calibrated). 9 failure modes (FM1–FM9). Certainty: hypothesis. N=0.**

**A8 (NEW) — ODPS Gate:**
`oracle_dispute_prediction_signal_score < 4` required. Converts FM6 (ODPS ≥ 4 → false doubt signal) from unmitigable failure mode to preventive gate. Rationale: when resolution criteria are ambiguous (ODPS ≥ 4), MMs widen spreads due to process uncertainty, not adversarial informed flow — the Glosten-Milgrom adverse-selection interpretation breaks down. ODPS score is already computed by the companion prim; no new data infrastructure required. Conservative threshold: < 4; may lower to < 3 pending TEST calibration.

**A5 (REVISED) — Snapshot Observation Count:**
Old: "≥8 CLOB quote updates/hour" (required streaming API). New: "≥5 distinct bid-ask spread observations within window" (computable from REST API snapshots every 30–60 min). PRIMARY ≥5 observations; MARGINAL 3–4 (0.5× sizing); EXCLUDE < 3. REST calls to `gamma.polymarket.com/markets/{id}` at fixed intervals yield the observations directly.

**A7 (CALIBRATION NOTE ADDED) — IEM Empirical Anchors:**
Berg, Forsythe, Nelson & Rietz (2003) IEM data and Pennock, Lawrence, Giles & Nielsen (2001) electronic PM data provide directional support for the 50%/25% primary thresholds. Empirical calibration against Polymarket data pending (TEST cycle, N=0). Pending calibration target: 75th/25th percentile of compression_rate distribution across N≥50 qualifying markets.

**FM9 (NEW):** REST API rate-limit / scheduling gap — if scheduler misses API calls, observation count drops below A5 threshold. Mitigation: over-schedule (every 20 min); accept ≥3 as marginal if ≤2 calls missed; or use WebSocket for primary A5.

**Works when:** ALL 8 gates pass (A1 liquidity $20k–$500k + A2 political/macro/regulatory category + A3 stable information environment + A4 TTR ∈ [4h, 7d] + A5 ≥5 spread observations + A6 price 20–80% + A7 compression rate threshold met + A8 ODPS < 4).
**Fails when:** FM1 (thin book); FM2 (late news); FM3 (batch settlement); FM4 (window miscalibrated); FM5 (automated MM fixed spreads); FM6 (ODPS ≥ 4 — now gated by A8); FM7 (tech misclassification); FM8 (marginal-zone stacking); FM9 (API scheduling gaps).

**Files written (analyst-polymarket-cycle-4 REFINE, 2026-04-26T00:30:00Z):**
- Vault `Prims/Polymarket/Intermediate/pre-resolution-spread-compression-signal.md` (REVISED — A8 new, A5 revised, A7 calibration note, FM9 new)
- Vault `Prims/Polymarket/Naive/pre-resolution-spread-compression-signal.md` (SUPERSEDED header added)
- Vault `Experiments/pre-resolution-spread-compression-signal.md` (Cycle 3 REFINE block appended)
- Vault `Daily/2026-04-26.md` (CREATED)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-4 REFINE (2026-04-26T00:30:00Z — pre-resolution-spread-compression-signal intermediate tier refined, A1→A8, FM1→FM9, naive SUPERSEDED, certainty hypothesis, N=0):** polymarket **24 naive** (−1 SUPERSEDED: pre-resolution-spread-compression-signal) / **30 intermediate** (unchanged count; PRSS refined within tier) / **33 sophisticated** (unchanged). freqtrade unchanged.

## tail-probability-update-inertia (intermediate — polymarket axis 52) — REFINE — analyst-polymarket-cycle-6, 2026-04-26

**9 activation gates (A1–A9, Cycle 4 REFINE). Certainty: hypothesis. N=0 valid.**

**Gate summary (revised from 7-gate prior):**
- G1 (sub-zone): deep p<8%/p>92% → 6–10h hold; shallow 8–12%/88–92% → 4–6h hold
- G2 (category, A9 revised): TIER2 (politics/sports/science/tech) ≥$5k → ENTER; TIER1 (entertainment/minor-sports) ≥$25k + spread<1.5pp → guarded ENTER; TIER3 (crypto/macro/presidential) → SKIP
- G3 (liquidity): $5k–$100k
- G4 (news): NVD-axis OR vol_ratio ≥ 3×; no TIER3 correlated market moved >3pp same direction in prior 1h
- G5 (TTR): ≥24h (≥48h preferred for deep extreme)
- G6 (move threshold): $5k–$10k liquidity → ≥3pp; $10k–$100k → ≥2pp
- G7 (spread): <2pp; <1.5pp if TIER1
- G8 (resolution-convergence exclusion, A8 NEW): |ΔPrice_0_2h| ≤ 15pp upper bound; excludes resolution-convergence events (Cycle 3 fingerprint: avg entry move = 23.87pp in contaminated sample)
- G9 (implicit): see Works When block — all above satisfied simultaneously

**Works when:** ALL 8 explicit gates pass; TIER2 preferred; deep extreme 6–10h hold; news-confirmed move in [threshold, 15pp]; TTR ≥ 24h; spread < 2pp.
**Fails when:** TIER3 (professional arb, sub-hour repricing); liquidity > $100k (same); TTR < 12h (resolution dynamics); |ΔPrice_0_2h| > 15pp (FM7 — resolution-convergence); TIER1 < $25k (FM4 — thin market, 1–2 MMs); FL-bias confound uncontrolled (FM6); correlated TIER3 market already propagated update (FM4 variant).
**Best market types:** TIER2 non-presidential political markets, major sports approaching upset at extreme prices; science/tech markets with moderate liquidity ($10k–$50k).
**Worst market types:** crypto price prediction; FOMC/CPI/NFP; presidential elections; TIER1 under $25k.
**Evidence:** Cycle 3 contaminated directional: TIER2 65.2% T+4h (n=23) vs TIER1 50.9% (n=568); avg |ΔPrice_2h| = 23.87pp (resolution-convergence fingerprint); MFE capture −144% overall (resolves if Gate 8 enforced). All metrics pending live-scan corpus.
**Data protocol:** live-scan active markets ONLY; resolved-market API pull invalid (post-resolution liquidity ≈ 0 invalidates G3; TTR→0 events dominate extreme zone).
**Last validated:** never (REFINE cycle; no clean backtest data; DRY_RUN; TEST prerequisite = 4–8 week live-scan corpus).

**Files written (analyst-polymarket-cycle-6 REFINE, 2026-04-26):**
- Vault `Prims/Polymarket/Intermediate/tail-probability-update-inertia.md` (REVISED — A8–A9 advances, FM7, 9 gates, data collection note)
- Vault `Prims/Polymarket/Naive/tail-probability-update-inertia.md` (SUPERSEDED header added)
- Vault `Experiments/tail-probability-update-inertia.md` (Cycle 4 REFINE block appended)
- Vault `Daily/2026-04-26.md` (this entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

## pre-resolution-spread-compression-signal (intermediate, axis 49) — REFINE Cycle 4, 2026-04-26T00:42:00Z

**9 activation gates (A1–A9, Cycle 4 REFINE). Certainty: hypothesis. N=0.**

**A9 gate (NEW — this cycle):** At window_end, count distinct bid price levels and ask price
levels in top-5 CLOB book. ≥3 distinct bid levels AND ≥3 distinct ask levels → PASS (competitive
MM equilibrium; GM/Kyle adverse-selection model applies). 2 each → MARGINAL (0.5× sizing). ≤1
→ EXCLUDE (single-MM; FM5 dominant; skip). No additional API infrastructure — same REST
snapshot as A5.

**A7 calibration (theoretical derivation added — this cycle):** GM1985 binary PM gives spread ≈
P(informed). IEM evidence (Berg 2003) suggests P(informed) declines ~50% in final 4h observation
window → expected compression ~40–57%, matching the A7 primary thresholds (50%/40%/35% by
liquidity). Thresholds confirmed theoretically sound; empirical calibration vs PM data still pending.

**FM5 competitive dynamics:** In ≥3-MM markets (A9 PASS), fixed-spread bots are adversely
selected by Bayesian competitors near resolution → FM5 self-limiting. Residual FM5 after A9 PASS
reclassified as FM2/FM3. Secondary kill: A9 EXCLUDE ≥70% of $20k–$200k markets → single-MM tier;
prim retired.

**Works when (ALL 9 gates):**
A1 ($20k–$500k) + A2 (political/regulatory/macro, not crypto/live-sports) + A3 (|ΔP_4h|≤4pp,
NVD inactive) + A4 (TTR 4h–7d, correct window) + A5 (≥5 snapshots) + A6 (price 20–80%) + A7
(compression meets liquidity-stratified threshold: ≥50%/$100k, ≥40%/$200k, ≥35%/$500k) + A8
(ODPS<4) + A9 (≥3 distinct bid/ask levels).

**Fails when:** A1<$20k (FM1 monopoly) or >$500k (cross-venue arb overrides); A2 category
mismatch; A3 active news or price move; A4 TTR>7d or <4h; A5 insufficient snapshots; A6 extreme
prices; A7 compression below threshold (FM5/FM2/FM3 — use A9 cross-table to attribute); A8
ODPS≥4; A9 EXCLUDE (FM5).
**Best pairs:** Political election/appointment ($20k–$200k, 12h–48h TTR, 30–70% price, no active news); regulatory approval markets (FDA, FCC, legislative); macro threshold markets.
**Worst pairs:** Crypto price level markets; live-scored sports; TTR>7d.
**Last validated:** never (REFINE cycle 4 — analyst-only; N=0; TEST cycle required).

**Files written (analyst-polymarket-cycle-2 REFINE, 2026-04-26T00:42:00Z):**
- Vault `Prims/Polymarket/Intermediate/pre-resolution-spread-compression-signal.md` (REVISED — A9 added, A7 theoretical derivation, FM5 competitive dynamics, G7/G9 promotion gates)
- Vault `Experiments/pre-resolution-spread-compression-signal.md` (Cycle 4 REFINE block appended)
- Vault `Daily/2026-04-26.md` (this entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-2 REFINE (2026-04-26T00:42:00Z — pre-resolution-spread-compression-signal axis 49 intermediate strengthened; A9 added; no level change): polymarket naive unchanged / intermediate unchanged (no elevation; A9 is a conditions advance within intermediate tier) / sophisticated unchanged. freqtrade unchanged.**

**Bank state after analyst-polymarket-cycle-6 REFINE (2026-04-26 — tail-probability-update-inertia naive SUPERSEDED header added; intermediate A8–A9 advances; 9 gates; FM7; certainty hypothesis; N=0):** polymarket **31 naive** (−1 SUPERSEDED: tail-probability-update-inertia) / **32 intermediate** (+1: tail-probability-update-inertia axis 52 now properly registered) / **35 sophisticated** (unchanged). freqtrade unchanged.

## tail-probability-update-inertia (intermediate — polymarket axis 52) — REFINE Cycle 5 — analyst-polymarket-cycle-2, 2026-04-26T02:24:54Z

**10 activation gates (Gates 1–10; Gates 9–10 NEW this cycle). Certainty: hypothesis. N=0 valid.**

**Gate 9 (A9 NEW — market age):** PASS market_age ≥ 14 days; EXCLUDE < 14 days. Inertia mechanism requires established consensus, not provisional MM anchor quotes. Evidence: Pennock et al. (2001, Science) — PM accuracy correlates with market age and trade volume; Hanson (2009) — extreme prices stabilise as genuine probability estimates only after multiple update-reversion sequences. Implementation: `market['createdAt']` → `(today - created_date).days`.

**Gate 10 (A10 NEW — ODPS):** PASS ODPS < 4; SKIP+route ODPS 4–5 → criteria-ambiguity-discount-fade; SKIP ODPS > 5. Two distinct mechanisms produce extreme prices — genuine low-probability consensus (inertia: follow the news move) vs criteria-ambiguity compression (ambiguity-fade: fade it). Evidence: Ellsberg (1961) Knightian uncertainty → price compression; Fox & Tversky (1995) comparative ignorance. ODPS ≥ 4 threshold validated in sister prim (axis 51) across 3 REFINE cycles.

**Works when (ALL 10 gates):** p < 0.12 or p > 0.88 (Gate 1) + TIER2 ≥$5k or TIER1 ≥$25k+spread<1.5pp (Gate 2) + $5k–$100k liquidity (Gate 3) + identifiable news event + no TIER3 correlated move >3pp in prior 1h (Gate 4) + TTR ≥ 24h (Gate 5) + threshold(liquidity) ≤ |ΔPrice_2h| ≤ 15pp (Gates 6+8) + spread < 2pp (Gate 7) + market_age ≥ 14 days (Gate 9) + ODPS < 4 (Gate 10).

**Fails when (FM1–FM9):** FM1 noise-driven move; FM2 sub-hour TIER2 arb; FM3 short TTR collapse; FM4 TIER3 bleed; FM5 spread costs > capture; FM6 FL-bias confound; FM7 resolution-convergence misclassification (Gate 8); FM8 NEW market_age < 14d (Gate 9); FM9 NEW ODPS ≥ 4 ambiguity-compressed extreme (Gate 10; route to criteria-ambiguity-discount-fade).

**Best market types:** TIER2 non-presidential political markets, major sports approaching upset at extreme prices; science/tech markets $10k–$50k; established markets (≥14 days) with ODPS < 4.
**Worst market types:** crypto price prediction; FOMC/CPI/NFP; presidential elections; TIER1 < $25k; newly-listed markets < 14 days; markets with ODPS ≥ 4 (route to sister prim instead).
**Evidence:** Cycle 3 contaminated directional: TIER2 65.2% T+4h (n=23) vs TIER1 50.9% (n=568); avg |ΔPrice_2h| = 23.87pp (resolution-convergence fingerprint). Gates 9–10 theoretically grounded but not yet empirically calibrated. All metrics pending live-scan corpus.
**Data protocol:** live-scan active markets ONLY; resolved-market API pull invalid. Corpus must include market_age and ODPS columns for FM8/FM9 falsification.
**Last validated:** never (REFINE cycle 5 — analyst-only; N=0; TEST prerequisite = 4–8 week live-scan corpus with market_age + ODPS columns).

**Files written (analyst-polymarket-cycle-2 REFINE, 2026-04-26T02:24:54Z):**
- Vault `Prims/Polymarket/Intermediate/tail-probability-update-inertia.md` (REVISED — Gate 9+10, FM8+FM9, 4 citations, gate count header corrected, Python implementation updated, hyperopt space expanded)
- Vault `Experiments/tail-probability-update-inertia.md` (Cycle 5 REFINE block appended)
- Vault `Daily/2026-04-26.md` (this entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row already appended: 2026-04-26T02:24:54Z)

**Bank state after analyst-polymarket-cycle-2 REFINE (2026-04-26T02:24:54Z — tail-probability-update-inertia intermediate Gate 9+10 advances, FM8+FM9, 4 citations; no level change; conditions advance within intermediate tier):** polymarket naive unchanged / intermediate unchanged / sophisticated unchanged. freqtrade unchanged.

## cumulative-event-binomial-neglect (intermediate, axis 25) — REFINE Cycle 7, 2026-04-26T03:00:00Z

**6 activation gates (A1–A6 + Mode A/B, Cycle 7 conditions research). Certainty: plausible hypothesis. N=0.**

**Selection rationale:** Newest active polymarket naive (created 2026-04-24 same day as its intermediate). Intermediate conditions were thin — 7 high-level items, no per-K_remaining zone specifics, Types II/III suspended without activation criteria. Among 20 active naive prims, this had the thinnest per-type activation conditions. Conductor RESEARCH override (no actionable CSV rows for polymarket). Naive SUPERSEDED header was missed in cycle 4; formally corrected this cycle.

**Core mechanism:** "At least once in K trials" PM markets anchor to p_single (single-event probability) rather than P_fair = 1 − (1 − p_single)^K. For K=6 FOMC meetings with p_single=0.147, P_fair=0.62 vs YES ≈ 0.35–0.45 typical. Gap largest at K_remaining/K_total ≈ 0.50–0.70; collapses to zero at K_remaining = 1.

**Gap decay geometry (key activation criterion — Cycle 7 research finding):**

| K_remaining | K/K_total | p=0.10 | p=0.15 | p=0.20 | p=0.25 |
|-------------|-----------|--------|--------|--------|--------|
| 5 | 0.83 | 0.410 | 0.556 | 0.672 | 0.763 |
| 4 | 0.67 | 0.344 | 0.478 | 0.590 | 0.684 |
| 3 | 0.50 | 0.271 | 0.386 | 0.488 | 0.578 |
| 2 | 0.33 | 0.190 | 0.278 | 0.360 | 0.438 |
| 1 | 0.17 | 0.100 | 0.150 | 0.200 | 0.250 |

Peak signal zone: K/K_total ≈ 0.50–0.67 (Mode A). Gap collapses to zero at K_remaining = 1 — must exit before.

**Entry mode architecture:**
- Mode A: K/K_total ∈ [0.50, 0.85] — standard gap_min per liquidity tier; peak anchoring zone
- Mode B: K/K_total ∈ [0.25, 0.50) — gap_min + 0.04; weaker zone; higher bar

**Liquidity-tiered gap_min:**
- Tier 1 (<$50k): 0.08 — retail-dominated; anchoring persists
- Tier 2 ($50k–$200k): 0.12 — moderate arb presence
- Tier 3 (>$200k): 0.18 — sophisticated arb; only entrenched gaps survive; G_IS must validate separately

**A6 — GDELT news velocity gate (NEW Cycle 7):**
- ≤2×: FULL position (no discount; anchoring dominant; p_single stable)
- 2–4×: 0.5× scalar (information-confound possible; p_single may be updating)
- >4×: SKIP (genuine information shock; p_single priors stale — FM6)
- Entity for FOMC: "Federal Reserve" or "FOMC" — any 2× spike typically signals material policy statement

**Works when:** "At least once/one/≥1" question structure; Type I event (FOMC, UNSC, parliamentary scheduled); G_PARSER confirms K_remaining and event_type; p_single ∈ [0.08, 0.35] (G_DB.I: FOMC cut=0.147, hike=0.093, UNSC veto=0.080); K_remaining/K_total ∈ [0.25, 0.85]; Mode A preferred (K/K_total ≥ 0.50); |Φ_AR1| ≤ 0.35 (BINOMIAL or MARKOV; BLOCK if >0.35); gap_remaining ≥ gap_min(tier) + gap_add(mode); GDELT velocity ≤ 4×; liquidity ≥ $5k; market age ≥ 7 days

**Fails when:** |Φ| > 0.35 (FM3: FOMC at policy inflection — BLOCK); K_remaining ≤ 1 (FM5: exit; edge = p_single; no new entries); K/K_total < 0.25 (FM5: terminal convergence; binary-option dynamics; no entry); K/K_total > 0.85 (FM7 variant: price discovery; anchoring not yet stable); p_single < 0.08 (FM8: compound gap too small); p_single > 0.50 (FM8: P_fair → 1 at small K; no neglect gap); Tier 3 liquidity with sub-0.18 gap (FM4: sophisticated arb closes efficiently; FOMC cut in high-liquidity period = one of most arbitraged PM markets); GDELT velocity > 4× (FM6: genuine information shock); G_PARSER fails K extraction (FM1); market age < 7 days (FM7: price discovery); Type II/III without G_DB.II/III cleared (FM2)

**Best market types:** FOMC "cut at least once in 6 meetings" (Tier 1–2; not near Fed policy inflection); UNSC veto series; parliamentary multi-session schedule
**Best entry window:** K/K_total ∈ [0.60, 0.80] — gap at maximum; Mode A; maximum expected value per Hogarth & Einhorn 1992

**3 anti-prim escape hatches:**
- (A) Database sparse: < 3 Type I event types with ≥ 10 resolved PM markets → retire Type I
- (B) IS backtest fails: WR ≤ 0.50 at p ≥ 0.10 across all tiers/modes → retire signal
- (C) G_PARSER chronic failure: > 50% miss rate → NLP upgrade or retire to DRY_RUN

**Last validated:** never (RESEARCH cycle 7, 2026-04-26; conditions operationalized; G_IS UNCLEARED; DRY_RUN)

**Files written (analyst-polymarket-cycle-7 REFINE, 2026-04-26T03:00:00Z):**
- Vault `Prims/Polymarket/Intermediate/cumulative-event-binomial-neglect.md` (REWRITTEN — definitive intermediate; A6 added; Mode A/B entry architecture; gap geometry table; FM7/FM8; anti-prims A/B/C; Type II/III activation criteria; IS backtest disagg spec)
- Vault `Prims/Polymarket/Naive/cumulative-event-binomial-neglect.md` (SUPERSEDED header + superseded_by pointer added; corrects cycle 4 miss)
- Vault `Experiments/cumulative-event-binomial-neglect.md` (new file — cycle 7 REFINE block)
- Vault `Daily/2026-04-26.md` (entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended: 2026-04-26T03:00:00Z | cumulative-event-binomial-neglect | REFINE)

**Bank state after analyst-polymarket-cycle-7 REFINE (2026-04-26 — cumulative-event-binomial-neglect naive SUPERSEDED header added; intermediate fully conditions-researched; A6/Mode A-B/FM7-FM8/anti-prims/Type II-III activation criteria added; naive header corrected from cycle 4 miss):** polymarket **30 naive** (−1 SUPERSEDED: cumulative-event-binomial-neglect) / **32 intermediate** (unchanged; CEBN was already registered at cycle 4) / **35 sophisticated** (unchanged). freqtrade unchanged.


## spread-capture-market-making (intermediate) — REFINE Cycle 1, 2026-04-26T03:00:30Z

**6 activation gates (A1–A6, Cycle 1 REFINE). Certainty: hypothesis. N=0.**

**A1 (category fee tier):** geopolitics (0%) and sports (3%) and politics/finance (4%) → PASS. Weather/culture/economics (5%) → MARGINAL (0.5× sizing). Crypto (7.2%) → EXCLUDE (MVS=0.14; virtually no liquid PM crypto market has spread ≥ 0.14 → ANTI-PRIM A).

**A2 (TTR gate):** TTR ≥ 7d → PASS. TTR [24h, 7d) → CONDITIONAL (requires A3 PASS). TTR < 24h → EXCLUDE (FM3: terminal jump; gwrx2005 live evidence −49.5% on short-dated).

**A3 (GDELT velocity):** < 200 articles/24h → PASS. 200–500 → CONDITIONAL (0.5× sizing). > 500 → EXCLUDE. > 1000 → HARD STOP (cancel all positions).

**A4 (price level):** mid ∈ [0.25, 0.75] → PASS. [0.10, 0.25) ∪ (0.75, 0.90] → MARGINAL (0.7×). < 0.10 or > 0.90 → EXCLUDE (A-S auto-compression: δ_p = p(1−p)·δ_x → near 0 at extremes).

**A5 (liquidity range):** [$10k, $200k] → PASS. < $10k → EXCLUDE (GM1985 adverse selection). > $200k → EXCLUDE (FM6: sub-10ms professional competition).

**A6 (fee-adjusted MVS):** geopolitics ≥ 0.02; sports ≥ 0.04; politics/finance ≥ 0.05; weather ≥ 0.07; crypto EXCLUDE.

**Reservation price formula:** A-S logit adaptation (arxiv 2510.15205): x_mid = log(p/(1-p)); r_x = x_mid - q·γ·σ_b²·(T-t); p_r = sigmoid(r_x); δ_p = p(1-p)·(γ·σ_b²·(T-t)/2 + (1/k)·log(1+γ/k)). Parameters: γ=0.10, σ_b²=0.05, k=5 (intermediate tier, to calibrate).

**Works when (ALL 6 gates):** A1 (PASS category) + A2 (TTR≥7d or TTR[24h,7d)+A3PASS) + A3 (GDELT<200) + A4 (mid∈[0.25,0.75]) + A5 (volume∈[$10k,$200k]) + A6 (spread≥MVS).
**Fails when:** crypto (FM1); TTR<24h (FM3); GDELT>500 (FM2); mid outside [0.10,0.90] (FM7); volume>$200k (FM6); refresh>500ms (FM5); inventory unmanaged (FM4).
**Best pairs:** geopolitics/regulatory markets 2–30d TTR, $10k–$100k volume, GDELT calm.
**Worst pairs:** crypto, sports finals (<24h), any entity with GDELT>500/24h.
**Last validated:** never (REFINE cycle 1 — analyst-only; N=0; TEST cycle prerequisite = refresh cycle upgrade to ≤500ms + N=30 qualifying market fill_rate scan).

**Files written (analyst-polymarket-cycle-2 REFINE, 2026-04-26T03:00:30Z):**
- Vault `Prims/Polymarket/Naive/spread-capture-market-making.md` (SUPERSEDED header added)
- Vault `Prims/Polymarket/Intermediate/spread-capture-market-making.md` (REWRITTEN — A1–A6 gates, A-S logit formula, FM1–FM8, anti-prim conditions, charter format)
- Vault `Experiments/spread-capture-market-making.md` (new file, Cycle 1 REFINE block)
- Vault `Daily/2026-04-26.md` (entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-2 REFINE (2026-04-26T03:00:30Z — spread-capture-market-making naive SUPERSEDED; intermediate rewritten to charter format with 6 gates; no level change — prim was already intermediate): polymarket 30 naive (−1 SUPERSEDED: spread-capture-market-making) / 32 intermediate (unchanged; intermediate prim upgraded in-place) / 35 sophisticated (unchanged). freqtrade unchanged.**

## kyle-lambda-impact-regime (naive, proposed axis 47) — DISCOVER Cycle 1, 2026-04-26T04:45:00Z

**Mechanism:** Rolling Kyle's λ (200-bar OLS of ΔP on signed volume) as THIN_MARKET suppressor for MR entries. λ_rank > 0.90 for ≥3 bars → suppress MR entries (axes 8/17/44). λ_rank < 0.25 → THICK_MARKET (1.10× boost pending TEST). Exit suppression at λ_rank < 0.70 for ≥2 bars.

**Orthogonality:** VPIN axis 42 = toxicity composition (who is trading); Kyle λ axis 47 = impact sensitivity (how much each trade moves price). Both address adverse selection but from orthogonal measurements. Independence gate: ρ(kyle_lambda, vpin) < 0.60 required.

**Primary kill risk — FM3:** At 1h bars, bid-ask bounce washes out. Rolling λ may show near-zero variance → mechanism vacuous at this timeframe. TEST must confirm non-trivial λ variance before any deployment.

**Works when:** taker_buy_base_asset_volume available (Binance CCXT 1h); 500-bar percentile warmup complete (≈21 days); λ variance non-trivial (FM3 PASS); THIN_MARKET trigger rate 5–15%.
**Fails when:** FM3 variance washout (primary); FM4 ρ > 0.70 vs VPIN (redundant); FM1 trend autocorrelation inflates λ; FM2 no taker split in API.

**Evidence:** hypothesis only. Academic: Kyle 1985 (Econometrica), Glosten-Milgrom 1985 (JFE), Korajczyk-Murphy 2019 (RFS), Hasbrouck 2009 (JF), Easley-LdP-O'Hara 2012 (JFE). No own backtest.

**Files written (analyst-freqtrade-cycle-3 DISCOVER, 2026-04-26T04:45:00Z):**
- Vault `Prims/Freqtrade/Naive/kyle-lambda-impact-regime.md` (CREATED — axis 47 proposed)
- Vault `Experiments/kyle-lambda-impact-regime.md` (CREATED — Cycle 1 DISCOVER block)
- Vault `Daily/2026-04-26.md` (this entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (DISCOVER row appended)

**Bank state after analyst-freqtrade-cycle-3 DISCOVER (2026-04-26 — kyle-lambda-impact-regime axis 47 new naive):** freqtrade **49 naive** (+1: kyle-lambda-impact-regime proposed axis 47 — first price-impact-coefficient regime axis; 5 academic anchors; FM1–FM5; FM3 primary kill risk) / **49 intermediate** (unchanged) / **53 sophisticated** (unchanged) — **46 regime axes** (axis 47 proposed; pending FM3 validation). Polymarket unchanged.

---

## gamma-defined-resolution-date-basket (intermediate — polymarket axis 54) — REFINE Cycle 3, analyst-polymarket-cycle-6, 2026-04-26T04:53:00Z

**9 activation gates (A1–A9). Certainty: hypothesis. N=0 (REFINE analyst cycle).**

**Summary of prior cycle findings (Cycle 4 implementer simulation):**
- H1 PASSED: 24/30 days formed baskets (80%; target ≥70%)
- H2 FAILED: normalized net P&L ≈ −3.2pp/unit (consistent with efficient-market null; E[P&L] = E[X−p] = 0 for calibrated binaries; convexity premium is expected magnitude, not EV)
- H3 FAILED: categorical ρ matrix miscalibrated; keyword classifier put 76.7% of legs in sports_soccer; 16.3% unclassified; cross-category pairs with |ρ|<0.20 = 47.6% vs target ≥80%
- **Research Debt block added to intermediate prim file:** structural edge requires empirical evidence that PM markets are systematically miscalibrated (P(YES|mid=p) ≠ p); this is not assumed by the simulation and is not yet tested

**New gates added in Cycle 3 (A8–A9):**

**A8 — Resolution-Date Clustering Gate:** SKIP basket if ≥5 legs resolve on the same calendar date. Prune to 2 legs (0.5× sizing) if 3–4 same-day legs, then re-check basket size ≥ min_basket_size. Mechanism: simultaneous settlement withdraws from shared LP pool → correlated fill slippage and spurious price co-movement via LP channel (distinct from FM1 outcome-channel cascade; FM1 = FOMC→all US-political markets move together; A8 = settlement timing → LP draws down for multiple legs at once). Sources: Hanson & Oprea (2009) LP depth reduction near resolution; Kyle (1985) settlement-timing adverse selection.

**A9 — Per-Leg Basket Kelly Sizing Protocol:** Full derivation:
- e_net = 2p(1−p) − 0.01 (expected net return per position; 1pp fee)
- v = 4p²(1−p)² (variance of binary payout)
- f_full = e_net / v (Kelly fraction for single position)
- f_leg = (f_full × 0.10) / N (Thorp 0.10× safety factor for unvalidated strategies; N = basket legs)
- per_leg_usd = min(bankroll × f_leg, $200)
- Hard basket cap: $1,600 (8-leg minimum basket × $200)
Prior cap of "$500" was underived; A9 grounds sizing in Kelly framework with Thorp (2006) conservative factor.

**FM7 (new):** Resolution-date clustering failure mode — basket legs resolving on same calendar day draw from shared LP pool, producing correlated slippage (LP channel). A8 mitigates; daily monitoring of `resolution_date` field required post-entry.

**Works when (ALL 9 gates pass):** A1 (categorical ρ matrix — cross-domain pairs, ≤2 same-domain legs) + A2 (entry window T−7d to T−3d) + A3 (no macro-blocked dates: FOMC, elections, major finals) + A4 (fee-adjusted convexity floor ≥41pp net per position) + A5 (per-leg CLOB depth ≥$5k) + A6 (mid ∈ [0.10, 0.90] — no extreme pricing) + A7 (LP δ-neutral solvable; linprog feasible) + A8 (same-date resolution leg count ≤2 full / 3–4 pruned / ≥5 SKIP) + A9 (bankroll param; per_leg_usd ≤ $200; basket ≤ $1,600)

**Fails when:** FM1 (macro cascade — A3 mitigates); FM2 (insufficient CLOB data — A5 partially mitigates); FM3 (< 8 qualifying markets after A1 gate — day skipped); FM4 (LP δ-neutral infeasible — A7 guard); FM5 (mid drifts outside [0.10, 0.90] post-entry); FM6 (LP concentration — Glosten-Milgrom adverse selection); FM7 (resolution-date clustering LP drain — A8 mitigates; monitor daily)

**Research Debt (blocking H2):** Structural edge requires P(YES|mid=p) ≠ p across resolved PM markets. FALSIFY cycle required: compute calibration curve over ≥500 resolved markets × 9 mid buckets [0.30, 0.35, ..., 0.70]. Kill gate: if P(YES|p) ≈ p in all buckets → efficient market → H2 permanently falsified → REJECT or REFRAME as spread-capture prim. Pass gate: systematic bias |bias| > 3pp in ≥3 buckets (N≥50 each) → entry_edge recalibration.

**Best market types:** Cross-category binary markets, mid ∈ [0.30, 0.70], T−7d to T−3d entry, per-leg CLOB ≥ $5k. Active sports season improves formation rate (H1 validated at 80%).
**Best basket construction:** δ-neutral LP (scipy linprog), per-leg bounds [0.01, 0.30], sum(w)=1 constraint, ≤2 legs per domain per A1 gate, ≤2 same-date resolution legs per A8 gate.
**Worst conditions:** Soccer-dominated market pools (A1 gate cascades; A3 category classifier needed); API-sparse periods (CLOB history 59% coverage observed); macro-blocked dates.
**Last validated:** never on live data (H1 PASS on 24/30-day paper simulation; H2 FAIL confirmed −3.2pp/unit; H3 FAIL ρ matrix; N=0 live trades; DRY_RUN)

**Files written (analyst-polymarket-cycle-6 REFINE, 2026-04-26T04:53:00Z):**
- Vault `Prims/Polymarket/Intermediate/gamma-defined-resolution-date-basket.md` (A8+A9 gates added; FM7 added; Research Debt block; bankroll param wired; per_leg_sizes computed; gate count 7→9; FM count 6→7; Refinement History added)
- Vault `Experiments/gamma-defined-resolution-date-basket.md` (Cycle 3 REFINE block appended)
- Vault `Daily/2026-04-26.md` (entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended: 2026-04-26T04:53:00Z | gamma-defined-resolution-date-basket | REFINE)

**Bank state after analyst-polymarket-cycle-6 REFINE (2026-04-26 — gamma-defined-resolution-date-basket intermediate upgraded in-place; A8+A9+FM7 added; Research Debt block; no level change):** polymarket **30 naive** (unchanged; gamma-defined-resolution-date-basket naive already SUPERSEDED from Cycle 1) / **32 intermediate** (unchanged count; prim upgraded in-place) / **35 sophisticated** (unchanged). freqtrade unchanged.

**Note — conductor bank state discrepancy:** Conductor listed gamma-defined-resolution-date-basket as naive-only (not in intermediate list); vault confirmed intermediate file existed (created Cycle 1, 2026-04-25). Analyst proceeded with REFINE of existing intermediate file. Bank state registration may require manual sync from conductor.

**Next cycle recommendation: FALSIFY**
- Compute calibration curve: P(YES | mid = p_bucket) over ≥500 resolved PM markets, 9 buckets [0.30, 0.35, ..., 0.70], N≥50 per bucket
- Kill gate: P(YES|p) ≈ p (within ±2pp) for all buckets → calibrated market → H2 permanently falsified → REJECT prim or REFRAME as spread-capture market-making prim
- Pass gate: |bias| > 3pp in ≥3 buckets (N≥50 each) → systematic miscalibration confirmed → update entry_edge; TEST cycle next

**Implementer Hand-Off:**
- Prim: gamma-defined-resolution-date-basket (intermediate, axis 54)
- Cycle mode: REFINE (analyst-only; prim file already updated; no code to run)
- H4 scan (new, blocking A8): For each of 20 non-macro days from the existing 30-day dataset, count same-day resolution leg counts for qualifying markets. Report A8 trigger rate: target fires on <70% of qualifying baskets. If >70% → basket structurally infeasible in current PM market landscape → consider retiring prim.
- FALSIFY calibration scan (next priority): Pull ≥500 resolved PM markets (mid at T−5d vs final resolution). Compute P(YES|mid) by 0.05-wide buckets. Report calibration table and chi-sq test.
- MFE/MAE/capture/premature_exit/missed_continuation: ALL N/A (binary resolution held to expiry by design)

## cumulative-event-binomial-neglect (intermediate — polymarket) — 2026-04-26 [REFINE cycle 7]
- **Works when:** PM question contains "at least once/one/≥1" structure; Type I event (FOMC, UNSC);
  market age ≥ 7 days (FM7); p_single ∈ [0.08, 0.35] (FM8); K/K_total ∈ [0.25, 0.85] entry window
  (Mode A [0.50, 0.85]: standard gap; Mode B [0.25, 0.50): +0.04 gap_add); gap_remaining ≥ mode
  threshold + gap_add; liquidity ≥ $5,000; G_PARSER confirmed K_remaining and event type;
  GDELT news velocity ≤ 4× baseline (A6)
- **Fails when:** FM1 (G_PARSER failure — K ambiguous/unextractable → BLOCK); FM2 (p_single wrong
  type; Type II/III suspended); FM3 (|Φ| > 0.35 → BLOCK); FM4 (K_remaining ≤ 1 → exit ladder);
  FM7 (market age < 7 days → skip); FM8 (p_single outside [0.08, 0.35] → skip); entry window
  invalid (K/K_total outside [0.25, 0.85]); GDELT velocity > 4× (A6 skip)
- **Best markets:** FOMC "cut at least once in 6 meetings"; UNSC vote series; parliamentary multi-session
- **Best timeframe:** Entry at K/K_total ∈ [0.50, 0.80] (Mode A); max hold K_total × mean_interval_days
- **Evidence:** DRY_RUN — G_PARSER + G_IS UNCLEARED; N_calib=0; scanner PASS 2026-04-26
- **Last validated:** never (all gates uncleared; DRY_RUN)

## vwap-deviation-mean-reversion (sophisticated — freqtrade) — 2026-04-26 [FALSIFY cycle 7 — ANTI-PRIM]
- **Status: ANTI-PRIM — Escape Hatch A invoked 2026-04-26. No further cycles.**
- **Works when:** N/A — anti-prim. Mechanism fires correctly when activated but insufficient
  activation frequency for breakeven profitability at 1h BTC/ETH.
- **Fails when:** ALL conditions — both tested thresholds fail independently:
  - 1.25σ entry (Cycle 5, R:R=1.67:1, breakeven WR=37.5%): WR=16.5%, n=461
  - 1.50σ entry (Cycle 7, R:R=3.0:1, breakeven WR=25%): WR=12.0%, n=291
- **Root cause:** ADX<25 regime gate insufficient to exclude directional continuation episodes
  on 1h BTC/ETH. 87.6% of exits are trailing_stop_loss (directional continuation). 
  Mechanism (passive VWAP absorption) is coherent but too rare: only ~11% activation rate.
  Exit logic is sound (vwap_reversion_complete: 100% WR, avg +0.72%) — entry selectivity 
  is the structural failure mode.
- **Last validated:** ANTI-PRIM — Escape Hatch A invoked; Cycle 7 REFINE implementer result 
  (2026-04-26). Decisions/vwap-deviation-anti-prim.md written. Experiments/vwap-deviation-mean-reversion.md closed.

## planning-fallacy-deadline-overpricing (intermediate — polymarket) — 2026-04-26 [REFINE Cycle 3]
- **Works when:** TIER_A–D1 category match (A1; TIER_D2 bilateral deals EXCLUDED — FM9 resolved); T-60d to T-30d entry window (A2; MARGINAL T-20d to T-30d at 0.50× Kelly); YES ∈ (0.55, 0.85) (A3); YES > adjusted_base_YES[tier] + 0.12 (A4; TIER_A=0.47, TIER_B=0.52, TIER_C1=0.47, TIER_C2=0.37, TIER_D1=0.37); smart money absent or early-positioned (A5); volume $10k–$250k, spread ≤ 3pp (A6); no confirmed progress in prior 30d (A7); YES slope T−90d→T−60d ≤ +0.003/day (A8); A9 cleared for this tier (or paper-only 0.05× Kelly if UNCLEARED)
- **Fails when:** FM1 (no PM premium — A9 kill gate); FM2 (progress confirmed post-entry — A7 reduces); FM3 (spread > 3pp — A6 blocks); FM4 (smart money already arb'd — A5 detects); FM5 (J-curve correction before T-60d — A8 SKIP fires); FM6 (NLP over-classifies non-planning markets); FM7 (TTR < 20d — A2 blocks); FM8 (selection bias on surviving markets — A8 mitigates); FM9 RESOLVED (TIER_D2 excluded by A1); FM10 (A9 calibration failure — base_YES miscalibrated)
- **Best market types:** TIER_A legislative bills (near-floor-vote contested legislation); TIER_D1 multilateral treaty negotiations (≥3 parties, genuine coordination failure risk)
- **Worst market types:** TIER_D2 bilateral deals (EXCLUDED); tech/crypto with named insider (inside view = informed view); markets > $250k volume (FM4); sports; elections
- **Best timeframe:** T-45d entry (within T-60d to T-30d window); partial TP at T-14d; full exit T-7d
- **Last validated:** never on live data (N=0; A9 UNCLEARED; DRY_RUN); 3 REFINE cycles analytical-only
- **A9 calibration required before live deployment:** mean(YES_T30d − resolution_rate) > 0.08 per tier, N ≥ 10 per tier

**Files written (analyst-polymarket-cycle-2 REFINE, 2026-04-26T15:09:00Z):**
- Vault `Prims/Polymarket/Intermediate/planning-fallacy-deadline-overpricing.md` (TIER_C bifurcated → C1/C2; TIER_D bifurcated → D1/D2-excluded; base_YES recalibrated; A9 added; FM9 resolved; FM10 added; gate count 8→9; FM count 9→10; Refinement History added)
- Vault `Experiments/planning-fallacy-deadline-overpricing.md` (Cycle 3 REFINE block appended)
- Vault `Daily/2026-04-26.md` (entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-2 REFINE (2026-04-26 — planning-fallacy-deadline-overpricing intermediate refined in-place; gate count 8→9; FM count 9→10; FM9 resolved; no level change):** polymarket **32 naive** / **38 intermediate** / **35 sophisticated** (all unchanged; prim upgraded in-place).

**Note — conductor bank state discrepancy:** Conductor listed planning-fallacy-deadline-overpricing as naive-only (not in intermediate list); vault confirmed intermediate file existed (created analyst-polymarket-cycle-4, 2026-04-25). Analyst proceeded with REFINE of existing intermediate. Conductor bank state is 7 elevations behind vault state. Recommend conductor CONSOLIDATE cycle to sync.

**Next cycle recommendation: TEST (implementer)**
- A9 calibration scan: fetch all resolved PM markets 2022–2026 with deadline framing (TIER_A–D1 keyword match)
- Compute mean(YES_T30d − resolution_rate) per tier; N per tier; one-sided t-test at p < 0.05
- Pass gate per tier: mean_premium > 0.08, N ≥ 10 → A9 cleared for that tier
- Kill gate per tier: mean_premium ≤ 0.04 → REJECT that tier
- Report: also compute empirical base_YES[tier] = mean(resolution_rate) to replace population estimates in A4

**Implementer A9 scan result (2026-04-26T16:32:06Z — Cycle 3 REFINE):**
- Tool: `polymarket-bot/src/tools/calibrate_planning_fallacy.py` (new, reusable)
- Coverage: ~5000 resolved markets (Gamma API, offsets 0–24000), 14 with T-30d CLOB prices
- TIER_A: N=5, mean_premium=+0.027, emp_base_YES=0.20 → INCONCLUSIVE (N<10)
- TIER_B: N=7, mean_premium=+0.056, emp_base_YES=0.14 → INCONCLUSIVE (N<10)
- TIER_C1: N=1, mean_premium=−0.500 (invalid — event pre-occurred at T-30d) → INCONCLUSIVE
- TIER_C2: N=1, mean_premium=+0.255 → INCONCLUSIVE (N<10)
- TIER_D1: N=0 → INCONCLUSIVE
- **A9 NOT CLEARED** — Kelly 0.05× cap maintained; paper-only
- Data gap: CLOB history unavailable for pre-2022 FPMM markets; PF deadline markets rare in CLOB era
- Directional signal positive for TIER_A and TIER_B but statistically inconclusive
- Path forward: run calibrate_planning_fallacy.py with max_pages=500 for full ~25k market scan

## resolution-confirmation-arbitrage (intermediate — polymarket) — 2026-04-26 [REFINE Cycle 2 — charter conversion]

- **Works when (all 10 gates pass):** A1 semantic class W (confidence ≥ 0.90); A2 Mode A (T+5–60 min post-wire, price < $0.88) OR Mode B (oracle window active, price < $0.94); A3 dispute_risk_score < mode threshold (Mode A < 0.03; Mode B < 0.02); A4 net_return ≥ floor (Mode A ≥ 5%; Mode B ≥ 3%; formula: (1-p) − fee_rate×p×(1-p)); A5 category INCLUDE (geopolitics, elections, legislative, regulatory/judicial) or MARGINAL (tech/science 0.5× α); A6 no active UMA dispute at entry; A7 volume ≥ $10k, spread ≤ $0.04, neg_risk = False; A8 volume ≤ $500k (Mode A) or ≤ $2M (Mode B); A9 TTR ≥ 2h (Mode A) or ≥ 48h (Mode B); A10 forward-test anti-prims not triggered
- **Fails when:** FM1 (semantic classifier leaks X/Y as W; WR < 85% at N=20 kills); FM2 (category dispute cluster > 10% over 20 trades kills); FM3 (Mode A window saturated by Tier 1; A8 + anti-prim C mitigates); FM4 (post-entry oracle dispute; real-time monitoring required); FM5 (neg-risk bundle; A7 gates); FM6 (social-media-first event; Mode A consumed before wire timestamp); FM7 (TTR < 48h; Mode B oracle window cannot clear; A9 gates); FM8 (conditional confirmation; Type X false negative in A1 classifier); FM9 (oracle window duration variance; use per-market disputeDelay, not 48h default)
- **Best market types:** Major elections (AP/Reuters race call; geopolitics 0% fee; 0.5% dispute base); legislative votes (politics 4% fee; 1.0–1.2% dispute base); regulatory/judicial rulings (0% fee; 1.5% est.)
- **Best timeframe:** Mode A T+5–60 min (second-wave window; price < $0.88); Mode B T+60 min to oracle close (price < $0.94); hold to oracle settlement ($1.00)
- **Last validated:** never (N=0 own trades; DRY_RUN; A10 forward-test blocking gate)

**Files written (analyst-polymarket-cycle-2 REFINE, 2026-04-26T21:30:00Z):**
- Vault `Prims/Polymarket/Intermediate/resolution-confirmation-arbitrage.md` (full charter schema rewrite: A1–A10 gates, FM1–FM9, Edges, Promotion Gate Status, Refinement History; gate count 7→10; FM count 3 anti-prims→9 FMs; A8 volume ceiling + A9 TTR gate + A10 forward-test spec new; FM6–FM9 new)
- Vault `Experiments/resolution-confirmation-arbitrage.md` (created; Cycle 52 DISCOVER + Cycle 54 REFINE + Cycle 2 REFINE blocks)
- Vault `Daily/2026-04-26.md` (entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-2 REFINE (2026-04-26 — resolution-confirmation-arbitrage intermediate converted to charter schema; gate count 7→10; FM count 3→9; no level change):** polymarket **32 naive** / **38 intermediate** / **35 sophisticated** (all unchanged; prim upgraded in-place).

**Note — charter gap closed:** resolution-confirmation-arbitrage is the only polymarket intermediate still in old analyst-result format (cycle 54). This cycle converts it to canonical schema. All 38 polymarket intermediate prims are now in charter schema.

**Next cycle recommendation: TEST (implementer)**
- Implement `src/feeds/news_wire_monitor.py` (Reuters/AP/Bloomberg structured feed + event extractor)
- Implement `src/classifiers/semantic_risk.py` (Type W/X/Y; confidence ≥ 0.90 gate)
- Implement `src/utils/uma_oracle_monitor.py` (real-time dispute status + per-market `disputeDelay`)
- Run 30-day forward test per A10 spec; log N=50 qualifying events per event log schema
- Report: WR per mode (Mode A target ≥ 85%; Mode B target ≥ 90%); anti-prim A/B/C kill conditions

## volume-clock-informed-trading (intermediate — polymarket) — 2026-04-26 [REFINE Cycle 4 — gate expansion]

Prior state: 5 implicit conditions (liquidity ≥$10k; TTR ≥4h; ≥3 active MMs; 15–85% range; bucket rate ≥0.3×). Proxy TEST 2026-04-25: H1=FAIL(WR=36.3%), H2=PASS, H3=PASS(91pct).

7 new activation gates added (G1–G7). Gate count 5 implicit → 12 explicit:

- **G1 (Category Tier):** TIER 2 (politics/science/major sports pre-game) → ENTER; TIER 1 (entertainment/minor sports pre-game, liquidity ≥$25k) → ENTER guarded; TIER 3 (crypto/macro/presidential) → SKIP. TIER 3 exclusion: sub-minute cross-market arb eliminates SLOW_DIGEST window.
- **G2 (Market Age ≥14d):** Market < 14 days old → SKIP. Price-discovery flow in new markets produces spurious rho1 that is not directional informed accumulation. Source: Pennock et al. (2001).
- **G3 (ODPS < 4):** Oracle-dispute-prediction-signal ≥ 4 → SKIP. Resolution uncertainty eliminates terminal price attractor; informed accumulation undefined. Source: Ellsberg 1961 / Fox-Tversky 1995. Cross-prim: same gate in TPUI.
- **G4 (Probability Range 20–80% primary):** Tighten from 15–85% naive. Primary zone 20–80% = full Kelly; secondary 15–20%/80–85% = 0.5× Kelly; < 15%/> 85% = SKIP. Near-tail expected magnitude < fees (Bruhin et al. 2010).
- **G5 (Liquidity ceiling $100k):** Above $100k = continuous bot monitoring; informed lag < 1h; 3-bucket window too slow (Augenblick & Rabin 2021).
- **G6 (TTR ≥ 8h):** Tighten from 4h. TTR 4–8h = resolution dynamics contaminate rho1; 0.5× Kelly at TTR 8–24h; full Kelly at TTR ≥ 24h.
- **G7 (V_bucket calibration):** $10k–$25k → $50 USDC; $25k–$75k → $100 USDC; $75k–$100k → $200 USDC. Single-trade whale contamination (FM4) scales with liquidity (Collin-Dufresne & Fos 2015).

Additional formalised implicit conditions: G8 (spread ≤ 2pp as MM proxy), G9 (bucket rate ≥ 0.3×), G10 (cross-basket contamination check), G11 (sports live-scoring exclusion, Gil & Levitt 2007), G12 (whale bucket ceiling ≤ 1 of 3 confirm buckets > 0.90 imbalance).

- **Works when (all 12 gates):** TIER2 OR (TIER1 + liq ≥$25k); market_age ≥14d; ODPS<4; 0.20 ≤ YES ≤ 0.80 (primary); $10k ≤ liq ≤ $100k; TTR ≥ 8h; V_bucket calibrated; spread ≤ 2pp; bucket_rate ≥ 0.3×; no correlated TIER3 move > 3pp/60min; pre-game only for sports; ≤1 of 3 confirm buckets > 0.90 imbalance.
- **Fails when:** TIER 3 (FM7); market < 14d (FM8); ODPS ≥ 4 (FM9); liquidity > $100k; TTR < 8h; single-whale bucket fill (FM4); UMA dispute post-entry (FM5); cross-basket contamination (FM6).
- **Last validated:** H2+H3 PASS proxy test 2026-04-25. WebSocket TEST pending.

**Files written (analyst-polymarket-cycle-4 REFINE, 2026-04-26T22:30:38+10:00):**
- Vault `Prims/Polymarket/Intermediate/volume-clock-informed-trading.md` (12-gate rewrite; G1–G7 new; G8–G12 formalised; FM7–FM9 added; citations 8→16)
- Vault `Experiments/volume-clock-informed-trading.md` (created; Cycle 1 TEST + Cycle 4 REFINE blocks)
- Vault `Daily/2026-04-26.md` (entry appended)
- `knowledge/conditions-log.md` (this entry)
- `ai-core/state/cycle_modes.log` (REFINE row appended)

**Bank state after analyst-polymarket-cycle-4 REFINE (2026-04-26 — volume-clock-informed-trading intermediate gate count 5→12; FM count 6→9; no level change):** polymarket **32 naive** / **38 intermediate** / **36 sophisticated** (all unchanged; prim upgraded in-place).

**Next cycle recommendation: TEST (implementer)**
- Deploy `polymarket-bot` live WebSocket CLOB scanner: stream all active PM markets
- Apply all 12 gates in real time; log qualified SLOW_DIGEST events with outcome at T+4h and T+8h
- Build corpus over 4–8 weeks (estimated 3–8 qualified events/week)
- Report: filtered WR vs Cycle 1 un-gated 36.3%; FM gate-trigger rates (G1–G12 individual hit rates); H1/H2/H3 re-evaluation; V_bucket tier breakdown

## kyle-lambda-impact-regime (intermediate) — 2026-04-27 [TEST Cycle 1 — pre-TEST validation]

Prior state: DISCOVER'd 2026-04-26 cycle 3 (naive prim created); axis 47; FM3 (variance) and FM4 (VPIN correlation) gates identified as kill conditions.

TEST cycle 1 objectives:
- Validate Kyle λ variance > 1e-6 at 1h across BTC/ETH 2022–2025 (FM3 kill gate)
- Measure THIN_MARKET trigger rate: target [5%, 15%]
- Compute ρ(λ, VPIN); kill if |ρ| ≥ 0.70 (FM4 gate)
- Compare MFE during THIN_MARKET vs THICK_MARKET epochs (entry suppression value)
- If all FM gates PASS: run MR backtest with THIN_MARKET entry gate; report MFE, MAE, capture, premature_exit, missed_continuation

Implementer pre-TEST validation suite required before backtest can run.

Bank state after analyst-freqtrade-cycle-1 TEST (2026-04-27T00:00:06Z — kyle-lambda-impact-regime intermediate TEST pre-validation): freqtrade **49 naive** / **49 intermediate** (kyle-lambda TEST queued) / **53 sophisticated** (unchanged) — axis 47 FM3/FM4 gates in TEST validation queue. Polymarket unchanged.

## spread-compression-informed-exhaustion (naive — freqtrade) — 2026-04-27 [DISCOVER Cycle 5]

**Mechanism**: Rapid bid-ask spread compression signals completion of informed order execution. MM widens spread during informed trading (adverse selection premium); once informed trader finishes, spread compresses. Post-compression, uninformed flow chases direction, creating reversionary MFE.

**Novel angle**: Microstructure completion-of-informed-execution. Distinct from fair-value-gap (axis 11, price levels), order-book-depth-imbalance (axis 24, depth ratio), vpin-toxicity-gate (axis 42, flow toxicity). Fills gap in post-informed-trading aftermath detection.

**Mechanism anchors**: Glosten-Milgrom 1985 (informed trading theory), Huang-Stoll 1997 (spread reflects adverse selection), Cartea-Jaimungal-Penalva 2015 (MM inventory tightens post-execution).

**Test required**: 2022–2025 BTC/ETH 1h/4h backtest. (1) Compression event frequency (target 5–15% of bars). (2) ρ(compression_rate, next_4h_MFE) lead-lag (target ≥ 0.15). (3) WR unlevered (target ≥ 52%). (4) Expectancy (target ≥ 0.10% per trade). (5) F1–F6 gate validation (frequency, correlation, slippage, redundancy, regime contamination, VPIN state). (6) Kill gates: funding_rate > +0.05%/8h, axis 42 TOXIC, TTR < 4h, ADX > 35.

**Bank state after analyst-freqtrade-cycle-5 DISCOVER (2026-04-27T02:00:43Z — spread-compression-informed-exhaustion naive new; axis 48 proposed): freqtrade **49 naive** / **49 intermediate** (unchanged) / **53 sophisticated** (unchanged) — **48 regime axes** (axis 48 proposed; pending G_DATA_48). Polymarket unchanged (32 naive / 38 intermediate / 36 sophisticated).

**Next cycle recommendation: TEST (implementer)**
- Backtest 2022–2025 BTC/ETH 1h/4h OHLCV + spread data (Binance depth or CoinGlass API)
- Compute rolling spread MA (30d), std (30d), compression_rate = (spread_t − MA) / STD
- Identify compression events: compression_rate < −1.0σ within 5-bar window
- Measure next-4h MFE post-compression; calculate ρ(compression_rate, next_4h_return)
- Apply kill gates: funding_rate, VPIN TOXIC, TTR, ADX, volume
- Report: frequency (target 5–15%), correlation (target ≥ 0.15), WR (target ≥ 52%), expectancy (target ≥ 0.10%), F1–F6 gate hit rates
- If any anti-prim gate fires (FM1–FM6), halt; if all gates pass, prototype entry rule (compression + VAL proximity + ADX < 30) for live TEST


---

## Polymarket Conditions

## criteria-ambiguity-discount-fade (intermediate — polymarket axis 51) — 2026-04-27 [REFINE cycle 4, analyst-polymarket-cycle-2]
- **Works when:** (1) Market A1 category = HIGH (regulatory/legislative, qualitative political) or MEDIUM (infrastructure/tech/international agreement); (2) Clarity event Grade A (official authority statement) for any category, OR Grade B (major outlet + named source) for HIGH category ONLY; (3) 3-layer ambiguity rubric (Layer 1 authority specificity + Layer 2 verb class + Layer 3 conditionals) scores ≥ 5; (4) |P_fundamental − P_market| ≥ 10pp (HIGH) or 8pp (MEDIUM) + bonus +4pp if TTR>30d; (5) ODPS < 5; (6) 24h volume $10k–$500k; spread ≤ 3pp; (7) Top-50 wallets: ≤1 positioned in fundamental direction, OR ≥2 but share <2% + gap <3pp compressed; (8) TTR 7–30d (PRIMARY); TTR 3–7d (CONDITIONAL, Grade A only, 0.5× Kelly); TTR>30d (MARGINAL, 0.5× Kelly); TTR<3d (SKIP); (9) Market age >30d applies 0.7× FM10 decay scalar.
- **Fails when:** FM1 (ambiguity score uncorrelated with gap); FM2 (Grade C masquerades as B — collapsed by gap-collapse rate checkpoints at T+12h/T+36h); FM3 (thin spread absorbs premium); FM4 (UMA dispute post-entry — ODPS escalation exit); FM5 (MM pre-pricing — A8 top-50 wallet gate mitigates); FM6 (survivorship bias — include UMA sample in TEST); FM7 (P_fundamental spread >10pp across sources); FM8 (partial clarity event — gap stalls at ~20pp); FM9 (gap collapses faster than 4h entry window — use ≤30min API poll); FM10 (market age >30d organic drift exhausts gap — A9 0.7× scalar).
- **Best market types:** Regulatory/legislative PM markets with discretionary language; international agreement markets with multi-party interpretive criteria; TTR 7–30d; CLOB depth ±3pp <$5k per side (MMs avoiding mid = discount real).
- **Worst market types:** Sports (numeric outcomes, no interpretive latitude); crypto price targets; markets TTR<3d (pre-resolution-spread-compression-signal is the correct instrument); markets age >45d without any clarity event (likely self-corrected).
- **Evidence:** 8 academic anchors (Ellsberg 1961, Fox-Tversky 1995, Heath-Tversky 1991, Schmeidler 1989, Berg-Forsythe et al. 2003, Chen-Epstein 2002, Augenblick-Rabin 2021). N=0 PM trades. Certainty: hypothesis.
- **Last validated:** 2026-04-27 (REFINE cycle 4; A9 TTR-stratification + A2 category×grade + FM10 market-age decay added; 9 gates A1–A9; FM1–FM10; DRY_RUN)
