# ADR 0010: Pinned stock images, read-only code mounts, dependency-free workloads

**Status:** accepted · **Decided:** November–December 2026

## Context
Workloads are small Node services written in their own repositories. Building images on the
host costs RAM, time and a package-manager supply chain. One workload's repository shipped a
Dockerfile pinned to Node 20, which reached end of life on 30 April 2026.

## Decision
- Run each workload on the **stock** `node:<version>-alpine` image, pinned to an exact Node 24
  LTS release in `.env`. Node 24 was chosen over 22 because 22 ends support on 30 April 2027.
- Mount the workload's code **read-only** from a clone of its repository (read-only deploy key,
  one repository only); the only writable mount is the workload's data folder, where it has one.
- Workloads must use the Node standard library only. Anything needing npm packages, new
  variables, ports or mounts becomes a platform change.
- The orchestrator is pinned to an exact version and upgraded deliberately; nothing tracks `latest`.
- Every workload container runs non-root with a read-only root filesystem, all capabilities
  dropped, `no-new-privileges`, an init process, 128 MB and 0.5 CPU.

## Alternatives (weighed at the time)
- *Build from the workload's own Dockerfile.* Rejected: end-of-life runtime.
- *Node 22 LTS.* Rejected for its earlier end of support.

## Consequences
- No image builds on the host and no third-party package tree to audit.
- New code ships with `git pull` plus a container recreate. A plain `up -d` does not reload code
  mounted from a folder (see [lessons](../lessons-learned.md)); the guarded deploy script forces it.
- The hardening baseline applies to the two Node workloads only. The orchestrator and PostgreSQL
  run on their stock images without it; recorded in the [risk register](../governance/risk-register.md).
- Images are pinned by tag, not by digest.
