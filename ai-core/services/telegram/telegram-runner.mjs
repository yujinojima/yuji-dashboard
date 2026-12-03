/**
 * Task runner that pipes Telegram commands into a local coding agent.
 * Codex is the default backend while Claude CLI auth is unavailable.
 */

import { execFile, spawn } from 'node:child_process';
import { promisify } from 'node:util';
import {
  appendFileSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from 'node:fs';
import { join, dirname, resolve } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';
import {
  deployParallaxPreview,
  getParallaxSnapshot,
  pushParallaxPreviewToProduction,
} from './deployment-flow.mjs';

const __dirname = dirname(fileURLToPath(import.meta.url));
const WORKSPACE_ROOT = resolve(__dirname, '../../..');

const execFileAsync = promisify(execFile);
const NODE_BIN_DIR = join(process.env.HOME || '/home/yuji', '.nvm/versions/node/v22.22.2/bin');
const DEFAULT_CODEX_BIN = join(NODE_BIN_DIR, 'codex');

const CLAUDE_BIN = process.env.CLAUDE_BIN || 'claude';
const CODEX_BIN = process.env.CODEX_BIN || (existsSync(DEFAULT_CODEX_BIN) ? DEFAULT_CODEX_BIN : 'codex');
const AGENT_BACKEND = (process.env.TELEGRAM_AGENT_BACKEND || 'codex').toLowerCase();
const PROJECT_DIR =
  process.env.TRON_PROJECT_DIR ||
  WORKSPACE_ROOT;
const PARALLAX_DIR =
  process.env.PARALLAX_PROJECT_DIR ||
  join(WORKSPACE_ROOT, 'parallax-studios');
const PARALLAX_LEADS_FILE = join(PARALLAX_DIR, 'prd-leads.md');
const MAX_RESPONSE_LENGTH = 4000; // Telegram message limit ~4096
const HISTORY_FILE = join(__dirname, 'message-history.json');
const MAX_HISTORY = 20; // keep last 20 exchanges for context

// ── Message History ─────────────────────────────────────

function loadHistory() {
  try {
    if (existsSync(HISTORY_FILE)) {
      return JSON.parse(readFileSync(HISTORY_FILE, 'utf8'));
    }
  } catch {}
  return [];
}

function saveHistory(history) {
  try {
    writeFileSync(HISTORY_FILE, JSON.stringify(history, null, 2), 'utf8');
  } catch (err) {
    console.error(`[runner] Failed to save history: ${err.message}`);
  }
}

function appendToHistory(userMsg, claudeReply) {
  const history = loadHistory();
  history.push({
    timestamp: new Date().toISOString(),
    user: userMsg,
    reply: claudeReply.slice(0, 500), // keep summaries compact
  });
  // Trim to last N entries
  while (history.length > MAX_HISTORY) history.shift();
  saveHistory(history);
}

function formatRecentHistory() {
  const history = loadHistory();
  if (history.length === 0) return '';
  const recent = history.slice(-5); // inject last 5 exchanges
  const lines = recent.map(
    (h) =>
      `[${h.timestamp}] User: ${h.user}\nTron: ${h.reply}`
  );
  return `\n\nRecent conversation history (for context continuity):\n---\n${lines.join('\n---\n')}\n---\n`;
}

/**
 * Run a prompt through Claude Code and return the response.
 */
export async function runClaude(prompt) {
  const history = formatRecentHistory();
  const fullPrompt = `You are Tron, the workspace orchestrator. The user is messaging you via Telegram. Be concise — Telegram has a 4096 char limit. Respond directly.${history}\nUser request: ${prompt}`;

  if (AGENT_BACKEND === 'codex') {
    return runCodex(fullPrompt, prompt);
  }

  try {
    const { stdout, stderr } = await execFileAsync(
      CLAUDE_BIN,
      ['-p', '--output-format', 'text', fullPrompt],
      {
        cwd: PROJECT_DIR,
        timeout: 300_000, // 5 min max
        maxBuffer: 1024 * 1024,
        env: { ...process.env, FORCE_COLOR: '0' },
      }
    );

    if (stderr && !stderr.includes('no stdin data received')) {
      console.log(`[runner] stderr: ${stderr.slice(0, 200)}`);
    }

    let response = (stdout || '').trim();
    if (!response) response = '(no response from Claude)';

    // Truncate for Telegram
    if (response.length > MAX_RESPONSE_LENGTH) {
      response = response.slice(0, MAX_RESPONSE_LENGTH - 20) + '\n\n…(truncated)';
    }

    // Log exchange to history
    appendToHistory(prompt, response);

    return response;
  } catch (err) {
    if (err.killed) {
      throw new Error('Request timed out (5 min limit)');
    }
    const stderr = String(err.stderr || '')
      .replace(/Warning: no stdin data received.*$/m, '')
      .trim();
    const stdout = String(err.stdout || '').trim();
    const detail = [stderr, stdout, err.message].filter(Boolean).join('\n');
    throw new Error(`Claude error: ${detail.slice(0, 1000)}`);
  }
}

async function runCodex(fullPrompt, originalPrompt) {
  const outDir = mkdtempSync(join(tmpdir(), 'tron-codex-'));
  const outFile = join(outDir, 'reply.txt');

  try {
    const { stdout, stderr } = await spawnCodex(
      CODEX_BIN,
      [
        'exec',
        '-s',
        process.env.TELEGRAM_CODEX_SANDBOX || 'danger-full-access',
        '-C',
        PROJECT_DIR,
        '-o',
        outFile,
        '-',
      ],
      fullPrompt,
      {
        cwd: PROJECT_DIR,
        timeout: 900_000, // 15 min max for real fixes
        env: {
          ...process.env,
          PATH: `${NODE_BIN_DIR}:${process.env.PATH || ''}`,
          FORCE_COLOR: '0',
          NO_COLOR: '1',
        },
      }
    );

    let response = '';
    if (existsSync(outFile)) {
      response = readFileSync(outFile, 'utf8').trim();
    }
    if (!response) response = '(no response from Codex)';

    if (response.length > MAX_RESPONSE_LENGTH) {
      response = response.slice(0, MAX_RESPONSE_LENGTH - 20) + '\n\n...(truncated)';
    }

    appendToHistory(originalPrompt, response);
    return response;
  } catch (err) {
    if (err.killed) {
      throw new Error('Request timed out (15 min limit)');
    }
    const stderr = String(err.stderr || '').trim();
    const stdout = String(err.stdout || '').trim();
    const detail = [stderr, stdout, err.message].filter(Boolean).join('\n');
    throw new Error(`Codex error: ${detail.slice(0, 1000)}`);
  } finally {
    rmSync(outDir, { recursive: true, force: true });
  }
}

function spawnCodex(command, args, input, options) {
  return new Promise((resolve, reject) => {
    const child = spawn(command, args, {
      cwd: options.cwd,
      env: options.env,
      stdio: ['pipe', 'pipe', 'pipe'],
    });

    let stdout = '';
    let stderr = '';
    let killed = false;
    const timer = setTimeout(() => {
      killed = true;
      child.kill('SIGTERM');
      setTimeout(() => child.kill('SIGKILL'), 3000).unref();
    }, options.timeout);

    child.stdout.setEncoding('utf8');
    child.stderr.setEncoding('utf8');
    child.stdout.on('data', (chunk) => {
      stdout += chunk;
    });
    child.stderr.on('data', (chunk) => {
      stderr += chunk;
    });
    child.on('error', (err) => {
      clearTimeout(timer);
      err.stdout = stdout;
      err.stderr = stderr;
      reject(err);
    });
    child.on('close', (code, signal) => {
      clearTimeout(timer);
      if (code === 0) {
        resolve({ stdout, stderr });
        return;
      }
      const err = new Error(`Command failed: ${command} ${args.join(' ')}`);
      err.code = code;
      err.signal = signal;
      err.killed = killed;
      err.stdout = stdout;
      err.stderr = stderr;
      reject(err);
    });

    child.stdin.end(input);
  });
}

export async function routeParallaxFeatureLead(requestText, { onProgress } = {}) {
  const progress = createProgressReporter(onProgress);
  await progress('Parallax request received. Taking a snapshot of the current workspace...');
  const before = await getParallaxSnapshot();
  const prompt = [
    'Route this Telegram request as a Parallax implementation task.',
    '',
    `Project: ${PARALLAX_DIR}`,
    'Read ai-core/agents/tron.md and parallax-studios/CLAUDE.md before changing code.',
    'If the request is concrete and low-risk, implement the fix in parallax-studios, run focused checks, and reply with files changed plus verification.',
    'If the request is too ambiguous or too large, create/update a PRD lead instead of guessing.',
    'Keep the Telegram reply under 1600 characters.',
    '',
    `Parallax request: ${requestText}`,
  ].join('\n');

  try {
    await progress('Routing the request through Codex. I will post again when the agent finishes.');
    const agentReply = sanitizeLocalPreviewUrls(await runClaude(prompt));
    await progress('Codex finished. Checking and publishing the remote preview now...');
    const preview = await deployParallaxPreview({
      before,
      reason: requestText,
      onProgress: progress,
    });

    if (preview.skipped) {
      return [
        agentReply,
        '',
        'Remote preview not published:',
        preview.message,
      ].join('\n');
    }

    return [
      agentReply,
      '',
      'Preview deployment:',
      preview.previewUrl,
      '',
      `Preview branch: ${preview.previewBranch}`,
      `Commit: ${preview.sha.slice(0, 7)}`,
      preview.previewChecksPassed === false
        ? `Local checks failed before preview publish: ${preview.previewCheckFailure}`
        : 'Local checks passed.',
      preview.includedPreExistingDirty
        ? 'Note: this preview includes pre-existing local Parallax changes, so `/push` is blocked until the preview branch is reviewed.'
        : 'Reply `/push` to promote this exact preview commit to production.',
    ].join('\n');
  } catch (err) {
    if (!isClaudeAuthError(err)) throw err;
    appendParallaxLead(requestText, err);
    return [
      `Captured raw lead in ${PARALLAX_LEADS_FILE}.`,
      '',
      'Claude CLI auth is currently failing with 401, so Tron could not refine it into the PRD yet.',
      'Run `claude auth login` or refresh Claude credentials, then the two-hour Ralph PRD lead-in can process it.',
    ].join('\n');
  }
}

function sanitizeLocalPreviewUrls(text) {
  return String(text || '').replace(
    /\bhttps?:\/\/(?:localhost|127\.0\.0\.1|0\.0\.0\.0|10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(?:1[6-9]|2\d|3[0-1])\.\d{1,3}\.\d{1,3})(?::\d+)?(?:\/[^\s)]*)?/gi,
    '[local dev URL omitted; use the remote preview below]'
  );
}

