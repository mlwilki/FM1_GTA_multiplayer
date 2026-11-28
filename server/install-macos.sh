#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# FM1_GTA Multiplayer — macOS LAN Relay Installer & Launcher
# Usage:
#   1-Line Quick Run (Auto-downloads repo & starts relay):
#     curl -sSL https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/server/install-macos.sh | bash
#   Or from cloned repo:
#     ./server/install-macos.sh

set -euo pipefail

PORT="${PORT:-8080}"
UDP_PORT="${UDP_PORT:-18700}"

echo "=== FM1_GTA Multiplayer — macOS LAN Relay Setup ==="

# 1. Locate existing repo or automatically clone
find_or_fetch_repo() {
  local dir=""
  if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." 2>/dev/null && pwd || true)"
  fi
  if [ -n "$dir" ] && [ -f "$dir/server/relay.mjs" ]; then
    echo "$dir"
    return 0
  fi
  if [ -f "./server/relay.mjs" ]; then
    pwd
    return 0
  fi

  local target="$HOME/FM1_GTA_multiplayer"
  echo "[*] Repository files not found locally. Setting up in $target..." >&2
  if [ -d "$target/.git" ]; then
    (cd "$target" && git pull --quiet origin main 2>/dev/null || true)
  else
    git clone --depth 1 https://github.com/mlwilki/FM1_GTA_multiplayer.git "$target" >&2
  fi
  echo "$target"
}

REPO_DIR="$(find_or_fetch_repo)"

if ! command -v node >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    echo "[*] Installing Node.js via Homebrew..."
    brew install node
  else
    echo "[!] Node.js 18+ not found. Install via Homebrew ('brew install node') or https://nodejs.org"
    exit 1
  fi
fi

echo "[OK] Node.js $(node -v) detected."
LAN_IP="$(ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || echo 'localhost')"
echo "[i] If macOS Firewall prompts for incoming connections to 'node', click Allow."
echo "[i] LAN URL: http://${LAN_IP}:${PORT}/#emulator"

export PORT UDP_PORT
exec node "${REPO_DIR}/server/relay.mjs"
