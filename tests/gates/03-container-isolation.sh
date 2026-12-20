#!/usr/bin/env bash
# Provenance: reconstructed. Scripted form of the cross-container tests recorded for the
# platform (the gateway's cross-container gate and the workload B isolation check).
# Run on the host.
#   INTERNAL_KEY_FILE  file holding the gateway's internal key (read, never printed)
#   OWNER_LOGIN        the owner's tailnet login, used to forge an identity header
# Header names are generic here; use the deployed gateway's real header names when running.
set -uo pipefail
# shellcheck source-path=SCRIPTDIR
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
: "${INTERNAL_KEY_FILE:?}" "${OWNER_LOGIN:?}"
COMPOSE_DIR="${COMPOSE_DIR:-/opt/platform}"

# Status code of a request made from inside the orchestrator container (busybox wget), or
# empty when nothing answered. Header values travel as environment variables, never on a
# command line.   status_from_orchestrator <url> [identity-login] [internal-key]
status_from_orchestrator() {
  sudo docker compose --project-directory "$COMPOSE_DIR" exec -T \
    -e U="$1" -e ID="${2:-}" -e K="${3:-}" n8n sh -c '
      set -- -S -q -O /dev/null -T 5
      [ -n "$ID" ] && set -- "$@" --header "Tailscale-User-Login: $ID"
      [ -n "$K" ]  && set -- "$@" --header "X-Internal-Key: $K"
      wget "$@" "$U" 2>&1 | awk "/HTTP\\//{print \$2; exit}"' || true
}

expect "orchestrator cannot reach workload B (no shared network)" \
  eq "$(status_from_orchestrator http://workload-b:8932/api/health)" ""
expect "orchestrator cannot reach the gateway's tailnet-facing listener by address" \
  eq "$(status_from_orchestrator http://10.250.10.2:8787/healthz)" ""
expect "orchestrator cannot reach the tailnet-facing listener by name" \
  eq "$(status_from_orchestrator http://workload-a-gateway:8787/healthz)" ""

ping_url=http://workload-a-gateway:8788/internal/ping
expect "internal listener refuses a request without the key (401)" \
  eq "$(status_from_orchestrator "$ping_url")" 401
expect "internal listener ignores a forged identity header (401)" \
  eq "$(status_from_orchestrator "$ping_url" "$OWNER_LOGIN")" 401

key="$(sudo cat "$INTERNAL_KEY_FILE")"
with_key="$(status_from_orchestrator "$ping_url" "" "$key")"
unset key
expect "internal listener accepts the key (200)" eq "$with_key" 200
summary
