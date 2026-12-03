# Álgebra relacional — TRAZEX

Se usa la misma muestra de PostgreSQL en SQL y RelaX. No se compara el orden de las filas. La ejecución genera los CSV; las capturas y la comparación quedan pendientes hasta realizarse. En las expresiones se usa la sintaxis de [RelaX](https://relax.mad.uom.gr/help.htm).

## 01. ¿Cuál es el tipo documental con código FAC?

La selección conserva filas que cumplen la condición.

Álgebra relacional:

```text
sigma codigo = 'FAC' (tipo_documento)
```

SQL:

```sql
SELECT * FROM tipo_documento WHERE codigo='FAC';
```

Resultado PostgreSQL: [CSV](evidencias/sql/01.csv) (se genera al ejecutar Docker; archivo evidencias/sql/01.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 01.png en evidencias/relax/.

## 02. ¿Qué categorías documentales existen?

La proyección elimina columnas y duplicados.

Álgebra relacional:

```text
pi categoria_estructural (tipo_documento)
```

SQL:

```sql
SELECT DISTINCT categoria_estructural FROM tipo_documento;
```

Resultado PostgreSQL: [CSV](evidencias/sql/02.csv) (se genera al ejecutar Docker; archivo evidencias/sql/02.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 02.png en evidencias/relax/.

## 03. ¿Cuáles son los folios y destinos de las operaciones hacia Estados Unidos?

Se filtra y luego se eligen columnas.

Álgebra relacional:

```text
pi folio, pais_destino (sigma pais_destino = 'US' (operacion))
```

SQL:

```sql
SELECT DISTINCT folio,pais_destino FROM operacion WHERE pais_destino='US';
```

Resultado PostgreSQL: [CSV](evidencias/sql/03.csv) (se genera al ejecutar Docker; archivo evidencias/sql/03.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 03.png en evidencias/relax/.

## 04. ¿Qué clientes tienen operaciones hacia México o Estados Unidos?

Ambos operandos tienen una columna numérica id_cliente.

Álgebra relacional:

```text
(pi id_cliente (sigma pais_destino = 'MX' (operacion))) union (pi id_cliente (sigma pais_destino = 'US' (operacion)))
```

SQL:

```sql
SELECT id_cliente FROM operacion WHERE pais_destino='MX' UNION SELECT id_cliente FROM operacion WHERE pais_destino='US';
```

Resultado PostgreSQL: [CSV](evidencias/sql/04.csv) (se genera al ejecutar Docker; archivo evidencias/sql/04.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 04.png en evidencias/relax/.

## 05. ¿Qué clientes todavía no tienen una operación?

La diferencia conserva los clientes del primer conjunto que no aparecen en el segundo.

Álgebra relacional:

```text
(pi id_cliente (cliente)) except (pi id_cliente (operacion))
```

SQL:

```sql
SELECT id_cliente FROM cliente EXCEPT SELECT id_cliente FROM operacion;
```

Resultado PostgreSQL: [CSV](evidencias/sql/05.csv) (se genera al ejecutar Docker; archivo evidencias/sql/05.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 05.png en evidencias/relax/.

## 06. ¿Qué clientes tienen teléfono registrado y una operación?

Los operandos son compatibles por nombre y tipo.

Álgebra relacional:

```text
(pi id_cliente (cliente_telefono)) intersect (pi id_cliente (operacion))
```

SQL:

```sql
SELECT id_cliente FROM cliente_telefono INTERSECT SELECT id_cliente FROM operacion;
```

Resultado PostgreSQL: [CSV](evidencias/sql/06.csv) (se genera al ejecutar Docker; archivo evidencias/sql/06.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 06.png en evidencias/relax/.

## 07. ¿Qué combinaciones hipotéticas hay entre los clientes Alfa y Beta y los tipos FAC y PED?

Combina todas las parejas, incluso si nunca hubo un requisito real; por eso suele acompañarse de una condición.

Álgebra relacional:

```text
(pi rfc (sigma rfc = 'DEM260101A01' or rfc = 'DEM260101B02' (cliente))) cross join (pi codigo (sigma codigo = 'FAC' or codigo = 'PED' (tipo_documento)))
```

SQL:

```sql
SELECT DISTINCT c.rfc,t.codigo FROM cliente c CROSS JOIN tipo_documento t WHERE c.rfc IN ('DEM260101A01','DEM260101B02') AND t.codigo IN ('FAC','PED');
```

Resultado PostgreSQL: [CSV](evidencias/sql/07.csv) (se genera al ejecutar Docker; archivo evidencias/sql/07.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 07.png en evidencias/relax/.

## 08. ¿Quién es el cliente titular de cada operación?

La reunión usa el único atributo común id_cliente y descarta clientes sin operación.

Álgebra relacional:

```text
pi folio, razon_social ((pi id_cliente, razon_social (cliente)) join (pi id_cliente, folio (operacion)))
```

SQL:

```sql
SELECT DISTINCT o.folio,c.razon_social FROM cliente c JOIN operacion o USING(id_cliente);
```

Resultado PostgreSQL: [CSV](evidencias/sql/08.csv) (se genera al ejecutar Docker; archivo evidencias/sql/08.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 08.png en evidencias/relax/.

## 09. ¿Qué partidas de al menos 50 unidades pertenecen a cada folio?

La condición combina igualdad de claves y una comparación de cantidad.

Álgebra relacional:

```text
pi operacion.folio, partida.descripcion (operacion join operacion.id_operacion = partida.id_operacion and partida.cantidad >= 50 (partida))
```

SQL:

```sql
SELECT DISTINCT o.folio,p.descripcion FROM operacion o JOIN partida p ON o.id_operacion=p.id_operacion AND p.cantidad>=50;
```

Resultado PostgreSQL: [CSV](evidencias/sql/09.csv) (se genera al ejecutar Docker; archivo evidencias/sql/09.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 09.png en evidencias/relax/.

## 10. ¿Qué folios tiene cada cliente, incluidos los que no tienen operaciones?

Se conservan clientes sin coincidencia, con folio nulo.

Álgebra relacional:

```text
pi rfc, folio ((pi id_cliente, rfc (cliente)) left outer join (pi id_cliente, folio (operacion)))
```

SQL:

```sql
SELECT DISTINCT c.rfc,o.folio FROM cliente c LEFT JOIN operacion o USING(id_cliente);
```

Resultado PostgreSQL: [CSV](evidencias/sql/10.csv) (se genera al ejecutar Docker; archivo evidencias/sql/10.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 10.png en evidencias/relax/.

## 11. ¿Cuántas operaciones hay por país de destino?

Cada país produce una sola fila de resumen.

Álgebra relacional:

```text
gamma pais_destino; count(*)->total (operacion)
```

SQL:

```sql
SELECT pais_destino,COUNT(*) AS total FROM operacion GROUP BY pais_destino;
```

Resultado PostgreSQL: [CSV](evidencias/sql/11.csv) (se genera al ejecutar Docker; archivo evidencias/sql/11.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 11.png en evidencias/relax/.

## 12. ¿Cuántas unidades se registraron por unidad comercial?

No se suman unidades comerciales diferentes.

Álgebra relacional:

```text
gamma unidad_comercial; sum(cantidad)->unidades (partida)
```

SQL:

```sql
SELECT unidad_comercial,SUM(cantidad) AS unidades FROM partida GROUP BY unidad_comercial;
```

Resultado PostgreSQL: [CSV](evidencias/sql/12.csv) (se genera al ejecutar Docker; archivo evidencias/sql/12.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 12.png en evidencias/relax/.

## 13. ¿Qué operaciones requieren todos los tipos FAC y PED?

La división exige que no falte ningún tipo del divisor.

Álgebra relacional:

```text
(pi id_operacion, id_tipo_documento (requisito_operacion)) / (pi id_tipo_documento (sigma codigo = 'FAC' or codigo = 'PED' (tipo_documento)))
```

SQL:

```sql
SELECT DISTINCT r.id_operacion FROM requisito_operacion r WHERE NOT EXISTS (SELECT 1 FROM tipo_documento t WHERE t.codigo IN ('FAC','PED') AND NOT EXISTS (SELECT 1 FROM requisito_operacion x WHERE x.id_operacion=r.id_operacion AND x.id_tipo_documento=t.id_tipo_documento));
```

Resultado PostgreSQL: [CSV](evidencias/sql/13.csv) (se genera al ejecutar Docker; archivo evidencias/sql/13.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 13.png en evidencias/relax/.

## Proyecto asignado: Agua

Las tres consultas 09, 10 y 14, sus expresiones y árboles están en [agua/consultas.md](../agua/consultas.md). Se mantienen las evidencias de ejecución anterior. El contenedor de esta práctica todavía requiere incorporar el respaldo de las tablas de Agua para repetir esas consultas desde un clon limpio.
