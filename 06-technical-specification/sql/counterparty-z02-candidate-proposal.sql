-- DESIGN PROPOSAL ONLY. Not a migration; do not deploy.
-- Apply conceptually after counterparty-service-draft.sql in the same owner B3 database.
BEGIN;
ALTER TABLE app.contact_person ADD CONSTRAINT uq_contact_card_id UNIQUE (counterparty_id, contact_person_id);
CREATE TABLE app.admin_candidate (
 counterparty_id uuid PRIMARY KEY REFERENCES app.local_counterparty(counterparty_id) ON DELETE RESTRICT,
 contact_person_id uuid NOT NULL,
 version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
 updated_at timestamptz NOT NULL DEFAULT now(),
 updated_by uuid NOT NULL,
 CONSTRAINT fk_candidate_contact FOREIGN KEY (counterparty_id, contact_person_id)
 REFERENCES app.contact_person(counterparty_id, contact_person_id) ON DELETE RESTRICT ON UPDATE RESTRICT
);
CREATE FUNCTION app.prevent_contact_identity_change() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.contact_person_id IS DISTINCT FROM OLD.contact_person_id OR NEW.counterparty_id IS DISTINCT FROM OLD.counterparty_id THEN
  RAISE EXCEPTION 'Contact identity is immutable' USING ERRCODE = '23514';
 END IF;
 RETURN NEW;
END;
$$;
CREATE TRIGGER trg_contact_identity_immutable BEFORE UPDATE ON app.contact_person
FOR EACH ROW EXECUTE FUNCTION app.prevent_contact_identity_change();
-- Application must lock parent card for all mutations and increment card version.
-- FK alone cannot enforce permissions, valid email, audit ACK or remote cancellation.
-- Candidate version is row-local, not a fencing token across delete/recreate.
-- No cross-service FK or role assignment.
ROLLBACK;
