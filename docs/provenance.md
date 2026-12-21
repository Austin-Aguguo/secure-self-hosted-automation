# Provenance register

Where every code and configuration file in this repository comes from. The live system's own
files are not published: they carry live identifiers and sit in a private repository whose
history also holds operational detail. This repository was built fresh, from templates, with no
history carried over.

## Classes

| Class | Meaning |
|---|---|
| **reconstructed** | Rebuilt from the written build record of the deployed system. Every setting traces to that record, and names are generalised, but the text is new: it is **not** a copy of the deployed file and should not be read as one. |
| **adapted** | Derived from source text in the build record (for example SQL from an approved change request), with names generalised and the example data replaced. |
| **illustrative** | Written for this repository to show a pattern, test it, or demonstrate it. Never deployed in this form. |

No file in this repository is a sanitised copy of a deployed file. Each code file states its class
in its first lines; JSON files, which cannot carry comments, are covered by this register alone.
[tests/portfolio/check_provenance.py](../tests/portfolio/check_provenance.py) fails CI if a header
is missing or disagrees with this register.

## Register

| File | Class | Notes |
|---|---|---|
| `compose/compose.yml` | reconstructed | Service, network and variable names generalised; one volume and the database health-check command assumed (marked) |
| `compose/.env.example` | illustrative | Names only; placeholder values |
| `postgres/initdb/01-orchestrator-db.sh` | reconstructed | Includes a `REVOKE` that was applied by hand on the live system |
| `postgres/tenant-template/10-roles-and-database.sql` | adapted | Role model of the tenant database |
| `postgres/tenant-template/20-schema.sql` | illustrative | Example tables, not the tenant's schema |
| `postgres/tenant-template/30-integrity.sql` | adapted | Trigger logic of the deployed guards |
| `postgres/tenant-template/40-grants.sql` | adapted | Grant pattern of the tenant database |
| `postgres/tests/setup.sh` | illustrative | Test harness |
| `postgres/tests/run-access-tests.sh` | illustrative | Test harness |
| `host/sshd_config.d/10-key-only.conf` | reconstructed | |
| `host/logind.conf.d/lid.conf` | reconstructed | |
| `host/zramswap` | reconstructed | |
| `host/docker-daemon.json` | reconstructed | |
| `host/journald.conf.d/size.conf` | reconstructed | |
| `host/apt/52unattended-upgrades-local` | reconstructed | Reboot time withheld |
| `host/modprobe.d/blacklist-failed-nic.conf` | illustrative | Module name replaced with a placeholder |
| `backup/platform-backup.sh` | reconstructed | |
| `backup/platform-config-backup.sh` | reconstructed | Shape checked against the live job's log on 21 Dec 2026; the file-copy step is reconstructed |
| `backup/platform-backup.conf.example` | illustrative | |
| `backup/platform-backup.service` | reconstructed | |
| `backup/platform-backup.timer` | reconstructed | Real time withheld; `daily` shown |
| `backup/restore-test.sh` | reconstructed | Combines the database and file restore procedures |
| `deploy/guarded-deploy.sh` | reconstructed | Generalised from one workload's script |
| `deploy/versioned-swap.sh` | reconstructed | Generalised from one workload's update scripts |
| `tests/gates/lib.sh` | illustrative | |
| `tests/gates/01-public-exposure.sh` | reconstructed | Scripted form of manual tests |
| `tests/gates/02-host-bindings.sh` | reconstructed | Scripted form of manual tests |
| `tests/gates/03-container-isolation.sh` | reconstructed | Scripted form of manual tests |
| `tests/gates/04-secret-confinement.sh` | reconstructed | Extends a one-variable manual test to six |
| `tests/gates/05-container-hardening.sh` | reconstructed | Scripted form of manual checks |
| `tests/gates/06-after-reboot.sh` | reconstructed | Scripted form of manual tests |
| `tests/portfolio/check_links.py` | illustrative | |
| `tests/portfolio/check_provenance.py` | illustrative | |
| `tests/portfolio/scan_secrets.py` | illustrative | |
| `demo/sandbox/compose.yml` | illustrative | Dummy credentials by design |
| `demo/sandbox/initdb/02-tenant-template.sh` | illustrative | |
| `demo/sandbox/gateway-stub/server.js` | illustrative | Stand-in, not the real gateway |
| `demo/sandbox/workload-b-stub/server.js` | illustrative | Stand-in, not the real workload |
| `demo/sandbox/probe/probe.js` | illustrative | |
| `demo/sandbox/run-checks.sh` | illustrative | |
| `architecture/render.sh` | illustrative | |
| `architecture/themes/light.json` | illustrative | |
| `architecture/themes/dark.json` | illustrative | |
| `architecture/themes/light.classdefs` | illustrative | |
| `architecture/themes/dark.classdefs` | illustrative | |
| `.github/workflows/portfolio-checks.yml` | illustrative | |

## Documents
- **Diagrams** are drawn from the build record; every blocked path in the topology diagram was tested.
- **Evidence** transcribes results recorded in the build log; no output is reconstructed.
- **ADRs** were written retrospectively from the decision log and keep their original dates.
- **Governance documents** are the owner's self-assessment; see [governance](governance/README.md).
