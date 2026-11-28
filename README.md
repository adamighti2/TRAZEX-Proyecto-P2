# TRAZEX — Proyecto del segundo parcial de Bases de Datos

**Estado: TRAZEX ejecutado localmente, registro web y SELECT verificados.** Nueve ejercicios SQL ejecutados y cotejados. Consulta representativa en RelaX ejecutada y cotejada en el chat (captura no incorporada). **Agua ampliada reconstruida localmente; las tres consultas SQL coinciden en número de filas con el autor.** Presentación y guion actualizados.

Fuente de requisitos: [BD Proyecto Parcial 2 ISC 2027-1](https://drive.google.com/file/d/1VqYPnP23VPPsdVgAlLjWXhB79XRwImRB/view).

| Bloque | Productos |
|---|---|
| Proyecto propio | [Arranque local](#arranque-local) · [diagrama relacional](documentacion/diagrama_relacional.svg) · [esquema](sql/01_esquema.sql) · [carga](sql/03_carga.sql) · [migración](sql/02_migracion.sql) · [permisos](sql/04_permisos.sql) · [pruebas](sql/pruebas.sql) · [evidencias reales de registro y pruebas](evidencias/) |
| Práctica integrada | [Normalización](normalizacion.md) · [álgebra](algebra.md) · [grupo RelaX](relax/trazex.group.txt) · [SQL](sql/algebra.sql). [Ejecución real de los nueve ejercicios](evidencias/algebra.txt); consulta 7 cotejada visualmente en RelaX. |
| Proyecto asignado | [Repositorio oficial](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI) · [montaje](agua/README.md) · [tres consultas y árboles](agua/consultas.md). [Fork propio](https://github.com/adamighti2/Data_Warehouse_IJCOPI) creado y comprobado; [Sitio publicado](https://adamighti2.github.io/Data_Warehouse_IJCOPI/ijcopi/mapa-zm.html) comprobado en navegador; almacén ampliado montado y [tres resultados locales comprobados](agua/evidencias/). |
| Artículo y exposición | [Análisis del manuscrito completo, referencia APA 7 y dos propuestas](agua/manuscrito.md). [Presentación](presentacion.html) · [Guion de 13 minutos](guion.md) · [Aportaciones](aportaciones.md). Presentación preparada; ensayo y grabación de respaldo pendientes para el turno. La práctica independiente del 2 de diciembre requiere trabajo adicional. |

## Arranque local

En Windows, abrir Docker Desktop con contenedores Linux y ejecutar `INICIAR.bat`. Se generará un archivo .env local y se abrirá http://localhost:8000. Registrar un cliente ficticio (RFC DEM260101D04, razón social Cliente de prueba web, correo demo@example.invalid). Abrir `COMPROBAR.bat`, introducir el RFC y revisar el SELECT. Conservar captura del formulario. Ejecutar `ALGEBRA.bat` para guardar los resultados SQL. No publicar .env.

Los scripts de inicialización se ejecutan al crear un volumen nuevo. Si falla el arranque, revisar docker compose logs db. No eliminar volúmenes que contengan datos que se deban preservar.

## Modelo y decisiones

El modelo conserva 17 tablas, 115 columnas, 20 FK y 37 CHECK. [Arquitectura](documentacion/arquitectura_v4_2.md), [transformación](documentacion/transformacion.md), [diccionario](documentacion/diccionario_de_datos.csv) y [modelo fuente](documentacion/modelo_relacional.json).

El formulario envía JSON a una API que usa consultas parametrizadas y un rol PostgreSQL restringido. Las credenciales se generan en el servidor y no se guardan en Git. El registro se realiza mediante una función y una transacción. Se usa RESTRICT para proteger relaciones históricas, SET NULL para supervisor opcional y CASCADE para teléfonos. Se usan datos ficticios, no obligaciones legales reales.

La migración contiene vistas de avance, materialización de requisitos, comprobaciones diferidas y una función de cierre. Las reglas empresariales avanzadas (inmutabilidad integral, concurrencia, control de políticas, hash duplicado, ciclos y reapertura) no están implementadas completamente; la interfaz solo demuestra registro de clientes. No se presenta como aplicación comercial terminada.

Uso de IA: ChatGPT apoyó la generación del modelo, scripts y documentación. El estudiante debe comprobar las ejecuciones y poder explicar los resultados.
