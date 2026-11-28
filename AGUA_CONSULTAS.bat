@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "agua_consultas.ps1"
pause
