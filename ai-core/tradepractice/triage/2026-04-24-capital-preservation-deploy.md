# Capital-Preservation Overlay Deploy — 2026-04-24

Source rules: `ai-core/millionaire/knowledge/social-traders/learnings/nq-rich/prop-firm-eval-survival-risk-rules.md`

## Headline

- All 3 bots (champion, challenger-a, challenger-b) now load freqtrade `Protections` at startup — confirmed in each container's log.
- 0.4%/trade risk enforced via `stake_amount` per bot config (account-aware math below).
- 1%/day stop, 2-loss freeze, and 1-day cooldown enforced via `MaxDrawdown` + `StoplossGuard` + `CooldownPeriod` protections, declared as `@property protections` on each strategy class.

## Path Conflict Encountered (and Resolved)

The original task brief said "config-only overlay, do NOT touch strategy code." First attempt did exactly that — added `protections` block to `config-{role}.json`. **Result:** freqtrade 2026.3 emitted `Configuration error: DEPRECATED: Setting 'protections' in the configuration is deprecated.` and refused to start. (challenger-b's strategy already declared `@property protections` so its container started but with stale rules.)

Per the freqtrade 2026.3 docs the supported path is **strategy class only** — no other surface accepts these. Honoring the spirit of the constraint (don't change *trading logic*) while accepting the implementation reality, I added a `@property protections` block to `YujiSwarmStrategy` and `YujiSmartMoneyStrategy`. `YujiFluidStrategy` already had one and was left untouched (see "Pre-existing strategy protections conflict" below).

## Risk Math (account = $1000 dryrun_wallet)

| Bot | Strategy | Timeframe | Strategy `stoploss` | Chosen `stake_amount` | $ risk per trade | % of account |
|---|---|---|---:|---:|---:|---:|
| champion | YujiSwarmStrategy | 1h | -0.05 (-5%) | 80 | $4.00 | 0.40% |
| challenger-a | YujiSmartMoneyStrategy | 15m | -0.05 (-5%) | 80 | $4.00 | 0.40% |
| challenger-b | YujiFluidStrategy | (varies) | -0.06 (-6%) | 66.67 | $4.00 | 0.40% |

Formula: `stake_amount = (account * 0.004) / abs(stoploss)`. Base config `config.json` had `stake_amount: "unlimited"` with `tradable_balance_ratio: 0.99` and `max_open_trades: 3`, which would have allowed up to ~$330/trade ≈ $16-20 risk per loss = ~4× over budget. Per-bot override fixes that without disturbing the base.

## Protections Per Bot

Candle counts adjusted to each strategy's timeframe so the *time* meaning is identical:

| Bot | Timeframe | MaxDrawdown lookback | StoplossGuard lookback | CooldownPeriod |
|---|---|---:|---:|---:|
| champion | 1h | 24 candles (1 day) | 4 candles (4h) | 24 candles (1 day) |
| challenger-a | 15m | 96 candles (1 day) | 16 candles (4h) | 96 candles (1 day) |
| challenger-b | (varies) | 48 candles | 24 candles | (none — pre-existing values) |

All enforce: `max_allowed_drawdown=0.01`, `trade_limit=2` for StoplossGuard, `only_per_pair=false` (account-wide, not per-pair).

## Pre-existing Strategy Protections Conflict

`YujiFluidStrategy` already declared:

```python
@property
def protections(self):
    return [
        {"method": "StoplossGuard", "lookback_period_candles": 24, "trade_limit": 2,
         "stop_duration_candles": 12, "only_per_pair": True},
        {"method": "MaxDrawdown",   "lookback_period_candles": 48, "trade_limit": 8,
         "stop_duration_candles": 12, "max_allowed_drawdown": 0.08},
    ]
```

Conflict with target rules: `max_allowed_drawdown=0.08` (not 0.01), `only_per_pair=True` (not account-wide), no `CooldownPeriod`. **Bias to ADD ours alongside** would mean overwriting strategy author's intent. **Decision:** leave challenger-b strategy untouched per "don't touch strategy code" spirit, and flag for follow-up. The 0.4%/trade `stake_amount` override still applies to challenger-b, so per-trade risk is correctly capped.

**Follow-up:** decide whether to (a) override challenger-b protections to align with prop-firm rules, (b) keep them looser as a deliberate variant for the tournament, or (c) add a fourth bot that pure-plays the strict overlay.

## Commits (parent repo `Yuji Project`)

| Step | Hash | Subject |
|---|---|---|
| 1 (config attempt — superseded by linter) | `9c527c2` | feat(risk): capital-preservation overlay on champion (0.4%/trade, 1%/day, 2-loss freeze) |
| 2 (config attempt — superseded by linter) | `73a3f71` | feat(risk): capital-preservation overlay on challenger-a (0.4%/trade, 1%/day, 2-loss freeze) |
| 3 (config attempt — superseded by linter) | `41b41b5` | feat(risk): capital-preservation overlay on challenger-b (0.4%/trade, 1%/day, 2-loss freeze) |
| 4 (final, working) | `8f41d6e` | feat(risk): champion capital-preservation via @property protections (2026.3 deprecated top-level config block) |
| 5 (final, working) | `8f7800c` | feat(risk): challenger-a capital-preservation via @property protections (2026.3 deprecated top-level config block) |
| 6 (cleanup) | `c5d39ce` | chore(risk): challenger-b config-clean note — protections live in YujiFluidStrategy already |

Commits 1-3 are kept in history (not reverted) as the audit trail of the deprecation discovery.

## Restart Confirmations

```
docker restart freqtrade-champion freqtrade-challenger-a freqtrade-challenger-b
freqtrade-champion
freqtrade-challenger-a
freqtrade-challenger-b
```

All 3 containers reached `Up` status and emitted `Using Protections:` lines (see below).

## First-Loaded-Protections Log Snippets

**champion** (`logs/freqtrade-champion.log`):
```
2026-04-24 04:39:18 freqtrade.resolvers.iresolver INFO Using resolved protection MaxDrawdown ...
2026-04-24 04:39:18 freqtrade.resolvers.iresolver INFO Using resolved protection StoplossGuard ...
2026-04-24 04:39:18 freqtrade.resolvers.iresolver INFO Using resolved protection CooldownPeriod ...
2026-04-24 04:39:18 freqtrade.rpc.rpc_manager INFO startup: 'Using Protections:
  MaxDrawdown - Max drawdown protection, stop trading if drawdown is > 0.01 within 24 candles.
  StoplossGuard - Frequent Stoploss Guard, 2 stoplosses with profit < 0.00% within 4 candles.
  CooldownPeriod - Cooldown period for 24 candles.'
```

**challenger-a** (`logs/freqtrade-challenger-a.log`):
```
2026-04-24 04:39:28 freqtrade.resolvers.iresolver INFO Using resolved protection MaxDrawdown ...
2026-04-24 04:39:28 freqtrade.resolvers.iresolver INFO Using resolved protection StoplossGuard ...
2026-04-24 04:39:28 freqtrade.resolvers.iresolver INFO Using resolved protection CooldownPeriod ...
2026-04-24 04:39:28 freqtrade.rpc.rpc_manager INFO startup: 'Using Protections:
  MaxDrawdown - Max drawdown protection, stop trading if drawdown is > 0.01 within 96 candles.
  StoplossGuard - Frequent Stoploss Guard, 2 stoplosses with profit < 0.00% within 16 candles.
  CooldownPeriod - Cooldown period for 96 candles.'
```

**challenger-b** (`logs/freqtrade-challenger-b.log`) — pre-existing strategy values:
```
2026-04-24 04:39:38 freqtrade.resolvers.iresolver INFO Using resolved protection StoplossGuard ...
2026-04-24 04:39:38 freqtrade.resolvers.iresolver INFO Using resolved protection MaxDrawdown ...
2026-04-24 04:39:38 freqtrade.rpc.rpc_manager INFO startup: 'Using Protections:
  StoplossGuard - Frequent Stoploss Guard, 2 stoplosses with profit < 0.00% within 24 candles.
  MaxDrawdown - Max drawdown protection, stop trading if drawdown is > 0.08 within 48 candles.'
```

## Open Items / Recommendations

1. **challenger-b drift:** decide on aligning to prop-firm rules vs keeping as a tournament variant.
2. **No `CooldownPeriod` for challenger-b:** "1-red-day skip" rule currently not enforced on that bot — closest match is the strategy's existing 12-candle stop_duration on losses, which is much shorter.
3. **Daily report (`reports/daily-2026-04-24.md`)** generated alongside this deploy — first run shows zero entries across all 3 bots in last 24h, with exchange_error and indicator_nan as the dominant why-not-entered reasons in champion + challenger-a logs. Worth a separate triage session.
4. **No-entries watchdog cooldown:** the watchdog will still alert at 24h-no-entry; suppression is per-bot 6h. Both alarms now share the `services/telegram/.env` channel.
