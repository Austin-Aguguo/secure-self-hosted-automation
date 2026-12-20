# Backup and restore

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../architecture/disaster-recovery-dark.svg">
  <img alt="Backup and disaster recovery flow" src="../architecture/disaster-recovery.svg">
</picture>

| File | Install to | Provenance |
|---|---|---|
| [platform-backup.sh](platform-backup.sh) | `/usr/local/sbin/platform-backup` | reconstructed |
| [platform-config-backup.sh](platform-config-backup.sh) | `/usr/local/sbin/platform-config-backup` | reconstructed |
| [platform-backup.conf.example](platform-backup.conf.example) | `/etc/platform-backup.conf` (mode 600) | illustrative |
| [platform-backup.service](platform-backup.service) | `/etc/systemd/system/` | reconstructed |
| [platform-backup.timer](platform-backup.timer) | `/etc/systemd/system/` | reconstructed |
| [restore-test.sh](restore-test.sh) | operator's home | reconstructed |

## Properties
- **Scope:** every database and role (`pg_dumpall`), so a new tenant database needs no script
  change; workload B's data folder; configuration as code (to a private Git repository).
- **Order:** the database is dumped and uploaded first, so a failure in a later step cannot cost
  that night's database backup.
- **Encryption:** `age` to a public key. The host can encrypt but never decrypt ([ADR 0007](../docs/adr/0007-asymmetric-backup-encryption.md)).
- **Off-site:** cloud storage through `rclone`, with an OAuth scope limited to files the tool created.
- **Retention:** 14 days.
- **Monitoring:** start, success and failure pings to the uptime monitor.
- **Recovery point:** up to about 24 hours of data (nightly). **Recovery time:** not measured.

Test results: [evidence/backup-and-restore.md](../evidence/backup-and-restore.md).
Procedure: [restore-test runbook](../docs/runbooks/restore-test.md).
