# Normalización de TRAZEX

## 1.1. Diseño de las tablas

Una tabla debe tener un solo significado, evitar repetir datos que cambian juntos, usar nulos solo cuando sean necesarios y poder relacionarse sin generar filas falsas. Las reuniones deben hacerse por sus claves y no por nombres parecidos.

| Tabla | Cada fila representa | Revisión de las pautas |
|---|---|---|
| cliente | un cliente mexicano | Correo opcional; los teléfonos se guardan aparte. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| empleado | un empleado | Supervisor opcional; no se necesita repetir sus datos. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| regimen_aduanero | un régimen aduanero del catálogo | Sin nulos; se referencia desde políticas. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| tipo_documento | un tipo documental | Sin nulos; no se repite su nombre en requisitos. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| politica_requisitos | una versión de política para régimen y dirección | Vigente_hasta puede faltar si no hay fecha final. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| regla_requisito | una regla de una política | Sin nulos; se referencia el tipo en lugar de repetir su descripción. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| operacion | una operación de comercio exterior | Fecha objetivo y aduana pueden no estar registradas; estado es redundancia controlada con eventos. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| partida | una partida numerada dentro de una operación | Fracción arancelaria opcional; el valor total se calcula. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| requisito_operacion | un tipo documental exigido por una operación | Motivo opcional para origen POLITICA; obligatoriedad/cantidad materializadas requieren coherencia con política. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| documento | un documento lógico de un requisito | Referencia externa opcional; tipo y operación se obtienen por el requisito. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| version_documento | una versión numerada de un documento | Vencimiento y revisión pueden estar ausentes; se comprueba coherencia. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| factura_comercial | los atributos de una versión de factura | Sin nulos; no se repiten los atributos generales de versión. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| pedimento | los atributos de una versión de pedimento | Fecha de pago y contribuciones pueden faltar. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| embarque | un embarque de una operación | Transportista y fechas pueden no estar definidos. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| incidencia | una incidencia de una operación | Fecha y texto de resolución solo existen cuando se resuelve. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| evento_operacion | un evento numerado de una operación | Estado resultante puede faltar en eventos que no cambian el estado. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |
| cliente_telefono | un teléfono de un cliente | Sin nulos; evita grupos repetidos. La clave distingue cada fila; las relaciones se realizan mediante PK/FK. |

Las principales advertencias son la redundancia de estado en operación/evento y de cantidades/obligatoriedad entre regla y requisito. Son datos materializados por diseño, no una prueba de dependencia no trivial dentro de una tabla completa. Deben mantenerse coherentes en transacciones. Los nulos mencionados tienen significado; no se obliga a inventar datos. No se afirma que cualquier reunión sea segura: las pruebas de reunión sin pérdida corresponden a las descomposiciones de abajo.

## 1.2. Dependencias, cierres y cubierta mínima

Se usan las reglas de [arquitectura](../documentacion/arquitectura_v4_2.md) y las restricciones del [DDL](../sql/01_esquema.sql). Para cada clave K, K determina los demás atributos porque identifica una fila. No se infieren DF de coincidencias en los registros. La notación K+ significa atributos determinados por K. En los cálculos se considera la interpretación relacional de los valores; las claves candidatas no admiten NULL.

La base de DF declarada por tabla contiene K → R−K para cada clave. Primero se separa el lado derecho en atributos individuales; después se comprueba que ningún atributo del determinante sea sobrante; finalmente se elimina una DF si su lado derecho se obtiene por cierre sin ella. Se listan las eliminaciones y sus cadenas. Las DF se analizan por relación, con nombres de atributos locales.

### cliente

Regla: El RFC identifica de manera única al cliente (R01). Atributos: {id_cliente, rfc, razon_social, correo, activo}.

**F inicial:** {id_cliente} → {rfc, razon_social, correo, activo}; {rfc} → {id_cliente, razon_social, correo, activo}.

**Cierres y claves candidatas:**
- {id_cliente}+ = {id_cliente} → {id_cliente, rfc, razon_social, correo, activo}; se aplican {id_cliente} → rfc; {id_cliente} → razon_social; {id_cliente} → correo; {id_cliente} → activo. {}+ = {}. Por ello la clave es mínima.
- {rfc}+ = {rfc} → {rfc, id_cliente, razon_social, correo, activo}; se aplican {rfc} → id_cliente; {rfc} → razon_social; {rfc} → correo; {rfc} → activo. {}+ = {}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 8 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
Dependencias redundantes eliminadas (cierre sin cada DF, en este orden):
- {id_cliente} → razon_social: {id_cliente} → rfc; {id_cliente} → correo; {id_cliente} → activo; {rfc} → razon_social.
- {id_cliente} → correo: {id_cliente} → rfc; {id_cliente} → activo; {rfc} → razon_social; {rfc} → correo.
- {id_cliente} → activo: {id_cliente} → rfc; {rfc} → razon_social; {rfc} → correo; {rfc} → activo.

Cubierta resultante: {id_cliente} → rfc; {rfc} → id_cliente; {rfc} → razon_social; {rfc} → correo; {rfc} → activo. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### empleado

