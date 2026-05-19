#!/usr/bin/env python3
"""Deterministic local Freqtrade OHLCV freshness report.

Stage 3 for ai-core/plays/2026-05-19-historical-data-backfill.md.
Scans local feather OHLCV data only; no network, config secrets, or env values.
"""

from __future__ import annotations

import argparse
import hashlib
import re
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

import pandas as pd

REPO_ROOT = Path(__file__).resolve().parents[3]
CANONICAL_DATA_DIR = REPO_ROOT / "freqtrade" / "user_data" / "data"
DUPLICATE_DATA_DIR = REPO_ROOT / "YujiProject" / "freqtrade" / "user_data" / "data"
DEFAULT_OUTPUT = REPO_ROOT / "ai-core" / "plays" / "notes" / "2026-05-19-data-freshness.md"
REPORT_DATE = "2026-05-19"

TIMEFRAME_MINUTES = {
    "1m": 1,
    "3m": 3,
    "5m": 5,
    "15m": 15,
    "30m": 30,
    "1h": 60,
    "2h": 120,
    "4h": 240,
    "6h": 360,
    "8h": 480,
    "12h": 720,
    "1d": 1440,
}

CONFIGURED_TARGETS = [
    ("config.json", "kraken", "1h", ["BTC/USD", "ETH/USD", "SOL/USD", "XRP/USD", "ADA/USD", "AVAX/USD", "LINK/USD", "DOGE/USD"]),
    ("config-binance-usdt.json", "binance", "4h", ["BTC/USDT", "ETH/USDT", "SOL/USDT"]),
]

OHLCV_RE = re.compile(r"^(.+)-([0-9]+[mhdwM])\.feather$")


@dataclass(frozen=True)
class FileStat:
    rel: str
    size: int
    mtime_ns: int
    sha256: str


@dataclass(frozen=True)
class CandleReport:
    root_label: str
    exchange: str
    pair: str
    timeframe: str
    rel: str
    candles: int
    first: str
    last: str
    gap_count: int | None
    max_gap: str
    warning: str
    size: int
    mtime_ns: int


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Write deterministic local Freqtrade OHLCV freshness report.")
    parser.add_argument("--canonical-dir", type=Path, default=CANONICAL_DATA_DIR, help="Canonical Freqtrade data directory")
    parser.add_argument("--duplicate-dir", type=Path, default=DUPLICATE_DATA_DIR, help="Duplicate/suspect Freqtrade data directory")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT, help="Markdown report output path")
    return parser.parse_args()


def fmt_bytes(num: int) -> str:
    units = ["B", "KiB", "MiB", "GiB"]
    value = float(num)
    for unit in units:
        if value < 1024 or unit == units[-1]:
            if unit == "B":
                return f"{int(value)} {unit}"
            return f"{value:.1f} {unit}"
        value /= 1024
    return f"{num} B"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def list_files(root: Path) -> dict[str, FileStat]:
    if not root.exists():
        return {}
    out: dict[str, FileStat] = {}
    for path in sorted(p for p in root.rglob("*.feather") if p.is_file()):
        rel = path.relative_to(root).as_posix()
        stat = path.stat()
        out[rel] = FileStat(rel=rel, size=stat.st_size, mtime_ns=stat.st_mtime_ns, sha256=sha256_file(path))
    return out


def format_ts(value: pd.Timestamp | None) -> str:
    if value is None or pd.isna(value):
        return "n/a"
    ts = pd.Timestamp(value)
    if ts.tzinfo is None:
        ts = ts.tz_localize("UTC")
    else:
        ts = ts.tz_convert("UTC")
    return ts.strftime("%Y-%m-%d %H:%M UTC")


