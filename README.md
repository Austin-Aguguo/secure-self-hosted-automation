# Secure Self-Hosted Automation Platform

[![portfolio-checks](https://github.com/Austin-Aguguo/secure-self-hosted-automation/actions/workflows/portfolio-checks.yml/badge.svg)](https://github.com/Austin-Aguguo/secure-self-hosted-automation/actions/workflows/portfolio-checks.yml)

**A secure, self-hosted automation platform, built on zero-trust networking principles, that runs
real workloads unattended on a repurposed 4 GB laptop.**

It hosts an automation engine, a shared PostgreSQL service and two isolated application
workloads. It holds real personal data, is reachable from anywhere by its owner, and is governed
as if an auditor will read it: every control was tested against a written acceptance gate before
it was relied on, and what has *not* been proven is listed alongside what has.

| | |
|---|---|
| **The problem** | Run AI-enabled automations and private apps that handle personal data, reachable from anywhere, without renting cloud infrastructure or opening the home network to the internet. |
| **The constraints** | 4 GB of RAM (3.7 GiB usable), a low-power Celeron CPU, a spinning disk, a home wireless connection, no budget, one operator. |
| **The approach** | Orchestrate, never compute. Treat memory as a budget, identity as the perimeter, and every tenant as untrusted by every other. |

## Results

- **No inbound router ports**, and exactly **one** public path, which refuses callers without its
  secret (403, tested from outside). The orchestrator's admin interface is reachable only on a
  private overlay network; host SSH accepts keys only.
- **About 1.0–1.25 GiB of RAM used at idle** with four containers running, leaving about 2.6 GiB free.
- **Tenant isolation at four layers**: network, database, column and container. Cross-tenant
  database access refused in both directions; history tables that even the owner cannot rewrite.
- **Nightly encrypted off-site backups** that the server itself cannot decrypt, and **five restore
  tests** that reproduced the data as it stood at backup time (identical schemas and files).
- **Unattended recovery**: every service returned on its own after each of five recorded reboot tests.
- **18 workload releases in under four weeks**, each with a rollback path; the deployment guard
  stopped two releases for review before anything changed.

Each result links to its evidence in [evidence/](evidence/), with dates and limitations.

## What it demonstrates

Security architecture and zero-trust networking principles · systems design under hard resource limits ·
privacy by design and data governance · PostgreSQL access control · operational resilience and
tested disaster recovery · change control and release assurance · third-party, licence and
AI-provider risk · honest technical documentation.

## System overview

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="architecture/system-overview-dark.svg">
  <img alt="System overview: owner devices and internet services pass an access gate into three fenced-off workloads, each with separate data, backed by encrypted off-site backups and monitoring" src="architecture/system-overview.svg">
</picture>

## Where to look

| You are | Start with |
|---|---|
| Hiring manager or recruiter | This page, then the [evidence summary](evidence/README.md) |
| Infrastructure or security engineer | [Architecture](docs/architecture.md), [compose.yml](compose/compose.yml), [PostgreSQL tenancy](postgres/), [decision records](docs/adr/) |
| Risk, compliance or privacy reviewer | [Governance](docs/governance/), the [control matrix](docs/governance/control-matrix.md) and [risk register](docs/governance/risk-register.md) |
| Legal operations or procurement | [Third-party and AI-provider risk](docs/governance/third-party-risk.md), [change control](docs/governance/change-control.md) |
| Interviewer | The [demonstration walkthrough](demo/README.md#2-interviewer-walkthrough-1215-minutes) and the [verification gaps](evidence/verification-gaps.md) |

Diagrams: [network topology](architecture/network-topology.svg) ·
[backup and disaster recovery](architecture/disaster-recovery.svg) ·
[editable sources](architecture/).

## How this repository is verified

Two kinds of verification, kept apart throughout:

- **Live verification** of the running system: manual acceptance tests run by the owner between
  October and December 2026, recorded with dates and results in [evidence/](evidence/).
- **Portfolio validation** of the code published here: shell linting, Compose validation, link
  and provenance checks, an identifier and secret scan, a 27-check PostgreSQL access-control
  suite, diagram rendering, and a disposable [sandbox](demo/sandbox/) that reproduces the
  isolation design with synthetic services. They run on every push in GitHub
  [Actions](.github/workflows/portfolio-checks.yml); on the first run, on 20 Dec 2026, the full
  sandbox and the PostgreSQL 17 suite both passed. Status per check: [tests/README.md](tests/README.md).

**Provenance.** The live system's files are private. The code here is *reconstructed* from the
written build record, *adapted* from source text in it, or *illustrative*; every file says which,
and the [register](docs/provenance.md) is checked in CI. Nothing here is presented as a copy of
deployed code.

## Authorship

Designed, built and operated by **Austin Aguguo**. Austin set the requirements, made the design
and risk decisions recorded in the ADRs, approved every change and release, ran every command on
the server and every device test, and operates the system.

AI assistance (Anthropic's Claude) was used throughout as a design reviewer and pair engineer:
drafting change requests, build scripts and acceptance checks, reviewing workload code before
deployment, and running pre-deployment tests in isolated environments. This repository was
assembled from the build record with the same assistance and reviewed by the author before
publication.

## Scope and limits

A single node with no high availability, running personal workloads for one user. It is not an
enterprise deployment and is not offered as a service. The governance material is a
self-assessment: it maps controls to GDPR, ISO/IEC 27001:2022 and NIST CSF 2.0 principles but
claims no compliance, audit or certification. The hosted workloads are treated here as generic
tenants; their application code is published separately.

**Deliberately not published:** hostnames, overlay network names, addresses, hardware
identifiers, exact software versions, job schedules and maintenance windows, endpoint paths,
monitoring URLs, workload names and the live configuration itself. The design is published so it
can be reviewed; the details that would help someone find or target the running system are not.
Its security does not depend on that secrecy: the one public path requires a secret on every call.

<details>
<summary><strong>Repository map</strong></summary>

```
secure-self-hosted-automation/
├── .github/
│   └── workflows/
│       └── portfolio-checks.yml
├── architecture/
│   ├── themes/
│   │   ├── dark.classdefs
│   │   ├── dark.json
│   │   ├── light.classdefs
│   │   └── light.json
│   ├── disaster-recovery-dark.svg
│   ├── disaster-recovery.mmd
│   ├── disaster-recovery.svg
│   ├── network-topology-dark.svg
│   ├── network-topology.mmd
│   ├── network-topology.svg
│   ├── README.md
│   ├── render.sh
│   ├── system-overview-dark.svg
│   ├── system-overview.mmd
│   └── system-overview.svg
├── backup/
│   ├── platform-backup.conf.example
│   ├── platform-backup.service
│   ├── platform-backup.sh
│   ├── platform-backup.timer
│   ├── platform-config-backup.sh
│   ├── README.md
│   └── restore-test.sh
├── compose/
│   ├── .env.example
│   ├── compose.yml
│   └── README.md
├── demo/
│   ├── sandbox/
│   │   ├── gateway-stub/
│   │   │   └── server.js
│   │   ├── initdb/
│   │   │   └── 02-tenant-template.sh
│   │   ├── probe/
│   │   │   └── probe.js
│   │   ├── workload-b-stub/
│   │   │   └── server.js
│   │   ├── compose.yml
│   │   ├── README.md
│   │   └── run-checks.sh
│   ├── README.md
│   └── safe-commands.md
├── deploy/
│   ├── guarded-deploy.sh
│   ├── README.md
│   └── versioned-swap.sh
├── docs/
│   ├── adr/
│   │   ├── 0001-orchestration-not-compute.md
│   │   ├── 0002-minimal-os-and-docker-engine.md
│   │   ├── 0003-postgresql-from-day-one.md
│   │   ├── 0004-overlay-network-ingress.md
│   │   ├── 0005-database-per-tenant.md
│   │   ├── 0006-dual-listener-gateway.md
│   │   ├── 0007-asymmetric-backup-encryption.md
│   │   ├── 0008-no-full-disk-encryption.md
│   │   ├── 0009-zram-before-disk-swap.md
│   │   ├── 0010-pinned-stock-images-dependency-free.md
│   │   ├── 0011-independent-alerting-path.md
│   │   ├── 0012-isolated-file-backed-workload.md
│   │   ├── 0013-scale-on-demonstrated-need.md
│   │   └── README.md
│   ├── governance/
│   │   ├── change-control.md
│   │   ├── control-matrix.md
│   │   ├── README.md
│   │   ├── resource-and-cost.md
│   │   ├── risk-register.md
│   │   └── third-party-risk.md
│   ├── runbooks/
│   │   ├── deploy-a-workload-release.md
│   │   ├── onboard-a-workload.md
│   │   ├── README.md
│   │   ├── rebuild-from-nothing.md
│   │   ├── restore-test.md
│   │   └── server-down-alert.md
│   ├── architecture.md
│   ├── lessons-learned.md
│   └── provenance.md
├── evidence/
│   ├── access-and-isolation.md
│   ├── backup-and-restore.md
│   ├── database-controls.md
│   ├── README.md
│   ├── reboot-recovery.md
│   ├── release-assurance.md
│   ├── resource-utilisation.md
│   ├── secret-confinement.md
│   └── verification-gaps.md
├── host/
│   ├── apt/
│   │   └── 52unattended-upgrades-local
│   ├── journald.conf.d/
│   │   └── size.conf
│   ├── logind.conf.d/
│   │   └── lid.conf
│   ├── modprobe.d/
│   │   └── blacklist-failed-nic.conf
│   ├── sshd_config.d/
│   │   └── 10-key-only.conf
│   ├── docker-daemon.json
│   ├── README.md
│   └── zramswap
├── postgres/
│   ├── initdb/
│   │   └── 01-orchestrator-db.sh
│   ├── tenant-template/
│   │   ├── 10-roles-and-database.sql
│   │   ├── 20-schema.sql
│   │   ├── 30-integrity.sql
│   │   └── 40-grants.sql
│   ├── tests/
│   │   ├── run-access-tests.sh
│   │   └── setup.sh
│   └── README.md
├── tests/
│   ├── gates/
│   │   ├── 01-public-exposure.sh
│   │   ├── 02-host-bindings.sh
│   │   ├── 03-container-isolation.sh
│   │   ├── 04-secret-confinement.sh
│   │   ├── 05-container-hardening.sh
│   │   ├── 06-after-reboot.sh
│   │   └── lib.sh
│   ├── portfolio/
│   │   ├── check_links.py
│   │   ├── check_provenance.py
│   │   └── scan_secrets.py
│   └── README.md
├── .gitignore
├── LICENSE
└── README.md
```

</details>

## Licence

Scripts and documentation: [MIT](LICENSE). Third-party software keeps its own licence; the
orchestrator (n8n) is under the Sustainable Use License.
