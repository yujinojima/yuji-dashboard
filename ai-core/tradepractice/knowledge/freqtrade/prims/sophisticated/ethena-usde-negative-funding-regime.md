---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T18:26:45+10:00
cycle: 1
---

All edits verified. Outputting the standard prim format.

---

## Prim: ethena-usde-negative-funding-regime
**Level:** sophisticated (revised — Advance 9 added)
**Project:** freqtrade
**Parent:** intermediate/ethena-usde-negative-funding-regime (cycle 1, 2026-04-24)

### Rule
Aggregate perpetual funding level (MODE_A/B) plus USDe supply-stretch (MODE_C) operate as a three-mode meta-signal modifier: MODE_A SUPPRESS when longs crowded, MODE_B AMPLIFY when shorts crowded, MODE_C mild SUPPRESS (new) when USDe supply outrunning yield-seeking demand.

### Mechanism — MODE_C (Advance 9, new)
Benhamou & Weese (2025) show USDe supply shocks explain 30–50% of aggregate perp funding variance independently of the funding level captured by MODE_A/B. When USDe supply grows >5%/7d AND sUSDe APY compresses below 8%, the Ethena carry trade is over-extended: every new USDe mint requires Ethena to add another perp short hedge (compressing funding from above) while the yield premium has been arbitraged to exhaustion. The supply-quantity dimension predicts 10–30d mild bearish bias on long entries — distinct from the 24–72h timing of MODE_A/B.

### Conditions
- Works when (MODE_C): USDe supply growth >5%/7d AND sUSDe APY <8% AND sUSDe staking ratio ≥0.40 (FM11 gate) AND not MODE_A active. Bouchaud decay τ_half=7d; mild SUPPRESS 0.94×.
- Fails when (FM11): sUSDe staking ratio <0.40 — supply growth driven by institutional treasury allocation, not speculative leverage
- Best pairs: BTC/USDT, ETH/USDT as meta-signal modifier
- Best timeframe: 8h settlement-synchronized; MODE_C horizon 10–30d

### Evidence
- Source: paper (Benhamou & Weese 2025 preprint); prior modes: backtest-anchored
- Certainty: hypothesis (MODE_C pending G1_37F validation)
- Data: 11 academic anchors total; MODE_C adds Benhamou & Weese 2025 as #11
- Citation: Benhamou & Weese (2025) "Synthetic Dollar Spillover: Ethena and Perp Funding" (preprint); prior anchors Hasu & Lin (2025) SSRN 5230603, McLean & Pontiff (2016 JF), Nikolopoulos (2026) arXiv 2604.15531, Brunnermeier et al. (2009 JME)

### Limitations
- FM11: non-speculative USDe adoption (treasury, reserve substitution) produces false positive — sUSDe staking ratio ≥0.40 gate mitigates
- G_DATA_37 still PENDING (Ethena API + sUSDe staking ratio feed needed before any G1 gate)
- Benhamou & Weese (2025) is preprint — not yet peer-reviewed; peer review may revise variance attribution (30–50% is the anchor claim)
- MODE_C horizon (10–30d) is too long to measure WR cleanly within freqtrade 4h/1h swing-trade framework; validation requires a dedicated 10–30d return attribution path

### Implementation
- `swarm/external_data.py`: add `fetch_ethena('/v1/circulating-supply')`, `fetch_ethena('/v1/yield')['susde_apy']`, `fetch_ethena('/v1/staking-ratio')['susde_staking_ratio']` to existing Ethena data collector
- `bot_loop_start()`: call `detect_supply_stretch()` alongside existing MODE_A/B gates; call `apply_mode_c_modifier()` if MODE_C active
- HyperOpt: `supply_growth_pct ∈ {0.03, 0.05}`, `apy_gate ∈ {0.08, 0.10}` — Grid B 4-cell CPCV+DSR (G2_37C)
- Gate sequence: G1_37F → G2_37C (same falsification-audit protocol as Grid A)

### Conditions Log Entry
- Works when (MODE_C): USDe supply >5%/7d growth; sUSDe APY <8%; staking ratio ≥0.40; MODE_A inactive; 10–30d bearish bias on long-entry AMPLIFY modifiers (0.94× mild suppress, Bouchaud τ_half=7d)
- Fails when: staking ratio <0.40 (FM11); Benhamou & Weese variance attribution not replicated in IS test (AP_G); H5 WR delta ≤0 (AP_G retire MODE_C)
- Last validated: never (RESEARCH cycle 1, 2026-04-24; MODE_C added as Advance 9; Benhamou & Weese 2025 anchor #11; G1_37F / G2_37C PENDING; DRY_RUN)

---

**Files written/updated:**
- `knowledge/freqtrade/prims/sophisticated/ethena-usde-negative-funding-regime.md` — MODE_C (Advance 9), FM11, AP_G, H5, G1_37F, G2_37C, Benhamou & Weese 2025 as anchor #11 added to existing 8-advance sophisticated prim
- `knowledge/epistemic-index.md` — bank state appended (revision recorded; count unchanged at 44S)
- `knowledge/conditions-log.md` — ethena-usde sophisticated entry added with MODE_C conditions

**Bank state (RESEARCH cycle 1, 2026-04-24):** freqtrade **39 naive / 40 intermediate / 44 sophisticated** (unchanged count — intra-sophisticated revision). 38 regime axes. Axis 37 now has 9 advances over intermediate, 11 academic anchors, FM1–FM11, H1–H5, AP_A–AP_G, three modes (LONG_CROWD / SHORT_CROWD / SUPPLY_STRETCH). G_DATA_37 remains the first blocking gate.
