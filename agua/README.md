# Agua CDMX — montaje local

Proyecto original: https://github.com/gabrielhuav/Data_Warehouse_IJCOPI
Versión publicada por el autor: https://gabrielhuav.github.io/Data_Warehouse_IJCOPI/ijcopi/mapa-zm.html
Fork propio: https://github.com/adamighti2/Data_Warehouse_IJCOPI (verificado). Publicación propia comprobada en navegador: https://adamighti2.github.io/Data_Warehouse_IJCOPI/ijcopi/mapa-zm.html. El sitio de origen no se presenta como publicación propia.

1. Crear el fork de la versión indicada por el profesor y habilitar GitHub Pages según su workflow. Verificar la URL que muestre GitHub.
2. Clonar el fork en una ruta corta, por ejemplo C:\agua. Abrir Docker Desktop y PowerShell en la raíz del clon. Se requiere Python 3.10, acceso a las fuentes y espacio suficiente.
3. Ejecutar:

```powershell
docker compose -f warehouse/compose.yml up -d --build
py -3.10 -m venv warehouse_ampliado/.venv
warehouse_ampliado/.venv/Scripts/python -m pip install -r warehouse_ampliado/requirements.txt
warehouse_ampliado/.venv/Scripts/python -I warehouse_ampliado/etl/descargar.py
warehouse_ampliado/.venv/Scripts/python -I warehouse_ampliado/etl/ejecutar.py
warehouse_ampliado/.venv/Scripts/python -I warehouse_ampliado/verificacion/verificar_ampliado.py
```

La descarga del autor requiere aproximadamente 1.9 GB de fuentes externas. Base data_warehouse, contenedor data_warehouse_cdmx, puerto 5433. La página estática consume JSON exportados, no consulta PostgreSQL en vivo. Si un paso falla, conservar el error original.
4. Volver a TRAZEX y ejecutar AGUA_CONSULTAS.bat para guardar CSV de la propia base. Comparar con los resultados de referencia de [consultas.md](consultas.md). No se han ejecutado estas instrucciones aquí.

Fuentes: [README oficial](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/README.md) y [reconstrucción](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/warehouse_ampliado/README.md).

## Incidencia observada en el montaje (27/11/2026)

El almacén original arrancó mediante Docker Compose y PostgreSQL listó seis tablas: dim_indice_des, dim_tiempo, dim_ubicacion, dim_ubicacion_adyacencia, fact_clima y fact_consumo_agua. El lanzador `py` no estaba disponible en Windows. Se intentó ejecutar el ETL dentro de Docker con Python 3.10. La descarga validó varias fuentes pero rechazó B5, B9d1 y B9d2 por diferencias de tamaño, MD5 y SHA-256 respecto al manifiesto; la descarga quedó sin avance visible en B11. No se cambiaron hashes ni se aceptaron datos diferentes. Se detuvo el descargador y se intentó restaurar el corpus preservado de la distribución actual. Inicialmente el contenedor `agua-restauracion` no apareció en `docker ps -a` y `docker logs` devolvió `No such container: agua-restauracion`. Posteriormente el estudiante confirmó el envío del comando y Docker devolvió un identificador de contenedor; la primera consulta de logs no mostró salida. La restauración y ejecución ampliada siguen pendientes de comprobación. La publicación estática del fork sí se comprobó en navegador. Los resultados exportados por el autor no se confunden con resultados locales.
