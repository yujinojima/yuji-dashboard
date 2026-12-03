#!/bin/bash
# daily-report.sh — "What the bots did today" report for the 3 freqtrade dryrun bots.
# Idempotent: writes daily-YYYY-MM-DD.md (overwrites same day).
# Cron: 0 18 * * * /bin/bash "<this>" >> "<reports/cron.log>" 2>&1
set -u
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
WORKSPACE="/home/yuji/Desktop/Yuji Project"
mkdir -p "${SCRIPT_DIR}"
TG_ENV="${WORKSPACE}/ai-core/services/telegram/.env"
[ -f "$TG_ENV" ] && { set -a; source "$TG_ENV"; set +a; }

python3 - <<'PY'
import os, sys, json, sqlite3, re, urllib.request, urllib.error
from collections import Counter
from datetime import datetime, timezone, timedelta

WORKSPACE = "/home/yuji/Desktop/Yuji Project"
FT_DATA   = f"{WORKSPACE}/freqtrade/user_data"
LOGS_DIR  = f"{FT_DATA}/logs"
REPORTS   = f"{WORKSPACE}/ai-core/tradepractice/reports"

BOTS = [
    {"name": "champion",     "db": f"{FT_DATA}/tradesv3.champion.sqlite",     "log": f"{LOGS_DIR}/freqtrade-champion.log",     "strategy": "YujiSwarmStrategy"},
    {"name": "challenger-a", "db": f"{FT_DATA}/tradesv3.challenger-a.sqlite", "log": f"{LOGS_DIR}/freqtrade-challenger-a.log", "strategy": "YujiSmartMoneyStrategy"},
    {"name": "challenger-b", "db": f"{FT_DATA}/tradesv3.challenger-b.sqlite", "log": f"{LOGS_DIR}/freqtrade-challenger-b.log", "strategy": "YujiFluidStrategy"},
]

NOW = datetime.now(timezone.utc)
DAY_AGO = NOW - timedelta(days=1)
SIX_H_AGO = NOW - timedelta(hours=6)

# ---------- DB helpers ----------
def q(db, sql, params=()):
    if not os.path.exists(db):
        return []
    try:
        con = sqlite3.connect(f"file:{db}?mode=ro", uri=True, timeout=5)
        cur = con.cursor()
        cur.execute(sql, params)
        rows = cur.fetchall()
        con.close()
        return rows
    except sqlite3.Error as e:
        return [("__ERR__", str(e))]

def trade_stats(db):
    opened = q(db, "SELECT COUNT(*) FROM trades WHERE open_date >= datetime('now','-1 day')")
    opened_n = (opened[0][0] if opened else 0) if (opened and opened[0] and opened[0][0] != "__ERR__") else 0

    closed = q(db,
        "SELECT close_profit, close_profit_abs, pair "
        "FROM trades WHERE close_date >= datetime('now','-1 day') AND is_open = 0"
    )
    closed = [r for r in closed if r and r[0] != "__ERR__"]
    closed_n = len(closed)
    wins   = [r for r in closed if (r[0] or 0) > 0]
    losses = [r for r in closed if (r[0] or 0) <= 0]
    gross  = sum((r[1] or 0) for r in closed)
    biggest_win  = max(closed, key=lambda r: (r[1] or 0)) if closed else None
    biggest_loss = min(closed, key=lambda r: (r[1] or 0)) if closed else None

    open_now = q(db, "SELECT COUNT(*) FROM trades WHERE is_open = 1")
    open_now_n = (open_now[0][0] if open_now else 0) if (open_now and open_now[0] and open_now[0][0] != "__ERR__") else 0

    return {
        "opened_24h": opened_n,
        "closed_24h": closed_n,
        "wins": len(wins),
        "losses": len(losses),
        "gross_pnl": gross,
        "biggest_win": biggest_win,    # (pct, abs, pair)
        "biggest_loss": biggest_loss,
        "open_now": open_now_n,
    }

# ---------- Log helpers ----------
LOG_TS_RE = re.compile(r"^(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})")

def parse_log_ts(line):
    m = LOG_TS_RE.match(line)
    if not m:
        return None
    try:
        return datetime.strptime(m.group(1), "%Y-%m-%d %H:%M:%S").replace(tzinfo=timezone.utc)
    except ValueError:
        return None

def iter_log_since(path, since):
    """Yield lines whose timestamp >= since. Tolerant of multi-line tracebacks (carries last ts)."""
    if not os.path.exists(path):
        return
    last_ts = None
    try:
        with open(path, "r", errors="replace") as f:
            for line in f:
                ts = parse_log_ts(line)
                if ts is not None:
                    last_ts = ts
                if last_ts is not None and last_ts >= since:
                    yield line
    except OSError:
        return

SIGNAL_PATTERNS = [
    r"\benter_long\b",
    r"\bLong entry\b",
    r"\bBuy signal\b",
    r"\bpopulate_entry_trend\b",
    r"\benter_tag\b",
]
SIGNAL_RE = re.compile("|".join(SIGNAL_PATTERNS))

