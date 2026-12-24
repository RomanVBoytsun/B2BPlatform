# Z02-B08 — Machine contract synchronization (proposal, OPEN)
B01–B07 approaches agreed, not technically closed. ADR-148, FR-022/026/027/029/030 and 06.34 L1–L10 remain authoritative. Do not deploy proposals.
![Contract gates](../03-architecture/images/z02-b08-machine-contracts.svg)

## Change inventory
| Owner | API delta (logical names, not approved operationIds) | Local persistence | Blocking dependency |
|---|---|---|---|
| Counterparty | candidate PUT, PATCH stable contact IDs, apply/confirm change | candidate FK, card version, durable result | legacy PATCH, required fields, cancellation |
| Tenant Lifecycle | accept invitation, begin change, reserve, resolve result, readiness | invitation, target/pair guard, intent, reservation, outbox | proof revocation, recovery generation |
| Workforce | prepare candidate, verify email, acquire/resolve eligibility hold | global slots, restricted verifier/delivery, holds | Keycloak unknown, identity, placement |
| Access Management | prepare/resolve bootstrap, acquire/resolve activation grounds | operation, ACK binding, tombstone, BootstrapFact, grant guard | strict FR-026 external loss |
| Contract / Participation / Organization | acquire/resolve scoped grounds, guarded invalidation | owner-local hold and loss intent | immediate/exogenous loss cannot be delayed |
| Independent Audit | exact preparation receipt, final outcome ingestion | immutable receipt and outcome | provenance, completeness |
| All affected owners | recovery admission and reconciliation | generation binding, evidence | authority outside restored set |

## Contract rules
Service authentication, allowlisted caller, object/pair scope, actor context where applicable, stable operationId and canonical request hash, correlation and causation per baseline. Idempotency conflicts reject; no bearer authorization from proof/hold IDs. 202 means accepted for processing, not successful business effect. UNKNOWN is observer uncertainty, not terminal no-effect. No TTL release. No cross-service FK or distributed ACID. Existing Grant permit remains ADR-131. No PII/secrets in new general event payloads. No new event type registered until producer/consumer and catalog review.

## Machine-readable proposal slices
- Existing counterparty-z02-proposal.yaml and three SQL proposals remain isolated; no automatic migration.
- [Operation outcome schema](schemas/z02-operation-outcome-proposal.schema.json) is a common internal DTO candidate, not an event envelope or public response. Outcome scoped by owner and operation kind; terminal success must be verified at authority.
- [Audit outcome payload](schemas/z02-audit-outcome-proposal.schema.json) is bootstrap-only final audit payload candidate, not a registered event. Wrap in existing event envelope after catalog approval; operationId is envelope field. Preparation receipt is separate.
- [Invitation SQL](sql/z02-invitation-proposal.sql) is standalone constraint sketch; integrate with existing coordination schema in a later migration. No production migration or cross-owner references.

## Migration and verification gates
M0 freeze baseline inventory and owner decisions; M1 additive schema and compatibility adapters (no dual authority); M2 verified backfill stable contact IDs and historical facts, unknown remains blocked; M3 isolated migration and producer/consumer tests; M4 coordinated cutover with old workers fenced, reconcile pending operations; M5 remove legacy paths only after evidence. Rollback must not erase new effects, resurrect old authority or reuse generations; prefer forward repair or controlled B06 restore. No destructive automatic down migration.
L1–L10 per 06.34; B08-T01 schema/ref/operationId, T02 scope and actor, T03 PATCH compatibility, T04 idempotency hash, T05 terminal outcome consistency, T06 audit binding, T07 invitation constraints, T08 event envelope/payload, T09 clean install, T10 upgrade/backfill, T11 rollback safety, T12 producer/consumer, T13 race tests B01/B02/B07, T14 recovery B06, T15 FR/AC traceability. All NOT RUN.
B08 OPEN: baseline Access Management, Independent Audit, Tenant Lifecycle and Workforce contracts have been partially updated. Exact field-level mappings, event catalog integration, migrations and EF bundles remain incomplete; earlier validation evidence does not cover subsequent revisions. B09 cannot pass until all owner contracts and evidence complete.
