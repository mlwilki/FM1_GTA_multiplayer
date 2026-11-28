@echo off
title FM1_GTA Multiplayer — LAN Relay Server
cd /d "%~dp0\.."
powershell -ExecutionPolicy Bypass -File "%~dp0install-windows.ps1"
pause
