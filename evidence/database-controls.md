# Database privileges and append-only integrity

**Claims supported:** no role can connect to another tenant's database; each client sees only
its own tables and columns; history rows cannot be changed by anyone, and real rows cannot be
deleted; failed attempts roll back cleanly.

## Live results

| Date | Change | Test | Observed |
|---|---|---|---|
| 23 Nov 2026 | Tenant database, three roles, three history tables | Gateway role `SELECT` on each history table | Permission denied on all three |
| 23 Nov 2026 | Same | Tenant roles → orchestrator database; orchestrator role → tenant database | Refused both ways; orchestrator still reached its own database |
| 2 Dec 2026 | Five delivery tables | Gateway role `SELECT` on four of them | Permission denied |
| 2 Dec 2026 | Same | Orchestrator-side tests of the new grants | As specified |
| 2 Dec 2026 | Removal of two stray rows from a guarded table, under the change request | Delete performed with the guard briefly disabled | 2 rows deleted; guard re-enabled |
| 15 Dec 2026 | Daily review table | Gateway role `SELECT` | Permission denied |
| 15 Dec 2026 | Same | As the orchestrator role: insert test row; update permitted columns; update an identity column | Inserted; updated; identity update denied |
| 15 Dec 2026 | Same | Insert then delete a real row in one transaction | "only test rows may be deleted"; rolled back, nothing left |
| 15 Dec 2026 | Same | Duplicate row for the same user, date and task | Rejected |
| 15 Dec 2026 | Weekly review table | The same four tests | Same results; second row for the same user and week rejected |

Before deployment on 15 Dec 2026, the gateway's database client was tested against fake servers
that requested a plain or MD5 password: it refused without sending the password, and logged in
normally with SCRAM-SHA-256. That test ran in an isolated test environment, not on the live host.

## Limitations
- Results recorded in the build log, not captured output.
- Controls were tested when each table was created; they are not re-tested continuously.
- The 2 Dec clean-up shows the guard can be lifted by the administrator. That is by design and was
  done under a recorded change, but it means the guarantee is "no application role", not "no one".

## Portfolio validation
[postgres/tests/run-access-tests.sh](../postgres/tests/run-access-tests.sh) runs 27 positive and
negative checks of the same patterns against the published template. On 20 Dec 2026 it passed
27/27 on a disposable PostgreSQL 16 instance. Deliberately weakening two controls (re-granting
`CONNECT` to `PUBLIC`, disabling the append-only trigger) made the matching checks fail, so the
tests can detect the failures they claim to. The same suite passed on PostgreSQL 17 in CI on 20 Dec 2026.
