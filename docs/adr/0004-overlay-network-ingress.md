# ADR 0004: Overlay-network ingress: tailnet-only administration, one public path

**Status:** accepted · **Decided:** October 2026

## Context
The owner needs remote access to the editor and the private apps. One integration (a
messaging platform's webhooks) must reach the orchestrator over public HTTPS.

## Decision
Open no router ports. Use Tailscale:
- **Serve** publishes the editor and private apps on tailnet-only HTTPS ports. On each proxied
  request it sets the caller's verified identity headers, replacing any the client sent.
- **Funnel** publishes exactly one path, `/webhook/*`, to the internet. Every published webhook
  must authenticate callers with a secret header (or the platform's own secret-token scheme).
- Every container port the proxy reaches is bound to `127.0.0.1`, so the home LAN cannot bypass
  the proxy.

## Alternatives
- *Router port forwarding with a public reverse proxy.* Rejected at the time ("no router ports
  opened"): a larger attack surface and certificate management on the host.

## Consequences
- Zero inbound router ports. This is **not** zero public exposure: the webhook path is public by
  design and its protection is per-workflow authentication, tested on 6 Oct 2026
  ([evidence](../../evidence/access-and-isolation.md)).
- Test webhooks (`/webhook-test/…`) are deliberately unreachable from outside, so external
  services can only call published workflows.
- Dependency on one overlay vendor; the single public path could move to any reverse proxy.
