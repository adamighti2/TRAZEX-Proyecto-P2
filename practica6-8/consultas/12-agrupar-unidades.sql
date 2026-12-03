SELECT unidad_comercial,SUM(cantidad) AS unidades FROM partida GROUP BY unidad_comercial;
