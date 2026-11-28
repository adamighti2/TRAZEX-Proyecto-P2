# Análisis del manuscrito extendido — Agua CDMX

## Referencia APA 7

Hurtado Avilés, G., Velázquez Arrieta, E. U., Pulido Morales, O. F., García López, E., Hernández Martínez, C. A., & Zagal Flores, R. E. (2026). *Territorial information retrieval from heterogeneous open data: Extending a water data warehouse from Mexico City to its metropolitan area* [Manuscrito en preparación para publicación]. Escuela Superior de Cómputo, Instituto Politécnico Nacional. https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/paper/ijcopi/dw_agua_IJCOPI_v3_grafo.docx

Se cita la versión v3 disponible en noviembre de 2026, no un artículo publicado: la plantilla contiene años discordantes (2026 en portada y 2027 en encabezados), campos de recepción/aceptación vacíos y ningún DOI propio asignado. No se inventan volumen definitivo, paginación editorial ni DOI.

## Problema, datos y método

La información pública sobre el agua está dispersa en formatos heterogéneos y es difícil de consultar territorialmente. El trabajo integra datos abiertos en PostgreSQL mediante extracción, transformación y carga (ETL), con un esquema estrella y dimensiones compartidas de tiempo, ubicación e índice de desarrollo. El núcleo reúne facturación SACMEX de enero a junio de 2019 y clima diario de Open-Meteo. De 71,102 registros de origen se conservaron 70,886; los 216 excluidos carecían de etiquetas territoriales válidas. Las 1,553 ubicaciones corresponden a pares alcaldía-colonia; el grano de los hechos de agua es manzana-periodo, no una colonia por fila.

La arquitectura añade una proyección declarativa R2RML a RDF para consultar relaciones territoriales mediante SPARQL, y una web estática que lee exportaciones JSON/GeoJSON generadas desde SQL. La ampliación incorpora fuentes de CONAGUA, INEGI, CONAPO, SACMEX y otras instituciones, conservando las tablas de hechos originales. La figura 2 (p. 5) documenta la procedencia; la figura 4 (p. 11) muestra el mapa metropolitano y las conexiones territoriales.

## Resultados principales

- La ampliación integra 62 archivos verificados, 45 tablas, aproximadamente 2.79 millones de filas y 63 municipios. El grafo metropolitano contiene 91,230 tripletas. Se publican 15 resultados de consultas SQL comprobados contra las exportaciones (secciones 5.7–5.8).
- El volumen doméstico facturado equivale a 47.3 litros por habitante al día, aproximadamente el 38 % de los 123 litros de consumo reportados por un estudio independiente. Benito Juárez lidera por habitante (126.5), mientras Cuauhtémoc encabeza el volumen total de todos los usos. No se deduce que el 62 % restante sean registros faltantes ni que facturación equivalga a consumo físico (tabla 4, pp. 8–9).
- Entre los 47 municipios añadidos, 24 no reportan volumen y 7 quedan fuera de la banda de plausibilidad; solo 16 pasan ese filtro. Las colonias con facturación inferior a 10 L/hab/día tienen 4.15 reportes de falta de agua por mil habitantes frente a 4.93 en las demás (sección 5.7). Un valor bajo no demuestra una demanda baja.
- En simulación, la puntuación original de atipicidad detecta 82 % de picos y 2 % de caídas; la variante logarítmica detecta 71 % y 92 %, respectivamente. La figura 3 y la tabla 6 muestran esta asimetría. En datos reales el logaritmo tampoco resuelve por sí solo el sesgo: cambia la dirección de la lista, por lo que la versión extendida separa excesos, déficits y ceros. Ningún resultado valida detección real de fugas (secciones 5.4–5.6).

## Avance respecto a la versión de congreso

Según la introducción de v3, frente a ICOKG 2026 se añaden la caracterización de la base de facturación, indicadores por habitante y comparación censal, análisis de sensibilidad de anomalías y su contraste con la distribución real, así como la ampliación metropolitana y su grafo con polígonos oficiales. La vecindad original era proximidad de centroides; la extensión usa contacto de polígonos para colonias y una relación documentada de frontera compartida para municipios. Esta comparación se basa en lo que el manuscrito declara sobre la versión anterior; no se afirma haber cotejado una entrega personal del primer parcial.

