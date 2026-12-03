#!/usr/bin/env python3
"""Mirror claude-mem decisions into an Obsidian vault as readable notes.

claude-mem stays the canonical ledger; this is a human-readable mirror, so the
run is strictly read-only against the database and idempotent against the
vault. Re-running must write nothing — the vault is a git repo, and a mirror
that rewrote unchanged notes would fill its history with noise.

Usage:
    mirror-decisions.py --db <path> --vault <path> [--since YYYY-MM-DD] [--all]

Writes Decisions/<project>/YYYY-MM-DD-<slug>.md plus a per-project Index.md,
and prints "<n> written".
"""

import argparse
import json
import os
import re
import sqlite3
import sys
import tempfile
import unicodedata

FRONTMATTER = """---
project: {project}
date: {date}
mem_id: {mem_id}
tags: [decision{extra_tags}]
---
"""


def slugify(title, limit=60):
    """ASCII-safe, path-separator-free slug.

    Path separators and unicode are the two ways a title can escape its folder
    or produce an unopenable filename, so both are stripped here rather than
    trusted to the filesystem.
    """
    norm = unicodedata.normalize("NFKD", title or "")
    ascii_only = norm.encode("ascii", "ignore").decode("ascii").lower()
    slug = re.sub(r"[^a-z0-9]+", "-", ascii_only).strip("-")
    slug = re.sub(r"-{2,}", "-", slug)[:limit].strip("-")
    return slug or "decision"


def render(row, extra_tags=""):
    project, title, subtitle, facts, narrative, created_at, mem_id = row
    date = (created_at or "")[:10]
    out = [
        FRONTMATTER.format(
            project=project or "unknown",
            date=date,
            mem_id=mem_id,
            extra_tags=extra_tags,
        ),
        "# %s\n" % (title or "Untitled decision"),
    ]
    if subtitle:
        out.append("%s\n" % subtitle)

    items = []
    if facts:
        try:
            parsed = json.loads(facts)
            if isinstance(parsed, list):
                items = [str(f) for f in parsed]
            elif parsed:
                items = [str(parsed)]
        except (ValueError, TypeError):
            items = [facts]
    if items:
        out.append("\n".join("- %s" % f for f in items) + "\n")

    if narrative:
        out.append("## Narrative\n\n%s\n" % narrative)

    out.append("[[Index|All %s decisions]]\n" % (project or "project"))
    return "\n".join(out)


def write_if_changed(path, content):
    """Write atomically, and not at all when the content already matches."""
    if os.path.exists(path):
        with open(path, encoding="utf-8") as fh:
            if fh.read() == content:
                return False
    os.makedirs(os.path.dirname(path), exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(path), suffix=".tmp")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            fh.write(content)
        os.replace(tmp, path)
    except BaseException:
        os.path.exists(tmp) and os.unlink(tmp)
        raise
    return True


def target_path(folder, date, slug, mem_id):
    """Resolve slug collisions by suffix, but keep a row on its own filename.

    A note already claimed by this mem_id keeps its path, so a re-run is a
    no-op rather than an ever-growing chain of -2, -3 files.
    """
    base = os.path.join(folder, "%s-%s" % (date, slug))
    candidate = base + ".md"
    n = 1
    while os.path.exists(candidate):
        with open(candidate, encoding="utf-8") as fh:
            head = fh.read(600)
        if ("mem_id: %s\n" % mem_id) in head:
            return candidate
        n += 1
        candidate = "%s-%d.md" % (base, n)
    return candidate


def connect_readonly(db):
    """Read-only URI connection.

    mode=ro lets a chmod-444 file open, and leaves the claude-mem worker's WAL
    writer untouched. The busy timeout covers the moment a writer holds the
    write lock; readers never block on it in WAL mode, but a checkpoint can.
    """
    con = sqlite3.connect("file:%s?mode=ro" % db, uri=True, timeout=10)
    con.execute("PRAGMA busy_timeout = 10000")
    return con


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--db", required=True)
    ap.add_argument("--vault", required=True)
    ap.add_argument("--since", default=None, help="YYYY-MM-DD")
    ap.add_argument("--all", action="store_true")
    args = ap.parse_args()

    if not os.path.exists(args.db):
        sys.stderr.write("mirror-decisions: no database at %s\n" % args.db)
        return 2

    con = connect_readonly(args.db)
    try:
        # claude-mem is third-party and migrates its own schema (it keeps a
        # schema_versions table), so optional columns are selected only when
        # they exist. Naming a dropped column would take the whole mirror down.
        present = {r[1] for r in con.execute("PRAGMA table_info(observations)")}
        optional = ("subtitle", "facts", "narrative")
        missing = [c for c in ("project", "title", "created_at", "id") if c not in present]
        if missing:
            sys.stderr.write(
                "mirror-decisions: observations is missing required columns: %s\n"
                % ", ".join(missing)
            )
            return 2

        selected = ["project", "title"]
        selected += [c if c in present else "NULL" for c in optional]
        selected += ["created_at", "id"]

        sql = "SELECT %s FROM observations WHERE type = 'decision'" % ", ".join(selected)
        params = []
        if args.since:
            sql += " AND substr(created_at, 1, 10) >= ?"
            params.append(args.since)
        sql += " ORDER BY created_at DESC, id DESC"

        rows = con.execute(sql, params).fetchall()
    finally:
        con.close()
    written = 0
    per_project = {}

    for raw in rows:
        project = raw[0] or "unknown"
        title, subtitle, facts, narrative = raw[1], raw[2], raw[3], raw[4]
        created_at, mem_id = raw[5], raw[6]
        date = (created_at or "")[:10] or "undated"

        # Keep the human-readable project name for the folder when it is safe.
        safe_project = re.sub(r"[^A-Za-z0-9 ._-]", "-", project).strip() or "unknown"
        folder = os.path.join(args.vault, "Decisions", safe_project)
        os.makedirs(folder, exist_ok=True)

        slug = slugify(title)
        path = target_path(folder, date, slug, mem_id)
        content = render(
            (project, title, subtitle, facts, narrative, created_at, mem_id)
        )
        if write_if_changed(path, content):
            written += 1
        per_project.setdefault(safe_project, []).append(
            (date, title or "Untitled decision", os.path.basename(path)[:-3])
        )

    for safe_project, entries in per_project.items():
        lines = [
            "# %s decisions\n" % safe_project,
            "%d decisions, newest first.\n" % len(entries),
        ]
        lines += ["- %s — [[%s|%s]]" % (d, link, t) for d, t, link in entries]
        index = os.path.join(args.vault, "Decisions", safe_project, "Index.md")
        if write_if_changed(index, "\n".join(lines) + "\n"):
            written += 1

    print("%d written" % written)
    return 0


if __name__ == "__main__":
    sys.exit(main())
