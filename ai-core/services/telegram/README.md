# Tron Telegram Bot

Lightweight Telegram integration for Tron — receive commands and send status notifications.

## Setup

### 1. Create the bot

1. Open Telegram and message [@BotFather](https://t.me/BotFather)
2. Send `/newbot`
3. Choose a name (e.g. "Tron Assistant") and username (e.g. `tron_yuji_bot`)
4. BotFather gives you a token like `123456:ABC-DEF...` — copy it

### 2. Get your user/chat ID

1. Message [@userinfobot](https://t.me/userinfobot) on Telegram
2. It replies with your user ID (a number like `123456789`)
3. For private chats, chat ID = user ID

### 3. Configure environment

```bash
cp .env.example .env
```

Fill in:
```
TELEGRAM_BOT_TOKEN=123456:ABC-DEF1234ghIkl-zyx57W2v1u123ew11
TELEGRAM_ALLOWED_USER_ID=123456789
TELEGRAM_ALLOWED_CHAT_ID=123456789
```

Optional overrides:

```
CLAUDE_BIN=claude
CODEX_BIN=codex
TELEGRAM_AGENT_BACKEND=codex
TRON_PROJECT_DIR=/home/yuji/Desktop/YujiProject
PARALLAX_PROJECT_DIR=/home/yuji/Desktop/YujiProject/parallax-studios
PARALLAX_PREVIEW_BRANCH=telegram-preview
PARALLAX_ALLOW_DIRTY_PRODUCTION=0
```

### 4. Run

```bash
# From this directory
source .env && node telegram-bot.mjs

# Or export vars and run from anywhere
export TELEGRAM_BOT_TOKEN=...
export TELEGRAM_ALLOWED_USER_ID=...
export TELEGRAM_ALLOWED_CHAT_ID=...
node ai-core/services/telegram/telegram-bot.mjs
```

The bot sends "Tron is online ✅" on startup.

## Commands

| Command | Description |
|---------|-------------|
| `/start` | Activate the bot |
| `/help` | List available commands |
| `/status` | Show uptime, active task, last error |
| `/ping` | Connectivity check (replies "pong") |
| `/run <task>` | Run a task through Tron |
| `/monash` | Show Monash research/agent progress |
| `/openclaw [message]` | Send Monash progress/input to OpenClaw via `monash-research/logs/openclaw-inbox.md` and show current status |
| `/parallax <feature request>` | Route a concrete Parallax fix through Tron/Codex; ambiguous requests become PRD leads |
| `/push` | Promote the last Parallax preview deployment to production |
| `/note <message>` | Save a note to `ai-core/logs/telegram-notes.log` |

Plain-text messages that mention Parallax plus feature/update intent are also routed
through the Parallax fix/intake flow automatically.

## Parallax SOD

The Parallax deployment flow is:

1. Send `/parallax <request>`.
2. Tron immediately confirms receipt, then posts short progress updates while it snapshots the workspace, runs Codex, checks lint, pushes `telegram-preview`, and waits for Vercel.
3. If `parallax-studios` changed, the bot commits the working tree, pushes the commit to `telegram-preview`, polls GitHub deployments, and replies with the remote Vercel Preview URL. This is the test server for Telegram Parallax work; do not use local `192.168.x.x` or `localhost` URLs for review.
4. Test that preview URL.
5. Send `/push`.
6. If the preview is clean, the bot pushes the exact previewed commit to `origin/main`, polls GitHub deployments, and replies with the production URL.
7. If local checks or preview safety gates are blocking production, `/push` runs a focused cleanup pass, publishes a fresh remote preview, and asks you to test that cleaned preview before sending `/push` again.

If Parallax already had uncommitted local changes before `/parallax` started, the
preview will still publish so it can be tested remotely. Production promotion is
not automatic for that mixed preview; `/push` will clean and publish a new
preview first, or remain blocked if the cleanup cannot make the preview safe.

Local state for the last previewed commit is stored in `deploy-state.json` and is gitignored.

## Scheduled checks

- Hourly trade checkpoint: runs at `:17` each hour unless `.checkpoints-paused` exists.
- Parallax Ralph PRD lead-in: starts 23 minutes after bot startup, then runs every 2 hours unless `.ralph-prd-leadin-paused` exists.

## Architecture

```
telegram/
├── telegram-bot.mjs       # Entry point — polling loop, lifecycle
├── telegram-client.mjs    # Raw Telegram Bot API HTTP calls
├── telegram-auth.mjs      # User/chat authorization
├── telegram-commands.mjs  # Command parsing and handlers
├── .env.example           # Environment variable template
├── .last-update-id        # Auto-generated — tracks processed updates
└── README.md
```

## Integration

The bot exports two functions for use by other modules:

```js
import { notify, setTaskRunner } from './telegram-bot.mjs';

// Send a notification
await notify('Task completed ✅');

// Hook up a task runner for /run commands
setTaskRunner(async (taskDescription) => {
  // your logic here
  return 'done';
});
```

## Security

- Only responds to messages from authorized user/chat IDs
- Unauthorized messages are silently ignored (logged locally)
- Bot token loaded from environment only — never hardcoded
- State file (`.last-update-id`) is gitignored