Regla: Número de empleado y correo laboral son identificadores únicos en el modelo. Atributos: {id_empleado, numero_empleado, nombre, correo_laboral, puesto, activo, supervisor_id_empleado}.

**F inicial:** {id_empleado} → {numero_empleado, nombre, correo_laboral, puesto, activo, supervisor_id_empleado}; {numero_empleado} → {id_empleado, nombre, correo_laboral, puesto, activo, supervisor_id_empleado}; {correo_laboral} → {id_empleado, numero_empleado, nombre, puesto, activo, supervisor_id_empleado}.

**Cierres y claves candidatas:**
- {id_empleado}+ = {id_empleado} → {id_empleado, numero_empleado, nombre, correo_laboral, puesto, activo, supervisor_id_empleado}; se aplican {id_empleado} → numero_empleado; {id_empleado} → nombre; {id_empleado} → correo_laboral; {id_empleado} → puesto; {id_empleado} → activo; {id_empleado} → supervisor_id_empleado. {}+ = {}. Por ello la clave es mínima.
- {numero_empleado}+ = {numero_empleado} → {numero_empleado, id_empleado, nombre, correo_laboral, puesto, activo, supervisor_id_empleado}; se aplican {numero_empleado} → id_empleado; {numero_empleado} → nombre; {numero_empleado} → correo_laboral; {numero_empleado} → puesto; {numero_empleado} → activo; {numero_empleado} → supervisor_id_empleado. {}+ = {}. Por ello la clave es mínima.
- {correo_laboral}+ = {correo_laboral} → {correo_laboral, id_empleado, numero_empleado, nombre, puesto, activo, supervisor_id_empleado}; se aplican {correo_laboral} → id_empleado; {correo_laboral} → numero_empleado; {correo_laboral} → nombre; {correo_laboral} → puesto; {correo_laboral} → activo; {correo_laboral} → supervisor_id_empleado. {}+ = {}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 18 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
Dependencias redundantes eliminadas (cierre sin cada DF, en este orden):
- {id_empleado} → numero_empleado: {id_empleado} → nombre; {id_empleado} → correo_laboral; {id_empleado} → puesto; {id_empleado} → activo; {id_empleado} → supervisor_id_empleado; {correo_laboral} → numero_empleado.
- {id_empleado} → nombre: {id_empleado} → correo_laboral; {id_empleado} → puesto; {id_empleado} → activo; {id_empleado} → supervisor_id_empleado; {correo_laboral} → numero_empleado; {correo_laboral} → nombre.
- {id_empleado} → puesto: {id_empleado} → correo_laboral; {id_empleado} → activo; {id_empleado} → supervisor_id_empleado; {correo_laboral} → numero_empleado; {correo_laboral} → nombre; {correo_laboral} → puesto.
- {id_empleado} → activo: {id_empleado} → correo_laboral; {id_empleado} → supervisor_id_empleado; {correo_laboral} → numero_empleado; {correo_laboral} → nombre; {correo_laboral} → puesto; {correo_laboral} → activo.
- {id_empleado} → supervisor_id_empleado: {id_empleado} → correo_laboral; {correo_laboral} → numero_empleado; {correo_laboral} → nombre; {correo_laboral} → puesto; {correo_laboral} → activo; {correo_laboral} → supervisor_id_empleado.
- {numero_empleado} → id_empleado: {numero_empleado} → nombre; {numero_empleado} → correo_laboral; {numero_empleado} → puesto; {numero_empleado} → activo; {numero_empleado} → supervisor_id_empleado; {correo_laboral} → id_empleado.
- {numero_empleado} → nombre: {numero_empleado} → correo_laboral; {numero_empleado} → puesto; {numero_empleado} → activo; {numero_empleado} → supervisor_id_empleado; {correo_laboral} → id_empleado; {correo_laboral} → nombre.
- {numero_empleado} → puesto: {numero_empleado} → correo_laboral; {numero_empleado} → activo; {numero_empleado} → supervisor_id_empleado; {correo_laboral} → id_empleado; {correo_laboral} → nombre; {correo_laboral} → puesto.
- {numero_empleado} → activo: {numero_empleado} → correo_laboral; {numero_empleado} → supervisor_id_empleado; {correo_laboral} → id_empleado; {correo_laboral} → nombre; {correo_laboral} → puesto; {correo_laboral} → activo.
- {numero_empleado} → supervisor_id_empleado: {numero_empleado} → correo_laboral; {correo_laboral} → id_empleado; {correo_laboral} → nombre; {correo_laboral} → puesto; {correo_laboral} → activo; {correo_laboral} → supervisor_id_empleado.

Cubierta resultante: {id_empleado} → correo_laboral; {numero_empleado} → correo_laboral; {correo_laboral} → id_empleado; {correo_laboral} → numero_empleado; {correo_laboral} → nombre; {correo_laboral} → puesto; {correo_laboral} → activo; {correo_laboral} → supervisor_id_empleado. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### regimen_aduanero