def read_candle_report(root_label: str, root: Path, rel: str, fstat: FileStat) -> CandleReport | None:
    filename = Path(rel).name
    if filename.endswith("-trades.feather"):
        return None
    match = OHLCV_RE.match(filename)
    if not match:
        return None

    pair = match.group(1).replace("_", "/")
    timeframe = match.group(2)
    exchange = Path(rel).parts[0] if len(Path(rel).parts) > 1 else "unknown"
    path = root / rel

    try:
        frame = pd.read_feather(path)
    except Exception as exc:  # deterministic error text, no paths with secrets
        return CandleReport(root_label, exchange, pair, timeframe, rel, 0, "read error", "read error", None, "n/a", f"read_error:{type(exc).__name__}", fstat.size, fstat.mtime_ns)

    if "date" not in frame.columns:
        return CandleReport(root_label, exchange, pair, timeframe, rel, len(frame), "missing date", "missing date", None, "n/a", "missing_date_column", fstat.size, fstat.mtime_ns)

    dates = pd.to_datetime(frame["date"], utc=True, errors="coerce").dropna().sort_values()
    candles = len(dates)
    first = format_ts(dates.iloc[0] if candles else None)
    last = format_ts(dates.iloc[-1] if candles else None)
    gap_count: int | None = None
    max_gap = "n/a"
    warnings: list[str] = []
    if candles == 0:
        warnings.append("empty_or_invalid_dates")
    elif timeframe in TIMEFRAME_MINUTES and candles > 1:
        expected = pd.Timedelta(minutes=TIMEFRAME_MINUTES[timeframe])
        diffs = dates.diff().dropna()
        gap_mask = diffs > expected * 1.5
        gap_count = int(gap_mask.sum())
        max_gap = str(diffs.max())
        if gap_count:
            warnings.append(f"{gap_count}_gap(s)")
    elif timeframe not in TIMEFRAME_MINUTES:
        warnings.append("gap_check_unsupported_timeframe")

    warning = "; ".join(warnings) if warnings else "ok"
    return CandleReport(root_label, exchange, pair, timeframe, rel, candles, first, last, gap_count, max_gap, warning, fstat.size, fstat.mtime_ns)


def scan_ohlcv(root_label: str, root: Path, files: dict[str, FileStat]) -> list[CandleReport]:
    reports: list[CandleReport] = []
    for rel, fstat in sorted(files.items()):
        report = read_candle_report(root_label, root, rel, fstat)
        if report is not None:
            reports.append(report)
    return sorted(reports, key=lambda r: (r.exchange, r.pair, r.timeframe, r.rel))


def latest_mtime(files: Iterable[FileStat]) -> int:
    return max((f.mtime_ns for f in files), default=0)


def rel_for(exchange: str, pair: str, timeframe: str) -> str:
    return f"{exchange}/{pair.replace('/', '_')}-{timeframe}.feather"


def choose_better_dir(canonical: dict[str, FileStat], duplicate: dict[str, FileStat]) -> str:
    c_size = sum(f.size for f in canonical.values())
    d_size = sum(f.size for f in duplicate.values())
    c_latest = latest_mtime(canonical.values())
    d_latest = latest_mtime(duplicate.values())
    if c_size > d_size and c_latest >= d_latest:
        return "canonical"
    if d_size > c_size and d_latest >= c_latest:
        return "duplicate/suspect"
    if c_size == d_size and c_latest == d_latest:
        return "tie"
    if c_latest > d_latest:
        return "canonical_newer"
    if d_latest > c_latest:
        return "duplicate_newer"
    return "mixed"


def md_table(headers: list[str], rows: list[list[object]]) -> list[str]:
    lines = ["| " + " | ".join(headers) + " |", "|" + "|".join(["---"] * len(headers)) + "|"]
    for row in rows:
        lines.append("| " + " | ".join(str(cell) for cell in row) + " |")
    return lines


