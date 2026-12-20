#!/usr/bin/env bash
# Provenance: illustrative. Brings up the disposable sandbox, runs every check, tears it down.
# Needs Docker with Compose v2 and access to Docker Hub (postgres:17-alpine, node:24-alpine).
# Touches nothing outside its own containers, networks and anonymous volumes.
set -uo pipefail
cd "$(dirname "$0")" || exit 1
compose() { docker compose -f compose.yml "$@"; }
status=0

# shellcheck disable=SC2317,SC2329  # invoked by the EXIT trap (code differs by ShellCheck version)
cleanup() { compose --profile checks down -v --remove-orphans >/dev/null 2>&1 || true; }
trap cleanup EXIT

echo "== Starting the sandbox"
compose up -d --wait || { compose logs; exit 1; }

check_http() { # name want curl-args...
  local name=$1 want=$2; shift 2
  local got; got="$(curl -s -o /dev/null -m 5 -w '%{http_code}' "$@" || true)"
  if [ "$got" = "$want" ]; then echo "PASS  $name  [$got]"; else echo "FAIL  $name  [$got, want $want]"; status=1; fi
}

echo "== Host side (in production only the overlay proxy reaches these ports)"
for svc_port in "workload-a-gateway 8787" "workload-b 8932"; do
  # shellcheck disable=SC2086
  bound="$(compose port $svc_port)"
  case "$bound" in 127.0.0.1:*) echo "PASS  ${svc_port% *} published on loopback only  [$bound]" ;;
    *) echo "FAIL  ${svc_port% *} published as $bound"; status=1 ;; esac
done
gw=http://127.0.0.1:18787
check_http "gateway health is open" 200 "$gw/healthz"
check_http "gateway refuses a request with no identity" 403 "$gw/"
check_http "gateway refuses a non-owner identity" 403 -H 'Tailscale-User-Login: someone@example.com' "$gw/"
check_http "gateway accepts the owner identity" 200 -H 'Tailscale-User-Login: owner@example.com' "$gw/"
wb=http://127.0.0.1:18932
check_http "workload B API refuses a request with no token" 401 "$wb/api/state"
check_http "workload B API refuses a wrong token" 401 -H 'Authorization: Bearer wrong' "$wb/api/state"
check_http "workload B API accepts the token" 200 -H 'Authorization: Bearer sandbox-token-dummy' "$wb/api/state"

echo "== From the orchestrator's networks"
compose run --rm -T orchestrator-probe || status=1
echo "== From the internal network only"
compose run --rm -T internal-only-probe || status=1

echo "== Container hardening"
COMPOSE_DIR="$PWD" HARDENED_SERVICES="workload-a-gateway workload-b" \
  bash ../../tests/gates/05-container-hardening.sh || status=1

echo "== Database access control"
compose run --rm -T sql-tests || status=1

echo
if [ "$status" -eq 0 ]; then echo "ALL SANDBOX CHECKS PASSED"; else echo "SOME SANDBOX CHECKS FAILED"; fi
exit "$status"
