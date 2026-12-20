#!/usr/bin/env bash
# Provenance: reconstructed. Encodes the restore-test procedure recorded for the platform:
# decrypt the newest backup with the age private key typed at a hidden prompt (never written
# to disk), restore into a throwaway container with no network, compare with live, clean up.
#
# Run as the unprivileged operator, NOT with sudo: sudo closes extra file descriptors, so
# age could not read the key from the process substitution below. Docker calls use sudo.
#
# Usage:
#   restore-test.sh db    <pg_YYYY-MM-DD_HHMM.sql.gz.age> <database> [<database> ...]
#   restore-test.sh files <wb_YYYY-MM-DD_HHMM.tar.gz.age> <live data folder>
#
# "role ... already exists" errors during a database restore are expected and harmless.
set -euo pipefail
umask 077

mode="${1:?mode: db or files}"; backup="${2:?backup file}"; shift 2
[ -r "$backup" ] || { echo "cannot read $backup" >&2; exit 2; }
COMPOSE_DIR="${COMPOSE_DIR:-/opt/platform}"
PG_IMAGE="${PG_IMAGE:-pgvector/pgvector:pg17}"

work="$(mktemp -d)"
container="restore-test-$$"
cleanup() {
  sudo docker rm -f "$container" >/dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT

read -rsp "age secret key (input hidden): " AGE_KEY; echo
decrypt() { age -d -i <(printf '%s\n' "$AGE_KEY") "$backup"; }

case "$mode" in
db)
  [ "$#" -ge 1 ] || { echo "name at least one database to compare" >&2; exit 2; }
  sudo docker run -d --rm --network none --name "$container" \
    -e POSTGRES_PASSWORD="$(head -c 18 /dev/urandom | base64)" "$PG_IMAGE" >/dev/null
  until sudo docker exec "$container" pg_isready -U postgres -q; do sleep 1; done
  sleep 2   # the image restarts the server once after first-start initialisation

  # Output goes to the operator's own work folder; sudo is only for the docker call.
  # shellcheck disable=SC2024
  decrypt | gunzip | sudo docker exec -i "$container" psql -q -U postgres -d postgres \
    >"$work/restore.log" 2>&1 || true
  if grep -v -e 'already exists' "$work/restore.log" | grep -i 'error'; then
    echo "unexpected errors above"
  else
    echo "restore: no errors other than 'already exists'"
  fi

  status=0
  for db in "$@"; do
    # shellcheck disable=SC2024  # redirects write to the operator's own work folder
    sudo docker compose --project-directory "$COMPOSE_DIR" exec -T postgres \
      pg_dump -U postgres -s "$db" >"$work/live.sql"
    # shellcheck disable=SC2024
    sudo docker exec "$container" pg_dump -U postgres -s "$db" >"$work/restored.sql"
    if diff -q "$work/live.sql" "$work/restored.sql" >/dev/null; then
      echo "PASS  $db: schema, grants and triggers identical (pg_dump -s)"
    else
      echo "FAIL  $db: schema differs"; status=1
    fi
  done
  echo "Compare row counts for key tables by hand: see docs/runbooks/restore-test.md"
  exit "$status"
  ;;
files)
  live="${1:?live data folder}"
  mkdir "$work/restored"
  decrypt | tar -xzf - -C "$work/restored"
  restored="$work/restored/$(basename "$live")"
  if diff -r --exclude='*.tmp' "$live" "$restored" >/dev/null; then
    echo "PASS  restored folder identical to live, byte for byte (*.tmp excluded)"
  else
    echo "FAIL  restored folder differs from live"; exit 1
  fi
  ;;
*)
  echo "mode must be db or files" >&2; exit 2 ;;
esac
