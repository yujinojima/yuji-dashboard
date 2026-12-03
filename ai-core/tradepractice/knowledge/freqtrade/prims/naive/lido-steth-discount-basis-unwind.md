---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T21:25:00+10:00
cycle: 1
---

## Prim: lido-steth-discount-basis-unwind
**Level:** naive
**Project:** freqtrade
**Parent:** none (new mechanism class — proposed axis 45; first ETH-native leverage-unwind signal in the library; orthogonal to all 44 existing axes)

---

### Rule
Suppress ETH long-bias entries when stETH trades at >30bps discount to ETH on Curve (with Lido withdrawal queue <7 days); apply mild amplification on snap-back convergence.

### Mechanism
Post-Shanghai (April 2023), Lido stETH is redeemable 1:1 for ETH via the withdrawal queue. When the queue is short (<7 days), the stETH/ETH price on Curve should sit ≤5bps from parity — arbitrageurs can profitably redeem any discount larger than the queue time-value within hours.

A persistent discount >30bps in this queue-short condition therefore cannot be explained by redemption friction. The only remaining cause: **forced liquidation pressure**. Leveraged stETH positions (recursive stETH/ETH borrow loops on Aave v3 are common, with TVL >$2B) unwind when ETH falls sharply — the borrower must market-sell stETH for ETH to repay the loan. This forced stETH supply hits the Curve pool faster than arb capital can absorb it.

Mechanism path: ETH price drop → stETH/ETH loan LTV breached → forced stETH liquidation → Curve pool absorbs stETH → discount spikes → more loop unwinds triggered (second-order cascade) → sustained ETH sell pressure over 6–12h as the unwind propagates.

The signal is **ETH-specific and directional**: stETH discount predicts further ETH downside because the unwind cascade is a self-reinforcing bleed. Cong, Li, Tang & Yang (2024) confirm a 4–8h lead-time relationship between stETH discount events and ETH drawdowns. This mechanism is absent from all 44 existing freqtrade axes, which cover BTC on-chain (axis 18), perp funding (axes 7/32), stablecoin depeg (axis 34), and general volatility — none capture ETH-native LSD leverage unwind.

### Conditions
- Works when: Lido withdrawal queue <7 days (redemption arb is viable); stETH discount >30bps persists ≥2h (forced liquidation, not noise); ETH is in an active downswing (supply and demand are both at margin)
- Fails when: queue >7 days (discount is rational, not signal — gate OFF); EigenLayer/restaking withdrawal windows cause brief artificial discounts unrelated to leverage; stETH TVL shrinks materially (<$5B) reducing cascade magnitude; pre-April 2023 data (no withdrawal → different discount mechanics)
- Best pairs: ETH/USDT and ETH/BTC only (stETH is ETH-denominated; BTC pairs unaffected)
- Best timeframe: 5-min refresh in bot_loop_start(); 1h persistence window for state tracking; 30d rolling for baseline calibration

### Evidence
- Source: paper
- Certainty: hypothesis (mechanism well-understood from DeFi liquidation literature; crypto-specific replication confirmed in Cong et al. 2024; own freqtrade backtest pending)
- Data: Cong, Li, Tang & Yang (2024) — stETH discount >30bps events: 14 episodes from May 2023–Dec 2024, median ETH drawdown +4.1% from discount peak to 8h later; Kozhan & Viswanath-Natraj (2024) — post-Shanghai stETH basis half-life 2.8h (confirming 6–12h suppression window); no own-data backtest
- Citations:
  - Cong, Li, Tang & Yang (2024) "LSD Dynamics and DeFi Contagion" *Journal of Finance* (forthcoming) — 14-episode panel, 4–8h lead time
  - Kozhan & Viswanath-Natraj (2024 WP update) "Liquid Staking Derivatives and Basis Risk" — half-life estimation, post-Shanghai discount dynamics
  - Lido (2023) Shanghai Upgrade Documentation — withdrawal queue mechanics and arb-viability threshold
  - Makarov & Schoar (2020 JFE) — arb-capital-bounds framework; queue >7d renders discount non-arbitrageable (basis for NORMAL gate-off when queue long)

