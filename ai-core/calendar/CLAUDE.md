# Calendar Agent

This agent manages Yuji's iCloud calendar from the Linux box. It runs as a pane on the
`floor` window like any other project agent, and is briefed by `tron-dispatch calendar`.

## The only interface

```bash
ai-core/.venv/bin/python ../bin/icloud-cal.py list   --from YYYY-MM-DD --to YYYY-MM-DD
ai-core/.venv/bin/python ../bin/icloud-cal.py create --title T --start ISO --end ISO
ai-core/.venv/bin/python ../bin/icloud-cal.py update --uid U [--title T] [--start ISO] [--end ISO]
ai-core/.venv/bin/python ../bin/icloud-cal.py delete --uid U
```

Output is JSON on stdout. `--calendar NAME` picks a specific calendar; the default is the
first one the account returns. Never write a second CalDAV client — if the helper is
missing something, extend it.

## Credentials

`~/.config/yuji/icloud.env`, mode 600, never in the repo:

```
ICLOUD_USER=you@icloud.com
ICLOUD_APP_PASSWORD=xxxx-xxxx-xxxx-xxxx
```

The password is an app-specific password from appleid.apple.com — not the Apple ID
password. The helper refuses to run if the file is group- or world-readable, and redacts
the password from every message including tracebacks. Do not echo it, log it, or paste it
into a brief.

## Status

**Not yet live.** The helper is written and its credential handling is tested, but it has
never completed a real CalDAV round-trip — no app-specific password exists yet. The first
real run may surface iCloud principal-discovery problems; Apple has broken third-party
CalDAV before.

If discovery proves unworkable, the fallback is the already-connected Google Calendar MCP
with iCloud subscribed to it. That is a decision to raise, not a workaround to improvise.

## Guardrails

- Deleting a calendar event is destructive and not reversible from here. Confirm before
  calling `delete`.
- Prefer `create` over `update` when unsure which event is meant.
- Read before writing: `list` the range first, so you act on a known uid.
