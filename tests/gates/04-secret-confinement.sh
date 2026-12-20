#!/usr/bin/env bash
# Provenance: reconstructed. Scripted form of the confinement check recorded for the
# platform: count, never print, where each secret variable is set.
# Run on the host. Each secret must be present in exactly its owning service.
set -uo pipefail
# shellcheck source-path=SCRIPTDIR
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
COMPOSE_DIR="${COMPOSE_DIR:-/opt/platform}"

# variable=owning service
expected="VAPID_PRIVATE_KEY=workload-a-gateway
GATEWAY_TO_ORCHESTRATOR_SECRET=workload-a-gateway
WB_API_TOKEN=workload-b
ANTHROPIC_API_KEY=workload-b
GOOGLE_API_KEY=workload-b
N8N_ENCRYPTION_KEY=n8n"

services="$(sudo docker compose --project-directory "$COMPOSE_DIR" ps --services)"
while IFS='=' read -r var owner; do
  holders=""
  for svc in $services; do
    n="$(sudo docker compose --project-directory "$COMPOSE_DIR" exec -T "$svc" \
         sh -c "printenv $var >/dev/null && echo 1 || echo 0" 2>/dev/null)"
    [ "$n" = 1 ] && holders="$holders $svc"
  done
  if [ "$holders" = " $owner" ]; then pass "$var present in $owner only"
  else fail "$var present in:${holders:- none} (expected $owner only)"; fi
done <<<"$expected"
summary
