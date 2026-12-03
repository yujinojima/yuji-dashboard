/**
 * Command parser and handler registry.
 */

import { appendFileSync, existsSync, mkdirSync, readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const WORKSPACE_ROOT = resolve(__dirname, '../../..');
const NOTES_FILE = join(WORKSPACE_ROOT, 'ai-core/logs/telegram-notes.log');
const MONASH_DIR = join(WORKSPACE_ROOT, 'monash-research');
const MONASH_AGENT_STATUS = join(MONASH_DIR, '.state/agent-monitor-status.md');
const MONASH_RESEARCH_STATUS = join(MONASH_DIR, '.state/research-cycle-status.md');
const MONASH_LOOP_STATUS = join(MONASH_DIR, '.state/research-loop-status.md');
const OPENCLAW_INBOX = join(MONASH_DIR, 'logs/openclaw-inbox.md');

const startTime = Date.now();
let lastError = null;
let activeTask = null;

// External hook — set by the bot to route /run commands
let taskRunner = null;
let parallaxFeatureRunner = null;
let productionPushRunner = null;

export function setTaskRunner(fn) {
  taskRunner = fn;
}

export function setParallaxFeatureRunner(fn) {
  parallaxFeatureRunner = fn;
}

export function setProductionPushRunner(fn) {
  productionPushRunner = fn;
}

export function setActiveTask(task) {
  activeTask = task;
}

export function setLastError(err) {
  lastError = err;
}

/**
 * Parse a message into { command, args } or null.
 */
export function parseCommand(text) {
  if (!text || !text.startsWith('/')) return null;
  const [rawCmd, ...rest] = text.split(' ');
  const command = rawCmd.replace(/@\w+$/, '').toLowerCase(); // strip @botname
  return { command, args: rest.join(' ').trim() };
}

/**
 * Handle a parsed command. Returns reply text.
 */
export async function handleCommand({ command, args }, { sendUpdate } = {}) {
  const update = createUpdateSender(sendUpdate);
  switch (command) {
    case '/start':
      return '👋 Tron Telegram interface active. Type /help for commands.';

    case '/help':
      return [
        '*Available commands:*',
        '/start — Activate bot',
        '/help — Show this message',
        '/status — Current state',
        '/ping — Connectivity check',
        '/run <task> — Run a task',
        '/monash — Show Monash research/agent progress',
        '/openclaw [message] — Send Monash progress/input to OpenClaw and show current status',
        '/parallax <feature request> — Fix Parallax, push preview, return test URL',
        '/push — Promote the last Parallax preview deployment to production',
        '/note <message> — Save a note',
      ].join('\n');

    case '/ping':
      return 'pong';

    case '/status': {
      const uptime = Math.floor((Date.now() - startTime) / 1000);
      const hrs = Math.floor(uptime / 3600);
      const mins = Math.floor((uptime % 3600) / 60);
      const secs = uptime % 60;
      return [
        `*Status:* Online`,
        `*Uptime:* ${hrs}h ${mins}m ${secs}s`,
        `*Active task:* ${activeTask || 'None'}`,
        `*Last error:* ${lastError || 'None'}`,
      ].join('\n');
    }

    case '/monash':
      return getMonashStatus();

    case '/openclaw':
      return handleOpenClaw(args);

    case '/run': {
      if (!args) return '⚠️ Usage: /run <task description>';
      if (taskRunner) {
        try {
          setActiveTask(args);
          const result = await taskRunner(args);
          setActiveTask(null);
          return `✅ Task completed: ${result || args}`;
        } catch (err) {
          setLastError(String(err.message || err));
          setActiveTask(null);
          return `❌ Task failed: ${err.message || err}`;
        }
      }
      return `📋 Task queued (no runner attached): ${args}`;
    }

    case '/parallax': {
      if (!args) return '⚠️ Usage: /parallax <feature request>';
      if (!parallaxFeatureRunner) {
        return `📋 Parallax feature lead queued (no runner attached): ${args}`;
      }
      try {
        setActiveTask(`Parallax task: ${args}`);
        await update('✅ Parallax request received. I am starting the feature workflow now.');
        const result = await parallaxFeatureRunner(args, { onProgress: update });
        setActiveTask(null);
        return `✅ Parallax task handled:\n\n${result}`;
      } catch (err) {
        setLastError(String(err.message || err));
        setActiveTask(null);
        return `❌ Parallax task failed: ${err.message || err}`;
      }
    }

    case '/push': {
      if (args) return '⚠️ Usage: /push';
      if (!productionPushRunner) {
        return '📋 Production push unavailable (no runner attached).';
      }
      try {
        setActiveTask('Promote Parallax preview to production');
        await update('✅ Push request received. Checking the last Parallax preview now.');
        const result = await productionPushRunner();
        setActiveTask(null);
        return `✅ ${result}`;
      } catch (err) {
        setLastError(String(err.message || err));
        setActiveTask(null);
        return `❌ Production push failed: ${err.message || err}`;
      }
    }

    case '/note': {
      if (!args) return '⚠️ Usage: /note <message>';
      const entry = `[${new Date().toISOString()}] ${args}\n`;
      try {
        mkdirSync(dirname(NOTES_FILE), { recursive: true });
        appendFileSync(NOTES_FILE, entry, 'utf8');
        return `📝 Note saved.`;
      } catch (err) {
        return `⚠️ Could not save note: ${err.message}`;
      }
    }

    default:
      return `Unknown command: ${command}. Type /help for available commands.`;
  }
}

function createUpdateSender(sendUpdate) {
  let lastMessage = '';
  return async (message) => {
    if (!sendUpdate || message === lastMessage) return;
    lastMessage = message;
    try {
      await sendUpdate(message);
    } catch (err) {
      console.warn(`[telegram] progress update failed: ${err.message}`);
    }
  };
}

function handleOpenClaw(args) {
  if (args) {
    const entry = [
      `## ${new Date().toISOString()}`,
      '',
      args,
      '',
    ].join('\n');
    try {
      mkdirSync(dirname(OPENCLAW_INBOX), { recursive: true });
      appendFileSync(OPENCLAW_INBOX, entry, 'utf8');
    } catch (err) {
      return `⚠️ Could not write OpenClaw inbox: ${err.message}`;
    }
  }

  const status = getMonashStatus({ compact: true });
  const prefix = args
    ? '✅ Sent to OpenClaw Monash inbox.'
    : '📬 OpenClaw Monash bridge is active. Send `/openclaw <message>` to add context/instructions.';
  return [prefix, '', status].join('\n');
}

function getMonashStatus({ compact = false } = {}) {
  const agentStatus = readOptionalFile(MONASH_AGENT_STATUS);
  const researchStatus = readOptionalFile(MONASH_RESEARCH_STATUS);
  const loopStatus = readOptionalFile(MONASH_LOOP_STATUS);

  if (!agentStatus && !researchStatus && !loopStatus) {
    return '⚠️ No Monash monitor status found yet. Run `python3 scripts/monitor_agents.py --once` in `monash-research`.';
  }

  const generated = firstMatch(loopStatus, /^Generated UTC: (.+)$/m) ||
    firstMatch(agentStatus, /^Generated UTC: (.+)$/m) ||
    firstMatch(researchStatus, /^Generated UTC: (.+)$/m) ||
    'unknown';
  const monashProcesses = firstMatch(agentStatus, /Monash-attached Claude\/OpenClaw processes: (\d+)/);
  const workspaceProcesses = firstMatch(agentStatus, /Workspace-level Claude\/OpenClaw processes: (\d+)/);
  const missingFiles = firstMatch(researchStatus, /^Missing required files: (.+)$/m);
  const blocked = firstMatch(researchStatus, /^Blocked on assignment inputs: (.+)$/m);
  const nextAction = firstMatch(loopStatus, /^- (.+)$/m) || firstMatch(researchStatus, /^- (.+)$/m);
  const hasChatgptPlan = firstMatch(loopStatus, /^- has_chatgpt_plan: (.+)$/m);
  const hasAssignmentDetails = firstMatch(loopStatus, /^- has_assignment_details: (.+)$/m);
  const hasRubric = firstMatch(loopStatus, /^- has_rubric: (.+)$/m);

  const lines = [
    '*OpenClaw / Monash Research Progress*',
    `Generated UTC: ${generated}`,
    '',
  ];

  if (!compact) {
    lines.push(
      `Monash-attached Claude/OpenClaw: ${monashProcesses || 'unknown'}`,
      `Workspace-level Claude/OpenClaw: ${workspaceProcesses || 'unknown'}`,
    );
  }

  lines.push(
    `Inputs: ChatGPT plan=${hasChatgptPlan || 'unknown'}, assignment=${hasAssignmentDetails || 'unknown'}, rubric=${hasRubric || 'unknown'}`,
    `Missing required files: ${missingFiles || 'unknown'}`,
    `Blocked on assignment inputs: ${blocked || 'unknown'}`,
    '',
    `Next action: ${nextAction || 'Check .state/research-loop-status.md'}`,
  );

  if (existsSync(OPENCLAW_INBOX)) {
    lines.push('', 'Inbox: `logs/openclaw-inbox.md`');
  }

  return lines.join('\n');
}

function readOptionalFile(path) {
  try {
    if (!existsSync(path)) return '';
    return readFileSync(path, 'utf8');
  } catch {
    return '';
  }
}

function firstMatch(text, pattern) {
  const match = text.match(pattern);
  return match?.[1]?.trim() || '';
}
