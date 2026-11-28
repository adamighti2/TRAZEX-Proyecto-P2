$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) { throw 'Instala Docker Desktop y vuelve a abrir este archivo.' }
docker info --format '{{.ServerVersion}}'
if ($LASTEXITCODE -ne 0) { throw 'Abre Docker Desktop y espera a que el motor este iniciado.' }
if (-not (Test-Path .env)) {
  @("TRAZEX_DB_PASSWORD=$([guid]::NewGuid().ToString('N'))", "TRAZEX_APP_PASSWORD=$([guid]::NewGuid().ToString('N'))") | Set-Content -Encoding ascii .env
}
docker compose up -d --build --wait
if ($LASTEXITCODE -ne 0) { docker compose logs --tail 40; throw 'No se pudo iniciar TRAZEX. Conserva el mensaje de error.' }
docker compose ps
Start-Process 'http://localhost:8000'
Write-Host 'Registra un cliente ficticio y abre COMPROBAR.bat para guardar la evidencia.'
