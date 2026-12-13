#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/../bot"
[ -d node_modules ] || npm install
exec node bot.mjs