function createProgressReporter(onProgress) {
  let lastMessage = '';
  return async (message) => {
    if (!onProgress || message === lastMessage) return;
    lastMessage = message;
    try {
      await onProgress(message);
    } catch (err) {
      console.warn(`[runner] progress update failed: ${err.message}`);
    }
  };
}

export async function pushParallaxProduction() {
  try {
    const result = await pushParallaxPreviewToProduction();
    return [
      'Production push complete.',
      '',
      `Preview tested: ${result.previewUrl}`,
      `Production URL: ${result.productionUrl}`,
      `Commit: ${result.sha.slice(0, 7)}`,
    ].join('\n');
  } catch (err) {
    if (!shouldRunPushCleanup(err)) throw err;

    const before = await getParallaxSnapshot();
    const cleanupReply = sanitizeLocalPreviewUrls(await runClaude([
      'Parallax /push cleanup gate.',
      '',
      `Project: ${PARALLAX_DIR}`,
      'The last preview cannot be promoted because local checks or preview safety gates failed.',
      'Clean up only what is required to make `npm run lint` pass and keep the current feature behavior intact.',
      'Do not push to production. Do not make unrelated design or product changes.',
      'Run focused checks if practical and keep the reply concise.',
    ].join('\n')));

    const preview = await deployParallaxPreview({
      before,
      reason: 'telegram push cleanup',
    });

    if (preview.skipped) {
      return [
        'Production push is still blocked.',
        '',
        cleanupReply,
        '',
        'Cleanup did not create a new preview commit.',
        `Blocker: ${err.message || err}`,
      ].join('\n');
    }

    return [
      'Cleanup ran before production push.',
      '',
      cleanupReply,
      '',
      'New preview deployment:',
      preview.previewUrl,
      '',
      `Preview branch: ${preview.previewBranch}`,
      `Commit: ${preview.sha.slice(0, 7)}`,
      preview.previewChecksPassed === false
        ? `Local checks still failing: ${preview.previewCheckFailure}`
        : 'Local checks passed.',
      'Test this cleaned preview, then reply `/push` again to promote it.',
    ].join('\n');
  }
}

