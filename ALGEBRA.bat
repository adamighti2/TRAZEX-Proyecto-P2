@echo off
cd /d "%~dp0"
if not exist evidencias mkdir evidencias
docker compose exec -T db psql -U trazex_admin -d trazex -f /algebra.sql > evidencias\algebra.txt 2>&1
if errorlevel 1 echo La consulta fallo; revisa el archivo de evidencia.
type evidencias\algebra.txt
pause
