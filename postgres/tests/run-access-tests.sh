#!/usr/bin/env bash
# Provenance: illustrative. Negative and positive access-control tests for the tenant template,
# modelled on the acceptance checks recorded for the live platform (cross-database refusal,
# permission denied on tables and columns, append-only and test-row-only deletes).
# Run setup.sh first, against a DISPOSABLE instance. Same environment as setup.sh.
set -uo pipefail
: "${PGHOST:?}" "${PGUSER:?}" "${PGPASSWORD:?}" "${ORCH_PW:?}" "${APP_PW:?}" "${GW_PW:?}"
export PGPORT="${PGPORT:-5432}"
ADMIN_USER="$PGUSER"; ADMIN_PW="$PGPASSWORD"

passed=0; failed=0

run_as() { # role db sql -> prints output, returns psql status
  local role=$1 db=$2 sql=$3 user pw
  case "$role" in
    admin)            user=$ADMIN_USER; pw=$ADMIN_PW ;;
    n8n)              user=n8n;         pw=$ORCH_PW ;;
    tenant_a_app)     user=$role;       pw=$APP_PW ;;
    tenant_a_gateway) user=$role;       pw=$GW_PW ;;
    *) echo "unknown role $role"; return 99 ;;
  esac
  PGPASSWORD="$pw" psql -X -q -At -h "$PGHOST" -p "$PGPORT" -U "$user" -d "$db" \
    -v ON_ERROR_STOP=1 -c "$sql" 2>&1
}

record() { # ok? name detail
  if [ "$1" = yes ]; then passed=$((passed + 1)); printf 'PASS  %s\n' "$2"
  else failed=$((failed + 1)); printf 'FAIL  %s\n      %s\n' "$2" "$3"; fi
}

expect_ok() { # name role db sql
  local out; if out=$(run_as "$2" "$3" "$4"); then record yes "$1"; else record no "$1" "$out"; fi
}

expect_error() { # name role db sql expected-substring
  local out
  if out=$(run_as "$2" "$3" "$4"); then record no "$1" "succeeded but should have failed"
  elif grep -qF -- "$5" <<<"$out"; then record yes "$1"
  else record no "$1" "wrong error: $out"; fi
}

expect_value() { # name role db sql expected-output
  local out; out=$(run_as "$2" "$3" "$4")
  if [ "$out" = "$5" ]; then record yes "$1"; else record no "$1" "got '$out', want '$5'"; fi
}

echo "== Database isolation"
expect_error "orchestrator role cannot connect to the tenant database" n8n tenant_a "SELECT 1" "permission denied for database"
expect_error "tenant app role cannot connect to the orchestrator database" tenant_a_app n8n "SELECT 1" "permission denied for database"
expect_error "tenant gateway role cannot connect to the orchestrator database" tenant_a_gateway n8n "SELECT 1" "permission denied for database"
expect_ok    "tenant app role connects to its own database" tenant_a_app tenant_a "SELECT 1"
expect_ok    "orchestrator role still connects to its own database" n8n n8n "SELECT 1"

echo "== Table and column privileges"
expect_error "gateway cannot read the history table" tenant_a_gateway tenant_a "SELECT count(*) FROM audit_events" "permission denied for table audit_events"
expect_error "gateway cannot read the outbox" tenant_a_gateway tenant_a "SELECT count(*) FROM outbox" "permission denied for table outbox"
expect_error "orchestrator cannot read device credentials (column grant)" tenant_a_app tenant_a "SELECT endpoint FROM device_subscriptions" "permission denied for table device_subscriptions"
expect_ok    "orchestrator can read non-secret subscription columns" tenant_a_app tenant_a "SELECT subscription_id, device_label FROM device_subscriptions"
expect_ok    "gateway manages subscriptions" tenant_a_gateway tenant_a \
  "INSERT INTO device_subscriptions (user_id, device_label, endpoint, p256dh, auth) VALUES ('u-test', 'test device', 'https://push.example.invalid/x', 'k', 'a')"
expect_error "orchestrator cannot change message content (column grant)" tenant_a_app tenant_a "UPDATE outbox SET body = 'x'" "permission denied for table outbox"
expect_error "orchestrator cannot truncate the history table" tenant_a_app tenant_a "TRUNCATE audit_events" "permission denied for table audit_events"
expect_error "orchestrator cannot alter the schema" tenant_a_app tenant_a "ALTER TABLE audit_events ADD COLUMN x int" "must be owner of table audit_events"
expect_error "orchestrator cannot create tables" tenant_a_app tenant_a "CREATE TABLE sneaky (id int)" "permission denied for schema public"
expect_error "orchestrator cannot assume the owner role" tenant_a_app tenant_a "SET ROLE tenant_a_owner" "permission denied to set role"

echo "== Append-only history"
SUBJ="00000000-0000-4000-8000-000000000001"
expect_ok    "orchestrator inserts a test history row" tenant_a_app tenant_a \
  "INSERT INTO audit_events (user_id, kind, subject_id, is_test) VALUES ('u-test', 'created', '$SUBJ', true)"
expect_error "orchestrator cannot update history (no UPDATE grant)" tenant_a_app tenant_a \
  "UPDATE audit_events SET reason = 'edited' WHERE subject_id = '$SUBJ'" "permission denied for table audit_events"
expect_error "even the owner cannot update history (trigger)" admin tenant_a \
  "SET ROLE tenant_a_owner; UPDATE audit_events SET reason = 'edited' WHERE subject_id = '$SUBJ'" "audit_events is append-only"
expect_ok    "orchestrator deletes its test row" tenant_a_app tenant_a "DELETE FROM audit_events WHERE subject_id = '$SUBJ'"
REAL="00000000-0000-4000-8000-000000000002"
expect_error "insert then delete of a real row fails as one transaction" tenant_a_app tenant_a \
  "INSERT INTO audit_events (user_id, kind, subject_id) VALUES ('u-test', 'created', '$REAL'); DELETE FROM audit_events WHERE subject_id = '$REAL'" \
  "audit_events is append-only"
expect_value "the failed transaction left no row behind" tenant_a_app tenant_a \
  "SELECT count(*) FROM audit_events WHERE subject_id = '$REAL'" "0"

echo "== Delivery table: state may change, content may not, real rows stay"
expect_ok    "orchestrator writes a real message" tenant_a_app tenant_a \
  "INSERT INTO outbox (user_id, dedupe_key, body) VALUES ('u-test', 'k-real', 'hello')"
expect_ok    "orchestrator updates delivery status" tenant_a_app tenant_a \
  "UPDATE outbox SET status = 'sent' WHERE dedupe_key = 'k-real'"
expect_error "orchestrator cannot delete a real message (trigger)" tenant_a_app tenant_a \
  "DELETE FROM outbox WHERE dedupe_key = 'k-real'" "only test rows may be deleted from outbox"
expect_error "a duplicate message is rejected" tenant_a_app tenant_a \
  "INSERT INTO outbox (user_id, dedupe_key, body) VALUES ('u-test', 'k-real', 'again')" "duplicate key value"

echo "== Authentication"
expect_value "login roles store SCRAM-SHA-256 verifiers, not MD5" admin postgres \
  "SELECT bool_and(rolpassword LIKE 'SCRAM-SHA-256\$%') FROM pg_authid WHERE rolname IN ('n8n','tenant_a_app','tenant_a_gateway')" "t"
expect_value "the schema owner cannot log in" admin postgres \
  "SELECT rolcanlogin FROM pg_roles WHERE rolname = 'tenant_a_owner'" "f"

echo
echo "passed: $passed  failed: $failed"
[ "$failed" -eq 0 ]
