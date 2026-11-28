# TRAZEX v4.2 — Especificación conceptual

Estado: propuesta consolidada para revisión; no es DDL ejecutado. Sustituye v3 al aprobarse.

Alcance: control de expedientes y seguimiento de operaciones mexicanas, sin validación legal automática, cálculo fiscal, contabilidad ni distribución de partidas por embarque.

Inventario: 16 conceptos, 79 atributos propios (sin claves ni derivados), 17 relaciones binarias y una jerarquía de dos subtipos. 17 tablas previstas con teléfonos.

## Inventario

? = opcional; * = multivaluado (0..N). Identificadores heredados son conceptuales; en EER Chen no repetirlos como atributos propios.

|Entidad|Tipo|Identificador|Atributos propios|

|---|---|---|---|

|CLIENTE|fuerte|id_cliente|rfc, razon_social, correo?, telefonos*, activo|

|EMPLEADO|fuerte|id_empleado|numero_empleado, nombre, correo_laboral, puesto, activo|

|REGIMEN_ADUANERO|fuerte|id_regimen|clave, nombre, activo|

|TIPO_DOCUMENTO|fuerte|id_tipo_documento|codigo, nombre, categoria_estructural|

|POLITICA_REQUISITOS|fuerte|id_politica|direccion, numero_version, vigente_desde, vigente_hasta?, estado|

|REGLA_REQUISITO|débil|id_politica, num_regla|obligatorio, cantidad_minima, fundamento|

|OPERACION|fuerte|id_operacion|folio, abierta_en, fecha_objetivo?, aduana_referencia?, pais_destino, estado|

|PARTIDA|débil|id_operacion, num_partida|descripcion, fraccion_arancelaria?, pais_origen, cantidad, unidad_comercial, valor_unitario, moneda|

|REQUISITO_OPERACION|fuerte|id_requisito|origen, obligatorio, cantidad_minima, motivo?|

|DOCUMENTO|fuerte|id_documento|titulo, referencia_externa?, creado_en|

|VERSION_DOCUMENTO|débil y supertipo|id_documento, num_version|nombre_archivo, localizador_privado, hash_sha256, cargada_en, vence_en?, resultado_revision, revisada_en?, observaciones?|

|FACTURA_COMERCIAL|subtipo|id_documento, num_version|numero_factura, fecha_factura, emisor, total_declarado, moneda|

|PEDIMENTO|subtipo|id_documento, num_version|referencia_pedimento, clave_documental, fecha_pago?, contribuciones_mxn?|

|EMBARQUE|fuerte|id_embarque|referencia, modalidad, transportista?, salida_prevista?, llegada_prevista?, llegada_real?, estado|

|INCIDENCIA|fuerte|id_incidencia|descripcion, severidad, bloqueante, reportada_en, resuelta_en?, resolucion?, estado|

|EVENTO_OPERACION|débil|id_operacion, secuencia|tipo_evento, ocurrido_en, estado_resultante?, descripcion|

## Relaciones

Cada par mín–máx se refiere a la participación de la entidad en su propio extremo (Chen). En Crow’s Foot los marcadores se colocan en el extremo contrario.

|Origen|Relación|Destino|Origen|Destino|Identificadora|

|---|---|---|---|---|---|

|EMPLEADO|supervisor|EMPLEADO|(0, 1)|(0,N)|No|

|POLITICA_REQUISITOS|regimen|REGIMEN_ADUANERO|(1, 1)|(0,N)|No|

|REGLA_REQUISITO|politica|POLITICA_REQUISITOS|(1, 1)|(0,N)|Sí|

|REGLA_REQUISITO|tipo|TIPO_DOCUMENTO|(1, 1)|(0,N)|No|

|OPERACION|cliente|CLIENTE|(1, 1)|(0,N)|No|

|OPERACION|responsable|EMPLEADO|(1, 1)|(0,N)|No|

|OPERACION|politica|POLITICA_REQUISITOS|(1, 1)|(0,N)|No|

|PARTIDA|operacion|OPERACION|(1, 1)|(0,N)|Sí|

|REQUISITO_OPERACION|operacion|OPERACION|(1, 1)|(1,N)|No|

|REQUISITO_OPERACION|tipo|TIPO_DOCUMENTO|(1, 1)|(0,N)|No|

|DOCUMENTO|requisito|REQUISITO_OPERACION|(1, 1)|(0,N)|No|

|VERSION_DOCUMENTO|documento|DOCUMENTO|(1, 1)|(0,N)|Sí|

|VERSION_DOCUMENTO|revisor|EMPLEADO|(0, 1)|(0,N)|No|

|EMBARQUE|operacion|OPERACION|(1, 1)|(0,N)|No|

