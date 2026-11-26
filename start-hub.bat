@echo off
title Homeland Dashboards Hub - localhost:6194
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1" -Port 6194
pause
