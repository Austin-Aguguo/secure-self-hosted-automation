# Residual risk register

Risks that remain after the controls in the [control matrix](control-matrix.md). Risks are
described qualitatively and are not scored: no formal likelihood or impact assessment has been
carried out.

**Basis** says where each decision was made:
- *Build record* — the owner accepted or mitigated the risk, with this reason, while building.
- *Review* — identified while preparing this repository; treatment decided by the owner on
  20 Dec 2026.
- *Open* — identified, with no treatment decided yet.

| ID | Risk | Basis | Treatment | Reason | Compensating controls | Revisit when |
|---|---|---|---|---|---|---|
| R01 | Single node: no high availability; any hardware fault stops every service | Review | Accept | Personal workloads; cost | Restart policies; reboot gates; dead-man's switch; encrypted off-site backup; documented rebuild | A workload needs availability guarantees |
| R02 | Data at rest on the device is unencrypted, including the secrets file | Build record | Accept | Full-disk encryption would block unattended recovery after power loss ([ADR 0008](../adr/0008-no-full-disk-encryption.md)) | Physical location controlled; off-site copies encrypted; secrets file mode 600 | The device leaves a controlled location |
| R03 | A process on the host can reach the gateway's loopback port and set any identity header | Build record | Accept | Only the operator has host access ([ADR 0006](../adr/0006-dual-listener-gateway.md)) | Key-only SSH; no other users; workloads never run on the host | Anyone else is given host access |
| R04 | Public webhook path depends on each workflow authenticating its callers | Build record | Mitigate | Webhooks must be public for an external integration | Rule: every public webhook uses a secret header; tested 403; test webhooks not public | A new external integration is added |
| R05 | Wireless uplink is a single point of failure | Build record | Accept | No cable run available | Wired port reserved as an emergency route; heartbeat alerts within about 10 minutes | A cable becomes available |
| R06 | Workload B has no external uptime check: a running but unhealthy container is not restarted and nothing alerts | Build record | Accept | Owner's decision for a low-impact sync service ([ADR 0012](../adr/0012-isolated-file-backed-workload.md)) | Host-level heartbeat catches a total outage; clients work offline and catch up | The workload holds data others depend on |
| R07 | Shared PostgreSQL instance: one failure affects every tenant | Review | Accept | RAM budget ([ADR 0005](../adr/0005-database-per-tenant.md)) | Instance-wide nightly dump; restore-tested | RAM is upgraded |
| R08 | Loss of the backup private key or the orchestrator's encryption key makes backups or stored credentials unrecoverable | Build record | Mitigate | Inherent to public-key backups | Both held in a password manager; never on the host | The password manager arrangement changes |
| R09 | Failure alerts include error text, which could contain personal data, sent to a messaging provider | Review | Accept | Error context makes alerts actionable | Alert channel used by the owner only | A workload starts handling other people's data |
| R10 | The orchestrator and database containers run on stock images without the workload hardening baseline | Review | Assess at the next orchestrator upgrade | Vendor images; hardening not yet assessed for them | Loopback-only orchestrator port; database never published; pinned versions | Next orchestrator upgrade |
| R11 | Images pinned by tag, not digest; the database image follows the `pg17` line | Review | Accept | Simple, deliberate upgrades | Official images; exact versions for the orchestrator and Node | Next upgrade cycle |
| R12 | Orchestrator–database traffic is unencrypted inside the Docker network | Build record | Accept | Traffic never leaves the host's Docker network | Database never published; per-role passwords | The database moves off the host |
| R13 | 14-day backup retention: corruption unnoticed for longer leaves no clean copy | Review | Accept | Storage and cost | Restore tests; append-only history tables | Data volume or importance grows |
| R14 | Key-person risk: one operator holds every credential and all operational knowledge | Review | Accept | Personal system | Written runbooks and build record | Anyone else depends on the platform |
| R15 | The private configuration repository holds monitoring URLs and alert identifiers | Build record | Mitigate | Needed for a complete rebuild | Repository private; deploy key scoped to it; this public repository built separately from templates | Its visibility is ever changed |
| R16 | The orchestrator's licence restricts offering it to others as a service | Build record | Mitigate | Sustainable Use License terms | Personal and internal use only; licence to be read before any client-facing use | Client-facing use is considered |
| R17 | Workload B can send user-selected content to Google's Gemini API on its unbilled tier; the provider terms limit unbilled use when an API client is made available to users in the owner's region | Open | Not yet decided | Single-user personal tool; see [third-party risk](third-party-risk.md#ai-providers) | Key in one container; monthly spend cap; requests only on demand; the user can choose the other provider | The owner decides on billing, or anyone else uses the workload |
| R18 | Newest tables not yet restore-tested; no recovery time measured | Build record | Open | Recent changes | Instance-wide dump covers them by design | Next restore test; a timed rebuild drill |
| R19 | The overlay node's public name is published in certificate-transparency logs, so the public webhook endpoint is discoverable by anyone | Review | Accept | Inherent to publicly trusted TLS certificates | Only `/webhook/*` answers; each webhook requires a secret; this repository does not link to the node | The public path gains new endpoints |
