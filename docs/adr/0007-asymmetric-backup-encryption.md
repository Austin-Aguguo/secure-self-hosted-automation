# ADR 0007: Asymmetric backup encryption with `age`; private key never on the host

**Status:** accepted · **Decided:** October 2026

## Context
Backups leave the host nightly for cloud storage. They contain every database, every role
with its password hash, and the file-backed workload's data.

## Decision
Encrypt every backup with `age` to a **public key** before it leaves the host. The matching
private key lives only in the owner's password manager. It is typed at a hidden prompt during a
restore and never written to disk.

## Why public-key encryption
- A compromised or stolen host can create new backups but cannot decrypt any existing one,
  including those it can download from cloud storage.
- A compromised storage account yields only ciphertext.
- A symmetric key would have to live on the host to run unattended, so a host compromise would
  expose every backup ever taken. (This comparison is written for the reader; the record states
  the property, not a formal comparison.)

## Consequences
- No unattended restore is possible: a restore needs the operator and the password manager.
- **Key-person risk:** if the private key is lost, no one can open the backups. Mitigated by
  keeping it in the password manager; recorded in the [risk register](../governance/risk-register.md).
- The orchestrator's own encryption key is equally critical: without it, restored credentials
  cannot be decrypted. It is held the same way.
- Restore tests on 6 Oct, 23 Nov, 4 Dec, 15 Dec and 21 Dec 2026 decrypted real backups this way
  ([evidence](../../evidence/backup-and-restore.md)).
