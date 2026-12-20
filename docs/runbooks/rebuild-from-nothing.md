# Rebuild from nothing

The documented path from a blank machine to a running platform. It has never been timed end to
end ([verification gaps](../../evidence/verification-gaps.md)).

**You need:** the password manager (every `.env` value, the age private key, the orchestrator
encryption key); access to the private configuration repository; access to the off-site backup
folder; a Debian 13 netinst USB stick written in DD mode.

1. **Install the OS** over a wired connection: Debian 13 minimal, SSH server and standard
   utilities only, no desktop.
2. **First boot:** create the operator user, install SSH keys, apply [host/](../../host/)
   settings (lid, zram, journal cap, unattended upgrades), set the timezone, then confirm an SSH
   login from the admin PC before disabling password login.
3. **Install Docker** Engine and the Compose plugin from Docker's apt repository. Do not add the
   operator to the `docker` group. Install the log-rotation `daemon.json`.
4. **Restore configuration:** clone the private configuration repository to `/opt/platform`.
5. **Recreate `.env`** from the password manager, using the names in
   [compose/.env.example](../../compose/.env.example). Database passwords must match the ones in
   the password manager: the dump restores the roles with their existing password hashes.
6. **Recreate workload folders:** clone each workload repository with a new read-only deploy key;
   restore workload B's data from the newest `wb_*.tar.gz.age`.
7. **Start PostgreSQL only:** `sudo docker compose up -d postgres`.
8. **Restore the database:** download the newest `pg_*.sql.gz.age`, decrypt it with the age
   private key typed at a hidden prompt (as the operator, not with `sudo`), and pipe it into
   `psql -U postgres`. "Already exists" errors are expected.
9. **Start everything:** `sudo docker compose up -d`.
10. **Re-create the overlay mappings:** Serve for each tailnet-only port, Funnel for the
    `/webhook` path only.
11. **Reinstall the backup job:** scripts to `/usr/local/sbin`, units to `/etc/systemd/system`,
    `/etc/platform-backup.conf` (mode 600), the age **public** key, the off-site remote and the
    configuration deploy key. Enable the timer.
12. **Run the gates:** [tests/gates](../../tests/gates/) 01–06, then a [restore test](restore-test.md).

**Never** run `docker compose down -v` once real data exists: it deletes the database volume.
