# TRAZEX — Proyecto del segundo parcial de Bases de Datos

**Estado: TRAZEX ejecutado localmente, registro web y SELECT verificados.** Nueve ejercicios SQL ejecutados y cotejados. Consulta representativa en RelaX ejecutada y [documentada](evidencias/consulta_relax.png). **Agua ampliada reconstruida localmente; las tres consultas SQL coinciden en número de filas con el autor.** Presentación y guion de exposición incluidos.

Fuente de requisitos: [BD Proyecto Parcial 2 ISC 2027-1](https://drive.google.com/file/d/1VqYPnP23VPPsdVgAlLjWXhB79XRwImRB/view).

| Bloque | Productos |
|---|---|
| Proyecto propio | [Arranque local](#arranque-local) · [diagrama relacional](documentacion/diagrama_relacional.svg) · [esquema](sql/01_esquema.sql) · [carga](sql/03_carga.sql) · [migración](sql/02_migracion.sql) · [permisos](sql/04_permisos.sql) · [pruebas](sql/pruebas.sql) · [registro web](evidencias/registro_web.png) · [SELECT y pruebas de integridad](evidencias/README.md) |
| Práctica integrada | [Normalización](normalizacion.md) · [álgebra](algebra.md) · [grupo RelaX](relax/trazex.group.txt) · [SQL](sql/algebra.sql). [Ejecución real de los nueve ejercicios](evidencias/algebra.txt); [consulta 7 en RelaX](evidencias/consulta_relax.png). |
| Proyecto asignado | [Repositorio oficial](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI) · [montaje](agua/README.md) · [tres consultas y árboles](agua/consultas.md). [Fork propio](https://github.com/adamighti2/Data_Warehouse_IJCOPI) creado y comprobado; [Sitio publicado](https://adamighti2.github.io/Data_Warehouse_IJCOPI/ijcopi/mapa-zm.html) comprobado en navegador; [captura del mapa](evidencias/mapa_agua.png) · [carga ampliada finalizada](evidencias/carga_agua_completada.png) · [tres resultados locales comprobados](agua/evidencias/). |
| Artículo y exposición | [Análisis del manuscrito completo, referencia APA 7 y dos propuestas](agua/manuscrito.md). [Presentación](presentacion.html) · [Guion de 13 minutos](guion.md) · [Aportaciones](aportaciones.md).  |

## Arranque local

En Windows, abrir Docker Desktop con contenedores Linux y ejecutar `INICIAR.bat`. Se generará un archivo .env local y se abrirá http://localhost:8000. Registrar un cliente ficticio con un RFC aún no utilizado; el registro de referencia DEM260101D04 ya existe en la instalación donde se realizó la prueba. Abrir `COMPROBAR.bat`, introducir el RFC y revisar el SELECT. Conservar captura del formulario. Ejecutar `ALGEBRA.bat` para guardar los resultados SQL. No publicar .env.

Los scripts de inicialización se ejecutan al crear un volumen nuevo. Si falla el arranque, revisar docker compose logs db. No eliminar volúmenes que contengan datos que se deban preservar.

## Modelo y decisiones

El modelo conserva 17 tablas, 115 columnas, 20 FK y 37 CHECK. [Arquitectura](documentacion/arquitectura_v4_2.md), [transformación](documentacion/transformacion.md), [diccionario](documentacion/diccionario_de_datos.csv) y [modelo fuente](documentacion/modelo_relacional.json).

El formulario envía JSON a una API que usa consultas parametrizadas y un rol PostgreSQL restringido. Las credenciales se generan en el servidor y no se guardan en Git. El registro se realiza mediante una función y una transacción. Se usa RESTRICT para proteger relaciones históricas, SET NULL para supervisor opcional y CASCADE para teléfonos. Se usan datos ficticios, no obligaciones legales reales.

La migración contiene vistas de avance, materialización de requisitos, comprobaciones diferidas y una función de cierre. Las reglas empresariales avanzadas (inmutabilidad integral, concurrencia, control de políticas, hash duplicado, ciclos y reapertura) no están implementadas completamente; la interfaz solo demuestra registro de clientes. No se presenta como aplicación comercial terminada.

Herramientas: se utilizó IA generativa (ChatGPT) como apoyo en el desarrollo y la documentación. El alcance de la asistencia y las actividades de ejecución local se detallan en [Aportaciones](aportaciones.md).