# Why-not-entered taxonomy. Order matters (first hit wins per line).
WHYNOT = [
    ("pair_locked",       re.compile(r"locked .* pair|Pair .* is locked|locked until|protection .* triggered", re.I)),
    ("max_open_reached",  re.compile(r"Max open trades reached|Maximum number of trades", re.I)),
    ("indicator_nan",     re.compile(r"NaN|nan value|insufficient data|not enough .* data", re.I)),
    ("rejected_pair",     re.compile(r"rejected pair|filtered out|not in pair_whitelist|blacklist", re.I)),
    ("no_signal",         re.compile(r"no signal|nothing to enter|0 .* signals", re.I)),
    ("balance_low",       re.compile(r"insufficient .* balance|stake too low|tradable balance", re.I)),
    ("exchange_error",    re.compile(r"ExchangeError|HTTPError|Connection .* error|Timeout|RateLimit", re.I)),
    ("price_filter",      re.compile(r"price .* below|price .* above|orderbook .* empty", re.I)),
    ("strategy_exception",re.compile(r"Traceback|Exception|Error in strategy", re.I)),
]

def signal_count(path, since):
    n = 0
    for line in iter_log_since(path, since):
        if SIGNAL_RE.search(line):
            n += 1
    return n

def whynot_top3(path, since):
    counter = Counter()
    for line in iter_log_since(path, since):
        for tag, rx in WHYNOT:
            if rx.search(line):
                counter[tag] += 1
                break
    return counter.most_common(3)

# ---------- Telegram ----------
def send_telegram(text):
    token = os.environ.get("TELEGRAM_BOT_TOKEN", "").strip()
    chat  = (os.environ.get("TELEGRAM_ALLOWED_CHAT_ID", "").strip()
             or os.environ.get("TELEGRAM_CHAT_ID", "").strip())
    if not token or not chat:
        return False, "no-creds"
    url = f"https://api.telegram.org/bot{token}/sendMessage"
    # Telegram limit 4096; we send as plain text, chunked.
    chunks, buf = [], ""
    for line in text.splitlines(keepends=True):
        if len(buf) + len(line) > 3800:
            chunks.append(buf); buf = ""
        buf += line
    if buf: chunks.append(buf)
    last_status = "sent"
    for c in chunks:
        data = json.dumps({"chat_id": chat, "text": c}).encode()
        req = urllib.request.Request(url, data=data, headers={"Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=15) as r:
                body = r.read().decode()
                if not json.loads(body).get("ok", False):
                    return False, f"api-fail:{body[:120]}"
        except (urllib.error.URLError, TimeoutError, json.JSONDecodeError) as e:
            return False, f"err:{e}"
    return True, last_status

# ---------- Build report ----------
def fmt_money(x):
    if x is None: return "n/a"
    return f"{x:+.2f}"

def fmt_pct(x):
    if x is None: return "n/a"
    return f"{x*100:+.2f}%"

def render(bot_reports):
    today = NOW.strftime("%Y-%m-%d")
    out = [f"# Daily Bot Report — {today}",
           f"_Generated {NOW.strftime('%Y-%m-%d %H:%M UTC')} | window = trailing 24h_", ""]

    # Summary table
    out.append("## Summary")
    out.append("")
    out.append("| Bot | Strategy | Entered | Closed | W/L | Gross PnL | Open now |")
    out.append("|---|---|---:|---:|---|---:|---:|")
    total_pnl = 0.0
    for b, st in bot_reports:
        wl = f"{st['wins']}/{st['losses']}"
        out.append(f"| {b['name']} | {b['strategy']} | {st['opened_24h']} | {st['closed_24h']} | {wl} | {fmt_money(st['gross_pnl'])} | {st['open_now']} |")
        total_pnl += st['gross_pnl']
    out.append(f"| **TOTAL** | — | — | — | — | **{fmt_money(total_pnl)}** | — |")
    out.append("")

    # Per-bot detail
    for b, st in bot_reports:
        out.append(f"## {b['name']} ({b['strategy']})")
        out.append("")
        out.append(f"- entries (24h): **{st['opened_24h']}**")
        out.append(f"- closed (24h): **{st['closed_24h']}** ({st['wins']} W / {st['losses']} L)")
        out.append(f"- gross PnL (24h): **{fmt_money(st['gross_pnl'])}**")
        if st['biggest_win']:
            pct, ab, pair = st['biggest_win']
            out.append(f"- biggest win: {pair} {fmt_pct(pct)} ({fmt_money(ab)})")
        if st['biggest_loss']:
            pct, ab, pair = st['biggest_loss']
            out.append(f"- biggest loss: {pair} {fmt_pct(pct)} ({fmt_money(ab)})")
        sig = signal_count(b['log'], DAY_AGO)
        out.append(f"- buy-signal evaluations (24h log scan): **{sig}**")

        if st['opened_24h'] == 0:
            top = whynot_top3(b['log'], SIX_H_AGO)
            out.append("- **NO ENTRIES in last 24h.** Top why-not-entered (last 6h):")
            if top:
                for tag, n in top:
                    out.append(f"  - `{tag}` × {n}")
            else:
                out.append("  - (no matching log lines — bot may be silent or log rotated)")
        out.append("")

    out.append("---")
    out.append("_Auto-generated by `daily-report.sh`. Idempotent — re-running same day overwrites._")
    return "\n".join(out) + "\n"

def main():
    bot_reports = [(b, trade_stats(b['db'])) for b in BOTS]
    md = render(bot_reports)

    today = NOW.strftime("%Y-%m-%d")
    md_path = os.path.join(REPORTS, f"daily-{today}.md")
    with open(md_path, "w") as f:
        f.write(md)
    print(f"[wrote] {md_path}")

    ok, status = send_telegram(md)
    if ok:
        print(f"[telegram] sent ({status})")
    else:
        pending = os.path.join(REPORTS, "pending-telegram.txt")
        with open(pending, "w") as f:
            f.write(md)
        print(f"[telegram] failed ({status}) -> wrote {pending}")
    return 0

sys.exit(main())
PY