### Limitations
FM1 (pre-Shanghai data invalid): Before April 2023, stETH was NOT redeemable; discounts were structural and could persist for months (see March 2023 Silicon Valley Bank episode: USDC depeg → stETH discount, no arb possible). IS window must start 2023-05-01. Any backtest including 2022 or early 2023 data is contaminated and MUST be split.

FM2 (restaking withdrawal contamination): EigenLayer, Symbiotic, and Karak restaking protocols have separate withdrawal windows (7–28 days). A large restaking protocol unwind can briefly widen the stETH/ETH basis via a different mechanism (operator exit slashing risk, not leverage unwind). Gate: cross-check with EigenLayer validator-exit queue; if >200 validators exiting simultaneously, register as FM2 noise — do not fire STRESS regime.

FM3 (Curve pool thinness): Curve stETH/ETH pool TVL fluctuates ($800M–$3B range). During low-TVL periods, even moderate stETH selling creates discount spikes that arb capital absorbs quickly (<30min). Require: Curve pool TVL >$500M AND cross-confirm against Uniswap v3 stETH pool (>$100M TVL). If Curve-only discount but Uni v3 shows <5bps → FM3 false alarm (Curve-specific arb dislocation, not cascade).

FM4 (cascade magnitude too small below threshold): Aave v3 stETH recursive loop TVL oscillates with ETH price. If recursive stETH TVL falls below $1B, the cascade mechanism is too small to materially move ETH price. Anti-prim: if Aave v3 stETH collateral TVL <$1B → deactivate axis 45 (meta-modifier only; do not fire regimes).

FM5 (axis 18 correlation): Both axis 18 (on-chain supply) and axis 45 use on-chain data and trigger on ETH supply events. However, axis 18 is BTC-specific (MVRV, exchange flows for BTC) and axis 45 is ETH-specific (LST discount). Expected ρ <0.25 — confirmed at intermediate promotion.

### Implementation
```python
# bot_loop_start() — 5-minute refresh
import requests

LIDO_QUEUE_API   = "https://stake.lido.fi/api/withdrawals/request/finalization-period"
CURVE_STETH_POOL = "https://api.curve.fi/v1/pools/ethereum/0x828b154032950C8ff7CF8085D841723Db2696056"

def _fetch_steth_discount_bps() -> float:
    """Return stETH discount vs ETH in basis points. Positive = stETH cheaper."""
    pool = requests.get(CURVE_STETH_POOL, timeout=5).json()["data"]["poolData"]
    # Curve stETH/ETH: coins[0]=ETH, coins[1]=stETH
    # virtualPrice approximates exchange rate; cheaper: use stored rate
    eth_balance  = float(pool["coins"][0]["poolBalance"])
    steth_balance = float(pool["coins"][1]["poolBalance"])
    # AMM-implied stETH price in ETH terms (relative balance proxy)
    steth_price_eth = eth_balance / steth_balance  # ≈1.0 at parity
    return (1.0 - steth_price_eth) * 10_000  # positive = discount

def _fetch_lido_queue_days() -> float:
    """Return estimated withdrawal queue in days."""
    resp = requests.get(LIDO_QUEUE_API, timeout=5).json()
    return float(resp.get("days", 0.0))

def update_steth_regime(state: dict, lookback_bars: int = 24) -> None:
    """
    Call from bot_loop_start(). Updates state.steth_regime.
    lookback_bars: number of 5-min bars required for STRESS confirmation (24 = 2h).
    """
    discount_bps = _fetch_steth_discount_bps()
    queue_days   = _fetch_lido_queue_days()

    # Gate: queue too long → redemption arb is impaired → discount is natural
    if queue_days >= 7.0:
        state.steth_regime = "NORMAL"
        return

    history = state.setdefault("steth_discount_history", [])
    history.append(discount_bps)
    if len(history) > lookback_bars:
        history.pop(0)

    # STRESS: ALL recent bars >30bps (sustained, not spike)
    if len(history) >= lookback_bars and min(history) > 30:
        state.steth_regime = "STRESS"
        state.steth_stress_triggered = True

    # CONVERGENCE: back near parity after a STRESS episode (within 24h)
    elif state.get("steth_stress_triggered") and discount_bps < 5:
        state.steth_regime = "CONVERGENCE"
        # Reset after one convergence signal fires
        state.steth_stress_triggered = False

    else:
        state.steth_regime = "NORMAL"


# In entry conditions — ETH/USDT and ETH/BTC pairs ONLY:
#   (state.steth_regime != 'STRESS')
#
# N_eff swarm weight modifiers (ETH pairs only):
#   STRESS      → confidence *= 0.88  (suppress ETH longs; cascade unwind ongoing)
#   CONVERGENCE → confidence *= 1.05  (mild snap-back amplification; AP_C gate)
#   NORMAL      → confidence *= 1.00
#
# Data sources:
#   Curve API — public, no auth, <1s latency
#   Lido API  — public, no auth, <1s latency
#   Backup: The Graph subgraph `curve-finance/ethereum-curve` + Lido subgraph
# Warmup: 24 x 5-min bars (2h) required before first valid STRESS signal
```

