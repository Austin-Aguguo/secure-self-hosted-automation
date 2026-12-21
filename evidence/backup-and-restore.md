# Backup and restoration

**Claims supported:** backups run nightly, unattended, encrypted to a public key; five restore
tests decrypted real backups and reproduced the data as it stood when each backup was taken.

**Not claimed:** a guaranteed recovery time. Backups run nightly, so the target recovery point
is up to about 24 hours of data; the time to recover has not been measured.

## Restore tests

| Date | Backup restored | Method | Observed |
|---|---|---|---|
| 6 Oct 2026 | Newest nightly instance dump | Decrypted with the private key into a throwaway PostgreSQL container | Orchestrator database present; row counts matched live (1 user, 1 workflow) |
| 23 Nov 2026 | Instance dump taken by hand after adding a marked test row (1.2 MB) | Throwaway container with no network; key typed at a hidden prompt | No errors except "already exists"; tenant database, owner and three roles present; test row present; `pg_dump -s` of live and restored tenant database **identical** (schema, grants, triggers); orchestrator workflow count 8 = 8 |
| 4 Dec 2026 | Workload B data archive from a full run of the nightly job by hand (database dump 6.97 MB, data archive 8 KB) | Decrypted into a throwaway folder | Restored folder **identical to live, byte for byte**; workspace file parsed; same counts live and restored |
| 15 Dec 2026 | Newest nightly instance dump | Throwaway container with no network; key at a hidden prompt | `pg_dump -s` **identical**, including five new tables, their grants, delete-guard triggers and column-level grants; row counts equal |
| 21 Dec 2026 | Newest unattended nightly instance dump (taken 20 Dec) | Throwaway container with no network; key at a hidden prompt | No errors except "already exists"; `pg_dump -s` of the tenant database **identical**, now including the two tables added on 15 Dec; the snapshot table, written nightly before the backup, equal (50 = 50); two delivery tables one day behind live (5 vs 6 and 10 vs 12 rows), matching one morning's activity written after the backup |

The 15 Dec test had been planned for 2 Dec. By then the 2 Dec dump had passed the 14-day
retention, so the newest dump was used instead; it covered the same tables.

The 21 Dec result shows the recovery point at work: a restore returns the data as of the backup,
and anything written afterwards is lost. Tables written before the backup matched exactly.

## Nightly operation
- First unattended nightly run confirmed on 6 Oct 2026: the timer fired, the job logged
  "Backup OK" and "No changes", and the monitor received its ping.
- Checked on 21 Dec 2026: a database dump in off-site storage for every night from 15 to 20 Dec,
  and a workload B archive for every night from 17 to 20 Dec, all from unattended runs; "Backup OK"
  logged on 19 and 20 Dec, with the workload B archive written after the database upload.
- Checked on 21 Dec 2026: the private configuration snapshot committed on 4, 16 and 20 Dec (only
  when something changed), contains the gateway's code, holds configuration only, and has never
  contained an environment file.
- The job pings the uptime monitor at start, on success and on failure.

## Pending verification
- No timed recovery (rebuild from nothing) has been carried out.

See [verification gaps](verification-gaps.md).
