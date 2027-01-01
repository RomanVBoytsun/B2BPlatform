-- CI-only fixture in a disposable Participation & Accession database.
-- No real contract records; rollback even on successful assertions.
BEGIN;
DO $test$
DECLARE
    agreement uuid := '00000000-0000-4000-8000-000000000001';
    owner_org uuid := '00000000-0000-4000-8000-000000000002';
    local_card uuid := '00000000-0000-4000-8000-000000000003';
    joining_org uuid := '00000000-0000-4000-8000-000000000004';
    period uuid := '00000000-0000-4000-8000-000000000005';
BEGIN
    INSERT INTO app.accession_agreement
        (accession_agreement_id, owner_organization_id, joining_counterparty_id,
         joining_registration_key, internal_number, conclusion_date, effective_date)
    VALUES (agreement, owner_org, local_card, 'test-registration-key', 'TEST-A02',
            CURRENT_DATE - 2, CURRENT_DATE - 1);

    -- Unsigned agreement permits neither PENDING nor ACTIVE.
    BEGIN
        INSERT INTO app.participation (participation_id, organization_id, accession_agreement_id,
            participation_type, state, effective_from, activated_at)
        VALUES (period, joining_org, agreement, 'USER', 'ACTIVE', CURRENT_DATE, now());
        RAISE EXCEPTION 'A-02 regression: unsigned ACTIVE insert accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    BEGIN
        INSERT INTO app.participation (participation_id, organization_id, accession_agreement_id, participation_type)
        VALUES (period, joining_org, agreement, 'USER');
        RAISE EXCEPTION 'A-02 regression: unsigned PENDING accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;

    -- Global ID may remain NULL on historical agreement (A-01).
    UPDATE app.accession_agreement SET signed_at=now()
    WHERE accession_agreement_id=agreement;
    INSERT INTO app.participation (participation_id, organization_id, accession_agreement_id, participation_type)
    VALUES (period, joining_org, agreement, 'USER');
    UPDATE app.participation SET state='ACTIVE', effective_from=CURRENT_DATE, activated_at=now()
    WHERE participation_id=period;
    IF NOT EXISTS (SELECT 1 FROM app.participation WHERE participation_id=period AND state='ACTIVE') THEN
        RAISE EXCEPTION 'A-02 regression: signed local basis not accepted';
    END IF;

    UPDATE app.participation
       SET state='TERMINATED', effective_to=CURRENT_DATE, terminated_at=now()
     WHERE participation_id=period;
    UPDATE app.accession_agreement
       SET state='TERMINATED', termination_date=CURRENT_DATE, terminated_at=now()
     WHERE accession_agreement_id=agreement;

    BEGIN
        UPDATE app.participation SET state='ACTIVE', effective_to=NULL, terminated_at=NULL
        WHERE participation_id=period;
        RAISE EXCEPTION 'A-02 regression: terminated basis reactivated';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
END;
$test$;
ROLLBACK;
