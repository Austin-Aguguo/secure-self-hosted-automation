#!/usr/bin/env bash
# Provenance: reconstructed. Scripted form of the binding checks recorded for the platform.
# Run on the host. Every published container port must listen on 127.0.0.1 only, and
# PostgreSQL must not listen on the host at all.
set -uo pipefail
# shellcheck source-path=SCRIPTDIR
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

listeners="$(ss -Hltn)"
for port in ${PUBLISHED_PORTS:-5678 8787 8932}; do
  addrs="$(awk -v p=":$port\$" '$4 ~ p {print $4}' <<<"$listeners")"
  if [ -z "$addrs" ]; then
    fail "nothing listening on port $port"
  elif grep -qvE "^127\.0\.0\.1:$port$" <<<"$addrs"; then
    fail "port $port listens beyond loopback" "$(tr '\n' ' ' <<<"$addrs")"
  else
    pass "port $port bound to 127.0.0.1 only"
  fi
done

pg="$(awk '$4 ~ /:5432$/ {print $4}' <<<"$listeners")"
expect "PostgreSQL is not published on the host" eq "$pg" ""
summary