Regla: Cada clave de catálogo identifica un régimen. Atributos: {id_regimen, clave, nombre, activo}.

**F inicial:** {id_regimen} → {clave, nombre, activo}; {clave} → {id_regimen, nombre, activo}.

**Cierres y claves candidatas:**
- {id_regimen}+ = {id_regimen} → {id_regimen, clave, nombre, activo}; se aplican {id_regimen} → clave; {id_regimen} → nombre; {id_regimen} → activo. {}+ = {}. Por ello la clave es mínima.
- {clave}+ = {clave} → {clave, id_regimen, nombre, activo}; se aplican {clave} → id_regimen; {clave} → nombre; {clave} → activo. {}+ = {}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 6 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
Dependencias redundantes eliminadas (cierre sin cada DF, en este orden):
- {id_regimen} → nombre: {id_regimen} → clave; {id_regimen} → activo; {clave} → nombre.
- {id_regimen} → activo: {id_regimen} → clave; {clave} → nombre; {clave} → activo.

Cubierta resultante: {id_regimen} → clave; {clave} → id_regimen; {clave} → nombre; {clave} → activo. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### tipo_documento

Regla: Cada código identifica un tipo y su categoría estructural. Atributos: {id_tipo_documento, codigo, nombre, categoria_estructural}.

**F inicial:** {id_tipo_documento} → {codigo, nombre, categoria_estructural}; {codigo} → {id_tipo_documento, nombre, categoria_estructural}.

**Cierres y claves candidatas:**
- {id_tipo_documento}+ = {id_tipo_documento} → {id_tipo_documento, codigo, nombre, categoria_estructural}; se aplican {id_tipo_documento} → codigo; {id_tipo_documento} → nombre; {id_tipo_documento} → categoria_estructural. {}+ = {}. Por ello la clave es mínima.
- {codigo}+ = {codigo} → {codigo, id_tipo_documento, nombre, categoria_estructural}; se aplican {codigo} → id_tipo_documento; {codigo} → nombre; {codigo} → categoria_estructural. {}+ = {}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 6 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
Dependencias redundantes eliminadas (cierre sin cada DF, en este orden):
- {id_tipo_documento} → nombre: {id_tipo_documento} → codigo; {id_tipo_documento} → categoria_estructural; {codigo} → nombre.
- {id_tipo_documento} → categoria_estructural: {id_tipo_documento} → codigo; {codigo} → nombre; {codigo} → categoria_estructural.

Cubierta resultante: {id_tipo_documento} → codigo; {codigo} → id_tipo_documento; {codigo} → nombre; {codigo} → categoria_estructural. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### politica_requisitos

Regla: La combinación régimen, dirección y versión identifica una política (R02). Atributos: {id_politica, direccion, numero_version, vigente_desde, vigente_hasta, estado, id_regimen}.

**F inicial:** {id_politica} → {direccion, numero_version, vigente_desde, vigente_hasta, estado, id_regimen}; {id_regimen, direccion, numero_version} → {id_politica, vigente_desde, vigente_hasta, estado}.

**Cierres y claves candidatas:**
- {id_politica}+ = {id_politica} → {id_politica, direccion, numero_version, vigente_desde, vigente_hasta, estado, id_regimen}; se aplican {id_politica} → direccion; {id_politica} → numero_version; {id_politica} → vigente_desde; {id_politica} → vigente_hasta; {id_politica} → estado; {id_politica} → id_regimen. {}+ = {}. Por ello la clave es mínima.
- {id_regimen, direccion, numero_version}+ = {id_regimen, direccion, numero_version} → {id_regimen, direccion, numero_version, id_politica, vigente_desde, vigente_hasta, estado}; se aplican {id_regimen, direccion, numero_version} → id_politica; {id_regimen, direccion, numero_version} → vigente_desde; {id_regimen, direccion, numero_version} → vigente_hasta; {id_regimen, direccion, numero_version} → estado. {direccion, numero_version}+ = {direccion, numero_version}; {id_regimen, numero_version}+ = {id_regimen, numero_version}; {id_regimen, direccion}+ = {id_regimen, direccion}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 10 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
Dependencias redundantes eliminadas (cierre sin cada DF, en este orden):
- {id_politica} → vigente_desde: {id_politica} → direccion; {id_politica} → numero_version; {id_politica} → vigente_hasta; {id_politica} → estado; {id_politica} → id_regimen; {id_regimen, direccion, numero_version} → vigente_desde.
- {id_politica} → vigente_hasta: {id_politica} → direccion; {id_politica} → numero_version; {id_politica} → estado; {id_politica} → id_regimen; {id_regimen, direccion, numero_version} → vigente_desde; {id_regimen, direccion, numero_version} → vigente_hasta.
- {id_politica} → estado: {id_politica} → direccion; {id_politica} → numero_version; {id_politica} → id_regimen; {id_regimen, direccion, numero_version} → vigente_desde; {id_regimen, direccion, numero_version} → vigente_hasta; {id_regimen, direccion, numero_version} → estado.

