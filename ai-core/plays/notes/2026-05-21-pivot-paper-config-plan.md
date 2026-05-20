# PivotBreakout paper dry-run config plan — 2026-05-21

- Play: `ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md`
- Stage: 2 — Draft dry-run config plan
- Status: draft config plan created; non-active draft config written; no bot started.

## Scope and safety result

This stage inspected existing Freqtrade config metadata and produced a non-active draft config:

```text
freqtrade/user_data/config-pivot-paper-draft.json
```

Safety confirmations:

- Active configs were not edited.
- No Freqtrade container was started, stopped, or restarted.
- No exchange/API key values were printed or copied.
- No network backfill/download was run.
- No remote push was performed.
- The draft config has `dry_run: true`.
- The draft config disables Telegram and API server access.
- The draft config uses empty exchange credential fields only.
- The draft config starts in `initial_state: stopped` as an extra safety latch.

Paper launch remains **not approved**. This is a draft artifact for later review only.

## Existing config inspection summary

Existing configs were inspected by safe metadata only, without printing secret values.

Closest base reference:

```text
freqtrade/user_data/config-binance-usdt.json
```

Why it is the closest reference:

- Binance spot / USDT setup.
- Already uses `dry_run: true`.
- Already uses `timeframe: 4h`.
- Already has the target whitelist: `BTC/USDT`, `ETH/USDT`, `SOL/USDT`.
- Already has conservative-ish dry-run wallet/stake values: wallet `1000`, stake `50`, max open trades `3`.

Why it was **not copied verbatim**:

- It contains API-server secret-like fields.
- Its bot name is not Pivot-specific.
- It has `initial_state: running`, while the paper-prep draft should stay inert until explicitly approved.
- It has `tradable_balance_ratio: 0.99`, which is less conservative than the recommended first paper posture.
- It does not set the target strategy in the config itself.

Other inspected configs were not better references:

- `freqtrade/user_data/config.json` is Kraken/USD-oriented and 1h.
- `freqtrade/user_data/config-usd-live.json` is USD-oriented and incomplete for this Binance USDT paper candidate.
- `config-champion.json`, `config-challenger-a.json`, and `config-challenger-b.json` are 1h challenger/champion configs, not the PivotBreakout 4h paper candidate.

## Draft config recommendation

Draft file:

```text
freqtrade/user_data/config-pivot-paper-draft.json
```

Recommended future dry-run launch candidate, pending Yuji approval:

| Field | Draft value | Rationale |
|---|---:|---|
| `strategy` | `YujiPivotBreakoutStrategy` | Baseline signal source from the paper-prep play. |
| `timeframe` | `4h` | Matches the quality-tier evidence window. |
| `dry_run` | `true` | Paper only; no real orders. |
| `initial_state` | `stopped` | Extra safety latch; prevents accidental active paper trading on process start. |
| `trading_mode` | `spot` | No leverage/margin. |
| `stake_currency` | `USDT` | Matches Binance target pairs. |
| `dry_run_wallet` | `1000` | Simple conservative paper wallet. |
| `stake_amount` | `50` | 5% nominal stake per trade before open-trade limits. |
| `tradable_balance_ratio` | `0.5` | Caps usable paper wallet to 50% for conservative observation. |
| `max_open_trades` | `3` | One simultaneous position per approved pair at most. |
| `exchange.name` | `binance` | Matches historical data/evidence context. |
| `exchange.pair_whitelist` | BTC/USDT, ETH/USDT, SOL/USDT | Approved Stage 1 pairlist. |
| `pairlists` | `StaticPairList` | No dynamic pair expansion. |
| `telegram.enabled` | `false` | Avoids notification/secrets setup in draft. |
| `api_server.enabled` | `false` | Avoids API credentials and exposed control surface in draft. |
| `db_url` | `sqlite:///user_data/tradesv3.pivot-paper-draft.sqlite` | Separate paper database if later launched. |

## Conservative stake/wallet assumptions

The draft intentionally uses conservative observation sizing:

```text
dry_run_wallet = 1000 USDT
stake_amount = 50 USDT
tradable_balance_ratio = 0.5
max_open_trades = 3
maximum nominal concurrent stake = 150 USDT
maximum nominal concurrent stake vs full dry-run wallet = 15%
maximum nominal concurrent stake vs tradable balance cap = 30%
```

This is paper-only, so the numbers are not capital-risk limits. They are still useful because paper metrics should resemble a constrained account rather than an unlimited simulation.

These assumptions must be approved by Yuji before launch and can be adjusted in the final approval packet if desired.

## Differences from closest reference config

Compared with `freqtrade/user_data/config-binance-usdt.json`, the draft changes the safety-relevant posture as follows:

- Adds `strategy: YujiPivotBreakoutStrategy`.
- Keeps `timeframe: 4h`.
- Keeps `dry_run: true`.
- Keeps target Binance USDT pairlist: BTC/USDT, ETH/USDT, SOL/USDT.
- Changes `bot_name` to `pivot-paper-draft`.
- Changes `initial_state` from `running` to `stopped`.
- Changes `tradable_balance_ratio` from `0.99` to `0.5`.
- Adds a separate draft database URL: `sqlite:///user_data/tradesv3.pivot-paper-draft.sqlite`.
- Disables API server and omits API-server secret fields.
- Disables Telegram and omits notification secrets.
- Uses empty exchange credential placeholders only.

## Secret-handling boundary

The draft config is safe to commit because it contains no real credentials.

Rules followed:

- Did not print existing secret values.
- Did not copy API-server token/password/JWT fields.
- Did not copy Telegram token fields.
- Did not copy exchange key/secret values.
- Left exchange `key` and `secret` as empty strings only.
- Disabled the API server rather than drafting placeholder auth credentials.

If a future dry-run setup requires exchange access for live market data, that must be reviewed separately and approved without committing secrets.

## What this config does not solve yet

This stage only drafts the dry-run config. It does not yet define the full paper observation pipeline.

Still required in later stages:

- Exact quality-tier logging files and fields.
- How live/paper signals are joined to state/proxy tier labels.
- Review cadence and report format.
- Operator start/stop/status commands.
- Rollback procedure.
- Final approval packet.

## Required Yuji approvals before launch

Before this draft can be used to start any process, Yuji must approve:

1. Use of `freqtrade/user_data/config-pivot-paper-draft.json` or a final derivative.
2. `YujiPivotBreakoutStrategy` as the paper strategy.
3. `4h` timeframe.
4. Binance spot dry-run mode.
5. Pairlist: BTC/USDT, ETH/USDT, SOL/USDT.
6. Dry-run wallet: `1000 USDT`.
7. Stake amount: `50 USDT`.
8. Tradable balance ratio: `0.5`.
9. Max open trades: `3`.
10. Separate paper database path.
11. API server disabled and Telegram disabled unless a later runbook explicitly changes this.
12. Exact start/stop/status commands from Stage 4.
13. Kill-switch thresholds and review cadence from later stages.

## Stage 2 verdict

Stage 2 is complete.

- Draft plan created.
- Non-active draft config created.
- Active configs untouched.
- No secrets copied.
- No container started/restarted.
- Paper launch remains **not approved**.
- Live launch remains **not approved**.

Recommended next move, only if requested: proceed to Stage 3 to design observation logging for quality tiers and paper outcomes.
