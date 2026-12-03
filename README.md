# TRAZEX — Database practices 6–8

From a clean clone with Docker Desktop running, use:

```sh
docker compose -f practica6-8/compose.yaml up --build --abort-on-container-exit --exit-code-from consultas
```

The isolated practice database starts with the previous schema and sample data. The runner applies the numbered migrations, exports the referentially consistent RelaX group, and prints the question, algebra and actual PostgreSQL rows for the 16 TRAZEX queries. Generated outputs: `practica6-8/relax/grupo.txt` and `practica6-8/evidencias/sql/`. The volume persists on restart. Test credentials are fictitious and documented in `practica6-8/.env.example`; no real password is needed.

[Practice documentation](practica6-8/README.md) · [Normalization](practica6-8/normalizacion.md) · [Relational algebra](practica6-8/algebra.md) · [Water warehouse](practica6-8/almacen-y-formas-normales.md) · [Individual work](practica6-8/integrantes/adan-esparza.md).

**Verification status:** the clean-clone GitHub Actions test has been configured; its result must be checked. The RelaX screenshots, row-by-row comparison, versioned generated group, Water warehouse snapshot, and external team comparison/review are pending. This is an individual project; the independent review and multi-day contribution requirements have not been claimed as met. ChatGPT was used substantially to prepare the code and documentation; only actual executions count as evidence.

For the previous project, see [README-p2.md](README-p2.md). Its original code and configuration are preserved.
