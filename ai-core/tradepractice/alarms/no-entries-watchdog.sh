#!/bin/bash
# no-entries-watchdog.sh — alarms when freqtrade dryrun bots stop placing entries.
# Idempotent (per-bot 6h cooldown), self-quiet on success, path-independent.
# Cron: */30 * * * * /bin/bash "<this>" >> "<alarms/cron.log>" 2>&1
set -u
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
WORKSPACE="/home/yuji/Desktop/Yuji Project"
mkdir -p "${WORKSPACE}/ai-core/tradepractice/alerts" "${SCRIPT_DIR}/state"
TG_ENV="${WORKSPACE}/ai-core/services/telegram/.env"
[ -f "$TG_ENV" ] && { set -a; source "$TG_ENV"; set +a; }
python3 - <<'PY'
import os, sys, json, sqlite3, time, urllib.request, urllib.error, glob
from datetime import datetime, timezone

WORKSPACE  = "/home/yuji/Desktop/Yuji Project"
FT_DATA    = f"{WORKSPACE}/freqtrade/user_data"
ALERTS_DIR = f"{WORKSPACE}/ai-core/tradepractice/alerts"
STATE_DIR  = f"{WORKSPACE}/ai-core/tradepractice/alarms/state"
PRIMS_ROOT = f"{WORKSPACE}/ai-core/tradepractice/knowledge"
COOLDOWN   = 21600  # 6h

BOTS = [
    {"name": "champion",     "db": f"{FT_DATA}/tradesv3.champion.sqlite",     "strategy": "YujiSwarmStrategy",       "proc_pat": "champion"},
    {"name": "challenger-a", "db": f"{FT_DATA}/tradesv3.challenger-a.sqlite", "strategy": "YujiSmartMoneyStrategy",  "proc_pat": "challenger-a"},
    {"name": "challenger-b", "db": f"{FT_DATA}/tradesv3.challenger-b.sqlite", "strategy": "YujiFluidStrategy",       "proc_pat": "challenger-b"},
]

def is_alive(pat):
    return os.system(f"pgrep -f 'freqtrade.*{pat}' >/dev/null 2>&1") == 0

def proc_start_epoch(pat):
    """Earliest start time (epoch) of any matching freqtrade process. None if not found."""
    import subprocess
    try:
        pids = subprocess.check_output(["pgrep", "-f", f"freqtrade.*{pat}"], text=True).split()
    except Exception:
        return None
    hz = os.sysconf("SC_CLK_TCK")
    try:
        boot = time.time() - float(open("/proc/uptime").read().split()[0])
    except Exception:
        return None
    starts = []
    for pid in pids:
        try:
            ticks = int(open(f"/proc/{pid}/stat").read().split()[21])
            starts.append(boot + ticks / hz)
        except Exception:
            continue
    return min(starts) if starts else None

def last_entry_epoch(db):
    """Most recent open_date (epoch). None if table empty / db missing."""
    if not os.path.exists(db):
        return None
    try:
        con = sqlite3.connect(f"file:{db}?mode=ro", uri=True, timeout=5)
        cur = con.cursor()
        cur.execute("SELECT MAX(open_date) FROM trades")
        row = cur.fetchone()
        con.close()
        if not row or not row[0]:
            return None
        s = row[0].replace("Z", "+00:00").split(".")[0]
        try:
            dt = datetime.fromisoformat(s)
        except ValueError:
            return None
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return dt.timestamp()
    except sqlite3.Error:
        return None

def trades_last_24h(db):
    if not os.path.exists(db):
        return 0
    try:
        con = sqlite3.connect(f"file:{db}?mode=ro", uri=True, timeout=5)
        cur = con.cursor()
        cur.execute(
            "SELECT COUNT(*) FROM trades WHERE open_date >= datetime('now', '-1 day')"
        )
        n = cur.fetchone()[0]
        con.close()
        return int(n)
    except sqlite3.Error:
        return 0

def count_prims():
    """Count research prims by domain x tier. Returns (totals_dict, grand_total, recent_24h)."""
    tiers   = ("naive", "intermediate", "sophisticated")
    domains = ("freqtrade", "polymarket")
    counts  = {d: {t: 0 for t in tiers} for d in domains}
    recent  = 0
    cutoff  = time.time() - 86400
    for d in domains:
        for t in tiers:
            pattern = os.path.join(PRIMS_ROOT, d, "prims", t, "*.md")
            files = glob.glob(pattern)
            counts[d][t] = len(files)
            for f in files:
                try:
                    if os.path.getmtime(f) >= cutoff:
                        recent += 1
                except OSError:
                    pass
    grand = sum(counts[d][t] for d in domains for t in tiers)
    return counts, grand, recent

