\set ON_ERROR_STOP on
BEGIN;
SET search_path TO trazex, public;
CREATE INDEX IF NOT EXISTS ix_operacion_cliente ON operacion(id_cliente);
CREATE INDEX IF NOT EXISTS ix_documento_requisito ON documento(id_requisito);
CREATE INDEX IF NOT EXISTS ix_version_hash ON version_documento(hash_sha256);
CREATE INDEX IF NOT EXISTS ix_incidencia_operacion ON incidencia(id_operacion);
CREATE OR REPLACE VIEW v_partida_valor AS SELECT p.*,cantidad*valor_unitario AS valor_partida FROM partida p;
CREATE OR REPLACE VIEW v_documento_actual AS
 SELECT d.id_documento,d.id_requisito,v.num_version,v.hash_sha256,
 CASE WHEN v.num_version IS NULL THEN 'SIN_VERSION'
 WHEN v.resultado_revision='APROBADA' AND v.vence_en<=CURRENT_TIMESTAMP THEN 'VENCIDA'
 ELSE v.resultado_revision END AS estado_validacion_actual
 FROM documento d LEFT JOIN LATERAL (SELECT * FROM version_documento v WHERE v.id_documento=d.id_documento ORDER BY num_version DESC LIMIT 1) v ON true;
CREATE OR REPLACE VIEW v_requisito_avance AS
 SELECT r.id_requisito,r.id_operacion,r.id_tipo_documento,r.obligatorio,r.cantidad_minima,
 count(DISTINCT d.id_documento) FILTER (WHERE d.estado_validacion_actual='APROBADA') AS validos,
 count(DISTINCT d.id_documento) FILTER (WHERE d.estado_validacion_actual='APROBADA')>=r.cantidad_minima AS satisfecho
 FROM requisito_operacion r LEFT JOIN v_documento_actual d USING(id_requisito)
 GROUP BY r.id_requisito,r.id_operacion,r.id_tipo_documento,r.obligatorio,r.cantidad_minima;
CREATE OR REPLACE VIEW v_operacion_avance AS
 SELECT o.id_operacion,o.folio,o.estado,count(r.id_requisito) FILTER(WHERE r.obligatorio) AS obligatorios,
 count(r.id_requisito) FILTER(WHERE r.obligatorio AND r.satisfecho) AS satisfechos,
 round(100.0*(count(r.id_requisito) FILTER(WHERE r.obligatorio AND r.satisfecho))/nullif(count(r.id_requisito) FILTER(WHERE r.obligatorio),0),2) AS avance_documental
 FROM operacion o LEFT JOIN v_requisito_avance r USING(id_operacion) GROUP BY o.id_operacion,o.folio,o.estado;
CREATE OR REPLACE FUNCTION abrir_operacion(p_folio text,p_cliente bigint,p_empleado bigint,p_politica bigint,p_pais char(2)) RETURNS bigint
LANGUAGE plpgsql SET search_path=trazex,pg_temp AS $$
DECLARE nuevo bigint; fecha date := (CURRENT_TIMESTAMP AT TIME ZONE 'America/Mexico_City')::date;
BEGIN
 PERFORM 1 FROM politica_requisitos WHERE id_politica=p_politica AND estado='PUBLICADA' AND vigente_desde<=fecha AND (vigente_hasta IS NULL OR vigente_hasta>fecha) FOR SHARE;
 IF NOT FOUND THEN RAISE EXCEPTION 'Política no vigente/publicada'; END IF;
 IF NOT EXISTS(SELECT 1 FROM regla_requisito WHERE id_politica=p_politica AND obligatorio) THEN RAISE EXCEPTION 'Política sin reglas obligatorias'; END IF;
 IF NOT EXISTS(SELECT 1 FROM empleado WHERE id_empleado=p_empleado AND activo) OR NOT EXISTS(SELECT 1 FROM cliente WHERE id_cliente=p_cliente AND activo) THEN RAISE EXCEPTION 'Cliente o empleado inactivo/inexistente'; END IF;
 INSERT INTO operacion(folio,abierta_en,pais_destino,estado,id_cliente,responsable_id_empleado,id_politica) VALUES(p_folio,CURRENT_TIMESTAMP,p_pais,'EN_GESTION',p_cliente,p_empleado,p_politica) RETURNING id_operacion INTO nuevo;
 INSERT INTO requisito_operacion(origen,obligatorio,cantidad_minima,id_operacion,id_tipo_documento) SELECT 'POLITICA',obligatorio,cantidad_minima,nuevo,id_tipo_documento FROM regla_requisito WHERE id_politica=p_politica;
 INSERT INTO evento_operacion(id_operacion,secuencia,tipo_evento,ocurrido_en,estado_resultante,descripcion,actor_id_empleado) VALUES(nuevo,1,'APERTURA',CURRENT_TIMESTAMP,'EN_GESTION','Apertura con requisitos materializados',p_empleado);
 RETURN nuevo;
