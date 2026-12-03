\set ON_ERROR_STOP on
BEGIN;
SET search_path TO trazex,public;
-- Datos adicionales ficticios; se conservan los de las prácticas anteriores.
DO $$
DECLARE i int; cl bigint; emp bigint; rg bigint; pol bigint; op bigint; td bigint; req record; doc bigint; cod text;
BEGIN
 FOR i IN 1..7 LOOP
  INSERT INTO tipo_documento(codigo,nombre,categoria_estructural) VALUES ('P68T'||i,'Documento de prueba '||i,'GENERICO') ON CONFLICT(codigo) DO NOTHING;
 END LOOP;
 FOR i IN 1..12 LOOP
  INSERT INTO cliente(rfc,razon_social,correo) VALUES ('PRA261201'||lpad(i::text,3,'0'),'Cliente practica '||i,'cliente'||i||'@example.invalid') ON CONFLICT(rfc) DO NOTHING;
 END LOOP;
 FOR i IN 1..11 LOOP
  SELECT id_cliente INTO cl FROM cliente WHERE rfc='PRA261201'||lpad(i::text,3,'0');
  INSERT INTO empleado(numero_empleado,nombre,correo_laboral,puesto) VALUES ('P68E'||i,'Empleado practica '||i,'p68e'||i||'@example.invalid','Ejecutivo') ON CONFLICT(numero_empleado) DO NOTHING;
  SELECT id_empleado INTO emp FROM empleado WHERE numero_empleado='P68E'||i;
  INSERT INTO regimen_aduanero(clave,nombre) VALUES ('P68R'||i,'Regimen ficticio '||i) ON CONFLICT(clave) DO NOTHING;
  SELECT id_regimen INTO rg FROM regimen_aduanero WHERE clave='P68R'||i;
  INSERT INTO politica_requisitos(direccion,numero_version,vigente_desde,id_regimen) VALUES (CASE WHEN i%2=0 THEN 'EXP' ELSE 'IMP' END,1,'2020-01-01',rg) ON CONFLICT(id_regimen,direccion,numero_version) DO NOTHING;
  SELECT id_politica INTO pol FROM politica_requisitos WHERE id_regimen=rg;
  FOR cod IN SELECT codigo FROM tipo_documento WHERE codigo='FAC' OR (codigo='PED' AND i<=10) ORDER BY codigo LOOP
   SELECT id_tipo_documento INTO td FROM tipo_documento WHERE codigo=cod;
   INSERT INTO regla_requisito(id_politica,num_regla,obligatorio,cantidad_minima,fundamento,id_tipo_documento) VALUES(pol,CASE WHEN cod='FAC' THEN 1 ELSE 2 END,true,1,'Regla ficticia de clase',td) ON CONFLICT DO NOTHING;
  END LOOP;
  UPDATE politica_requisitos SET estado='PUBLICADA' WHERE id_politica=pol AND estado='BORRADOR';
  SELECT id_operacion INTO op FROM operacion WHERE folio='TRX-P68-'||lpad(i::text,2,'0');
  IF op IS NULL THEN
   op:=abrir_operacion('TRX-P68-'||lpad(i::text,2,'0'),cl,emp,pol,CASE WHEN i%2=0 THEN 'US' ELSE 'MX' END::char(2));
   INSERT INTO partida(id_operacion,num_partida,descripcion,pais_origen,cantidad,unidad_comercial,valor_unitario,moneda) VALUES(op,1,'Mercancia ficticia '||i,'CN',i*10,'PIEZA',100+i*5,'USD');
   INSERT INTO cliente_telefono VALUES(cl,'550000'||lpad(i::text,4,'0')) ON CONFLICT DO NOTHING;
   INSERT INTO embarque(referencia,modalidad,transportista,estado,id_operacion) VALUES('EM-P68-'||i,'TERRESTRE','Transportista ficticio','PLANIFICADO',op);
   INSERT INTO incidencia(descripcion,severidad,bloqueante,reportada_en,id_operacion) VALUES('Incidencia de prueba '||i,CASE WHEN i%2=0 THEN 'ALTA' ELSE 'BAJA' END,false,CURRENT_TIMESTAMP,op);
   FOR req IN SELECT r.id_requisito,t.codigo FROM requisito_operacion r JOIN tipo_documento t USING(id_tipo_documento) WHERE r.id_operacion=op LOOP
    INSERT INTO documento(titulo,creado_en,id_requisito) VALUES('Documento '||req.codigo||' '||i,CURRENT_TIMESTAMP,req.id_requisito) RETURNING id_documento INTO doc;
    INSERT INTO version_documento(id_documento,num_version,nombre_archivo,localizador_privado,hash_sha256,cargada_en) VALUES(doc,1,'demo.pdf','demo/'||doc,lpad(to_hex(doc),64,'0'),CURRENT_TIMESTAMP);
    IF req.codigo='FAC' THEN
     INSERT INTO factura_comercial VALUES(doc,1,'F-P68-'||i,'2026-11-01','Emisor ficticio',i*100,'USD');
    ELSE
     INSERT INTO pedimento(id_documento,num_version,referencia_pedimento,clave_documental) VALUES(doc,1,'P-P68-'||i,'DEMO');
    END IF;
   END LOOP;
  END IF;
 END LOOP;
END $$;
COMMIT;
