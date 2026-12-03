param([string]$Container = "data_warehouse_cdmx")
$ErrorActionPreference = 'Stop'
$dest = Join-Path $PSScriptRoot 'agua-datos'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
docker start $Container | Out-Null
if ($LASTEXITCODE -ne 0) { throw "No se encontro el contenedor de Agua: $Container" }
$ready = $false
for ($i=0; $i -lt 60; $i++) {
    docker exec $Container pg_isready -U postgres -d data_warehouse | Out-Null
    if ($LASTEXITCODE -eq 0) { $ready = $true; break }
    Start-Sleep -Seconds 1
}
if (-not $ready) { throw "PostgreSQL no esta listo" }
$queries = [ordered]@{
    dim_municipio = "SELECT cve_mun,nom_mun,nom_ent,en_zm_ciudad_mexico FROM dim_municipio ORDER BY cve_mun"
    dim_tiempo = "SELECT id_tiempo,fecha FROM dim_tiempo ORDER BY id_tiempo"
    dim_categoria_sequia = "SELECT id_categoria,severidad FROM dim_categoria_sequia ORDER BY id_categoria"
    fact_sequia_municipio = "SELECT s.cve_mun,s.id_tiempo,s.id_categoria FROM fact_sequia_municipio s JOIN dim_municipio m USING(cve_mun) WHERE m.en_zm_ciudad_mexico ORDER BY s.cve_mun,s.id_tiempo"
    dim_sitio_calidad = "SELECT s.id_sitio,s.clave_sitio,s.tipo_agua,s.nombre,s.municipio,s.latitud,s.longitud,s.periodo,s.semaforo,s.contaminantes,s.cve_mun FROM dim_sitio_calidad s JOIN dim_municipio m USING(cve_mun) WHERE m.en_zm_ciudad_mexico ORDER BY s.id_sitio"
    puente_municipio_vecino = "SELECT cve_mun,cve_vecino,frontera_km FROM puente_municipio_vecino ORDER BY cve_mun,cve_vecino"
}
foreach ($entry in $queries.GetEnumerator()) {
    $name = $entry.Key
    $tmp = "/tmp/practica68_$name.csv"
    docker exec $Container psql -v ON_ERROR_STOP=1 -U postgres -d data_warehouse -c "\copy ($($entry.Value)) TO '$tmp' WITH CSV HEADER"
    if ($LASTEXITCODE -ne 0) { throw "Fallo exportando $name" }
    docker cp "${Container}:$tmp" (Join-Path $dest "$name.csv")
    if ($LASTEXITCODE -ne 0) { throw "Fallo copiando $name" }
    docker exec $Container rm -f $tmp
}
Get-ChildItem $dest -Filter '*.csv' | Get-FileHash -Algorithm SHA256 | ForEach-Object { "$($_.Hash.ToLower())  $([System.IO.Path]::GetFileName($_.Path))" } | Set-Content -Encoding ascii (Join-Path $dest 'SHA256SUMS.txt')
Write-Host "Exportacion terminada. Datos: $dest"
