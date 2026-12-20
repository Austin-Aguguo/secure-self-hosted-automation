# Restore test

A backup is not a backup until a restore has been tested. Repeat after any change to the backup
design and after any schema change.

## Before you start
- Use a dump still inside the 14-day retention. A test postponed for two weeks loses its planned
  file; any newer dump covers the same tables.
- Optional but useful: insert a row marked as test data before taking a backup by hand, so you
  can see it come back.
- Run as the operator, **not** with `sudo`: `sudo` closes extra file descriptors, so `age`
  could not read the key from the hidden-prompt pipe.

## Database
1. `sudo systemctl start platform-backup.service` (or take the newest nightly file).
2. Download the newest `pg_*.sql.gz.age` from the off-site folder.
3. `backup/restore-test.sh db <file> <database> [<database> ...]`
   - It starts a throwaway PostgreSQL container with **no network**, asks for the age private key
     at a hidden prompt, restores, and compares `pg_dump -s` of each named database, live against
     restored.
4. Compare row counts of the tables that matter, live against restored.
5. Delete any test row you added.

**Pass:** no errors other than "already exists"; schema, grants and triggers identical; row
counts equal.

## File-backed workload
1. Download the newest `wb_*.tar.gz.age`.
2. `backup/restore-test.sh files <file> /opt/platform/workload-b-data`

**Pass:** the restored folder is identical to live, byte for byte (`*.tmp` excluded).

## Record
Write down the date, the file used, the result and any difference. Previous results:
[evidence/backup-and-restore.md](../../evidence/backup-and-restore.md).
