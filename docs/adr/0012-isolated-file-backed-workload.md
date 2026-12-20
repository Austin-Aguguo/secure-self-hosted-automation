# ADR 0012: File-backed workload on its own network; container healthcheck only

**Status:** accepted · **Decided:** 1 December 2026

## Context
Workload B is a small sync service that stores one JSON file per workspace. It needs no
database, no orchestrator access and no scheduled jobs.

## Decision
- Its own Docker network (`wb`), so neither the orchestrator nor PostgreSQL can reach it, and it
  cannot reach them. The change request had not asked for a network of its own; the platform
  added one at design review.
- Published on `127.0.0.1` only, behind a tailnet-only Serve port; every API route needs a bearer
  token.
- Data in one host folder (mode 700), written atomically, included in the nightly encrypted backup
  and **never** in the Git configuration snapshot, because it is personal data, not configuration.
- Monitoring: Docker healthcheck only, with no external uptime check (the owner's decision).

## Consequences
- Isolation tested on 1 Dec 2026: the orchestrator could not reach it; LAN refused; path
  traversal refused; read-only root and code ([evidence](../../evidence/access-and-isolation.md)).
- **Accepted gap:** if the service is running but unhealthy, Docker does not restart it and
  nothing alerts. The host-level heartbeat still catches a total outage.
- Its data backup was restore-tested byte for byte on 4 Dec 2026.