|INCIDENCIA|operacion|OPERACION|(1, 1)|(0,N)|No|

|EVENTO_OPERACION|operacion|OPERACION|(1, 1)|(0,N)|Sí|

|EVENTO_OPERACION|actor|EMPLEADO|(1, 1)|(0,N)|No|

## Jerarquía

VERSION_DOCUMENTO → FACTURA_COMERCIAL, PEDIMENTO. Disjunta y parcial; clave heredada (id_documento,num_version). Genéricos: lista de empaque, documentos de transporte, acuses, etc. Dos atributos propios como mínimo en cada subtipo.

## Derivados y unicidades

- PARTIDA: valor_partida

- OPERACION: avance_documental

- DOCUMENTO: estado_validacion_actual

- UNIQUE CLIENTE: rfc

- UNIQUE EMPLEADO: numero_empleado, correo_laboral

- UNIQUE REGIMEN_ADUANERO: clave

- UNIQUE TIPO_DOCUMENTO: codigo

- UNIQUE POLITICA_REQUISITOS: regimen + direccion + numero_version

- UNIQUE REGLA_REQUISITO: politica + tipo

- UNIQUE OPERACION: folio

- UNIQUE REQUISITO_OPERACION: operacion + tipo

## Reglas

- **R01:** Cliente mexicano identificado por RFC único; empleado responsable obligatorio y activo al asignar. Supervisor opcional sin autorreferencia ni ciclos.

- **R02:** Cada política corresponde a un régimen y dirección (IMP/EXP). Una sola política publicada aplicable por régimen, dirección y fecha; intervalo [desde,hasta), versión única por régimen y dirección. Publicación requiere al menos una regla obligatoria. No modificar ni borrar política publicada, reglas o categoría documental utilizada; el cierre de vigencia es prospectivo, sin invalidar aperturas históricas. Al cerrar la operación se comprueba la política fijada al abrir, no su vigencia actual.

- **R03:** Apertura atómica: seleccionar política publicada vigente en fecha de apertura, crear operación y materializar exactamente un requisito por cada regla, incluyendo opcionales. Folio único; política fija para toda la vida de la operación. Régimen y dirección se obtienen de política. Si cambian, cancelar y abrir otra operación; no migrar expedientes automáticamente.

- **R04:** Una regla por política y tipo; un requisito por operación y tipo. Los requisitos de origen POLITICA conservan obligatoriedad y cantidad de la regla, determinada por política de la operación y tipo; no se permite su eliminación o modificación. Requisitos MANUAL adicionales exigen motivo y se registran mediante procedimiento autorizado; no se dispensan reglas ni se duplica tipo. Si un tipo ya existe, esta versión no permite aumentar su cantidad por excepción; escalar fuera del sistema o cancelar y reabrir bajo política adecuada.

- **R05:** Partidas numeradas dentro de operación; cantidad positiva y valor unitario no negativo, moneda explícita. Valor derivado cantidad por valor unitario, no agregar monedas diferentes. Al menos una partida antes de cerrar. Clasificación y país son datos declarados, no validación oficial.

- **R06:** Todo documento pertenece a un único requisito, y su operación y tipo se deducen de este. Un documento lógico representa una evidencia distinta; correcciones son nuevas versiones, no nuevos documentos. No reutilizar el mismo documento para otro requisito. Dentro de un requisito, un mismo hash SHA-256 no puede pertenecer a dos documentos lógicos distintos; se permite repetirlo en versiones del mismo documento para reconsideración. La revisión humana detecta duplicados semánticos con archivos distintos.

- **R07:** Versiones numeradas consecutivamente por documento, contenido, hash, localizador, datos de carga, vencimiento y atributos especializados inmutables; los datos de revisión pueden pasar una sola vez de PENDIENTE a decisión terminal; revisión única por versión: PENDIENTE, APROBADA o RECHAZADA. Pendiente no tiene revisor ni fecha; decisión terminal requiere ambos; rechazo exige observaciones. Corregir o reconsiderar mediante versión nueva. Una versión sin revisión no satisface requisito.

- **R08:** La categoría estructural se obtiene del tipo del requisito: FACTURA o PEDIMENTO exige exactamente su subtipo; GENERICO ninguno. Especialización disjunta y parcial globalmente. En SQL comprobar existencia y exclusión al final de la transacción; no duplicar las propiedades heredadas en Chen.

- **R09:** Solo cuenta la última versión de cada documento, aprobada y no vencida a la fecha de comprobación (vence_en es límite exclusivo). Un requisito obligatorio se satisface si el número de documentos distintos válidos alcanza cantidad_minima, entero positivo. Avance = requisitos obligatorios satisfechos / total obligatorio; no almacenar porcentajes.

