#!/usr/bin/env bash
# Descarga nats-server a ./bin (Linux amd64/arm64) y revisa Node.js
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="${NATS_VERSION:-v2.15.3}"
case "$(uname -m)" in
  x86_64) ARCH=amd64 ;;
  aarch64|arm64) ARCH=arm64 ;;
  *) echo "Arquitectura no soportada: $(uname -m)"; exit 1 ;;
esac
NAME="nats-server-${VERSION}-linux-${ARCH}"
mkdir -p "$ROOT/bin"
curl -fL "https://github.com/nats-io/nats-server/releases/download/${VERSION}/${NAME}.tar.gz" | tar xz -C /tmp
mv "/tmp/${NAME}/nats-server" "$ROOT/bin/"
"$ROOT/bin/nats-server" --version
if ! command -v node >/dev/null; then
  echo "Falta Node.js 18+ (instálalo con nvm o NodeSource)"
else
  echo "Node $(node --version) OK"
fi