END $$;
CREATE OR REPLACE FUNCTION comprobar_requisitos() RETURNS trigger LANGUAGE plpgsql SET search_path=trazex,pg_temp AS $$
DECLARE oid bigint; pid bigint;
BEGIN
 IF TG_OP='DELETE' THEN oid:=OLD.id_operacion; ELSE oid:=NEW.id_operacion; END IF;
 IF TG_OP='UPDATE' AND TG_TABLE_NAME='requisito_operacion' AND NEW.id_operacion<>OLD.id_operacion THEN RAISE EXCEPTION 'No se permite trasladar requisitos'; END IF;
 SELECT id_politica INTO pid FROM operacion WHERE id_operacion=oid;
 IF NOT FOUND THEN RETURN NULL; END IF;
 IF NOT EXISTS(SELECT 1 FROM regla_requisito WHERE id_politica=pid AND obligatorio) OR EXISTS (
 SELECT 1 FROM regla_requisito rr WHERE rr.id_politica=pid AND NOT EXISTS (
 SELECT 1 FROM requisito_operacion r WHERE r.id_operacion=oid AND r.id_tipo_documento=rr.id_tipo_documento AND r.origen='POLITICA' AND r.obligatorio=rr.obligatorio AND r.cantidad_minima=rr.cantidad_minima)) OR EXISTS (
 SELECT 1 FROM requisito_operacion r WHERE r.id_operacion=oid AND r.origen='POLITICA' AND NOT EXISTS (SELECT 1 FROM regla_requisito rr WHERE rr.id_politica=pid AND rr.id_tipo_documento=r.id_tipo_documento)) THEN
 RAISE EXCEPTION 'Requisitos de la operación no coinciden con la política' USING ERRCODE='23514'; END IF;
 RETURN NULL;
END $$;
DROP TRIGGER IF EXISTS ct_operacion_requisitos ON operacion;
CREATE CONSTRAINT TRIGGER ct_operacion_requisitos AFTER INSERT OR UPDATE ON operacion DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION comprobar_requisitos();
DROP TRIGGER IF EXISTS ct_requisito_integridad ON requisito_operacion;
CREATE CONSTRAINT TRIGGER ct_requisito_integridad AFTER INSERT OR UPDATE OR DELETE ON requisito_operacion DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION comprobar_requisitos();
CREATE OR REPLACE FUNCTION comprobar_subtipo() RETURNS trigger LANGUAGE plpgsql SET search_path=trazex,pg_temp AS $$
DECLARE did bigint; nv integer; cat text; fac boolean; ped boolean;
BEGIN
 IF TG_OP='DELETE' THEN did:=OLD.id_documento;nv:=OLD.num_version; ELSE did:=NEW.id_documento;nv:=NEW.num_version; END IF;
 SELECT t.categoria_estructural INTO cat FROM version_documento v JOIN documento d USING(id_documento) JOIN requisito_operacion r USING(id_requisito) JOIN tipo_documento t USING(id_tipo_documento) WHERE v.id_documento=did AND v.num_version=nv;
 IF NOT FOUND THEN RETURN NULL; END IF;
 SELECT EXISTS(SELECT 1 FROM factura_comercial WHERE id_documento=did AND num_version=nv), EXISTS(SELECT 1 FROM pedimento WHERE id_documento=did AND num_version=nv) INTO fac,ped;
 IF fac<>(cat='FACTURA') OR ped<>(cat='PEDIMENTO') THEN RAISE EXCEPTION 'Subtipo documental incompatible' USING ERRCODE='23514'; END IF;
 RETURN NULL;
