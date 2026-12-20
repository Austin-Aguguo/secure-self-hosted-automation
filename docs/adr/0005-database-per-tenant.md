# ADR 0005: One PostgreSQL instance, one database per tenant, least-privilege roles

**Status:** accepted · **Decided:** October 2026; extended November 2026

## Context
Several workloads need relational storage. One PostgreSQL process costs roughly 55–126 MiB;
one per tenant is unaffordable on 4 GB. PostgreSQL also lets every role connect to every
database by default.

## Decision
- One instance; `postgres` is the administrator only.
- Each tenant gets its own database, owned by a role that **cannot log in**. Schema changes are
  made by the administrator with `SET ROLE <owner>`, so no application ever holds owner rights.
- Each client gets its own login role: `NOSUPERUSER`, `NOINHERIT`, connection limit 10, and only
  the tables, columns and verbs it needs. Credential columns are left out of column grants.
- `REVOKE CONNECT … FROM PUBLIC` on every database, so no role can connect to another tenant's.
- History tables are append-only by trigger; delivery tables allow deletes of test rows only.

## Alternatives
- *One instance per tenant.* Rejected on memory.
- *Shared database, schema per tenant.* Noted here; not weighed at the time. Weaker: catalogue
  visibility across tenants and a shared `CONNECT`.

## Consequences
- Isolation verified in both directions on 23 Nov 2026 and on every later schema change
  ([evidence](../../evidence/database-controls.md)); the same pattern is tested in CI
  ([postgres/](../../postgres/)).
- A shared failure domain: one instance failure affects every tenant. Covered by the nightly
  instance-wide dump and restore tests, accepted in the [risk register](../governance/risk-register.md).
- Tenant schema changes always go through the platform, not the tenant project.