Cubierta resultante: {id_politica} → direccion; {id_politica} → numero_version; {id_politica} → id_regimen; {id_regimen, direccion, numero_version} → id_politica; {id_regimen, direccion, numero_version} → vigente_desde; {id_regimen, direccion, numero_version} → vigente_hasta; {id_regimen, direccion, numero_version} → estado. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### regla_requisito

Regla: Numeración por política y un único tipo por política (R04). Atributos: {id_politica, num_regla, obligatorio, cantidad_minima, fundamento, id_tipo_documento}.

**F inicial:** {id_politica, num_regla} → {obligatorio, cantidad_minima, fundamento, id_tipo_documento}; {id_politica, id_tipo_documento} → {num_regla, obligatorio, cantidad_minima, fundamento}.

**Cierres y claves candidatas:**
- {id_politica, num_regla}+ = {id_politica, num_regla} → {id_politica, num_regla, obligatorio, cantidad_minima, fundamento, id_tipo_documento}; se aplican {id_politica, num_regla} → obligatorio; {id_politica, num_regla} → cantidad_minima; {id_politica, num_regla} → fundamento; {id_politica, num_regla} → id_tipo_documento. {num_regla}+ = {num_regla}; {id_politica}+ = {id_politica}. Por ello la clave es mínima.
- {id_politica, id_tipo_documento}+ = {id_politica, id_tipo_documento} → {id_politica, id_tipo_documento, num_regla, obligatorio, cantidad_minima, fundamento}; se aplican {id_politica, id_tipo_documento} → num_regla; {id_politica, id_tipo_documento} → obligatorio; {id_politica, id_tipo_documento} → cantidad_minima; {id_politica, id_tipo_documento} → fundamento. {id_tipo_documento}+ = {id_tipo_documento}; {id_politica}+ = {id_politica}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 8 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
Dependencias redundantes eliminadas (cierre sin cada DF, en este orden):
- {id_politica, num_regla} → obligatorio: {id_politica, num_regla} → cantidad_minima; {id_politica, num_regla} → fundamento; {id_politica, num_regla} → id_tipo_documento; {id_politica, id_tipo_documento} → obligatorio.
- {id_politica, num_regla} → cantidad_minima: {id_politica, num_regla} → fundamento; {id_politica, num_regla} → id_tipo_documento; {id_politica, id_tipo_documento} → obligatorio; {id_politica, id_tipo_documento} → cantidad_minima.
- {id_politica, num_regla} → fundamento: {id_politica, num_regla} → id_tipo_documento; {id_politica, id_tipo_documento} → obligatorio; {id_politica, id_tipo_documento} → cantidad_minima; {id_politica, id_tipo_documento} → fundamento.

Cubierta resultante: {id_politica, num_regla} → id_tipo_documento; {id_politica, id_tipo_documento} → num_regla; {id_politica, id_tipo_documento} → obligatorio; {id_politica, id_tipo_documento} → cantidad_minima; {id_politica, id_tipo_documento} → fundamento. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### operacion

Regla: Cada folio identifica una operación y su política queda fijada (R03). Atributos: {id_operacion, folio, abierta_en, fecha_objetivo, aduana_referencia, pais_destino, estado, id_cliente, responsable_id_empleado, id_politica}.

**F inicial:** {id_operacion} → {folio, abierta_en, fecha_objetivo, aduana_referencia, pais_destino, estado, id_cliente, responsable_id_empleado, id_politica}; {folio} → {id_operacion, abierta_en, fecha_objetivo, aduana_referencia, pais_destino, estado, id_cliente, responsable_id_empleado, id_politica}.

