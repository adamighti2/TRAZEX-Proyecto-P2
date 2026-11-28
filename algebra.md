# Práctica integrada: álgebra relacional — TRAZEX

## Datos y método
Grupo [trazex.group.txt](relax/trazex.group.txt). Las relaciones C, O, R y T son proyecciones y reuniones de las filas sintéticas de `sql/03_carga.sql` con claves naturales estables. No representan el contenido completo de la base. La carga inicial crea exactamente los datos de esta muestra; si se modifica una de esas filas, habrá que actualizar el grupo.

Abrir [RelaX](https://relax.mad.uom.gr/calc.htm?lang=es), Editor de grupo, pegar el archivo y usar el grupo en el editor. Pegar una expresión por vez y ejecutar. Para SQL sobre PostgreSQL, ejecutar `sql/algebra.sql` desde el contenedor mediante `docker compose exec -T db psql -U trazex_admin -d trazex -f /algebra.sql`.

Los resultados de referencia, calculados inicialmente en SQLite, fueron cotejados con la [ejecución real de los nueve ejercicios en PostgreSQL](evidencias/algebra.txt) y coinciden. La consulta representativa 7 se ejecutó también en RelaX: produjo una fila con TRX-DEMO-001, Cliente demostración Alfa y el estado EN_GESTION (el traductor del navegador alteraba visualmente el texto del estado). La captura fue revisada en el chat; no está incorporada al repositorio. La comparación es por conjunto de filas, sin exigir orden.

Normalización: [normalizacion.md](normalizacion.md).

## 1. Selección
¿Qué cliente tiene el RFC de Alfa?

**RelaX**
```text
sigma rfc = 'DEM260101A01' (C)
```

**SQL equivalente**
```sql
SELECT * FROM C WHERE rfc='DEM260101A01';
```

**Resultado de referencia sobre la muestra**

| rfc | razon_social |
| --- | --- |
| DEM260101A01 | Cliente demostración Alfa |

## 2. Proyección
¿Qué categorías documentales existen?

**RelaX**
```text
pi categoria (T)
```

**SQL equivalente**
```sql
SELECT DISTINCT categoria FROM T;
```

**Resultado de referencia sobre la muestra**

| categoria |
| --- |
| FACTURA |
| PEDIMENTO |
| GENERICO |

## 3. Unión
¿Qué clientes son Alfa o tienen una operación?

**RelaX**
```text
(pi rfc (sigma rfc = 'DEM260101A01' (C))) union (pi rfc (O))
```

**SQL equivalente**
```sql
SELECT rfc FROM C WHERE rfc='DEM260101A01' UNION SELECT rfc FROM O;
```

**Resultado de referencia sobre la muestra**

| rfc |
| --- |
| DEM260101A01 |

## 4. Intersección
¿Qué clientes aparecen tanto en el catálogo como en las operaciones?

**RelaX**
```text
(pi rfc (C)) intersect (pi rfc (O))
```

**SQL equivalente**
```sql
SELECT rfc FROM C INTERSECT SELECT rfc FROM O;
```

**Resultado de referencia sobre la muestra**

| rfc |
| --- |
| DEM260101A01 |

## 5. Diferencia
¿Qué clientes no tienen una operación en la muestra?

**RelaX**
```text
(pi rfc (C)) except (pi rfc (O))
```

**SQL equivalente**
```sql
SELECT rfc FROM C EXCEPT SELECT rfc FROM O;
```

**Resultado de referencia sobre la muestra**

| rfc |
| --- |
| DEM260101B02 |
| DEM260101C03 |

## 6. Producto
¿Cuáles son las combinaciones posibles entre clientes y tipos documentales?

**RelaX**
```text
(pi rfc (C)) cross join (pi codigo (T))
```

**SQL equivalente**
```sql
SELECT C.rfc,T.codigo FROM C CROSS JOIN T;
```

**Resultado de referencia sobre la muestra**

| rfc | codigo |
| --- | --- |
| DEM260101A01 | FAC |
| DEM260101A01 | PED |
| DEM260101A01 | EMP |
| DEM260101B02 | FAC |
| DEM260101B02 | PED |
| DEM260101B02 | EMP |
| DEM260101C03 | FAC |
| DEM260101C03 | PED |
| DEM260101C03 | EMP |

## 7. Reunión
¿Quién es el cliente titular de cada operación?

**RelaX**
```text
pi folio, razon_social, estado (C join O)
```

**SQL equivalente**
```sql
SELECT DISTINCT O.folio,C.razon_social,O.estado FROM C JOIN O USING(rfc);
```

**Resultado de referencia sobre la muestra**

| folio | razon_social | estado |
| --- | --- | --- |
| TRX-DEMO-001 | Cliente demostración Alfa | EN_GESTION |

## 8. Agrupación
¿Cuántos tipos documentales obligatorios tiene la operación?

**RelaX**
```text
gamma folio; count(*)->total (R)
```

**SQL equivalente**
```sql
SELECT folio,COUNT(*) AS total FROM R GROUP BY folio;
```

**Resultado de referencia sobre la muestra**

| folio | total |
| --- | --- |
| TRX-DEMO-001 | 3 |

## 9. División
¿Qué operaciones requieren los tres tipos de documento de la muestra?

**RelaX**
```text
(R) / (pi codigo (T))
```

**SQL equivalente**
```sql
SELECT DISTINCT a.folio FROM R a WHERE NOT EXISTS (SELECT 1 FROM T t WHERE NOT EXISTS (SELECT 1 FROM R b WHERE b.folio=a.folio AND b.codigo=t.codigo));
```

**Resultado de referencia sobre la muestra**

| folio |
| --- |
| TRX-DEMO-001 |

## Consulta para exponer
Usar la reunión (7): combina C y O por su único atributo común, `rfc`. Devuelve `TRX-DEMO-001 | Cliente demostración Alfa | EN_GESTION` si se conserva la carga. En PostgreSQL las relaciones de trabajo se construyen a partir de las tablas reales. El `DISTINCT` iguala la semántica de conjuntos de RelaX.

La división (9) pregunta por requisitos asignados, no por documentos entregados ni aprobados. Su SQL usa doble NOT EXISTS; ese SQL se ejecuta en PostgreSQL, no se necesita que el traductor SQL de RelaX lo acepte.

Referencia de sintaxis: [ayuda de RelaX](https://relax.mad.uom.gr/help.htm).
