-- 06.04.12. Dedicated Independent Audit DB; shared Inbox v1.0.4 in same database.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;
CREATE TABLE app.audit_event (
 audit_event_id uuid PRIMARY KEY,
 event_id uuid NOT NULL UNIQUE,
 producer_service_id text NOT NULL CHECK (length(btrim(producer_service_id))>0),
 category text NOT NULL CHECK (category IN ('ORGANIZATION_LIFECYCLE','IDENTITY_ACCESS_MANAGEMENT','CONTRACT_CREATE_UPDATE','CONTRACT_APPROVAL','CLIENT_ACCESS_LIFECYCLE','NOTIFICATION_DELIVERY','AUDIT_ACCESS','PERMIT_RECONCILIATION')),
 action_code text,
 actor_reference text NOT NULL CHECK(length(btrim(actor_reference))>0),
 organization_id uuid NOT NULL,
 object_type text NOT NULL CHECK(length(btrim(object_type))>0),
 object_id uuid NOT NULL,
 occurred_at timestamptz NOT NULL,
 operation_id uuid NOT NULL,
 correlation_id uuid NOT NULL,
 result text NOT NULL CHECK(length(btrim(result))>0),
 phase text CHECK(phase IN ('PREPARATION','FINAL_OUTCOME')),
 request_digest text CHECK(request_digest ~ '^[0-9a-f]{64}$'),
 source_scope text,
 recovery_generation bigint CHECK(recovery_generation>0),
 details jsonb CHECK(jsonb_typeof(details)='object'),
 payload_digest text CHECK(payload_digest ~ '^[0-9a-f]{64}$'),
 provenance text NOT NULL DEFAULT 'CURRENT' CHECK(provenance IN ('CURRENT','LEGACY')),
 accepted_at timestamptz NOT NULL DEFAULT now(),
 CHECK ((phase IS NULL)=(request_digest IS NULL)),
 CHECK (provenance='LEGACY' OR
  (action_code IS NOT NULL AND source_scope IS NOT NULL AND recovery_generation IS NOT NULL AND details IS NOT NULL AND payload_digest IS NOT NULL AND
   category<>'AUDIT_ACCESS' AND
   (category<>'CLIENT_ACCESS_LIFECYCLE' AND action_code<>'INITIAL_ADMINISTRATOR_ASSIGNED' OR phase IS NOT NULL))),
 CHECK (source_scope IS NULL OR length(btrim(source_scope))>0),
 CHECK (provenance='LEGACY' OR (
   (producer_service_id='organization-service' AND category='ORGANIZATION_LIFECYCLE' AND object_type='Organization' AND action_code IN ('ORGANIZATION_REGISTERED','ORGANIZATION_VERIFIED','ORGANIZATION_DETAILS_CHANGED','ORGANIZATION_IDENTITY_MATCH_CONFIRMED')) OR
   (producer_service_id='participation-accession-service' AND category='ORGANIZATION_LIFECYCLE' AND object_type='AccessionAgreement' AND action_code IN ('ACCESSION_REGISTERED','ACCESSION_SIGNED')) OR
   (producer_service_id='participation-accession-service' AND category='ORGANIZATION_LIFECYCLE' AND object_type='Participation' AND action_code IN ('PARTICIPATION_ACTIVATED','PARTICIPATION_TERMINATED')) OR
   (producer_service_id='tenant-lifecycle-service' AND category='ORGANIZATION_LIFECYCLE' AND object_type='Tenant' AND action_code IN ('TENANT_TYPE_CHANGED','TENANT_STATE_CHANGED')) OR
   (producer_service_id='tenant-lifecycle-service' AND category='IDENTITY_ACCESS_MANAGEMENT' AND object_type='Invitation' AND action_code IN ('INVITATION_CREATED','INVITATION_SENT','INVITATION_FIRST_OPENED','INVITATION_EMAIL_VERIFIED','INVITATION_ACCEPTED','INVITATION_CANCELLED','INVITATION_REISSUED','INVITATION_INVALIDATED')) OR
   (producer_service_id='counterparty-service' AND category='IDENTITY_ACCESS_MANAGEMENT' AND object_type='CounterpartyContact' AND action_code IN ('PLATFORM_ADMINISTRATOR_FLAG_CHANGED')) OR
   (producer_service_id='workforce-identity-link-service' AND category='IDENTITY_ACCESS_MANAGEMENT' AND object_type='User' AND action_code IN ('USER_CREATED','USER_CHANGED')) OR
   (producer_service_id='workforce-identity-link-service' AND category='IDENTITY_ACCESS_MANAGEMENT' AND object_type='Account' AND action_code IN ('ACCOUNT_CREATED','ACCOUNT_STATE_CHANGED','ACCOUNT_IDENTITY_LINKED')) OR
   (producer_service_id='workforce-identity-link-service' AND category='IDENTITY_ACCESS_MANAGEMENT' AND object_type='Affiliation' AND action_code IN ('AFFILIATION_CHANGED')) OR
   (producer_service_id='access-management-service' AND category='IDENTITY_ACCESS_MANAGEMENT' AND object_type='RoleAssignment' AND action_code IN ('ROLE_ASSIGNED','ROLE_REVOKED','INITIAL_ADMINISTRATOR_ASSIGNED')) OR
   (producer_service_id='access-management-service' AND category='CLIENT_ACCESS_LIFECYCLE' AND object_type='ClientGrant' AND action_code IN ('CLIENT_ACCESS_GRANTED','CLIENT_ACCESS_REVOKED')) OR
   (producer_service_id='access-management-service' AND category='PERMIT_RECONCILIATION' AND object_type='OperationPermit' AND action_code IN ('PERMIT_MANUAL_RECONCILIATION')) OR
   (producer_service_id='contract-service' AND category='CONTRACT_CREATE_UPDATE' AND object_type='Contract' AND action_code IN ('CONTRACT_CREATED','CONTRACT_UPDATED','CONTRACT_SIGNED','CONTRACT_COMPLETED','CONTRACT_CANCELLED','CONTRACT_TERMINATED','CONTRACT_DOCUMENT_LINKED','CONTRACT_DOCUMENT_UNLINKED')) OR
   (producer_service_id='document-registry-service' AND category='CONTRACT_CREATE_UPDATE' AND object_type='DocumentCard' AND action_code IN ('DOCUMENT_REGISTERED')) OR
   (producer_service_id='document-registry-service' AND category='CONTRACT_CREATE_UPDATE' AND object_type='ExternalLegalNumber' AND action_code IN ('EXTERNAL_LEGAL_NUMBER_REGISTERED')) OR
   (producer_service_id='workflow-approval-service' AND category='CONTRACT_APPROVAL' AND object_type='ProcessInstance' AND action_code IN ('APPROVAL_STARTED','APPROVAL_FINAL_RESULT')) OR
   (producer_service_id='workflow-approval-service' AND category='CONTRACT_APPROVAL' AND object_type='ProcessStep' AND action_code IN ('APPROVAL_DECISION_RECORDED')) OR
   (producer_service_id='communication-service' AND category='NOTIFICATION_DELIVERY' AND object_type='Notification' AND action_code IN ('NOTIFICATION_INITIAL_FAILURE','NOTIFICATION_RETRY_STARTED','NOTIFICATION_RETRY_RESULT'))
 ))
);
CREATE INDEX ix_audit_event_org_time ON app.audit_event(organization_id,occurred_at DESC,audit_event_id DESC);
CREATE INDEX ix_audit_event_object ON app.audit_event(object_type,object_id,occurred_at DESC);
CREATE INDEX ix_audit_event_actor_time ON app.audit_event(actor_reference,occurred_at DESC);
CREATE INDEX ix_audit_event_operation ON app.audit_event(operation_id);
CREATE INDEX ix_audit_event_correlation ON app.audit_event(correlation_id);

