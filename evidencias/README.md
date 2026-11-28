# Evidencias de ejecución real

Pruebas realizadas por el estudiante en su computadora el 27 de noviembre de 2026.

- [registro.txt](registro.txt): SELECT devuelve exactamente un registro, ID 4, RFC DEM260101D04, Importadora Horizonte, contacto@horizonte.example; coincide con el formulario web.
- [pruebas.txt](pruebas.txt): 17 tablas creadas, operación de demostración con 3 requisitos obligatorios, rechazo de RFC inválido, duplicado y referencia inexistente, y comprobación de materialización y permisos. Los avisos NOTICE son esperados; se conserva el texto original, incluidos caracteres mal codificados de la consola.

- [algebra.txt](algebra.txt): nueve ejercicios ejecutados en PostgreSQL; coinciden con las filas de referencia (sin exigir orden). ROLLBACK elimina únicamente las vistas temporales.

Pendiente: evidencia de ejecución en RelaX. La captura del formulario fue revisada en el chat, pero no está incorporada al repositorio.
