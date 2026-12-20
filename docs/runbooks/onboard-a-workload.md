# Onboard a workload

A new tenant asks the platform for what it needs through a change request. The request is
written by the tenant, answered and built by the platform. Template below.

## What a workload is offered
- An orchestrator with authenticated public webhooks, a 5-run concurrency limit and 14-day
  execution history.
- Its own PostgreSQL database with an owner that cannot log in and one login per client, or its
  own data folder included in the encrypted nightly backup.
- A tailnet-only HTTPS port for a private app, with the caller's verified identity if it wants it.
- Nightly encrypted off-site backup, failure alerts and uptime checks.

## What a workload must accept
- Memory cap (128 MB is the default for a small Node service) and the hardening baseline.
- No npm packages unless the platform agrees to build an image.
- Secrets only in the server's `.env`, passed to its own container alone, entered by the owner.
- The scheduling rules and the workflow rules in [change control](../governance/change-control.md).

## Change request template

```markdown
# Change request: <workload name>

## What and why
<one paragraph>

## Proposed design
| Item | Proposal |
|---|---|
| Exposure | tailnet-only port / public webhook path / none |
| Container | image, memory, CPU, user |
| Networks | which, and why |
| Data | database (roles and tables) or data folder |
| Secrets | names only |
| Outbound access | which services, and what data goes to each |
| Monitoring | Docker healthcheck / uptime check |
| Backups | covered by the instance dump / folder to add |
| Scheduled jobs | name, time, heavy or light, duration |
| RAM | expected idle figure |

## Acceptance gates
1. Reachable as intended (with the overlay network on)
2. Not reachable off the tailnet / from the LAN / from other containers
3. Authentication refuses missing and wrong credentials
4. Database roles refuse everything outside their grants
5. Survives `sudo reboot` unaided
6. Backup includes it, and a restore test passes

## Questions for the platform
<numbered list>
```

## What the platform records afterwards
The design answers, what was actually built, every deviation, each gate result, the new memory
figures, and an updated tenant guide.