**Cierres y claves candidatas:**
- {id_operacion}+ = {id_operacion} → {id_operacion, folio, abierta_en, fecha_objetivo, aduana_referencia, pais_destino, estado, id_cliente, responsable_id_empleado, id_politica}; se aplican {id_operacion} → folio; {id_operacion} → abierta_en; {id_operacion} → fecha_objetivo; {id_operacion} → aduana_referencia; {id_operacion} → pais_destino; {id_operacion} → estado; {id_operacion} → id_cliente; {id_operacion} → responsable_id_empleado; {id_operacion} → id_politica. {}+ = {}. Por ello la clave es mínima.
- {folio}+ = {folio} → {folio, id_operacion, abierta_en, fecha_objetivo, aduana_referencia, pais_destino, estado, id_cliente, responsable_id_empleado, id_politica}; se aplican {folio} → id_operacion; {folio} → abierta_en; {folio} → fecha_objetivo; {folio} → aduana_referencia; {folio} → pais_destino; {folio} → estado; {folio} → id_cliente; {folio} → responsable_id_empleado; {folio} → id_politica. {}+ = {}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 18 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
Dependencias redundantes eliminadas (cierre sin cada DF, en este orden):
- {id_operacion} → abierta_en: {id_operacion} → folio; {id_operacion} → fecha_objetivo; {id_operacion} → aduana_referencia; {id_operacion} → pais_destino; {id_operacion} → estado; {id_operacion} → id_cliente; {id_operacion} → responsable_id_empleado; {id_operacion} → id_politica; {folio} → abierta_en.
- {id_operacion} → fecha_objetivo: {id_operacion} → folio; {id_operacion} → aduana_referencia; {id_operacion} → pais_destino; {id_operacion} → estado; {id_operacion} → id_cliente; {id_operacion} → responsable_id_empleado; {id_operacion} → id_politica; {folio} → abierta_en; {folio} → fecha_objetivo.
- {id_operacion} → aduana_referencia: {id_operacion} → folio; {id_operacion} → pais_destino; {id_operacion} → estado; {id_operacion} → id_cliente; {id_operacion} → responsable_id_empleado; {id_operacion} → id_politica; {folio} → abierta_en; {folio} → fecha_objetivo; {folio} → aduana_referencia.
- {id_operacion} → pais_destino: {id_operacion} → folio; {id_operacion} → estado; {id_operacion} → id_cliente; {id_operacion} → responsable_id_empleado; {id_operacion} → id_politica; {folio} → abierta_en; {folio} → fecha_objetivo; {folio} → aduana_referencia; {folio} → pais_destino.
- {id_operacion} → estado: {id_operacion} → folio; {id_operacion} → id_cliente; {id_operacion} → responsable_id_empleado; {id_operacion} → id_politica; {folio} → abierta_en; {folio} → fecha_objetivo; {folio} → aduana_referencia; {folio} → pais_destino; {folio} → estado.
- {id_operacion} → id_cliente: {id_operacion} → folio; {id_operacion} → responsable_id_empleado; {id_operacion} → id_politica; {folio} → abierta_en; {folio} → fecha_objetivo; {folio} → aduana_referencia; {folio} → pais_destino; {folio} → estado; {folio} → id_cliente.
- {id_operacion} → responsable_id_empleado: {id_operacion} → folio; {id_operacion} → id_politica; {folio} → abierta_en; {folio} → fecha_objetivo; {folio} → aduana_referencia; {folio} → pais_destino; {folio} → estado; {folio} → id_cliente; {folio} → responsable_id_empleado.
- {id_operacion} → id_politica: {id_operacion} → folio; {folio} → abierta_en; {folio} → fecha_objetivo; {folio} → aduana_referencia; {folio} → pais_destino; {folio} → estado; {folio} → id_cliente; {folio} → responsable_id_empleado; {folio} → id_politica.

Cubierta resultante: {id_operacion} → folio; {folio} → id_operacion; {folio} → abierta_en; {folio} → fecha_objetivo; {folio} → aduana_referencia; {folio} → pais_destino; {folio} → estado; {folio} → id_cliente; {folio} → responsable_id_empleado; {folio} → id_politica. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### partida

Regla: La numeración es local a cada operación (R05). Atributos: {id_operacion, num_partida, descripcion, fraccion_arancelaria, pais_origen, cantidad, unidad_comercial, valor_unitario, moneda}.

**F inicial:** {id_operacion, num_partida} → {descripcion, fraccion_arancelaria, pais_origen, cantidad, unidad_comercial, valor_unitario, moneda}.

**Cierres y claves candidatas:**
- {id_operacion, num_partida}+ = {id_operacion, num_partida} → {id_operacion, num_partida, descripcion, fraccion_arancelaria, pais_origen, cantidad, unidad_comercial, valor_unitario, moneda}; se aplican {id_operacion, num_partida} → descripcion; {id_operacion, num_partida} → fraccion_arancelaria; {id_operacion, num_partida} → pais_origen; {id_operacion, num_partida} → cantidad; {id_operacion, num_partida} → unidad_comercial; {id_operacion, num_partida} → valor_unitario; {id_operacion, num_partida} → moneda. {num_partida}+ = {num_partida}; {id_operacion}+ = {id_operacion}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 7 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
No se eliminan dependencias redundantes.

Cubierta resultante: {id_operacion, num_partida} → descripcion; {id_operacion, num_partida} → fraccion_arancelaria; {id_operacion, num_partida} → pais_origen; {id_operacion, num_partida} → cantidad; {id_operacion, num_partida} → unidad_comercial; {id_operacion, num_partida} → valor_unitario; {id_operacion, num_partida} → moneda. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### requisito_operacion

Regla: Un requisito por operación y tipo (R04). Atributos: {id_requisito, origen, obligatorio, cantidad_minima, motivo, id_operacion, id_tipo_documento}.

**F inicial:** {id_requisito} → {origen, obligatorio, cantidad_minima, motivo, id_operacion, id_tipo_documento}; {id_operacion, id_tipo_documento} → {id_requisito, origen, obligatorio, cantidad_minima, motivo}.

