#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# FM1_GTA Multiplayer — Linux LAN Relay Installer & Launcher
# Usage:
#   ./server/install-linux.sh            Run relay immediately in foreground
#   sudo ./server/install-linux.sh --service   Install & enable systemd service + firewall rules

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PORT="${PORT:-8080}"
UDP_PORT="${UDP_PORT:-18700}"
MODE="${1:-run}"

echo "=== FM1_GTA Multiplayer — Linux Relay Setup ==="

# 1. Check Node.js >= 18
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

# 2. Optional firewall rule helper (when running as root)
open_firewall() {
  if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "Status: active"; then
    echo "[*] Allowing TCP ${PORT} and UDP ${UDP_PORT} in ufw..."
    ufw allow "${PORT}/tcp" comment "FM1_GTA Web/WS Relay" >/dev/null
    ufw allow "${UDP_PORT}/udp" comment "FM1_GTA FM-1 UDP" >/dev/null
  elif command -v firewall-cmd >/dev/null 2>&1 && firewall-cmd --state >/dev/null 2>&1; then
    echo "[*] Allowing TCP ${PORT} and UDP ${UDP_PORT} in firewalld..."
    firewall-cmd --permanent --add-port="${PORT}/tcp" >/dev/null
    firewall-cmd --permanent --add-port="${UDP_PORT}/udp" >/dev/null
    firewall-cmd --reload >/dev/null
  fi
}

# 3. Install as systemd service if --service was passed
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

# 4. Run in foreground
if [ "$(id -u)" -eq 0 ]; then
  open_firewall
else
  echo "[i] If FM-1s cannot reach this PC, allow UDP ${UDP_PORT} & TCP ${PORT} in your firewall:"
  echo "    sudo ufw allow ${PORT}/tcp && sudo ufw allow ${UDP_PORT}/udp"
fi

echo "[*] Starting FM1_GTA Multiplayer Relay from ${REPO_DIR}..."
exec node "${REPO_DIR}/server/relay.mjs"
