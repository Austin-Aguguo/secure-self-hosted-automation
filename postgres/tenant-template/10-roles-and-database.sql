-- Provenance: adapted. Follows the role model the platform uses for its tenant database
-- (owner that cannot log in, one login per client, no cross-database access); names are
-- generic and the passwords come from psql variables.
--
-- Run as the cluster administrator, connected to the `postgres` database:
--   psql -v app_pw=... -v gw_pw=... -f 10-roles-and-database.sql

\set ON_ERROR_STOP on

-- Owns the schema. Cannot log in, so no application can ever hold schema-owner rights.
CREATE ROLE tenant_a_owner NOLOGIN;

-- One login per client. NOINHERIT and no role memberships: each holds only its own grants.
CREATE ROLE tenant_a_app LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT
  CONNECTION LIMIT 10 PASSWORD :'app_pw';
CREATE ROLE tenant_a_gateway LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT
  CONNECTION LIMIT 10 PASSWORD :'gw_pw';

CREATE DATABASE tenant_a OWNER tenant_a_owner;

-- PostgreSQL lets every role connect to every database by default. Remove that, then
-- grant CONNECT only to this tenant's own logins.
REVOKE CONNECT ON DATABASE tenant_a FROM PUBLIC;
GRANT CONNECT ON DATABASE tenant_a TO tenant_a_app, tenant_a_gateway;
