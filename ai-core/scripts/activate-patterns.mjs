#!/usr/bin/env node
// Pattern activation helper — reads a file path (or free-text context) and emits
// the matching p-prims as injection-ready prompt text. This is what the Router
// calls before dispatching an agent.
//
// Usage:
//   node ai-core/scripts/activate-patterns.mjs --paths="allok8r/src/components/modals/foo.tsx"
//   node ai-core/scripts/activate-patterns.mjs --paths="a.tsx,b.ts" --symbols="openModal,useModal"
//   node ai-core/scripts/activate-patterns.mjs --paths="..." --agent=frontend-builder --top=3
//   node ai-core/scripts/activate-patterns.mjs --paths="..." --format=json
//
// Output (default format): markdown block ready to paste into an agent prompt
// under a `## Activated p-prims` heading.

import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const AI_CORE = path.resolve(__dirname, '..')
const PATTERNS_DIR = path.join(AI_CORE, 'patterns')

const args = new Map(process.argv.slice(2).map(a => {
  const [k, v = 'true'] = a.replace(/^--/, '').split('=')
  return [k, v]
}))
const paths = (args.get('paths') ?? '').split(',').filter(Boolean)
const symbols = (args.get('symbols') ?? '').split(',').filter(Boolean)
const keywords = (args.get('keywords') ?? '').split(',').filter(Boolean)
const targetAgent = args.get('agent')
const top = Number(args.get('top') ?? 3)
const format = args.get('format') ?? 'markdown'

