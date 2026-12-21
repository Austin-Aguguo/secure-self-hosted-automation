#!/usr/bin/env bash
# Provenance: reconstructed. The record states that after the dump the job exports every
# orchestrator workflow and commits the compose file, init scripts and workload-gateway code
# to a PRIVATE Git repository, using a deploy key with write access to that repository only.
# The live job's log (checked 21 Dec 2026) confirms the shape used here: it works in a
# separate clone of that repository, copies the workflow export out of the orchestrator
# container into `workflows/`, commits only when something changed, and logs "No changes" or
# "Pushed changes". How the configuration files are copied into the clone is reconstructed.
#
# Why the repository must stay private: workflow exports can contain monitoring ping URLs,
# endpoint paths and chat identifiers. Credentials themselves are not exported; their
# restorable copy is the database dump plus the orchestrator's encryption key.
set -euo pipefail
umask 077

conf="${PLATFORM_BACKUP_CONF:-/etc/platform-backup.conf}"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=platform-backup.conf.example
. "$conf"
: "${COMPOSE_DIR:?}" "${CONFIG_REPO_DIR:?}" "${CONFIG_DEPLOY_KEY:?}" "${HC_PING_URL:?}"

fail() {
  curl -fsS -m 10 --retry 3 -o /dev/null "${HC_PING_URL}/fail" || true
  echo "Config snapshot FAILED: $1" >&2
  exit 1
}

compose() { docker compose --project-directory "$COMPOSE_DIR" "$@"; }

cd "$CONFIG_REPO_DIR" || fail "no configuration clone at $CONFIG_REPO_DIR"

# Configuration only: never .env, data folders or workload clones.
cp "$COMPOSE_DIR/compose.yml" . || fail "copy compose file"
for d in initdb workload-a-gateway; do
  rm -rf "./$d"
  cp -a "$COMPOSE_DIR/$d" "./$d" || fail "copy $d"
done

# Workflows: export inside the orchestrator container, then copy out.
compose exec -T n8n sh -c 'rm -rf /tmp/wf && mkdir -p /tmp/wf &&
  n8n export:workflow --all --separate --output=/tmp/wf/' >/dev/null \
  || fail "workflow export"
rm -rf ./workflows && mkdir -p ./workflows
compose cp n8n:/tmp/wf/. workflows/ || fail "workflow copy"

git add -A
if git diff --cached --quiet; then
  echo "No changes"
  exit 0
fi
git commit -q -m "Config snapshot $(date -Is)" || fail "commit"
GIT_SSH_COMMAND="ssh -i $CONFIG_DEPLOY_KEY -o IdentitiesOnly=yes" git push -q origin main || fail "push"
echo "Pushed changes"
