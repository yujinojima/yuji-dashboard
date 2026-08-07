# Filesystem Cleanup & Registry Accuracy — Design

Date: 2026-08-07
Status: Approved

## Problem

`CLAUDE.md`, `ai-core/docs/workspace-overview.md`, and `ai-core/configs/projects.json`
describe a workspace structure that no longer matches disk reality:

- They reference `ralph/`, `everything-claude-code/`, and `projects/` at the root — none exist.
- `projects.json` still points 9 of 11 registered projects at the pre-rename path
  `/home/yuji/Desktop/Yuji Project/...` (with a space); only `yujinojimasite` and
  `parallax_studios` were updated after the rename to `YujiProject` (no space).
- At least 7 real, active projects exist on disk with no registry entry at all:
  `monash-research`, `project-crypto-automation`, `project-yula`,
  `obsidian_trade_journals`, `yujidashboard` (registered under the wrong key
  `lldashboard`), `ynojima-mk5`, and `ai-core/millionaire` (a full trading-agent
  subsystem with its own cron jobs, agents, and state — not passive shared infra).
- Root contains confirmed dead weight: a nested duplicate `YujiProject/YujiProject/`
  (364M, untracked), a stray clone of the `superpowers` plugin repo (1.3M, untracked,
  redundant with the installed plugin), an empty root-owned backup directory
  (`freqtrade.empty-root-backup-20260519013340/`), and stale pre-refactor loose files
  at root (`habits.json`, `dashboard.log`, `dashboard.pid`) that `start.sh` no longer
  reads (it now delegates to `yujidashboard/launch-dashboard.sh`, which keeps its own
  live copies of these files).
- A separate root-owned sibling directory `/home/yuji/Desktop/Yuji Project/` (with
  space) is dead but outside this repo and owned by `root` — cannot be safely modified
  by this cleanup.

## Scope

In scope:
1. Archive confirmed-dead paths (move, do not delete).
2. Consolidate genuinely-misplaced-but-not-dead personal files into `personal/`.
3. Correct and extend `ai-core/configs/projects.json` to match disk reality, and add a
   `category` field per project.
4. Correct `CLAUDE.md` and `ai-core/docs/workspace-overview.md` to describe the actual
   structure, and point both at `projects.json` as the single source of truth for the
   project list instead of hand-maintained prose tables.

Out of scope (deferred to future specs):
- Physically regrouping active/live projects into domain subfolders (blocked on
  updating every absolute path in cron jobs, `launch.sh`/`pm2` configs, and the
  Telegram bot — separate, higher-risk effort).
- Redesigning how the agent system (Director/Tron/domain agents, the
  `everything-claude-code` library, and `ai-core/millionaire`'s own agent loop)
  coordinates.
- Reconciling the two freqtrade OHLCV data directories (canonical
  `freqtrade/user_data/data` vs. the nested duplicate's copy) — this is real data work
  the project's own `ai-core/scripts/openclaw-historical-data-loop.sh` already calls
  for; this cleanup only preserves both copies via archiving, it does not merge them.
- The 6G/5.9G sizes of `polymarket-bot`/`ALLOK8R` (likely `node_modules`/`.venv`
  bloat) — a disk-hygiene/gitignore question, not a structure question.

## Design

### 1. Archive confirmed dead weight

Create `_archive/2026-08-07-cleanup/` at the workspace root. Move into it, preserving
relative structure:

- `YujiProject/YujiProject/` → `_archive/2026-08-07-cleanup/nested-YujiProject-dup/`
  - Note in a README inside: `ai-core/tradepractice/alarms/state/*.last_alert` here
    are not present in canonical `ai-core` — check before permanent deletion.
  - Note: `freqtrade/user_data/data` here is same size as canonical with 66 newer
    files — do not delete until the data-reconciliation task is run.
- `superpowers/` → `_archive/2026-08-07-cleanup/superpowers-stray-clone/`
- `freqtrade.empty-root-backup-20260519013340/` → `_archive/2026-08-07-cleanup/freqtrade-empty-root-backup/`
- `habits.json`, `dashboard.log`, `dashboard.pid` (root copies only) →
  `_archive/2026-08-07-cleanup/root-dashboard-leftovers/`

Add `_archive/README.md` documenting the convention: dated subfolders for anything
removed from active use, so future cleanups don't just delete history.

Not touched: `/home/yuji/Desktop/Yuji Project/` (root-owned, outside repo) — document
in `workspace-overview.md` as "known dead, requires manual `sudo rm -rf` by Yuji."

### 2. Consolidate misplaced personal files

Create `personal/` at root. Move `Profile.pdf` and `bills-card.png` there (not
archived — still active personal files, just not workspace/project material).

### 3. Fix `ai-core/configs/projects.json`

- Update path for every entry currently under `/home/yuji/Desktop/Yuji Project/...`
  to `/home/yuji/Desktop/YujiProject/...`.
- Rename key `lldashboard` → `yujidashboard` (matches actual directory name).
- Add entries for: `monash_research`, `project_crypto_automation`, `project_yula`,
  `obsidian_trade_journals`, `ynojima_mk5`, `millionaire` (path
  `ai-core/millionaire`, relative to workspace root since it's nested infra).
  Each gets `path`, `type`, `stack` (best-effort from directory contents), and a short
  `notes` field.
- Add a `category` field to every entry, one of: `web-app`, `trading-bot`,
  `content-toolkit`, `research`, `agent-subsystem`, `dormant`.

### 4. Fix docs

- `CLAUDE.md` (root): update the "Workspace Structure" tree to match reality (remove
  `ralph/`, `everything-claude-code/`, `projects/`; add `_archive/`, `personal/`,
  `monash-research/`, `project-crypto-automation/`, `project-yula/`,
  `obsidian_trade_journals/`, `yujidashboard/`, `ynojima-mk5/`). Replace any
  hand-maintained project list with a pointer: "see `ai-core/configs/projects.json`
  for the authoritative, current project registry."
- `ai-core/docs/workspace-overview.md`: same corrections — fix the root path in the
  header (currently says `Yuji Project/` with a space), fix the structure diagram,
  replace the "Projects" table with a pointer to `projects.json`.

## Verification

- `cat ai-core/configs/projects.json | python3 -m json.tool` parses cleanly.
- Every `path` value in `projects.json` exists on disk (scripted check).
- `git status` shows the archived/moved paths gone from their old locations and
  present under `_archive/` or `personal/`.
- No file under active project directories (anything with a live cron job, pm2
  process, or `launch.sh`) changes path.
