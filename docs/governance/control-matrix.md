# Security control matrix

Self-assessed. Each row links a risk to the control that addresses it, where the control lives,
and the evidence that it works. Mappings show the principle each control serves; they are not a
claim of compliance. GDPR article numbers are the same in the UK GDPR and the EU GDPR for the
articles cited.

**Key:** ISO = ISO/IEC 27001:2022 Annex A control · CSF = NIST Cybersecurity Framework 2.0 category

| ID | Risk | Control | Implemented in | Evidence | GDPR | ISO | CSF |
|---|---|---|---|---|---|---|---|
| C01 | Administration exposed to the internet | Editor, REST API and test webhooks tailnet-only; no router ports | Overlay configuration; [ADR 0004](../adr/0004-overlay-network-ingress.md) | [Exposure tests](../../evidence/access-and-isolation.md) | 32(1)(b) | 8.20, 8.5 | PR.AA, PR.IR |
| C02 | Public webhook abused | One public path; every published webhook requires a secret header | Funnel path rule; tenant rule for every workflow | 403 without header, 6 Oct 2026 | 32(1)(b) | 8.5, 8.20 | PR.AA |
| C03 | LAN device bypasses the identity proxy | Every published port bound to `127.0.0.1` | [compose.yml](../../compose/compose.yml) | LAN refused, 25 Nov and 1 Dec 2026 | 32(1)(b) | 8.20, 8.22 | PR.IR |
| C04 | Co-located container forges an identity header | Dual-listener gateway; `internal: true` network; fixed addresses outside `ip_range` | [ADR 0006](../adr/0006-dual-listener-gateway.md) | Tests 5, 6a, 25 Nov 2026 | 25(1), 32(1)(b) | 8.22, 8.3 | PR.AA, PR.IR |
| C05 | One workload reaches another | Per-workload Docker networks | [compose.yml](../../compose/compose.yml) | Orchestrator cannot reach workload B | 25(1) | 8.22 | PR.IR |
| C06 | One tenant reads another's database | Database per tenant; `REVOKE CONNECT FROM PUBLIC` | [ADR 0005](../adr/0005-database-per-tenant.md) | Refused both ways, 23 Nov 2026 | 5(1)(f), 25(2) | 5.15, 8.3 | PR.AA, PR.DS |
| C07 | Application alters its own schema or privileges | Schema owner cannot log in; `NOINHERIT` client roles | [tenant template](../../postgres/tenant-template/) | Portfolio tests; live grants by design | 25(1) | 8.2, 5.18 | PR.AA |
| C08 | Orchestrator reads device credentials | Column-level grants omit credential columns | [40-grants.sql](../../postgres/tenant-template/40-grants.sql) | Live gateway-role denials; portfolio tests | 5(1)(c), 25(2) | 8.3 | PR.DS |
| C09 | History silently rewritten | Append-only and test-row-only delete triggers | [30-integrity.sql](../../postgres/tenant-template/30-integrity.sql) | 15 Dec 2026 tests | 5(1)(d), 5(2) | 8.15 | PR.DS |
| C10 | Database credential harvested by a spoofed server | Client accepts SCRAM-SHA-256 only | Workload A gateway client | Pre-deployment test, 15 Dec 2026 | 32(1)(b) | 8.5 | PR.AA |
| C11 | Compromised workload escalates on the host | Non-root, read-only root, all capabilities dropped, `no-new-privileges`, 128 MB / 0.5 CPU (Node workloads only) | [compose.yml](../../compose/compose.yml) | Read-only and uid 1000 checked, 25 Nov and 1 Dec 2026 | 32(1)(b) | 8.9, 8.19 | PR.PS |
| C12 | Supply-chain compromise through packages | Stock pinned images; dependency-free workloads; guard refuses package files | [ADR 0010](../adr/0010-pinned-stock-images-dependency-free.md) | [Release assurance](../../evidence/release-assurance.md) | 32(1)(b) | 8.19, 8.25 | GV.SC, PR.PS |
| C13 | Secret leaks to another container or a log | Per-container secret scoping; start-up log scanning | [compose.yml](../../compose/compose.yml); [guarded-deploy.sh](../../deploy/guarded-deploy.sh) | [Secret confinement](../../evidence/secret-confinement.md) | 32(1)(a)–(b) | 5.17, 8.12 | PR.DS |
| C14 | Personal data reaches a notification provider | Push payloads limited to fixed phrases; push hosts allowlisted | Workload A gateway | Off-list phrase refused (422), 15 Dec 2026 | 5(1)(c), 25(2), 28 | 5.14, 8.12 | PR.DS |
| C15 | Backups readable by whoever holds them | `age` public-key encryption; private key off the host | [ADR 0007](../adr/0007-asymmetric-backup-encryption.md) | Five restores with the off-host key | 32(1)(a) | 8.13, 8.24 | PR.DS |
| C16 | Data cannot be recovered | Nightly off-site backup; 14-day retention; repeated restore tests | [backup/](../../backup/) | [Backup and restore](../../evidence/backup-and-restore.md) | 32(1)(c), 32(1)(d) | 8.13, 5.30 | RC.RP |
| C17 | Failure or outage goes unnoticed | Dead-man's switch; per-job checks; independent alert channel | [ADR 0011](../adr/0011-independent-alerting-path.md) | Alert tests, Oct 2026 | 32(1)(b) | 8.16 | DE.CM |
| C18 | Known vulnerabilities left unpatched on the host | Unattended security updates with automatic reboot | [host/apt](../../host/apt/52unattended-upgrades-local) | Reboot gates | 32(1)(b) | 8.8 | PR.PS |
| C19 | Brute force against SSH | Key-only SSH (passphrase-protected key) | [host/sshd_config.d](../../host/sshd_config.d/10-key-only.conf) | Forced password refused, 6 Oct 2026 | 32(1)(b) | 8.5 | PR.AA |
| C20 | Unreviewed change breaks a control | Change requests with pre-agreed gates; guarded deploys; rollback copies | [Change control](change-control.md) | [Release assurance](../../evidence/release-assurance.md) | 25(1), 32(1)(d) | 8.32, 8.29 | ID.IM, PR.PS |
| C21 | Exhausted memory takes everything down | Per-workload caps; measured headroom; zram; concurrency limit | [Resource governance](resource-and-cost.md) | [Resource use](../../evidence/resource-utilisation.md) | 32(1)(b) | 8.6 | PR.IR |
| C22 | Processor uses personal data beyond its purpose | Third-party inventory; provider terms reviewed; AI keys scoped and capped | [Third-party risk](third-party-risk.md) | Terms review, 20 Dec 2026 | 28, 32(1) | 5.19, 5.23 | GV.SC |
