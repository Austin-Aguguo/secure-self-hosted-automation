# Secret confinement

**Claims supported:** a secret is passed only to the container that uses it, and secrets do not
leak into logs.

## Live results

| Date | Test | Observed |
|---|---|---|
| 21 Dec 2026 | Presence of six secret variables (push signing key, gateway-to-orchestrator secret, workload B API token, both AI provider keys, orchestrator encryption key) checked in every container, without displaying any value | Each present in exactly one container, its owner |
| 15 Dec 2026 | Count of the push signing private key's variable in each container (counted, never displayed) | 1 in the workload A gateway; 0 in workload B, the orchestrator and PostgreSQL |
| 4 Dec 2026, and on 4, 8, 9 and 14 Dec deployments | Workload B start-up log scanned for the real API token, both AI provider key values and key-shaped strings | None found |
| 1 Dec 2026 | Workload B found to print its own token at start-up | Fixed in the workload's code; container recreated so Docker discarded the stored log |
| 2 Dec 2026 | Push signing keys generated | In a network-less container, written straight into `.env`, never displayed |
| 4 Dec 2026 | AI provider keys added | Typed at a hidden prompt straight into `.env`; passed to workload B only |

## Limitations
- The check covers the six secrets passed as environment variables. Secrets held only on the
  host (the backup configuration, the off-site storage token, deploy keys) are protected by file
  permissions and were not part of it.
- Secrets on the host itself are protected by file permissions only (mode 600); the disk is not
  encrypted ([ADR 0008](../docs/adr/0008-no-full-disk-encryption.md)).
