$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
New-Item -ItemType Directory -Force agua/evidencias | Out-Null
foreach ($f in Get-ChildItem agua/consultas/*.sql) {
  docker cp $f.FullName "data_warehouse_cdmx:/tmp/$($f.Name)"
  if ($LASTEXITCODE -ne 0) { throw "No se pudo copiar $($f.Name)" }
  $csv = docker exec data_warehouse_cdmx psql -X -q --csv -v ON_ERROR_STOP=1 -U postgres -d data_warehouse -f "/tmp/$($f.Name)"
  if ($LASTEXITCODE -ne 0) { throw "Fallo SQL: $($f.Name)" }
  $csv | Set-Content -Encoding UTF8 "agua/evidencias/$($f.BaseName).csv"
  Write-Host "$($f.Name): $(@($csv | ConvertFrom-Csv).Count) filas"
}
