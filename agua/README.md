# Agua CDMX — montaje local

Proyecto original: https://github.com/gabrielhuav/Data_Warehouse_IJCOPI
Versión publicada por el autor: https://gabrielhuav.github.io/Data_Warehouse_IJCOPI/ijcopi/mapa-zm.html
Fork propio: https://github.com/adamighti2/Data_Warehouse_IJCOPI (verificado). Publicación propia comprobada en navegador: https://adamighti2.github.io/Data_Warehouse_IJCOPI/ijcopi/mapa-zm.html. La publicación utiliza el código y las exportaciones del proyecto original, a través del fork.

1. Crear el fork de la versión indicada por el profesor y habilitar GitHub Pages según su workflow. Verificar la URL que muestre GitHub.
2. Clonar el fork en una ruta corta, por ejemplo C:\agua. Abrir Docker Desktop y PowerShell en la raíz del clon. Para el procedimiento oficial se requiere Python 3.10, acceso a las fuentes y espacio suficiente. La variante mediante Docker, utilizada en la ejecución local, se describe más abajo.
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
4. Volver a TRAZEX y ejecutar AGUA_CONSULTAS.bat para guardar CSV de la propia base. Comparar con los resultados de referencia de [consultas.md](consultas.md). La ejecución se realizó mediante la variante Docker descrita a continuación.

Fuentes: [README oficial](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/README.md) y [reconstrucción](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/warehouse_ampliado/README.md).

## Incidencia observada en el montaje (27/11/2026)

El almacén original arrancó mediante Docker Compose y PostgreSQL listó seis tablas: dim_indice_des, dim_tiempo, dim_ubicacion, dim_ubicacion_adyacencia, fact_clima y fact_consumo_agua. El lanzador `py` no estaba disponible en Windows. Se intentó ejecutar el ETL dentro de Docker con Python 3.10. La descarga validó varias fuentes pero rechazó B5, B9d1 y B9d2 por diferencias de tamaño, MD5 y SHA-256 respecto al manifiesto; la descarga quedó sin avance visible en B11. No se cambiaron hashes ni se aceptaron datos diferentes. Se detuvo el descargador y se intentó restaurar el corpus preservado de la distribución actual. Inicialmente el contenedor `agua-restauracion` no apareció en `docker ps -a` y `docker logs` devolvió `No such container: agua-restauracion`. Al confirmar la ejecución del comando, Docker devolvió el identificador del contenedor y comenzó la restauración. La restauración desde el corpus y la instalación de dependencias finalizaron; el ETL cargó las etapas hasta economía. En clima falló con `ImportError: libexpat.so.1: cannot open shared object file: No such file or directory`. Se guardó el contenedor como imagen y se instaló `libexpat1`; se retomaron clima, subsidencia, vulnerabilidad, geometría y vecindad sin repetir los pasos previos. El ETL terminó con `almacen ampliado listo`. Las tres consultas devolvieron 27531, 133 y 326 filas, respectivamente, coincidentes con los conteos de referencia. [Evidencias](evidencias/README.md). La publicación estática del fork se comprobó en navegador ([captura del mapa](../evidencias/mapa_agua.png)). La [captura de la carga finalizada](../evidencias/carga_agua_completada.png) muestra las cinco etapas recuperadas y el mensaje de conclusión. Los resultados exportados por el autor no se confunden con resultados locales.

## Variante reproducida en Windows sin Python local

Desde la raíz descomprimida del fork (Docker Desktop activo), tras levantar PostgreSQL:

```powershell
docker run -d --name agua-restauracion --network warehouse_default -v "$($PWD.Path):/work" -w /work -e "DW_DSN=postgresql://postgres:postgres@data_warehouse_cdmx:5432/data_warehouse" -e "DIR_DATOS_CRUDOS=/work/tmp/corpus_restaurado/warehouse_ampliado/datos_crudos" python:3.10-slim sh -c "python -u corpus/scripts/preparar_corpus.py --restore-to tmp/corpus_restaurado && python -u warehouse_ampliado/etl/descargar.py && pip install -r warehouse_ampliado/requirements.txt && python -u warehouse_ampliado/etl/ejecutar.py"
docker logs -f agua-restauracion
```

En nuestra ejecución falló clima. Solo después de ese fallo concreto se aplicó:

```powershell
docker commit agua-restauracion agua-python-local
docker run -d --name agua-continuacion --network warehouse_default --volumes-from agua-restauracion -w /work agua-python-local sh -c "apt-get update && apt-get install -y libexpat1 && python -u warehouse_ampliado/etl/ejecutar.py --pasos clima subsidencia vulnerabilidad geometria vecindad"
docker logs -f agua-continuacion
```

Los comandos corresponden a nuestra instalación con los nombres indicados; no repetir sobre una base ya cargada. Se recomienda instalar libexpat1 antes de iniciar el ETL en una futura reconstrucción limpia. El verificador global del almacén y las 15 exportaciones no se ejecutaron localmente.
