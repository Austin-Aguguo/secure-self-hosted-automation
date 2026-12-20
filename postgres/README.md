# PostgreSQL tenancy and integrity

One instance, one database per tenant, an owner role that cannot log in, one least-privilege
login per client, and history that cannot be rewritten ([ADR 0005](../docs/adr/0005-database-per-tenant.md)).

| File | What it does | Provenance |
|---|---|---|
| [initdb/01-orchestrator-db.sh](initdb/01-orchestrator-db.sh) | Creates the orchestrator's database and role on first start | reconstructed |
| [tenant-template/10-roles-and-database.sql](tenant-template/10-roles-and-database.sql) | Owner without login, two client logins, `REVOKE CONNECT FROM PUBLIC` | adapted |
| [tenant-template/20-schema.sql](tenant-template/20-schema.sql) | Three example tables (history, outbox, device subscriptions) | illustrative |
| [tenant-template/30-integrity.sql](tenant-template/30-integrity.sql) | Append-only and test-row-only delete triggers | adapted |
| [tenant-template/40-grants.sql](tenant-template/40-grants.sql) | Table and column grants per client | adapted |
| [tests/setup.sh](tests/setup.sh) | Builds everything above in a disposable instance | illustrative |
| [tests/run-access-tests.sh](tests/run-access-tests.sh) | 27 positive and negative access-control checks | illustrative |

*Adapted* means the pattern and the trigger logic follow the deployed tenant database; the tables
are examples, not the tenant's real schema.

## Run the tests

Against a **disposable** instance only, with dummy passwords:

```bash
export PGHOST=localhost PGPORT=5432 PGUSER=postgres PGPASSWORD=dummy-admin \
       ORCH_PW=dummy-orch APP_PW=dummy-app GW_PW=dummy-gw
bash postgres/tests/setup.sh && bash postgres/tests/run-access-tests.sh
```

The suite needs a fresh instance each run (it leaves its test rows in place). CI runs it on
PostgreSQL 17 in a throwaway container; the [sandbox](../demo/sandbox/) runs it too.
