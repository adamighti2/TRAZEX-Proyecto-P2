@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "comprobar.ps1"
pause
