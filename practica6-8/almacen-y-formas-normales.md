# Formas normales del almacén de Agua

El almacén usa un esquema estrella para análisis. Se revisó el DDL original [warehouse/ddl/0_schema.sql](https://github.com/adamighti2/Data_Warehouse_IJCOPI/blob/main/warehouse/ddl/0_schema.sql) y el ampliado [10_dimensiones.sql](https://github.com/adamighti2/Data_Warehouse_IJCOPI/blob/main/warehouse_ampliado/ddl/10_dimensiones.sql). La clasificación usa las claves declaradas y las reglas semánticas que pueden justificarse; no se supone que todos los nombres de fuentes distintas sean idénticos. Se distingue una dependencia exacta de una posible redundancia.

| Dimensión | Clave y forma normal | DF transitiva o situación | Beneficio |
|---|---|---|---|
| dim_tiempo | id_tiempo; fecha única en los datos válidos. 2FN, no 3FN | fecha determina año, mes y día; mes determina bimestre. Mes no es superclave. | Agrupar fechas por bimestre sin calcularlo ni reunir otra tabla. |
| dim_anio | anio. 2FN, no 3FN | anio→bisiesto→dias (365/366). | Denominadores anuales disponibles. |
| dim_indice_des | id_indice_des; BCNF bajo las DF conocidas. | Solo un atributo descriptivo, sin DF transitiva no trivial demostrada. | Etiquetas directamente accesibles. |
| dim_municipio | cve_mun. 2FN, no 3FN | cve_mun→cve_ent→nom_ent; el código de entidad identifica su nombre oficial. Clave de metrópoli puede determinar su nombre/tipo en registros con metrópoli. | Filtrar y agrupar por entidad y metrópoli sin reuniones adicionales. |
| dim_colonia_conapo | cve_col. 2FN si colonia→colonia_norm (normalización determinista del nombre); de otro modo BCNF bajo PK. | cve_col→colonia→colonia_norm para nombres presentes. No se supone que colonia determine municipio. | Búsquedas por nombre normalizado. |
| dim_ubicacion (ampliada) | id_ubicacion. 2FN con colonia→colonia_norm | id_ubicacion→colonia→colonia_norm. cve_mun→alcaldia solo si se usa etiqueta oficial consistente; el cruce CONAPO puede ser aproximado. | Conserva las etiquetas originales y permite cruces territoriales. |
| dim_acuifero | clv_acui. 2FN, no 3FN si se usa el catálogo oficial. | clv_acui→clv_region→nom_region y clv_acui→clv_edo→nom_edo en valores catalogados. | Resumen por región y estado. |
| dim_pozo | id_pozo. 2FN si cve_edo→nom_edo se mantiene consistente. | id_pozo→cve_edo→nom_edo en datos catalogados. | Consultas geográficas por estado. |
| dim_estacion_hidrometrica | clave. BCNF bajo las DF seguras del DDL; 2FN si se confirma cve_mun→estado,municipio canónicos. | La clave de municipio y etiquetas originales son redundancia potencial, no se presupone equivalencia exacta entre fuentes. | Consulta por estación, municipio, estado y cuenca con menos cruces. |
| dim_sitio_calidad | id_sitio y (tipo_agua,clave_sitio). BCNF bajo las DF seguras; no 3FN si cve_mun determina etiquetas oficiales. | No se puede afirmar cve_mun→municipio,estado sin verificar la concordancia de etiquetas y cruce espacial. | Consultar sitio y atributos territoriales directamente. |
| dim_parametro_calidad | id_parametro y (tipo_agua,parametro); BCNF respecto de claves. | No se demuestra DF transitiva; descripción depende del parámetro dentro del tipo. | Diccionario de parámetros. |
| dim_categoria_sequia | id_categoria y categoria; BCNF respecto de claves. | Categoría determina descripción y severidad; no se supone otra DF. | Interpretar severidad sin decodificación adicional. |
| dim_tipo_fuente_captacion | id_tipo_fuente; BCNF. | Solo descripción, sin DF transitiva demostrada. | Etiquetas de catálogo. |
| dim_tipo_toma | id_tipo_toma; BCNF. | Solo descripción. | Agrupación por tipo de toma. |
| dim_tipo_reporte | id_tipo_reporte y (clasificacion,reporte); BCNF según claves conocidas. | No se demuestra reporte→clasificacion; un reporte podría depender de la clasificación. | Filtrar categoría y reporte. |
| dim_medio_recepcion | id_medio_recepcion y medio; BCNF. | Ambas columnas son claves; no hay DF transitiva no trivial. | Catálogo de medios. |

Las tablas puente de vecindad y municipio-acuífero representan relaciones entre dimensiones, no dimensiones descriptivas independientes; sus pares de claves determinan las medidas. La clasificación de los campos opcionales se refiere a valores definidos y a las reglas de negocio, no a deducciones por muestras.

Conviene desnormalizar cuando el sistema hace muchas consultas analíticas y hay pocas actualizaciones, siempre que la duplicación se controle. En TRAZEX podría mantenerse una vista materializada para reportes de avance por cliente y régimen, pero no duplicaría datos del cliente en cada operación. Vigilaría la sincronización de cambios, los valores nulos, la actualización de la vista y que no aparezcan totales inconsistentes.
