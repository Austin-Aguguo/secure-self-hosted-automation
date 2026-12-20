#!/usr/bin/env bash
# Provenance: reconstructed. The record states that after the dump the job exports every
# orchestrator workflow and commits the compose file, init scripts and workload-gateway code
# to a PRIVATE Git repository, using a deploy key with write access to that repository only.
# .env is excluded by .gitignore. The mechanism below (export into the container, copy out,
# commit if anything changed) is a reconstruction.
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
: "${COMPOSE_DIR:?}" "${CONFIG_DEPLOY_KEY:?}" "${HC_PING_URL:?}"

fail() {
  curl -fsS -m 10 --retry 3 -o /dev/null "${HC_PING_URL}/fail" || true
  echo "Config snapshot FAILED: $1" >&2
  exit 1
}

compose() { docker compose --project-directory "$COMPOSE_DIR" "$@"; }

compose exec -T n8n sh -c 'rm -rf /tmp/wf-export && mkdir -p /tmp/wf-export &&
  n8n export:workflow --all --separate --output=/tmp/wf-export/' >/dev/null \
  || fail "workflow export"
rm -rf "$COMPOSE_DIR/workflows"
compose cp n8n:/tmp/wf-export "$COMPOSE_DIR/workflows" >/dev/null || fail "workflow copy"

cd "$COMPOSE_DIR"
git add -A
if git diff --cached --quiet; then
  echo "No changes"
  exit 0
fi
git -c user.name="platform-backup" -c user.email="platform-backup@localhost" \
  commit -q -m "Nightly config snapshot $(date +%Y-%m-%d)" || fail "commit"
GIT_SSH_COMMAND="ssh -i $CONFIG_DEPLOY_KEY -o IdentitiesOnly=yes" git push -q || fail "push"
echo "Config snapshot pushed"
