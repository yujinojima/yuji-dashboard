# Pivot Bot Lab changelog

Generated UTC: 2026-06-14T15:58:20Z
Git HEAD: `33f4c89e`
Since: `2026-05-22 20:00`

## Current shared state

- status: `blocked`
- blockers: `stale_local_ohlcv_confluence`
- warnings: `none`
- next action: Run refresh approval preflight; if Yuji approves, refresh Binance 4h BTC/ETH/SOL and run post-refresh pipeline.
- doctor: `pass`
- script audit: `pass`
- git health: `pass`
- paper readiness: `blocked`

## Features

- `3c16b908` feat(agents): surface pivot snapshot archive
- `f6fc9871` feat(agents): add pivot snapshot index
- `532de95e` feat(agents): add latest pivot snapshot pointers
- `0556814f` feat(agents): add pivot status snapshots
- `409249bb` feat(agents): add pivot next-action command
- `0ac507a0` feat(agents): surface pivot status warnings
- `2487bd24` feat(agents): include git health in pivot status
- `d3108438` feat(agents): add pivot handoff command
- `9c90e853` feat(agents): surface approval packet in status
- `9ee89bd6` feat(agents): add pivot refresh approval packet
- `dc79bbfa` feat(agents): use status json in briefing
- `76e52850` feat(agents): use pivot status json in dashboard
- `26f87cf2` feat(agents): write pivot status json
- `e1e08dcb` feat(agents): include script audit in health
- `66f5723e` feat(agents): add pivot script safety audit
- `dbaf6a53` feat(agents): surface pivot briefing
- `76b088d2` feat(agents): add pivot agent briefing
- `990fdd0e` feat(agents): surface refresh preflight
- `fe53358f` feat(data): add refresh approval preflight

## Tests / verification

- `cfe04326` test(agents): add pivot bot lab smoke check

## Docs

- `096be3a3` docs(agents): add pivot bot lab changelog
- `ae6bb29a` docs(agents): add pivot command index

## Other commits

- `f5592006` chore(agents): add git maintenance health check

## Review notes

- All listed changes are local Bot Lab/status artifacts unless stated otherwise.
- Current paper-readiness remains blocked by stale local OHLCV/confluence data.
- Refresh requires Yuji's exact scoped approval text from `approval-packet.sh`.
- No live/paper launch, keys, active config edits, containers, or network refresh are included in this changelog generation.

## Snapshot archive

- snapshot index: `ai-core/plays/outputs/status/snapshots/index.md`
- latest snapshot JSON: `ai-core/plays/outputs/status/snapshots/latest.json`
- latest snapshot Markdown: `ai-core/plays/outputs/status/snapshots/latest.md`

## Useful commands

```bash
./ai-core/millionaire/agents/bot-lab/bin/smoke.sh
./ai-core/millionaire/agents/bot-lab/bin/handoff.sh
./ai-core/millionaire/agents/bot-lab/bin/snapshot-status.sh
./ai-core/millionaire/agents/bot-lab/bin/snapshot-index.sh
./ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh
./ai-core/millionaire/agents/bot-lab/bin/status-board.sh
```