**Cierres y claves candidatas:**
- {id_requisito}+ = {id_requisito} → {id_requisito, origen, obligatorio, cantidad_minima, motivo, id_operacion, id_tipo_documento}; se aplican {id_requisito} → origen; {id_requisito} → obligatorio; {id_requisito} → cantidad_minima; {id_requisito} → motivo; {id_requisito} → id_operacion; {id_requisito} → id_tipo_documento. {}+ = {}. Por ello la clave es mínima.
- {id_operacion, id_tipo_documento}+ = {id_operacion, id_tipo_documento} → {id_operacion, id_tipo_documento, id_requisito, origen, obligatorio, cantidad_minima, motivo}; se aplican {id_operacion, id_tipo_documento} → id_requisito; {id_operacion, id_tipo_documento} → origen; {id_operacion, id_tipo_documento} → obligatorio; {id_operacion, id_tipo_documento} → cantidad_minima; {id_operacion, id_tipo_documento} → motivo. {id_tipo_documento}+ = {id_tipo_documento}; {id_operacion}+ = {id_operacion}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 11 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
Dependencias redundantes eliminadas (cierre sin cada DF, en este orden):
- {id_requisito} → origen: {id_requisito} → obligatorio; {id_requisito} → cantidad_minima; {id_requisito} → motivo; {id_requisito} → id_operacion; {id_requisito} → id_tipo_documento; {id_operacion, id_tipo_documento} → origen.
- {id_requisito} → obligatorio: {id_requisito} → cantidad_minima; {id_requisito} → motivo; {id_requisito} → id_operacion; {id_requisito} → id_tipo_documento; {id_operacion, id_tipo_documento} → origen; {id_operacion, id_tipo_documento} → obligatorio.
- {id_requisito} → cantidad_minima: {id_requisito} → motivo; {id_requisito} → id_operacion; {id_requisito} → id_tipo_documento; {id_operacion, id_tipo_documento} → origen; {id_operacion, id_tipo_documento} → obligatorio; {id_operacion, id_tipo_documento} → cantidad_minima.
- {id_requisito} → motivo: {id_requisito} → id_operacion; {id_requisito} → id_tipo_documento; {id_operacion, id_tipo_documento} → origen; {id_operacion, id_tipo_documento} → obligatorio; {id_operacion, id_tipo_documento} → cantidad_minima; {id_operacion, id_tipo_documento} → motivo.

Cubierta resultante: {id_requisito} → id_operacion; {id_requisito} → id_tipo_documento; {id_operacion, id_tipo_documento} → id_requisito; {id_operacion, id_tipo_documento} → origen; {id_operacion, id_tipo_documento} → obligatorio; {id_operacion, id_tipo_documento} → cantidad_minima; {id_operacion, id_tipo_documento} → motivo. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### documento

Regla: El identificador interno identifica una evidencia de un requisito (R06). Atributos: {id_documento, titulo, referencia_externa, creado_en, id_requisito}.

**F inicial:** {id_documento} → {titulo, referencia_externa, creado_en, id_requisito}.

**Cierres y claves candidatas:**
- {id_documento}+ = {id_documento} → {id_documento, titulo, referencia_externa, creado_en, id_requisito}; se aplican {id_documento} → titulo; {id_documento} → referencia_externa; {id_documento} → creado_en; {id_documento} → id_requisito. {}+ = {}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 4 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
No se eliminan dependencias redundantes.

Cubierta resultante: {id_documento} → titulo; {id_documento} → referencia_externa; {id_documento} → creado_en; {id_documento} → id_requisito. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### version_documento

Regla: La combinación documento y versión identifica el contenido y revisión (R07). Atributos: {id_documento, num_version, nombre_archivo, localizador_privado, hash_sha256, cargada_en, vence_en, resultado_revision, revisada_en, observaciones, revisor_id_empleado}.

**F inicial:** {id_documento, num_version} → {nombre_archivo, localizador_privado, hash_sha256, cargada_en, vence_en, resultado_revision, revisada_en, observaciones, revisor_id_empleado}.

**Cierres y claves candidatas:**
- {id_documento, num_version}+ = {id_documento, num_version} → {id_documento, num_version, nombre_archivo, localizador_privado, hash_sha256, cargada_en, vence_en, resultado_revision, revisada_en, observaciones, revisor_id_empleado}; se aplican {id_documento, num_version} → nombre_archivo; {id_documento, num_version} → localizador_privado; {id_documento, num_version} → hash_sha256; {id_documento, num_version} → cargada_en; {id_documento, num_version} → vence_en; {id_documento, num_version} → resultado_revision; {id_documento, num_version} → revisada_en; {id_documento, num_version} → observaciones; {id_documento, num_version} → revisor_id_empleado. {num_version}+ = {num_version}; {id_documento}+ = {id_documento}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 9 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
No se eliminan dependencias redundantes.

Cubierta resultante: {id_documento, num_version} → nombre_archivo; {id_documento, num_version} → localizador_privado; {id_documento, num_version} → hash_sha256; {id_documento, num_version} → cargada_en; {id_documento, num_version} → vence_en; {id_documento, num_version} → resultado_revision; {id_documento, num_version} → revisada_en; {id_documento, num_version} → observaciones; {id_documento, num_version} → revisor_id_empleado. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### factura_comercial

Regla: El subtipo hereda la clave de versión; una sola fila por versión (R08). Atributos: {id_documento, num_version, numero_factura, fecha_factura, emisor, total_declarado, moneda}.

