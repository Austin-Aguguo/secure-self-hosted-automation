# Network exposure, isolation and authentication

**Claims supported:** no router ports are open; exactly one path is public and it refuses
unauthenticated calls; administration and private apps are tailnet-only; published ports refuse
the LAN; containers that share no network cannot reach each other; the gateway's trust boundary
holds against forged identity headers.

## Public exposure (October 2026; webhook tests on 6 Oct)

| Test | Observed |
|---|---|
| Throwaway published webhook, called from outside the home network **with** its secret header | 200 with the expected body |
| Same call **without** the header | 403 |
| Editor port from the public internet (PC with the overlay network off) | TLS handshake refused |
| `GET` of the webhook path from a separate mobile network | 404 (only `POST` is published) |
| `/webhook-test/…` and `/rest/settings` from a phone on mobile data; `/` from a PC off the tailnet | 404 |
| Same test URL from the tailnet, through the editor port | Worked |

The throwaway workflow and its credential were deleted afterwards and the path returned 404.

## Workload A gateway (25 Nov 2026, acceptance tests 1–7)

| # | Test | Observed |
|---|---|---|
| 1 | Phone with the overlay network on | Health check, app and identity echo loaded |
| 2 | Phone on mobile data, overlay off; also home Wi-Fi, overlay off | Did not connect |
| 3 | PC with the overlay off | Timed out on the gateway's port |
| 4 | Public routes after the change | `/` and `/rest/settings` 404; webhook path unchanged |
| 5 | Forged `Tailscale-User-Login` sent through Serve | Came back as the owner's real login; no identity or another login → 403 |
| 6 | Gateway ports from another LAN machine and from the host's LAN address | Refused |
| 6a | From inside the orchestrator container | Tailnet-facing listener unreachable by name and by address; internal listener 401 without the key, 401 with a forged identity, 200 with the key |
| 6b | Identity-echo endpoint switched off | 404 |
| 7 | `sudo reboot` | All three containers back unaided; Serve and Funnel unchanged |

Also checked: the gateway reached PostgreSQL, the orchestrator and outbound HTTPS; its code
mount was read-only; it ran as uid 1000. The echo endpoint was removed for good on 26 Nov 2026
before real data flowed (404 through Serve).

## Workload B (1 Dec 2026, and each deployment after)

| Test | Observed |
|---|---|
| Health and app through the tailnet-only port | Loaded; installed on the phone |
| API without the token / wrong token / correct token | 401 / 401 / 200 |
| From the LAN | Refused |
| Port binding | 127.0.0.1 only |
| Four path-traversal attempts against the static file server | Refused |
| Root filesystem and code mount | Read-only; process uid 1000; Node 24 |
| From inside the orchestrator container | Unreachable |
| Every API route without the token (4 Dec 2026, six routes) | 401 |

Test 2 (phone off the tailnet) was not run for workload B because of weak mobile signal; it was
accepted on the strength of the same test on the gateway's port.

## Bindings and hardening, re-checked (21 Dec 2026)

| Test | Observed |
|---|---|
| Listening addresses for the orchestrator, gateway, workload B and PostgreSQL ports on the host | The three published ports on `127.0.0.1` only; PostgreSQL not listening on the host |
| Runtime settings of both Node workload containers | Both: user `node`, read-only root filesystem, all capabilities dropped, `no-new-privileges`, 128 MiB memory, 0.5 CPU, init process, restart `unless-stopped` |

## Host access (6 Oct 2026)
SSH password and keyboard-interactive login disabled; a forced password attempt was refused.

## Limitations
- Manual tests run by the owner from the owner's own devices; results were recorded in the build
  log, not captured as raw output.
- No independent penetration test has been carried out.
- No automated re-testing on the live system. The 21 Dec checks ran as equivalent one-off
  commands; the scripts in [tests/gates](../tests/gates/) have not been run in their published form.

## Portfolio validation
The disposable [sandbox](../demo/sandbox/) reproduces the trust-boundary and isolation behaviour
with synthetic services. Its stand-in gateway was run on two loopback addresses on 20 Dec 2026:
each listener answered only on its own address, with the expected 200/401/403 results. The full
sandbox, with real Docker networks, passed in CI on 20 Dec 2026 ([tests/README.md](../tests/README.md)).
