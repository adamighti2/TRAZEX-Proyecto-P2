# TRAZEX 4.2-R1 — Dependencias funcionales y normalización
## Alcance de la prueba
Una DF X → Y significa que en toda instancia válida, dos filas iguales en X son iguales en Y. La prueba se basa en la semántica de v4.2, no en observar datos de muestra. No se suponen DF por coincidencia de valores. Las columnas opcionales no se usan como claves candidatas; la prueba clásica se interpreta sobre valores de atributos, y en SQL se implementa la ausencia mediante NULL.
Para cada relación R, se propone como base de DF locales no triviales K → R − K, por cada clave candidata K. Las claves alternativas son obligatorias. La lista no afirma que se conozcan todas las DF de una empresa real: debe validarse con el dominio. No se impone que nombres, folios de facturas, hash o referencias de embarques sean únicos.
## Claves candidatas y DF por relación
|Relación|Claves candidatas (PK primero)|Base de DF locales|FNBC según base|
|---|---|---|---|
|CLIENTE|(id_cliente); (rfc)|(id_cliente) → resto de atributos; (rfc) → resto de atributos|Sí|
|EMPLEADO|(id_empleado); (numero_empleado); (correo_laboral)|(id_empleado) → resto de atributos; (numero_empleado) → resto de atributos; (correo_laboral) → resto de atributos|Sí|
|REGIMEN_ADUANERO|(id_regimen); (clave)|(id_regimen) → resto de atributos; (clave) → resto de atributos|Sí|
|TIPO_DOCUMENTO|(id_tipo_documento); (codigo)|(id_tipo_documento) → resto de atributos; (codigo) → resto de atributos|Sí|
|POLITICA_REQUISITOS|(id_politica); (id_regimen, direccion, numero_version)|(id_politica) → resto de atributos; (id_regimen, direccion, numero_version) → resto de atributos|Sí|
|REGLA_REQUISITO|(id_politica, num_regla); (id_politica, id_tipo_documento)|(id_politica, num_regla) → resto de atributos; (id_politica, id_tipo_documento) → resto de atributos|Sí|
|OPERACION|(id_operacion); (folio)|(id_operacion) → resto de atributos; (folio) → resto de atributos|Sí|
|PARTIDA|(id_operacion, num_partida)|(id_operacion, num_partida) → resto de atributos|Sí|
|REQUISITO_OPERACION|(id_requisito); (id_operacion, id_tipo_documento)|(id_requisito) → resto de atributos; (id_operacion, id_tipo_documento) → resto de atributos|Sí|
|DOCUMENTO|(id_documento)|(id_documento) → resto de atributos|Sí|
|VERSION_DOCUMENTO|(id_documento, num_version)|(id_documento, num_version) → resto de atributos|Sí|
|FACTURA_COMERCIAL|(id_documento, num_version)|(id_documento, num_version) → resto de atributos|Sí|
|PEDIMENTO|(id_documento, num_version)|(id_documento, num_version) → resto de atributos|Sí|
|EMBARQUE|(id_embarque)|(id_embarque) → resto de atributos|Sí|
|INCIDENCIA|(id_incidencia)|(id_incidencia) → resto de atributos|Sí|
|EVENTO_OPERACION|(id_operacion, secuencia)|(id_operacion, secuencia) → resto de atributos|Sí|
|CLIENTE_TELEFONO|(id_cliente, telefono)|(id_cliente, telefono) → ∅ (sin DF no trivial)|Sí|
## Demostración de claves y FNBC
Para cada K de la tabla anterior, K⁺ = R por sus DF; al quitar cualquier atributo de K, no se contiene ninguna clave candidata completa, por lo que la clausura no crece hasta R. Se comprobó programáticamente. No existen otras claves mínimas bajo esta base: un conjunto que no contiene ninguna K no activa ninguna DF no trivial. Para cualquier X → Y no trivial deducible, X debe contener una K completa y por tanto X⁺ = R; X es superclave. Así todas las relaciones satisfacen FNBC (y por implicación 3FN y 2FN) respecto de las DF declaradas. En CLIENTE_TELEFONO todos los atributos integran la clave y no hay DF no triviales.
## Decisión representativa para la exposición: separar expediente, tipo y política
Considérese una relación de trabajo U que mezcla atributos de OPERACION, REQUISITO_OPERACION, TIPO_DOCUMENTO y POLITICA_REQUISITOS, a partir de una reunión de esos cuatro componentes. Abreviaturas: O=id_operacion, T=id_tipo_documento, Q=id_requisito, P=id_politica; F=folio; N=nombre de tipo; C=codigo de tipo; G=categoria_estructural; D=direccion; V=numero_version; R=id_regimen; A=obligatorio y M=cantidad_minima del requisito; se conservan los demás atributos de las cuatro tablas como grupos separados.
Claves candidatas de U: {Q}, {O,T}, {F,T}, {O,C}, {F,C}. Se obtienen de Q → O,T; O → F,P y datos de operación; F → O; T → C,N,G; C → T; P → R,D,V y datos de política; (R,D,V) → P; (O,T) → Q,A,M y demás datos de requisito. No hay clave alternativa basada solo en política porque múltiples operaciones pueden compartirla.
1FN: cada columna contiene un valor escalar. Los teléfonos del cliente no están en U; en el esquema general se descomponen a CLIENTE_TELEFONO.
2FN: O → P (y otros atributos no primos de operación) y T → N,G (atributos no primos de tipo) son dependencias parciales de la clave compuesta O,T. Se separa REQUISITO_OPERACION de los grupos de operación y tipo. Se elimina la anomalía de modificar el nombre del tipo en cada requisito.
3FN: en la relación residual de operación con política, O → P → D,V,R. P no es superclave de esa relación y D,V,R no son primos; separar POLITICA_REQUISITOS elimina la dependencia transitiva. En la relación de tipo, T y C son claves; en política, P y (R,D,V) son claves; en operación O y F son claves; en requisito Q y (O,T) son claves. Por el criterio de determinantes de la base, las cuatro relaciones alcanzan FNBC.
Reunión sin pérdida: separar tipo por T (T es clave del tipo), política por P (P clave de política) y operación por O (O clave de operación) cumple en cada paso el criterio de intersección que determina una de las relaciones. U se recupera con REQUISITO_OPERACION JOIN OPERACION JOIN TIPO_DOCUMENTO JOIN POLITICA_REQUISITOS por sus FK. Todas las DF de la base indicada se conservan en alguna tabla. La relación universal U es ilustrativa; no se afirma que haya existido una tabla previa en PostgreSQL.
## Redundancias deliberadas y límites
R04: obligatorio y cantidad_minima de requisitos POLITICA replican valores de regla inmutable. En la relación REQUISITO_OPERACION no existe id_politica y una operación admite también requisitos MANUAL: no se deduce una DF local de determinante no clave. En la reunión restringida a POLITICA sí se cumple (id_politica, id_tipo_documento) → obligatorio,cantidad_minima. Se conserva materialización histórica por diseño; validar igualdad con regla al abrir y bloquear cambios. Una alternativa futura sería derivar los valores de la regla en una vista y guardar solo excepciones; aumentaría complejidad de consultas y modificaría el diseño del prototipo.
R13: estado de operación y estado_resultante del último evento son redundancia entre relaciones; mantenerlos en una sola transacción. No son violaciones locales de FNBC. El hash permite duplicación entre versiones del mismo documento y entre requisitos distintos; su restricción cruza DOCUMENTO y VERSION_DOCUMENTO. No se declara hash como clave.
FNBC no garantiza cardinalidades mínimas del padre, ausencia de ciclos, restricciones de especialización, reglas temporales ni integridad transaccional. Estas propiedades requieren restricciones adicionales y pruebas de integridad y concurrencia; no se deducen de FNBC. Si aparecen DF adicionales tras validar el negocio, reabrir únicamente la relación afectada.
