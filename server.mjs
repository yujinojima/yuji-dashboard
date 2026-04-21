#!/usr/bin/env node
/**
 * Yuji Dashboard — lightweight status + todo dashboard.
 * Zero dependencies, Node.js built-in http only.
 */

import { createServer } from 'node:http';
import { readFileSync, writeFileSync, existsSync, statSync, readdirSync } from 'node:fs';
import { join, dirname, extname, basename } from 'node:path';
import { fileURLToPath } from 'node:url';
import { exec } from 'node:child_process';
import { promisify } from 'node:util';

const execAsync = promisify(exec);
const __dirname = dirname(fileURLToPath(import.meta.url));

// ── Load .env file if present ──
try {
  const envPath = join(__dirname, '.env');
  if (existsSync(envPath)) {
    for (const line of readFileSync(envPath, 'utf8').split('\n')) {
      const trimmed = line.trim();
      if (!trimmed || trimmed.startsWith('#')) continue;
      const eq = trimmed.indexOf('=');
      if (eq === -1) continue;
      const key = trimmed.slice(0, eq).trim();
      const val = trimmed.slice(eq + 1).trim();
      if (!process.env[key]) process.env[key] = val;
    }
  }
} catch {}

const PORT = process.env.DASHBOARD_PORT || 3777;
const WORKSPACE = process.env.HOME + '/Desktop/Yuji Project';
const TODOS_FILE = join(__dirname, 'todos.json');
const PROJECT_GOALS_FILE = join(__dirname, 'project-goals.json');
const TELEGRAM_DIR = join(WORKSPACE, 'ai-core/services/telegram');
const ASSETS_DIR = join(WORKSPACE, 'yuji-assets');
const PROJECTS_JSON = join(WORKSPACE, 'ai-core/configs/projects.json');
const NOTES_LOG = join(WORKSPACE, 'ai-core/logs/telegram-notes.log');
const AGENTS_DIR = join(WORKSPACE, 'ai-core/agents');
const SPOTIFY_FILE = join(__dirname, 'spotify-token.json');

// ── Spotify config ──
const SPOTIFY_CLIENT_ID = process.env.SPOTIFY_CLIENT_ID || '';
const SPOTIFY_CLIENT_SECRET = process.env.SPOTIFY_CLIENT_SECRET || '';
const SPOTIFY_REDIRECT_URI = `http://127.0.0.1:${PORT}/api/spotify/callback`;
const HABITS_FILE = join(__dirname, 'habits.json');
const STATE_FILE = join(__dirname, 'state.json');
const DAY_PLANNER_FILE = join(__dirname, 'day-planner.json');
const GCAL_TOKEN_FILE = join(__dirname, 'gcal-token.json');

// ── Google Calendar config ──
const GCAL_CLIENT_ID = process.env.GOOGLE_CLIENT_ID || '';
const GCAL_CLIENT_SECRET = process.env.GOOGLE_CLIENT_SECRET || '';
const GCAL_REDIRECT_URI = `http://127.0.0.1:${PORT}/api/gcal/callback`;

// ── MIME types for static assets ────────────────────────
const MIME_TYPES = {
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.gif': 'image/gif',
  '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.css': 'text/css',
  '.js': 'application/javascript',
  '.json': 'application/json',
  '.ico': 'image/x-icon',
  '.webp': 'image/webp',
};

// ── Todo persistence ────────────────────────────────────

function loadTodos() {
  try {
    if (existsSync(TODOS_FILE)) {
      return JSON.parse(readFileSync(TODOS_FILE, 'utf8'));
    }
  } catch {}
  return [];
}

function saveTodos(todos) {
  writeFileSync(TODOS_FILE, JSON.stringify(todos, null, 2), 'utf8');
}

// ── Project goals persistence ──────────────────────────

function loadProjectGoals() {
  try {
    if (existsSync(PROJECT_GOALS_FILE)) {
      return JSON.parse(readFileSync(PROJECT_GOALS_FILE, 'utf8'));
    }
  } catch {}
  return [];
}

function saveProjectGoals(goals) {
  writeFileSync(PROJECT_GOALS_FILE, JSON.stringify(goals, null, 2), 'utf8');
}

// ── Priority persistence ────────────────────────────────

const PRIORITIES_FILE = join(__dirname, 'priorities.json');

const DEFAULT_GROUPS = ['Executives', 'Research', 'Fitness & Coaching', 'Tech Team', 'Content Team'];

function emptyGroupsCurrent() {
  return Object.fromEntries(DEFAULT_GROUPS.map((g) => [g, []]));
}

function loadPriorities() {
  try {
    if (existsSync(PRIORITIES_FILE)) {
      return JSON.parse(readFileSync(PRIORITIES_FILE, 'utf8'));
    }
  } catch {}
  return { current: emptyGroupsCurrent(), history: [] };
}

function savePriorities(data) {
  writeFileSync(PRIORITIES_FILE, JSON.stringify(data, null, 2), 'utf8');
}

function getMelbourneDate() {
  return new Date().toLocaleDateString('en-CA', { timeZone: 'Australia/Melbourne' });
}

function rolloverPriorities(data) {
  const today = getMelbourneDate();
  const groups = data.current || emptyGroupsCurrent();

  // Collect all items across all groups
  const allItems = Object.values(groups).flat();
  if (allItems.length === 0) return data;

  // Check if any current item was created on a different day (Melbourne time)
  const hasOld = allItems.some((item) => {
    const itemDate = new Date(item.created).toLocaleDateString('en-CA', { timeZone: 'Australia/Melbourne' });
    return itemDate !== today;
  });

  if (!hasOld) return data;

  // Determine the date of the old items for archiving
  const oldDate = new Date(allItems[0].created).toLocaleDateString('en-CA', { timeZone: 'Australia/Melbourne' });

  // Archive all groups' current items together as one history entry
  const newHistory = [
    { date: oldDate, groups: { ...groups } },
    ...(data.history || []),
  ];

  // Keep only last 30 days
  const cutoff = new Date();
  cutoff.setDate(cutoff.getDate() - 30);
  const cutoffDate = cutoff.toLocaleDateString('en-CA', { timeZone: 'Australia/Melbourne' });

  const trimmedHistory = newHistory.filter((entry) => entry.date >= cutoffDate);

  const updated = { current: emptyGroupsCurrent(), history: trimmedHistory };
  savePriorities(updated);
  return updated;
}

// ── Habits persistence ─────────────────────────────────

const DEFAULT_HABIT_DEFINITIONS = [
  { id: 'meditation', label: 'Meditation', icon: '🧘' },
  { id: 'stretch', label: 'Stretch', icon: '🤸' },
  { id: 'run', label: 'Run', icon: '🏃' },
  { id: 'washup', label: 'Wash Up', icon: '🚿' },
  { id: 'deep_work', label: 'Deep Work', icon: '🎯' },
  { id: 'workout', label: 'Workout', icon: '💪' },
];

function loadHabits() {
  try {
    if (existsSync(HABITS_FILE)) {
      return JSON.parse(readFileSync(HABITS_FILE, 'utf8'));
    }
  } catch {}
  return { definitions: DEFAULT_HABIT_DEFINITIONS, log: {} };
}

function saveHabits(data) {
  writeFileSync(HABITS_FILE, JSON.stringify(data, null, 2), 'utf8');
}

// ── State persistence ──────────────────────────────────

function loadState() {
  try {
    if (existsSync(STATE_FILE)) {
      return JSON.parse(readFileSync(STATE_FILE, 'utf8'));
    }
  } catch {}
  return {
    current: { energy: 5, mood: 5, sleep: 5, recovery: 5, sleepStart: null, sleepEnd: null, sleepHours: null, updated: new Date().toISOString() },
    history: [],
  };
}

function saveState(data) {
  writeFileSync(STATE_FILE, JSON.stringify(data, null, 2), 'utf8');
}

// ── Overview helpers ───────────────────────────────────

