# ADR 0002: Debian 13 minimal and Docker Engine; operator outside the `docker` group

**Status:** accepted · **Decided:** October 2026

## Context
The laptop shipped with Windows. Its CPU cannot run Windows 11, and Windows 10 stopped
receiving security updates in October 2025.

## Decision
Wipe Windows and install Debian 13 minimal with no desktop, SSH and standard utilities only.
Install Docker Engine and the Compose plugin from Docker's own apt repository, not Docker
Desktop. Declare every service in one Compose file. Keep the operator account out of the
`docker` group, because membership is equivalent to root; administrative Docker commands use
`sudo`.

## Alternatives (weighed at the time)
- *Keep Windows 10.* Rejected: no security updates.
- *Docker Desktop.* Rejected: heavier, and adds a VM layer on a 4 GB machine.

## Consequences
- Low overhead: with every service running, the host idled at about 1.0–1.25 GiB used.
- Every privileged action is explicit (`sudo docker …`) and leaves an audit trail.
- Scripts must call `sudo` deliberately; a few tools live in `/usr/sbin` and also need it.
