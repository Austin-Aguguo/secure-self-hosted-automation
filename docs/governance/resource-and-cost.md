# Resource and cost governance

The platform treats 4 GB of RAM as a budget and spends it only on demonstrated need
([ADR 0001](../adr/0001-orchestration-not-compute.md), [ADR 0013](../adr/0013-scale-on-demonstrated-need.md)).

## Memory budget

| Consumer | Limit | Measured at idle (range across the build) |
|---|---|---|
| Whole host | 3.7 GiB usable | 0.98–1.25 GiB used; 2.6–2.8 GiB available |
| Orchestrator | No container limit | 463–612 MiB |
| PostgreSQL | `shared_buffers=128MB`, `max_connections=50` | 55–126 MiB |
| Workload A gateway | 128 MB, 0.5 CPU | 19–51 MiB (one reading of 80 MiB included file cache) |
| Workload B | 128 MB, 0.5 CPU | 14–43 MiB |

Measurements and their limits: [evidence/resource-utilisation.md](../../evidence/resource-utilisation.md).

## Controls that keep it within budget

| Control | Setting |
|---|---|
| Admission | A new container needs a stated need and a memory measurement after deployment |
| Concurrency | At most 5 orchestrator production executions at once; the rest queue |
| Scheduling | Heavy jobs (model calls, large payloads, batches) at least an hour apart; batches of 10–20 items |
| Maintenance window | No jobs during the nightly backup and automatic-reboot window |
| Clock changes | No jobs in the hour that local daylight-saving changes skip or repeat |
| Execution history | Pruned after 14 days; high-frequency jobs do not save successful runs |
| Logs | Docker logs rotated at 10 MB × 3 per container; system journal capped at 200 MB |
| Memory pressure | zram first; disk swap only as a last resort ([ADR 0009](../adr/0009-zram-before-disk-swap.md)) |
| Shared schedule | One planning schedule for every tenant's jobs, checked for collisions before a job is added; the orchestrator's published schedules are the source of truth |

## Cost

- **Hardware:** a repurposed laptop. No capacity upgrade has been bought; the agreed order, if
  a bottleneck is ever measured, is RAM to 8 GB, then an SSD.
- **Services:** the uptime monitor runs on its free tier. Plans for the other services are not
  recorded here.
- **AI spend:** workload B enforces a monthly cap of USD 2, computed from its own price settings.
  The provider's billing console, not the cap, is the authoritative figure.
- **Energy and connectivity:** not measured.

## What is deliberately not done
- No local models or bulk local embeddings.
- No separate task-runner container for the orchestrator until one is actually required.
- No image builds on the host.
