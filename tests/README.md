# Tests

Two kinds of test live here. They prove different things and are never mixed.

## Live acceptance checks: [gates/](gates/)
Scripted forms of the acceptance tests run by hand on the live platform. They need the real
host, the real overlay network and real credentials, so they run there and nowhere else.

| Script | Run from | Checks |
|---|---|---|
| [01-public-exposure.sh](gates/01-public-exposure.sh) | A machine off the tailnet | Only the webhook path answers publicly, and it refuses requests without the secret |
| [02-host-bindings.sh](gates/02-host-bindings.sh) | The host | Published ports listen on loopback only; PostgreSQL not on the host |
| [03-container-isolation.sh](gates/03-container-isolation.sh) | The host | Orchestrator cannot reach workload B or the gateway's tailnet-facing listener; internal listener needs its key and ignores identity headers |
| [04-secret-confinement.sh](gates/04-secret-confinement.sh) | The host | Each secret present in its owning container only (counted, never printed) |
| [05-container-hardening.sh](gates/05-container-hardening.sh) | The host | Hardening baseline on the Node workloads |
| [06-after-reboot.sh](gates/06-after-reboot.sh) | The host, after `sudo reboot` | Every service back unaided; proxy mappings intact; memory |

**Status:** reconstructed from the recorded manual tests; **not yet run against the live system
in this form.** The recorded results of the original manual tests are in [evidence/](../evidence/).
Header names and some service names are generic: adjust them to the deployed ones before running.

## Portfolio validation: [portfolio/](portfolio/), [../postgres/tests](../postgres/tests/), [../demo/sandbox](../demo/sandbox/)
Checks of this repository's own code, with disposable fixtures and dummy credentials. They never
touch the live system. CI runs them all ([workflow](../.github/workflows/portfolio-checks.yml)).

| Check | Locally (20 Dec 2026) | GitHub Actions, first run (20 Dec 2026) |
|---|---|---|
| Shell syntax and ShellCheck (style level) on every script | Passed (ShellCheck 0.12.0) | Failed: see note |
| Both Compose files validate | Passed | Not reached: see note |
| Repository links and anchors resolve | Passed | Not reached: see note |
| Every code file declares its provenance and matches the register | Passed | Not reached: see note |
| No credentials or live identifiers (platform rules) | Passed | Not reached: see note |
| gitleaks | Passed | Passed, full history |
| PostgreSQL access-control suite (27 checks) | Passed on PostgreSQL 16 | Passed on PostgreSQL 17 |
| Diagrams render in both themes | Passed (mermaid-cli 12.2.0) | Passed |
| Disposable sandbox end to end | Stub services passed on loopback; full run not possible (no container registry access) | Passed |

**Note on the first run.** The runner's ShellCheck (0.9.0) flagged two style notes that the newer
0.12.0 used locally does not: an `A && B || C` shortcut in `deploy/versioned-swap.sh`, and a
function called only from a trap in the sandbox script. The static job stops at its first failing
step, so the checks after ShellCheck did not run. Both notes were fixed, and every script now
passes on ShellCheck 0.9.0 and 0.12.0; the latest result is on the repository's Actions tab.
