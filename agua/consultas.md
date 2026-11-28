# Tres consultas del almacén de Agua CDMX

Consultas originales 09, 10 y 14 seleccionadas de [la documentación del autor](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/warehouse_ampliado/consultas/README.md). Los alias de las expresiones representan renombramiento de las relaciones (ρ). Se omite ORDER BY del álgebra clásica, que no impone orden. La consulta 10 usa selección extendida que descarta latitud nula; la 14 renombra las dos columnas de la segunda dimensión. Los operadores principales indicados son los que se destacan en la explicación; la proyección es la raíz en los tres árboles.

Resultados de referencia: [manifiesto](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/ijcopi/datos/manifiesto.json) y exportaciones JSON del repositorio original, no evidencia de ejecución propia. Los tres conteos locales coinciden; [CSV originales y alcance de la comprobación](evidencias/README.md).

## 09_sequia_zm
¿Qué severidad de sequía se registró por municipio metropolitano y fecha?

Operador destacado: **Selección**.

[SQL original](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/warehouse_ampliado/consultas/09_sequia_zm.sql) · [JSON publicado](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/ijcopi/datos/09_sequia_zm.json) · [SQL para ejecutar](consultas/09_sequia_zm.sql)

**Álgebra relacional**
```text
π s.cve_mun, t.fecha, c.severidad (σ m.en_zm_ciudad_mexico = true (((s ⋈ s.id_tiempo=t.id_tiempo t) ⋈ s.id_categoria=c.id_categoria c) ⋈ s.cve_mun=m.cve_mun m))
```

**Árbol de operadores**
```text
π [cve_mun, fecha, severidad]
└── σ [m.en_zm_ciudad_mexico = true]
    └── ⋈ [s.cve_mun = m.cve_mun]
        ├── ⋈ [s.id_categoria = c.id_categoria]
        │   ├── ⋈ [s.id_tiempo = t.id_tiempo]
        │   │   ├── s: fact_sequia_municipio
        │   │   └── t: dim_tiempo
        │   └── c: dim_categoria_sequia
        └── m: dim_municipio
```

**Resultado de referencia:** 27531 filas. Conteo según manifiesto publicado. **Resultado local: 27531 filas**, primera fila 09002 | 2003-01-31 | 0. [CSV](evidencias/09_sequia_zm.csv).

## 10_calidad_zm
¿Qué sitios de calidad del agua de la zona metropolitana tienen latitud conocida y qué semáforo reportan?

Operador destacado: **Proyección**.

[SQL original](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/warehouse_ampliado/consultas/10_calidad_zm.sql) · [JSON publicado](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/ijcopi/datos/10_calidad_zm.json) · [SQL para ejecutar](consultas/10_calidad_zm.sql)

**Álgebra relacional**
```text
π s.id_sitio, s.clave_sitio, s.tipo_agua, s.nombre, s.municipio, s.latitud, s.longitud, s.periodo, s.semaforo, s.contaminantes (σ m.en_zm_ciudad_mexico = true ∧ s.latitud IS NOT NULL (s ⋈ s.cve_mun=m.cve_mun m))
```

**Árbol de operadores**
```text
π [10 columnas seleccionadas]
└── σ [m.en_zm_ciudad_mexico = true ∧ s.latitud IS NOT NULL]
    └── ⋈ [s.cve_mun = m.cve_mun]
        ├── s: dim_sitio_calidad
        └── m: dim_municipio
```

**Resultado de referencia:** 133 filas. 884 | DLHID1437 | POZO EL REFUGIO | ROJO; 888 | DLHID1460M1 | POZO BOXFI | AMARILLO; 1580 | OCAVM0016RNL21 | POZO 4200 RANCHO SAN MATEO (SAN MARTÍN DE LAS PIRÁMIDES) | VERDE. Extracto de columnas del JSON publicado. **Resultado local: 133 filas**. [CSV](evidencias/10_calidad_zm.csv).

## 14_vecinos_municipio
¿Cuáles son los pares dirigidos de municipios vecinos, sus nombres y longitud de frontera?

Operador destacado: **Reunión**.

[SQL original](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/warehouse_ampliado/consultas/14_vecinos_municipio.sql) · [JSON publicado](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/ijcopi/datos/14_vecinos_municipio.json) · [SQL para ejecutar](consultas/14_vecinos_municipio.sql)

**Álgebra relacional**
```text
π v.cve_mun, m.nom_mun, m.nom_ent, v.cve_vecino, n.nom_mun→vecino, n.nom_ent→entidad_vecino, v.frontera_km ((v ⋈ v.cve_mun=m.cve_mun m) ⋈ v.cve_vecino=n.cve_mun n)
```

**Árbol de operadores**
```text
π [claves, nombres, entidades, frontera_km; renombrar datos del vecino]
└── ⋈ [v.cve_vecino = n.cve_mun]
    ├── ⋈ [v.cve_mun = m.cve_mun]
    │   ├── v: puente_municipio_vecino
    │   └── m: dim_municipio
    └── n: dim_municipio (segundo alias)
```

**Resultado de referencia:** 326 filas. 09002 Azcapotzalco — 09005 Gustavo A. Madero: 4.44 km; 09002 Azcapotzalco — 09015 Cuauhtémoc: 2.701 km; 09002 Azcapotzalco — 09016 Miguel Hidalgo: 5.732 km. Extracto del JSON publicado. **Resultado local: 326 filas**. [CSV](evidencias/14_vecinos_municipio.csv).

## Comparación y ejecución local
Ejecutar `AGUA_CONSULTAS.bat` una vez terminado el montaje. Genera CSV reales en `agua/evidencias/`. Ejecutado después de la carga completa. Coinciden los tres conteos y las muestras de calidad y vecindad, salvo caracteres mal codificados en la salida CSV. No se comprobó identidad de todas las celdas con el JSON del autor. Ver evidencias para el alcance.

Para RelaX deben importarse las relaciones base (no los JSON de salida) con los atributos utilizados y tipos correctos; no se ha ejecutado todavía. La consulta de calidad requiere comprobar soporte de IS NOT NULL; si la versión de RelaX no lo admite, usar selección previa de filas no nulas y explicitar el preprocesamiento. La consigna permite mostrar RelaX cuando operadores y datos lo permitan.
