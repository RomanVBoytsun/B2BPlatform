-- Execute only in the dedicated Independent Audit DB as Service Owner (via Service Migrator).
-- Cluster Admin must first execute independent-audit-cluster-roles.sql and attach distinct LOGIN identities.
-- No role creation or membership grants are performed by the migrator.
BEGIN;
DO $$
BEGIN
 IF (SELECT count(*) FROM pg_roles WHERE rolname IN ('b2b_audit_runtime','b2b_audit_legacy_import') AND NOT (rolcanlogin OR rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls)) <> 2 THEN
  RAISE EXCEPTION 'Independent Audit group roles must be provisioned by Cluster Admin';
 END IF;
END $$;
REVOKE ALL ON SCHEMA app,infra FROM PUBLIC,b2b_audit_runtime,b2b_audit_legacy_import;
REVOKE ALL ON ALL TABLES IN SCHEMA app,infra FROM PUBLIC,b2b_audit_runtime,b2b_audit_legacy_import;
ALTER DEFAULT PRIVILEGES REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
DO $$
BEGIN
 EXECUTE format('REVOKE CONNECT, TEMPORARY ON DATABASE %I FROM PUBLIC',current_database());
 EXECUTE format('REVOKE ALL ON DATABASE %I FROM b2b_audit_runtime,b2b_audit_legacy_import',current_database());
 EXECUTE format('GRANT CONNECT ON DATABASE %I TO b2b_audit_runtime,b2b_audit_legacy_import',current_database());
END $$;
GRANT USAGE ON SCHEMA app,infra TO b2b_audit_runtime;
GRANT SELECT ON app.audit_event,app.audit_access_event,infra.inbox_event TO b2b_audit_runtime;
GRANT INSERT (audit_event_id,event_id,producer_service_id,category,action_code,actor_reference,
 organization_id,object_type,object_id,occurred_at,operation_id,correlation_id,result,phase,
 request_digest,source_scope,recovery_generation,details,payload_digest) ON app.audit_event TO b2b_audit_runtime;
GRANT INSERT ON app.audit_access_event,infra.inbox_event TO b2b_audit_runtime;
GRANT USAGE ON SCHEMA app TO b2b_audit_legacy_import;
GRANT INSERT ON app.audit_event TO b2b_audit_legacy_import;
CREATE OR REPLACE FUNCTION app.guard_legacy_audit_import() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF pg_has_role(current_user,'b2b_audit_legacy_import','MEMBER') AND NOT pg_has_role(current_user,'b2b_audit_runtime','MEMBER') AND NEW.provenance<>'LEGACY'
    AND NOT EXISTS(SELECT FROM pg_roles WHERE rolname=current_user AND rolsuper) THEN
  RAISE EXCEPTION 'Legacy import must preserve LEGACY provenance' USING ERRCODE='23514';
 END IF;
 IF pg_has_role(current_user,'b2b_audit_runtime','MEMBER') AND NEW.provenance<>'CURRENT'
    AND NOT EXISTS(SELECT FROM pg_roles WHERE rolname=current_user AND rolsuper) THEN
  RAISE EXCEPTION 'Runtime cannot create LEGACY facts' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
DROP TRIGGER IF EXISTS guard_legacy_audit_import ON app.audit_event;
CREATE TRIGGER guard_legacy_audit_import BEFORE INSERT ON app.audit_event
 FOR EACH ROW EXECUTE FUNCTION app.guard_legacy_audit_import();
COMMIT;

GRANT EXECUTE ON FUNCTION infra.lock_local_write_fence(text,bigint) TO b2b_audit_runtime;
