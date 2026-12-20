# Architecture

How the platform is put together, layer by layer. Decisions and their alternatives are in the
[ADRs](adr/); test results are in [evidence](../evidence/).

## Network topology

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../architecture/network-topology-dark.svg">
  <img alt="Network topology: overlay ingress, loopback bindings, container networks and blocked paths" src="../architecture/network-topology.svg">
</picture>

*Thick amber: needs identity, a secret or a scoped role. Thin: permitted. Dotted red with a cross:
blocked, and tested. Open the image for full size. Source: [network-topology.mmd](../architecture/network-topology.mmd).*

## 1. Host
A repurposed laptop (Celeron N3060, 4 GB RAM of which 3.7 GiB usable, 500 GB HDD) running
Debian 13 minimal with no desktop. The lid switch is ignored, the battery acts as a short UPS,
and the network uplink is a USB wireless adapter that replaced a faulty built-in card; the wired
port is kept as an emergency route. Host settings: [host/](../host/).

## 2. Ingress
No router ports are open. All inbound traffic arrives through the Tailscale daemon:

| Path | Reachable from | Leads to |
|---|---|---|
| Funnel, `/webhook/*` only | The internet | Orchestrator webhooks; each must check a secret header |
| Serve, tailnet-only HTTPS port | Owner's devices on the tailnet | Orchestrator editor |
| Serve, tailnet-only HTTPS port | Owner's devices on the tailnet | Workload A gateway (identity headers set by Serve) |
| Serve, tailnet-only HTTPS port | Owner's devices on the tailnet | Workload B (bearer token) |

The host's own SSH server listens on the home LAN only (no router port) and accepts keys only;
it is the operator's administration path to the host itself.

Serve replaces any identity headers a client sends with the caller's verified identity.
Funnel traffic carries no identity headers. Everything else on the public name returns 404,
including the orchestrator's REST API and test webhooks.

## 3. Host bindings
Every published container port is bound to `127.0.0.1`, never `0.0.0.0`, so a device on the home
LAN cannot bypass the proxy. PostgreSQL is not published at all.

| Service | Published | Container port |
|---|---|---|
| Orchestrator | `127.0.0.1:5678` | 5678 |
| Workload A gateway, tailnet-facing listener | `127.0.0.1:8787` | 8787 |
| Workload A gateway, internal listener | not published | 8788 |
| Workload B | `127.0.0.1:8932` | 8932 |
| PostgreSQL | not published | 5432 |

## 4. Container networks

| Network | Type | Members | Purpose |
|---|---|---|---|
| `default` | bridge, egress allowed | orchestrator, PostgreSQL | Orchestrator to database; orchestrator egress to SaaS and AI APIs |
| `wa_public` | bridge, egress allowed | workload A gateway only | The gateway's tailnet-facing listener and its outbound push traffic |
| `wa_internal` | `internal: true`, no route out | workload A gateway, orchestrator, PostgreSQL | The gateway's internal listener; gateway to database |
| `wb` | bridge, egress allowed | workload B only | Workload B's API and its on-demand AI calls |

The orchestrator and PostgreSQL are members of **both** `default` and `wa_internal`. The gateway
is a **single container** with two listeners, each bound to that container's fixed address on one
network ([ADR 0006](adr/0006-dual-listener-gateway.md)). Fixed addresses sit outside each
network's automatic `ip_range`.

## 5. Workloads

| Workload | What it is | Runs as | Data |
|---|---|---|---|
| Orchestrator | n8n, pinned version, on PostgreSQL | Stock image | Its own database |
| Workload A | An identity-gated gateway for a private web app: serves the app, forwards reads and commands to orchestrator workflows, sends Web Push | Stock Node 24 image, read-only code mount, hardened | Its own tenant database (shared with its orchestrator workflows, separate roles) |
| Workload B | A file-backed sync service with on-demand AI suggestions | Stock Node 24 image, read-only code clone, hardened | One host folder, mode 700 |

The workloads' application code lives in separate repositories and is not part of this one.

## 6. Data
One PostgreSQL 17 instance (pgvector image), one database per tenant
([ADR 0005](adr/0005-database-per-tenant.md)). Pattern and tests: [postgres/](../postgres/).

## 7. Egress

| From | Network | To |
|---|---|---|
| Orchestrator | `default` | SaaS APIs, AI APIs, uptime monitor, alert bot |
| Workload A gateway | `wa_public` | Web push services (allowlisted hosts only); uptime monitor |
| Workload B | `wb` | AI providers, only when the user asks |
| Backup job (host) | host | Off-site storage, private Git repository, uptime monitor |

## 8. Observability
Docker healthchecks on both Node workloads; a heartbeat every five minutes to an external uptime
monitor; per-job uptime checks; an independent failure-alert channel
([ADR 0011](adr/0011-independent-alerting-path.md)).

## 9. Backup and recovery

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../architecture/disaster-recovery-dark.svg">
  <img alt="Backup and recovery: nightly encrypted dump, off-site copy, key custody and restore verification" src="../architecture/disaster-recovery.svg">
</picture>

Details: [backup/](../backup/) and the [restore-test runbook](runbooks/restore-test.md).
