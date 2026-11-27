#!/bin/sh
# Build FM1_GTA Multiplayer (fm1-base + own Wi-Fi stack + Home Wi-Fi LAN & MODE JANK)
#   ./build.sh                  Build dev FM-1 firmware (.fwsc)
#   ./build.sh --release 0.2.2  Build release FM-1 firmware (.fwsc)
#   ./build.sh --host           Build host simulator
set -e
cd "$(dirname "$0")"
if [ -z "${JIELI_TOOLCHAIN:-}" ] && [ -x "$HOME/.jieli/toolchain/pi32v2/bin/clang" ]; then
  export JIELI_TOOLCHAIN="$HOME/.jieli/toolchain"
fi

# Ensure each FM-1 uses its unique SPI flash UID (plat_chip_uid) for its Wi-Fi MAC
# BEFORE checking stock VM record 102 at 0x0E9000 (which can hold identical factory BT
# MAC addresses across multiple FM-1 units, causing router WPA2/DHCP collisions).
python3 - <<'PY'
from pathlib import Path
p = Path("base/device/wifi_own.c")
if p.exists():
    s = p.read_text()
    old = """        if (!wifi_sta_get_mac(have_vm ? vm : 0, m)) {
            const uint8_t *u = plat_chip_uid();
            unsigned i = 1;
            while (u && i < 16u && u[i] == u[0])
                i++;
            if (u && i < 16u) {
                for (i = 0; i < 6u; i++)
                    m[i] = (uint8_t)(u[i] ^ u[i + 6u] ^ (i < 4u ? u[i + 12u] : 0));
                m[0] = (uint8_t)((m[0] & 0xFCu) | 0x02u);
            }
        }"""
    new = """        /* Prefer unique SPI flash UID over stock 0x0E9000 VM MAC (avoids multi-FM-1 DHCP collisions) */
        {
            const uint8_t *u = plat_chip_uid();
            unsigned i = 1;
            while (u && i < 16u && u[i] == u[0])
                i++;
            if (u && i < 16u) {
                for (i = 0; i < 6u; i++)
                    m[i] = (uint8_t)(u[i] ^ u[i + 6u] ^ (i < 4u ? u[i + 12u] : 0));
                m[0] = (uint8_t)((m[0] & 0xFCu) | 0x02u);
            } else {
                (void)wifi_sta_get_mac(have_vm ? vm : 0, m);
            }
        }"""
    if old in s:
        p.write_text(s.replace(old, new, 1))
        print("build.sh: patched base/device/wifi_own.c own_mac() -> unique plat_chip_uid() MAC first")
PY

exec python3 base/tools/build.py app "$@"