function ensureTodayHabits(habits) {
  const today = getMelbourneDate();
  if (!habits.log[today]) {
    const defaultEntry = {};
    for (const def of habits.definitions) {
      defaultEntry[def.id] = false;
    }
    habits.log[today] = defaultEntry;
    saveHabits(habits);
  }
  return habits;
}

function archiveStateIfNeeded(state) {
  const today = getMelbourneDate();
  const currentDate = state.current.updated
    ? new Date(state.current.updated).toLocaleDateString('en-CA', { timeZone: 'Australia/Melbourne' })
    : today;

  if (currentDate !== today) {
    const { updated, ...values } = state.current;
    state.history.unshift({ date: currentDate, ...values });
    // Keep last 30 days
    state.history = state.history.slice(0, 30);
    state.current.updated = new Date().toISOString();
    saveState(state);
  }
  return state;
}

function getLast7Days() {
  const days = [];
  for (let i = 0; i < 7; i++) {
    const d = new Date();
    d.setDate(d.getDate() - i);
    days.push(d.toLocaleDateString('en-CA', { timeZone: 'Australia/Melbourne' }));
  }
  return days;
}

function computeTrends(habits, state) {
  const days = getLast7Days();
  const totalHabits = habits.definitions.length;

  // Habit consistency per day
  const habitConsistency = days.map((date) => {
    const dayLog = habits.log[date];
    if (!dayLog) return { date, completed: 0, total: totalHabits, pct: 0 };
    const completed = Object.values(dayLog).filter(Boolean).length;
    return { date, completed, total: totalHabits, pct: Math.round((completed / totalHabits) * 100) };
  });

  // State averages from history (last 7 days)
  const stateEntries = state.history.filter((h) => days.includes(h.date));
  const stateAvg = { energy: 0, mood: 0, sleep: 0, recovery: 0 };
  if (stateEntries.length > 0) {
    for (const entry of stateEntries) {
      stateAvg.energy += entry.energy || 0;
      stateAvg.mood += entry.mood || 0;
      stateAvg.sleep += entry.sleep || 0;
      stateAvg.recovery += entry.recovery || 0;
    }
    const n = stateEntries.length;
    stateAvg.energy = Math.round((stateAvg.energy / n) * 10) / 10;
    stateAvg.mood = Math.round((stateAvg.mood / n) * 10) / 10;
    stateAvg.sleep = Math.round((stateAvg.sleep / n) * 10) / 10;
    stateAvg.recovery = Math.round((stateAvg.recovery / n) * 10) / 10;
  }

  // Weekly habit rate
  let totalCompleted = 0;
  let totalPossible = 0;
  for (const day of habitConsistency) {
    totalCompleted += day.completed;
    totalPossible += day.total;
  }
  const weeklyHabitRate = totalPossible > 0 ? Math.round((totalCompleted / totalPossible) * 100) : 0;

  return { habitConsistency, stateAvg, weeklyHabitRate };
}

function getTodaysFocus() {
  const data = rolloverPriorities(loadPriorities());
  const groupOrder = ['Executives', 'Research', 'Fitness & Coaching', 'Tech Team', 'Content Team'];
  const focus = [];

  // First pass: collect starred items across all groups
  for (const group of groupOrder) {
    const items = data.current[group] || [];
    for (const item of items) {
      if (item.starred && !item.done && focus.length < 5) {
        focus.push({ text: item.text, group, done: false, starred: true });
      }
    }
  }

  // If no starred items, fall back to first non-done per group (max 3)
  if (focus.length === 0) {
    for (const group of groupOrder) {
      if (focus.length >= 3) break;
      const items = data.current[group] || [];
      const firstNonDone = items.find((item) => !item.done);
      if (firstNonDone) {
        focus.push({ text: firstNonDone.text, group, done: false });
      }
    }
  }

  return focus;
}

// ── Status checks ───────────────────────────────────────

async function checkProcess(pidFile) {
  try {
    if (!existsSync(pidFile)) return { running: false, pid: null };
    const pid = readFileSync(pidFile, 'utf8').trim();
    if (!pid) return { running: false, pid: null };
    const { stdout } = await execAsync(`ps -p ${pid} -o pid= 2>/dev/null`);
    return { running: stdout.trim().length > 0, pid: Number(pid) };
  } catch {
    return { running: false, pid: null };
  }
}

async function checkTelegramApi() {
  try {
    const envFile = join(TELEGRAM_DIR, '.env');
    if (!existsSync(envFile)) return { connected: false, error: 'No .env' };
    const env = readFileSync(envFile, 'utf8');
    const match = env.match(/TELEGRAM_BOT_TOKEN=(.+)/);
    if (!match) return { connected: false, error: 'No token' };
    const token = match[1].trim();
    const res = await fetch(`https://api.telegram.org/bot${token}/getMe`);
    const data = await res.json();
    if (data.ok) {
      return { connected: true, username: data.result.username };
    }
    return { connected: false, error: data.description };
  } catch (err) {
    return { connected: false, error: err.message };
  }
}

async function checkPort(port) {
  try {
    const { stdout } = await execAsync(
      `ss -tlnp 2>/dev/null | grep ':${port} ' || true`
    );
    return stdout.trim().length > 0;
  } catch {
    return false;
  }
}

// ── Port inventory ──────────────────────────────────────

// Only workspace services that matter for Yuji Project work.
// To start tracking a new service, add a line here.
const KNOWN_PORTS = {
  3000: { name: 'ALLOK8R Frontend',    short: 'ALLOK8R',   description: 'Next.js dev server' },
  3001: { name: 'The Life Experiment', short: 'Life Exp',  description: 'Nuxt dev server' },
  3777: { name: 'Yuji Dashboard',      short: 'Dashboard', description: 'This dashboard (Node)' },
  5432: { name: 'Supabase / Postgres', short: 'Postgres',  description: 'PostgreSQL database' },
  8080: { name: 'Freqtrade API',       short: 'Freqtrade', description: 'Trading bot HTTP API' },
};

// "Other listeners" noise filter — OS / IDE / desktop-app ports you don't care about.
// Any listener matching a port number OR a process name here is hidden.
const HIDDEN_OTHER_PORTS = new Set([
  22,     // SSH
  53,     // systemd-resolved (DNS)
  80,     // generic HTTP
  443,    // generic HTTPS
  631,    // CUPS printing
  1716,   // KDE Connect
  27003,  // unowned system service
  44151,  // unowned system service
]);
const HIDDEN_OTHER_PROCESSES = new Set([
  'systemd-resolve',
  'systemd-resolved',
  'cupsd',
  'kdeconnectd',
  'code',            // VS Code language servers on ephemeral ports
  'chrome',
  'firefox',
]);

function describeScope(addr) {
  if (!addr) return 'unknown';
  if (addr === '*' || addr.startsWith('0.0.0.0') || addr.startsWith('[::]') || addr === '::') return 'public';
  if (addr.startsWith('127.') || addr.startsWith('[::1]')) return 'localhost';
  return 'network';
}