## Propuesta 1 — Reconstrucción reproducible con recuperación automática desde el corpus

**Limitación observada:** las fuentes externas pueden actualizarse o desaparecer aunque los hashes del manifiesto permitan detectar el cambio (discusión y §7.2). En nuestro montaje, la fuente B5 de DENUE devolvió 48,157,585 bytes en lugar de los 45,439,249 esperados, con MD5 y SHA-256 distintos. El verificador correctamente rechazó esa versión. Se trata de un incidente de reproducción, no de una prueba de que los datos nuevos sean incorrectos.

**Cambio propuesto:** integrar al flujo de reconstrucción habitual la recuperación automática desde el corpus preservado que ya distribuye el proyecto (65 archivos lógicos, catálogo completo, incluyendo los 62 insumos de la ampliación). Actualmente el comando de descarga consulta fuentes externas antes de recurrir a la restauración separada. Proponer un modo de reconstrucción histórica que priorice el corpus verificado, restaure en un directorio de trabajo aislado y use sus archivos originales, sin sustituir hashes ni aceptar versiones distintas; reservar la descarga de nuevas versiones para un flujo explícito de actualización. Incorporar un diagnóstico previo de espacio y disponibilidad.

**Comprobación:** en dos entornos limpios, simular indisponibilidad del enlace original y una versión cambiada; comprobar que el flujo recupera automáticamente el archivo con el hash esperado desde el corpus local, incluso sin acceso a los portales, o se detiene con diagnóstico inequívoco. Verificar las 15 exportaciones SQL byte a byte, las cardinalidades y la trazabilidad frente al manifiesto histórico. Registrar qué fuentes no pueden preservarse por licencia. La propuesta automatiza el uso del mecanismo de preservación existente, no propone volver a crear el corpus. Fuente técnica: https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/corpus/README.md.

## Propuesta 2 — Validación territorial de las alertas de déficit con evidencia independiente

**Limitación observada:** los indicadores representan facturación, no lectura física; no se identifica por fila el mecanismo de facturación. Las perturbaciones sintéticas no demuestran detección de incidentes reales y los reportes de ciudadanos tienen sesgos de cobertura (§3.4, §5.4–5.7 y §7.2).

**Cambio propuesto:** solicitar datos anonimizados por territorio y periodo sobre cobertura de medidores, método de facturación e interrupciones confirmadas, junto con sus denominadores. Añadir una tabla de hechos de incidentes verificados y atributos de procedencia y calidad, conservando las tres listas de excesos, déficits y ceros. Evaluar las alertas de déficit como prioridades de inspección, nunca como diagnóstico automático; distinguir ausencia de datos de cero observado.

**Comprobación:** usar periodos y territorios de validación no utilizados para ajustar el método; comparar a igual presupuesto de alertas las listas existentes con la versión contextualizada. Medir precisión, recall y AP por tipo de evento, cobertura y territorio; informar incertidumbre y falsos negativos. Solo si se obtienen etiquetas independientes y suficientes podrá hablarse de desempeño ante incidentes reales. No se atribuirá a las alertas capacidad de detectar fugas sin evidencia.

## Síntesis para exposición (2 minutos)

El artículo convierte información pública heterogénea en un almacén dimensional consultable y un grafo territorial. Su ampliación abarca 63 municipios y casi 2.8 millones de filas. El resultado central es que los volúmenes facturados no pueden interpretarse directamente como consumo medido: la cifra doméstica de 47.3 litros por persona al día representa alrededor del 38 % de una estimación independiente. Las anomalías deben interpretarse como señales para investigar. Propongo integrar la recuperación automática del corpus preservado al montaje habitual, porque en nuestro intento una versión de DENUE ya no coincide con el manifiesto; y validar las alertas con datos de medición e incidentes independientes, comprobando su precisión y sensibilidad fuera de la muestra de ajuste.

Fuente analizada: manuscrito v3 completo de 15 páginas, facilitado para la entrega. Cifras del artículo, no resultados de una reconstrucción local propia. Las mejoras son propuestas, no implementaciones realizadas.
