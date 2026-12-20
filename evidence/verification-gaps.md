# Verification gaps

What has **not** been verified, stated plainly so that nothing elsewhere in this repository is
read as more than the evidence supports.

| Gap | Why it matters | Closed by |
|---|---|---|
| Two tables added on 15 Dec 2026 have not been through a restore test | Recoverability of the newest schema is assumed, not shown | Next restore test ([runbook](../docs/runbooks/restore-test.md)) |
| An unattended nightly run uploading the workload B archive is not yet confirmed | The 4 Dec test used a run started by hand | Check the monitor and the off-site folder after a nightly run |
| A nightly config snapshot committing the gateway code folder is not yet confirmed | The private configuration copy may be incomplete | Check the private repository's latest commit |
| Recovery time has never been measured | No recovery-time figure can be claimed | A timed rebuild drill ([runbook](../docs/runbooks/rebuild-from-nothing.md)) |
| No reboot test recorded since 15 Dec 2026 | The newest gateway release has not been through the reboot gate | [tests/gates/06-after-reboot.sh](../tests/gates/06-after-reboot.sh) |
| No current host memory total since 7 Dec 2026 | Headroom figures may be out of date | Same script, which prints host and container memory |
| Only one secret counted per container | Confinement of the others rests on configuration | [tests/gates/04-secret-confinement.sh](../tests/gates/04-secret-confinement.sh) |
| No rollback exercised on the live system | Rollback paths are untested in anger | A rehearsed rollback of a low-risk release |
| No power-loss test | Battery and file-system behaviour after a cut are assumed | Pull the charger and battery, then run the reboot gate |
| No independent security assessment | All testing is the owner's own | Out of scope for a personal system |
| Scripted acceptance checks in [tests/gates](../tests/gates/) have not been run against the live system | They are reconstructions of manual tests | Run them on the host |
| Portfolio CI has not yet run on GitHub | The sandbox and PostgreSQL 17 jobs are unverified until the first run | First push |
