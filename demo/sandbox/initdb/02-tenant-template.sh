#!/usr/bin/env bash
# Provenance: illustrative. Sandbox only: applies the tenant template on first start.
set -euo pipefail
psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d postgres \
  -v app_pw="$APP_PW" -v gw_pw="$GW_PW" -f /tenant-template/10-roles-and-database.sql
for f in 20-schema.sql 30-integrity.sql 40-grants.sql; do
  psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d tenant_a -f "/tenant-template/$f"
done
