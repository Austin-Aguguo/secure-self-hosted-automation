#!/usr/bin/env bash
# Provenance: reconstructed. Rebuilt from the record of the deployed backup job; the pipeline,
# order, encryption, retention and monitoring pings match the record, the text is new.
#
# Nightly job, run as root by platform-backup.service:
#   1. pg_dumpall (every database and every role) -> gzip -> age (public key) -> off-site
#   2. workload B data folder -> tar (skip *.tmp) -> age -> off-site
#      Runs only after step 1 has uploaded, so a failure here cannot cost the database backup.
#   3. delete off-site files older than the retention period
# The host holds only the age PUBLIC key: it can create backups but can never read one.
# platform-config-backup.sh runs next, from the same service.
set -euo pipefail
umask 077

conf="${PLATFORM_BACKUP_CONF:-/etc/platform-backup.conf}"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=platform-backup.conf.example
. "$conf"
: "${COMPOSE_DIR:?}" "${AGE_RECIPIENTS_FILE:?}" "${RCLONE_REMOTE:?}" "${RCLONE_FOLDER:?}"
: "${HC_PING_URL:?}" "${WB_DATA_DIR:?}"
retention="${RETENTION:-14d}"

stamp="$(date +%Y-%m-%d_%H%M)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

ping_monitor() {   # never let a monitoring outage fail the backup itself
  curl -fsS -m 10 --retry 3 -o /dev/null "${HC_PING_URL}${1:-}" || true
}
fail() {
  ping_monitor /fail
  echo "Backup FAILED: $1" >&2
  exit 1
}

ping_monitor /start

# Step 1: the whole PostgreSQL instance. New tenant databases are covered without any change.
pg_file="$work/pg_${stamp}.sql.gz.age"
docker compose --project-directory "$COMPOSE_DIR" exec -T postgres pg_dumpall -U postgres \
  | gzip \
  | age -R "$AGE_RECIPIENTS_FILE" -o "$pg_file" \
  || fail "database dump"
rclone copy "$pg_file" "$RCLONE_REMOTE:$RCLONE_FOLDER/" || fail "database upload"

# Step 2: file-backed workload data.
wb_file="$work/wb_${stamp}.tar.gz.age"
tar -C "$(dirname "$WB_DATA_DIR")" --exclude='*.tmp' -czf - "$(basename "$WB_DATA_DIR")" \
  | age -R "$AGE_RECIPIENTS_FILE" -o "$wb_file" \
  || fail "workload B archive"
rclone copy "$wb_file" "$RCLONE_REMOTE:$RCLONE_FOLDER/" || fail "workload B upload"

# Step 3: retention.
rclone delete --min-age "$retention" "$RCLONE_REMOTE:$RCLONE_FOLDER/" || fail "retention clean-up"

ping_monitor
echo "Backup OK: $(basename "$pg_file") $(basename "$wb_file")"
