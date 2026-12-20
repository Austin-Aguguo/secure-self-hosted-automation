# ADR 0003: PostgreSQL for the orchestrator from day one, on the pgvector image

**Status:** accepted · **Decided:** October 2026

## Context
n8n defaults to an embedded SQLite database. A planned workload needs PostgreSQL, and vector
search later.

## Decision
Run n8n on PostgreSQL from the first day, using the `pgvector/pgvector` PostgreSQL 17 image even
though pgvector is not yet enabled in any database.

## Alternatives (weighed at the time)
- *SQLite now, migrate later.* Rejected: moving n8n off SQLite is an export and re-import under
  live data, not a setting.
- *Stock PostgreSQL image, switch to pgvector later.* Rejected: swapping the base image under
  live data risks a change in collation behaviour.

## Consequences
- One database engine for the orchestrator and every tenant, backed up by one dump.
- About 55–126 MiB of extra memory at idle, measured across the build.
- The image is pinned to the `pg17` line rather than a patch tag, so minor updates arrive when
  the image is pulled; see the [risk register](../governance/risk-register.md).
