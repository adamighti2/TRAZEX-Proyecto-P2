\set ON_ERROR_STOP on
BEGIN;
SET search_path TO trazex,public;
CREATE SCHEMA IF NOT EXISTS practica68;
-- Construcción deliberada a partir de datos existentes, no captura manual.
CREATE TABLE IF NOT EXISTS practica68.expediente_crudo AS
SELECT o.id_operacion,o.folio,o.id_cliente,c.rfc,c.razon_social,r.id_tipo_documento,t.codigo,t.nombre AS tipo_nombre,r.obligatorio
FROM operacion o JOIN cliente c USING(id_cliente) JOIN requisito_operacion r USING(id_operacion) JOIN tipo_documento t USING(id_tipo_documento);
CREATE TABLE IF NOT EXISTS practica68.cliente AS SELECT DISTINCT id_cliente,rfc,razon_social FROM practica68.expediente_crudo;
CREATE TABLE IF NOT EXISTS practica68.operacion AS SELECT DISTINCT id_operacion,folio,id_cliente FROM practica68.expediente_crudo;
CREATE TABLE IF NOT EXISTS practica68.tipo AS SELECT DISTINCT id_tipo_documento,codigo,tipo_nombre FROM practica68.expediente_crudo;
CREATE TABLE IF NOT EXISTS practica68.requisito AS SELECT DISTINCT id_operacion,id_tipo_documento,obligatorio FROM practica68.expediente_crudo;
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_constraint WHERE conrelid='practica68.cliente'::regclass AND contype='p') THEN
 ALTER TABLE practica68.cliente ADD PRIMARY KEY(id_cliente), ADD UNIQUE(rfc);
 ALTER TABLE practica68.operacion ADD PRIMARY KEY(id_operacion), ADD UNIQUE(folio), ADD FOREIGN KEY(id_cliente) REFERENCES practica68.cliente(id_cliente);
 ALTER TABLE practica68.tipo ADD PRIMARY KEY(id_tipo_documento), ADD UNIQUE(codigo);
 ALTER TABLE practica68.requisito ADD PRIMARY KEY(id_operacion,id_tipo_documento), ADD FOREIGN KEY(id_operacion) REFERENCES practica68.operacion(id_operacion), ADD FOREIGN KEY(id_tipo_documento) REFERENCES practica68.tipo(id_tipo_documento);
 END IF;
END $$;
CREATE OR REPLACE VIEW practica68.reconstruccion AS
SELECT o.id_operacion,o.folio,o.id_cliente,c.rfc,c.razon_social,r.id_tipo_documento,t.codigo,t.tipo_nombre,r.obligatorio
FROM practica68.requisito r JOIN practica68.operacion o USING(id_operacion) JOIN practica68.cliente c USING(id_cliente) JOIN practica68.tipo t USING(id_tipo_documento);
DO $$ BEGIN
 IF EXISTS((SELECT * FROM practica68.expediente_crudo EXCEPT SELECT * FROM practica68.reconstruccion) UNION ALL (SELECT * FROM practica68.reconstruccion EXCEPT SELECT * FROM practica68.expediente_crudo)) THEN RAISE EXCEPTION 'Descomposicion con perdida'; END IF;
END $$;
SELECT count(*) AS filas_originales FROM practica68.expediente_crudo;
SELECT count(*) AS filas_reconstruidas FROM practica68.reconstruccion;
COMMIT;
