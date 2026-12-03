# Muestra de Agua

Ejecutar `exportar-agua.ps1` en Windows contra el contenedor poblado de Agua de la práctica anterior. Se exportan únicamente las seis relaciones y columnas necesarias para reproducir las consultas 09, 10 y 14. La sequía y la calidad se limitan a municipios metropolitanos porque sus consultas originales ya aplican ese filtro; se conserva toda la tabla de vecindad. No se reconstruyen los datos a partir de los resultados ni se modifican las tablas originales.

La muestra no sustituye el almacén original completo; su procedencia es la base PostgreSQL reconstruida localmente descrita en [agua/README.md](../../agua/README.md). Se debe versionar junto con SHA256SUMS.txt. Si falta, el contenedor informa que Agua no se ha reproducido.
