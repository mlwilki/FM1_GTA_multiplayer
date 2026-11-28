#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# FM1_GTA Multiplayer — Linux LAN Relay Installer & Launcher
# Usage:
#   1-Line Quick Run (Auto-downloads repo & starts relay):
#     curl -sSL https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/server/install-linux.sh | bash
#   1-Line 24/7 systemd Service Install:
#     curl -sSL https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/server/install-linux.sh | sudo bash -s -- --service
#   Or from cloned repository:
#     ./server/install-linux.sh
#     sudo ./server/install-linux.sh --service

set -euo pipefail

PORT="${PORT:-8080}"
UDP_PORT="${UDP_PORT:-18700}"
MODE="${1:-run}"

echo "=== FM1_GTA Multiplayer — Linux Relay Setup ==="

# 1. Locate existing repo or automatically download/clone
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
  if [ -f "../server/relay.mjs" ]; then
    (cd .. && pwd)
    return 0
  fi

  local target="${TARGET_DIR:-$HOME/FM1_GTA_multiplayer}"
  echo "[*] Repository files not found locally. Setting up in $target..." >&2

  if ! command -v git >/dev/null 2>&1; then
    if [ "$(id -u)" -eq 0 ]; then
      if command -v apt-get >/dev/null 2>&1; then apt-get update -qq && apt-get install -y -qq git; fi
      if command -v dnf >/dev/null 2>&1; then dnf install -y -q git; fi
      if command -v pacman >/dev/null 2>&1; then pacman -Sy --noconfirm git; fi
    fi
  fi

  if command -v git >/dev/null 2>&1; then
    if [ -d "$target/.git" ]; then
      (cd "$target" && git pull --quiet origin main 2>/dev/null || true)
    else
      git clone --depth 1 https://github.com/mlwilki/FM1_GTA_multiplayer.git "$target" >&2
    fi
  else
    mkdir -p "$target"
    local zip="/tmp/fm1_gta_main.zip"
    if command -v curl >/dev/null 2>&1; then
      curl -sSL "https://github.com/mlwilki/FM1_GTA_multiplayer/archive/refs/heads/main.zip" -o "$zip"
    elif command -v wget >/dev/null 2>&1; then
      wget -q "https://github.com/mlwilki/FM1_GTA_multiplayer/archive/refs/heads/main.zip" -O "$zip"
    fi
    if command -v unzip >/dev/null 2>&1; then
      unzip -q -o "$zip" -d /tmp/fm1_extract
      cp -r /tmp/fm1_extract/FM1_GTA_multiplayer-main/* "$target/"
      rm -rf "$zip" /tmp/fm1_extract
    fi
  fi
  echo "$target"
}

REPO_DIR="$(find_or_fetch_repo)"

# 2. Check Node.js >= 18
check_node() {
  if command -v node >/dev/null 2>&1; then
    local ver
    ver="$(node -v | sed 's/^v//' | cut -d. -f1)"
    if [ "${ver:-0}" -ge 18 ]; then
      echo "[OK] Node.js $(node -v) found at $(command -v node)"
      return 0
    fi
  fi
  return 1
}

if ! check_node; then
  echo "[!] Node.js 18+ is required."
  if [ "$(id -u)" -eq 0 ]; then
    if command -v apt-get >/dev/null 2>&1; then
      echo "[*] Installing Node.js via apt-get..."
      apt-get update -qq && apt-get install -y -qq nodejs
    elif command -v dnf >/dev/null 2>&1; then
      echo "[*] Installing Node.js via dnf..."
      dnf install -y -q nodejs
    elif command -v pacman >/dev/null 2>&1; then
      echo "[*] Installing Node.js via pacman..."
      pacman -Sy --noconfirm nodejs
    fi
  fi
  if ! check_node; then
    echo "Please install Node.js 18+ (e.g. 'sudo apt install nodejs' or https://nodejs.org) and re-run."
    exit 1
  fi
fi

# 3. Optional firewall rule helper (when running as root)
open_firewall() {
  if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "Status: active"; then
    echo "[*] Allowing TCP ${PORT} and UDP ${UDP_PORT} in ufw..."
    ufw allow "${PORT}/tcp" comment "FM1_GTA Web/WS Relay" >/dev/null 2>&1 || true
    ufw allow "${UDP_PORT}/udp" comment "FM1_GTA FM-1 UDP" >/dev/null 2>&1 || true
  elif command -v firewall-cmd >/dev/null 2>&1 && firewall-cmd --state >/dev/null 2>&1; then
    echo "[*] Allowing TCP ${PORT} and UDP ${UDP_PORT} in firewalld..."
    firewall-cmd --permanent --add-port="${PORT}/tcp" >/dev/null 2>&1 || true
    firewall-cmd --permanent --add-port="${UDP_PORT}/udp" >/dev/null 2>&1 || true
    firewall-cmd --reload >/dev/null 2>&1 || true
  fi
}

# 4. Install as systemd service if --service was passed
if [ "$MODE" = "--service" ]; then
  if [ "$(id -u)" -ne 0 ]; then
    echo "[!] Run with sudo to install the systemd service:"
    echo "    sudo $0 --service"
    exit 1
  fi
  open_firewall
  NODE_BIN="$(command -v node)"
  RUN_USER="${SUDO_USER:-root}"
  SERVICE_FILE="/etc/systemd/system/fm1-gta-relay.service"

  cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=FM1_GTA Multiplayer LAN Wi-Fi + WebSocket Relay
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=${RUN_USER}
WorkingDirectory=${REPO_DIR}
Environment=PORT=${PORT}
Environment=UDP_PORT=${UDP_PORT}
ExecStart=${NODE_BIN} ${REPO_DIR}/server/relay.mjs
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

  systemctl daemon-reload
  systemctl enable --now fm1-gta-relay.service
  echo ""
  echo "[OK] Installed and started fm1-gta-relay.service!"
  echo "     Status : systemctl status fm1-gta-relay"
  echo "     Logs   : journalctl -u fm1-gta-relay -f"
  echo "     Health : curl http://localhost:${PORT}/health"
  exit 0
fi

# 5. Run in foreground
if [ "$(id -u)" -eq 0 ]; then
  open_firewall
else
  echo "[i] If FM-1s cannot reach this PC, allow UDP ${UDP_PORT} & TCP ${PORT} in your firewall:"
  echo "    sudo ufw allow ${PORT}/tcp && sudo ufw allow ${UDP_PORT}/udp"
fi

echo "[*] Starting FM1_GTA Multiplayer Relay from ${REPO_DIR}..."
exec node "${REPO_DIR}/server/relay.mjs"
