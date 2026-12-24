# Z02-B02 — ClientGrant activation serialization (proposal)

FR-026 §08–11 and AC-26 require all grounds after ACK and immediately before ACTIVE. ADR-131 covers existing grant operation permits, not activation. Unlike B01, an unusable historical ACTIVE after loss is not an acceptable substitute for FR-026.

![Activation guards](../03-architecture/images/z02-b02-grant-activation.svg)

## Proposed protocol
Access Management owns directed pair guard and activation operation. After durable ACK, acquire purpose-bound durable holds from authoritative owners: Contract (selected SIGNED basis), Participation (executor participation), Workforce/Access Management (initiator current authority), Organization/Counterparty (identity and linked pair), Tenant Lifecycle (current readiness). Exact ownership of each mutable predicate must be confirmed; derived readiness requires its underlying owners too. Bind grant ID, operation, pair, versions and epoch. No network under local DB locks. Local authority checked under pair/appropriate local guards. Acquire in deterministic order; no nested remote locks; on conflict cancel or reconcile original operation, no TTL release.

Each owner must serialize all mutations invalidating its held predicate with activation. Before committing invalidation, close new holds and request durable cancel-or-resolve at Access Management. Under same pair guard as activation, cancellation writes terminal tombstone even before activation arrives. If ACTIVE commits first, subsequent contract completion does not revoke it; other losses follow their own normative rules. Only then finalize invalidation and release hold. If outcome unknown retain hold and reconcile. Restrictions on protected operations must not wait for ACK or drain.

## Hard limitation
This guarantees ordering only for controlled mutations whose final invalidation may wait. FR-026 forbids ACTIVE after actual loss; an external loss, time-based expiry, immediate termination, or readiness failure cannot be postponed by a hold. A last remote read, signed snapshot or short TTL cannot solve this. Do not apply B01's historical-role compromise to ClientGrant. Until each predicate has a valid serialization or atomic authority design, activation path remains blocked; no claim of complete solution. Need explicit agreement on permissible pending-loss semantics, bounded availability and handling exogenous losses. B03/B04/B06 dependencies.

## Local state and outcomes
PENDING_AUDIT → ACK_RECORDED → ACQUIRING_GROUNDS → ACTIVE (all durable holds valid under agreed semantics, local pair guard, no tombstone, atomic grant/outbox). Cancel before ACTIVE → terminal NO_EFFECT; unknown observer outcome → reconcile, not a new grant. These are logical operation states, not additions to normative ClientGrant enum. Release holds after authoritative terminal result; no reuse. ACTIVE is not an operation permit; FR-027/028 and ADR-131 remain unchanged.

## Tests (NOT RUN)
B02-T01 loss before ACK; T02 loss during acquisition; T03 cancel before activation; T04 activation before controlled loss; T05 external/immediate loss (blocked design); T06 duplicate ACK; T07 unknown result; T08 independent pairs; T09 selected SIGNED ends while another remains (no silent substitution; re-evaluate under explicit new basis policy); T10 restore stale hold. AC-26 and IT-14/15 remain mandatory. No normative ADR/API/DDL change. B02 OPEN.

## Customer agreement — 2026-12-24
Customer stated «все согласовано» following B02. Approach agreed; strict FR-026 and unresolved immediate/external loss remain unchanged. Technical closure OPEN; no tests run.
