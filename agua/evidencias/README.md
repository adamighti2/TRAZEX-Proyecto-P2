# Evidencia de ejecución local — 27/11/2026

El almacén ampliado finalizó con el mensaje `almacen ampliado listo` tras recuperar el corpus preservado e instalar libexpat1. Se ejecutó AGUA_CONSULTAS.bat después de concluir la carga. Los archivos son los CSV originales generados por la ejecución local; se conservaron sin modificación. [Captura de la carga concluida](../../evidencias/carga_agua_completada.png) · [captura del mapa](../../evidencias/mapa_agua.png).

| Consulta | Filas locales | Referencia del autor | CSV |
|---|---:|---:|---|
| 09 sequía | 27531 | 27531 | [CSV](09_sequia_zm.csv) |
| 10 calidad | 133 | 133 | [CSV](10_calidad_zm.csv) |
| 14 vecinos | 326 | 326 | [CSV](14_vecinos_municipio.csv) |

Se verificó el número de filas, encabezados, número de columnas constante y ausencia de filas idénticas duplicadas. Las muestras de calidad y vecindad coinciden en identificadores y valores con las muestras publicadas (salvo codificación de acentos); en sequía, la primera fila es 09002, 2003-01-31, 0. No se declara equivalencia byte a byte con el JSON del autor ni se ha ejecutado el verificador integral de las 15 exportaciones. Windows PowerShell interpretó incorrectamente algunos caracteres UTF-8 del proceso nativo; se conservan los CSV originales sin corregirlos silenciosamente.

SHA-256 de los archivos originales:
- 09: 0077c6dda0b30f83e42fef21f0b6fc1ffdb4008e7f86e35617d801b80ce2197f
- 10: 0468ac79c4d1c8493076da5d7dcaccadd8da9c87784b2ad49b10aba5bdc41794
- 14: 67c292a5b6d71c32b2705c962ee6736b1fb10c2b9dd5d8c58eeebbbd3f66abd9

La consulta 14 arrojó cero filas durante la carga parcial, antes de que se completara vecindad; tras finalizar las cinco etapas restantes arrojó 326. Los CSV aquí conservados corresponden a la segunda ejecución, no a la inicial.
