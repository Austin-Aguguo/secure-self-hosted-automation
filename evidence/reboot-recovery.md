# Unattended reboot recovery and alerting

**Claims supported:** after a reboot, every service returns without anyone present; failures
and outages produce alerts.

## Reboot tests

| Date | Test | Observed |
|---|---|---|
| Oct 2026 | Full reboot (orchestrator and database) | Both containers back unaided |
| 6 Oct 2026 | Warm reboot with no network cable, after replacing a wireless card that failed on every warm reboot | Host returned on wireless; both containers back; Serve and Funnel persisted; failed driver stayed unloaded; heartbeat resumed. Automatic security-update reboots were re-enabled only after this |
| 25 Nov 2026 | `sudo reboot` with the gateway added | All three containers back unaided; Serve and Funnel unchanged |
| 7 Dec 2026 | `sudo reboot` with all four containers | All four back unaided; both Node workloads healthy; health check and an authenticated API call 200 through Serve; all Serve ports and the Funnel path unchanged; workload B data intact |

## Alerting tests

| Date | Test | Observed |
|---|---|---|
| Oct 2026 | Orchestrator stopped deliberately | Down alert after about 10 minutes; recovery message when restarted |
| 7 Oct 2026 | Published throwaway workflow that fails on purpose | Alert within seconds, naming the workflow and step, with a working link to the tailnet-only editor; workflow then deleted |

## Limitations
- No reboot test has been recorded since the gateway release of 15 Dec 2026. Automatic
  security-update reboots may have happened since; the record does not log them.
- No power-loss test (as opposed to a reboot) has been recorded.
- Workload B has no external uptime check by design ([ADR 0012](../docs/adr/0012-isolated-file-backed-workload.md)).
