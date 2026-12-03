#!/usr/bin/env python3
"""Read and write iCloud calendars over CalDAV.

Apple offers no API on Linux, so this talks CalDAV to caldav.icloud.com with an
app-specific password. It is the one genuinely fiddly piece of the one-terminal
system, so it is isolated here: nothing else depends on it, and if Apple breaks
third-party CalDAV the fallback is the Google Calendar MCP with iCloud
subscribed to it.

Credentials live in ~/.config/yuji/icloud.env (mode 600), never in the repo:

    ICLOUD_USER=you@icloud.com
    ICLOUD_APP_PASSWORD=xxxx-xxxx-xxxx-xxxx

Usage:
    icloud-cal.py list   --from YYYY-MM-DD --to YYYY-MM-DD [--calendar NAME]
    icloud-cal.py create --title T --start ISO --end ISO [--calendar NAME]
    icloud-cal.py update --uid U [--title T] [--start ISO] [--end ISO]
    icloud-cal.py delete --uid U

Prints JSON on stdout. Exits 2 when credentials are missing or unsafe.
"""

import argparse
import datetime
import json
import os
import sys
import uuid

DEFAULT_SERVER = "https://caldav.icloud.com"
ENV_PATH = os.environ.get(
    "ICLOUD_ENV", os.path.expanduser("~/.config/yuji/icloud.env")
)

# Anything that could carry the password out of this process.
_SECRET = {"value": None}


def fail(msg, code=2):
    sys.stderr.write("icloud-cal: %s\n" % redact(msg))
    sys.exit(code)


def redact(text):
    """Keep the app-specific password out of every message, including tracebacks."""
    s = str(text)
    if _SECRET["value"]:
        s = s.replace(_SECRET["value"], "***")
    return s


def load_credentials():
    if not os.path.exists(ENV_PATH):
        fail(
            "no credentials at %s — create it (mode 600) with ICLOUD_USER and "
            "ICLOUD_APP_PASSWORD from appleid.apple.com" % ENV_PATH
        )

    mode = os.stat(ENV_PATH).st_mode & 0o777
    if mode & 0o077:
        fail(
            "%s is mode %o — it holds a password. Run: chmod 600 %s"
            % (ENV_PATH, mode, ENV_PATH)
        )

    creds = {}
    with open(ENV_PATH, encoding="utf-8") as fh:
        for line in fh:
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            creds[k.strip()] = v.strip().strip('"').strip("'")

    user = creds.get("ICLOUD_USER")
    password = creds.get("ICLOUD_APP_PASSWORD")
    if not user or not password:
        fail("%s must define ICLOUD_USER and ICLOUD_APP_PASSWORD" % ENV_PATH)

    _SECRET["value"] = password
    return user, password


def principal(server, user, password):
    try:
        import caldav
    except ImportError:
        fail("the caldav package is missing — run: ai-core/.venv/bin/pip install caldav")
    try:
        client = caldav.DAVClient(url=server, username=user, password=password)
        return client.principal()
    except Exception as exc:  # noqa: BLE001 - redact before anything escapes
        fail("could not reach %s: %s" % (server, redact(exc)), code=1)


def pick_calendar(prin, name):
    cals = prin.calendars()
    if not cals:
        fail("no calendars found for this account", code=1)
    if not name:
        return cals[0]
    for cal in cals:
        if (cal.name or "") == name:
            return cal
    fail(
        "no calendar named %r (have: %s)"
        % (name, ", ".join(repr(c.name) for c in cals)),
        code=1,
    )


def parse_dt(value, flag):
    for fmt in ("%Y-%m-%dT%H:%M:%S", "%Y-%m-%d %H:%M:%S", "%Y-%m-%dT%H:%M", "%Y-%m-%d"):
        try:
            return datetime.datetime.strptime(value, fmt)
        except ValueError:
            continue
    fail("%s: cannot parse %r (want YYYY-MM-DD or YYYY-MM-DDTHH:MM)" % (flag, value))


def event_summary(ev):
    try:
        comp = ev.icalendar_component
        start = comp.get("dtstart")
        end = comp.get("dtend")
        return {
            "uid": str(comp.get("uid", "")),
            "title": str(comp.get("summary", "")),
            "start": start.dt.isoformat() if start else None,
            "end": end.dt.isoformat() if end else None,
        }
    except Exception as exc:  # noqa: BLE001
        return {"uid": None, "error": redact(exc)}


def cmd_list(args, prin):
    cal = pick_calendar(prin, args.calendar)
    start = parse_dt(args.start_date, "--from")
    end = parse_dt(args.end_date, "--to")
    events = cal.search(start=start, end=end, event=True, expand=True)
    print(json.dumps([event_summary(e) for e in events], indent=2))


def cmd_create(args, prin):
    cal = pick_calendar(prin, args.calendar)
    start = parse_dt(args.start, "--start")
    end = parse_dt(args.end, "--end")
    uid = str(uuid.uuid4())
    cal.save_event(
        dtstart=start, dtend=end, summary=args.title, uid=uid
    )
    print(json.dumps({"created": uid, "title": args.title}, indent=2))


def find_by_uid(prin, uid, calendar):
    cal = pick_calendar(prin, calendar)
    try:
        return cal, cal.event_by_uid(uid)
    except Exception as exc:  # noqa: BLE001
        fail("no event with uid %s: %s" % (uid, redact(exc)), code=1)


def cmd_update(args, prin):
    _, ev = find_by_uid(prin, args.uid, args.calendar)
    comp = ev.icalendar_component
    if args.title:
        comp["summary"] = args.title
    if args.start:
        comp["dtstart"].dt = parse_dt(args.start, "--start")
    if args.end:
        comp["dtend"].dt = parse_dt(args.end, "--end")
    ev.save()
    print(json.dumps({"updated": args.uid}, indent=2))


def cmd_delete(args, prin):
    _, ev = find_by_uid(prin, args.uid, args.calendar)
    ev.delete()
    print(json.dumps({"deleted": args.uid}, indent=2))


def main():
    ap = argparse.ArgumentParser(prog="icloud-cal.py", add_help=True)
    ap.add_argument("--server", default=DEFAULT_SERVER)
    ap.add_argument("--calendar", default=None, help="calendar name; default is the first")
    sub = ap.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("list")
    p.add_argument("--from", dest="start_date", required=True)
    p.add_argument("--to", dest="end_date", required=True)

    p = sub.add_parser("create")
    p.add_argument("--title", required=True)
    p.add_argument("--start", required=True)
    p.add_argument("--end", required=True)

    p = sub.add_parser("update")
    p.add_argument("--uid", required=True)
    p.add_argument("--title")
    p.add_argument("--start")
    p.add_argument("--end")

    p = sub.add_parser("delete")
    p.add_argument("--uid", required=True)

    args = ap.parse_args()

    user, password = load_credentials()
    prin = principal(args.server, user, password)

    try:
        {"list": cmd_list, "create": cmd_create, "update": cmd_update,
         "delete": cmd_delete}[args.cmd](args, prin)
    except SystemExit:
        raise
    except Exception as exc:  # noqa: BLE001 - never let a traceback carry the secret
        fail(redact(exc), code=1)
    return 0


if __name__ == "__main__":
    sys.exit(main())