function shouldRunPushCleanup(err) {
  return /local checks|check failure|pre-existing local Parallax changes|preview included/i.test(
    String(err?.message || err)
  );
}

export async function runParallaxRalphPrdLeadIn() {
  return runClaude(
    [
      'Ralph two-hour Parallax PRD lead-in checkpoint.',
      '',
      `Project: ${PARALLAX_DIR}`,
      'Act as Tron preparing Ralph. Read parallax-studios/CLAUDE.md, parallax-studios/prd.json, and relevant PRD lead/update notes.',
      'Do not implement code unless a PRD story is already clear, unblocked, and explicitly ready for Ralph.',
      'If there are new feature-update leads, refine the next one into a Ralph-ready PRD story with acceptance criteria and revenue context.',
      'If no lead is ready, produce a compact status summary and the single next clarification needed.',
      'Keep the Telegram reply concise.',
    ].join('\n')
  );
}

function isClaudeAuthError(err) {
  return /401|invalid authentication|failed to authenticate/i.test(
    String(err?.message || err)
  );
}

function appendParallaxLead(requestText, err) {
  mkdirSync(PARALLAX_DIR, { recursive: true });
  const entry = [
    '',
    `## ${new Date().toISOString()} - Telegram feature lead`,
    '',
    '**Source:** Telegram `/parallax`',
    '**Status:** raw-intake; pending Claude/Tron refinement',
    '**Claude status:** auth failed during intake',
    '',
    '### Request',
    requestText,
    '',
    '### Next Ralph Action',
    'After Claude CLI auth is refreshed, refine this into the appropriate Parallax PRD as a story with acceptance criteria, revenue context, affected surfaces, and implementation constraints.',
    '',
    `<!-- intake-error: ${String(err?.message || err).replaceAll('--', '-') } -->`,
    '',
  ].join('\n');
  appendFileSync(PARALLAX_LEADS_FILE, entry, 'utf8');
}
