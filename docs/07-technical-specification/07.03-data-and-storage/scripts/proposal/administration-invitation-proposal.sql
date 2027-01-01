-- DESIGN ONLY; isolated sketch, not a migration.
BEGIN;
CREATE SCHEMA administration_invitation_proposal;
CREATE TABLE administration_invitation_proposal.invitation (
 invitation_id uuid PRIMARY KEY,
 tenant_id uuid NOT NULL,
 owner_organization_id uuid NOT NULL,
 generation bigint NOT NULL CHECK (generation > 0),
 state text NOT NULL CHECK (state IN ('PREPARED','ISSUED','ACCEPTED','EXPIRED','REVOKED')),
 duration_days integer NOT NULL CHECK (duration_days > 0),
 business_zone text NOT NULL CHECK (length(btrim(business_zone))>0),
 zone_rules_version text CHECK (zone_rules_version IS NULL OR length(btrim(zone_rules_version)) > 0),
 sent_at timestamptz,
 expires_at timestamptz,
 accepted_at timestamptz,
 acceptance_operation_id uuid UNIQUE,
 acceptance_no bigint CHECK (acceptance_no > 0),
 UNIQUE (tenant_id,acceptance_no),
 CHECK ((sent_at IS NULL AND expires_at IS NULL) OR
 (sent_at IS NOT NULL AND expires_at IS NOT NULL AND expires_at > sent_at AND zone_rules_version IS NOT NULL)),
 CHECK (state NOT IN ('ISSUED','ACCEPTED','EXPIRED') OR sent_at IS NOT NULL),
 CHECK (state <> 'PREPARED' OR sent_at IS NULL),
 CHECK ((state='ACCEPTED' AND accepted_at IS NOT NULL AND acceptance_operation_id IS NOT NULL AND acceptance_no IS NOT NULL AND accepted_at >= sent_at AND accepted_at < expires_at) OR
 (state<>'ACCEPTED' AND accepted_at IS NULL AND acceptance_operation_id IS NULL AND acceptance_no IS NULL))
);
-- No raw token, PII, remote FK. Does not enforce transition history, pair fence,
-- proof, clock, outbox or atomic reservation. Integrate with coordination owner.
ROLLBACK;
