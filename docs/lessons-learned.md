# Lessons learned

Problems met during the build, and the control each one produced.

| Problem | What happened | Control adopted |
|---|---|---|
| Stale process after a code update | With code bind-mounted read-only, `docker compose up -d` after a `git pull` reported "Running" and changed nothing: the old server code stayed in memory while new static files were already served from disk. Exposed by a negative test | Force-recreate; check the container's start time; every deployment includes a test only the new code can pass |
| A bind mount follows the folder, not its name | Renaming a mounted folder aside and putting a new one in its place left the container serving the renamed, old folder | Restart after swapping a mounted folder; in-place edits need no restart |
| Fixed-address race on Docker networks | Docker hands out automatic addresses from the start of a subnet, so a container that starts first can take an address another service expects (`Address already in use`) | Give every network an `ip_range` and put fixed addresses outside it |
| Internal networks cannot publish ports | A network with `internal: true` has no route out and cannot carry a published port; a container on an internal and a normal network uses the normal one for both | Public port and egress on one network, privileged traffic on the internal one |
| Restrictive umask broke initialisation silently | `umask 077` made a mounted database init script unreadable inside the container; initialisation was skipped and the expected role never existed | Explicit permissions on mounted init files; verify roles after first start |
| `down -v` destroys data | `docker compose down -v` deletes named volumes | Never used once real data exists |
| Default database access | PostgreSQL grants `CONNECT` on every database to `PUBLIC` | Revoke on every tenant database; tested in both directions |
| A missing grant hides the trigger | Without an `UPDATE` grant, a role gets "permission denied" before an append-only trigger can fire | Treated as defence in depth; tests assert the right error for each role |
| Tools that print secrets | `docker compose config` prints every interpolated secret; one OAuth set-up screen prints the saved token; one workload logged its own token at start-up | `config --quiet` only; never screenshot set-up screens; scan start-up logs on every deploy; recreate a container to discard a log that leaked |
| `sudo` closes extra file descriptors | A key passed through process substitution was invisible to a command run under `sudo` | Decrypt as the operator; `sudo` only for Docker |
| `set -e` and one-shot services | `systemctl status` exits 3 for a finished one-shot unit, aborting scripts that had succeeded | Tolerate that exit code explicitly |
| Restore test against retention | A restore test postponed by two weeks lost its planned dump to the 14-day retention | Use the newest dump; schedule tests inside the window |
| Warm-reboot hardware fault | The built-in wireless card failed to power on after every warm reboot; driver options and PCI rescans did not help | Replace and block the driver; automatic reboots re-enabled only after a warm reboot with no cable passed |
| Error workflows and manual runs | The orchestrator runs its error workflow only for trigger-started runs, never manual ones | Test alerting with a published throwaway workflow that fails on purpose |
| Saving is not publishing | In n8n 2.x a saved workflow is not live until published, and edits after publishing need publishing again | Publish is an explicit step in every workflow rule |
| Key formats change | One provider's API keys changed format (new keys contain a dot) | Key-shape checks must not assume an old format |
| Shell history expansion | `!` inside double quotes triggers Bash history expansion | Avoid `!` in one-line commands, or use single quotes |
| Testing the public route from home | With the overlay network on, the public name resolves to the private address; weak mobile signal looks like a server fault | Turn the overlay off for public tests; repeat on a second network |