CREATE TABLE app.audit_access_event (
 access_event_id uuid PRIMARY KEY,
 actor_reference text NOT NULL CHECK(length(btrim(actor_reference))>0),
 organization_id uuid,
 operation_id uuid NOT NULL,
 correlation_id uuid NOT NULL,
 occurred_at timestamptz NOT NULL DEFAULT now(),
 action_code text NOT NULL CHECK(action_code IN ('AUDIT_QUERY','AUDIT_RECEIPT_QUERY')),
 result text NOT NULL CHECK(result IN ('ALLOWED','DENIED','FAILED')),
 scope_reference text NOT NULL,
 scope_digest text NOT NULL CHECK(scope_digest ~ '^[0-9a-f]{64}$'),
 request_digest text NOT NULL CHECK(request_digest ~ '^[0-9a-f]{64}$'),
 effective_filter jsonb NOT NULL CHECK(jsonb_typeof(effective_filter)='object')
);
CREATE INDEX ix_audit_access_time ON app.audit_access_event(occurred_at DESC,access_event_id DESC);
CREATE INDEX ix_audit_access_org ON app.audit_access_event(organization_id,occurred_at DESC);
-- CURRENT only on runtime INSERT; schema/allowlist and canonical digest validated by service.
-- Legacy import is a separate authorized migration role: preserve original event_id, audit_event_id,
-- accepted_at and existing attributes, mark LEGACY; never synthesize binding or fill missing phase.
-- Runtime role SELECT and column-level INSERT excluding provenance (default CURRENT) for app.audit_event;
-- INSERT/SELECT app.audit_access_event;
-- no UPDATE, DELETE, TRUNCATE, ALTER, ownership, or direct business-service writes.
-- Receipt derivation and Inbox + AuditEvent commit, no additional receipt table or Outbox in Audit.
-- On conflict under event_id compare canonical body and authenticated producer, not digest alone.
-- Audit read/access log must commit before disclosing result, including receipt queries; no recursion.

