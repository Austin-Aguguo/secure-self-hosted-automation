#!/usr/bin/env bash
# Provenance: reconstructed. Checks the hardening baseline on the containers that carry it
# (the two Node workloads). The orchestrator and PostgreSQL run on stock images without this
# baseline and are deliberately not checked here.
#   COMPOSE_DIR        folder holding compose.yml (default /opt/platform)
#   HARDENED_SERVICES  services to check (default "workload-a-gateway workload-b")
set -uo pipefail
# shellcheck source-path=SCRIPTDIR
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
COMPOSE_DIR="${COMPOSE_DIR:-/opt/platform}"

has() { [[ "$1" == *"$2"* ]]; }

for svc in ${HARDENED_SERVICES:-workload-a-gateway workload-b}; do
  cid="$(sudo docker compose --project-directory "$COMPOSE_DIR" ps -q "$svc")"
  if [ -z "$cid" ]; then fail "$svc is not running"; continue; fi
  got="$(sudo docker inspect -f \
    '{{.Config.User}}|{{.HostConfig.ReadonlyRootfs}}|{{.HostConfig.CapDrop}}|{{.HostConfig.SecurityOpt}}|{{.HostConfig.Memory}}|{{.HostConfig.NanoCpus}}|{{.HostConfig.Init}}|{{.HostConfig.RestartPolicy.Name}}' "$cid")"
  IFS='|' read -r user ro capdrop secopt mem cpus init restart <<<"$got"
  expect "$svc runs as user node" eq "$user" node
  expect "$svc root filesystem is read-only" eq "$ro" true
  expect "$svc drops all capabilities" has "$capdrop" ALL
  expect "$svc sets no-new-privileges" has "$secopt" no-new-privileges
  expect "$svc memory capped at 128 MiB" eq "$mem" 134217728
  expect "$svc CPU capped at 0.5" eq "$cpus" 500000000
  expect "$svc runs an init process" eq "$init" true
  expect "$svc restart policy is unless-stopped" eq "$restart" unless-stopped
done
summary
