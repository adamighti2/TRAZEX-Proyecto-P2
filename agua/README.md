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
