# Architecture decision records

These records were written retrospectively, for this repository, from the platform's running
decision log. Each keeps the date the decision was actually taken. Where a record lists an
alternative, it says whether that alternative was weighed at the time or is noted here for
the reader's benefit.

| # | Decision | Decided |
|---|---|---|
| [0001](0001-orchestration-not-compute.md) | Orchestration, not compute: RAM is the governing constraint | Oct 2026 |
| [0002](0002-minimal-os-and-docker-engine.md) | Debian 13 minimal and Docker Engine; operator outside the `docker` group | Oct 2026 |
| [0003](0003-postgresql-from-day-one.md) | PostgreSQL for the orchestrator from day one, on the pgvector image | Oct 2026 |
| [0004](0004-overlay-network-ingress.md) | Overlay-network ingress: tailnet-only administration, one public path | Oct 2026 |
| [0005](0005-database-per-tenant.md) | One PostgreSQL instance, one database per tenant, least-privilege roles | Oct 2026, extended Nov 2026 |
| [0006](0006-dual-listener-gateway.md) | Two listeners on two networks for any backend that trusts identity headers | Nov 2026 |
| [0007](0007-asymmetric-backup-encryption.md) | Asymmetric backup encryption with `age`; private key never on the host | Oct 2026 |
| [0008](0008-no-full-disk-encryption.md) | No full-disk encryption; encrypt what leaves the host instead | Oct 2026 |
| [0009](0009-zram-before-disk-swap.md) | Compressed RAM swap first, disk swap as a last resort | Oct 2026 |
| [0010](0010-pinned-stock-images-dependency-free.md) | Pinned stock images, read-only code mounts, dependency-free workloads | Nov–Dec 2026 |
| [0011](0011-independent-alerting-path.md) | An alerting path independent of every tenant | Oct 2026 |
| [0012](0012-isolated-file-backed-workload.md) | File-backed workload on its own network; container healthcheck only | Dec 2026 |
| [0013](0013-scale-on-demonstrated-need.md) | Scale up only on a demonstrated bottleneck | Oct 2026 |
