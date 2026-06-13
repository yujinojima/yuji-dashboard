#!/usr/bin/env bash
# One-shot detached restart so the bot reloads checkpoint pause-guard code.
DIR="/home/yuji/Desktop/YujiProject/ai-core/services/telegram"
cd "$DIR" || exit 1
sleep 20            # let the in-flight Claude reply finish & flush to Telegram
./stop.sh >> bot.log 2>&1
sleep 3
./start.sh >> bot.log 2>&1
echo "[restart-detached] bot restarted at $(date -Is) — checkpoints paused via flag" >> bot.log