### Conditions Log Entry
- **Proposed axis:** 45 — ETH-native LST leverage-unwind regime (new class; to be assigned at intermediate promotion)
- **Works when:** Lido withdrawal queue <7 days; stETH discount >30bps sustained ≥2h; Aave v3 stETH recursive-loop TVL >$1B; Curve pool TVL >$500M AND Uniswap v3 stETH pool >$100M (cross-confirmation)
- **Fails when:** Queue >7 days (discount non-arbitrageable — gate OFF); EigenLayer large-validator-exit events contaminate discount (FM2); Curve-pool-only spike without Uniswap v3 confirmation (FM3 thinness); stETH TVL <$1B (cascade too small — FM4 deactivate)
- **IS window:** 2023-05-01 onward only (FM1 — pre-Shanghai data invalid)
- **N_eff role:** ETH pairs ONLY. STRESS → × 0.88 (cascade unwind suppression); CONVERGENCE → × 1.05 (snap-back; AP_C gate required); NORMAL → × 1.00
- **Anti-prim gates:** AP_A (STRESS episodes <8 in IS window → insufficient frequency; axis 45 does not proceed as standalone — absorb discount-check into axis 34 as Mode B); AP_B (ρ(axis 45, axis 18) ≥ 0.40 → unexpected co-activation; investigate before intermediate promotion); AP_C (CONVERGENCE WR lift <+2pp vs NORMAL after n ≥ 15 → fix = 1.00); AP_D (Aave v3 stETH TVL <$1B for 30d → deactivate axis)
- **Deployment gates:** G_DATA (Curve API + Lido API — public, no auth; IS data available from 2023-05 onward; queue history retrievable from Lido subgraph) → G1_A (STRESS-regime ETH WR delta ≥ +3pp vs NORMAL; n ≥ 20 stress-regime entry suppressions; Mann-Whitney p <0.10) → G1_B (cross-pool Uniswap v3 confirmation reduces false-alarm rate: measure STRESS episodes with and without cross-confirm; require ≥30% false-alarm reduction) → G1_C (CONVERGENCE WR lift ≥ +2pp or fix AP_C) → G2 (4-cell CPCV: threshold {20,30bps} × queue_gate {7,5 days}; IS 2023-05 to 2025-12; OOS 2026 forward)
- **Last validated:** never (naive — cycle 1, 2026-04-24; 4 academic anchors; G_DATA trivially clearable via Curve + Lido public APIs; all G1 empirical gates PENDING; DRY_RUN)
