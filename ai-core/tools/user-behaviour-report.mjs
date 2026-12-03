#!/usr/bin/env node
// user-behaviour-report.mjs
// Reads ~/.claude/history.jsonl + git logs and emits a weekly operator behaviour report.
// Usage:
//   node ai-core/tools/user-behaviour-report.mjs [--since=7d] [--out=path.md] [--json]

import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';
import { execSync } from 'node:child_process';

const HOME = os.homedir();
const HISTORY = path.join(HOME, '.claude', 'history.jsonl');
const WORKSPACE = '/home/yuji/Desktop/Yuji Project';
const PROJECTS = [
  '.', 'ALLOK8R', 'The-Life-Experiment', 'social-media-manager',
  'YujiElectron', 'ai-core', 'freqtrade', 'everything-claude-code',
  'yujidashboard',
];

function parseSince(s) {
  const m = /^(\d+)([dhm])$/.exec(String(s));
  if (!m) return 7;
  const n = Number(m[1]);
  return m[2] === 'd' ? n : m[2] === 'h' ? n / 24 : n / 1440;
}

function loadHistory(sinceDays) {
  if (!fs.existsSync(HISTORY)) return [];
  const sinceMs = Date.now() - sinceDays * 86400_000;
  return fs.readFileSync(HISTORY, 'utf8')
    .split('\n')
    .filter(Boolean)
    .map(l => { try { return JSON.parse(l); } catch { return null; } })
    .filter(e => e && e.timestamp >= sinceMs);
}

function cwdLabel(p) {
  if (!p) return 'unknown';
  const rel = p.replace(WORKSPACE, '').replace(/^\/+/, '') || 'workspace';
  return rel.split('/')[0];
}

// Keyword-based subproject inference when cwd=workspace root.
// Order matters — first match wins.
const KEYWORD_TAGS = [
  { tag: 'dashboard', re: /\b(dashboard|yujidashboard|tron hud|grid|card|trends card|focus card|network card|todo card)\b/i },
  { tag: 'trading', re: /\b(trad(ing|e)|freqtrade|strategy|swarm|champion|challenger|paper( |-)trade|prim|reaction gate|attribution|backtest|tournament|smartmoney)\b/i },
  { tag: 'allok8r', re: /\b(allok8r)\b/i },
  { tag: 'life-experiment', re: /\b(life( |-)experiment|fitness coach|fitness app|coaching app)\b/i },
  { tag: 'social-media', re: /\b(social( |-)media|ig( |-)dm|instagram|meta( |-)app|link tracker|content scheduler|story reply|lead crm)\b/i },
  { tag: 'telegram', re: /\b(telegram|tron session|telegram bot|tg runner)\b/i },
  { tag: 'agents', re: /\b(behaviour manager|agent(s)?|director|money maker|ideator|epistem|researcher|content strategist|copywriter)\b/i },
  { tag: 'memory', re: /\b(memory|claude-?mem|observation|session log|checkpoint)\b/i },
  { tag: 'ralph', re: /\b(ralph|prd\.json|progress\.txt|ralph loop)\b/i },
];

function inferProject(cwd, text) {
  const cwdTag = cwdLabel(cwd);
  if (cwdTag && cwdTag !== 'workspace' && cwdTag !== 'unknown') return cwdTag;
  const t = (text || '').toLowerCase();
  for (const { tag, re } of KEYWORD_TAGS) if (re.test(t)) return tag;
  return 'general';
}