END $$;
DO $$ DECLARE n text; BEGIN FOREACH n IN ARRAY ARRAY['version_documento','factura_comercial','pedimento'] LOOP
 EXECUTE format('DROP TRIGGER IF EXISTS ct_subtipo ON %I',n);
 EXECUTE format('CREATE CONSTRAINT TRIGGER ct_subtipo AFTER INSERT OR UPDATE OR DELETE ON %I DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION comprobar_subtipo()',n);
END LOOP; END $$;
CREATE OR REPLACE FUNCTION cerrar_operacion(p_id bigint,p_actor bigint) RETURNS void LANGUAGE plpgsql SET search_path=trazex,pg_temp AS $$
DECLARE est text;
BEGIN
 SELECT estado INTO est FROM operacion WHERE id_operacion=p_id FOR UPDATE;
 IF NOT FOUND OR est<>'EN_GESTION' THEN RAISE EXCEPTION 'Operación inexistente o fuera de gestión'; END IF;
 IF NOT EXISTS (SELECT 1 FROM empleado WHERE id_empleado=p_actor AND activo) THEN RAISE EXCEPTION 'Actor inactivo/inexistente'; END IF;
 IF NOT EXISTS(SELECT 1 FROM partida WHERE id_operacion=p_id) OR NOT EXISTS(SELECT 1 FROM requisito_operacion WHERE id_operacion=p_id AND obligatorio) OR EXISTS(SELECT 1 FROM v_requisito_avance WHERE id_operacion=p_id AND obligatorio AND NOT satisfecho) OR EXISTS(SELECT 1 FROM incidencia WHERE id_operacion=p_id AND bloqueante AND estado='ABIERTA') THEN RAISE EXCEPTION 'Cierre bloqueado: partidas, documentos o incidencias pendientes'; END IF;
 UPDATE operacion SET estado='CERRADA' WHERE id_operacion=p_id;
 INSERT INTO evento_operacion(id_operacion,secuencia,tipo_evento,ocurrido_en,estado_resultante,descripcion,actor_id_empleado) SELECT p_id,coalesce(max(secuencia),0)+1,'CIERRE',CURRENT_TIMESTAMP,'CERRADA','Cierre con comprobación de requisitos',p_actor FROM evento_operacion WHERE id_operacion=p_id;
END $$;
REVOKE ALL ON FUNCTION cerrar_operacion(bigint,bigint) FROM PUBLIC;
CREATE OR REPLACE FUNCTION registrar_cliente(p_rfc text,p_razon text,p_correo text) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path=trazex,pg_temp AS $$
DECLARE nuevo bigint;
BEGIN
 IF p_razon IS NULL OR btrim(p_razon)='' THEN RAISE EXCEPTION 'Razón social requerida' USING ERRCODE='23514'; END IF;
 INSERT INTO cliente(rfc,razon_social,correo) VALUES(upper(btrim(p_rfc)),btrim(p_razon),nullif(lower(btrim(p_correo)),'')) RETURNING id_cliente INTO nuevo;
 RETURN nuevo;
END $$;
REVOKE ALL ON FUNCTION registrar_cliente(text,text,text) FROM PUBLIC;
REVOKE ALL ON FUNCTION abrir_operacion(text,bigint,bigint,bigint,char) FROM PUBLIC;
COMMIT;