async function listListeningPorts() {
  try {
    const { stdout } = await execAsync('ss -tlnp 2>/dev/null', { timeout: 5000 });
    const byPort = new Map();
    for (const line of stdout.split('\n')) {
      const trimmed = line.trim();
      if (!trimmed || trimmed.startsWith('State')) continue;
      const parts = trimmed.split(/\s+/);
      if (parts.length < 5) continue;
      const local = parts[3];
      const procRaw = parts.slice(5).join(' ');
      const colonIdx = local.lastIndexOf(':');
      if (colonIdx === -1) continue;
      const address = local.slice(0, colonIdx);
      const port = Number(local.slice(colonIdx + 1));
      if (!Number.isFinite(port)) continue;

      let process = null, pid = null;
      const m = procRaw.match(/\(\("([^"]+)",pid=(\d+)/);
      if (m) { process = m[1]; pid = Number(m[2]); }

      const row = { port, address, process, pid, scope: describeScope(address) };
      const existing = byPort.get(port);
      // Prefer the row with process info; otherwise keep first seen
      if (!existing || (!existing.process && row.process)) {
        byPort.set(port, row);
      }
    }
    return Array.from(byPort.values()).sort((a, b) => a.port - b.port);
  } catch {
    return [];
  }
}

async function getPortsStatus() {
  const listening = await listListeningPorts();
  const activeByPort = new Map(listening.map((p) => [p.port, p]));

  // Known services: always show, whether up or down
  const known = Object.entries(KNOWN_PORTS).map(([portStr, meta]) => {
    const port = Number(portStr);
    const live = activeByPort.get(port);
    return {
      port,
      name: meta.name,
      short: meta.short || meta.name,
      description: meta.description,
      active: !!live,
      process: live?.process || null,
      pid: live?.pid || null,
      address: live?.address || null,
      scope: live?.scope || null,
    };
  }).sort((a, b) => a.port - b.port);

  // Other listeners: everything live that isn't a known service and isn't
  // explicitly hidden as OS/IDE noise.
  const other = listening
    .filter((p) => !KNOWN_PORTS[p.port])
    .filter((p) => !HIDDEN_OTHER_PORTS.has(p.port))
    .filter((p) => !(p.process && HIDDEN_OTHER_PROCESSES.has(p.process)))
    .map((p) => ({ ...p, active: true }));

  return {
    timestamp: new Date().toISOString(),
    totalListening: listening.length, // raw count incl. hidden system ports
    total: known.length + other.length, // visible rows in the card
    activeKnown: known.filter((k) => k.active).length,
    knownTotal: known.length,
    known,
    other,
  };
}

async function checkClaudeCli() {
  try {
    const { stdout } = await execAsync(
      'pgrep -f "claude" | head -1',
      { timeout: 3000 }
    );
    const pid = stdout.trim();
    return { running: pid.length > 0, pid: pid ? Number(pid) : null };
  } catch {
    return { running: false, pid: null };
  }
}

async function getActiveAgentsForProject(projectPath) {
  try {
    const { stdout } = await execAsync(
      `ps aux 2>/dev/null | grep -v grep | grep "claude" | grep "${projectPath}" | wc -l`,
      { timeout: 3000 }
    );
    return parseInt(stdout.trim(), 10) || 0;
  } catch {
    return 0;
  }
}

async function getFullStatus() {
  const [telegramBot, telegramApi, nextjsUp, nuxtUp, postgresUp, claudeCli,
         allok8rAgents, lifeExpAgents] =
    await Promise.all([
      checkProcess(join(TELEGRAM_DIR, '.bot.pid')),
      checkTelegramApi(),
      checkPort(3000),
      checkPort(3001),
      checkPort(5432),
      checkClaudeCli(),
      getActiveAgentsForProject('ALLOK8R'),
      getActiveAgentsForProject('The-Life-Experiment'),
    ]);

  return {
    timestamp: new Date().toISOString(),
    bots: [
      {
        name: 'Tron Telegram Bot',
        id: 'telegram-bot',
        status: telegramBot.running ? 'active' : 'inactive',
        pid: telegramBot.pid,
        description: 'Telegram ↔ Claude bridge',
      },
      {
        name: 'ALLOK8R Frontend',
        id: 'allok8r-fe',
        status: nextjsUp ? 'active' : 'inactive',
        pid: null,
        description: 'Next.js dev server (:3000)',
        activeAgents: allok8rAgents,
      },
      {
        name: 'The Life Experiment',
        id: 'life-exp',
        status: nuxtUp ? 'active' : 'inactive',
        pid: null,
        description: 'Nuxt dev server (:3001)',
        activeAgents: lifeExpAgents,
      },
      {
        name: 'Supabase / Postgres',
        id: 'postgres',
        status: postgresUp ? 'active' : 'inactive',
        pid: null,
        description: 'PostgreSQL (:5432)',
      },
      {
        name: 'Claude CLI',
        id: 'claude-cli',
        status: claudeCli.running ? 'active' : 'inactive',
        pid: claudeCli.pid,
        description: 'Claude Code agent',
      },
    ],
    telegram: {
      socket: telegramBot.running,
      api: telegramApi,
    },
  };
}

// ── Static asset serving ────────────────────────────────

function serveAsset(res, assetPath) {
  // Prevent directory traversal
  const resolved = join(ASSETS_DIR, assetPath);
  if (!resolved.startsWith(ASSETS_DIR)) {
    res.writeHead(403);
    return res.end('Forbidden');
  }
  try {
    if (!existsSync(resolved) || statSync(resolved).isDirectory()) {
      res.writeHead(404);
      return res.end('Not found');
    }
    const ext = extname(resolved).toLowerCase();
    const contentType = MIME_TYPES[ext] || 'application/octet-stream';
    const data = readFileSync(resolved);
    res.writeHead(200, { 'Content-Type': contentType });
    return res.end(data);
  } catch {
    res.writeHead(500);
    return res.end('Internal error');
  }
}

// ── Projects endpoint ───────────────────────────────────

function countStories(prdPath) {
  try {
    if (!existsSync(prdPath)) return null;
    const prd = JSON.parse(readFileSync(prdPath, 'utf8'));
    const stories = prd.stories || prd.user_stories || [];
    if (!Array.isArray(stories)) return null;
    const total = stories.length;
    const completed = stories.filter(
      (s) => s.status === 'done' || s.status === 'completed' || s.completed === true
    ).length;
    return `${completed}/${total}`;
  } catch {
    return null;
  }
}

function readLastLines(filePath, n) {
  try {
    if (!existsSync(filePath)) return [];
    const content = readFileSync(filePath, 'utf8').trim();
    if (!content) return [];
    const lines = content.split('\n');
    return lines.slice(-n);
  } catch {
    return [];
  }
}

function getProjects() {
  try {
    if (!existsSync(PROJECTS_JSON)) return [];
    const data = JSON.parse(readFileSync(PROJECTS_JSON, 'utf8'));
    const projects = data.projects || {};
    const HIDDEN_PROJECTS = ['ralph', 'everything_claude_code', 'yujielectron'];
    return Object.entries(projects).filter(([key]) => !HIDDEN_PROJECTS.includes(key)).map(([key, proj]) => {
      const dirExists = existsSync(proj.path);
      const prdPath = join(proj.path, 'prd.json');
      const progressPath = join(proj.path, 'progress.txt');
      return {
        id: key,
        name: key.replace(/_/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase()),
        type: proj.type || 'unknown',
        framework: proj.stack || null,
        path: proj.path,
        ralph_enabled: proj.ralph_enabled || false,
        exists: dirExists,
        storyProgress: dirExists ? countStories(prdPath) : null,
        lastProgress: dirExists ? readLastLines(progressPath, 5) : [],
        notes: proj.notes || null,
      };
    });
  } catch {
    return [];
  }
}

// ── Activity endpoint ───────────────────────────────────

async function getActivity() {
  try {
    if (!existsSync(PROJECTS_JSON)) return [];
    const data = JSON.parse(readFileSync(PROJECTS_JSON, 'utf8'));
    const projects = data.projects || {};
    const results = await Promise.all(
      Object.entries(projects).map(async ([key, proj]) => {
        if (!existsSync(proj.path)) return null;
        const gitDir = join(proj.path, '.git');
        if (!existsSync(gitDir)) return null;
        try {
          const { stdout } = await execAsync(
            `git -C "${proj.path}" log --oneline -5 --format="%h|%s|%ar"`,
            { timeout: 5000 }
          );
          const lines = stdout.trim().split('\n').filter(Boolean);
          const commits = lines.map((line) => {
            const [hash, message, timeAgo] = line.split('|');
            return { hash, message, timeAgo };
          });
          return {
            project: key,
            name: key.replace(/_/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase()),
            framework: proj.stack || null,
            commits,
          };
        } catch {
          return null;
        }
      })
    );
    return results.filter(Boolean);
  } catch {
    return [];
  }
}

// ── Notes endpoint ──────────────────────────────────────

function getNotes() {
  return readLastLines(NOTES_LOG, 20);
}

// ── Weather endpoint ────────────────────────────────────

const WEATHER_CACHE = { data: null, expiry: 0 };
const WEATHER_CACHE_MS = 10 * 60 * 1000; // 10 minutes

function weatherCodeToDescription(code) {
  if (code === 0) return 'Clear sky';
  if (code >= 1 && code <= 3) return 'Partly cloudy';
  if (code >= 45 && code <= 48) return 'Foggy';
  if (code >= 51 && code <= 55) return 'Drizzle';
  if (code >= 61 && code <= 65) return 'Rainy';
  if (code >= 71 && code <= 77) return 'Snowy';
  if (code >= 80 && code <= 82) return 'Rain showers';
  if (code >= 95 && code <= 99) return 'Thunderstorm';
  return 'Unknown';
}

async function getWeather() {
  const now = Date.now();
  if (WEATHER_CACHE.data && now < WEATHER_CACHE.expiry) {
    return WEATHER_CACHE.data;
  }
  try {
    const url = 'https://api.open-meteo.com/v1/forecast?latitude=-37.8136&longitude=144.9631&current=temperature_2m,weather_code,wind_speed_10m,relative_humidity_2m&timezone=Australia/Melbourne';
    const res = await fetch(url, { signal: AbortSignal.timeout(10000) });
    if (!res.ok) throw new Error('Weather API returned ' + res.status);
    const json = await res.json();
    const c = json.current;
    const result = {
      temp: c.temperature_2m,
      weatherCode: c.weather_code,
      windSpeed: c.wind_speed_10m,
      humidity: c.relative_humidity_2m,
      description: weatherCodeToDescription(c.weather_code),
    };
    WEATHER_CACHE.data = result;
    WEATHER_CACHE.expiry = now + WEATHER_CACHE_MS;
    return result;
  } catch (err) {
    if (WEATHER_CACHE.data) return WEATHER_CACHE.data; // stale is better than nothing
    throw err;
  }
}

// ── Team endpoint ───────────────────────────────────────

const AGENT_GROUPS = {
  // Executives
  director: 'Executives',
  tron: 'Executives',
  ideator: 'Executives',
  planner: 'Executives',
  // Research
  epistem: 'Research',
  researcher: 'Research',
  architect: 'Tech Team',
  // Fitness & Coaching
  'behaviour-analyst': 'Fitness & Coaching',
  'behaviour-manager': 'Fitness & Coaching',
  'fitness-coach': 'Fitness & Coaching',
  // Tech Team
  'frontend-builder': 'Tech Team',
  'backend-builder': 'Tech Team',
  'code-reviewer': 'Tech Team',
  'typescript-reviewer': 'Tech Team',
  'build-error-resolver': 'Tech Team',
  'tdd-guide': 'Tech Team',
  'e2e-runner': 'Tech Team',
  'security-reviewer': 'Tech Team',
  'performance-optimizer': 'Tech Team',
  'refactor-cleaner': 'Tech Team',
  'database-reviewer': 'Tech Team',
  'doc-updater': 'Tech Team',
  // Content Team
  'content-strategist': 'Content Team',
  'ux-researcher': 'Content Team',
  copywriter: 'Content Team',
  'social-media-manager': 'Content Team',
  'video-producer': 'Content Team',
};

function parseYamlFrontmatter(content) {
  const match = content.match(/^---\n([\s\S]*?)\n---/);
  if (!match) return {};
  const yaml = match[1];
  const result = {};
  for (const line of yaml.split('\n')) {
    const m = line.match(/^(\w[\w-]*):\s*(.+)/);
    if (m) {
      let val = m[2].trim();
      // Strip surrounding quotes
      if ((val.startsWith('"') && val.endsWith('"')) || (val.startsWith("'") && val.endsWith("'"))) {
        val = val.slice(1, -1);
      }
      result[m[1]] = val;
    }
  }
  return result;
}

async function getTeam() {
  try {
    if (!existsSync(AGENTS_DIR)) return [];
    const files = readdirSync(AGENTS_DIR).filter((f) => f.endsWith('.md'));
    const agents = await Promise.all(
      files.map(async (file) => {
        try {
          const content = readFileSync(join(AGENTS_DIR, file), 'utf8');
          const fm = parseYamlFrontmatter(content);
          const slug = basename(file, '.md');
          const name = fm.name || slug;
          const description = fm.description || '';
          const model = fm.model || 'unknown';
          const group = AGENT_GROUPS[slug] || 'Other';

          // Agents are active when spawned as Claude subagents — check for running claude processes with agent name
          let active = false;
          try {
            const { stdout } = await execAsync(
              `ps aux 2>/dev/null | grep -v grep | grep -q "subagent.*${slug}" && echo 1 || echo 0`,
              { timeout: 2000 }
            );
            active = stdout.trim() === '1';
          } catch {
            active = false;
          }

          return { name, description, model, group, active };
        } catch {
          return null;
        }
      })
    );
    return agents.filter(Boolean);
  } catch {
    return [];
  }
}

// ── Commentary endpoint ─────────────────────────────────

const COMMENTARY_AGENTS = [
  { key: 'ideator', name: 'Ideator', description: 'Idea generation agent — turns raw inputs into actionable possibilities for Director to prioritize' },
  { key: 'tron', name: 'Tron', description: 'Personal assistant, chief of staff, and orchestrator for the Yuji workspace' },
  { key: 'director', name: 'Director', description: 'Strategic director — sets priorities, makes cross-project trade-offs, defines what "done" looks like' },
];

async function generateCommentary(todoText) {
  const results = await Promise.all(
    COMMENTARY_AGENTS.map(async (agent) => {
      try {
        const prompt = `You are ${agent.name}, ${agent.description}. Give a brief 1-2 sentence reaction to this task idea: '${todoText.replace(/'/g, "\\'")}'. Be concise and in-character. Reply with just your reaction, nothing else.`;
        const { stdout } = await execAsync(
          `claude -p --output-format text "${prompt.replace(/"/g, '\\"')}"`,
          { timeout: 30000 }
        );
        return [agent.key, stdout.trim()];
      } catch (err) {
        return [agent.key, `(${agent.name} unavailable)`];
      }
    })
  );
  return Object.fromEntries(results);
}

// ── Time endpoint ───────────────────────────────────────

// ── Day planner persistence ──

function loadDayPlanner() {
  try {
    if (existsSync(DAY_PLANNER_FILE)) return JSON.parse(readFileSync(DAY_PLANNER_FILE, 'utf8'));
  } catch {}
  return {};
}

function saveDayPlanner(data) {
  writeFileSync(DAY_PLANNER_FILE, JSON.stringify(data, null, 2), 'utf8');
}

function getDayData(date) {
  const data = loadDayPlanner();
  const day = data[date] || {};
  return {
    blocks: Array.isArray(day) ? day : (day.blocks || []),
    notes: typeof day === 'object' && !Array.isArray(day) ? (day.notes || '') : '',
  };
}

function getDayBlocks(date) {
  return getDayData(date).blocks;
}

function saveDayBlocks(date, blocks) {
  const data = loadDayPlanner();
  const existing = data[date] || {};
  if (Array.isArray(existing)) {
    data[date] = { blocks, notes: '' };
  } else {
    data[date] = { ...existing, blocks };
  }
  // Keep only last 60 days
  const dates = Object.keys(data).sort().reverse();
  if (dates.length > 60) {
    for (const d of dates.slice(60)) delete data[d];
  }
  saveDayPlanner(data);
}

function getDayNotes(date) {
  return getDayData(date).notes;
}

function saveDayNotes(date, notes) {
  const data = loadDayPlanner();
  const existing = data[date] || {};
  if (Array.isArray(existing)) {
    data[date] = { blocks: existing, notes };
  } else {
    data[date] = { ...existing, notes };
  }
  saveDayPlanner(data);
}

// ── Google Calendar token management ──

async function getGCalToken() {
  try {
    if (!existsSync(GCAL_TOKEN_FILE)) return null;
    const data = JSON.parse(readFileSync(GCAL_TOKEN_FILE, 'utf8'));
    if (!data.access_token) return null;
    if (data.expires_at && Date.now() > data.expires_at - 60000) {
      if (!data.refresh_token) return null;
      const res = await fetch('https://oauth2.googleapis.com/token', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: `grant_type=refresh_token&refresh_token=${data.refresh_token}&client_id=${GCAL_CLIENT_ID}&client_secret=${GCAL_CLIENT_SECRET}`,
      });
      const newTokens = await res.json();
      if (newTokens.error) return null;
      data.access_token = newTokens.access_token;
      data.expires_at = Date.now() + newTokens.expires_in * 1000;
      if (newTokens.refresh_token) data.refresh_token = newTokens.refresh_token;
      writeFileSync(GCAL_TOKEN_FILE, JSON.stringify(data, null, 2), 'utf8');
    }
    return data.access_token;
  } catch { return null; }
}

