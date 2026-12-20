-- Provenance: adapted. The grant pattern follows the platform's tenant database: each client
-- gets only the tables, columns and verbs it needs. Table names are the illustrative ones
-- from 20-schema.sql.

\set ON_ERROR_STOP on
SET ROLE tenant_a_owner;

-- Orchestrator login (tenant_a_app)
GRANT SELECT, INSERT ON audit_events TO tenant_a_app;
GRANT DELETE ON audit_events TO tenant_a_app;          -- test rows only; the trigger enforces it

GRANT SELECT, INSERT, DELETE ON outbox TO tenant_a_app; -- deletes: test rows only (trigger)
-- Delivery state may change; body, recipient and key may not.
GRANT UPDATE (status, release_after, decided_reason, read_at) ON outbox TO tenant_a_app;

-- The orchestrator may see that a device is subscribed, never the device's credentials.
GRANT SELECT (subscription_id, user_id, device_label, created_at, revoked_at)
  ON device_subscriptions TO tenant_a_app;

-- Gateway login (tenant_a_gateway): subscriptions only, nothing else.
GRANT SELECT, INSERT, UPDATE, DELETE ON device_subscriptions TO tenant_a_gateway;

RESET ROLE;