function parseFrontmatter(body) {
  const m = body.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/)
  if (!m) return { fm: {}, rest: body }
  const fm = {}
  const lines = m[1].split('\n')
  let currentKey = null
  let currentList = null
  let currentObj = null
  for (const raw of lines) {
    const line = raw
    if (/^[a-z_]+:\s*$/i.test(line)) {
      // block start (list or object follows)
      currentKey = line.replace(':', '').trim()
      currentObj = {}
      fm[currentKey] = currentObj
      currentList = null
      continue
    }
    const kv = line.match(/^([a-z_]+):\s*(.*)$/i)
    if (kv && !line.startsWith(' ')) {
      currentKey = kv[1]
      const val = kv[2].trim()
      if (val === '') {
        fm[currentKey] = ''
      } else {
        fm[currentKey] = val
      }
      currentList = null
      currentObj = null
      continue
    }
    // indented list item under a block (e.g. activates_when.paths)
    const listMatch = line.match(/^\s{2,}-\s*(.+)$/)
    if (listMatch && currentObj && currentList) {
      currentList.push(listMatch[1].replace(/^["']|["']$/g, ''))
      continue
    }
    // indented block subkey (e.g. "  paths:")
    const subKvMatch = line.match(/^\s{2,}([a-z_]+):\s*(.*)$/i)
    if (subKvMatch && currentObj) {
      const [, subK, subV] = subKvMatch
      if (subV.trim() === '' || subV.trim().startsWith('[')) {
        // expect list on following lines OR inline array
        if (subV.trim().startsWith('[')) {
          // inline ['a','b','c']
          const inner = subV.trim().replace(/^\[|\]$/g, '')
          currentObj[subK] = inner.split(',').map(s => s.trim().replace(/^["']|["']$/g, '')).filter(Boolean)
        } else {
          currentObj[subK] = []
          currentList = currentObj[subK]
        }
      } else {
        currentObj[subK] = subV.trim().replace(/^["']|["']$/g, '')
      }
    }
  }
  return { fm, rest: m[2] }
}

function loadPatterns() {
  if (!fs.existsSync(PATTERNS_DIR)) return []
  const out = []
  function walk(dir) {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name)
      if (entry.isDirectory()) walk(full)
      else if (entry.isFile() && entry.name.endsWith('.md') && entry.name !== 'README.md') {
        const body = fs.readFileSync(full, 'utf8')
        const { fm, rest } = parseFrontmatter(body)
        const rel = path.relative(PATTERNS_DIR, full).replace(/\\/g, '/').replace(/\.md$/, '')
        out.push({
          ref: rel,
          file: full,
          agent: fm.agent,
          project: fm.project,
          severity: fm.severity,
          pattern: fm.pattern,
          triggers: fm.activates_when ?? {},
          body: rest.trim(),
        })
      }
    }
  }
  walk(PATTERNS_DIR)
  return out
}

function globToRegex(glob) {
  // Minimal glob: **, *, ?, exact segments
  let re = glob
    .replace(/[.+^${}()|[\]\\]/g, '\\$&')
    .replace(/\*\*/g, '§§DOUBLESTAR§§')
    .replace(/\*/g, '[^/]*')
    .replace(/§§DOUBLESTAR§§/g, '.*')
    .replace(/\?/g, '[^/]')
  return new RegExp('^' + re + '$')
}

function score(pattern, ctx) {
  let s = 0
  const reasons = []

  // Agent filter: if caller specified an agent, patterns for other agents score 0
  if (targetAgent && pattern.agent && pattern.agent !== targetAgent) return { score: 0, reasons: [] }

  // Path match (specificity: 10 per hit)
  const patternPaths = pattern.triggers?.paths ?? []
  for (const glob of patternPaths) {
    const re = globToRegex(glob)
    for (const p of ctx.paths) {
      if (re.test(p)) {
        s += 10
        reasons.push(`path:${p} ~ ${glob}`)
      }
    }
  }

  // Symbol match (5 per hit)
  const patternSymbols = pattern.triggers?.symbols ?? []
  for (const sym of patternSymbols) {
    for (const c of ctx.symbols) {
      if (c === sym || c.includes(sym) || sym.includes(c)) {
        s += 5
        reasons.push(`symbol:${sym}`)
      }
    }
  }

  // Keyword match (2 per hit)
  const patternKeywords = pattern.triggers?.keywords ?? []
  for (const kw of patternKeywords) {
    for (const c of ctx.keywords) {
      if (c.toLowerCase() === kw.toLowerCase()) {
        s += 2
        reasons.push(`keyword:${kw}`)
      }
    }
  }

  // Severity boost — only if the pattern actually matched on something.
  // Otherwise a critical p-prim gets a floor score of 3 even with zero matches.
  if (reasons.length > 0) {
    if (pattern.severity === 'critical') s += 3
    else if (pattern.severity === 'high') s += 1
  }

  return { score: s, reasons }
}

function main() {
  const patterns = loadPatterns()
  const ctx = { paths, symbols, keywords }

  const scored = patterns
    .map(p => ({ ...p, ...score(p, ctx) }))
    .filter(p => p.score > 0)
    .sort((a, b) => b.score - a.score)
    .slice(0, top)

  if (format === 'json') {
    console.log(JSON.stringify({
      bank_size: patterns.length,
      matched: scored.length,
      activated: scored.map(p => ({
        ref: p.ref, score: p.score, reasons: p.reasons,
        severity: p.severity, agent: p.agent, project: p.project,
      })),
    }, null, 2))
    return
  }

  // Markdown injection format
  if (scored.length === 0) {
    console.log(`<!-- No p-prims activated for this context. Bank size: ${patterns.length}. Consider adding a p-prim if this context recurs. -->`)
    return
  }

  console.log(`## Activated p-prims`)
  console.log('')
  console.log(`_${scored.length} of ${patterns.length} patterns activated for this context. Read each before writing code. Answer the plausibility-check questions for each._`)
  console.log('')
  for (const p of scored) {
    console.log(`---`)
    console.log(`**${p.ref}** (severity: ${p.severity}, matched on: ${p.reasons.slice(0, 3).join('; ')})`)
    console.log('')
    console.log(p.body)
    console.log('')
  }
}

main()