**F inicial:** {id_documento, num_version} → {numero_factura, fecha_factura, emisor, total_declarado, moneda}.

**Cierres y claves candidatas:**
- {id_documento, num_version}+ = {id_documento, num_version} → {id_documento, num_version, numero_factura, fecha_factura, emisor, total_declarado, moneda}; se aplican {id_documento, num_version} → numero_factura; {id_documento, num_version} → fecha_factura; {id_documento, num_version} → emisor; {id_documento, num_version} → total_declarado; {id_documento, num_version} → moneda. {num_version}+ = {num_version}; {id_documento}+ = {id_documento}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 5 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
No se eliminan dependencias redundantes.

Cubierta resultante: {id_documento, num_version} → numero_factura; {id_documento, num_version} → fecha_factura; {id_documento, num_version} → emisor; {id_documento, num_version} → total_declarado; {id_documento, num_version} → moneda. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### pedimento

Regla: El subtipo hereda la clave de versión (R08). Atributos: {id_documento, num_version, referencia_pedimento, clave_documental, fecha_pago, contribuciones_mxn}.

**F inicial:** {id_documento, num_version} → {referencia_pedimento, clave_documental, fecha_pago, contribuciones_mxn}.

**Cierres y claves candidatas:**
- {id_documento, num_version}+ = {id_documento, num_version} → {id_documento, num_version, referencia_pedimento, clave_documental, fecha_pago, contribuciones_mxn}; se aplican {id_documento, num_version} → referencia_pedimento; {id_documento, num_version} → clave_documental; {id_documento, num_version} → fecha_pago; {id_documento, num_version} → contribuciones_mxn. {num_version}+ = {num_version}; {id_documento}+ = {id_documento}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 4 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
No se eliminan dependencias redundantes.

Cubierta resultante: {id_documento, num_version} → referencia_pedimento; {id_documento, num_version} → clave_documental; {id_documento, num_version} → fecha_pago; {id_documento, num_version} → contribuciones_mxn. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### embarque

Regla: Cada identificador representa un embarque; su referencia no se supone única. Atributos: {id_embarque, referencia, modalidad, transportista, salida_prevista, llegada_prevista, llegada_real, estado, id_operacion}.

**F inicial:** {id_embarque} → {referencia, modalidad, transportista, salida_prevista, llegada_prevista, llegada_real, estado, id_operacion}.

**Cierres y claves candidatas:**
- {id_embarque}+ = {id_embarque} → {id_embarque, referencia, modalidad, transportista, salida_prevista, llegada_prevista, llegada_real, estado, id_operacion}; se aplican {id_embarque} → referencia; {id_embarque} → modalidad; {id_embarque} → transportista; {id_embarque} → salida_prevista; {id_embarque} → llegada_prevista; {id_embarque} → llegada_real; {id_embarque} → estado; {id_embarque} → id_operacion. {}+ = {}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 8 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
No se eliminan dependencias redundantes.

Cubierta resultante: {id_embarque} → referencia; {id_embarque} → modalidad; {id_embarque} → transportista; {id_embarque} → salida_prevista; {id_embarque} → llegada_prevista; {id_embarque} → llegada_real; {id_embarque} → estado; {id_embarque} → id_operacion. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### incidencia

Regla: Cada identificador distingue la incidencia de las demás. Atributos: {id_incidencia, descripcion, severidad, bloqueante, reportada_en, resuelta_en, resolucion, estado, id_operacion}.

**F inicial:** {id_incidencia} → {descripcion, severidad, bloqueante, reportada_en, resuelta_en, resolucion, estado, id_operacion}.

**Cierres y claves candidatas:**
- {id_incidencia}+ = {id_incidencia} → {id_incidencia, descripcion, severidad, bloqueante, reportada_en, resuelta_en, resolucion, estado, id_operacion}; se aplican {id_incidencia} → descripcion; {id_incidencia} → severidad; {id_incidencia} → bloqueante; {id_incidencia} → reportada_en; {id_incidencia} → resuelta_en; {id_incidencia} → resolucion; {id_incidencia} → estado; {id_incidencia} → id_operacion. {}+ = {}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 8 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
No se eliminan dependencias redundantes.

Cubierta resultante: {id_incidencia} → descripcion; {id_incidencia} → severidad; {id_incidencia} → bloqueante; {id_incidencia} → reportada_en; {id_incidencia} → resuelta_en; {id_incidencia} → resolucion; {id_incidencia} → estado; {id_incidencia} → id_operacion. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### evento_operacion

Regla: La secuencia es única dentro de la operación. Atributos: {id_operacion, secuencia, tipo_evento, ocurrido_en, estado_resultante, descripcion, actor_id_empleado}.

**F inicial:** {id_operacion, secuencia} → {tipo_evento, ocurrido_en, estado_resultante, descripcion, actor_id_empleado}.

