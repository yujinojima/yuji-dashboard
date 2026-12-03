# AI Harness Standardisation (Linux source → Mac light) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One canonical set of AI mechanisms (agents, skills, Tron) in Linux `ai-core`, installed by symlink on Linux and pushed to a deliberately light MacBook setup where Tron routes to conductor / goal-orchestrator / day-manager.

**Architecture:** A plain-text manifest in `ai-core/harness/` lists every agent and skill and which machine gets it. `install.sh` symlinks manifest entries into Claude Code's agent/skill dirs on the machine it runs on. `sync-mac.sh` rsyncs the bundle from Linux to `~/.yuji-ai` on the Mac (with a drift guard so Mac-side edits are never silently overwritten) and then runs `install.sh mac` there. Tron is split into a shared core plus a per-machine profile, built into one prompt file per machine.

**Tech Stack:** Bash (3.2-compatible), rsync, ssh over Tailscale, `shasum -a 256`, Claude Code agent/skill file formats.

**Spec:** The design agreed in session 2026-11-30 (summarised in "Design decisions" below; no separate spec file).

## Design decisions (the spec)

- **Source of truth:** Linux `~/Desktop/YujiProject/ai-core/`. The Mac never originates changes; it receives them.
- **Mac stays light:** Mac gets Tron (light profile), skills `conductor`, `goal-orchestrator`, `day-manager`, and six workers: `code-reviewer`, `tdd-guide`, `build-error-resolver`, `security-reviewer`, `epistem`, `debugger`. No Director/Ideator/Money Maker/Behaviour Manager, no revenue tagging, no ECC plugin.
- **One-time import Mac → Linux:** `conductor`, `goal-orchestrator`, `day-manager` skills and the `debugger` agent move into `ai-core` and become canonical there.
- **Retired on Mac:** `explainer` (→ `epistem`), `test-writer` (→ `tdd-guide`). Mac's own `code-reviewer` is replaced by the ai-core one.
- **Linux Tron routing:** `plan` on a product repo → conductor; `feature` that passes goal-orchestrator's triage → goal-orchestrator; Ralph-enabled projects keep Ralph unless the user explicitly asks for goal-orchestrator; everything else keeps the current router flows.
- **Machine-local, never synced:** `~/.claude/settings.json`, `~/.claude/plugins`, `day-manager/plans/`, project-level `product/` and `features/` state.

## Global Constraints

- All harness scripts run under macOS `/bin/bash` 3.2: no associative arrays, no `mapfile`/`readarray`, no `${var,,}`, no `&>>`.
- Checksums use `shasum -a 256` on both machines (identical output format).
- Mac bundle root: `$HOME/.yuji-ai` (layout mirrors ai-core: `agents/`, `skills/`, `tron/`, `harness/`).
- Install targets — Linux: agents → `$YUJI_WORKSPACE/.claude/agents/`, skills → `$HOME/.claude/skills/`. Mac: agents → `$HOME/.claude/agents/`, skills → `$HOME/.claude/skills/`.
- Never delete a pre-existing real file or directory at a target: move it to `$HOME/.claude/backups/harness-<YYYYmmdd-HHMMSS>/`.
- Mac SSH host: the `Host` entry already used by `mac-mount` in `~/.bashrc` (user `yujinojima`, Tailscale IP). Scripts read it from `$MAC_SSH` (default: that host alias).
- Work on branch `feat/harness-standardisation`; one Conventional Commit per task; never push without the user asking.
- Paths may contain spaces; quote every expansion.

## Review Focus

1. **Mac goes offline mid-sync** (Tailscale drop, exit 255, as seen 2026-11-30): expect a non-zero exit and the Mac's existing `~/.yuji-ai` untouched, never half-written. → Task 6 test `test_sync_unreachable_leaves_target`.
2. **User edited a synced file on the Mac** (e.g. tweaked `conductor/SKILL.md` there): expect sync to abort and list the changed files, unless `--force` is passed. → Task 6 test `test_sync_drift_aborts`.
3. **A real file already sits at an install target** (Mac's current `~/.claude/skills/conductor` dir, or ECC's agent files): expect it moved to backups, not overwritten or deleted. → Task 3 test `test_install_backs_up_real_files`.
4. **Re-running install, or removing an entry from the manifest:** expect no changes on the second run, and stale bundle symlinks pruned while foreign symlinks are left alone. → Task 3 tests `test_install_idempotent`, `test_install_prunes_stale_links`.
5. **A Ralph-enabled project's feature request gets hijacked by goal-orchestrator:** expect Tron to keep Ralph for ALLOK8R/The-Life-Experiment/parallax/yujinojimasite unless the user names goal-orchestrator. → Task 5 verification step.

