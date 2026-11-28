\set ON_ERROR_STOP on
SET search_path TO trazex,public;
SELECT count(*) AS tablas FROM information_schema.tables WHERE table_schema='trazex' AND table_type='BASE TABLE';
SELECT table_name FROM information_schema.tables WHERE table_schema='trazex' AND table_type='BASE TABLE' ORDER BY 1;
SELECT * FROM v_operacion_avance;
DO $$ BEGIN
 IF (SELECT count(*) FROM information_schema.tables WHERE table_schema='trazex' AND table_type='BASE TABLE')<>17 THEN RAISE EXCEPTION 'FALLO: número de tablas incorrecto'; END IF;
 BEGIN INSERT INTO cliente(rfc,razon_social) VALUES('INVALIDO','Prueba'); RAISE EXCEPTION 'FALLO: RFC aceptado'; EXCEPTION WHEN check_violation THEN RAISE NOTICE 'OK RFC inválido: %',SQLERRM; END;
 BEGIN INSERT INTO cliente(rfc,razon_social) VALUES('DEM260101A01','Duplicado'); RAISE EXCEPTION 'FALLO: duplicado aceptado'; EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'OK RFC duplicado: %',SQLERRM; END;
 BEGIN INSERT INTO cliente_telefono VALUES(-1,'5550000000'); RAISE EXCEPTION 'FALLO: referencia inválida aceptada'; EXCEPTION WHEN foreign_key_violation THEN RAISE NOTICE 'OK FK inexistente: %',SQLERRM; END;
 IF EXISTS (SELECT 1 FROM operacion o WHERE NOT EXISTS (SELECT 1 FROM requisito_operacion r WHERE r.id_operacion=o.id_operacion)) THEN RAISE EXCEPTION 'FALLO materialización'; END IF;
 IF has_table_privilege('trazex_app','trazex.cliente','INSERT') OR NOT has_function_privilege('trazex_app','trazex.registrar_cliente(text,text,text)','EXECUTE') THEN RAISE EXCEPTION 'FALLO permisos'; END IF;
 RAISE NOTICE 'OK materialización y permisos';
END $$;
