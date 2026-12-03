# TRAZEX — Database practices 6–8

From a clean clone with Docker Desktop running, use:

```sh
docker compose -f practica6-8/compose.yaml up --build --abort-on-container-exit --exit-code-from consultas
```

The isolated practice database starts with the previous schema and sample data. The runner applies the numbered migrations, exports the referentially consistent RelaX group, and prints the question, algebra and actual PostgreSQL rows for the 16 TRAZEX queries. It also verifies the Water archive hashes, loads the six source relations and runs the three original Water SQL queries. The Water CSV results are saved in `practica6-8/evidencias/agua/`. The archive is a restricted snapshot of the previous populated warehouse, not a full backup. Generated outputs: `practica6-8/relax/grupo.txt` and `practica6-8/evidencias/sql/`. The volume persists on restart. Test credentials are fictitious and documented in `practica6-8/.env.example`; no real password is needed.

[Practice documentation](practica6-8/README.md) · [Normalization](practica6-8/normalizacion.md) · [Relational algebra](practica6-8/algebra.md) · [Water warehouse](practica6-8/almacen-y-formas-normales.md) · [Individual work](practica6-8/integrantes/adan-esparza.md).

**Verification status:** clean-clone GitHub Actions execution of the PostgreSQL migrations, 16 TRAZEX queries and RelaX export succeeded on 2026-12-03T05:21:24+00:00 (tested commit 77426a93fea1f8dd19f62f8f73b24042b70798c8, [run](https://github.com/adamighti2/TRAZEX-Proyecto-P2/actions/runs/47041822370)). 16/16 queries verified in RelaX. Water reproduction: passed. This is an individual project; independent human review, external team comparison, and multi-day contribution requirements are not claimed as met. ChatGPT was used substantially to prepare code and documentation; only actual executions count as evidence.

For the previous project, see [README-p2.md](README-p2.md). Its original code and configuration are preserved.
