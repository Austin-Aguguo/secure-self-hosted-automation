# ADR 0006: Two listeners on two networks for any backend that trusts identity headers

**Status:** accepted · **Decided:** 23 November 2026 · **Built and tested:** 25 November 2026

## Context
Workload A's gateway authenticates the owner from the identity headers that Serve sets. Those
headers are only trustworthy if Serve is the **only** route to the listener. The gateway must
also be callable by the orchestrator, which sits on a Docker network with it and could otherwise
send a forged identity header.

## Decision
One container, two listeners, two networks:
- **Tailnet-facing listener** (`:8787`) binds only the container's address on `wa_public`, a
  network no other container joins. It is published to the host as `127.0.0.1:8787` for Serve.
  It is not reachable from the internet: Serve is tailnet-only and Funnel does not map to it.
- **Internal listener** (`:8788`) binds only the container's address on `wa_internal`, shared
  with the orchestrator and PostgreSQL. It never reads identity headers and requires a shared key.
- `wa_internal` is `internal: true`: no route out and no published ports, so egress and the
  published port both use `wa_public`.
- Fixed addresses sit outside each network's automatic `ip_range`, so no other container can
  ever be handed them.

## Alternatives (weighed at the time)
- *One shared network and a source-address check on the listener.* The change request offered
  it as a fallback; rejected as dependent on Docker's address behaviour.

## Consequences
- Tested: a forged identity header through Serve came back as the caller's real login; from the
  orchestrator, the tailnet-facing listener was unreachable by name and by address; the internal
  listener answered 401 without the key and with a forged identity, 200 with the key
  ([evidence](../../evidence/access-and-isolation.md)). The pattern is reproducible in the
  [sandbox](../../demo/sandbox/).
- Accepted residual: a process on the host itself can reach `127.0.0.1:8787` and set any header.
  Only the operator has host access ([risk register](../governance/risk-register.md)).
