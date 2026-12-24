# Z02-B03 — Tenant activation ordering (proposal, OPEN)

FR-021/022/026 and 06.13 distinguish setup READY, lifecycle ACTIVE and authorization. Approved first CLIENT ordering: CREATING + READY → first ClientGrant ACTIVE → Tenant ACTIVE. FR-026 readiness gate accepts CREATING + READY only for first CLIENT with current verified readiness and valid creation basis; never TERMINATED or DECOMMISSIONED. No new enum. Existing ACTIVE tenant uses normal FR-026 path. The ordering is customer-agreed; implementation verification remains open.

![Ordering](../03-architecture/images/z02-b03-tenant-activation.svg)

## Protocol
1. Confirm identity, decision and verified concluded contract (SIGNED or COMPLETED); create or get stable tenant. Provision required B3 placements; restricted service-only setup context, no business authorization.
2. Complete first administrator assignment with ACK; verify active Account/Employment and all mandatory placements. Mark setup READY without requiring incoming grant.
3. Access Management performs FR-026 pending audit and final B02 checks including current readiness; no requirement for lifecycle ACTIVE on this narrowly scoped first CLIENT path.
4. Commit Grant ACTIVE and outbox. Tenant Lifecycle reconciles authoritative grant result and current readiness, then sets Tenant ACTIVE with local version guard. Lost event/response resumes original operation; no duplicate grant or tenant.
5. Protected client operation requires current Tenant ACTIVE, applicable readiness/placement checks, active grant and ADR-131 permit plus actor permissions. ACTIVE grant during CREATING is not sufficient. UI must distinguish grant status from workspace usability; do not report onboarding complete before both.

## Safety and limitations
Grant ACTIVE before Tenant ACTIVE creates a temporary nonusable grant. The customer agreed that grant activation and actual access availability are separate during first setup. Do not claim atomic cross-service transition. Loss before grant commit follows B02; loss after commit before tenant activation leaves access closed, reconcile according to FR-023/027, no automatic revoke merely because contract completed. Do not auto-terminate a never-active CREATING tenant solely for lacking first grant; abandonment policy needs agreement. TERMINATED is never automatically reopened. Concurrent A/B grants use same tenant, independently authorized pairs; any valid incoming grant can support initial lifecycle activation. Revocation racing tenant activation requires authoritative ordering and fail-closed admission; stale projection insufficient. Historical setup READY is not current readiness; current predicate includes administrator eligibility and required placements, but loss of admin must not automatically revoke unrelated existing rights (FR-022). B01/B02/B06 remain dependencies.

## Tests NOT RUN
B03-T01 first CLIENT no incoming grant reaches READY; T02 no business access in CREATING+READY; T03 grant ACTIVE then lost event, reconcile; T04 grant revoked before tenant activation; T05 concurrent two executors; T06 missing placement; T07 blocked admin; T08 TERMINATED no reopen; T09 existing USER independent participation; T10 restore stale readiness. Trace AC-21/22/26 and IT-13/15. No ADR or normative machine contract changes.

## Customer agreement — 2026-12-24
Customer stated «все согласовано» after B03 including temporary nonusable ACTIVE grant. Approach agreed; abandonment, concurrent loss and technical verification remain OPEN. No normative contract amendment.
