# Evidence of operation and verification

This folder shows that the platform is built and running, not designed on paper. Each record
says what was tested, what was observed, when, and what the test does not prove.

**What these records are.** Every result here is transcribed from the platform's build log,
which recorded each check as it was run on the live system. Raw terminal output and logs are not
published: they carry live identifiers. Nothing here is reconstructed output, and no result has
been added that the log does not contain. Where something has not been verified, it is listed in
[verification gaps](verification-gaps.md).

**Two kinds of verification, kept apart.**
- *Live verification:* tests run by the owner on the live system, October to December 2026.
  That is everything in this folder except the last section of each file.
- *Portfolio validation:* checks that run against this repository's own code in CI or on a
  workstation, with disposable fixtures. These prove the published code behaves as described;
  they say nothing about the live system. See [tests/](../tests/).

| Area | Strongest result | Last verified | Record |
|---|---|---|---|
| Resource use | About 1.0–1.25 GiB used of 3.7 GiB at idle with four containers | 21 Dec 2026 | [resource-utilisation.md](resource-utilisation.md) |
| Network exposure and isolation | Only `/webhook/*` answers from the internet, and refuses without its secret (403) | 25 Nov 2026 | [access-and-isolation.md](access-and-isolation.md) |
| Identity trust boundary | Forged identity header replaced by the real one; internal listener 401 without key | 25 Nov 2026 | [access-and-isolation.md](access-and-isolation.md) |
| Database privileges | Cross-database access refused both ways; column and table grants enforced | 15 Dec 2026 | [database-controls.md](database-controls.md) |
| Append-only integrity | Non-test delete refused and rolled back; immutable columns refused | 15 Dec 2026 | [database-controls.md](database-controls.md) |
| Secret confinement | Six secrets each present in exactly one container, its owner; start-up logs free of secrets | 21 Dec 2026 | [secret-confinement.md](secret-confinement.md) |
| Backup restoration | 5 restore tests: identical schemas and files; unattended nightly backups confirmed | 21 Dec 2026 | [backup-and-restore.md](backup-and-restore.md) |
| Unattended reboot recovery | All four containers back unaided and healthy; proxy configuration intact | 21 Dec 2026 | [reboot-recovery.md](reboot-recovery.md) |
| Guarded deployment | 2 releases stopped before any change; a stale process caught by a negative test | 9 Dec 2026 | [release-assurance.md](release-assurance.md) |
