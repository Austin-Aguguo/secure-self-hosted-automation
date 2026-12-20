-- Provenance: illustrative. Three small tables that exercise the platform's access-control
-- patterns. They are not the tenant's real tables.
--
-- Run as the administrator, connected to the tenant database. DDL runs under the owner role,
-- so the objects belong to the role that cannot log in.

\set ON_ERROR_STOP on
SET ROLE tenant_a_owner;

-- History table: rows are never changed. Only rows marked as test data may be deleted.
CREATE TABLE audit_events (
  event_id    uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     text        NOT NULL,
  occurred_at timestamptz NOT NULL DEFAULT now(),
  kind        text        NOT NULL CHECK (kind IN ('created', 'changed', 'removed', 'explained')),
  subject_id  uuid        NOT NULL,
  before      jsonb,
  after       jsonb,
  reason      text        CHECK (reason IS NULL OR length(btrim(reason)) BETWEEN 1 AND 500),
  is_test     boolean     NOT NULL DEFAULT false
);

-- Messages awaiting delivery. Content is fixed once written; only delivery state changes.
CREATE TABLE outbox (
  message_id     uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id        text        NOT NULL,
  dedupe_key     text        NOT NULL,
  body           text        NOT NULL,
  status         text        NOT NULL DEFAULT 'pending'
                             CHECK (status IN ('pending', 'held', 'sent', 'dropped')),
  release_after  timestamptz,
  decided_reason text,
  read_at        timestamptz,
  created_at     timestamptz NOT NULL DEFAULT now(),
  is_test        boolean     NOT NULL DEFAULT false,
  UNIQUE (user_id, dedupe_key)
);

-- Device push subscriptions. endpoint, p256dh and auth are credentials for a device.
CREATE TABLE device_subscriptions (
  subscription_id uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         text        NOT NULL,
  device_label    text        NOT NULL,
  endpoint        text        NOT NULL,
  p256dh          text        NOT NULL,
  auth            text        NOT NULL,
  created_at      timestamptz NOT NULL DEFAULT now(),
  revoked_at      timestamptz
);

RESET ROLE;
