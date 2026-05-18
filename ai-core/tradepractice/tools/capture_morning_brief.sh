#!/usr/bin/env bash
# Capture a dated TradePractice brief from the TradingView MCP morning_brief tool.

set -euo pipefail

ROOT="${ROOT:-/home/yuji/Desktop/YujiProject}"
TV_MCP_SERVER="${TV_MCP_SERVER:-/home/yuji/tradingview-mcp-jackson/src/server.js}"
TV_MCP_SDK_DIR="${TV_MCP_SDK_DIR:-/home/yuji/tradingview-mcp-jackson/node_modules/@modelcontextprotocol/sdk/dist/esm}"
TV_RULES="${TV_RULES:-/home/yuji/tradingview-mcp-jackson/rules.json}"
BRIEF_DATE="${BRIEF_DATE:-$(TZ=Australia/Melbourne date +%F)}"
OUT_DIR="$ROOT/ai-core/tradepractice/briefs"
OUT_FILE="$OUT_DIR/$BRIEF_DATE.md"

mkdir -p "$OUT_DIR" "$HOME/.tradingview-mcp/tmp"

node --input-type=module - "$TV_MCP_SERVER" "$TV_MCP_SDK_DIR" "$TV_RULES" "$OUT_FILE" "$BRIEF_DATE" <<'JS'
import { readFileSync, writeFileSync, mkdtempSync, rmSync, mkdirSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';

const [serverPath, sdkDir, rulesPath, outFile, briefDate] = process.argv.slice(2);
const { Client } = await import(`${sdkDir}/client/index.js`);
const { StdioClientTransport } = await import(`${sdkDir}/client/stdio.js`);

function textPayload(result) {
  const text = result?.content?.find((item) => item.type === 'text')?.text;
  if (!text) throw new Error('MCP tool returned no text payload');
  return JSON.parse(text);
}

async function call(client, name, args = {}, timeout = 90000) {
  return textPayload(await client.callTool({ name, arguments: args }, undefined, { timeout }));
}

function numberish(value) {
  if (value === undefined || value === null) return null;
  if (typeof value === 'number' && Number.isFinite(value)) return value;
  const match = String(value).replace(/,/g, '').match(/-?\d+(?:\.\d+)?/);
  return match ? Number(match[0]) : null;
}

function timeframeLabel(tf) {
  const map = { '1': '1m', '5': '5m', '15': '15m', '30': '30m', '60': '1h', '120': '2h', '240': '4h', 'D': '1d', '1D': '1d' };
  return map[String(tf)] || String(tf);
}

function fmt(value) {
  if (value === null || value === undefined || Number.isNaN(Number(value))) return 'n/a';
  const n = Number(value);
  return Math.abs(n) >= 100 ? n.toFixed(2) : n.toFixed(5).replace(/0+$/, '').replace(/\.$/, '');
}

const client = new Client({ name: 'tradepractice-morning-brief-capture', version: '1.0.0' });
const transport = new StdioClientTransport({ command: 'node', args: [serverPath] });
let tempDir = null;

try {
  await client.connect(transport);

  // Use the live chart symbol as the scan target. The project rules still drive the
  // output schema/risk gate, while keeping this capture deterministic and fast.
  const state = await call(client, 'chart_get_state', {}, 30000);
  const liveSymbol = state.symbol || 'UNKNOWN';
  const baseRules = JSON.parse(readFileSync(rulesPath, 'utf8'));
  baseRules.watchlist = [liveSymbol];
  if (state.resolution) baseRules.default_timeframe = String(state.resolution);
  const safeTempRoot = join(homedir(), '.tradingview-mcp', 'tmp');
  mkdirSync(safeTempRoot, { recursive: true });
  tempDir = mkdtempSync(join(safeTempRoot, 'tv-morning-rules-'));
  const tempRules = join(tempDir, 'rules.json');
  writeFileSync(tempRules, JSON.stringify(baseRules, null, 2));

  const morning = await call(client, 'morning_brief', { rules_path: tempRules }, 120000);
  if (!morning.success) throw new Error(`morning_brief failed: ${morning.error || 'unknown error'}`);

  const scanned = morning.symbols_scanned?.find((item) => !item.error) || morning.symbols_scanned?.[0] || {};
  const quote = scanned.quote || {};
  const scannedState = scanned.state || {};
  const indicators = scanned.indicators?.studies || [];
  const rsiStudy = indicators.find((study) => /relative strength|rsi/i.test(study.name || '') || Object.keys(study.values || {}).some((key) => /rsi/i.test(key)));
  const rsiRaw = rsiStudy ? Object.entries(rsiStudy.values || {}).find(([key]) => /rsi/i.test(key))?.[1] ?? Object.values(rsiStudy.values || {})[0] : null;
  const rsi = numberish(rsiRaw);

  const symbol = quote.symbol || scannedState.symbol || scanned.symbol || liveSymbol;
  const timeframe = scanned.timeframe || scannedState.resolution || baseRules.default_timeframe || '240';
  const close = numberish(quote.last ?? quote.close);
  const high = numberish(quote.high);
  const low = numberish(quote.low);
  const open = numberish(quote.open);
  const volume = numberish(quote.volume);

  let bias = 'neutral';
  let action = 'observe_only';
  let invalidation = close;
  let entryContext = 'No validated Freqtrade entry; use as market-context only.';
  if (rsi !== null && rsi < 32) {
    bias = 'bearish';
    invalidation = high ?? close;
    entryContext = `Momentum is weak on the live ${timeframeLabel(timeframe)} chart (RSI ${fmt(rsi)}).`;
  } else if (rsi !== null && rsi >= 45 && rsi <= 68 && close !== null && open !== null && close > open) {
    bias = 'bullish';
    invalidation = low ?? close;
    entryContext = `Momentum is in the bullish research band on the live ${timeframeLabel(timeframe)} chart (RSI ${fmt(rsi)}).`;
    action = 'queue_backtest';
  } else if (rsi !== null) {
    entryContext = `RSI ${fmt(rsi)} does not satisfy a clean bullish/bearish gate by itself.`;
  }

  const keyLevels = [
    close !== null ? `last/close ${fmt(close)}` : null,
    high !== null ? `session high ${fmt(high)}` : null,
    low !== null ? `session low ${fmt(low)}` : null,
  ].filter(Boolean);

  const md = `# Morning brief — ${briefDate}\n\n` +
    `- **Chart symbol:** ${symbol}\n` +
    `- **Bias:** ${bias}\n` +
    `- **Key levels:** ${keyLevels.join('; ') || 'n/a'}\n` +
    `- **Invalidation level:** ${fmt(invalidation)}\n` +
    `- **Suggested timeframe:** ${timeframeLabel(timeframe)} (${timeframe})\n\n` +
    `## TradingView MCP source\n\n` +
    `Captured via \`morning_brief\` using rules from \`${rulesPath}\`. Live quote fields: open ${fmt(open)}, high ${fmt(high)}, low ${fmt(low)}, close ${fmt(close)}, volume ${fmt(volume)}. ${entryContext} Freqtrade action: \`${action}\`.\n\n` +
    `## Risk note\n\n` +
    `Paper/research only. This brief is a context artifact, not an execution signal; any primitive must still pass the Freqtrade walk-forward gate before challenger consideration.\n`;

  writeFileSync(outFile, md);
  console.log(`Wrote ${outFile}`);
} finally {
  if (tempDir) rmSync(tempDir, { recursive: true, force: true });
  await client.close().catch(() => {});
}
JS
