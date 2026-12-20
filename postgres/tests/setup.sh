#!/usr/bin/env bash
# Provenance: illustrative. Test harness written for this repository.
# Builds the tenant template, plus an orchestrator database via the real init script, inside a
# DISPOSABLE PostgreSQL instance. Never point this at a live server.
#
# Required environment (dummy values only):
#   PGHOST PGPORT PGUSER PGPASSWORD   administrator connection to the disposable instance
#   ORCH_PW APP_PW GW_PW              passwords to give the test roles
set -euo pipefail
: "${PGHOST:?}" "${PGUSER:?}" "${PGPASSWORD:?}" "${ORCH_PW:?}" "${APP_PW:?}" "${GW_PW:?}"
export PGPORT="${PGPORT:-5432}"

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"

# The orchestrator database, created by the same init script the platform uses.
POSTGRES_USER="$PGUSER" ORCHESTRATOR_DB_PASSWORD="$ORCH_PW" bash "$root/initdb/01-orchestrator-db.sh"

psql -X -q -v ON_ERROR_STOP=1 -d postgres -v app_pw="$APP_PW" -v gw_pw="$GW_PW" \
  -f "$root/tenant-template/10-roles-and-database.sql"
for f in 20-schema.sql 30-integrity.sql 40-grants.sql; do
  psql -X -q -v ON_ERROR_STOP=1 -d tenant_a -f "$root/tenant-template/$f"
done
echo "setup complete: databases n8n and tenant_a, roles n8n, tenant_a_owner, tenant_a_app, tenant_a_gateway"
