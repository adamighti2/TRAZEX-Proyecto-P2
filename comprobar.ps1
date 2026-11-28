$ErrorActionPreference = 'Continue'
Set-Location $PSScriptRoot
New-Item -ItemType Directory -Force evidencias | Out-Null
$rfc = (Read-Host 'RFC exacto del cliente que registraste desde la web').Trim().ToUpperInvariant()
if ($rfc -notmatch '^[A-Z]{3,4}[0-9]{6}[A-Z0-9]{3}$') { throw 'RFC de demostracion no valido' }
$consulta = "SELECT id_cliente,rfc,razon_social,correo FROM trazex.cliente WHERE rfc='$rfc';"
$log = docker compose exec -T db psql -U trazex_admin -d trazex -v ON_ERROR_STOP=1 -c $consulta 2>&1
$code = $LASTEXITCODE
@("Consulta ejecutada: $consulta", ($log | Out-String)) | Set-Content -Encoding UTF8 evidencias/registro.txt
$log
if ($code -ne 0) { throw 'La consulta fallo. Revisa evidencias/registro.txt.' }
$found = docker compose exec -T db psql -U trazex_admin -d trazex -At -v ON_ERROR_STOP=1 -c "SELECT count(*) FROM trazex.cliente WHERE rfc='$rfc';"
if ($LASTEXITCODE -ne 0 -or "$found".Trim() -ne '1') { throw 'El registro no existe.' }
$tests = docker compose exec -T db psql -U trazex_admin -d trazex -f /pruebas.sql 2>&1
$code = $LASTEXITCODE
$tests | Set-Content -Encoding UTF8 evidencias/pruebas.txt
$tests
if ($code -ne 0) { throw 'Las pruebas fallaron. Revisa evidencias/pruebas.txt.' }
Write-Host 'Confirma los datos del SELECT con el formulario. Guarda tambien una captura del navegador.'
