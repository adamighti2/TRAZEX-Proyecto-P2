# Nota de lectura preliminar — agua metropolitana

**Alcance:** síntesis de la documentación técnica oficial del repositorio y del registro de revisiones de v3. El Word completo no pudo recuperarse; falta leerlo, verificar su autoría, título exacto, resultados e identificar el avance frente al manuscrito efectivamente revisado en el primer parcial. No es aún la referencia APA definitiva.

[Manuscrito v3 solicitado](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/paper/ijcopi/dw_agua_IJCOPI_v3_grafo.docx) · [registro de revisiones](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/paper/ijcopi/README.md) · [documentación del almacén](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/warehouse_ampliado/README.md).

## Problema, datos, método y resultados documentados

El proyecto integra información hídrica de la zona metropolitana para facilitar el análisis territorial de fuentes heterogéneas. Conserva el almacén original de volumen facturado de la CDMX e incorpora fuentes de otros municipios, acuíferos, sequía y calidad del agua. La metodología publicada usa ETL verificable, un almacén PostgreSQL, consultas SQL exportadas a JSON y un grafo RDF con mapeo R2RML. El README oficial reporta 63 municipios, 62 archivos verificados, 2.79 millones de filas, 45 tablas y 91,230 tripletas. Son cifras de la versión oficial, no resultados de nuestra instalación. La ampliación de la versión de conferencia agrega cobertura metropolitana, enlaces territoriales y una interfaz de tres listas de volúmenes atípicos. El volumen facturado no equivale a consumo medido; los periodos y denominadores no son uniformes.

## Dos propuestas propias

1. **Comparabilidad temporal y de denominadores.** Limitación: las tasas publicadas proceden de periodos, poblaciones y soportes espaciales diferentes. Cambio: agregar una vista de metadatos por indicador que incluya fuente, periodo observado, denominador, unidad, cobertura y método; impedir comparaciones directas cuando los metadatos no sean compatibles. Comprobación: probar pares de indicadores con metadatos equivalentes y no equivalentes; verificar que los primeros sean comparables y que los segundos emitan una advertencia o se excluyan sin perder los valores originales.
2. **Sensibilidad espacial de enlaces aproximados.** Limitación: la documentación describe cruces por proximidad y votos de puntos entre unidades SACMEX y colonias CONAPO; los soportes no son idénticos. Cambio: conservar distancia, método y margen de votos de cada enlace y exponer una capa de incertidumbre, además de ejecutar escenarios alternativos de distancia y mayoría. Comprobación: comparar cobertura, estabilidad del enlace y cambios de las tasas bajo varios umbrales; registrar discrepancias y no presentar una asignación aproximada como coincidencia exacta. Validar una muestra con fuentes geográficas independientes si están disponibles.

Estas mejoras no requieren implementar un nuevo sistema en la entrega: la guía solicita plantear limitación, cambio y comprobación. Ambas son propuestas, no funcionalidades ejecutadas.
