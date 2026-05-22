# Pivot Bot Lab status snapshot

Generated UTC: 2026-05-22T11:54:05Z
Git HEAD: `0556814f`

## State

- status: `blocked`
- blockers: `stale_local_ohlcv_confluence`
- warnings: `git_maintenance_warn`
- next action: Run refresh approval preflight; if Yuji approves, refresh Binance 4h BTC/ETH/SOL and run post-refresh pipeline.

## Checks

- doctor: `pass`
- script audit: `pass`
- git health: `warn`
- paper readiness: `fail`

## Confluence

- BTC/USDT: candle=2026-04-08T16:00:00Z age_days=43.74967725788195 stale=True class=C_mixed score=6 caution=3
- ETH/USDT: candle=2026-04-08T16:00:00Z age_days=43.74967740668981 stale=True class=B_watch score=8 caution=1
- SOL/USDT: candle=2026-04-21T04:00:00Z age_days=31.249677555914353 stale=True class=C_mixed score=5 caution=4

## Safety boundary

- local inspection only: `True`
- starts trading: `False`
- uses exchange keys: `False`
- starts containers: `False`
- runs network refresh: `False`