-- Deferred checks allow either insert order, but no committed orphan or mismatched CURRENT pair.
CREATE FUNCTION app.check_current_audit_pair() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE eid uuid := NEW.event_id;
BEGIN
 IF TG_TABLE_SCHEMA='app' AND (to_jsonb(NEW)->>'provenance')='LEGACY' THEN RETURN NULL; END IF;
 IF NOT EXISTS (
  SELECT 1 FROM app.audit_event a JOIN infra.inbox_event i ON i.event_id=a.event_id
  WHERE a.event_id=eid AND a.provenance='CURRENT' AND i.event_type='audit.event-submission.v1'
   AND i.schema_version=1 AND i.disposition='APPLIED' AND i.receipt_id=a.audit_event_id
   AND i.producer_service_id=a.producer_service_id AND i.operation_id=a.operation_id
   AND i.correlation_id=a.correlation_id AND i.source_storage_scope=a.source_scope
   AND i.source_recovery_generation=a.recovery_generation AND i.payload_digest=a.payload_digest
 ) THEN
  RAISE EXCEPTION 'CURRENT audit and Inbox must match exactly: %',eid USING ERRCODE='23514';
 END IF;
 RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER current_audit_has_inbox AFTER INSERT ON app.audit_event
 DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_current_audit_pair();
CREATE CONSTRAINT TRIGGER audit_inbox_has_current AFTER INSERT ON infra.inbox_event
 DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_current_audit_pair();
CREATE FUNCTION app.reject_audit_history_mutation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 RAISE EXCEPTION 'Audit history is append-only' USING ERRCODE='23514';
END $$;
CREATE TRIGGER audit_event_append_only BEFORE UPDATE OR DELETE OR TRUNCATE ON app.audit_event
 FOR EACH STATEMENT EXECUTE FUNCTION app.reject_audit_history_mutation();
CREATE TRIGGER audit_access_append_only BEFORE UPDATE OR DELETE OR TRUNCATE ON app.audit_access_event
 FOR EACH STATEMENT EXECUTE FUNCTION app.reject_audit_history_mutation();
CREATE TRIGGER audit_inbox_append_only BEFORE UPDATE OR DELETE OR TRUNCATE ON infra.inbox_event
 FOR EACH STATEMENT EXECUTE FUNCTION app.reject_audit_history_mutation();
