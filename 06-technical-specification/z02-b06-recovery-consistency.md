# Z02-B06 — Recovery consistency (architecture AGREED, implementation OPEN)

ADR-138/136/127/128/131/132/148; 03 reliability-recovery; B01–B05. No new backup technology or numeric RPO/RTO. The approved global Workforce DB is mandatory in the backup inventory.

![Recovery gates](../03-architecture/images/z02-b06-recovery-consistency.svg)

## Recovery protocol
1. Tenant Lifecycle coordinates affected B3 placements; each owner closes admission for affected operations and dependent scopes, including workers, retries, token exchanges and external calls. Global identity loss may require platform-wide restriction. Drain or authoritatively reconcile in-flight effects; unknown is not drained. Fence old workers and connections before replacement. Emergency isolation must work even if restored owner is unavailable.
2. Preserve current surviving databases, operation/outbox/inbox records, independent audit and Keycloak evidence via authorized read/export; manifest identifies incident, scope, source, backup/WAL position, schema, checksums, provenance and gaps. No secrets in diagnostic manifest. If current export impossible record gap; never infer completeness.
3. PITR whole cluster in isolated temporary instance, no live integrations or workers; logical custom-format export selected DBs and import into prepared target with ADR-136 owners/grants. For organization-wide set use common recovery point; no automatic rollback of audit or Keycloak. Validate placement, schema, connectivity, read/write and neighboring data.
4. Reconcile authoritative effects across owners including outside restored set. Compare pre-restore evidence, restored data and surviving post-point records. Stable event/operation IDs; no blind replay, no direct manual table repair, no inferred successful effect from ACK. Any controlled reconstruction requires approved owner-specific procedure and provenance; no fabricated audit or history.
5. Proposed recovery generation: fresh incident-scoped identifier issued by trusted control plane outside replaced set, durably registered before reopening; each affected owner rejects stale admission/worker generation and revalidates authority. Random ID is not a monotonic fence; existing generation/fence high-water must be proven or old capabilities invalidated through coordinated cutover. Do not simply increment restored counter. Generation does not prove historical completeness. Exact durable placement, atomic admission enforcement, all-cluster loss and old in-flight effects remain open. No new service proposed.
6. Resume only after all affected owners attest scope-specific checks, Tenant Lifecycle authorizes B3 reopening, and independent security/operations approval is recorded (proposed roles, not assigned staff). Staged reopening with monitoring; any unresolved dependency remains closed. Do not reopen unrelated scopes unless isolation is proven.

## Reconciliation matrix
| Authority | Required evidence | On uncertainty |
|---|---|---|
| Tenant Lifecycle | tenant identity, placement, readiness, pair gate, intent, reservation, acceptance sequence, fence | block affected bootstrap/activation |
| Workforce + Keycloak | canonical Person, current/pending account and affiliation slots, external issuer/subject and state, outstanding create | deny new identity operations and affected authorization |
| Access Management | terminal assignment, BootstrapFact, role, Grant/version, permit and pending holds | no bootstrap/new permit; reconcile old effects |
| Invitation owner | consumption, revocation, generation, expiry and delivery outcome | reject affected links; no automatic reissue |
| Counterparty | card version, candidate, local change outcome | block affected change/issue |
| Independent Audit | exact preparation receipt and final outcomes, completeness limits | do not infer commit or absence |
| All producers/consumers | outbox/inbox and authoritative effects, including external recipients | no blind replay or TTL release |

## Irrecoverable ambiguity
If source commit and final outbox were lost before independent delivery, preparation ACK alone cannot distinguish commit/cancel/crash. Keep bootstrap blocked indefinitely until trustworthy evidence resolves it; availability tradeoff requires agreement. Same principle for lost consumption, external creation and revocation. Reissuing credentials or changing epoch cannot restore lost historical facts. No stage-0 admin recovery bypass. Separate recovery of Audit DB itself requires independent evidence and approval; not a business restore side effect.

