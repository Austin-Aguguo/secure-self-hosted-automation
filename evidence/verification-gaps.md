# Verification gaps

Last reviewed: 21 Dec 2026. Six gaps were closed that day; see the evidence records.

What has **not** been verified, stated plainly so that nothing elsewhere in this repository is
read as more than the evidence supports.

| Gap | Why it matters | Closed by |
|---|---|---|
| Recovery time has never been measured | No recovery-time figure can be claimed | A timed rebuild drill ([runbook](../docs/runbooks/rebuild-from-nothing.md)) |
| No rollback exercised on the live system | Rollback paths are untested in anger | A rehearsed rollback of a low-risk release |
| No power-loss test | Battery and file-system behaviour after a cut are assumed | Pull the charger and battery, then run the reboot gate |
| No independent security assessment | All testing is the owner's own | Out of scope for a personal system |
| The published scripts in [tests/gates](../tests/gates/) have not been run against the live system | Equivalent one-off commands for 02, 04, 05 and 06 ran on 21 Dec 2026; 01 and 03 rest on the original manual tests | Run the scripts on the host |
