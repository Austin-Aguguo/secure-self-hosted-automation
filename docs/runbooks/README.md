# Runbooks

Procedures the platform actually uses, generalised. Paths and names follow this repository's
conventions (`/opt/platform`, `workload-a-gateway`, `workload-b`), not the live system's.

| Runbook | Use when |
|---|---|
| [Rebuild from nothing](rebuild-from-nothing.md) | The host is lost or wiped |
| [Restore test](restore-test.md) | After any change to the backup design or the schema, and periodically |
| [Deploy a workload release](deploy-a-workload-release.md) | The owner has approved a new version of a workload |
| [Onboard a workload](onboard-a-workload.md) | A new tenant needs anything from the platform |
| [Server-down alert](server-down-alert.md) | The uptime monitor reports the heartbeat missing |
