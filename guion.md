# Guion de exposición (13 minutos)

Presentación: [presentacion.html](presentacion.html). Descargar el archivo o el ZIP del repositorio y abrirlo en el navegador. Flechas para avanzar; botón Notas para ver el guion. Agua ampliada reconstruida y las tres consultas locales verificadas por conteo.

## TRAZEX · 0:00–0:40 — TRAZEX
Explicar el problema y alcance. La interfaz demuestra registro de clientes; no es un producto comercial completo.

## TRAZEX · 0:40–2:20 — Registro real en PostgreSQL
Mostrar el cliente ya registrado y realizar un registro nuevo con RFC distinto si hay tiempo; consultar exactamente ese RFC en PostgreSQL. No volver a registrar el RFC existente.

## TRAZEX · 2:20–3:30 — Modelo e integridad
Abrir el diagrama completo, señalar cliente y teléfono. Explicar la transacción de registro; las demás reglas avanzadas no están implementadas íntegramente.

## TRAZEX · 3:30–4:50 — Una decisión de normalización
C es código del tipo; N nombre, G categoría; R régimen, D dirección, V versión. Explicar que U es ilustrativa y FNBC depende de las DF declaradas, no de observar filas.

## TRAZEX · 4:50–6:00 — Álgebra y SQL: mismo resultado
Mostrar grupo cargado y consulta 7; C y O son vistas de muestra de las tablas reales. La traducción automática alteró visualmente el estado. Los requisitos adicionales de la práctica independiente vencen el 2 de diciembre.

## AGUA CDMX · 6:00–7:15 — Almacén territorial de agua
Abrir el sitio propio y elegir un indicador. Los datos estáticos son exportaciones SQL, no una conexión en vivo con PostgreSQL.

## AGUA CDMX · 7:15–8:00 — Montaje local: alcance comprobado
Mostrar Docker y la base local. Explicar recuperación desde corpus preservado, fallo de libexpat1 y continuación de las cinco etapas. Mostrar los resultados locales.

## AGUA CDMX · 8:00–9:00 — 09 · Sequía por municipio y fecha
Identificar las claves de reunión id_tiempo, id_categoria y cve_mun. Mostrar 27,531 filas locales y su coincidencia con el conteo de referencia.

## AGUA CDMX · 9:00–10:00 — 10 · Calidad del agua
Mencionar que IS NOT NULL pertenece a SQL/álgebra extendida. No asegurar que RelaX lo ejecute sin adaptación.

## AGUA CDMX · 10:00–11:00 — 14 · Vecindad municipal
Ejemplo comprobado: Azcapotzalco–Gustavo A. Madero, 4.44 km. 326 pares dirigidos no equivalen a 326 fronteras únicas.

## MANUSCRITO · 11:00–12:00 — Facturación no es consumo físico
Citar las secciones 5.3 y 5.5–5.8 del manuscrito. No afirmar detección real de fugas. La comparación con el primer parcial se basa en lo declarado por el artículo.

## MANUSCRITO · 12:00–13:00 — Dos mejoras comprobables
Cerrar con dos mejoras concretas: la primera surge de la incidencia de montaje; la segunda evita confundir facturación con demanda. Mostrar el README si se solicitan evidencias.
