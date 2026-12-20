#!/usr/bin/env bash
# Provenance: illustrative. Shared helpers for the acceptance checks in this folder.
passed=0; failed=0

pass() { passed=$((passed + 1)); printf 'PASS  %s\n' "$1"; }
fail() { failed=$((failed + 1)); printf 'FAIL  %s\n' "$1"; if [ -n "${2:-}" ]; then printf '      %s\n' "$2"; fi; }

# expect "<description>" <command...>   PASS when the command succeeds, FAIL otherwise.
expect() { local name=$1; shift; if "$@"; then pass "$name"; else fail "$name"; fi; }

# eq <got> <want>: a readable equality test for use with expect.
eq() { [ "$1" = "$2" ]; }

summary() {
  echo
  echo "passed: $passed  failed: $failed"
  [ "$failed" -eq 0 ]
}

# HTTP status of a request, or 000 when nothing answered. Never prints response bodies.
http_status() { curl -s -o /dev/null -m "${HTTP_TIMEOUT:-8}" -w '%{http_code}' "$@" || true; }
