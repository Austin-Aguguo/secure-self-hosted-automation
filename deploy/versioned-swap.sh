#!/usr/bin/env bash
# Provenance: reconstructed. Generalises the update pattern recorded for the workload A
# gateway and its static app: the running version is kept beside the new one under a
# versioned name, and one command rolls back.
#
# Why a restart is needed: a bind mount follows the folder, not its name. After the old folder
# is renamed aside, a running container keeps serving it until the container restarts.
#
# Usage:
#   versioned-swap.sh deploy   <folder> <new-version> <unpacked new files>
#   versioned-swap.sh rollback <folder> <version to restore>
set -euo pipefail

COMPOSE_DIR="${COMPOSE_DIR:-/opt/platform}"
SERVICE="${SERVICE:-workload-a-gateway}"
action="${1:?deploy or rollback}"; folder="${2:?folder name, e.g. workload-a-static}"
cd "$COMPOSE_DIR"

current_version() { cat "$folder/VERSION" 2>/dev/null || echo unknown; }

case "$action" in
deploy)
  new_version="${3:?new version}"; src="${4:?unpacked new files}"
  if [ ! -f "$src/VERSION" ] || [ "$(cat "$src/VERSION")" != "$new_version" ]; then
    echo "VERSION in $src does not say $new_version" >&2; exit 1
  fi
  old="$folder.$(current_version)"
  if [ -e "$old" ]; then
    echo "$old already exists; refusing to overwrite a kept copy" >&2; exit 1
  fi
  mv "$folder" "$old"
  cp -a "$src" "$folder"
  chmod -R a+rX "$folder"       # the container runs as uid 1000 and reads it read-only
  sudo docker compose restart "$SERVICE"
  echo "deployed $new_version; previous kept as $old"
  ;;
rollback)
  version="${3:?version to restore}"
  [ -d "$folder.$version" ] || { echo "no kept copy $folder.$version" >&2; exit 1; }
  mv "$folder" "$folder.rolled-back-$(current_version)"
  mv "$folder.$version" "$folder"
  sudo docker compose restart "$SERVICE"
  echo "rolled back to $version"
  ;;
*) echo "action must be deploy or rollback" >&2; exit 2 ;;
esac
