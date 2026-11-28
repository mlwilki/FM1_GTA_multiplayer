#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# FM1_GTA Multiplayer — iOS / iPadOS Relay Setup (for iSH Shell on App Store)
# Runs the zero-dependency LAN UDP (:18700) + WebSocket (:8080) relay directly on iPhone/iPad!
#
# Quick run inside iSH Shell:
#   sh server/install-ios.sh
#   (or one-liner without git: see README.md)

set -eu

PORT="${PORT:-8080}"
UDP_PORT="${UDP_PORT:-18700}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "=== FM1_GTA Multiplayer — iOS / iPadOS (iSH Shell) Setup ==="

# 1. Install Node.js via Alpine apk inside iSH if missing
if ! command -v node >/dev/null 2>&1; then
  if command -v apk >/dev/null 2>&1; then
    echo "[*] Installing Node.js inside iSH (Alpine Linux)..."
    apk update
    apk add --no-cache nodejs
  else
    echo "[!] Node.js not found. Install Node.js 18+ (in iSH: 'apk add nodejs') and re-run."
    exit 1
  fi
fi

echo "[OK] Node.js $(node -v) ready."
echo ""
echo "[i] iOS Tips:"
echo "    1. Tap 'Allow' if iOS prompts for Local Network access."
echo "    2. Keep iSH open (or split-screen on iPad) while playing so iOS keeps UDP :${UDP_PORT} active."
echo "    3. Open Safari on this iPhone/iPad to: http://localhost:${PORT}/#emulator"
echo ""

export PORT UDP_PORT
exec node "${REPO_DIR}/server/relay.mjs"
