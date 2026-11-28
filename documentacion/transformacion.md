# TRAZEX 4.2-R1 — Transformación del EER
Fuente: arquitectura v4.2, Práctica 3 (ej. 2–6). Transformación lógica del modelo conceptual. Los scripts ejecutados y las evidencias del prototipo se encuentran en [sql](../sql) y [evidencias](../evidencias).
## Inventario y estrategia
16 conceptos: 10 fuertes, 4 débiles por identificación, 2 subtipos. 79 atributos propios (incluido el multivaluado), 17 relaciones ordinarias, 3 derivados y una jerarquía. No hay atributos compuestos ni relaciones ternarias, M:N o 1:1 ordinarias; la pertenencia de subtipo es 1:0..1.
Regla 1: entidades fuertes a tabla; regla 2 no aplica; regla 3: teléfonos a CLIENTE_TELEFONO; regla 4: FK en lado N (incluida recursión); reglas 5–7 no aplican como relaciones ordinarias; regla 8: cuatro PK compuestas; regla 9 estrategia A: supertipo y tablas de subtipo. No se pierde la versión genérica. Se evita duplicar discriminador: se deduce de TIPO_DOCUMENTO; exclusión/completitud condicionada mediante comprobaciones diferidas de la categoría documental. Regla 6 se refleja en la PK/FK única del subtipo, no es una segunda relación.
## Tablas y correspondencia
|Concepto|Tabla|PK|Regla|
|---|---|---|---|
|CLIENTE|CLIENTE|id_cliente|1|
|EMPLEADO|EMPLEADO|id_empleado|1|
|REGIMEN_ADUANERO|REGIMEN_ADUANERO|id_regimen|1|
|TIPO_DOCUMENTO|TIPO_DOCUMENTO|id_tipo_documento|1|
|POLITICA_REQUISITOS|POLITICA_REQUISITOS|id_politica|1|
|REGLA_REQUISITO|REGLA_REQUISITO|id_politica, num_regla|8|
|OPERACION|OPERACION|id_operacion|1|
|PARTIDA|PARTIDA|id_operacion, num_partida|8|
|REQUISITO_OPERACION|REQUISITO_OPERACION|id_requisito|1|
|DOCUMENTO|DOCUMENTO|id_documento|1|
|VERSION_DOCUMENTO|VERSION_DOCUMENTO|id_documento, num_version|8|
|FACTURA_COMERCIAL|FACTURA_COMERCIAL|id_documento, num_version|9 A|
|PEDIMENTO|PEDIMENTO|id_documento, num_version|9 A|
|EMBARQUE|EMBARQUE|id_embarque|1|
|INCIDENCIA|INCIDENCIA|id_incidencia|1|
|EVENTO_OPERACION|EVENTO_OPERACION|id_operacion, secuencia|8|
|CLIENTE.telefonos|CLIENTE_TELEFONO|id_cliente, telefono|3|
## Relaciones y acciones referenciales
Origen y destino expresan participación Chen de la instancia propia; el extremo N recibe FK. RESTRICT conserva historial; CASCADE solo para teléfonos de cliente eliminado de manera autorizada. ON UPDATE RESTRICT en todas.
|FK|Origen / rol / destino|Cardinalidades origen:destino|Columnas → PK referida|Regla|DELETE|
|---|---|---|---|---|---|
|FK01|EMPLEADO / supervisor / EMPLEADO|(0, 1) : (0, 'N')|supervisor_id_empleado → id_empleado|4|SET NULL|
|FK02|POLITICA_REQUISITOS / regimen / REGIMEN_ADUANERO|(1, 1) : (0, 'N')|id_regimen → id_regimen|4|RESTRICT|
|FK03|REGLA_REQUISITO / politica / POLITICA_REQUISITOS|(1, 1) : (0, 'N')|id_politica → id_politica|8|RESTRICT|
|FK04|REGLA_REQUISITO / tipo / TIPO_DOCUMENTO|(1, 1) : (0, 'N')|id_tipo_documento → id_tipo_documento|4|RESTRICT|
|FK05|OPERACION / cliente / CLIENTE|(1, 1) : (0, 'N')|id_cliente → id_cliente|4|RESTRICT|
|FK06|OPERACION / responsable / EMPLEADO|(1, 1) : (0, 'N')|responsable_id_empleado → id_empleado|4|RESTRICT|
|FK07|OPERACION / politica / POLITICA_REQUISITOS|(1, 1) : (0, 'N')|id_politica → id_politica|4|RESTRICT|
|FK08|PARTIDA / operacion / OPERACION|(1, 1) : (0, 'N')|id_operacion → id_operacion|8|RESTRICT|
|FK09|REQUISITO_OPERACION / operacion / OPERACION|(1, 1) : (1, 'N')|id_operacion → id_operacion|4|RESTRICT|
|FK10|REQUISITO_OPERACION / tipo / TIPO_DOCUMENTO|(1, 1) : (0, 'N')|id_tipo_documento → id_tipo_documento|4|RESTRICT|
|FK11|DOCUMENTO / requisito / REQUISITO_OPERACION|(1, 1) : (0, 'N')|id_requisito → id_requisito|4|RESTRICT|
|FK12|VERSION_DOCUMENTO / documento / DOCUMENTO|(1, 1) : (0, 'N')|id_documento → id_documento|8|RESTRICT|
|FK13|VERSION_DOCUMENTO / revisor / EMPLEADO|(0, 1) : (0, 'N')|revisor_id_empleado → id_empleado|4|RESTRICT|
|FK14|EMBARQUE / operacion / OPERACION|(1, 1) : (0, 'N')|id_operacion → id_operacion|4|RESTRICT|
|FK15|INCIDENCIA / operacion / OPERACION|(1, 1) : (0, 'N')|id_operacion → id_operacion|4|RESTRICT|
|FK16|EVENTO_OPERACION / operacion / OPERACION|(1, 1) : (0, 'N')|id_operacion → id_operacion|8|RESTRICT|
|FK17|EVENTO_OPERACION / actor / EMPLEADO|(1, 1) : (0, 'N')|actor_id_empleado → id_empleado|4|RESTRICT|
|FK18|FACTURA_COMERCIAL / herencia / VERSION_DOCUMENTO|(1, 1) : (0, 1)|id_documento, num_version → id_documento, num_version|9|RESTRICT|
|FK19|PEDIMENTO / herencia / VERSION_DOCUMENTO|(1, 1) : (0, 1)|id_documento, num_version → id_documento, num_version|9|RESTRICT|
|FK20|CLIENTE_TELEFONO / telefonos / CLIENTE|(1, 1) : (0, 'N')|id_cliente → id_cliente|3|CASCADE|
## Preservación de atributos y restricciones
Los 78 atributos simples propios se conservan en su entidad, los teléfonos en su relación independiente; no se almacenan valor_partida, avance_documental ni estado_validacion_actual. Se preservan todos los identificadores. Las 17 asociaciones se representan por FK y nulabilidad, más dos FK de herencia y una de teléfonos. La participación mínima del padre OPERACION (1,N) no la impone una FK: se garantiza con la apertura atómica.
## Reglas de diseño no reducibles a FK/CHECK local

