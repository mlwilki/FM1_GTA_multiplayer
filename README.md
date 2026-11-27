# FM1_GTA Multiplayer (`FM-1_107`)

Multiplayer edition of **Out on Parole (`FM1_GTA`)** for the **M-VAVE FM-1** synthesizer — play together across **physical FM-1 units on your home Wi-Fi**, **routerless MODE JANK FM-1-to-FM-1 ad-hoc**, and **browser emulators on PCs/phones** in the exact same city!

- **Live Web Emulator & USB Installer:** https://mlwilki.github.io/FM1_GTA_multiplayer/#emulator
- **Firmware Identity:** `FM-1_107` (`FM-1_107000202` for `v0.2.2`)
- **Latest Release (`.fwsc`):** https://github.com/mlwilki/FM1_GTA_multiplayer/releases

---

## 60-Second 1080p 3-Emulator Multiplayer Demo

[![Watch FM1_GTA Multiplayer 60s 1080p Demo](docs/video-thumb.png)](https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/docs/demo.mp4)

> Click the preview above (or open [docs/demo.mp4](docs/demo.mp4)) to watch **3 live synchronized FM-1 emulators** exchanging real 28-byte `"GTA1"` packets — zooming out from a single FM-1 into a 4-quadrant 3-player Cops & Robbers chase, culminating in a full-screen **3D Busted Arrest** cutscene!

### Screenshots

| 3-Player Street Convoy (`240×240`) | Live Multiplayer City Map (`240×240`) | 3D Arrest Cutscene (`240×240`) |
| :---: | :---: | :---: |
| ![3-Player Convoy](docs/shot-multiplayer.png) | ![Multiplayer Map](docs/shot-map-mp.png) | ![3D Busted Cutscene](docs/shot-busted-3d.png) |

| 4-Quadrant Live 3-Emulator View (`960×540`) |
| :---: |
| ![4-Quadrant 3-Emulator View](docs/shot-quad-emu.png) |

---

## Architecture

```text
[ FM-1 #1 (Home Wi-Fi) ] ──┐
[ FM-1 #2 (Home Wi-Fi) ] ──┼── UDP :18700 (LAN) ──▶ [ server/relay.mjs ] ◀── WebSocket /ws ── [ Browser Emulator(s) ]
[ FM-1 #3 (Home Wi-Fi) ] ──┘
```

## Features
- **Open-World Parole City:** 64×64 coastal city, 24-hour day/night cycle, 4-level zoom, 10 vehicles, 4 weapons, 5-star police + helicopter chases, 5 Walt story missions, Pawn Kings, Respray garage, Docks Car Export, Taxi fares, 16 stashes, 3D-style cutscenes, 4-station FM synth radio, and 27-key LED lightbars.
- **Interactive Wi-Fi Multiplayer Menu (`EDIT` button or `ALGORITHM` knob):**
  - **WIFI MODE:** `LAN WIFI` (2.4 GHz WPA2 home router via DHCP) / `JANK ADHOC` (routerless FM-1-to-FM-1, Groups 1–9) / `OFF`
  - **NETWORK / JANK ROOM:** Displays connected SSID (press `REC` to force DHCP reconnect) or switches `GROUP 1..9`
  - **MY ROLE:** `OUTLAW` / `POLICE` (spawns a Police Cruiser with siren)
  - **SEND TEST PING:** Broadcasts a ping alert to all LAN & browser players
  - **Live Telemetry:** Unique `FM1-XXXX` hardware ID, IP address, active peers, UDP `:18700` TX/RX counters, RSSI dBm, and packet loss.
- **Unique Per-Unit Wi-Fi MAC & Auto-DHCP Recovery:** Derives each FM-1's locally administered Wi-Fi MAC from its unique SPI flash chip UID (`plat_chip_uid()`) so multiple FM-1s never collide on the same router, with automatic DHCP stall recovery.
- **1-Click USB Wi-Fi Setup (WebMIDI):** Send your 2.4 GHz SSID & password straight to the FM-1 over USB from the browser installer (saved to flash—no typing on piano keys).

## Quick Start (LAN Cross-Play in 3 Steps)

### 1. Start the Zero-Dependency LAN Relay & Web Server
```bash
node server/relay.mjs
```
Starts:
- **Local Emulator & Installer:** `http://localhost:8080/#install`
- **LAN Emulator (phones/other PCs):** `http://<YOUR-LAN-IP>:8080/#emulator`
- **WebSocket Bridge:** `ws://<YOUR-LAN-IP>:8080/ws`
- **FM-1 UDP Listener:** `0.0.0.0:18700` (broadcast + unicast)

### 2. Flash Firmware & Send Your Home Wi-Fi to the FM-1
1. Open `https://mlwilki.github.io/FM1_GTA_multiplayer/#install` (or `http://localhost:8080/#install`) in Chrome or Edge with your FM-1 plugged in via USB.
2. Click **Install on FM-1** (`FM1_GTA_multiplayer v0.2.2`, identity `FM-1_107000202`).
3. In section **2. Send Home Wi-Fi to FM-1 (USB MIDI)**, enter your **2.4 GHz WPA2** SSID & password and click **Send Wi-Fi to FM-1**.
4. Press **EDIT** on the FM-1 to confirm it has a LAN IP (`192.168.x.y` / `10.x.x.y`).

### 3. Play Together!
1. Open the **Emulator** tab (`http://localhost:8080/#emulator`, or `http://<YOUR-LAN-IP>:8080/#emulator` on another PC/phone).
2. Click **Switch on**, then click **Connect LAN**.
3. Drive around—your FM-1 hardware players and browser emulator(s) appear in each other's city (`P2` Cyan, `P3` Magenta, `P4` Lime) with live cars, sirens, gunfire, pings, and map blips!

## Docker / Proxmox Deployment
```bash
docker compose up -d --build
```
Uses `network_mode: host` so LAN UDP `:18700` broadcasts reach the container directly.

## Rebuilding Firmware
```bash
./build.sh --release 0.2.2
cp app/build/fm1_gta_multiplayer-0.2.2.fwsc site/firmware.fwsc
```

## Credits
- Built on [fm1-base](https://github.com/charlesvestal/fm1-base) (Charles Vestal) and [felucca-bsp](https://github.com/kuroshita/felucca-bsp) (Leo Kuroshita, Hügelton Instruments).
- Game ported from [shaydex-codes/outonparole](https://github.com/shaydex-codes/outonparole).
- License: **GPL-3.0-only**.
