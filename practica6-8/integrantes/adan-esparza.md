# Trabajo individual — Esparza Ramón Fernando Adán

Borrador para revisión y explicación personal del integrante. Consultas adicionales a las trece de la práctica.

## 14. ¿Qué tipos documentales se usan en requisitos y cuáles aún no se utilizan?

Los tipos no utilizados aparecen con requisito nulo.

Álgebra relacional:

```text
pi codigo, id_requisito ((pi id_tipo_documento, codigo (tipo_documento)) left outer join (pi id_tipo_documento, id_requisito (requisito_operacion)))
```

SQL:

```sql
SELECT DISTINCT t.codigo,r.id_requisito FROM tipo_documento t LEFT JOIN requisito_operacion r USING(id_tipo_documento);
```

Resultado PostgreSQL: [CSV](../evidencias/sql/14.csv) (se genera al ejecutar Docker; para el documento principal, la ruta es evidencias/sql/14.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 14.png en evidencias/relax/.

## 15. ¿Cuántos embarques existen por modalidad de transporte?

Se cuentan embarques por modalidad.

Álgebra relacional:

```text
gamma modalidad; count(*)->total (embarque)
```

SQL:

```sql
SELECT modalidad,COUNT(*) AS total FROM embarque GROUP BY modalidad;
```

Resultado PostgreSQL: [CSV](../evidencias/sql/15.csv) (se genera al ejecutar Docker; para el documento principal, la ruta es evidencias/sql/15.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 15.png en evidencias/relax/.

## 16. ¿Qué operaciones tienen incidencias de severidad alta?

Primero se filtran incidencias y después se eliminan identificadores repetidos.

Álgebra relacional:

```text
pi id_operacion (sigma severidad = 'ALTA' (incidencia))
```

SQL:

```sql
SELECT DISTINCT id_operacion FROM incidencia WHERE severidad='ALTA';
```

Resultado PostgreSQL: [CSV](../evidencias/sql/16.csv) (se genera al ejecutar Docker; para el documento principal, la ruta es evidencias/sql/16.csv).

Captura de RelaX: pendiente de ejecución y cotejo. Guardar como 16.png en evidencias/relax/.

## Descomposición que debo poder explicar

En expediente_crudo se repetían los datos del cliente y del tipo de documento cada vez que aparecía un requisito. El ejercicio se separó en cliente, operación, tipo y requisito. Cada tabla conserva su clave; los identificadores permiten volver a unirlas. La migración compara las filas en ambos sentidos con EXCEPT para comprobar que la reconstrucción no perdió ni inventó registros. Esta explicación debe revisarse y explicarse en clase con palabras propias.
