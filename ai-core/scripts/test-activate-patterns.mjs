#!/usr/bin/env node
// Self-test for the activation helper. Run before/after scorer changes.
//
// Usage: node ai-core/scripts/test-activate-patterns.mjs
// Exits non-zero if any case fails. Add new cases as the bank grows.

import { execSync } from 'node:child_process'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const HELPER = path.resolve(__dirname, 'activate-patterns.mjs')

const cases = [
  {
    name: 'modal path activates modal-contract as top result',
    args: [
      '--paths=allok8r/src/components/modals/foo.tsx',
      '--symbols=openModal',
      '--agent=frontend-builder',
      '--top=1',
      '--format=json',
    ],
    expect: (out) =>
      out.activated.length === 1 &&
      out.activated[0].ref === 'frontend-builder/allok8r/modal-contract' &&
      out.activated[0].score >= 15,
  },
  {
    name: '.env path activates ONLY shared/secrets-at-boundary (no false positives)',
    args: [
      '--paths=allok8r/.env.local',
      '--keywords=secret',
      '--format=json',
    ],
    expect: (out) =>
      out.activated.length === 1 &&
      out.activated[0].ref === 'shared/secrets-at-boundary',
  },
  {
    name: 'backend service file activates serialization on ALLOK8R',
    args: [
      '--paths=allok8r/src/lib/db/event.service.ts',
      '--symbols=serializeEvent',
      '--agent=backend-builder',
      '--top=1',
      '--format=json',
    ],
    expect: (out) =>
      out.activated.length === 1 &&
      out.activated[0].ref === 'backend-builder/allok8r/serialization' &&
      out.activated[0].severity === 'critical',
  },
  {
    name: 'completely unrelated context activates nothing',
    args: [
      '--paths=some/random/path.txt',
      '--agent=nonexistent',
      '--format=json',
    ],
    expect: (out) => out.activated.length === 0,
  },
  {
    name: 'agent filter prevents cross-agent pattern activation',
    args: [
      '--paths=allok8r/src/components/modals/foo.tsx',
      '--agent=backend-builder',
      '--top=5',
      '--format=json',
    ],
    expect: (out) => out.activated.every(p => p.agent === 'backend-builder' || p.agent === 'shared') === true,
  },
  {
    name: 'TLE week-scoped page activates week-navigation',
    args: [
      '--paths=The-Life-Experiment/pages/workouts/index.vue',
      '--symbols=useWeekNavigation',
      '--agent=frontend-builder',
      '--top=1',
      '--format=json',
    ],
    expect: (out) =>
      out.activated.length === 1 &&
      out.activated[0].ref === 'frontend-builder/tle/week-navigation',
  },
  {
    name: 'scoring honors specificity (exact path > glob)',
    args: [
      '--paths=allok8r/src/components/modals/specific.tsx',
      '--symbols=openModal,useModal',
      '--agent=frontend-builder',
      '--top=3',
      '--format=json',
    ],
    expect: (out) =>
      out.activated[0].ref === 'frontend-builder/allok8r/modal-contract' &&
      out.activated[0].score > out.activated[1].score,
  },
]

let failures = 0
for (const c of cases) {
  try {
    const cmd = `node "${HELPER}" ${c.args.join(' ')}`
    const stdout = execSync(cmd, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] })
    const out = JSON.parse(stdout)
    if (c.expect(out)) {
      console.log(`  ✓  ${c.name}`)
    } else {
      failures += 1
      console.error(`  ✗  ${c.name}`)
      console.error(`      got: ${JSON.stringify(out, null, 2).split('\n').slice(0, 20).join('\n')}`)
    }
  } catch (err) {
    failures += 1
    console.error(`  ✗  ${c.name} — threw: ${err.message}`)
  }
}

console.log('')
if (failures === 0) {
  console.log(`[test] all ${cases.length} cases passed.`)
  process.exit(0)
} else {
  console.error(`[test] ${failures} of ${cases.length} cases FAILED.`)
  process.exit(1)
}
