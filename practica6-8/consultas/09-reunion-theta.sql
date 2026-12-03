SELECT DISTINCT o.folio,p.descripcion FROM operacion o JOIN partida p ON o.id_operacion=p.id_operacion AND p.cantidad>=50;
