#!/usr/bin/env node
// Defusion scanner — Third-Wave mechanism from Yuji's epistemic cognition paper.
//
// Reads ai-core/logs/commits.jsonl (last 7 days), groups commits by project and
// agent_hint, and checks whether known p-prims in ai-core/patterns/ were cited.
// If a bug class named in an existing p-prim recurs without the p-prim being cited,
// emits a defusion prompt to ai-core/reports/defusion-<date>.md.
//
// Usage:
//   node ai-core/scripts/defusion-scan.mjs
//   node ai-core/scripts/defusion-scan.mjs --window=7         # days
//   node ai-core/scripts/defusion-scan.mjs --dry-run          # prints, doesn't write
//
// Called weekly by Behaviour Manager. Not a blocker — informational only.

import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const AI_CORE = path.resolve(__dirname, '..')
const COMMITS_LOG = path.join(AI_CORE, 'logs', 'commits.jsonl')
const PATTERNS_DIR = path.join(AI_CORE, 'patterns')
const REPORTS_DIR = path.join(AI_CORE, 'reports')

const args = new Map(process.argv.slice(2).map(a => {
  const [k, v = true] = a.replace(/^--/, '').split('=')
  return [k, v]
}))
const windowDays = Number(args.get('window') ?? 7)
const dryRun = args.get('dry-run') === true

function loadCommits() {
  if (!fs.existsSync(COMMITS_LOG)) {
    console.error(`[defusion-scan] No commits.jsonl yet — hook not installed or no commits in window.`)
    return []
  }
  const cutoff = Date.now() - windowDays * 86400_000
  return fs.readFileSync(COMMITS_LOG, 'utf8')
    .split('\n').filter(Boolean)
    .map(line => { try { return JSON.parse(line) } catch { return null } })
    .filter(Boolean)
    .filter(c => c.ts && new Date(c.ts).getTime() >= cutoff)
}

function loadPatterns() {
  if (!fs.existsSync(PATTERNS_DIR)) return []
  const patterns = []
  function walk(dir) {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name)
      if (entry.isDirectory()) walk(full)
      else if (entry.isFile() && entry.name.endsWith('.md') && entry.name !== 'README.md') {
        const body = fs.readFileSync(full, 'utf8')
        const fm = body.match(/^---\n([\s\S]*?)\n---/)?.[1] ?? ''
        const get = (k) => fm.match(new RegExp(`^${k}:\\s*(.+)$`, 'm'))?.[1]?.trim()
        const trigger = body.match(/## Defusion trigger([\s\S]*?)(?=\n## |\n?$)/)?.[1]?.trim() ?? ''
        const rel = path.relative(PATTERNS_DIR, full).replace(/\\/g, '/').replace(/\.md$/, '')
        patterns.push({
          ref: rel,                                       // e.g. frontend-builder/allok8r/modal-contract
          pattern: get('pattern') ?? path.basename(full, '.md'),
          agent: get('agent') ?? 'unknown',
          project: get('project') ?? 'unknown',
          severity: get('severity') ?? 'medium',
          triggerText: trigger,
        })
      }
    }
  }
  walk(PATTERNS_DIR)
  return patterns
}

// Heuristic: a commit "mentioned" a p-prim if subject/pattern_refs reference it.
function commitsCitingPattern(commits, pattern) {
  return commits.filter(c => {
    if (Array.isArray(c.pattern_refs) && c.pattern_refs.some(r =>
      r === pattern.ref || r.endsWith('/' + pattern.pattern) || r === pattern.pattern
    )) return true
    return false
  })
}

