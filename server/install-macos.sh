#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# FM1_GTA Multiplayer — macOS LAN Relay Installer & Launcher
# Usage:
#   ./server/install-macos.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PORT="${PORT:-8080}"
UDP_PORT="${UDP_PORT:-18700}"

echo "=== FM1_GTA Multiplayer — macOS LAN Relay Setup ==="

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
