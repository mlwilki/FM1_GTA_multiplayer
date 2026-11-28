#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# FM1_GTA Multiplayer — iOS / iPadOS Relay Setup (for iSH Shell on App Store)
# Runs the zero-dependency LAN UDP (:18700) + WebSocket (:8080) relay directly on iPhone/iPad!
#
# 1-Line Quick Run inside iSH Shell:
#   apk update && apk add curl git nodejs && curl -sSL https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/server/install-ios.sh | sh

set -eu

PORT="${PORT:-8080}"
UDP_PORT="${UDP_PORT:-18700}"

echo "=== FM1_GTA Multiplayer — iOS / iPadOS (iSH Shell) Setup ==="

# 1. Install Node.js & Git inside iSH if missing
if ! command -v node >/dev/null 2>&1 || ! command -v git >/dev/null 2>&1; then
  if command -v apk >/dev/null 2>&1; then
    echo "[*] Installing Node.js and Git inside iSH (Alpine Linux)..."
    apk update
    apk add --no-cache nodejs git
  else
    echo "[!] Node.js or Git not found. In iSH, run: apk update && apk add nodejs git"
    exit 1
  fi
fi

# 2. Locate or clone repo
find_or_fetch_repo() {
  if [ -f "./server/relay.mjs" ]; then
    pwd
    return 0
  fi
  if [ -f "../server/relay.mjs" ]; then
    cd .. && pwd
    return 0
  fi
  local target="$HOME/FM1_GTA_multiplayer"
  if [ -d "$target/server" ]; then
    echo "$target"
    return 0
  fi
  echo "[*] Cloning repository to $target..." >&2
  git clone --depth 1 https://github.com/mlwilki/FM1_GTA_multiplayer.git "$target" >&2
  echo "$target"
}

REPO_DIR="$(find_or_fetch_repo)"

echo "[OK] Node.js $(node -v) ready."
echo ""
echo "[i] iOS Tips:"
echo "    1. Tap 'Allow' if iOS prompts for Local Network access."
echo "    2. Keep iSH open (or split-screen on iPad) while playing so iOS keeps UDP :${UDP_PORT} active."
echo "    3. Open Safari on this iPhone/iPad to: http://localhost:${PORT}/#emulator"
echo ""

export PORT UDP_PORT
exec node "${REPO_DIR}/server/relay.mjs"
