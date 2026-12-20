# Backup and restoration

**Claims supported:** backups run nightly, unattended, encrypted to a public key; four restore
tests decrypted real backups and produced data identical to live.

**Not claimed:** a guaranteed recovery time. Backups run nightly, so the target recovery point
is up to about 24 hours of data; the time to recover has not been measured.

## Restore tests

| Date | Backup restored | Method | Observed |
|---|---|---|---|
| 6 Oct 2026 | Newest nightly instance dump | Decrypted with the private key into a throwaway PostgreSQL container | Orchestrator database present; row counts matched live (1 user, 1 workflow) |
| 23 Nov 2026 | Instance dump taken by hand after adding a marked test row (1.2 MB) | Throwaway container with no network; key typed at a hidden prompt | No errors except "already exists"; tenant database, owner and three roles present; test row present; `pg_dump -s` of live and restored tenant database **identical** (schema, grants, triggers); orchestrator workflow count 8 = 8 |
| 4 Dec 2026 | Workload B data archive from a full run of the nightly job by hand (database dump 6.97 MB, data archive 8 KB) | Decrypted into a throwaway folder | Restored folder **identical to live, byte for byte**; workspace file parsed; same counts live and restored |
| 15 Dec 2026 | Newest nightly instance dump | Throwaway container with no network; key at a hidden prompt | `pg_dump -s` **identical**, including five new tables, their grants, delete-guard triggers and column-level grants; row counts equal |

The 15 Dec test had been planned for 2 Dec. By then the 2 Dec dump had passed the 14-day
retention, so the newest dump was used instead; it covered the same tables.

## Nightly operation
- First unattended nightly run confirmed on 6 Oct 2026: the timer fired, the job logged
  "Backup OK" and "No changes", and the monitor received its ping.
- The job pings the uptime monitor at start, on success and on failure.

## Pending verification
- Two tables added on 15 Dec 2026 have not yet been through a restore test.
- The record does not yet confirm that an **unattended** nightly run has uploaded the workload B
  archive (the 4 Dec run was started by hand), or that a nightly config snapshot has committed the
  gateway's code folder.
- No timed recovery (rebuild from nothing) has been carried out.

See [verification gaps](verification-gaps.md).