---

## File Structure

```
ai-core/
  harness/
    manifest.txt          # kind name targets   (+ retire lines)
    lib.sh                # manifest parsing + shared helpers (sourced)
    check.sh              # validates manifest, frontmatter, cross-refs, Tron build freshness
    build-tron.sh         # core + profile → tron/build/tron-<machine>.md
    install.sh            # symlink manifest entries for one machine
    sync-mac.sh           # Linux → Mac bundle push with drift guard, then remote install
    tests/run.sh          # bash test runner; fixtures built in mktemp dirs
  tron/
    core.md               # identity, responsibilities, handoff format, guardrails (from agents/tron.md)
    profiles/linux.md     # revenue orchestration, parallel builders, workspace context, router pointer
    profiles/mac.md       # light routing table to conductor / goal-orchestrator / day-manager
    router.md             # MODIFY: add conductor + goal-orchestrator routes, Ralph exception
    build/tron-linux.md   # GENERATED (committed so check.sh can verify freshness)
    build/tron-mac.md     # GENERATED
  agents/debugger.md      # IMPORTED from Mac
  skills/conductor/       # IMPORTED from Mac
  skills/goal-orchestrator/
  skills/day-manager/
```

### Manifest format (`manifest.txt`)

One entry per line, whitespace-separated, `#` comments:

```
# kind    name                 targets
agent     code-reviewer        linux,mac
skill     day-manager          mac
retire    agent explainer      mac
```

`kind` ∈ `agent|skill|retire`. `targets` ∈ comma list of `linux`,`mac`. An `agent` resolves to `agents/<name>.md`; a `skill` to `skills/<name>/SKILL.md`. `retire` lines name a kind, name and machine whose existing install target is moved to backups.

---

### Task 1: Manifest, lib and check.sh

**Files:**
- Create: `ai-core/harness/manifest.txt`, `ai-core/harness/lib.sh`, `ai-core/harness/check.sh`, `ai-core/harness/tests/run.sh`

**Interfaces:**
- Produces (in `lib.sh`, all read `$HARNESS_ROOT`, default = parent of `harness/`):
  - `manifest_entries <machine>` → prints `kind<TAB>name` for every agent/skill targeted at `<machine>`
  - `manifest_retired <machine>` → prints `kind<TAB>name` for retire lines targeting `<machine>`
  - `entry_source <kind> <name>` → prints the absolute source path (`.../agents/<name>.md` or `.../skills/<name>`)
  - `die <msg>` → prints `ERROR: <msg>` to stderr, exits 1
- Produces: `check.sh` exits 0 on success, 1 with one `FAIL: ...` line per problem.

- [ ] **Step 1: Write the failing tests** in `tests/run.sh` (each builds a fixture root under `mktemp -d` and sets `HARNESS_ROOT`):
  - `test_manifest_entries_filters_by_machine`: manifest with `agent a linux,mac` / `skill s mac` → `manifest_entries linux` prints exactly `agent\ta`; `mac` prints both.
  - `test_check_missing_source_fails`: manifest names `agent ghost linux` with no `agents/ghost.md` → `check.sh` exits 1, stdout contains `FAIL: agent ghost: missing agents/ghost.md`.
  - `test_check_frontmatter_name_mismatch_fails`: `agents/a.md` with `name: b` → contains `FAIL: agent a: frontmatter name is 'b'`.
  - `test_check_bad_target_fails`: target `windows` → contains `FAIL: bad target 'windows'`.
  - `test_check_dangling_skill_ref_fails`: `skills/s/SKILL.md` (targeted `mac`) containing `~/.claude/skills/other/` where `other` isn't targeted at mac → contains `FAIL: skill s references ~/.claude/skills/other (not installed on mac)`.
  - `test_check_clean_fixture_passes`: valid fixture → exit 0.
  Runner prints `PASS name` / `FAIL name`, exits non-zero if any fail.

