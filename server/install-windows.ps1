# SPDX-License-Identifier: GPL-3.0-only
# FM1_GTA Multiplayer — Windows LAN Relay Installer & Launcher (PowerShell)
# Usage:
#   1-Line Quick Install (Downloads repo, configures firewall, and starts server):
#     irm https://raw.githubusercontent.com/mlwilki/FM1_GTA_multiplayer/main/server/install-windows.ps1 | iex
#   Or from cloned repo / unzipped release:
#     powershell -ExecutionPolicy Bypass -File server\install-windows.ps1

param(
    [int]$Port = 8080,
    [int]$UdpPort = 18700,
    [switch]$FirewallOnly
)

$ErrorActionPreference = "Stop"

Write-Host "=== FM1_GTA Multiplayer — Windows LAN Relay Setup ===" -ForegroundColor Cyan

# 0. Locate existing repo or automatically download ZIP
function Get-RepoDir {
    if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot "relay.mjs"))) {
        return (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
    }
    if (Test-Path ".\server\relay.mjs") {
        return (Resolve-Path ".").Path
    }
    if (Test-Path "..\server\relay.mjs") {
        return (Resolve-Path "..").Path
    }

    $target = Join-Path $HOME "FM1_GTA_multiplayer"
    Write-Host "[*] Repository files not found locally. Downloading to $target..." -ForegroundColor Cyan
    if (-not (Test-Path $target)) { New-Item -ItemType Directory -Path $target -Force | Out-Null }

    $zipPath = Join-Path $env:TEMP "fm1_gta_main.zip"
    $extractPath = Join-Path $env:TEMP "fm1_gta_extract"
    Invoke-WebRequest -Uri "https://github.com/mlwilki/FM1_GTA_multiplayer/archive/refs/heads/main.zip" -OutFile $zipPath -UseBasicParsing
    Expand-Archive -Path $zipPath -DestinationPath $extractPath -Force
    Copy-Item -Path (Join-Path $extractPath "FM1_GTA_multiplayer-main\*") -Destination $target -Recurse -Force
    Remove-Item $zipPath, $extractPath -Recurse -Force -ErrorAction SilentlyContinue
    return $target
}

$RepoDir = Get-RepoDir

# 1. Verify or install Node.js LTS
function Test-Node18 {
    $cmd = Get-Command node -ErrorAction SilentlyContinue
    if (-not $cmd) { return $false }
    $ver = (& node -v).TrimStart('v').Split('.')[0]
    return ([int]$ver -ge 18)
}

if (-not (Test-Node18)) {
    Write-Host "[!] Node.js 18+ not found." -ForegroundColor Yellow
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-Host "[*] Installing Node.js LTS via winget..." -ForegroundColor Cyan
        winget install --id OpenJS.NodeJS.LTS -e --accept-package-agreements --accept-source-agreements
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
    }
    if (-not (Test-Node18)) {
        Write-Host "[!] Please install Node.js LTS from https://nodejs.org, reopen PowerShell, and re-run this script." -ForegroundColor Red
        exit 1
    }
}
Write-Host "[OK] Node.js $(& node -v) detected." -ForegroundColor Green

# 2. Add Windows Defender Firewall rules (when running elevated as Administrator)
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if ($isAdmin) {
    Write-Host "[*] Ensuring Windows Firewall allows LAN TCP $Port and UDP $UdpPort..." -ForegroundColor Cyan
    if (-not (Get-NetFirewallRule -DisplayName "FM1_GTA Relay HTTP/WS" -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -DisplayName "FM1_GTA Relay HTTP/WS" -Direction Inbound -Protocol TCP -LocalPort $Port -Profile Private -Action Allow | Out-Null
    }
    if (-not (Get-NetFirewallRule -DisplayName "FM1_GTA Relay UDP" -ErrorAction SilentlyContinue)) {
        New-NetFirewallRule -DisplayName "FM1_GTA Relay UDP" -Direction Inbound -Protocol UDP -LocalPort $UdpPort -Profile Private -Action Allow | Out-Null
    }
    Write-Host "[OK] Windows Firewall rules ready." -ForegroundColor Green
} else {
    Write-Host "[i] Not running as Administrator — skipping automatic Firewall rule setup." -ForegroundColor Yellow
    Write-Host "    If FM-1s or phones cannot connect, click 'Allow access' on the Windows Firewall prompt," -ForegroundColor DarkGray
    Write-Host "    or run once in an Administrator PowerShell: .\server\install-windows.ps1 -FirewallOnly" -ForegroundColor DarkGray
}

if ($FirewallOnly) { exit 0 }

# 3. Start the zero-dependency Node.js LAN relay
$env:PORT = "$Port"
$env:UDP_PORT = "$UdpPort"
Write-Host "[*] Starting FM1_GTA Multiplayer Relay..." -ForegroundColor Cyan
Set-Location $RepoDir
& node (Join-Path $RepoDir "server\relay.mjs")