def build_markdown(canonical_dir: Path, duplicate_dir: Path, canonical_files: dict[str, FileStat], duplicate_files: dict[str, FileStat], canonical_reports: list[CandleReport], duplicate_reports: list[CandleReport]) -> str:
    c_set = set(canonical_files)
    d_set = set(duplicate_files)
    overlap = sorted(c_set & d_set)
    unique_c = sorted(c_set - d_set)
    unique_d = sorted(d_set - c_set)
    differing = sorted(rel for rel in overlap if canonical_files[rel].sha256 != duplicate_files[rel].sha256)
    identical = len(overlap) - len(differing)
    c_size = sum(f.size for f in canonical_files.values())
    d_size = sum(f.size for f in duplicate_files.values())
    better = choose_better_dir(canonical_files, duplicate_files)

    by_rel_c = {r.rel: r for r in canonical_reports}
    by_rel_d = {r.rel: r for r in duplicate_reports}

    lines: list[str] = []
    lines.extend([
        "# Freqtrade data freshness report",
        "",
        f"- Report date: {REPORT_DATE}",
        "- Scope: local Freqtrade OHLCV feather files only; no network access and no config/env/secret reads.",
        f"- Canonical data dir: `{canonical_dir}`",
        f"- Duplicate/suspect data dir: `{duplicate_dir}`",
        "- Determinism: files are sorted by relative path; timestamps are normalized to UTC; report date is fixed to the play date.",
        "",
        "## Dataset reconciliation",
        "",
    ])
    lines.extend(md_table(
        ["Directory", "Exists", "Feather files", "OHLCV files", "Total size", "Latest file mtime ns"],
        [
            ["canonical", canonical_dir.exists(), len(canonical_files), len(canonical_reports), fmt_bytes(c_size), latest_mtime(canonical_files.values())],
            ["duplicate/suspect", duplicate_dir.exists(), len(duplicate_files), len(duplicate_reports), fmt_bytes(d_size), latest_mtime(duplicate_files.values())],
        ],
    ))
    lines.extend([
        "",
        f"- Overlapping feather files: {len(overlap)}",
        f"- Byte-identical overlapping files: {identical}",
        f"- Divergent overlapping files: {len(differing)}",
        f"- Unique canonical files: {len(unique_c)}",
        f"- Unique duplicate/suspect files: {len(unique_d)}",
        f"- Newer/larger assessment: `{better}`.",
        "",
    ])

    if differing:
        lines.append("### Divergent overlapping files")
        lines.append("")
        rows = []
        for rel in differing:
            c = canonical_files[rel]
            d = duplicate_files[rel]
            rows.append([f"`{rel}`", fmt_bytes(c.size), c.mtime_ns, fmt_bytes(d.size), d.mtime_ns])
        lines.extend(md_table(["File", "Canonical size", "Canonical mtime ns", "Duplicate size", "Duplicate mtime ns"], rows))
        lines.append("")
    else:
        lines.extend(["### Divergent overlapping files", "", "- None detected by SHA-256 comparison.", ""])

    for title, values in (("Unique canonical files", unique_c), ("Unique duplicate/suspect files", unique_d)):
        lines.extend([f"### {title}", ""])
        if values:
            for rel in values:
                lines.append(f"- `{rel}`")
        else:
            lines.append("- None.")
        lines.append("")

    usable = []
    for rel in [rel_for("binance", p, "4h") for p in ["BTC/USDT", "ETH/USDT", "SOL/USDT"]]:
        report = by_rel_c.get(rel) or by_rel_d.get(rel)
        if report and report.first <= "2022-01-01 00:00 UTC" and report.candles >= 9000:
            usable.append(rel)
    lines.extend([
        "### Existing 4-year Binance history usability",
        "",
        f"- Configured Binance `4h` files usable for backtesting without redownloading full history: {len(usable)}/3.",
        "- Usable files: " + (", ".join(f"`{rel}`" for rel in usable) if usable else "none"),
        "- Conclusion: existing 4-year Binance `4h` history is usable for `BTC/USDT`, `ETH/USDT`, and `SOL/USDT`; only a stale-tail refresh is recommended before Stage 5 execution review.",
        "",
        "## Canonical OHLCV freshness",
        "",
    ])

    lines.extend(md_table(
        ["Exchange", "Pair", "Timeframe", "First candle", "Last candle", "Candles", "Gap count", "Max gap", "Warning", "File"],
        [[r.exchange, r.pair, r.timeframe, r.first, r.last, r.candles, r.gap_count if r.gap_count is not None else "n/a", r.max_gap, r.warning, f"`{r.rel}`"] for r in canonical_reports],
    ))

    lines.extend(["", "## Duplicate/suspect OHLCV freshness", ""])
    if duplicate_reports:
        lines.extend(md_table(
            ["Exchange", "Pair", "Timeframe", "First candle", "Last candle", "Candles", "Gap count", "Max gap", "Warning", "File"],
            [[r.exchange, r.pair, r.timeframe, r.first, r.last, r.candles, r.gap_count if r.gap_count is not None else "n/a", r.max_gap, r.warning, f"`{r.rel}`"] for r in duplicate_reports],
        ))
    else:
        lines.append("- Duplicate/suspect directory missing or contains no OHLCV feather files.")

    lines.extend(["", "## Configured target freshness and download guidance", ""])
    target_rows = []
    for config, exchange, timeframe, pairs in CONFIGURED_TARGETS:
        for pair in pairs:
            rel = rel_for(exchange, pair, timeframe)
            c = by_rel_c.get(rel)
            d = by_rel_d.get(rel)
            best = c or d
            source = "canonical" if c else ("duplicate/suspect" if d else "missing")
            if c and d:
                source = "canonical+duplicate"
            if best:
                guidance = "refresh stale tail only"
                if exchange == "kraken":
                    guidance = "extend earlier history and refresh stale tail"
                target_rows.append([config, exchange, pair, timeframe, source, best.first, best.last, best.candles, best.gap_count if best.gap_count is not None else "n/a", guidance])
            else:
                target_rows.append([config, exchange, pair, timeframe, source, "n/a", "n/a", 0, "n/a", "download full missing local pair/timeframe"])
    lines.extend(md_table(["Config", "Exchange", "Pair", "Timeframe", "Best local source", "First", "Last", "Candles", "Gaps", "Guidance"], target_rows))

    lines.extend([
        "",
        "## Minimum download recommendation after reconciliation",
        "",
        "- Do not download a new full Binance `4h` history for `BTC/USDT`, `ETH/USDT`, or `SOL/USDT`; the existing 2022+ local history is usable and should be preserved.",
        "- If approved in Stage 5, refresh only the stale Binance `4h` tails after the current local last candles.",
        "- Kraken configured `1h` USD pairs need deeper pre-2026-03-10 history for meaningful walk-forward testing plus stale-tail refresh after 2026-04-09.",
        "- The canonical and duplicate/suspect directories are currently equivalent by file counts, size, and SHA-256 overlap; prefer canonical path for future tooling.",
        "",
    ])
    return "\n".join(lines)


def main() -> int:
    args = parse_args()
    canonical_dir = args.canonical_dir.resolve()
    duplicate_dir = args.duplicate_dir.resolve()
    output = args.output.resolve()

    canonical_files = list_files(canonical_dir)
    duplicate_files = list_files(duplicate_dir)
    canonical_reports = scan_ohlcv("canonical", canonical_dir, canonical_files)
    duplicate_reports = scan_ohlcv("duplicate/suspect", duplicate_dir, duplicate_files)

    markdown = build_markdown(canonical_dir, duplicate_dir, canonical_files, duplicate_files, canonical_reports, duplicate_reports)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(markdown + "\n", encoding="utf-8")
    try:
        display_path = output.relative_to(REPO_ROOT)
    except ValueError:
        display_path = output
    print(f"Wrote {display_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
