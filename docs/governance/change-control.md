# Change control and release assurance

How changes reach the platform. This is the process actually used during the build, written
down; it is not a formal ITIL or CAB process and there is one approver, the owner.

## Who may change what

| Change | Made by | Route |
|---|---|---|
| A tenant's application code or static files | The tenant's own project | Owner-approved release, deployed by the platform's guarded process |
| A database, schema, role or grant for a tenant | The platform | Change request |
| A container, network, port, mount, secret or environment variable | The platform | Change request |
| Exposing anything new to the internet, or a new tailnet-only port | The platform | Change request |
| The orchestrator's version or settings | The platform | Change request; version pinned |
| A tenant's scheduled job time | The tenant, via the owner | One-line change note checked against the shared schedule |

## Change requests
1. **Request.** The tenant writes what it needs and why, a proposed design, and its own
   acceptance tests. Requests are written to stand on their own.
2. **Design answers.** The platform answers each open question (port, network, monitoring,
   backup coverage, memory) and may change the design. Two real examples: the platform gave a
   workload its own network although the request had not asked for one, and ran it on a supported
   runtime image instead of the end-of-life one its repository specified.
3. **Staged build.** Each stage is small and reversible; old configuration is kept beside the
   new, with a rollback command.
4. **Acceptance gates.** Numbered tests written before the build, including adversarial ones
   (forged identity, off-tailnet, LAN, cross-container, reboot, restore). A change is complete
   when every gate has passed, or has been explicitly accepted with a reason on record.
5. **Record.** The build record is updated with what was actually built (not what was planned),
   every deviation and every gate result. Tenants receive a short derived guide, re-issued
   whenever the platform changes.

## Releases of tenant code
- **Approval:** the owner approves a specific commit or archive.
- **Guard:** for workloads that run from a Git clone, [guarded-deploy.sh](../../deploy/guarded-deploy.sh)
  refuses to proceed unless the commit is a fast-forward of what is running, has no package
  files, imports built-in modules only, changes no server code outside an allowlist, and bumps the
  client cache. Anything else goes back for review.
- **Apply:** force-recreate the container so the new code is the code running.
- **Verify:** health, a clean log, the right version served through the proxy, non-served paths
  still hidden, and a negative test only the new code passes.
- **Rollback:** the previous version is kept beside the new one, or restored by a forward-fix
  commit. No history rewriting on the host.

## Rules every scheduled job follows
1. Attach the platform's error workflow, so failures alert.
2. If it runs on a schedule, ping its own uptime check on success.
3. Publish it: saving does not make an n8n workflow live.
4. Authenticate every public webhook.
5. Check its time against the shared schedule; heavy jobs at least an hour apart.
6. Never attach the error workflow to the heartbeat, and never unpublish either of them.
7. Delete throwaway test workflows and credentials before the nightly snapshot.

## Evidence
[evidence/release-assurance.md](../../evidence/release-assurance.md) records the releases, the
two stops by the guard, the stale process caught by a negative test, and the gate held open
until it passed.
