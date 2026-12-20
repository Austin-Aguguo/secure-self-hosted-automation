#!/usr/bin/env bash
# Provenance: reconstructed. Scripted form of the reboot gate recorded for the platform.
# Run on the host a few minutes after `sudo reboot`: every container came back on its own,
# the health-checked ones are healthy, the proxy configuration survived, and memory is noted.
set -uo pipefail
# shellcheck source-path=SCRIPTDIR
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
COMPOSE_DIR="${COMPOSE_DIR:-/opt/platform}"
boot="$(date -u -d "$(uptime -s)" +%s)"

healthy_or_unchecked() { [ "$1" = healthy ] || [ "$1" = none ]; }
not_before() { [ "$1" -ge "$2" ]; }

for svc in $(sudo docker compose --project-directory "$COMPOSE_DIR" ps --services); do
  cid="$(sudo docker compose --project-directory "$COMPOSE_DIR" ps -q "$svc")"
  if [ -z "$cid" ]; then fail "$svc not running"; continue; fi
  read -r state health started <<<"$(sudo docker inspect -f \
    '{{.State.Status}} {{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}} {{.State.StartedAt}}' "$cid")"
  expect "$svc is running" eq "$state" running
  expect "$svc health: $health" healthy_or_unchecked "$health"
  expect "$svc started after boot, unaided" not_before "$(date -u -d "$started" +%s)" "$boot"
done

mappings="$(sudo tailscale serve status 2>/dev/null | grep -c 'proxy' || true)"
expect "overlay proxy mappings present after reboot" not_before "${mappings:-0}" 1

echo
echo "Memory (host total, then per container; container figures may include page cache):"
free -m | awk 'NR==2 {printf "  host: %s MiB used, %s MiB available\n", $3, $7}'
sudo docker stats --no-stream --format '  {{.Name}}: {{.MemUsage}}'
summary
