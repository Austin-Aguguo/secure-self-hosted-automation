# Deploy a workload release

## Workloads that run from a Git clone (workload B pattern)
1. The owner approves a specific commit and the new client cache name.
2. Run [deploy/guarded-deploy.sh](../../deploy/guarded-deploy.sh) `<full commit hash> <cache name>`.
   It stops **before changing anything** if the commit is not exactly `origin/main`, is not a
   fast-forward, adds package files, imports a non-built-in module, changes server code outside
   the allowlist, or leaves the cache name unchanged.
3. If it stops, review the reason. Widen a rule only on evidence, and record why.
4. On success it fast-forwards, force-recreates the container and verifies health, the log, the
   served cache name and an optional negative test.

## Workloads deployed as files (workload A pattern)
1. Unpack the approved release; check its checksum and its `VERSION` file.
2. Run [deploy/versioned-swap.sh](../../deploy/versioned-swap.sh) `deploy <folder> <version> <unpacked files>`.
   The running version is kept as `<folder>.<old version>`.
3. Run the release's own checks.
4. Rollback: `versioned-swap.sh rollback <folder> <version>`.

## Things that will catch you out
- `docker compose up -d` does **nothing** when only mounted code changed: the old process keeps
  running from memory while new static files are already served from disk. Force-recreate, then
  check the container's start time.
- A bind mount follows the folder, not its name: after renaming a mounted folder aside and putting
  a new one in its place, restart the container.
- Check a new release's start-up log for secrets before pasting it anywhere: Docker keeps it on disk.
- Keep at most one or two old copies; remove older ones when the release notes say so.