- **R10:** Embarque es seguimiento de un envío de la operación; no hay asignación por partida ni gestión de contenedores. Fechas coherentes cuando se conocen. Incidencia resuelta requiere fecha y resolución; una bloqueante abierta impide cierre.

- **R11:** Cierre atómico: bloquear operación, verificar permiso, estado EN_GESTION, política y materialización íntegra, al menos una partida, todos los requisitos obligatorios satisfechos y cero incidencias bloqueantes abiertas. Registrar evento CIERRE y estado CERRADA en misma transacción. Toda escritura relevante comparte bloqueo y no se expone DML directo a rol de aplicación.

- **R12:** Estados BORRADOR, EN_GESTION, CERRADA, CANCELADA. BORRADOR pasa a EN_GESTION; EN_GESTION pasa a CERRADA o CANCELADA; BORRADOR puede cancelarse. Reapertura CERRADA a EN_GESTION solo con permiso y motivo. Sin cambios operativos en estados terminales, salvo procedimiento de reapertura. No borrar eventos ni versiones históricas.

- **R13:** EVENTO_OPERACION registra por secuencia local actor, fecha, tipo y descripción. Eventos de transición registran estado resultante; estado actual y último evento de transición se mantienen coherentes en una transacción. No pretende ser auditoría técnica completa.

- **R14:** Tres roles PostgreSQL (aplicacion, consulta, administracion); autenticación de aplicación fuera del modelo. Actor debe provenir de identidad autenticada o de identidad de demo declarada. RESTRICT para historial, CASCADE únicamente para dependientes no históricos de borrador descartable autorizado; nunca borrar versiones ni eventos históricos y SET NULL en supervisor opcional. No publicar credenciales ni archivos privados.

## Decisiones de reducción respecto de v3

- Se eliminan las evaluaciones sucesivas y la tabla de evidencia por política fija y documentos asignados directamente a un requisito.

- Se eliminan finanzas, terceros avanzados, patentes como entidad, catálogos secundarios y distribución por partidas. Se conservan datos descriptivos cuando aportan al seguimiento.

- Se reemplazan múltiples revisiones por una decisión final por versión; no hay historial independiente de revisiones.

- Se conservan 4 dependencias identificadoras, 2 subtipos, multivaluado, derivación y recursión.

- Cada política regula únicamente el expediente, no acredita cumplimiento legal.

## Pruebas de aceptación pendientes

1. Abrir operación con política vigente y materializar todas las reglas.

2. Rechazar cierre con documento faltante o versión pendiente, rechazada o vencida.

3. Rechazar subtipo incorrecto o coexistencia de ambos.

4. Rechazar duplicados de requisito por tipo y de partida dentro de operación.

5. Rechazar cierre sin partida o con incidencia bloqueante abierta.

6. Cerrar correctamente y registrar evento; rechazar cambios posteriores no autorizados.

7. Comprobar bloqueo compartido ante modificación concurrente del expediente.

## Presentación

Organizar alrededor de OPERACION: actores arriba/izquierda, política a izquierda, expediente a derecha, partidas y seguimiento abajo. TIPO_DOCUMENTO entre regla y requisito. EMPLEADO cerca de evento y revisor. Vistas estructural y formal con posiciones compatibles; seleccionar ampliaciones del diagrama original. No es un flujo cronológico.

## Límites de auditoría

Se comprobaron nombres, referencias, aridad de claves identificadoras, atributos no duplicados, jerarquía y conteos. No se ha demostrado normalización, ejecutado PostgreSQL ni medido legibilidad real de diagramas. Los tipos físicos y FK quedan para transformación. Pendientes: validar comercio exterior con usuario real; estudiar EER, relacional, normalización, álgebra y edición; generar y revisar los diagramas 2.1–2.3.

## Aclaraciones de auditoría v4.2

- OPERACION participa en (1,N) requisitos por apertura atómica (R02–R03). La obligación se comprueba al finalizar la transacción, no con una FK aislada.
- DOCUMENTO puede registrarse antes de recibir su primera versión; su estado derivado es SIN_VERSION y no satisface requisitos.
- POLITICA_REQUISITOS puede existir en borrador sin reglas; una política publicada exige al menos una obligatoria.
- Una incidencia abierta solo bloquea cierre si es bloqueante. Los estados documentales se calculan a la fecha de consulta; el cierre acredita cumplimiento a su fecha, no cumplimiento perpetuo.
- Las claves alternativas y restricciones condicionales están en esta especificación; se transformarán y comprobarán en misión 3–4.

## Auditoría v4.2

Sin cambios de entidades, atributos, claves ni cardinalidades. Probar duplicados de hash, revisión terminal inmutable, política vencida después de apertura y conservación de historial ante borrado. El hash no prueba identidad semántica.
