# FM1_GTA Stage 3 — LAN Wi-Fi + Browser Relay Cross-Play

Play **Out on Parole (FM1_GTA)** together across **physical M-VAVE FM-1 units on your home Wi-Fi** and **browser emulators on PCs/phones** in the exact same city!

```text
[ FM-1 #1 (Home Wi-Fi) ] ──┐
[ FM-1 #2 (Home Wi-Fi) ] ──┼── UDP :18700 (LAN) ──▶ [ server/relay.mjs ] ◀── WebSocket /ws ── [ Browser Emulator(s) ]
[ FM-1 #3 (Home Wi-Fi) ] ──┘
```

## Quick Start (LAN Cross-Play in 3 Steps)

### 1. Start the Zero-Dependency LAN Relay & Web Server
```bash
cd /home/mike/projects/FM1_GTA_multiplayer
node server/relay.mjs
```
It starts:
- **Local Emulator & Installer:** `http://localhost:8080/#install`
- **LAN Emulator (phones/other PCs):** `http://<YOUR-LAN-IP>:8080/#emulator`
- **WebSocket Bridge:** `ws://<YOUR-LAN-IP>:8080/ws`
- **FM-1 UDP Listener:** `0.0.0.0:18700` (LAN broadcast + unicast)

### 2. Flash Stage 3 Firmware & Send Your Home Wi-Fi to the FM-1
1. Open `http://localhost:8080/#install` in Chrome or Edge with your FM-1 plugged in via USB.
2. Click **Install on FM-1** (`FM1GTA_S3 v0.1`, identity `FM-1_189000100`).
3. In section **2. Send Home Wi-Fi to FM-1 (USB MIDI)**, enter your **2.4 GHz WPA2** Wi-Fi SSID & password and click **Send Wi-Fi to FM-1**.
4. Press **EDIT** (or turn the **ALGORITHM** knob) on the FM-1 to open the **WI-FI LAN MULTIPLAYER** menu and confirm your `192.168.x.y` / `10.x.x.y` IP address!

### 3. Play Together!
1. Open the **Emulator** tab (`http://localhost:8080/#emulator`, or `http://<YOUR-LAN-IP>:8080/#emulator` on another PC/phone).
2. Click **Switch on**, then click **Connect LAN**.
3. Drive around—your FM-1 hardware player and browser emulator player(s) appear in each other's city (`P2` Cyan, `P3` Magenta, `P4` Lime) with live cars, sirens, gunfire, pings, and map blips!

## FM-1 Wi-Fi Menu Controls (`EDIT` button or `ALGORITHM` knob)
- **WIFI MODE:** `LAN WIFI` (home router via DHCP) / `JANK ADHOC` (routerless FM-1-to-FM-1) / `OFF`
- **NETWORK / JANK ROOM:** Shows connected SSID (press `REC` to scan/rejoin) or cycles `GROUP 1..9` in JANK mode
- **MY ROLE:** `OUTLAW` / `POLICE` (spawns a Police Cruiser with siren)
- **SEND TEST PING:** Broadcasts a ping notification to all LAN & browser players
- **RESUME GAME:** Returns to gameplay

## Docker / Proxmox Deployment
```bash
docker compose up -d --build
```
Uses `network_mode: host` so LAN UDP `:18700` broadcasts reach the container directly.

## Rebuilding Firmware
```bash
./build.sh --release 0.1
cp app/build/fm1gta_s3-0.1.fwsc site/firmware.fwsc
```
