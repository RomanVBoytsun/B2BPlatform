# Z-02 — Final Architecture Audit (preliminary)

Status: design freeze NOT READY. ADR-148 accepted; technical proposals not approved. Scope: repository documents and project artifacts, not full historical chat or runtime verification.

![Freeze gates](https://github.com/RomanVBoytsun/B2BPlatform/blob/cfc9fa0c108690ed467a83a818a7180da180c7f6/03-architecture/images/z02-freeze-gates.svg)

## Traceability and disposition
| ADR-148 clause | Technical location | Assessment |
|---|---|---|
| 1 | 06.16, candidate OpenAPI/SQL | local selection only; PATCH compatibility and required invitation fields open |
| 2–3 | 06.36 §§148–170, coordination and assignment SQL | single reserve and historical role proposed; remote eligibility and durable outcome open |
| 4 | 06.36 §§171–186 | existing admin informational, no replacement; identity contract open |
| 5 | 06.36 §§171–178 | addressed single-use, calendar expiry; DST and token persistence open |
| 6 | 06.36 §§148–155, 187–194; ADR-131 | pair cancellation vs active grant revocation distinct; serialization open |
| 7 | 06.15, 06.36 | no second admin; historical fact and recovery not proven |
| 8–9 | ADR-148 | stage 2 excluded; ordinary user recovery remains stage 0 |
| 10 | ADR-132, 06.36 §§164–170 | ACK before effect; preparation/result audit schemas open |

## Blocking decisions
| ID | Owner(s) | Required resolution | Evidence |
|---|---|---|---|
| Z02-B01 | Workforce / Access Management / Tenant Lifecycle | serialize eligibility loss against assignment and invitation acceptance; no stale remote read | IT-05–09 |
| Z02-B02 | Contract / Participation / Access Management / Tenant Lifecycle | FR-026 final checks and loss ordering; ADR-131 existing grant permit is not bootstrap eligibility permit | IT-14 |
| Z02-B03 | Tenant Lifecycle / Access Management | distinguish setup READY and ACTIVE; FR-021 permits preparation on SIGNED decision, but exact activation ordering must be specified | IT-15 |
| Z02-B04 | Workforce | global Account uniqueness in B3, Keycloak unknown result and identity binding | IT-12 |
| Z02-B05 | Access Management / Independent Audit | ACK binds pending event; final commit vs cancellation audit facts; immutable historical bootstrap, backfill | IT-06–08,18 |
| Z02-B06 | all affected owners | ADR-138 restore completeness, stale fence/token and durable history; fail closed until proven | IT-18–22 |
| Z02-B07 | Workforce / Tenant Lifecycle | expiry DST, authoritative consumption, secret persistence and delivery | IT-02,11,20 |
| Z02-B08 | Counterparty / all API owners | PATCH compatibility, required invitation fields, internal commands, event/audit schemas, migration and permissions | CTR-01–10 |
| Z02-B09 | QA / architecture | executable tests and evidence, including AC-22/26/27/29/30 and TEN-Z02-01–08 | 06.19, 06.34, test plan |

Owner labels are proposed responsibility areas, not assigned personnel. B01–B08 design/contract blockers; B09 verification gate. No new ADR or service.

## Reconciliation index (12/12 preliminary blocks)
| Block | Repository evidence |
|---|---|
| Contact identity | [06.16](16-counterparty-service.md), [candidate SQL](sql/counterparty-z02-candidate-proposal.sql) |
| AdminCandidate | [candidate API](openapi/counterparty-z02-proposal.yaml), 06.16 |
| Cancellation/fencing | [06.36](36-client-onboarding-invitations.md) §§148–155 |
| Persistence | [coordination SQL](sql/z02-coordination-proposal.sql) |
| Internal commands | 06.36 §§156–163 |
| Assignment/ACK | 06.36 §§164–170, [assignment SQL](sql/z02-initial-assignment-proposal.sql) |
| Invitation security | 06.36 §§171–178 |
| Workforce | [06.14](14-workforce-identity-link-service.md) |
| Tenant readiness | [06.13](13-tenant-lifecycle-service.md) |
| Contract synchronization | 06.36 §§195–202 (partial) |
| Tests | [test plan](z02-integration-recovery-test-plan.md) (NOT RUN) |
| Final audit | this document |

## Freeze criteria
Resolve B01–B08, approve decisions, synchronize normative artifacts and validate proposals, execute mandatory tests and retain evidence before declaring verified readiness. Design freeze criteria here are proposed, not a change to project governance. Existing baseline validation is not Z-02 evidence. 12/12 means preliminary documentation only. Full chat-to-Git completeness cannot be established from available history; inline diagrams are not necessarily separately archived. No runtime tests, full link validation or visual review performed. Section 01 and accepted ADRs unchanged.

**Актуализация AP-01:** для B02 действует согласованная модель EA-01–EA-14 и актуальная редакция z02-b02-grant-activation.md. Исторические предложения о текущем SIGNED и распределённых holds заменены. Архитектурное согласование не означает техническое закрытие B02/B06; прежние результаты испытаний относятся к своим ревизиям.
