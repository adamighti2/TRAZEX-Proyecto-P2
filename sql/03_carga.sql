\set ON_ERROR_STOP on
BEGIN;
SET search_path TO trazex,public;
INSERT INTO cliente(rfc,razon_social,correo) VALUES
('DEM260101A01','Cliente demostración Alfa','alfa@example.invalid'),('DEM260101B02','Cliente demostración Beta','beta@example.invalid'),('DEM260101C03','Cliente demostración Gamma','gamma@example.invalid') ON CONFLICT(rfc) DO NOTHING;
INSERT INTO empleado(numero_empleado,nombre,correo_laboral,puesto) VALUES ('E001','Ejecutivo demostración','ejecutivo@example.invalid','Ejecutivo'),('E002','Validador demostración','validador@example.invalid','Validador') ON CONFLICT(numero_empleado) DO NOTHING;
INSERT INTO regimen_aduanero(clave,nombre) VALUES ('DEMO','Régimen de prueba (no oficial)') ON CONFLICT(clave) DO NOTHING;
INSERT INTO tipo_documento(codigo,nombre,categoria_estructural) VALUES ('FAC','Factura comercial','FACTURA'),('PED','Pedimento','PEDIMENTO'),('EMP','Lista de empaque','GENERICO') ON CONFLICT(codigo) DO NOTHING;
INSERT INTO politica_requisitos(direccion,numero_version,vigente_desde,id_regimen) SELECT 'IMP',1,'2020-01-01',id_regimen FROM regimen_aduanero WHERE clave='DEMO' ON CONFLICT(id_regimen,direccion,numero_version) DO NOTHING;
INSERT INTO regla_requisito(id_politica,num_regla,obligatorio,cantidad_minima,fundamento,id_tipo_documento)
 SELECT p.id_politica, CASE t.codigo WHEN 'FAC' THEN 1 WHEN 'PED' THEN 2 ELSE 3 END,true,1,'Regla sintética de demostración; no obligación legal',t.id_tipo_documento
 FROM politica_requisitos p JOIN regimen_aduanero g USING(id_regimen) CROSS JOIN tipo_documento t WHERE g.clave='DEMO' AND p.direccion='IMP' AND p.numero_version=1 AND t.codigo IN ('FAC','PED','EMP') ON CONFLICT DO NOTHING;
UPDATE politica_requisitos p SET estado='PUBLICADA' FROM regimen_aduanero g WHERE p.id_regimen=g.id_regimen AND g.clave='DEMO' AND p.direccion='IMP' AND p.numero_version=1 AND p.estado='BORRADOR';
SELECT abrir_operacion('TRX-DEMO-001',c.id_cliente,e.id_empleado,p.id_politica,'MX') FROM cliente c CROSS JOIN empleado e CROSS JOIN politica_requisitos p JOIN regimen_aduanero g ON g.id_regimen=p.id_regimen WHERE c.rfc='DEM260101A01' AND e.numero_empleado='E001' AND g.clave='DEMO' AND p.direccion='IMP' AND p.numero_version=1 AND NOT EXISTS(SELECT 1 FROM operacion WHERE folio='TRX-DEMO-001');
INSERT INTO partida(id_operacion,num_partida,descripcion,pais_origen,cantidad,unidad_comercial,valor_unitario,moneda) SELECT id_operacion,1,'Equipos informáticos de demostración','CN',20,'PIEZA',350,'USD' FROM operacion WHERE folio='TRX-DEMO-001' ON CONFLICT DO NOTHING;
COMMIT;