def prim_summary_line():
    counts, grand, recent = count_prims()
    ft = counts["freqtrade"]; pm = counts["polymarket"]
    ft_total = sum(ft.values()); pm_total = sum(pm.values())
    return (
        f"Research prims: {grand} total ({recent} new/24h) | "
        f"freqtrade {ft_total} [n{ft['naive']}/i{ft['intermediate']}/s{ft['sophisticated']}], "
        f"polymarket {pm_total} [n{pm['naive']}/i{pm['intermediate']}/s{pm['sophisticated']}]"
    )

def severity(hours):
    if hours >= 72: return "CRITICAL"
    if hours >= 48: return "ERROR"
    return "WARN"

def state_path(name): return os.path.join(STATE_DIR, f"{name}.last_alert")

def can_alert(name):
    p = state_path(name)
    if not os.path.exists(p): return True
    try: return (time.time() - float(open(p).read().strip())) >= COOLDOWN
    except Exception: return True

def mark_alerted(name):
    open(state_path(name), "w").write(str(time.time()))

def send_telegram(text):
    token = os.environ.get("TELEGRAM_BOT_TOKEN", "").strip()
    chat  = os.environ.get("TELEGRAM_ALLOWED_CHAT_ID", "").strip() or os.environ.get("TELEGRAM_CHAT_ID", "").strip()
    if not token or not chat:
        return False, "no-creds"
    url = f"https://api.telegram.org/bot{token}/sendMessage"
    data = json.dumps({"chat_id": chat, "text": text}).encode()
    req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=15) as r:
            body = r.read().decode()
            ok = json.loads(body).get("ok", False)
            return ok, "sent" if ok else f"api-fail:{body[:80]}"
    except (urllib.error.URLError, TimeoutError, json.JSONDecodeError) as e:
        return False, f"err:{e}"

def fallback_log(text):
    fname = os.path.join(ALERTS_DIR, f"no-entries-{datetime.now().strftime('%Y%m%d')}.log")
    with open(fname, "a") as f:
        f.write(f"[{datetime.now().isoformat(timespec='seconds')}] {text}\n\n")
    return fname

def main():
    now = time.time()
    offenders = []

    for bot in BOTS:
        n24 = trades_last_24h(bot["db"])
        alive = is_alive(bot["proc_pat"])
        if n24 > 0 or not alive:
            continue  # not an offender (has trades, or process is down — different alarm scope)

        last_entry = last_entry_epoch(bot["db"])
        proc_start = proc_start_epoch(bot["proc_pat"])
        # hours-since-last-entry-or-bot-start (whichever is more recent)
        anchor = max([t for t in (last_entry, proc_start) if t is not None], default=None)
        if anchor is None:
            anchor = now - 86400  # safety: pretend 24h
        hours = (now - anchor) / 3600.0

        offenders.append({
            "bot": bot["name"],
            "strategy": bot["strategy"],
            "hours": hours,
            "severity": severity(hours),
            "last_entry": last_entry,
            "proc_start": proc_start,
        })

    if not offenders:
        return 0  # silent success

    # Build single combined message; alert per-bot only if cooldown allows
    lines = ["NO-ENTRIES ALARM (freqtrade dryrun)", prim_summary_line(), ""]
    to_send = []
    for o in offenders:
        line = f"[{o['severity']}] {o['bot']} ({o['strategy']}): 0 entries in 24h — {o['hours']:.1f}h since last entry/start"
        if can_alert(o["bot"]):
            to_send.append(o)
            lines.append(line)
        else:
            lines.append(f"(suppressed, cooldown) {line}")

    if not to_send:
        # All offenders are within cooldown — print to stdout (cron.log) but do NOT alert
        print("[silent] all offenders within cooldown:")
        for l in lines[1:]:
            print("  " + l)
        return 0

    text = "\n".join(lines)
    ok, status = send_telegram(text)
    channel = "telegram" if ok else "fallback-log"
    if not ok:
        path = fallback_log(text)
        print(f"[alert via fallback-log -> {path}] telegram_status={status}")
    else:
        print(f"[alert via telegram] status={status}")

    # Print body for cron.log visibility
    print(text)

    for o in to_send:
        mark_alerted(o["bot"])

    return 0

sys.exit(main())
PY
exit $?
