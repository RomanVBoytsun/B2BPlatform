# Z02-B05 — Audit and bootstrap history (proposal, OPEN)

ADR-132/148, FR-030, 06.15/22. Existing audit ACK confirms durable receipt, not successful role assignment. Existing SQL proposal has organization PK on bootstrap_fact but does not enforce role organization/type, terminal immutability or restore completeness.

![Audit phases](../03-architecture/images/z02-b05-audit-bootstrap.svg)

## Protocol
T1 Access Management locks target guard, checks no historical administrator and valid reservation, persists pending operation and audit preparation outbox atomically. Preparation describes intent, never SUCCESS of assignment. Audit authenticates producer and commits Inbox + audit_event atomically; exact duplicate returns same receipt, mismatched producer or canonical payload under same event ID rejects and alerts. Agreed ACK binding: producer, event ID, operation ID, target, phase and canonical payload digest; authenticated response, persisted by source against exact pending event. The AuditReceipt API now exposes the binding fields; bootstrap producer integration remains open. Timestamp alone is insufficient.
T2 persist verified ACK, no role yet. T3 under same target guard serialize cancellation, recheck grounds under B01 agreed semantics, verify no historical admin, atomically commit ACTIVE role, BootstrapFact, terminal COMMITTED outcome and final-result outbox. Cancellation winning before T3 persists terminal no-effect and separate outcome outbox; late ACK cannot reopen. Final outcome audit uses distinct stable event ID and same operation ID; preparation ACK is the pre-effect gate, final outcome delivery is mandatory asynchronous under the customer-agreed phase interpretation of ADR-132. Preparation is not evidence of successful assignment. Audit never writes role or authorizes access.

## History and backfill
BootstrapFact keyed by immutable organization ID, references exact role and operation, committed time and preparation event; one fact per organization, insert only via assignment transaction. Same local DB as RoleAssignment; enforce composite org/role consistency and ADMINISTRATOR catalog identity, terminal operation consistency and restricted UPDATE/DELETE. No cascade or reset on revocation, Account loss, tenant termination. All ordinary role paths must reject stage-0 administrator replacement and bypass; Owner initial setup and existing admin paths must establish equivalent historical evidence. Backfill only from verified authoritative committed historical assignments (including revoked), with provenance; if no original operation ID, preserve explicit legacy provenance rather than inventing an ACK or operation. Multiple/conflicting records or incomplete history => lockdown/review; absence of current role or preparation-only audit is not proof of never assigned. Do not auto-create missing role from audit.

## Restore boundary
Independent Audit final outcome can lag source commit; preparation ACK alone cannot distinguish commit from cancellation or crash. After restore, missing BootstrapFact plus preparation event is UNKNOWN, not permission to bootstrap. Compare surviving source evidence, final audit, outbox and operation records under B06 lockdown; if cannot prove complete history, keep bootstrap disabled. No claim of WORM or protection from privileged DBA in prototype (ADR-132). No automatic cross-DB repair.

## Verification NOT RUN
B05-T01 exact duplicate ACK; T02 same ID different payload/producer; T03 ACK before role; T04 cancel then late ACK; T05 crash after commit before final delivery; T06 concurrent initial assignment; T07 revoked historical admin; T08 wrong organization/role reference; T09 backfill legacy evidence; T10 conflicting history; T11 restore missing fact; T12 ordinary role bypass. IT-06–08/18, AC-30. B05 OPEN pending phase schema, migration/backfill, enforcement and B06 evidence. No normative ADR/API/DDL changes.

## Customer agreement — 2026-12-24
Customer stated «все согласовано» after B05 including preparation ACK and asynchronous mandatory final outcome. Approach agreed; schema, backfill, enforcement and recovery evidence remain OPEN. No normative amendment.