// Heuristic: a commit "touched" the pattern's domain if subject contains
// keywords the p-prim's trigger text names, or the project matches.
// Returns a loose confidence score 0-1 — these are signals, not proofs.
function commitsTouchingDomain(commits, pattern) {
  const domainKeywords = new Set()
  const trigger = pattern.triggerText.toLowerCase()
  // extract bare-word hints from the defusion trigger section
  for (const m of trigger.matchAll(/`([^`]+)`/g)) {
    for (const tok of m[1].toLowerCase().split(/[^a-z0-9_\-.]+/).filter(t => t.length >= 4)) {
      domainKeywords.add(tok)
    }
  }
  // include the pattern name itself
  for (const tok of pattern.pattern.split(/[-_]/)) if (tok.length >= 4) domainKeywords.add(tok.toLowerCase())

  return commits.filter(c => {
    const haystack = [c.subject, c.branch, c.files_changed].filter(Boolean).join(' ').toLowerCase()
    if (pattern.project !== 'unknown' && c.project?.toLowerCase() !== pattern.project.toLowerCase()) return false
    if (domainKeywords.size === 0) return false
    return [...domainKeywords].some(k => haystack.includes(k))
  })
}

function main() {
  const commits = loadCommits()
  const patterns = loadPatterns()

  if (commits.length === 0) {
    console.log(`[defusion-scan] No commits in last ${windowDays} days. Nothing to scan.`)
    return
  }
  if (patterns.length === 0) {
    console.log(`[defusion-scan] No p-prims loaded. Nothing to check against.`)
    return
  }

  console.log(`[defusion-scan] Scanning ${commits.length} commits against ${patterns.length} p-prims (window=${windowDays}d)`)

  const triggers = []
  const gaps = []
  let totalActivations = 0

  for (const p of patterns) {
    const cited = commitsCitingPattern(commits, p)
    const touched = commitsTouchingDomain(commits, p)
    totalActivations += cited.length
    const uncitedTouches = touched.filter(c => !cited.includes(c))

    if (uncitedTouches.length >= 3) {
      triggers.push({ pattern: p, count: uncitedTouches.length, commits: uncitedTouches })
    }
  }

  // Commits with non-empty pattern_refs that reference a file not in the bank → gap
  for (const c of commits) {
    for (const ref of c.pattern_refs ?? []) {
      if (!patterns.some(p => p.ref === ref || ref.endsWith(p.pattern))) {
        gaps.push({ ref, commit: c })
      }
    }
  }

  const activationRate = commits.length > 0
    ? (commits.filter(c => (c.pattern_refs ?? []).length > 0).length / commits.length * 100).toFixed(1)
    : '0.0'

  console.log(`  p-prim activations: ${totalActivations} across ${commits.length} commits (${activationRate}% citation rate)`)
  console.log(`  defusion triggers:  ${triggers.length}`)
  console.log(`  bank gaps:          ${gaps.length}`)

  if (triggers.length === 0 && gaps.length === 0) {
    console.log('[defusion-scan] No defusion prompts needed this window. Bank is serving.')
    return
  }

  const today = new Date().toISOString().slice(0, 10)
  const lines = [
    `# Defusion Report — ${today}`,
    '',
    `**Window:** last ${windowDays} days`,
    `**Commits scanned:** ${commits.length}`,
    `**P-prim citation rate:** ${activationRate}%`,
    '',
    '## Defusion triggers',
    '',
    'A pattern named in an existing p-prim recurred in commits **without** the p-prim being cited. This is a Third-Wave defusion moment: the naive resource is a passing cognitive event, not a permanent state. On the next commit in this context, the relevant agent should read the p-prim before writing code.',
    '',
  ]
  if (triggers.length === 0) {
    lines.push('_None this window._', '')
  } else {
    for (const t of triggers) {
      lines.push(`### \`${t.pattern.ref}\` — ${t.count} uncited touches`)
      lines.push('')
      lines.push(`- Agent: \`${t.pattern.agent}\``)
      lines.push(`- Project: \`${t.pattern.project}\``)
      lines.push(`- Severity: \`${t.pattern.severity}\``)
      lines.push('')
      lines.push('Uncited commits:')
      for (const c of t.commits.slice(0, 5)) {
        lines.push(`- \`${c.sha?.slice(0, 7)}\` ${c.ts?.slice(0, 10)} — ${c.subject}`)
      }
      if (t.commits.length > 5) lines.push(`- … ${t.commits.length - 5} more`)
      lines.push('')
      lines.push(`**Defusion prompt for next agent touching this context:**`)
      lines.push('')
      lines.push(`> Before writing code in this area, read \`ai-core/patterns/${t.pattern.ref}.md\`. Answer the plausibility-check questions. The recurring failure mode is a passing pattern, not the shape of the codebase.`)
      lines.push('')
    }
  }

  lines.push('## Bank gaps')
  lines.push('')
  lines.push('Commits cited a pattern not present in the bank. Consider adding these p-prims:')
  lines.push('')
  if (gaps.length === 0) {
    lines.push('_None this window._', '')
  } else {
    const byRef = new Map()
    for (const g of gaps) {
      const arr = byRef.get(g.ref) ?? []
      arr.push(g.commit)
      byRef.set(g.ref, arr)
    }
    for (const [ref, cs] of byRef.entries()) {
      lines.push(`- \`${ref}\` — ${cs.length} commit(s) cited, no file exists`)
    }
    lines.push('')
  }

  const out = lines.join('\n') + '\n'
  if (dryRun) {
    console.log('---')
    console.log(out)
  } else {
    fs.mkdirSync(REPORTS_DIR, { recursive: true })
    const outPath = path.join(REPORTS_DIR, `defusion-${today}.md`)
    fs.writeFileSync(outPath, out)
    console.log(`[defusion-scan] Wrote ${outPath}`)
  }
}

main()
