# Evidencias de ejecución real

Pruebas de ejecución local realizadas el 27 de noviembre de 2026.

- [registro.txt](registro.txt): SELECT devuelve exactamente un registro, ID 4, RFC DEM260101D04, Importadora Horizonte, contacto@horizonte.example; coincide con el formulario web.
- [pruebas.txt](pruebas.txt): 17 tablas creadas, operación de demostración con 3 requisitos obligatorios, rechazo de RFC inválido, duplicado y referencia inexistente, y comprobación de materialización y permisos. Los avisos NOTICE son esperados; se conserva el texto original, incluidos caracteres mal codificados de la consola.

- [algebra.txt](algebra.txt): nueve ejercicios ejecutados en PostgreSQL; coinciden con las filas de referencia (sin exigir orden). ROLLBACK elimina únicamente las vistas temporales.

RelaX: la consulta representativa 7 devolvió una fila correspondiente a TRX-DEMO-001 y Cliente demostración Alfa, con estado EN_GESTION. El traductor del navegador modificó la representación visual del estado. [Captura de la consulta](consulta_relax.png).

## Evidencia visual

- [Registro web](registro_web.png): confirmación de alta ID 4 y los cuatro clientes consultados desde la base.
- [Consulta 7 en RelaX](consulta_relax.png): expresión, árbol de operadores y resultado; la traducción automática altera algunos rótulos.
- [Mapa de Agua](mapa_agua.png): visualización del indicador territorial; el enlace de publicación se encuentra en el [montaje](../agua/README.md).
- [Finalización de la carga ampliada](carga_agua_completada.png): cinco etapas restantes completadas y mensaje `almacen ampliado listo`.
