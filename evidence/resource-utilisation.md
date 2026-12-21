# Resource utilisation and memory headroom

**Claim supported:** the whole platform idles at about 1.0–1.25 GiB of RAM used out of 3.7 GiB
usable, leaving about 2.6–2.8 GiB available, with four containers running.

## Host totals (operating system and every container together)

| Date | Condition | Used | Available |
|---|---|---|---|
| 6 Oct 2026 | Idle; orchestrator and database only | ≈ 1.2 GiB | ≈ 2.6 GiB |
| 23 Nov 2026 | Idle | 1.18 GiB | 2.6 GiB |
| 25 Nov 2026 | After a reboot; workload A gateway added | ≈ 0.98 GiB | ≈ 2.8 GiB |
| 1 Dec 2026 | Idle; workload B added (four containers) | ≈ 1.25 GiB | ≈ 2.6 GiB |
| 7 Dec 2026 | Four minutes after a reboot; four containers | ≈ 1.0 GiB | ≈ 2.8 GiB |
| 21 Dec 2026 | Three minutes after a reboot; four containers | 1034 MiB (≈ 1.0 GiB) | 2793 MiB (≈ 2.7 GiB); no swap in use |

## Per container (Docker's figures)

| Date | Orchestrator | PostgreSQL | Workload A gateway | Workload B |
|---|---|---|---|---|
| 6 Oct 2026 | ≈ 463 MiB | ≈ 55 MiB | — | — |
| 25 Nov 2026 | ≈ 479 MiB | ≈ 74 MiB | 19 MiB at start, 80 MiB minutes later | — |
| 1 Dec 2026 | ≈ 595 MiB | ≈ 123 MiB | ≈ 25 MiB | 14–18 MiB |
| 7 Dec 2026 | 477 MiB | 73 MiB | 51 MiB | 43 MiB |
| 15 Dec 2026 | 612 MiB | 126 MiB | 29 MiB | 21 MiB |
| 21 Dec 2026 | 488 MiB | 80 MiB | 50 MiB | 48 MiB |

Workload B was also recorded at 15, 15, 16 and 19 MiB after its deployments on 4, 8, 9 and
14 Dec 2026. Both Node workloads run under a 128 MB cap.

## Limitations
- Point-in-time samples taken at idle, not continuous monitoring and not load tests.
- Docker's per-container figures can include file cache, which is why the gateway read 80 MiB
  shortly after one reboot and 21 MiB when re-measured the next day.
- Host totals and container figures are different measurements: the container rows do not add up
  to the host total, which also includes the operating system.
- Readings taken a few minutes after a reboot run higher for the Node workloads than settled
  idle readings, because of file cache.
