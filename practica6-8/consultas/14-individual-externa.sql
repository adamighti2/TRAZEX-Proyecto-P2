SELECT DISTINCT t.codigo,r.id_requisito FROM tipo_documento t LEFT JOIN requisito_operacion r USING(id_tipo_documento);