// Heuristic classifier tuned for Yuji's typing style:
// - "can we X", "lets X", "yes do X" → directive (intent is to execute)
// - broad "how should I X" / "what do you think" → exploratory
// - ambiguous one-liners → continuation
function classifyPrompt(text) {
  const t = (text || '').trim().toLowerCase();
  if (!t) return 'empty';
  if (t.startsWith('/')) return 'slash_command';
  if (t.length < 15) return 'continuation';

  // Short directive confirmations
  if (/^(yes|yeah|yep|ok|sure|go|do it|do that|ship it|please do|sounds good|perfect)\b/.test(t)) return 'directive';

  // Action-intent phrases regardless of leading word
  if (/\b(can|could|lets|let's|should|would) (we|you|i) (add|build|create|fix|refactor|change|update|remove|delete|implement|write|make|move|rename|migrate|install|set|configure|deploy|run|test|commit|push|look|plan|extend|wire|swap|append|record|generate|draft|scaffold|split|stack|work on)\b/.test(t))
    return 'directive';
  if (/\b(plan out|make a plan|draft (a )?plan|build (a|the|out)|set up|hook (it |this )?up|wire (it |this )?up|get (this |it )?working)\b/.test(t))
    return 'directive';

  // Imperative verb at start
  if (/^(add|build|create|fix|refactor|change|update|remove|delete|implement|write|make|move|rename|migrate|install|set|configure|deploy|run|test|commit|push|check|verify|scan|audit|extract|extend|wire|scaffold|analyse|analyze|draft|generate|log|append|record)\b/.test(t))
    return 'directive';

  // Pure questions
  if (/\?$/.test(t) || /^(what|how|why|when|where|who|is|are|do|does|did|has|have) /.test(t))
    return 'exploratory';

  // Reflective / open-ended
  if (/\b(i think|i want|i'd like|id like|curious|wondering|thoughts|feedback|opinion)\b/.test(t))
    return 'exploratory';

  return 'descriptive';
}

function countSwitches(entries) {
  // Group by day, count distinct-project transitions
  const byDay = new Map();
  for (const e of entries) {
    const day = new Date(e.timestamp).toISOString().slice(0, 10);
    if (!byDay.has(day)) byDay.set(day, []);
    byDay.get(day).push(e._project ?? inferProject(e.project, e.display));
  }
  const dailySwitches = {};
  const pairs = new Map();
  for (const [day, seq] of byDay) {
    let switches = 0;
    for (let i = 1; i < seq.length; i++) {
      if (seq[i] !== seq[i - 1]) {
        switches++;
        const pair = [seq[i - 1], seq[i]].sort().join(' ↔ ');
        pairs.set(pair, (pairs.get(pair) ?? 0) + 1);
      }
    }
    dailySwitches[day] = { switches, prompts: seq.length, distinctProjects: new Set(seq).size };
  }
  return { dailySwitches, pairs: [...pairs.entries()].sort((a, b) => b[1] - a[1]) };
}

function longestFocusBlock(entries) {
  // Longest run of same-project consecutive prompts; report as prompt-count and minutes span.
  const sorted = [...entries].sort((a, b) => a.timestamp - b.timestamp);
  let best = { project: null, prompts: 0, minutes: 0, start: null, end: null };
  let current = null;
  for (const e of sorted) {
    const proj = e._project ?? inferProject(e.project, e.display);
    if (!current || current.project !== proj) {
      current = { project: proj, prompts: 1, start: e.timestamp, end: e.timestamp };
    } else {
      current.prompts += 1;
      current.end = e.timestamp;
    }
    const minutes = (current.end - current.start) / 60_000;
    if (current.prompts > best.prompts || (current.prompts === best.prompts && minutes > best.minutes)) {
      best = { ...current, minutes: Math.round(minutes) };
    }
  }
  return best;
}

function gitCommits(sinceDays) {
  const byProject = {};
  for (const p of PROJECTS) {
    const dir = path.join(WORKSPACE, p === '.' ? '' : p);
    if (!fs.existsSync(path.join(dir, '.git'))) continue;
    try {
      const out = execSync(
        `git -C "${dir}" log --since="${sinceDays} days ago" --pretty=format:"%h|%ad|%s" --date=short`,
        { encoding: 'utf8' },
      );
      const lines = out.split('\n').filter(Boolean);
      byProject[p === '.' ? 'root' : p] = lines.map(l => {
        const [h, d, ...rest] = l.split('|');
        return { hash: h, date: d, subject: rest.join('|') };
      });
    } catch { /* ignore */ }
  }
  return byProject;
}

function scorePrompts(classes) {
  const total = Object.values(classes).reduce((a, b) => a + b, 0) || 1;
  const directive = (classes.directive ?? 0) / total;
  const exploratory = (classes.exploratory ?? 0) / total;
  // 10 points: 60%+ directive = 10, 40%+ = 7, 20%+ = 5, else 3. Penalty for exploratory>50%.
  let score = directive >= 0.6 ? 10 : directive >= 0.4 ? 7 : directive >= 0.2 ? 5 : 3;
  if (exploratory > 0.5) score = Math.max(1, score - 2);
  return { directive, exploratory, score };
}

function scoreLoopClosure(commits, promptsByProject) {
  const projectsTouched = Object.keys(promptsByProject);
  const projectsCommitted = Object.keys(commits).filter(k => (commits[k] ?? []).length > 0);
  const ratio = projectsTouched.length === 0 ? 0 : projectsCommitted.length / projectsTouched.length;
  const score = ratio >= 0.8 ? 10 : ratio >= 0.6 ? 8 : ratio >= 0.4 ? 6 : ratio >= 0.2 ? 4 : 2;
  return { touched: projectsTouched, committed: projectsCommitted, ratio, score };
}

function scoreFocus(longest) {
  // Focus depth: prompts in block. 30+=10, 15+=8, 8+=6, 4+=4, else 2.
  const p = longest.prompts;
  return p >= 30 ? 10 : p >= 15 ? 8 : p >= 8 ? 6 : p >= 4 ? 4 : 2;
}

function scoreSwitches(dailySwitches) {
  const days = Object.values(dailySwitches);
  if (!days.length) return { avg: 0, score: 10 };
  const avg = days.reduce((a, d) => a + d.switches, 0) / days.length;
  const score = avg <= 2 ? 10 : avg <= 5 ? 8 : avg <= 10 ? 6 : avg <= 20 ? 4 : 2;
  return { avg: Math.round(avg * 10) / 10, score };
}

function render({ entries, byProject, classes, switches, longest, commits, promptsScore, loopScore, focusScore, switchScore }, sinceDays = 7) {
  const days = new Set(entries.map(e => new Date(e.timestamp).toISOString().slice(0, 10)));
  const composite = Math.round(
    (loopScore.score * 0.3 + promptsScore.score * 0.25 + focusScore * 0.2 + switchScore.score * 0.25) * 10,
  ) / 10;

  const topProjects = Object.entries(byProject)
    .sort((a, b) => b[1] - a[1])
    .slice(0, 8);

  const topPairs = switches.pairs.slice(0, 5);

  const lines = [];
  lines.push(`# Operator Behaviour Report — ${new Date().toISOString().slice(0, 10)}`);
  lines.push('');
  lines.push(`**Window:** last ${sinceDays} days (${days.size} active days)`);
  lines.push(`**Total prompts:** ${entries.length}`);
  lines.push(`**Composite score:** ${composite}/10`);
  lines.push('');
  lines.push('## Scores');
  lines.push('');
  lines.push(`| Dimension | Score | Notes |`);
  lines.push(`|-----------|------:|-------|`);
  lines.push(`| Loop closure | ${loopScore.score}/10 | ${loopScore.committed.length}/${loopScore.touched.length} projects touched produced commits |`);
  lines.push(`| Prompt clarity | ${promptsScore.score}/10 | ${(promptsScore.directive * 100).toFixed(0)}% directive, ${(promptsScore.exploratory * 100).toFixed(0)}% exploratory |`);
  lines.push(`| Focus depth | ${focusScore}/10 | longest block = ${longest.prompts} prompts on \`${longest.project}\` (~${longest.minutes} min) |`);
  lines.push(`| Context-switch cost | ${switchScore.score}/10 | avg ${switchScore.avg} switches/day |`);
  lines.push('');
  lines.push('## Attention distribution');
  lines.push('');
  lines.push(`| Project | Prompts |`);
  lines.push(`|---------|--------:|`);
  for (const [p, c] of topProjects) lines.push(`| \`${p}\` | ${c} |`);
  lines.push('');
  if (topPairs.length) {
    lines.push('### Top context-switch pairs');
    for (const [pair, n] of topPairs) lines.push(`- ${pair} — ${n}×`);
    lines.push('');
  }
  lines.push('## Prompt mix');
  lines.push('');
  lines.push('| Class | Count | Share |');
  lines.push('|-------|------:|------:|');
  const total = Object.values(classes).reduce((a, b) => a + b, 0) || 1;
  for (const [k, v] of Object.entries(classes).sort((a, b) => b[1] - a[1])) {
    lines.push(`| ${k} | ${v} | ${(v / total * 100).toFixed(0)}% |`);
  }
  lines.push('');
  lines.push('## Git output');
  lines.push('');
  for (const [proj, list] of Object.entries(commits)) {
    lines.push(`### ${proj} — ${list.length} commits`);
    for (const c of list.slice(0, 10)) lines.push(`- \`${c.hash}\` ${c.date} — ${c.subject}`);
    if (list.length > 10) lines.push(`- … (+${list.length - 10} more)`);
    lines.push('');
  }
  lines.push('## Patterns');
  lines.push('');
  const patterns = [];
  if (loopScore.ratio < 0.5) patterns.push('**Broad surface, thin closure** — touched many projects but few produced commits. Consider narrowing active projects.');
  if (switchScore.avg > 10) patterns.push(`**High context-switch cost** — averaging ${switchScore.avg} project switches/day. Each switch erodes loop closure.`);
  if (promptsScore.exploratory > 0.4) patterns.push(`**Exploratory-heavy prompts** — ${(promptsScore.exploratory * 100).toFixed(0)}% exploratory. Try drafting a one-line goal before every session.`);
  if (focusScore >= 8) patterns.push(`**Strong focus block** — ${longest.prompts} consecutive prompts on \`${longest.project}\` is a good sign. Keep that rhythm.`);
  if (loopScore.ratio >= 0.8) patterns.push('**Closing loops well** — almost every touched project shipped commits.');
  if (!patterns.length) patterns.push('No strong patterns yet — baseline established, re-run next week.');
  for (const p of patterns) lines.push(`- ${p}`);
  lines.push('');
  lines.push('## Experiment for next week');
  lines.push('');
  lines.push(pickExperiment({ loopScore, switchScore, promptsScore, focusScore }));
  lines.push('');
  return lines.join('\n');
}

function pickExperiment({ loopScore, switchScore, promptsScore, focusScore }) {
  if (loopScore.ratio < 0.5)
    return '**Cap active projects at 2 per day.** Pick the two most revenue-adjacent projects each morning; anything else goes to an "inbox" list and gets deferred. Measure: loop-closure ratio next week.';
  if (switchScore.avg > 10)
    return '**Batch context switches.** Allocate 60-min minimum blocks per project. Don\'t switch projects mid-block unless blocked. Measure: avg switches/day and longest focus block.';
  if (promptsScore.exploratory > 0.4)
    return '**Write the one-line goal first.** Before each session, type the goal into the prompt box and delete it — then write the real request. Forces scope. Measure: directive share next week.';
  if (focusScore < 4)
    return '**Set a 45-minute focus timer** at the start of each session. No project switch until timer ends. Measure: longest focus block (prompts) next week.';
  return '**Hold the line.** Current metrics are healthy. Re-run report next week and flag any regression >20%.';
}

function buildNarrative({ loopScore, switchScore, promptsScore, focusScore, switches, longest }) {
  const reasons = [];
  if (loopScore.ratio < 0.5)
    reasons.push(`${loopScore.touched.length - loopScore.committed.length} of ${loopScore.touched.length} touched projects didn't ship commits`);
  if (switchScore.avg > 10)
    reasons.push(`${switchScore.avg} project switches/day`);
  if (promptsScore.exploratory > 0.4)
    reasons.push(`${Math.round(promptsScore.exploratory * 100)}% exploratory prompts`);
  if (focusScore < 4)
    reasons.push(`longest focus block only ${longest.prompts} prompts`);

  if (!reasons.length) {
    const top = switches.pairs[0];
    return top
      ? `Healthy week. Most-switched pair: ${top[0]} (${top[1]}×).`
      : 'Healthy week. Baseline holding.';
  }
  return `Down on: ${reasons.slice(0, 2).join('; ')}.`;
}

function buildNextAction(scores) {
  // Strip markdown bold from pickExperiment so it reads cleanly in a card.
  const raw = pickExperiment(scores);
  return raw.replace(/\*\*/g, '').replace(/^([^.]+\.)\s*/, (m, head) => `${head} `).trim();
}

function buildSparkline(entries, days = 14) {
  const today = new Date();
  const buckets = new Map();
  for (let i = 0; i < days; i++) {
    const d = new Date(today.getTime() - i * 86400_000).toISOString().slice(0, 10);
    buckets.set(d, 0);
  }
  for (const e of entries) {
    const d = new Date(e.timestamp).toISOString().slice(0, 10);
    if (buckets.has(d)) buckets.set(d, buckets.get(d) + 1);
  }
  return [...buckets.entries()].reverse().map(([date, count]) => ({ date, count }));
}

export function computeReadiness({ since = '14d' } = {}) {
  const sinceDays = parseSince(since);
  const entries = loadHistory(sinceDays);
  const byProject = {};
  const classes = {};
  for (const e of entries) {
    const proj = inferProject(e.project, e.display);
    e._project = proj;
    byProject[proj] = (byProject[proj] ?? 0) + 1;
    const cls = classifyPrompt(e.display);
    classes[cls] = (classes[cls] ?? 0) + 1;
  }
  const promptsByProject = { ...byProject };
  delete promptsByProject.unknown;

  const switches = countSwitches(entries);
  const longest = longestFocusBlock(entries);
  const commits = gitCommits(sinceDays);

  const promptsScore = scorePrompts(classes);
  const loopScore = scoreLoopClosure(commits, promptsByProject);
  const focusScore = scoreFocus(longest);
  const switchScore = scoreSwitches(switches.dailySwitches);

  const composite10 =
    loopScore.score * 0.3 + promptsScore.score * 0.25 + focusScore * 0.2 + switchScore.score * 0.25;
  const composite = Math.round(composite10 * 10); // 0-100

  // 7d-window composite for comparison
  const entries7d = entries.filter(e => e.timestamp >= Date.now() - 7 * 86400_000);
  // light approximation: reuse window scoring for delta only
  const prev14Start = Date.now() - 14 * 86400_000;
  const prev14End = Date.now() - 7 * 86400_000;
  const entriesPrev = entries.filter(e => e.timestamp >= prev14Start && e.timestamp < prev14End);

  const narrative = buildNarrative({ loopScore, switchScore, promptsScore, focusScore, switches, longest });
  const nextAction = buildNextAction({ loopScore, switchScore, promptsScore, focusScore });
  const sparkline = buildSparkline(entries, 14);

  const activeDays = new Set(entries.map(e => new Date(e.timestamp).toISOString().slice(0, 10))).size;

  return {
    generatedAt: new Date().toISOString(),
    windowDays: sinceDays,
    composite, // 0-100
    composite10: Math.round(composite10 * 10) / 10,
    band: composite >= 67 ? 'green' : composite >= 34 ? 'amber' : 'red',
    activeDays,
    totalPrompts: entries.length,
    dimensions: {
      loop: { score: loopScore.score, detail: `${loopScore.committed.length}/${loopScore.touched.length} projects shipped commits` },
      prompts: { score: promptsScore.score, detail: `${Math.round(promptsScore.directive * 100)}% directive, ${Math.round(promptsScore.exploratory * 100)}% exploratory` },
      focus: { score: focusScore, detail: `longest block: ${longest.prompts} prompts on ${longest.project} (~${longest.minutes} min)` },
      switches: { score: switchScore.score, detail: `avg ${switchScore.avg} switches/day` },
    },
    sparkline,
    topProjects: Object.entries(byProject).sort((a, b) => b[1] - a[1]).slice(0, 6).map(([name, count]) => ({ name, count })),
    topSwitchPairs: switches.pairs.slice(0, 5).map(([pair, n]) => ({ pair, count: n })),
    narrative,
    nextAction,
    comparisonWindows: { current7d: entries7d.length, previous7d: entriesPrev.length },
  };
}

function main() {
  const args = Object.fromEntries(
    process.argv.slice(2).map(a => {
      const [k, v] = a.replace(/^--/, '').split('=');
      return [k, v ?? true];
    }),
  );
  const since = args.since ?? '7d';
  const sinceDays = parseSince(since);
  const entries = loadHistory(sinceDays);
  const byProject = {};
  const classes = {};
  for (const e of entries) {
    const proj = inferProject(e.project, e.display);
    e._project = proj;
    byProject[proj] = (byProject[proj] ?? 0) + 1;
    const cls = classifyPrompt(e.display);
    classes[cls] = (classes[cls] ?? 0) + 1;
  }
  const promptsByProject = { ...byProject };
  delete promptsByProject.unknown;

  const switches = countSwitches(entries);
  const longest = longestFocusBlock(entries);
  const commits = gitCommits(sinceDays);
  const promptsScore = scorePrompts(classes);
  const loopScore = scoreLoopClosure(commits, promptsByProject);
  const focusScore = scoreFocus(longest);
  const switchScore = scoreSwitches(switches.dailySwitches);

  if (args.json) {
    process.stdout.write(JSON.stringify(computeReadiness({ since }), null, 2));
    return;
  }
  const md = render({ entries, byProject, classes, switches, longest, commits, promptsScore, loopScore, focusScore, switchScore }, sinceDays);
  if (args.out) {
    fs.writeFileSync(args.out, md);
    console.error(`Wrote ${args.out}`);
  } else {
    process.stdout.write(md);
  }
}

// Only run CLI if invoked directly (handles spaces in paths)
if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  main();
}