// ── Spotify token management ──

async function getSpotifyToken() {
  try {
    if (!existsSync(SPOTIFY_FILE)) return null;
    const data = JSON.parse(readFileSync(SPOTIFY_FILE, 'utf8'));
    if (!data.access_token) return null;
    // Refresh if expired or within 60s of expiry
    if (data.expires_at && Date.now() > data.expires_at - 60000) {
      if (!data.refresh_token) return null;
      const res = await fetch('https://accounts.spotify.com/api/token', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          Authorization: 'Basic ' + Buffer.from(SPOTIFY_CLIENT_ID + ':' + SPOTIFY_CLIENT_SECRET).toString('base64'),
        },
        body: `grant_type=refresh_token&refresh_token=${data.refresh_token}`,
      });
      const newTokens = await res.json();
      if (newTokens.error) return null;
      data.access_token = newTokens.access_token;
      data.expires_at = Date.now() + newTokens.expires_in * 1000;
      if (newTokens.refresh_token) data.refresh_token = newTokens.refresh_token;
      writeFileSync(SPOTIFY_FILE, JSON.stringify(data, null, 2), 'utf8');
    }
    return data.access_token;
  } catch {
    return null;
  }
}

// ── Claude usage tracking ──

async function getClaudeUsage() {
  const claudeDir = join(process.env.HOME, '.claude');
  const projectsDir = join(claudeDir, 'projects');
  const results = { today: { requests: 0, inputTokens: 0, outputTokens: 0 }, sessions: [] };

  try {
    if (!existsSync(projectsDir)) return results;
    const todayStr = getMelbourneDate();

    // Scan all project dirs for session files
    const projectDirs = readdirSync(projectsDir).filter(d => {
      const p = join(projectsDir, d);
      try { return statSync(p).isDirectory(); } catch { return false; }
    });

    for (const pd of projectDirs) {
      const pdPath = join(projectsDir, pd);
      const files = readdirSync(pdPath).filter(f => f.endsWith('.jsonl'));
      for (const file of files) {
        try {
          const content = readFileSync(join(pdPath, file), 'utf8');
          const lines = content.split('\n').filter(Boolean);
          let sessionRequests = 0;
          let sessionInput = 0;
          let sessionOutput = 0;
          let sessionDate = null;

          for (const line of lines) {
            try {
              const entry = JSON.parse(line);
              const msg = entry.message || entry;
              const usage = msg.usage;
              if (!usage) continue;
              const input = (usage.input_tokens || 0) + (usage.cache_read_input_tokens || 0) + (usage.cache_creation_input_tokens || 0);
              const output = usage.output_tokens || 0;
              if (input === 0 && output === 0) continue;

              if (!sessionDate && entry.timestamp) {
                sessionDate = entry.timestamp.slice(0, 10);
              }

              sessionRequests++;
              sessionInput += input;
              sessionOutput += output;
            } catch {}
          }

          if (sessionRequests > 0) {
            if (sessionDate === todayStr) {
              results.today.requests += sessionRequests;
              results.today.inputTokens += sessionInput;
              results.today.outputTokens += sessionOutput;
            }
            results.sessions.push({
              date: sessionDate,
              requests: sessionRequests,
              inputTokens: sessionInput,
              outputTokens: sessionOutput,
            });
          }
        } catch {}
      }
    }

    // Aggregate by date (last 7 days)
    const byDate = {};
    for (const s of results.sessions) {
      if (!s.date) continue;
      if (!byDate[s.date]) byDate[s.date] = { requests: 0, inputTokens: 0, outputTokens: 0 };
      byDate[s.date].requests += s.requests;
      byDate[s.date].inputTokens += s.inputTokens;
      byDate[s.date].outputTokens += s.outputTokens;
    }
    results.daily = Object.entries(byDate)
      .sort(([a], [b]) => b.localeCompare(a))
      .slice(0, 7)
      .map(([date, data]) => ({ date, ...data }));

  } catch {}
  return results;
}

