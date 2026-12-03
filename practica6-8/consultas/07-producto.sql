SELECT DISTINCT c.rfc,t.codigo FROM cliente c CROSS JOIN tipo_documento t WHERE c.rfc IN ('DEM260101A01','DEM260101B02') AND t.codigo IN ('FAC','PED');
