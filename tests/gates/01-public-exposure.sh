#!/usr/bin/env bash
# Provenance: reconstructed. Scripted form of the exposure tests recorded for the platform
# (run by hand from a phone on mobile data and from a PC with the overlay network off).
#
# Run from a machine that is NOT on the tailnet. Confirms that only the public webhook path
# answers from the internet, and that it refuses requests without the secret header.
#   NODE_FQDN          public node name, e.g. node.example-tailnet.ts.net
#   TEST_WEBHOOK_PATH  a published throwaway webhook that requires the header, e.g. gate-check
#   PRIVATE_PORTS      tailnet-only HTTPS ports to probe (default "8443")
set -uo pipefail
# shellcheck source-path=SCRIPTDIR
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"
: "${NODE_FQDN:?}" "${TEST_WEBHOOK_PATH:?}"
base="https://$NODE_FQDN"

expect "site root is not served publicly (404)" eq "$(http_status "$base/")" 404
expect "orchestrator REST API is not public (404)" eq "$(http_status "$base/rest/settings")" 404
expect "test webhooks are not public (404)" eq "$(http_status "$base/webhook-test/$TEST_WEBHOOK_PATH")" 404
expect "public webhook refuses a request without the secret header (403)" \
  eq "$(http_status -X POST "$base/webhook/$TEST_WEBHOOK_PATH")" 403

for port in ${PRIVATE_PORTS:-8443}; do
  expect "tailnet-only port $port does not answer off the tailnet" \
    eq "$(http_status "https://$NODE_FQDN:$port/")" 000
done
summary
