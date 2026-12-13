#!/usr/bin/env bash
# Abre servidor, bot y suscriptor en paneles de tmux (sudo apt install tmux)
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
tmux kill-session -t natsdemo 2>/dev/null
tmux new-session -d -s natsdemo -c "$ROOT" "scripts/start-server.sh"
tmux split-window -h -t natsdemo -c "$ROOT" "scripts/start-bot.sh"
if command -v nats >/dev/null; then
  tmux split-window -v -t natsdemo -c "$ROOT" "nats sub 'chat.>'"
fi
tmux attach -t natsdemo
