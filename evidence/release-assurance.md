# Guarded deployments, release gates and rollback

**Claims supported:** at least 18 versioned workload releases were deployed through the
platform's process between 26 Nov and 20 Dec 2026; each kept a rollback path; the deployment
guard stopped releases that needed review before anything changed; release gates were held open
when they failed.

These are releases of tenant workloads, written in their own projects and **deployed** through
this platform. The platform's contribution is the process: approval, guard checks, deployment and
verification.

## Release log

| Period | Workload | Releases | Rollback path |
|---|---|---|---|
| 26 Nov – 15 Dec 2026 | Workload A gateway | 6 | Previous version kept beside the new one; one-command rollback |
| 26 Nov – 20 Dec 2026 | Workload A static app | 7 | Same |
| 4 – 14 Dec 2026 | Workload B | 5 | Forward-fix commit restoring the previous version (no `git reset` on the host) |

## Notable outcomes

| Date | What happened | Why it matters |
|---|---|---|
| 1, 4 and 7 Dec 2026 | Workload B's sync acceptance test failed on 1 Dec and again on 4 Dec. The release stayed open until a fix was found (a client cache was serving stale data) and the test passed on two real devices on 7 Dec | Gates are held, not waived |
| 4 Dec 2026 | After a code update, a plain `docker compose up -d` left the old server code running in memory. A negative test (a request the new code must refuse) was accepted, exposing it. Re-run with `--force-recreate`; the request was then refused | A negative test proves which code is actually running |
| 8 Dec 2026 | Guard stopped a release before any change: the commit added a folder the owner's release note had not listed | Undeclared changes get reviewed |
| 9 Dec 2026 | Guard stopped a release before any change on a developer-tool file outside the served folder; the guard's rule was then narrowed to server code only | The control was tuned from evidence, not loosened in advance |
| 20 Dec 2026 | An outdated update script was run by mistake; it stopped at its version check and changed nothing | Scripts verify their own preconditions |

Each workload B deployment also checked: health; a start-up log free of secrets and errors; the
new cache name served through the proxy; non-served folders still 404; the stale-upload refusal
still in place; and the workload's own verification suite.

## Limitations
- No rollback has been needed, so none has been exercised on the live system.
- Releases are owner-approved; there is no second reviewer.
