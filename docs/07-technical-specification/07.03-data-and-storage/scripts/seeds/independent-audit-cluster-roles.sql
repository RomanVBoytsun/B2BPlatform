-- Execute once as Cluster Admin in the administrative DB, before applying Independent Audit DB grants.
-- Attach the approved distinct LOGIN identities separately as Cluster Admin; do not grant owner or cross-role membership.
BEGIN;
DO $$
BEGIN
 IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='b2b_audit_runtime') THEN
  CREATE ROLE b2b_audit_runtime NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
 END IF;
 IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='b2b_audit_legacy_import') THEN
  CREATE ROLE b2b_audit_legacy_import NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;
 END IF;
 IF EXISTS (SELECT FROM pg_roles WHERE rolname IN ('b2b_audit_runtime','b2b_audit_legacy_import')
   AND (rolcanlogin OR rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls)) THEN
  RAISE EXCEPTION 'Unexpected privileged Independent Audit group role';
 END IF;
END $$;
COMMIT;