function getMelbourneTime() {
  return {
    time: new Date().toLocaleTimeString('en-AU', {
      timeZone: 'Australia/Melbourne',
      hour: '2-digit',
      minute: '2-digit',
    }),
    date: new Date().toLocaleDateString('en-AU', {
      timeZone: 'Australia/Melbourne',
      weekday: 'long',
      day: 'numeric',
      month: 'long',
      year: 'numeric',
    }),
    timezone: 'AEST/AEDT',
  };
}

// ── HTTP server ─────────────────────────────────────────

function sendJson(res, data, status = 200) {
  res.writeHead(status, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify(data));
}

function readBody(req) {
  return new Promise((resolve) => {
    let body = '';
    req.on('data', (chunk) => (body += chunk));
    req.on('end', () => {
      try {
        resolve(JSON.parse(body));
      } catch {
        resolve(null);
      }
    });
  });
}

const server = createServer(async (req, res) => {
  // CORS
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET,POST,PUT,DELETE,OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    return res.end();
  }

  const url = new URL(req.url, `http://localhost:${PORT}`);
  const path = url.pathname;

  // ── API routes ──
  if (path === '/api/status' && req.method === 'GET') {
    const status = await getFullStatus();
    return sendJson(res, status);
  }

  if (path === '/api/ports' && req.method === 'GET') {
    const ports = await getPortsStatus();
    return sendJson(res, ports);
  }

  if (path === '/api/todos' && req.method === 'GET') {
    return sendJson(res, loadTodos());
  }

  if (path === '/api/todos' && req.method === 'POST') {
    const body = await readBody(req);
    if (!body?.text) return sendJson(res, { error: 'text required' }, 400);
    const todos = loadTodos();
    const todo = {
      id: Date.now().toString(36) + Math.random().toString(36).slice(2, 6),
      text: body.text,
      done: false,
      created: new Date().toISOString(),
    };
    todos.push(todo);
    saveTodos(todos);
    return sendJson(res, todo, 201);
  }

  if (path.startsWith('/api/todos/') && req.method === 'PUT') {
    const id = path.split('/').pop();
    const body = await readBody(req);
    const todos = loadTodos();
    const idx = todos.findIndex((t) => t.id === id);
    if (idx === -1) return sendJson(res, { error: 'not found' }, 404);
    if (body.text !== undefined) todos[idx].text = body.text;
    if (body.done !== undefined) todos[idx].done = body.done;
    saveTodos(todos);
    return sendJson(res, todos[idx]);
  }

  if (path.startsWith('/api/todos/') && req.method === 'DELETE') {
    const id = path.split('/').pop();
    let todos = loadTodos();
    const len = todos.length;
    todos = todos.filter((t) => t.id !== id);
    if (todos.length === len) return sendJson(res, { error: 'not found' }, 404);
    saveTodos(todos);
    return sendJson(res, { ok: true });
  }

  // ── Project goals routes ──
  if (path === '/api/project-goals' && req.method === 'GET') {
    return sendJson(res, loadProjectGoals());
  }

  if (path === '/api/project-goals' && req.method === 'POST') {
    const body = await readBody(req);
    if (!body?.text || !body?.project) return sendJson(res, { error: 'text and project required' }, 400);
    const goals = loadProjectGoals();
    const goal = {
      id: Date.now().toString(36) + Math.random().toString(36).slice(2, 6),
      text: body.text,
      project: body.project,
      done: false,
      created: new Date().toISOString(),
    };
    goals.push(goal);
    saveProjectGoals(goals);
    return sendJson(res, goal, 201);
  }

  if (path.startsWith('/api/project-goals/') && req.method === 'PUT') {
    const id = path.split('/').pop();
    const body = await readBody(req);
    const goals = loadProjectGoals();
    const idx = goals.findIndex((g) => g.id === id);
    if (idx === -1) return sendJson(res, { error: 'not found' }, 404);
    if (body.done !== undefined) goals[idx].done = body.done;
    if (body.text !== undefined) goals[idx].text = body.text;
    saveProjectGoals(goals);
    return sendJson(res, goals[idx]);
  }

  if (path.startsWith('/api/project-goals/') && req.method === 'DELETE') {
    const id = path.split('/').pop();
    let goals = loadProjectGoals();
    const len = goals.length;
    goals = goals.filter((g) => g.id !== id);
    if (goals.length === len) return sendJson(res, { error: 'not found' }, 404);
    saveProjectGoals(goals);
    return sendJson(res, { ok: true });
  }

  if (path === '/api/projects' && req.method === 'GET') {
    return sendJson(res, getProjects());
  }

  if (path === '/api/activity' && req.method === 'GET') {
    const activity = await getActivity();
    return sendJson(res, activity);
  }

  if (path === '/api/notes' && req.method === 'GET') {
    return sendJson(res, getNotes());
  }

  if (path === '/api/weather' && req.method === 'GET') {
    try {
      const weather = await getWeather();
      return sendJson(res, weather);
    } catch (err) {
      return sendJson(res, { error: err.message }, 502);
    }
  }

  if (path === '/api/team' && req.method === 'GET') {
    const team = await getTeam();
    return sendJson(res, team);
  }

  if (path === '/api/telegram/toggle' && req.method === 'POST') {
    const pidFile = join(TELEGRAM_DIR, '.bot.pid');
    const botRunning = await checkProcess(pidFile);
    if (botRunning.running) {
      // Stop
      try {
        await execAsync(`kill ${botRunning.pid}`, { timeout: 5000 });
        return sendJson(res, { status: 'stopped', message: 'Telegram bot stopped' });
      } catch (err) {
        return sendJson(res, { error: 'Failed to stop: ' + err.message }, 500);
      }
    } else {
      // Start
      try {
        const startScript = join(TELEGRAM_DIR, 'start.sh');
        if (!existsSync(startScript)) {
          return sendJson(res, { error: 'start.sh not found' }, 404);
        }
        await execAsync(`bash "${startScript}"`, { cwd: TELEGRAM_DIR, timeout: 10000 });
        return sendJson(res, { status: 'started', message: 'Telegram bot started' });
      } catch (err) {
        return sendJson(res, { error: 'Failed to start: ' + err.message }, 500);
      }
    }
  }

  // ── Team activity log ──
  if (path === '/api/team/activity' && req.method === 'GET') {
    try {
      const logFile = join(WORKSPACE, 'ai-core/logs/agent-events.jsonl');
      if (!existsSync(logFile)) return sendJson(res, {});
      const lines = readFileSync(logFile, 'utf8').trim().split('\n').filter(Boolean);
      const events = lines.map(l => { try { return JSON.parse(l); } catch { return null; } }).filter(Boolean);
      // Group last 10 events per team group
      const grouped = {};
      for (const evt of events.reverse()) {
        const group = evt.team_group || 'Other';
        if (!grouped[group]) grouped[group] = [];
        if (grouped[group].length < 10) grouped[group].push(evt);
      }
      return sendJson(res, grouped);
    } catch {
      return sendJson(res, {});
    }
  }

  if (path === '/api/team/dispatch' && req.method === 'POST') {
    const body = await readBody(req);
    if (!body?.group || !body?.task) return sendJson(res, { error: 'group and task required' }, 400);
    // Log the dispatch
    const logFile = join(WORKSPACE, 'ai-core/logs/agent-events.jsonl');
    const entry = JSON.stringify({
      timestamp: new Date().toISOString(),
      agent: 'dashboard',
      role: 'user',
      project: 'workspace',
      team_group: body.group,
      action_type: 'task_dispatched',
      summary: body.task,
      details: 'Dispatched from dashboard to ' + body.group,
      status: 'pending'
    });
    try {
      writeFileSync(logFile, (existsSync(logFile) ? readFileSync(logFile, 'utf8') : '') + entry + '\n', 'utf8');
    } catch {}
    // Run through Claude in background
    try {
      const prompt = `You are coordinating the ${body.group} team. The user has dispatched this task: "${body.task}". Acknowledge the task, outline what needs to be done, and which team members should handle it. Be concise.`;
      const { stdout } = await execAsync(
        `claude -p --output-format text "${prompt.replace(/"/g, '\\"')}"`,
        { cwd: WORKSPACE, timeout: 60000, maxBuffer: 1024 * 1024 }
      );
      return sendJson(res, { status: 'dispatched', response: (stdout || '').trim().slice(0, 2000) });
    } catch (err) {
      return sendJson(res, { status: 'dispatched', response: 'Task logged. Claude unavailable: ' + err.message });
    }
  }

  // ── Spotify routes ──
  // ── Day Planner routes ──
  if (path === '/api/day-planner' && req.method === 'GET') {
    const date = url.searchParams.get('date') || getMelbourneDate();
    const dayData = getDayData(date);
    return sendJson(res, { date, blocks: dayData.blocks, notes: dayData.notes });
  }

  if (path === '/api/day-planner/notes' && req.method === 'POST') {
    const body = await readBody(req);
    if (!body) return sendJson(res, { error: 'body required' }, 400);
    const date = body.date || getMelbourneDate();
    saveDayNotes(date, body.notes || '');
    return sendJson(res, { ok: true });
  }

  if (path === '/api/day-planner' && req.method === 'POST') {
    const body = await readBody(req);
    if (!body) return sendJson(res, { error: 'body required' }, 400);
    const date = body.date || getMelbourneDate();
    const blocks = getDayBlocks(date);
    const block = {
      id: Date.now().toString(36) + Math.random().toString(36).slice(2, 6),
      time: body.time || '',
      endTime: body.endTime || '',
      duration: body.duration || 30,
      text: body.text || '',
      done: false,
      category: body.category || 'task',
      created: new Date().toISOString(),
    };
    blocks.push(block);
    blocks.sort((a, b) => (a.time || '').localeCompare(b.time || ''));
    saveDayBlocks(date, blocks);
    return sendJson(res, block, 201);
  }

  if (path.startsWith('/api/day-planner/') && req.method === 'PUT') {
    const id = path.split('/').pop();
    const body = await readBody(req);
    const date = body?.date || getMelbourneDate();
    const blocks = getDayBlocks(date);
    const idx = blocks.findIndex(b => b.id === id);
    if (idx === -1) return sendJson(res, { error: 'not found' }, 404);
    if (body.time !== undefined) blocks[idx].time = body.time;
    if (body.endTime !== undefined) blocks[idx].endTime = body.endTime;
    if (body.duration !== undefined) blocks[idx].duration = body.duration;
    if (body.text !== undefined) blocks[idx].text = body.text;
    if (body.done !== undefined) blocks[idx].done = body.done;
    if (body.category !== undefined) blocks[idx].category = body.category;
    if (body.order !== undefined) {
      // Reorder: move block to new position
      const [moved] = blocks.splice(idx, 1);
      blocks.splice(Math.min(body.order, blocks.length), 0, moved);
    }
    saveDayBlocks(date, blocks);
    return sendJson(res, blocks[idx] || blocks);
  }

  if (path.startsWith('/api/day-planner/') && req.method === 'DELETE') {
    const id = path.split('/').pop();
    const date = url.searchParams.get('date') || getMelbourneDate();
    let blocks = getDayBlocks(date);
    const len = blocks.length;
    blocks = blocks.filter(b => b.id !== id);
    if (blocks.length === len) return sendJson(res, { error: 'not found' }, 404);
    saveDayBlocks(date, blocks);
    return sendJson(res, { ok: true });
  }

  if (path === '/api/day-planner/reorder' && req.method === 'POST') {
    const body = await readBody(req);
    if (!body?.date || !body?.order) return sendJson(res, { error: 'date and order required' }, 400);
    const blocks = getDayBlocks(body.date);
    const reordered = [];
    for (const id of body.order) {
      const block = blocks.find(b => b.id === id);
      if (block) reordered.push(block);
    }
    // Add any blocks not in the order list
    for (const b of blocks) {
      if (!reordered.find(r => r.id === b.id)) reordered.push(b);
    }
    saveDayBlocks(body.date, reordered);
    return sendJson(res, { ok: true });
  }

  // ── Google Calendar routes ──
  if (path === '/api/gcal/auth' && req.method === 'GET') {
    if (!GCAL_CLIENT_ID) return sendJson(res, { error: 'GOOGLE_CLIENT_ID not set' }, 400);
    const scopes = 'https://www.googleapis.com/auth/calendar.readonly';
    const authUrl = `https://accounts.google.com/o/oauth2/v2/auth?response_type=code&client_id=${GCAL_CLIENT_ID}&redirect_uri=${encodeURIComponent(GCAL_REDIRECT_URI)}&scope=${encodeURIComponent(scopes)}&access_type=offline&prompt=consent`;
    res.writeHead(302, { Location: authUrl });
    return res.end();
  }

  if (path === '/api/gcal/callback' && req.method === 'GET') {
    const code = url.searchParams.get('code');
    if (!code) { res.writeHead(400); return res.end('No code'); }
    try {
      const tokenRes = await fetch('https://oauth2.googleapis.com/token', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: `grant_type=authorization_code&code=${code}&client_id=${GCAL_CLIENT_ID}&client_secret=${GCAL_CLIENT_SECRET}&redirect_uri=${encodeURIComponent(GCAL_REDIRECT_URI)}`,
      });
      const tokens = await tokenRes.json();
      if (tokens.error) return sendJson(res, tokens, 400);
      tokens.expires_at = Date.now() + tokens.expires_in * 1000;
      writeFileSync(GCAL_TOKEN_FILE, JSON.stringify(tokens, null, 2), 'utf8');
      res.writeHead(302, { Location: '/' });
      return res.end();
    } catch (err) {
      return sendJson(res, { error: err.message }, 500);
    }
  }

  if (path === '/api/gcal/events' && req.method === 'GET') {
    const token = await getGCalToken();
    if (!token) return sendJson(res, { connected: false, events: [] });
    try {
      const date = url.searchParams.get('date') || getMelbourneDate();
      const timeMin = `${date}T00:00:00+10:00`;
      const timeMax = `${date}T23:59:59+10:00`;
      const calRes = await fetch(
        `https://www.googleapis.com/calendar/v3/calendars/primary/events?timeMin=${encodeURIComponent(timeMin)}&timeMax=${encodeURIComponent(timeMax)}&singleEvents=true&orderBy=startTime`,
        { headers: { Authorization: `Bearer ${token}` } }
      );
      if (!calRes.ok) return sendJson(res, { connected: true, events: [], error: 'API error' });
      const data = await calRes.json();
      const events = (data.items || []).map(e => ({
        id: e.id,
        title: e.summary || '(No title)',
        start: e.start?.dateTime || e.start?.date || '',
        end: e.end?.dateTime || e.end?.date || '',
        allDay: !e.start?.dateTime,
      }));
      return sendJson(res, { connected: true, events });
    } catch (err) {
      return sendJson(res, { connected: true, events: [], error: err.message });
    }
  }

  if (path === '/api/spotify/auth' && req.method === 'GET') {
    if (!SPOTIFY_CLIENT_ID) return sendJson(res, { error: 'SPOTIFY_CLIENT_ID not set' }, 400);
    const scopes = 'user-read-currently-playing user-read-playback-state user-modify-playback-state';
    const authUrl = `https://accounts.spotify.com/authorize?response_type=code&client_id=${SPOTIFY_CLIENT_ID}&scope=${encodeURIComponent(scopes)}&redirect_uri=${encodeURIComponent(SPOTIFY_REDIRECT_URI)}`;
    res.writeHead(302, { Location: authUrl });
    return res.end();
  }

  if (path === '/api/spotify/callback' && req.method === 'GET') {
    const code = url.searchParams.get('code');
    if (!code) { res.writeHead(400); return res.end('No code'); }
    try {
      const tokenRes = await fetch('https://accounts.spotify.com/api/token', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          Authorization: 'Basic ' + Buffer.from(SPOTIFY_CLIENT_ID + ':' + SPOTIFY_CLIENT_SECRET).toString('base64'),
        },
        body: `grant_type=authorization_code&code=${code}&redirect_uri=${encodeURIComponent(SPOTIFY_REDIRECT_URI)}`,
      });
      const tokens = await tokenRes.json();
      if (tokens.error) { return sendJson(res, tokens, 400); }
      tokens.expires_at = Date.now() + tokens.expires_in * 1000;
      writeFileSync(SPOTIFY_FILE, JSON.stringify(tokens, null, 2), 'utf8');
      res.writeHead(302, { Location: '/' });
      return res.end();
    } catch (err) {
      return sendJson(res, { error: err.message }, 500);
    }
  }

  if (path === '/api/spotify/now-playing' && req.method === 'GET') {
    const token = await getSpotifyToken();
    if (!token) return sendJson(res, { connected: false });
    try {
      const spRes = await fetch('https://api.spotify.com/v1/me/player/currently-playing', {
        headers: { Authorization: `Bearer ${token}` },
      });
      if (spRes.status === 204) return sendJson(res, { connected: true, playing: false });
      if (!spRes.ok) return sendJson(res, { connected: true, playing: false });
      const data = await spRes.json();
      if (!data?.item) return sendJson(res, { connected: true, playing: false });
      return sendJson(res, {
        connected: true,
        playing: data.is_playing,
        track: data.item.name,
        artist: (data.item.artists || []).map(a => a.name).join(', '),
        album: data.item.album?.name,
        albumArt: data.item.album?.images?.[2]?.url || data.item.album?.images?.[0]?.url,
        progressMs: data.progress_ms,
        durationMs: data.item.duration_ms,
      });
    } catch (err) {
      return sendJson(res, { connected: true, playing: false, error: err.message });
    }
  }

  if (path === '/api/spotify/skip' && req.method === 'POST') {
    const token = await getSpotifyToken();
    if (!token) return sendJson(res, { error: 'Not connected' }, 401);
    try {
      await fetch('https://api.spotify.com/v1/me/player/next', {
        method: 'POST', headers: { Authorization: `Bearer ${token}` },
      });
      return sendJson(res, { ok: true });
    } catch (err) { return sendJson(res, { error: err.message }, 500); }
  }

  if (path === '/api/spotify/prev' && req.method === 'POST') {
    const token = await getSpotifyToken();
    if (!token) return sendJson(res, { error: 'Not connected' }, 401);
    try {
      await fetch('https://api.spotify.com/v1/me/player/previous', {
        method: 'POST', headers: { Authorization: `Bearer ${token}` },
      });
      return sendJson(res, { ok: true });
    } catch (err) { return sendJson(res, { error: err.message }, 500); }
  }

  if (path === '/api/spotify/toggle' && req.method === 'POST') {
    const token = await getSpotifyToken();
    if (!token) return sendJson(res, { error: 'Not connected' }, 401);
    try {
      const stateRes = await fetch('https://api.spotify.com/v1/me/player', {
        headers: { Authorization: `Bearer ${token}` },
      });
      const isPlaying = stateRes.ok && (await stateRes.json()).is_playing;
      const endpoint = isPlaying ? 'pause' : 'play';
      await fetch(`https://api.spotify.com/v1/me/player/${endpoint}`, {
        method: 'PUT', headers: { Authorization: `Bearer ${token}` },
      });
      return sendJson(res, { ok: true, playing: !isPlaying });
    } catch (err) { return sendJson(res, { error: err.message }, 500); }
  }

  if (path === '/api/claude/usage' && req.method === 'GET') {
    const usage = await getClaudeUsage();
    return sendJson(res, usage);
  }

  if (path === '/api/time' && req.method === 'GET') {
    return sendJson(res, getMelbourneTime());
  }

  // ── Priorities routes ──
  if (path === '/api/priorities/history' && req.method === 'GET') {
    const data = rolloverPriorities(loadPriorities());
    return sendJson(res, data.history.sort((a, b) => b.date.localeCompare(a.date)));
  }

  if (path === '/api/priorities' && req.method === 'GET') {
    const data = rolloverPriorities(loadPriorities());
    return sendJson(res, data);
  }

  if (path === '/api/priorities' && req.method === 'POST') {
    const body = await readBody(req);
    if (!body?.text) return sendJson(res, { error: 'text required' }, 400);
    if (!body?.group) return sendJson(res, { error: 'group required' }, 400);
    const data = rolloverPriorities(loadPriorities());
    const group = body.group;
    if (!data.current[group]) {
      return sendJson(res, { error: `Unknown group: ${group}` }, 400);
    }
    if (data.current[group].length >= 3) {
      return sendJson(res, { error: `Maximum 3 priorities per group. Remove one from "${group}" first.` }, 400);
    }
    const item = {
      id: Date.now().toString(36) + Math.random().toString(36).slice(2, 6),
      text: body.text,
      done: false,
      created: new Date().toISOString(),
    };
    data.current[group].push(item);
    savePriorities(data);
    return sendJson(res, item, 201);
  }

  if (path.startsWith('/api/priorities/') && req.method === 'PUT') {
    const id = path.split('/').pop();
    if (id === 'history') { /* handled above */ }
    else {
      const body = await readBody(req);
      const data = rolloverPriorities(loadPriorities());
      let found = null;
      for (const group of Object.keys(data.current)) {
        const idx = data.current[group].findIndex((p) => p.id === id);
        if (idx !== -1) {
          if (body.text !== undefined) data.current[group][idx].text = body.text;
          if (body.done !== undefined) data.current[group][idx].done = body.done;
          if (body.starred !== undefined) data.current[group][idx].starred = body.starred;
          found = data.current[group][idx];
          break;
        }
      }
      if (!found) return sendJson(res, { error: 'not found' }, 404);
      savePriorities(data);
      return sendJson(res, found);
    }
  }

  if (path.startsWith('/api/priorities/') && req.method === 'DELETE') {
    const id = path.split('/').pop();
    const data = rolloverPriorities(loadPriorities());
    let removed = false;
    for (const group of Object.keys(data.current)) {
      const len = data.current[group].length;
      data.current[group] = data.current[group].filter((p) => p.id !== id);
      if (data.current[group].length < len) {
        removed = true;
        break;
      }
    }
    if (!removed) return sendJson(res, { error: 'not found' }, 404);
    savePriorities(data);
    return sendJson(res, { ok: true });
  }

  if (path.match(/^\/api\/todos\/[^/]+\/commentary$/) && req.method === 'POST') {
    const segments = path.split('/');
    const id = segments[3];
    const todos = loadTodos();
    const idx = todos.findIndex((t) => t.id === id);
    if (idx === -1) return sendJson(res, { error: 'not found' }, 404);
    try {
      const commentary = await generateCommentary(todos[idx].text);
      todos[idx] = { ...todos[idx], commentary };
      saveTodos(todos);
      return sendJson(res, todos[idx]);
    } catch (err) {
      return sendJson(res, { error: 'Commentary generation failed: ' + err.message }, 500);
    }
  }

  // ── Habits routes ──
  if (path === '/api/habits' && req.method === 'GET') {
    const habits = ensureTodayHabits(loadHabits());
    return sendJson(res, habits);
  }

  if (path === '/api/habits/toggle' && req.method === 'POST') {
    const body = await readBody(req);
    if (!body?.habit) return sendJson(res, { error: 'habit required' }, 400);
    const habits = ensureTodayHabits(loadHabits());
    const today = getMelbourneDate();
    if (habits.log[today][body.habit] === undefined) {
      return sendJson(res, { error: `Unknown habit: ${body.habit}` }, 400);
    }
    habits.log[today][body.habit] = !habits.log[today][body.habit];
    saveHabits(habits);
    return sendJson(res, habits.log[today]);
  }

  // ── State routes ──
  if (path === '/api/state' && req.method === 'GET') {
    const state = archiveStateIfNeeded(loadState());
    const days = getLast7Days();
    const recentHistory = state.history.filter((h) => days.includes(h.date));
    return sendJson(res, { current: state.current, history: recentHistory });
  }

  if (path === '/api/state' && req.method === 'POST') {
    const body = await readBody(req);
    if (!body) return sendJson(res, { error: 'body required' }, 400);
    const state = archiveStateIfNeeded(loadState());
    const allowed = ['energy', 'mood', 'sleep', 'recovery'];
    for (const key of allowed) {
      if (body[key] !== undefined) {
        const val = Number(body[key]);
        if (val < 1 || val > 10 || !Number.isInteger(val)) {
          return sendJson(res, { error: `${key} must be an integer 1-10` }, 400);
        }
        state.current[key] = val;
      }
    }
    // Sleep time tracking
    if (body.sleepStart !== undefined) state.current.sleepStart = body.sleepStart;
    if (body.sleepEnd !== undefined) state.current.sleepEnd = body.sleepEnd;
    if (state.current.sleepStart && state.current.sleepEnd) {
      const start = new Date(`2000-01-01T${state.current.sleepStart}`);
      let end = new Date(`2000-01-01T${state.current.sleepEnd}`);
      if (end <= start) end = new Date(`2000-01-02T${state.current.sleepEnd}`);
      state.current.sleepHours = Math.round(((end - start) / 3600000) * 10) / 10;
    }
    state.current.updated = new Date().toISOString();
    saveState(state);
    return sendJson(res, state.current);
  }

  // ── Overview route ──
  if (path === '/api/overview' && req.method === 'GET') {
    const habits = ensureTodayHabits(loadHabits());
    const state = archiveStateIfNeeded(loadState());
    const today = getMelbourneDate();

    const projects = getProjects().map((p) => ({
      id: p.id,
      name: p.name,
      framework: p.framework,
      storyProgress: p.storyProgress,
      ralph_enabled: p.ralph_enabled,
    }));

    const { updated, ...stateValues } = state.current;
    const trends = computeTrends(habits, state);

    return sendJson(res, {
      todaysFocus: getTodaysFocus(),
      projects,
      habits: { definitions: habits.definitions, today: habits.log[today] },
      state: stateValues,
      trends,
    });
  }

  // ── Serve static assets ──
  if (path.startsWith('/assets/')) {
    const assetPath = decodeURIComponent(path.slice('/assets/'.length));
    return serveAsset(res, assetPath);
  }

  // ── Serve dashboard ──
  if (path === '/' || path === '/index.html') {
    const html = readFileSync(join(__dirname, 'dashboard.html'), 'utf8');
    res.writeHead(200, { 'Content-Type': 'text/html' });
    return res.end(html);
  }

  res.writeHead(404);
  res.end('Not found');
});

server.listen(PORT, () => {
  console.log(`Dashboard running at http://localhost:${PORT}`);
  // Auto-open browser
  const cmd =
    process.platform === 'darwin'
      ? 'open'
      : process.platform === 'win32'
        ? 'start'
        : 'xdg-open';
  exec(`${cmd} http://localhost:${PORT}`);
});
