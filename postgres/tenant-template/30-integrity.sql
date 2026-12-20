-- Provenance: adapted. Both trigger functions follow ones deployed on the platform:
--   deny_mutation_except_test()  <- the append-only guard on the tenant's history tables
--   delete_test_rows_only()      <- the shared delete guard on the tenant's delivery tables
-- Names and messages are generic.
--
-- These triggers fire for every role, the owner included. Roles that lack the UPDATE or
-- DELETE grant are stopped earlier, with "permission denied", before a trigger can fire.
-- Row triggers do not fire on TRUNCATE, so no application role is granted TRUNCATE.

\set ON_ERROR_STOP on
SET ROLE tenant_a_owner;

CREATE FUNCTION deny_mutation_except_test() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP = 'DELETE' AND OLD.is_test THEN
    RETURN OLD;                                  -- test rows may be cleaned up
  END IF;
  RAISE EXCEPTION '% is append-only', TG_TABLE_NAME;
END
$$;

CREATE TRIGGER audit_events_append_only
  BEFORE UPDATE OR DELETE ON audit_events
  FOR EACH ROW EXECUTE FUNCTION deny_mutation_except_test();

CREATE FUNCTION delete_test_rows_only() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.is_test THEN
    RETURN OLD;
  END IF;
  RAISE EXCEPTION 'only test rows may be deleted from %', TG_TABLE_NAME;
END
$$;

CREATE TRIGGER outbox_delete_test_only
  BEFORE DELETE ON outbox
  FOR EACH ROW EXECUTE FUNCTION delete_test_rows_only();

RESET ROLE;
