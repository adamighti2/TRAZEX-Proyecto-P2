SELECT DISTINCT o.folio,c.razon_social FROM cliente c JOIN operacion o USING(id_cliente);
