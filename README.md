<div align="center">

# FM1_GTA Multiplayer

**Open-World Top-Down Crime Game for the M-VAVE FM-1 — Now with Home Wi-Fi LAN, Routerless MODE JANK, and Browser Cross-Play**

[![Play Live Emulator](https://img.shields.io/badge/Play%20Now-Web%20Emulator%20%26%20Installer-38BDF8?style=for-the-badge&logo=googlechrome&logoColor=white)](https://mlwilki.github.io/FM1_GTA_multiplayer/#emulator)
[![Watch on YouTube](https://img.shields.io/badge/YouTube-Watch%2060s%201080p%20Demo-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://youtu.be/BKW8oLJH2QA)
[![Firmware ID](https://img.shields.io/badge/Identity-FM--1__107-6EE782?style=for-the-badge)](https://github.com/mlwilki/FM1_GTA_multiplayer/releases)
[![Release](https://img.shields.io/badge/Release-v0.2.2-F8C030?style=for-the-badge)](https://github.com/mlwilki/FM1_GTA_multiplayer/releases)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-94A3B8?style=for-the-badge)](https://www.gnu.org/licenses/gpl-3.0.en.html)

</div>

---

## Watch the 60-Second 1080p 3-Emulator Multiplayer Trailer

<div align="center">

[![Watch FM1_GTA Multiplayer 60s 1080p Demo on YouTube](docs/video-thumb.png)](https://youtu.be/BKW8oLJH2QA)

**[▶ Watch on YouTube (`https://youtu.be/BKW8oLJH2QA`)](https://youtu.be/BKW8oLJH2QA)** · [Download local MP4 (`docs/demo.mp4`)](docs/demo.mp4)

*Recorded directly from **3 live synchronized WebAssembly FM-1 emulators** exchanging real 28-byte `"GTA1"` UDP packets at 30 fps with real 44.1 kHz FM synth audio — zooming out from 1 FM-1 into a 4-quadrant 3-player Cops & Robbers chase, ending in a full-screen **3D Busted Arrest** cutscene.*

</div>

---

## Screenshots

### Multi-Emulator Studio Views

| Single FM-1 + 2× Enlarged Screen | 4-Quadrant Live 3-Emulator Split | Full-Screen 3D Arrest Finale |
| :---: | :---: | :---: |
| ![Single FM-1 Studio View](docs/shot-single-emu.png) | ![4-Quadrant 3-Emulator View](docs/shot-quad-emu.png) | ![Full-Screen 3D Busted Climax](docs/shot-busted-1080p.png) |

### Native `240×240` FM-1 Hardware Screen Captures

| 3-Player Street Convoy (`WEB:3P`) | Live Multiplayer City Map | 3D Busted Arrest Cutscene |
| :---: | :---: | :---: |
| ![3-Player Street Convoy](docs/shot-multiplayer.png) | ![Multiplayer City Map](docs/shot-map-mp.png) | ![3D Busted Cutscene](docs/shot-busted-3d.png) |

---

## How Cross-Play Works

Play together across **physical M-VAVE FM-1 units on your home Wi-Fi**, **routerless MODE JANK FM-1-to-FM-1 ad-hoc**, and **browser emulators on PCs/phones** in the exact same Parole City:

```text
[ FM-1 #1 (Home Wi-Fi) ] ──┐
[ FM-1 #2 (Home Wi-Fi) ] ──┼── UDP :18700 (LAN) ──▶ [ server/relay.mjs ] ◀── WebSocket /ws ── [ Browser Emulator(s) ]
[ FM-1 #3 (Home Wi-Fi) ] ──┘
```

### Key Features
- **Open-World Parole City:** 64×64 coastal city, 24-hour day/night cycle, 4-level zoom (`CLOSE` / `NORMAL` / `WIDE` / `SATELLITE`), 10 vehicles, 4 weapons, 5-star police + helicopter chases, 5 Walt story missions, Pawn Kings gun shop, Respray garage, Docks Car Export, Taxi fares, 16 hidden stashes, 3D-projected Carjacking & Arrest cutscenes, 4-station FM synth radio, and 27-key police lightbar LEDs.
- **Real-Time 4-Player Wi-Fi Sync (`UDP :18700`):** 28-byte `"GTA1"` packets at 15 Hz sync positions, vehicles, sirens, gunfire tracers, pings, and live colored City Map blips (`P2` Cyan, `P3` Magenta, `P4` Lime).
- **Interactive Wi-Fi Multiplayer Menu (`EDIT` button or `ALGORITHM` knob):**
  - **WIFI MODE:** `LAN WIFI` (2.4 GHz WPA2 home router via DHCP) / `JANK ADHOC` (routerless FM-1-to-FM-1, Groups 1–9) / `OFF`
  - **NETWORK / JANK ROOM:** Shows connected SSID (press `REC` to force DHCP reconnect) or switches `GROUP 1..9`
  - **MY ROLE:** `OUTLAW` / `POLICE` (spawns a flashing Police Cruiser right beside you)
  - **SEND TEST PING:** Broadcasts a ping notification to all LAN & browser players
  - **Live Telemetry Card:** Unique `FM1-XXXX` hardware ID, IP address, active peer count, TX/RX counters, RSSI dBm, and packet loss.
- **Multi-Unit Safe Networking (`v0.2.2`):** Derives each FM-1's locally administered Wi-Fi MAC from its unique SPI flash chip UID (`plat_chip_uid()`) so multiple FM-1 units never collide on the same router, paired with automatic DHCP stall recovery and unique USB serial numbers.
- **1-Click USB Wi-Fi Provisioning (WebMIDI):** Send your 2.4 GHz SSID & password straight to the FM-1 over USB from Chrome/Edge (saved to flash—no typing on piano keys).

---

## Hardware & Emulator Controls

| Action | M-VAVE FM-1 Hardware | Browser Keyboard |
| --- | --- | --- |
| **Move / Drive** | Keys `F3` / `G3` / `G#3` / `A3` (or `OCT-`/`OCT+` + `SELECT`) | `WASD` or Arrow Keys |
| **Fire / Punch** | `PLAY` (or rightmost key) | `Space` |
| **Enter / Carjack / Buy** | `REC` | `F` |
| **Sprint / Drift** | `ARP` | `Shift` |
| **Reload / Car Horn** | `SEQ` | `R` |
| **Switch Weapon** | `FX` / `SEL` (or `KNOB 1`) | `Q` / `E` |
| **Zoom In / Out** | `LFO` / `ENV` (or `KNOB 2`) | `-` / `=` |
| **City Map** | `HOME` | `M` |
| **FM Radio Station** | `GLO` (or `PRESETS` knob) | `Tab` |
| **Wi-Fi Multiplayer Menu** | `EDIT` (or `ALGORITHM` knob) | *(Relay bar above emulator)* |
| **Toggle Police Cruiser Role** | `KNOB 4` (or `MY ROLE` in Wi-Fi menu) | Drag `KNOB 4` |
| **Save to Flash** | `SAVE` | Click `SAVE` |

---

## Quick Start — Play Together on Your LAN in 3 Steps

### 1. Download & Start the Zero-Dependency LAN Relay

The relay has **zero external npm dependencies** (uses native Node.js built-ins) and bridges home Wi-Fi FM-1s (`UDP :18700`) with browser emulators (`WebSocket :8080/ws`).

Choose either **Method A (Fast 1-Line Copy & Paste — Auto-downloads & Runs)** or **Method B (Git Clone / ZIP Download)**:

<details open>
<summary><b>🐧 Linux (Ubuntu, Debian, Fedora, Arch, Raspberry Pi)</b></summary>

#### Method A: 1-Line Copy & Paste (Auto-downloads repo, checks Node, opens firewall & runs)
```bash
curl -sSL https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/server/install-linux.sh | bash
```
*Or install as a 24/7 background systemd service with automatic firewall rules:*
```bash
curl -sSL https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/server/install-linux.sh | sudo bash -s -- --service
```

#### Method B: Clone from Git
```bash
git clone https://github.com/mlwilki/FM1_GTA_multiplayer.git
cd FM1_GTA_multiplayer
./server/install-linux.sh            # Run in foreground
# Or: sudo ./server/install-linux.sh --service   # Run as background systemd service
```
- **Service commands:** `systemctl status fm1-gta-relay` · `journalctl -u fm1-gta-relay -f`
- **Firewall:** Automatically opens TCP `8080` (HTTP/WS) and UDP `18700` via `ufw` or `firewalld`.
- **Node.js:** Automatically detects or installs Node.js 18+ via your package manager (`apt`, `dnf`, `pacman`).
</details>

<details>
<summary><b>🪟 Windows 10 / 11</b></summary>

#### Method A: 1-Line PowerShell (Auto-downloads repo, checks Node, opens firewall & runs)
Open PowerShell and paste:
```powershell
irm https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/server/install-windows.ps1 | iex
```

#### Method B: Download ZIP or Git Clone
1. Click the green **`< > Code`** button at the top of this GitHub page and choose **Download ZIP** (or run `git clone https://github.com/mlwilki/FM1_GTA_multiplayer.git`).
2. Extract the `.zip` file into a folder.
3. Open the folder and double-click **`server\start-windows.bat`**.

- **Node.js:** Automatically detects Node 18+ or installs Node.js LTS via `winget`.
- **Firewall:** When run in an Administrator PowerShell, automatically configures Windows Defender Firewall for TCP `8080` and UDP `18700` on Private networks. If running as standard user, simply click **"Allow access"** on the Windows Firewall pop-up.
</details>

<details>
<summary><b>🍎 macOS (Apple Silicon & Intel)</b></summary>

#### Method A: 1-Line Copy & Paste
```bash
curl -sSL https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/server/install-macos.sh | bash
```

#### Method B: Clone from Git
```bash
git clone https://github.com/mlwilki/FM1_GTA_multiplayer.git
cd FM1_GTA_multiplayer
./server/install-macos.sh
```
- Automatically checks for Node 18+ or installs it via Homebrew (`brew install node`).
- Prints your active LAN IP (`http://<LAN-IP>:8080/#emulator`) so other devices can join.
- Click **"Allow"** when macOS prompts for incoming connections to `node`.
</details>

<details>
<summary><b>📱 iOS & iPadOS (iPhone / iPad)</b></summary>

You can turn any iPhone or iPad into the host LAN relay server for your FM-1s using the free **[iSH Shell](https://apps.apple.com/app/ish-shell/id1436902243)** app from the App Store:

1. Install **iSH Shell** from the iOS App Store.
2. Open iSH and paste this single command:
   ```sh
   apk update && apk add curl git nodejs && curl -sSL https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/server/install-ios.sh | sh
   ```
3. **iOS Tips:**
   - Tap **"Allow"** when iOS asks for permission to find devices on your Local Network.
   - On iPad, run iSH in **Split View**, **Slide Over**, or **Stage Manager** alongside Safari (`http://localhost:8080/#emulator`) to keep UDP broadcast active while playing.
</details>

<details>
<summary><b>🐳 Docker / Proxmox LXC</b></summary>

```bash
git clone https://github.com/mlwilki/FM1_GTA_multiplayer.git
cd FM1_GTA_multiplayer
docker compose up -d --build
```
- Uses `network_mode: host` so incoming UDP `:18700` packets from FM-1s reach the container directly without NAT translation.
</details>

Once running, the relay provides:
- **Local Emulator & Installer:** `http://localhost:8080/#install`
- **LAN Emulator (phones/tablets/other PCs):** `http://<YOUR-LAN-IP>:8080/#emulator`
- **WebSocket Bridge:** `ws://<YOUR-LAN-IP>:8080/ws`
- **FM-1 UDP Listener:** `0.0.0.0:18700` (LAN broadcast + unicast)

### 2. Flash Firmware & Send Your Home Wi-Fi to Each FM-1
1. Open `https://mlwilki.github.io/FM1_GTA_multiplayer/#install` (or `http://localhost:8080/#install`) in Chrome or Edge with your FM-1 plugged in via USB.
2. Click **Install on FM-1** (`FM1_GTA_multiplayer v0.2.2`, identity `FM-1_107000202`).
3. In section **2. Send Home Wi-Fi to FM-1 (USB MIDI)**, enter your **2.4 GHz WPA2** SSID & password and click **Send Wi-Fi to FM-1**.
4. Press **EDIT** on each FM-1 to confirm its unique `FM1-XXXX` ID and DHCP LAN IP (`192.168.x.y` / `10.x.x.y`).

### 3. Join from the Browser Emulator
1. Open **`http://localhost:8080/#emulator`** (or `http://<YOUR-LAN-IP>:8080/#emulator` on another computer or phone).
2. Click **Switch on**, then click **Connect LAN**.
3. Drive around—all physical FM-1 units and browser emulators appear live in each other's city!

---

## Docker / Proxmox Deployment

```bash
docker compose up -d --build
```
Uses `network_mode: host` so LAN UDP `:18700` broadcasts reach the container directly.

## Building from Source

```bash
git clone --recursive https://github.com/mlwilki/FM1_GTA_multiplayer.git
cd FM1_GTA_multiplayer
./build.sh --release 0.2.2
cp app/build/fm1_gta_multiplayer-0.2.2.fwsc site/firmware.fwsc
```

## Credits
- Built on [fm1-base](https://github.com/charlesvestal/fm1-base) (Charles Vestal) and [felucca-bsp](https://github.com/kuroshita/felucca-bsp) (Leo Kuroshita, Hügelton Instruments).
- Game ported from [shaydex-codes/outonparole](https://github.com/shaydex-codes/outonparole).
- Licensed under **GPL-3.0-only**.