## Tests NOT RUN
B06-T01 restore before bootstrap commit with surviving final audit; T02 lost final evidence; T03 stale fence; T04 consumed invite restored; T05 revoked grant restored; T06 stale permit/in-flight effect; T07 Keycloak account survives Workforce rollback; T08 duplicate outbox/inbox across restored boundary; T09 single B3 neighbor isolation; T10 multi-DB common point; T11 missing pre-export; T12 stale worker after cutover; T13 control-plane loss; T14 audit unavailable; T15 partial resume with unresolved dependency. Trace IT-18–22, ADR-138, NFR-OPS-01. No actual restore or tests. B06 OPEN pending generation authority, enforcement, evidence retention and executable recovery runbook.

## Customer agreement — 2026-12-24
Customer stated «все согласовано» after B06. Recovery generation and indefinite fail-closed ambiguity approach agreed; authority placement, enforcement and evidence remain OPEN.


Глобальная БД Workforce включена в обязательный инвентарь. При выборочном восстановлении источник поколения может находиться в сохранившейся области существующего кластера вне заменяемого набора, только при доказанном fencing. При полной потере authority автоматическое открытие запрещено. Постоянный второй кластер не согласован.


Единый барьер восстановления: (1) допуск закрыт; (2) старые writers доказуемо исключены; (3) неопределённые commit сверены; (4) внешнее относительно заменяемого набора поколение устойчиво увеличено; (5) восстановленная область изолирована; (6) аудит сверён; (7) история операций сверена; (8) Outbox/Inbox и эффекты сверены; (9) все затронутые владельцы подтвердили готовность; (10) локальное поколение установлено при закрытом допуске. Затем отдельное явное разрешение связывается с инцидентом, областью, поколением и неизменяемым манифестом доказательств. Только после разрешения допускается эксклюзивное включение новых writers. Любое неизвестное условие оставляет область закрытой. Контрольные модели с неполным набором проверок не являются разрешением.

## AP-04 — согласованная архитектура Recovery Authority

Согласовано 24.12.2026: вариант A. Recovery Authority — внутренний компонент Tenant Lifecycle, выделенная Recovery Control DB существующего PostgreSQL-кластера, вне заменяемого набора Б3. Второй рабочий кластер не вводится.

- RC-01: Tenant Lifecycle владеет Recovery Authority.
- RC-02: управляющая БД находится вне заменяемого набора Б3.
- RC-03: поколение нельзя получать из откатываемой копии.
- RC-04: старые writers доказуемо исключаются до замены БД.
- RC-05: новые writers допускаются только после полного десятиусловного барьера и явного разрешения.
- RC-06: восстановление не возвращает отозванные Grant, полномочия, закрытые Participation и использованные приглашения; сверяются EA/PT/ET и авторитетные факты.
- RC-07: поколение не доказывает полноту истории операций.
- RC-08: при полной потере authority автоматическое возобновление запрещено.
- RC-09: неустранимая неопределённость оставляет затронутую область закрытой.
- RC-10: независимые области продолжают работу только при доказанной изоляции.

При полной потере authority допустимы изолированное восстановление и диагностика; возобновление только при доказательстве актуальности полномочий, исключения старых writers и полноты необходимых фактов. Восстановленная копия сама по себе не доказательство. При невозможности доказательства допуск остаётся закрытым без ограничения по времени. Recovery Control DB включается в инвентарь резервирования, но её копия не является актуальным authority.

```mermaid
sequenceDiagram
 participant T as Tenant Lifecycle
 participant A as Recovery Authority
 participant O as Owners
 T->>A: Close affected admission
 A->>O: Fence old writers
 O-->>A: Evidence of exclusion
 T->>O: Isolated restore and reconcile
 O-->>A: Owner evidence
 A->>A: Verify all ten gates and new generation
 alt Complete evidence and explicit approval
 A-->>T: Incident-scoped resume authorization
 T->>O: Enable exclusive new writers
 else Unknown or incomplete
 A->>A: Keep admission closed
 end
```

AP-04: архитектурная модель AGREED. Fencing, durable evidence, enforcement и runbook OPEN; испытания NOT RUN.
