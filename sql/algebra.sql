\set ON_ERROR_STOP on
BEGIN;
CREATE TEMP VIEW C AS SELECT rfc, razon_social FROM trazex.cliente WHERE rfc IN ('DEM260101A01','DEM260101B02','DEM260101C03');
CREATE TEMP VIEW O AS SELECT o.folio,c.rfc,o.estado FROM trazex.operacion o JOIN trazex.cliente c USING(id_cliente) WHERE o.folio='TRX-DEMO-001';
CREATE TEMP VIEW R AS SELECT o.folio,t.codigo FROM trazex.requisito_operacion r JOIN trazex.operacion o USING(id_operacion) JOIN trazex.tipo_documento t USING(id_tipo_documento) WHERE o.folio='TRX-DEMO-001' AND r.obligatorio AND t.codigo IN ('FAC','PED','EMP');
CREATE TEMP VIEW T AS SELECT codigo,categoria_estructural AS categoria FROM trazex.tipo_documento WHERE codigo IN ('FAC','PED','EMP');
\echo 1. Selección
SELECT * FROM C WHERE rfc='DEM260101A01';
\echo 2. Proyección
SELECT DISTINCT categoria FROM T;
\echo 3. Unión
SELECT rfc FROM C WHERE rfc='DEM260101A01' UNION SELECT rfc FROM O;
\echo 4. Intersección
SELECT rfc FROM C INTERSECT SELECT rfc FROM O;
\echo 5. Diferencia
SELECT rfc FROM C EXCEPT SELECT rfc FROM O;
\echo 6. Producto
SELECT C.rfc,T.codigo FROM C CROSS JOIN T;
\echo 7. Reunión
SELECT DISTINCT O.folio,C.razon_social,O.estado FROM C JOIN O USING(rfc);
\echo 8. Agrupación
SELECT folio,COUNT(*) AS total FROM R GROUP BY folio;
\echo 9. División
SELECT DISTINCT a.folio FROM R a WHERE NOT EXISTS (SELECT 1 FROM T t WHERE NOT EXISTS (SELECT 1 FROM R b WHERE b.folio=a.folio AND b.codigo=t.codigo));
ROLLBACK;