**Cierres y claves candidatas:**
- {id_operacion, secuencia}+ = {id_operacion, secuencia} → {id_operacion, secuencia, tipo_evento, ocurrido_en, estado_resultante, descripcion, actor_id_empleado}; se aplican {id_operacion, secuencia} → tipo_evento; {id_operacion, secuencia} → ocurrido_en; {id_operacion, secuencia} → estado_resultante; {id_operacion, secuencia} → descripcion; {id_operacion, secuencia} → actor_id_empleado. {secuencia}+ = {secuencia}; {id_operacion}+ = {id_operacion}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 5 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
No se eliminan dependencias redundantes.

Cubierta resultante: {id_operacion, secuencia} → tipo_evento; {id_operacion, secuencia} → ocurrido_en; {id_operacion, secuencia} → estado_resultante; {id_operacion, secuencia} → descripcion; {id_operacion, secuencia} → actor_id_empleado. Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

### cliente_telefono

Regla: Un cliente puede tener varios teléfonos; la pareja cliente/teléfono es única. Atributos: {id_cliente, telefono}.

**F inicial:** {id_cliente, telefono} → {}.

**Cierres y claves candidatas:**
- {id_cliente, telefono}+ = {id_cliente, telefono} (sin ampliación); {telefono}+ = {telefono}; {id_cliente}+ = {id_cliente}. Por ello la clave es mínima.

**Cubierta mínima.** Lados derechos simples: 0 DF no triviales. Al quitar un atributo de cualquiera de las claves, el cierre anterior no determina atributos adicionales; no hay sobrantes a la izquierda.
No se eliminan dependencias redundantes.

Cubierta resultante: ∅ (no hay DF no trivial). Cada determinante de la cubierta es una superclave. Por lo tanto, BCNF respecto de F.

No hay otras claves mínimas bajo F: si un conjunto no contiene una de las claves declaradas, no puede activar una DF no trivial; su cierre es el propio conjunto. La conclusión está condicionada a las reglas declaradas; si el negocio impusiera otra DF no trivial, habría que revisar la relación.

**Intercambio con otro equipo:** pendiente de obtener su conjunto F real. Para comparar F y G, calcular X+ con G para cada X→Y de F y comprobar Y⊆X+; repetir intercambiando los conjuntos. Solo si ambas inclusiones se cumplen son equivalentes. No se presenta una comparación ficticia.

## 1.3. Formas normales y ejercicio de descomposición

Las 17 relaciones alcanzan BCNF bajo las DF incondicionales declaradas, como se demuestra en sus cierres. Los atributos son escalares (1FN); BCNF implica 3FN y 2FN. En consecuencia no se altera el esquema productivo para aparentar que había una violación inexistente.

Se crea deliberadamente expediente_crudo con datos existentes de operación, cliente, requisito y tipo documental. Sea O=id_operacion, F=folio, C=id_cliente, R=rfc, N=razon_social, T=id_tipo_documento, D=codigo, M=tipo_nombre, A=obligatorio. La clave (O,T) determina A; O→F,C; F→O; C→R,N; R→C; T→D,M; D→T. Las demás claves candidatas se obtienen sustituyendo O por F y T por D: (O,T), (F,T), (O,D), (F,D). Por ejemplo (O,T)+ = O,T,F,C,D,M,A,R,N. O+ no contiene T y T+ no contiene O; las cuatro parejas son mínimas.

- 1FN: valores atómicos. No cumple 2FN: O→F,C y T→D,M son parciales respecto de (O,T); C→R,N se obtiene además por transitividad.
- Se separa Tipo(T,D,M) por T y Requisito(O,T,A) por (O,T). Se elimina la repetición de datos del tipo por requisito. La relación residual OperacionCliente(O,F,C,R,N) ya está en 2FN.
- Se separa Cliente(C,R,N) de Operacion(O,F,C) por C para eliminar O→C→R,N. Las cuatro relaciones finales están en BCNF: todos los determinantes de las DF anteriores son claves de su relación.

**Reunión sin pérdida:** primero se separa Tipo del resto, intersección {T}; T determina todos los atributos de Tipo. Después se separa Requisito de OperacionCliente, intersección {O}; O determina OperacionCliente. Finalmente Operacion y Cliente comparten {C}; C determina Cliente. Cada paso cumple el criterio binario de reunión sin pérdida. Todas las DF indicadas se conservan en una de las cuatro relaciones, por lo que la cubierta se preserva. Las claves alternativas F y D se conservan con UNIQUE.

**Implementación:** [06_tabla_desnormalizada.sql](migraciones/06_tabla_desnormalizada.sql) crea la tabla a partir de la base poblada, migra por SELECT DISTINCT a tablas normalizadas separadas y comprueba la diferencia simétrica entre el original y su reconstrucción. Si hay una fila perdida o extra, falla. No vuelve a capturar datos. La [05_datos_practica.sql](migraciones/05_datos_practica.sql) agrega datos ficticios sin eliminar los existentes. La [evidencia real](evidencias/normalizacion.txt) registra 24 filas originales y 24 reconstruidas, con diferencia simétrica igual a cero.

## 1.4. Almacén asignado

Ver [almacen-y-formas-normales.md](almacen-y-formas-normales.md).
