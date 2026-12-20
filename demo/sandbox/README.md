# Disposable sandbox

A synthetic, throwaway copy of the platform's isolation design that anyone can run. It lets a
reviewer check the claims in this repository without access to the live system.

```bash
bash demo/sandbox/run-checks.sh      # needs Docker with Compose v2 and Docker Hub access
```

It starts PostgreSQL 17, a stand-in gateway, a stand-in workload B and two probe containers;
runs every check; and removes everything it created.

## What it demonstrates

| Check | Expected |
|---|---|
| Both workloads published on `127.0.0.1` only | PASS |
| Gateway health open; no identity, or a non-owner identity, refused; owner identity accepted | 200 / 403 / 403 / 200 |
| Workload B API: no token, wrong token, right token | 401 / 401 / 200 |
| From the orchestrator's networks: internal listener without key, with a forged identity, with the key | 401 / 401 / 200 |
| From the orchestrator's networks: the gateway's tailnet-facing listener, by address and by name | Unreachable |
| From the orchestrator's networks: workload B | Unreachable |
| From the internal network only: the internet | Unreachable |
| Hardening baseline on both workloads | PASS |
| PostgreSQL access-control suite | 27 passed |

## What it is not
- **Not the real code.** The gateway and workload B are short stand-ins written for the sandbox
  ([gateway-stub](gateway-stub/server.js), [workload-b-stub](workload-b-stub/server.js)). They
  reproduce one design property each, nothing more.
- **No overlay network.** Nothing replaces identity headers here, so a request from the host can
  set any identity. On the live platform only the overlay proxy can reach that port, and it
  overwrites the header. The sandbox shows the listener rules, not the proxy.
- **Dummy credentials.** Every password and key in [compose.yml](compose.yml) is a published dummy.

## Status
The stand-in services were tested on two loopback addresses on 20 Dec 2026: each listener
answered only on its own address with the expected codes, and the gateway refused to bind
`0.0.0.0`. The Compose file validates. A full run needs Docker Hub, which was not reachable from
the environment where this repository was assembled, so the first end-to-end run is the CI
`sandbox` job.
