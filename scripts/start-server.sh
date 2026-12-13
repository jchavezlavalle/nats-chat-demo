#!/usr/bin/env bash
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
EXE="$(command -v nats-server || echo "$ROOT/bin/nats-server")"
[ -x "$EXE" ] || { echo "No encuentro nats-server (PATH o ./bin/). Corre scripts/install-ubuntu.sh"; exit 1; }
exec "$EXE" -c "$ROOT/server/nats-server.conf"