Las siguientes reglas especifican el comportamiento previsto; no todas están implementadas integralmente en el prototipo. El alcance efectivo se describe en el [README](../README.md).
R01 — Procedimiento/triggers: Empleado activo al asignar; prevenir ciclos en supervisión; RFC/correo normalizados. La regex no valida existencia fiscal.
R02 — Publicación transaccional: Comparar fecha civil de abierta_en en America/Mexico_City con [vigente_desde,vigente_hasta). No solapamiento de vigencias de políticas PUBLICADA por régimen y dirección; al menos una regla obligatoria; congelar atributos y reglas salvo fin de vigencia prospectivo.
R03–R04 — Apertura atómica y control de escritura: Materializar exactamente una fila por regla de política; permitir tipo manual nuevo con motivo; impedir modificación/borrado de requisitos de política y cambio de política en operación. Cardinalidad mínima 1 en requisito por operación al commit.
R05 — Procedimiento de cierre: Al menos una partida al cerrar; valor derivado; país/moneda son formato, no catálogo oficial.
R06 — Procedimiento con bloqueo de operación: Un hash no puede pertenecer a dos documentos del mismo requisito, sí a dos versiones del mismo documento. Detectar duplicados semánticos mediante revisión.
R07 — Control de versiones: Numeración consecutiva, inmutabilidad del contenido y decisión terminal única; impedir borrar historial; verificar orden temporal.
R08 — Validación diferida/procedimiento: Categoría vía versión → documento → requisito → tipo. FACTURA/PEDIMENTO exige solo subtipo correcto, GENERICO ninguno. PK/FK de subtipos no garantizan exclusión por sí solas.
R09 — Consulta/vista: Última versión por número, APROBADA y no vencida en fecha de evaluación; contar documentos distintos. Avance no se almacena.
R10–R11 — Cierre transaccional: Bloquear operación para todos los cambios relevantes, verificar política materializada, partida, requisitos e incidencias, registrar evento y cambiar estado atómicamente.
R12–R14 — Procedimientos y permisos: Transiciones, reapertura autorizada con motivo, historial inmutable, actor autenticado, concordancia estado/eventos, permisos; borrar solo datos permitidos. CASCADE en teléfonos solo cuando el borrado del cliente sea autorizado y sin operación referenciada.
## Justificación conceptual (2.4)
Tres cardinalidades: un cliente puede contratar 0..N operaciones y cada operación exige 1 cliente; una operación tiene 1..N requisitos al abrir y cada requisito pertenece a 1 operación; un requisito admite 0..N documentos, cada documento acredita 1 requisito.
Débiles por identificación: REGLA_REQUISITO (política + número), PARTIDA (operación + número), VERSION_DOCUMENTO (documento + número) y EVENTO_OPERACION (operación + secuencia). No se identifican por su discriminador aislado.
Jerarquía disjunta/parcial: FACTURA_COMERCIAL y PEDIMENTO aportan 5 y 4 atributos propios; versiones genéricas no pertenecen a ningún subtipo. Tres consultas que aprovechan el EER: última versión válida por documento (identificación compuesta), importes declarados de las facturas aprobadas (especialización), partidas numeradas por operación con su valor derivado (débil y derivado). Un modelo ER equivalente podría expresarlas con relaciones y restricciones explícitas; el EER expresa mejor su semántica.
Herramienta: generador Python/SVG con rutas controladas manualmente; Graphviz DOT como alternativa de edición y distribución automática. Ambos conectan filas de claves. Fuentes: Práctica 3, https://drive.google.com/file/d/1OSuX_CVd4k2Bm1yHdj4b-snRvOQBIdIc/view ; guía segunda exposición, https://drive.google.com/file/d/1VqYPnP23VPPsdVgAlLjWXhB79XRwImRB/view ; arquitectura TRAZEX v4.2.
