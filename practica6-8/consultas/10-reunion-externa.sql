SELECT DISTINCT c.rfc,o.folio FROM cliente c LEFT JOIN operacion o USING(id_cliente);
