import { execFile } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { promisify } from 'node:util';
import { fileURLToPath } from 'node:url';

const execFileAsync = promisify(execFile);
const __dirname = dirname(fileURLToPath(import.meta.url));
const WORKSPACE_ROOT = resolve(__dirname, '../../..');

const PARALLAX_DIR =
  process.env.PARALLAX_PROJECT_DIR ||
  join(WORKSPACE_ROOT, 'parallax-studios');
const NODE_BIN_DIR = join(process.env.HOME || '/home/yuji', '.nvm/versions/node/v22.22.2/bin');
const DEFAULT_NPM_BIN = join(NODE_BIN_DIR, 'npm');
const NPM_BIN = process.env.NPM_BIN || (existsSync(DEFAULT_NPM_BIN) ? DEFAULT_NPM_BIN : 'npm');
const STATE_FILE = join(__dirname, 'deploy-state.json');
const REPO = process.env.PARALLAX_GITHUB_REPO || 'yujinojima/parallax-studios';
const PREVIEW_BRANCH = process.env.PARALLAX_PREVIEW_BRANCH || 'telegram-preview';
const CHECKS_ENABLED = process.env.PARALLAX_SOD_SKIP_CHECKS !== '1';
const ALLOW_DIRTY_PRODUCTION = process.env.PARALLAX_ALLOW_DIRTY_PRODUCTION === '1';

export async function getParallaxSnapshot() {
  const status = await git(['status', '--porcelain']);
  return {
    head: await git(['rev-parse', 'HEAD']),
    status,
    dirty: Boolean(status),
  };
}

export async function deployParallaxPreview({ before, reason, onProgress } = {}) {
  const progress = createProgressReporter(onProgress);
  const current = await getParallaxSnapshot();
  const changed = !before || before.head !== current.head || before.status !== current.status;
  if (!changed) {
    return {
      skipped: true,
      message: 'No Parallax code changes detected, so no preview deployment was pushed.',
    };
  }

  let previewChecksPassed = true;
  let previewCheckFailure = '';
  if (CHECKS_ENABLED) {
    await progress('Running Parallax lint checks before preview publish...');
    try {
      await run(NPM_BIN, ['run', 'lint'], { cwd: PARALLAX_DIR, timeout: 180_000 });
      await progress('Lint checks passed. Preparing preview commit...');
    } catch (err) {
      previewChecksPassed = false;
      previewCheckFailure = summarizeCommandFailure(err);
      await progress(`Lint is still red (${previewCheckFailure}), but I will publish a remote preview for testing.`);
    }
  }

  let committed = false;
  const includedPreExistingDirty = Boolean(before?.dirty || (!before && current.dirty));
  if (await git(['status', '--porcelain'])) {
    await progress('Committing Parallax changes for the preview branch...');
    await git(['add', '-A']);
    const subject = makeCommitSubject(reason);
    await git(['commit', '-m', subject]);
    committed = true;
  }

  const sha = await git(['rev-parse', 'HEAD']);
  await progress(`Pushing ${sha.slice(0, 7)} to ${PREVIEW_BRANCH}...`);
  await git(['push', 'origin', `HEAD:refs/heads/${PREVIEW_BRANCH}`, '--force-with-lease']);

  await progress('Waiting for the Vercel preview URL...');
  const deployment = await waitForDeploymentUrl({
    sha,
    environment: 'Preview',
    timeoutMs: 10 * 60 * 1000,
  });

  const state = {
    updatedAt: new Date().toISOString(),
    repo: REPO,
    project: 'parallax-studios',
    previewBranch: PREVIEW_BRANCH,
    sha,
    committed,
    includedPreExistingDirty,
    previewChecksPassed,
    previewCheckFailure,
    reason: reason || '',
    previewUrl: deployment.url,
    previewDeploymentId: deployment.id,
    previewState: deployment.state,
  };
  writeFileSync(STATE_FILE, JSON.stringify(state, null, 2), 'utf8');

  return {
    skipped: false,
    ...state,
  };
}

