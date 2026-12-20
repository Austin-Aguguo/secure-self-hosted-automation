# ADR 0008: No full-disk encryption; encrypt what leaves the host instead

**Status:** accepted · **Decided:** October 2026

## Context
The server runs unattended and reboots automatically after security updates. Power cuts happen.

## Decision
Do not encrypt the disk. Full-disk encryption needs a passphrase at every boot, so any power
cut or automatic reboot would leave the server locked until someone typed it. Confidentiality is
enforced where data leaves the host: off-site backups are encrypted ([ADR 0007](0007-asymmetric-backup-encryption.md)).

## Alternatives (weighed at the time)
- *Full-disk encryption with a boot passphrase.* Rejected for availability.
- *Network-bound or TPM-based unlock.* Not weighed at the time; noted here as the obvious next
  option if the threat model changes.

## Consequences
- **Accepted residual risk:** anyone with physical possession of the device can read its data
  at rest, including the `.env` file of secrets. Physical location is controlled; recorded in the
  [risk register](../governance/risk-register.md).
- Unattended recovery works: reboot tests on 6 Oct, 25 Nov and 7 Dec 2026 brought every service
  back without anyone present ([evidence](../../evidence/reboot-recovery.md)).