- [ ] **Step 2: Run** `bash ai-core/harness/tests/run.sh` — Expected: all six FAIL (`lib.sh` / `check.sh` not found).

- [ ] **Step 3: Implement `lib.sh` and `check.sh`.** Parse with `awk`/`while read`. check.sh validates: every entry resolves; frontmatter `name:` equals file/dir name and `description:` is non-empty; targets valid; `~/.claude/skills/<x>` references inside a skill resolve to a skill installed on every machine that skill targets; and (from Task 4 onward, skipped when `tron/core.md` is absent) `build-tron.sh --check` passes.

- [ ] **Step 4: Run tests** — Expected: 6 PASS.

- [ ] **Step 5: Write the real `manifest.txt`.** `linux,mac`: `code-reviewer tdd-guide build-error-resolver security-reviewer epistem debugger` (agents), `conductor goal-orchestrator` (skills). `mac` only: skill `day-manager`. `linux` only: every other file in `ai-core/agents/` except `tron.md`. Retire on mac: `agent explainer`, `agent test-writer`. (`check.sh` will fail on `debugger`/the three skills until Task 2. That's expected.)

- [ ] **Step 6: Commit** (on new branch `feat/harness-standardisation`)
```bash
git checkout -b feat/harness-standardisation
git add ai-core/harness
git commit -m "feat(harness): add manifest, lib and check for shared AI harness"
```

### Task 2: Import Mac assets into ai-core

**Files:**
- Create: `ai-core/skills/conductor/**`, `ai-core/skills/goal-orchestrator/**`, `ai-core/skills/day-manager/**` (excluding `plans/`), `ai-core/agents/debugger.md`
- Modify: `ai-core/.gitignore` (add `skills/day-manager/plans/`)

**Interfaces:**
- Consumes: `check.sh` from Task 1.

- [ ] **Step 1: Confirm Mac reachable:** `ssh "$MAC_SSH" true` exits 0. If not, ask the user to wake the Mac / enable Remote Login; do not proceed.
- [ ] **Step 2: Copy** with `rsync -a --exclude plans/ "$MAC_SSH":.claude/skills/{conductor,goal-orchestrator,day-manager} ai-core/skills/` and `rsync -a "$MAC_SSH":.claude/agents/debugger.md ai-core/agents/`. Exclude the compiled `day-manager/scripts/cal` binary only if `git check-ignore` flags it; otherwise keep it (Mac needs it).
- [ ] **Step 3: Verify byte-identical:** run `shasum -a 256` over each imported tree on both machines and diff. Expected: no differences.
- [ ] **Step 4: Run** `bash ai-core/harness/check.sh` — Expected: exit 0 (the Task 1 missing-source failures are gone).
- [ ] **Step 5: Commit** the imported files plus every other manifest-referenced file under `ai-core/agents/` (currently untracked):
```bash
git add ai-core/skills/{conductor,goal-orchestrator,day-manager} ai-core/agents ai-core/.gitignore
git commit -m "feat(harness): import conductor, goal-orchestrator, day-manager and debugger from Mac"
```

### Task 3: install.sh

**Files:**
- Create: `ai-core/harness/install.sh`
- Modify: `ai-core/harness/tests/run.sh`

**Interfaces:**
- Consumes: `manifest_entries`, `manifest_retired`, `entry_source` from `lib.sh`.
- Produces: `install.sh <linux|mac> [--dry-run]`. Honors `HOME`, `HARNESS_ROOT`, `YUJI_WORKSPACE` (required for `linux`). Prints one line per action: `link <target>`, `backup <target> -> <backupdir>`, `prune <target>`, `retire <target>`, `ok <target>` (already correct).

- [ ] **Step 1: Write failing tests** (fixture HOME under `mktemp -d`, root path containing a space, e.g. `$tmp/Yuji Root`):
  - `test_install_links_entries`: after `install.sh mac`, `$HOME/.claude/agents/a.md` is a symlink resolving to `$HARNESS_ROOT/agents/a.md`; `$HOME/.claude/skills/s` → `$HARNESS_ROOT/skills/s`.
  - `test_install_linux_agents_go_to_workspace`: `install.sh linux` puts agent links in `$YUJI_WORKSPACE/.claude/agents/`, not `$HOME/.claude/agents/`.
  - `test_install_backs_up_real_files`: pre-existing real dir `$HOME/.claude/skills/s/` with file `x` → after install it's a symlink and `$HOME/.claude/backups/harness-*/skills/s/x` exists.
  - `test_install_idempotent`: second run prints only `ok` lines; no new backup dir.
  - `test_install_prunes_stale_links`: link pointing into `$HARNESS_ROOT` for an entry no longer in the manifest is removed; a symlink pointing elsewhere (e.g. `/tmp/foreign`) is left alone.
  - `test_install_retire_moves_to_backup`: real `$HOME/.claude/agents/explainer.md` with `retire agent explainer mac` → moved to backups.
  - `test_install_dry_run_changes_nothing`: `--dry-run` prints actions but the filesystem checksum is unchanged.
- [ ] **Step 2: Run tests** — Expected: the 7 new tests FAIL.
- [ ] **Step 3: Implement `install.sh`.** Use `ln -sfn` for replace. One backup dir per run, created lazily. Pruning only considers symlinks whose `readlink` starts with `$HARNESS_ROOT/`.
- [ ] **Step 4: Run tests** — Expected: all PASS (13 total).
- [ ] **Step 5: Commit** `feat(harness): add install.sh with backup, prune and retire`.

### Task 4: Split Tron into core + profiles, build script

**Files:**
- Create: `ai-core/tron/core.md`, `ai-core/tron/profiles/linux.md`, `ai-core/tron/profiles/mac.md`, `ai-core/harness/build-tron.sh`, `ai-core/tron/build/tron-{linux,mac}.md` (generated)
- Modify: `ai-core/harness/tests/run.sh`, `ai-core/harness/check.sh` (freshness check now active)

**Interfaces:**
- Produces: `build-tron.sh` writes `tron/build/tron-<m>.md` = `core.md` + blank line + `profiles/<m>.md` for m ∈ {linux, mac}. `build-tron.sh --check` exits 1 with `FAIL: tron/build/tron-<m>.md is stale` if a rebuild would differ.

- [ ] **Step 1: Write failing tests:** `test_build_tron_concatenates` (fixture core `C`, profile `P` → build file is `C\n\nP`) and `test_build_tron_check_detects_stale` (edit core after building → `--check` exits 1 with the stale message).
- [ ] **Step 2: Run** — Expected: 2 FAIL.
- [ ] **Step 3: Split `ai-core/agents/tron.md`** with no rewording:
  - `core.md`: frontmatter, Role, Responsibilities, Inputs, Outputs, Working Style, Handoff Format (without the Revenue tag / Time to revenue lines), Guardrails.
  - `profiles/linux.md`: Revenue Orchestration; the two revenue lines added back to the handoff template; Parallel Builder Execution; Example Tasks; Logging; Workspace Context; plus `Router playbook: ai-core/tron/router.md`.
  - `profiles/mac.md` (new, ≤40 lines): context = `~/Developer/projects/<name>/` (read its CLAUDE.md first); routing table: product direction / roadmap / "what next" / multiple worktrees → `/conductor`; a feature or ticket passing goal-orchestrator's triage → `/goal-orchestrator`; day planning → `/day-manager`; bug → `debugger`; review → `code-reviewer` (+ `security-reviewer` for auth/payments); explain → `epistem`; small change → do it directly. States explicitly: no Director/Ideator/Money Maker on this machine, no revenue tags; cross-project or strategic questions → "take this to Tron on Linux".
- [ ] **Step 4: Implement `build-tron.sh`**, run it, and run tests — Expected: all PASS. Then `bash ai-core/harness/check.sh` — Expected: exit 0.
- [ ] **Step 5: Commit** `refactor(tron): split into core and per-machine profiles with build script`. Leave `ai-core/agents/tron.md` in place until Task 7 switches the launcher.

### Task 5: Router — route to conductor and goal-orchestrator

**Files:**
- Modify: `ai-core/tron/router.md` (request-type table + new "Escalation to process skills" section)

- [ ] **Step 1: Edit the table:**
  - `plan` row: if the target repo has `product/roadmap.md` or the request is about product direction across features → `/conductor` (Director only for cross-project trade-offs); else the existing ideator → director → planner flow.
  - `feature` row: if it passes goal-orchestrator triage (observable/measurable done, more than a one-screen change, past MVP) **and** the project is not Ralph-enabled in `ai-core/configs/projects.json` → `/goal-orchestrator`; else the existing tdd-guide + builder loop. For a Ralph project, use goal-orchestrator only if the user names it.
  - Add one line: `status` of in-flight orchestrator runs → `/conductor status`.
- [ ] **Step 2: Rebuild and check:** `bash ai-core/harness/build-tron.sh && bash ai-core/harness/check.sh` — Expected: exit 0.
- [ ] **Step 3: Verify routing (Review Focus 5)** by running each prompt below as `claude -p --append-system-prompt-file ai-core/tron/build/tron-linux.md "<prompt> — reply only with the route you would take and why, do not act"`:
  - "add Stripe invoice export to ALLOK8R" → expected route: tdd-guide + builder / Ralph (ALLOK8R is Ralph-enabled), **not** goal-orchestrator.
  - "build the client-agreements feature in parallax with goal-orchestrator" → expected: `/goal-orchestrator` (user named it).
  - "what should we build next for aera-fans" → expected: `/conductor`.
  If any answer differs, tighten the router wording and repeat.
- [ ] **Step 4: Commit** `feat(tron): route product planning to conductor and features to goal-orchestrator`.

### Task 6: sync-mac.sh with drift guard

**Files:**
- Create: `ai-core/harness/sync-mac.sh`
- Modify: `ai-core/harness/tests/run.sh`

**Interfaces:**
- Consumes: `manifest_entries mac`, `entry_source`, `install.sh`.
- Produces: `sync-mac.sh [--force] [--diff] [--no-install]`. Env: `MAC_SSH` (host), `MAC_ROOT` (default `.yuji-ai`, relative to the remote home). Test seam: `SYNC_LOCAL_TARGET=<dir>` replaces ssh/rsync-over-ssh with local commands against `<dir>`; `SYNC_FAKE_UNREACHABLE=1` makes the reachability probe fail.
- Bundle contents: `harness/`, `tron/build/tron-mac.md`, plus each `mac` entry's source. Nothing else (no trading data, no other agents).
- Remote record: `<MAC_ROOT>/.sync-manifest` = `shasum -a 256` of every bundle file, written after a successful sync.

- [ ] **Step 1: Write failing tests:**
  - `test_sync_copies_only_mac_entries`: target gets `agents/debugger.md` (fixture) and not a linux-only agent.
  - `test_sync_unreachable_leaves_target`: `SYNC_FAKE_UNREACHABLE=1` → exit 1, stderr `ERROR: Mac unreachable`, target tree checksum unchanged.
  - `test_sync_drift_aborts`: sync, edit a file in the target, sync again → exit 1, stdout lists the edited path; target edit preserved.
  - `test_sync_force_overwrites_drift`: same, with `--force` → exit 0, file restored from source.
  - `test_sync_atomic_swap`: sync stages into `<MAC_ROOT>.incoming`, then swaps with `mv` (old tree kept as `<MAC_ROOT>.prev` until success). After success neither `.incoming` nor `.prev` remains.
- [ ] **Step 2: Run** — Expected: 5 new tests FAIL.
- [ ] **Step 3: Implement.** Order: probe (`ssh -o ConnectTimeout=5 "$MAC_SSH" true`) → drift check against `.sync-manifest` (skipped on first sync) → stage bundle locally in `mktemp -d` → `rsync -a --delete` to `.incoming` → remote swap → write `.sync-manifest` → unless `--no-install`, run `bash ~/.yuji-ai/harness/install.sh mac` remotely with `HARNESS_ROOT=$HOME/.yuji-ai`. `--diff` prints drift and exits 0 without syncing.
- [ ] **Step 4: Run tests** — Expected: all PASS.
- [ ] **Step 5: Commit** `feat(harness): add sync-mac with drift guard and atomic swap`.

### Task 7: Linux rollout

**Files:**
- Modify: `~/.bashrc` (`tron()` launcher), `~/.claude/settings.json` (agent teams env), `$YUJI_WORKSPACE/.gitignore` if `.claude/agents` symlinks shouldn't be committed
- Delete (with user approval at this step): `ai-core/agents/tron.md`

- [ ] **Step 1:** `bash ai-core/harness/install.sh linux --dry-run` and show the user the action list. Expected: `link` lines for all linux agents into `$YUJI_WORKSPACE/.claude/agents/` and for conductor + goal-orchestrator into `~/.claude/skills/`; no `backup` lines for ECC files (different target dir).
- [ ] **Step 2:** Run it for real, then re-run. Expected: second run prints only `ok` lines.
- [ ] **Step 3:** In `~/.bashrc` `tron()`, change the prompt file to `"$YUJI_WORKSPACE/ai-core/tron/build/tron-linux.md"`. Add `"env": {"CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1"}` and `"teammateMode": "in-process"` to `~/.claude/settings.json` (goal-orchestrator team mode needs them). Use the `update-config` skill for the settings change.
- [ ] **Step 4: Verify:** `bash -ic 'type tron'` shows the new path; in a fresh `tron` session, `/agents` lists `director` and `debugger` (project scope), and the skill list includes `conductor` and `goal-orchestrator`.
- [ ] **Step 5:** Ask the user before removing `ai-core/agents/tron.md`. On yes, `git rm` it, re-run `check.sh` (expected: exit 0) and commit `chore(harness): roll out on Linux, retire monolithic tron agent`.

### Task 8: Mac rollout

**Files (Mac):**
- Create: `~/.yuji-ai/` (via sync)
- Modify: `~/.zshrc` (add `tron` function), `~/Developer/README.md` ("Claude agents" section), `~/Developer/_templates/project/CLAUDE.md` if it lists agents

- [ ] **Step 1:** `bash ai-core/harness/sync-mac.sh --no-install`. Expected: exit 0; `ssh "$MAC_SSH" ls ~/.yuji-ai` shows `agents harness skills tron`.
- [ ] **Step 2:** `ssh "$MAC_SSH" 'HARNESS_ROOT=$HOME/.yuji-ai bash ~/.yuji-ai/harness/install.sh mac --dry-run'`. Expected: `backup` for the existing real `conductor`, `goal-orchestrator`, `day-manager` skill dirs and `code-reviewer.md`, `debugger.md`; `retire` for `explainer.md` and `test-writer.md`; `link` for the six workers and three skills. Show this list to the user, then run without `--dry-run`.
- [ ] **Step 3:** Append to the Mac's `~/.zshrc`, only if no `tron()` is defined there yet:
  `tron() { claude --append-system-prompt-file "$HOME/.yuji-ai/tron/build/tron-mac.md" "$@"; }`
- [ ] **Step 4:** Update the Mac's `~/Developer/README.md` "Claude agents" section: list the six workers and three skills, say they're managed from Linux `ai-core` via `sync-mac.sh`, and say edits made on the Mac will be blocked by the drift guard.
- [ ] **Step 5: Verify on Mac:** in a new `tron` session in `~/Developer/projects/parallax-studios`, `/agents` shows exactly the six workers at user scope; asking "status of the runs" invokes `/conductor` and reads `product/conductor.json`. Then `bash ai-core/harness/sync-mac.sh` from Linux. Expected: no drift and only `ok` install lines.
- [ ] **Step 6: Commit** any ai-core changes made during rollout: `chore(harness): roll out light profile on Mac`.

### Task 9: Docs and memory

**Files:**
- Modify: `ai-core/docs/agent-registry.md` (add a Machine column; add conductor, goal-orchestrator, day-manager, debugger), `CLAUDE.md` (workspace root: a short "Shared harness" section pointing to `ai-core/harness/` and the edit-on-Linux-then-`sync-mac.sh` rule)
- Create: memory file `project_ai_harness_sync.md` + a pointer line in `MEMORY.md`

- [ ] **Step 1:** Make the doc edits. Run `bash ai-core/harness/check.sh && bash ai-core/harness/tests/run.sh` — Expected: exit 0, all PASS.
- [ ] **Step 2:** Write the memory: "Linux ai-core is canonical for agents/skills/Tron; Mac is a light mirror at ~/.yuji-ai synced by ai-core/harness/sync-mac.sh; never edit on Mac." Include **Why:** and **How to apply:** lines.
- [ ] **Step 3: Commit** `docs(harness): document shared harness and machine split`.