export async function pushParallaxPreviewToProduction() {
  if (!existsSync(STATE_FILE)) {
    throw new Error('No preview deployment state found. Run a /parallax task first.');
  }

  const state = JSON.parse(readFileSync(STATE_FILE, 'utf8'));
  if (!state.sha || !state.previewUrl) {
    throw new Error('Preview state is incomplete. Run a fresh /parallax task first.');
  }
  if (state.includedPreExistingDirty && !ALLOW_DIRTY_PRODUCTION) {
    throw new Error(
      'This preview included pre-existing local Parallax changes. Review the preview branch first, then set PARALLAX_ALLOW_DIRTY_PRODUCTION=1 if you want /push to promote it.'
    );
  }
  if (state.previewChecksPassed === false) {
    throw new Error(
      `This preview did not pass local checks. Fix the check failure before /push. ${state.previewCheckFailure || ''}`.trim()
    );
  }

  await git(['fetch', 'origin', 'main']);
  await git(['merge-base', '--is-ancestor', 'origin/main', state.sha]);
  await git(['push', 'origin', `${state.sha}:refs/heads/main`]);

  const deployment = await waitForDeploymentUrl({
    sha: state.sha,
    environment: 'Production',
    timeoutMs: 10 * 60 * 1000,
  });

  const nextState = {
    ...state,
    productionPushedAt: new Date().toISOString(),
    productionUrl: deployment.url,
    productionDeploymentId: deployment.id,
    productionState: deployment.state,
  };
  writeFileSync(STATE_FILE, JSON.stringify(nextState, null, 2), 'utf8');

  return nextState;
}

async function waitForDeploymentUrl({ sha, environment, timeoutMs }) {
  const deadline = Date.now() + timeoutMs;
  let lastSeen = '';

  while (Date.now() < deadline) {
    const deployments = await listDeployments(sha, environment);
    for (const deployment of deployments) {
      const statuses = await listDeploymentStatuses(deployment.statuses_url);
      const latest = statuses[0];
      if (!latest) continue;

      lastSeen = `${latest.state}: ${latest.description || 'no description'}`;
      if (latest.state === 'success' && (latest.environment_url || latest.target_url)) {
        return {
          id: deployment.id,
          state: latest.state,
          url: latest.environment_url || latest.target_url,
        };
      }
      if (latest.state === 'failure' || latest.state === 'error') {
        throw new Error(`${environment} deployment failed: ${latest.description || latest.state}`);
      }
    }

    await sleep(10_000);
  }

  throw new Error(
    `${environment} deployment URL did not become ready in time${lastSeen ? `; last status: ${lastSeen}` : ''}`
  );
}

async function listDeployments(sha, environment) {
  const { stdout } = await run(
    'gh',
    [
      'api',
      '--method',
      'GET',
      `repos/${REPO}/deployments`,
      '-f',
      `sha=${sha}`,
      '-f',
      `environment=${environment}`,
    ],
    { cwd: PARALLAX_DIR, timeout: 30_000 }
  );
  return JSON.parse(stdout || '[]');
}

async function listDeploymentStatuses(statusesUrl) {
  const { stdout } = await run('gh', ['api', statusesUrl], {
    cwd: PARALLAX_DIR,
    timeout: 30_000,
  });
  return JSON.parse(stdout || '[]');
}

function makeCommitSubject(reason) {
  const compact = String(reason || 'telegram parallax update')
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 72);
  return `chore(parallax): ${compact || 'telegram update'}`;
}

function summarizeCommandFailure(err) {
  const output = [err?.stdout, err?.stderr, err?.message].filter(Boolean).join('\n');
  const problems = output.match(/✖\s+\d+\s+problems[^\n]*/);
  if (problems) return problems[0];
  return output.split('\n').filter(Boolean).slice(-8).join('\n').slice(0, 1000);
}

async function git(args) {
  const { stdout } = await run('git', args, { cwd: PARALLAX_DIR, timeout: 120_000 });
  return stdout.trim();
}

function run(command, args, options) {
  return execFileAsync(command, args, {
    cwd: options.cwd,
    timeout: options.timeout,
    maxBuffer: 10 * 1024 * 1024,
    env: {
      ...process.env,
      PATH: `${NODE_BIN_DIR}:${process.env.PATH || ''}`,
      FORCE_COLOR: '0',
      NO_COLOR: '1',
    },
  });
}

function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function createProgressReporter(onProgress) {
  let lastMessage = '';
  return async (message) => {
    if (!onProgress || message === lastMessage) return;
    lastMessage = message;
    try {
      await onProgress(message);
    } catch (err) {
      console.warn(`[deployment] progress update failed: ${err.message}`);
    }
  };
}
