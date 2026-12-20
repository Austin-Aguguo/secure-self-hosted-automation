#!/usr/bin/env bash
# Provenance: reconstructed. Generalises the guarded deploy script recorded for the
# file-backed workload. The checks and their order match the record; the text is new.
#
# Deploys an owner-approved commit of a workload that runs from a read-only Git clone on a
# stock image (no image build). It refuses, before changing anything, unless:
#   - origin/main is exactly the approved commit, and it fast-forwards from what is running
#   - no package-manager files appear (the workload must stay dependency-free)
#   - server code outside the allowlist is unchanged (anything else needs platform review)
#   - server code imports Node built-in modules only
#   - the client cache name was bumped in the service worker
# Then it fast-forwards, force-recreates the container (a plain `up -d` would leave the old
# code running from memory), and verifies the result.
#
# Usage: guarded-deploy.sh <full 40-character commit> <cache name>
# Settings (environment): see the block below.
set -euo pipefail

commit="${1:?full commit hash}"; cache="${2:?cache name, e.g. app-v12}"
COMPOSE_DIR="${COMPOSE_DIR:-/opt/platform}"
REPO_DIR="${REPO_DIR:-$COMPOSE_DIR/workload-b}"
SERVICE="${SERVICE:-workload-b}"
SERVER_DIR="${SERVER_DIR:-server}"
ALLOWED_SERVER_FILES="${ALLOWED_SERVER_FILES:-server/extract.js}"   # space-separated
SW_FILE="${SW_FILE:-pwa/sw.js}"
SERVICE_URL="${SERVICE_URL:?tailnet URL of the service, e.g. https://node.example-tailnet.ts.net:PORT}"
SECRET_VARS="${SECRET_VARS:-WB_API_TOKEN WB_ANTHROPIC_API_KEY WB_GOOGLE_API_KEY}"
NEGATIVE_TEST="${NEGATIVE_TEST:-}"   # optional command that must succeed only on the new code

stop() { echo "STOPPED before any change: $*" >&2; exit 1; }
say()  { echo "== $*"; }
compose() { sudo docker compose --project-directory "$COMPOSE_DIR" "$@"; }

[[ "$commit" =~ ^[0-9a-f]{40}$ ]] || stop "commit must be the full 40-character hash"
[[ "$cache" =~ ^[a-z0-9-]+-v[0-9]+$ ]] || stop "cache name must look like name-vN"

say "Checking the approved commit"
git -C "$REPO_DIR" fetch -q origin
[ "$(git -C "$REPO_DIR" rev-parse origin/main)" = "$commit" ] || stop "origin/main is not $commit"
git -C "$REPO_DIR" merge-base --is-ancestor HEAD "$commit" || stop "not a fast-forward"

changed="$(git -C "$REPO_DIR" diff --name-only HEAD "$commit")"
while IFS= read -r f; do [ -n "$f" ] && echo "   changed: $f"; done <<<"$changed"

say "Checking for package-manager files"
if git -C "$REPO_DIR" ls-tree -r --name-only "$commit" \
   | grep -E '(^|/)(package(-lock)?\.json|npm-shrinkwrap\.json|\.npmrc|yarn\.lock|pnpm-lock\.yaml|node_modules/)' ; then
  stop "package-manager files present; dependencies need a platform change"
fi

say "Checking server code changes against the allowlist"
while IFS= read -r f; do
  [ -z "$f" ] && continue
  case "$f" in "$SERVER_DIR"/*)
    allowed=no
    for a in $ALLOWED_SERVER_FILES; do [ "$f" = "$a" ] && allowed=yes; done
    [ "$allowed" = yes ] || stop "$f changed; server changes outside the allowlist need review"
  esac
done <<<"$changed"

say "Checking imports are Node built-ins only"
builtins="$(compose run --rm --no-deps -T --entrypoint node "$SERVICE" \
  -e 'console.log(require("module").builtinModules.join("\n"))')"
while IFS= read -r js; do
  git -C "$REPO_DIR" show "$commit:$js" \
    | grep -oE "(require\(|from )['\"][^'\"]+['\"]" | grep -oE "['\"][^'\"]+['\"]" | tr -d "'\"" \
    | while IFS= read -r mod; do
        case "$mod" in ./*|../*) continue ;; esac
        grep -qxF "${mod#node:}" <<<"$builtins" || { echo "   non-built-in import: $mod in $js"; exit 1; }
      done || stop "non-built-in module imported"
done < <(git -C "$REPO_DIR" ls-tree -r --name-only "$commit" -- "$SERVER_DIR" | grep -E '\.(c|m)?js$')

say "Checking the cache name was bumped"
sw="$(git -C "$REPO_DIR" show "$commit:$SW_FILE")"
grep -qF -e "'$cache'" -e "\"$cache\"" <<<"$sw" || stop "$cache not found in $SW_FILE"

say "Applying"
before="$(date -u +%s)"
git -C "$REPO_DIR" merge -q --ff-only "$commit"
compose up -d --force-recreate "$SERVICE"

say "Verifying"
cid="$(compose ps -q "$SERVICE")"
for _ in $(seq 1 30); do
  [ "$(sudo docker inspect -f '{{.State.Health.Status}}' "$cid")" = healthy ] && break; sleep 2
done
[ "$(sudo docker inspect -f '{{.State.Health.Status}}' "$cid")" = healthy ] || { echo "FAIL not healthy"; exit 1; }
started="$(date -u -d "$(sudo docker inspect -f '{{.State.StartedAt}}' "$cid")" +%s)"
[ "$started" -ge "$before" ] || { echo "FAIL container was not recreated"; exit 1; }
echo "   healthy; container started after the deploy began"

logs="$(compose logs --no-color "$SERVICE" 2>&1)"
for var in $SECRET_VARS; do   # values are compared, never printed
  val="$(sudo grep -E "^${var}=" "$COMPOSE_DIR/.env" | head -1 | cut -d= -f2-)"
  if [ -n "$val" ] && grep -qF -- "$val" <<<"$logs"; then echo "FAIL $var value appears in the log"; exit 1; fi
done
grep -qiE '\berror\b' <<<"$logs" && { echo "FAIL errors in the start-up log"; exit 1; }
echo "   start-up log free of secret values and errors"

served="$(curl -fsS "$SERVICE_URL/sw.js" || true)"
grep -qF "$cache" <<<"$served" || { echo "FAIL $cache not served"; exit 1; }
echo "   $cache served through the proxy"

if [ -n "$NEGATIVE_TEST" ]; then
  bash -c "$NEGATIVE_TEST" || { echo "FAIL negative test: the old code may still be running"; exit 1; }
  echo "   negative test passed"
fi
say "Deployed $commit"
