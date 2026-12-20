#!/usr/bin/env bash
# Provenance: reconstructed. The record states that this init script creates the orchestrator's
# database and its own login role on first start; the exact deployed text is not reproduced.
# Runs once, when the data volume is empty (PostgreSQL image entrypoint behaviour).
#
# Lesson from the build: a restrictive umask made this file unreadable inside the container,
# initialisation was skipped silently and the role never existed. Keep it world-readable
# (chmod 755 on the folder and the script) and check the role exists after first start.
set -euo pipefail

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
  -v orch_pw="$ORCHESTRATOR_DB_PASSWORD" <<'SQL'
CREATE ROLE n8n LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE PASSWORD :'orch_pw';
CREATE DATABASE n8n OWNER n8n;
-- PostgreSQL grants CONNECT on every database to PUBLIC by default. On the live system this
-- revoke was applied later, when the second tenant database arrived; it belongs here.
REVOKE CONNECT ON DATABASE n8n FROM PUBLIC;
SQL
