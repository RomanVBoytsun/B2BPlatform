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

## 6.2.4.3.290 — Predicate authority and invalidation classification
Reviewed FR-026 §§08–11/AC-26, 06.13 and 06.15 at main. FR-026 explicitly requires current executor participation; 06.15 §4 numbered activation conditions do not explicitly enumerate it. This is a traceability gap, not permission to omit the check. FR-026 governs. The following decomposition is proposed; owner-specific contracts beyond those read require confirmation.

| Predicate | Authority | Invalidation class |
|---|---|---|
| P01 decision and directed pair | Access Management operation; Counterparty card/link and cancellation input | Controlled, cancellation must serialize at AM |
| P02 at least one SIGNED contract for exact pair | Contract | Controlled status change; any time-driven loss needs separate proof |
| P03 current executor participation | Participation & Accession | Controlled termination or immediate/time-driven loss; confirm semantics |
| P04 actor client_access.grant and scope | Access Management plus Workforce affiliation/account; Keycloak external session/identity | Mixed local, remote, immediate/external |
| P05 confirmed global identities and linked card | Organization and Counterparty | Controlled changes; uncertainty denies |
| P06 current tenant readiness | Tenant Lifecycle plus underlying placement, Workforce and AM facts | Mixed controlled and exogenous failure |
| P07 exact durable audit receipt | Independent Audit; AM validates binding | Durable historical receipt, not proof of current eligibility; uncertainty denies |
| P08 unique pending/active/revoking pair and no cancellation | Access Management | Local transaction and pair guard |

P02 is existential in FR-026; selected witness contract is a proposed conservative implementation, not a new requirement. If witness is lost, do not silently substitute another; reconcile and re-evaluate all predicates with explicit audit-binding policy before any activation. No requirement for a new contract per existing active grant. Contract completion after ACTIVE does not itself revoke the grant.

Controlled mutations may use holds only if normative loss timing permits. Immediate/exogenous loss and inability to establish current authority remain design blockers; known uncertainty denies, but a fail-closed check alone cannot prove absence of an unobserved concurrent loss. No remote calls inside PostgreSQL locks, no cross-owner FK or shared transaction. Local P08 guard cannot serialize P02–P06 by itself.

```mermaid
flowchart LR
 C[Contract] --> G[Activation decision]
 P[Participation] --> G
 W[Workforce and Keycloak] --> G
 O[Organization and Counterparty] --> G
 T[Tenant Lifecycle] --> G
 A[Independent Audit] --> G
 G --> L[AM local pair guard]
 L --> X{All predicates proven?}
 X -->|No or unknown| N[No activation]
 X -->|Yes under agreed protocol| Y[Atomic ACTIVE and Outbox]
```

DG-02 remains OPEN. Next 6.2.4.3.291: reconcile controlled versus immediate loss semantics, particularly participation, actor authority and readiness; inspect owner-specific contracts and define safe disposition of pending activation. No normative change, no new tests, no technical closure.

## 6.2.4.3.291 — Controlled vs immediate loss semantics
Reviewed FR-009/014/019/020/023/025/027 §08 against FR-026. Existing operation drain is not permission to activate a pending grant. FR-019 prohibits new operations immediately; FR-014 ends affiliation independently of roles. FR-023 preserves independent tenant grounds. FR-027 contract completion alone does not revoke an already active grant.

| Loss | Required disposition | Design status |
|---|---|---|
| P02 selected SIGNED witness completion | No pending activation on lost witness; evaluate other SIGNED contracts only under explicit binding policy | Controlled hold candidate, not approved timing |
| P03 participation termination | No new grant; existing applicable outgoing grants follow FR-019/027; incoming independent grants preserved | Immediate admission denial; owner/AM serialization unresolved |
| P04 employment termination | No activation using lost affiliation even if roles remain | Immediate loss; remote serialization unresolved |
| P04 account block or role revocation | No activation on lost authority; no replacement account | Local role guard candidate; remote account/Keycloak semantics unresolved |
| P06 readiness loss | No pending activation on invalid or unknown readiness; do not automatically terminate tenant | Controlled maintenance vs external failure unresolved |
| P01 pair cancellation | No new effect after cancellation wins; unrelated pair untouched | Local AM cancellation guard candidate |

Proposed safety rule: a controlled hold may delay only a mutation whose effective timing is explicitly permitted; never delay mandatory immediate denial to complete a new grant. For a pending activation, unknown outcome requires durable reconciliation; no timeout-based success, no automatic replay activation on late ACK. Local AM cancellation and activation must compete on same guard, with terminal outcome and outbox atomically persisted. This is a proposal, not proof of remote ordering. An unobserved external loss between final read and commit remains an unresolved impossibility under the current assumptions; fail-closed on known uncertainty does not solve it. No normative enum or contract changes.

```mermaid
flowchart TD
 A[Loss request or observation] --> B{Controlled timing explicitly allowed?}
 B -->|Yes| C[Owner hold and cancel-or-resolve]
 B -->|No or unknown| D[Immediate admission denial at authority]
 D --> E[Pending activation blocked on known loss]
 C --> F[AM local outcome reconciliation]
 E --> F
 F --> G{Remote ordering proven?}
 G -->|No| H[Design blocker remains open]
 G -->|Yes| I[Review activation protocol]
```

Next 6.2.4.3.292: specify local cancellation/activation linearization and remote impossibility boundary, including explicit governance options for immediate/exogenous loss. DG-02 OPEN, technical closure 0/9, no runtime tests executed.

## 6.2.4.3.292 — Activation linearization and distributed consistency boundary
Proposed AM-local protocol: lock a persistent directed pair guard (including first creation via unique key); lock relevant local authority guards in a documented global order; re-read operation, request binding, audit receipt, generation, local permission and cancellation. Commit ACTIVE, immutable terminal operation result and outbox atomically only if every remote predicate has an agreed protection protocol. Otherwise no activation. Cancellation of an authenticated, correctly bound operation may create a durable no-effect tombstone before prepare arrives; never overwrite a committed outcome. Same operation and same request returns original outcome; conflicting binding rejects. Unknown is observer knowledge, not a replacement for durable terminal state. Recovery must reconcile before releasing holds or accepting new generation. No network calls under local database locks.

| Ordering | Required outcome | Existing test |
|---|---|---|
| Cancel commits first | No ACTIVE or activation outbox, delayed prepare/ACK cannot resurrect | B02-T03/T06 |
| Activation commits first under valid protected grounds | Historical committed outcome preserved; later loss handled by applicable FR | B02-T04 |
| Commit response lost | Read authoritative outcome; no duplicate effect | B02-T07 |
| Independent pair | No unintended mutation | B02-T08 |
| Restored stale generation | Reject or block until reconciliation | B02-T10 |

Remote counterexample: histories H1 and H2 have identical observations at AM through local commit; H2 alone has external invalidation after last read and before commit, with notification delayed. Any decision activating H1 also activates H2 under identical observations, violating strict FR-026. Local SERIALIZABLE, retries, snapshots and TTL do not distinguish them. This is conditional on independent external changes and asynchronous communication, not a universal impossibility of distributed coordination.

Options: (A) retain strict FR-026 and block unsupported activation paths; recommended current baseline, availability cost explicit. (B) serialize all relevant controlled changes via owner holds only where effective timing is permitted; does not cover exogenous failure. (C) redesign authoritative activation and invalidation around a shared linearization authority; requires explicit architectural approval and proof that all relevant losses participate, including external/time-driven cases. (D) redefine eligibility at a logical decision point and enforce access-time denial; changes normative semantics and cannot be adopted silently. No option B/C/D approved by this document. No distributed ACID or shared service database introduced.

```mermaid
sequenceDiagram
 participant O as Remote owner
 participant A as Access Management
 participant P as PostgreSQL AM
 O-->>A: Valid observation
 Note over O,A: H2 only: external loss; notification delayed
 A->>P: Local guard and decision
 Note over A,P: Identical local observations in H1 and H2
 P-->>A: Commit would violate FR-026 in H2
 Note over A: Block unless protection proven
```

Next 6.2.4.3.293: reconcile explicit participation predicate in 06.15 with FR-026 and prepare owner-specific protection decision register. DG-02 remains OPEN; no normative changes, no new runtime evidence, freeze NOT READY.

## 6.2.4.3.293 — Predicate protection register
FR-026 §08 and AC-26 rechecked against 06.15 §4. Proposed exact correction to item 1: require current executor participation confirmed by Participation & Accession, in addition to actor permission client_access.grant and organization scope. Item 7 must explicitly recheck participation after ACK and prohibit ACTIVE on loss or unavailable verification. Attempted update of 06.15 failed; subsequent read confirmed original text unchanged. DG-02.1 remains OPEN.

| Predicate | Candidate protection | Unresolved |
|---|---|---|
| P01 | AM pair guard and bound cancellation | Counterparty link mutation ordering |
| P02 | Contract durable hold | Effective timing and witness replacement |
| P03 | Participation authority | Immediate termination ordering |
| P04 | AM local authority guard | Workforce and Keycloak external loss |
| P05 | Owner-specific holds | Identity/link correction ordering |
| P06 | Readiness owner holds | Exogenous placement failure |
| P07 | Exact durable receipt binding | B05/B06 receipt and restore proof |
| P08 | AM unique pair and terminal tombstone | Physical DDL and concurrency proof |

No predicate is certified end-to-end. Strict FR-026 retained; unsupported paths blocked. No normative changes or new tests.

```mermaid
flowchart TD
 A[P01-P08] --> B[Owner protection proof]
 B --> C{All proven?}
 C -->|No| D[Block ACTIVE]
 C -->|Yes| E[Local atomic activation]
```
Next: retry 06.15 correction and resolve owner-specific mutation timing, starting with Contract. 

## 6.2.4.3.294 — Contract authority and SIGNED basis protection
06.15 item 1 corrected in 5cff4dad08e51bf0a6cdb02dea7d104b078d03fb; existing item 7 rechecks items 1–5, now including participation. DG-02.1 textual omission addressed; runtime serialization remains open.
FR-046 §08 distinguishes indefinite contracts, scheduled completion on the calendar day after inclusive end date in platform business zone, and explicit early completion with actual calendar date. Do not delay scheduled completion through a hold. SIGNED row alone may be stale if scheduler is delayed; normative interpretation of SIGNED at effective expiry needs explicit reconciliation with FR-026. No new date-start predicate introduced. Early completion hold candidate only if effective timing permits; backdated effective dates require explicit policy. AC-26 selected-contract completion test must remain intact. Multiple SIGNED contracts: existential pair eligibility, but no silent witness replacement within pending operation; restart/re-evaluate under agreed audit binding. Existing active grant unaffected by contract completion alone.
Proposed local Contract guard serializes witness hold acquisition and controlled completion intent; persist operation ID, pair, witness ID, version, generation and outcome binding. No network under PostgreSQL locks. No TTL as evidence of no effect. Scheduled expiry remains an open cross-service timing boundary; clock checks alone do not guarantee validity through remote commit. No DDL/API/event changes.
```mermaid
flowchart TD
 A[SIGNED witness] --> B{Loss type}
 B -->|Explicit completion| C[Controlled hold candidate]
 B -->|Scheduled expiry| D[Do not postpone effective expiry]
 C --> E[Cancel or resolve]
 D --> F[Block unsupported activation path]
 E --> G[Apply change only if timing permitted]
```
Next: specify calendar boundary and scheduled-expiry decision options, inspect Contract owner contracts. B02 OPEN; no runtime tests.

## 6.2.4.3.295 — Temporal eligibility and scheduled completion
Inspected actual sql/contract-service-draft.sql: app.contract has valid_from DATE NOT NULL, valid_to DATE nullable, actual_termination_date DATE nullable, signed_at TIMESTAMPTZ, contract_version INTEGER and status ON_APPROVAL (not IN_APPROVAL). Signed terms valid_from/valid_to immutable; version increments on update. No expiry instant or zone binding in this table. customer_organization_id is captured at creation; current identity resolved through Counterparty. Do not use captured ID as current authority.
Proposed boundary E = first instant of next local calendar date after valid_to in platform business zone, with explicit policy for skipped/ambiguous midnight and skipped dates, pinned zone rules and configuration revision. NULL valid_to means no scheduled boundary. Do not add 24 hours to an instant. Do not infer valid_from as an additional FR-026 predicate. Conservative P02 check: SIGNED and no known effective expiry, authoritative pair match; unknown zone/rules/time denies. This is proposed reconciliation, not a normative change.
PostgreSQL now()/transaction_timestamp() is fixed at transaction start; statement_timestamp() fixed at statement start; clock_timestamp() samples actual wall clock but cannot guarantee commit before E. Even a bounded clock error alone is insufficient: require proven bound on remaining time through durable commit, or a different explicitly approved linearization protocol. No such bound established; finite witness activation crossing an unprotected deadline remains blocked. Holds cannot extend E. Early completion/backdating remains separate.
| Case | Expected design result |
|---|---|
| Before E, SIGNED | Candidate only, protection still required |
| At/after E, stale SIGNED | Deny new activation |
| NULL valid_to | No scheduled deadline; other loss modes remain |
| DST gap/overlap or skipped date | Explicit deterministic policy required; unknown denies |
| Zone configuration changed | No silent reinterpretation; policy/version reconciliation required |
| Clock rollback or uncertain synchronization | Block until trustworthy time established |
| Transaction stalls across E | No claim of safety from precommit clock check |
| Scheduler replay | Idempotent completion; existing Grant not revoked solely by expiry |
These are design vectors, not executed tests or new normative AC IDs.
```mermaid
flowchart TD
 A[Contract row and current pair] --> B{SIGNED?}
 B -->|No| N[Block]
 B -->|Yes| C{Finite valid_to?}
 C -->|No| D[Other protection checks]
 C -->|Yes| E[Resolve calendar boundary]
 E --> F{Time and rules known?}
 F -->|No| N
 F -->|Yes| G{Before boundary and commit protection proven?}
 G -->|No| N
 G -->|Yes| D
```
Next 6.2.4.3.296: owner contract and calendar configuration reconciliation, decide deadline protection feasibility and witness replacement. No DDL/API/event changes or runtime tests. B02 OPEN.

## 6.2.4.3.296 — Calendar configuration authority and witness replacement
Rechecked FR-046 and 06.15 §4.1: selected contract specifically must remain SIGNED after ACK; another SIGNED contract is not a substitute within the same operation. Candidate policy: cancel or reconcile original operation to durable no-effect, then explicit new decision with new operation ID and independent audit obligation. Unknown outcome blocks replacement. Existing committed grant is not duplicated or revoked solely by contract completion. The inspected z02-audit-outcome-proposal schema concerns bootstrap final audit, not ClientGrant; do not reuse it as grant receipt evidence.
FR-046 requires platform business zone independent of user/browser. Proposed configuration authority: platform configuration owner (specific service assignment not yet verified/approved), Contract Service consumes authoritative revision and computes calendar eligibility. Bind zone ID, rules version, configuration revision and resolved boundary to evidence. Unknown or changed revision blocks pending activation until reconciled; no silent reinterpretation or extension of existing legal dates. Effective-time policy for configuration changes and skipped dates remains open. No new service or database proposed. Deadline protection remains unproven.
| Situation | Proposed outcome |
|---|---|
| Selected D1 valid, D2 valid | Continue D1 only if all protection proven |
| D1 lost, D2 valid | Cancel/reconcile D1; explicit new operation selecting D2 |
| D1 outcome unknown | Block new operation |
| D1 committed | Preserve historical grant; no duplicate |
| Late ACK for D1 | Cannot authorize D2 |
| Calendar revision changed | Block pending operation until authoritative reconciliation |
```mermaid
sequenceDiagram
 participant A as Access Management
 participant C as Contract
 participant I as Independent Audit
 A->>C: Verify selected D1
 A->>I: Audit operation O1
 C-->>A: D1 lost; D2 available
 A->>A: Cancel or reconcile O1
 Note over A: Unknown blocks replacement
 I-->>A: Late ACK O1
 A->>A: Never apply O1 ACK to D2
 Note over A: Only after durable no-effect and new explicit decision
 A->>C: Verify D2 for O2
 A->>I: New audit obligation O2
```
CI for 5cf52da96760fddeda9035c44d15fd9dfd621cc4: Markdown 51597380593, FR 51597380633, technical 51597380662 all completed success (run-level evidence only). No new runtime tests. Next 6.2.4.3.297: reconcile actual grant API, DDL and audit binding; identify exact missing machine-contract fields. B02 OPEN.

## 6.2.4.3.297 — Contract witness machine contract reconciliation
Inspected baseline OpenAPI access-management-service.v1.yaml, contract-service.v1.yaml, independent-audit-service.v1.yaml; SQL access-management-draft.sql, independent-audit-draft.sql; access-client-granted-v1.schema.json. Initial guessed API filename returned 404; resolved using contract-inventory.json.
| ID | Existing evidence | Candidate gap / action |
|---|---|---|
| MC01 | ClientGrantCreate.contractBasisReference.contractId and contractType=TRANSPORT_ORGANIZATION; app.client_grant.contract_basis_id NOT NULL | Preserve selected witness; prove immutability and request binding |
| MC02 | ClientGrant DTO lacks basis reference; DDL has grant ID and version | Internal activation operation identity and evidence mapping; do not expose unnecessary public fields |
| MC03 | Grant states PENDING_AUDIT, ACTIVE, REVOKING, REVOKED; unique current pair index | No terminal no-effect state in this table; design separate operation outcome or explicit state migration; never use REVOKED to represent never-active |
| MC04 | Contract API operation inventory includes getContractRegistrationReference (SIGNED/COMPLETED legal identity, requires permit where applicable) | Not an activation protection API; avoid circular permit dependency; propose narrowly scoped owner protocol |
| MC05 | AuditEventSubmission includes eventId, operationId, objectId, category, actorReference, organizationId, result; AuditReceipt eventId/accepted/acceptedAt | Persist exact expected submission binding and receipt; assess whether existing authenticated response plus durable outbox/inbox suffices before expanding API |
| MC06 | app.audit_event unique event_id, producer_service_id, operation_id and accepted_at | Explicit phase/witness digest absent as dedicated fields; inspect canonical content/idempotency implementation before claiming proof |
| MC07 | access.client-granted.v1 payload closed, ACTIVE only, pair/grant/version/grantedAt | Keep projection event minimal; no audit receipt or witness proof inferred; no v1 expansion |
| MC08 | app.client_grant audit_acknowledged_at and granted_at default now() | Timestamp alone is not receipt proof; clarify pending decision vs effective activation timestamp semantics |
All eight are analysis items, not verified implementation defects beyond observed schema limitations. No new endpoint, enum, DDL or event version approved. Candidate internal operation record binds operation, pair, grant, selected witness, owner revision, calendar revision, generation, expected audit event and terminal outcome. No cross-service FK. Durable no-effect must atomically release pair admission and prevent delayed activation; unknown remains blocked. Existing v1 consumer compatibility retained.
```mermaid
flowchart TD
 A[ClientGrantCreate selected witness] --> B[Proposed immutable activation operation]
 B --> C[Expected audit submission and receipt]
 B --> D[Contract protection evidence]
 C --> E{Authoritative terminal outcome}
 D --> E
 E -->|Committed| F[ACTIVE and v1 outbox]
 E -->|No effect| G[Release pair admission and tombstone]
 E -->|Unknown| H[Block and reconcile]
```
Next 6.2.4.3.298: compare terminal no-effect representation alternatives and migration compatibility. B02 OPEN; no new tests or machine contract edits.

## 6.2.4.3.298 — Terminal no-effect outcome and PostgreSQL persistence design
Candidate comparison: A extend ClientGrant state (public enum/history compatibility impact); B separate durable ActivationOperation (preferred, explicit intent and terminal outcome); C separate outcome ledger only (insufficient without immutable intent and admission coordination). B is proposed, not normative.
Critical compatibility caveat: existing API returns PENDING_AUDIT ClientGrant and existing unique index includes that state. Separate operation alone cannot release this index. Preferred target: operation-owned pending reservation, stable preallocated grant ID, materialize ClientGrant only on successful activation; preserve pending API projection through explicit compatibility mapping, including getClientGrant/getGrantByPair/history semantics. Do not silently delete existing pending rows or expose a new public enum. Requires approval of API semantics and migration before implementation.
Local Access Management PostgreSQL design: pair admission row keyed by directed pair, locked first for all grant/activation/revocation mutations; immutable operation ID, reserved grant ID, selected contract ID, request digest, expected audit event ID, recovery generation; operation state PENDING/COMMITTED/NO_EFFECT. UNKNOWN is an observation, not a terminal durable outcome. Pair admission references current operation or live grant; enforce same-pair linkage with local constraints and transaction protocol. Keep existing current-grant unique index as defense in depth. Terminal operation retained; no automatic TTL deletion. Lock order pair then operation then grant; no remote calls under local locks.
Commit path: after externally proven predicate protection, atomically verify pending operation and generation, exact ACK, pair ownership, create ACTIVE grant, mark COMMITTED, transfer admission to grant and insert outbox. Cancel path: atomically verify pending operation, mark NO_EFFECT, release admission; no grant or granted event. Delayed ACK cannot reopen terminal operation. Unknown commit result requires authoritative lookup; no timeout-based release. Local design does not solve FR-026 remote serialization or temporal deadlines.
Migration: inventory pending rows and existing idempotency/outbox references; block ambiguous rows, reconcile authoritative outcome, preserve existing ACTIVE/REVOKING/REVOKED facts, never infer no-effect from missing ACK. Cutover under fenced writers, verify pair uniqueness and projection compatibility, retain evidence. Rollback only with compatible data and fenced writers; no destructive downgrade.
| Design vector | Expected |
|---|---|
| Cancel wins vs activation | NO_EFFECT, no grant/outbox |
| Activation wins vs cancel | COMMITTED, one grant/outbox; subsequent loss handled by normative rules |
| Duplicate ACK after cancellation | No mutation |
| New operation after no-effect | New ID, old ACK cannot affect it |
| Commit response lost | Reconcile; no second grant |
| Restore stale generation | Block until reconciled |
| Concurrent same-pair requests | One admitted operation |
| Different directed pairs | Independent admission |
These are proposed vectors, not executed tests.
```mermaid
stateDiagram-v2
 [*] --> PENDING
 PENDING --> NO_EFFECT: atomic cancellation
 PENDING --> COMMITTED: protected atomic activation
 NO_EFFECT --> [*]
 COMMITTED --> [*]
```
CI for 2b849454e43d572ae745d0208a522ddb77692884: FR 51598053583, Markdown 51598053494, technical 51598053695 completed success at run level. No new runtime tests or machine contract edits. Next 6.2.4.3.299: pending API projection and migration compatibility matrix, then proposal DDL after approval. B02 OPEN.

## 6.2.4.3.299 — Pending API projection and migration compatibility
Verified actual access-management-service.v1.yaml operationIds and response contracts. Proposed compatibility matrix (not implemented):
| Operation | PENDING | NO_EFFECT | COMMITTED |
|---|---|---|---|
| grantClientAccess | 202 ClientGrant projection, reserved ID | same-key replay per 06.07, never restart; terminal reporting policy unresolved | same-key replay per 06.07, no duplicate |
| getClientGrant | 200 PENDING_AUDIT projection | candidate 404 in authorized scope; explicit terminal status channel needed | 200 actual grant |
| getGrantByPair | 200 pending projection | 404 only if no other current grant/operation and authoritative read | current actual grant, not historical revoked |
| getGrantHistory | exclude pending attempt | exclude no-effect attempt | actual access periods only |
| beginClientGrantRevocation | reject pending (candidate 409) | no revocation; candidate 404 | existing revocation rules |
| acquireOperationPermit | deny | deny | existing ACTIVE and scope checks |
| getRevocationOperation | no revocation record | no revocation record | existing procedure semantics |
Do not equate unauthorized, unavailable, or unknown with absence. Existing getClientGrant lacks explicit 503 response; candidate additive response reconciliation required. 404 after accepted pending request is wire-compatible but semantically ambiguous; do not claim full compatibility. Prefer separate authorized operation-status resource with durable terminal result, explicit version/contract approval before introduction. Preserve idempotency response semantics per 06.07; never rewrite stored historical response without agreed policy. Pending DTO grantedAt requiredness/meaning must be reconciled; never fabricate activation time. Counterparty read-only projection must not derive effective access from pending, 403, 503 or ambiguous result. History endpoint does not authorize business data.
Migration gates: inventory all pending IDs and idempotency references; prove authoritative outcome and mapping, quarantine unresolved; fence old writers; verify reserved ID continuity, same-pair exclusivity, authorized read parity, no permit from pending, no-effect history exclusion, outbox parity; rollback only after compatible mapping and fencing, no deletion of terminal facts. Candidate acceptance vectors AP01–AP08: pending 202/GET identity, pending pair read, cancellation terminal lookup, replay same key, conflicting key payload, history exclusion, permit denial, unavailable vs absence. Not executed.
```mermaid
flowchart TD
 A[Authorized read] --> B{Authoritative state known?}
 B -->|No| U[Unavailable / reconcile]
 B -->|Yes| C{Current operation or grant}
 C -->|Pending| P[PENDING_AUDIT projection]
 C -->|Committed current grant| G[Actual ClientGrant]
 C -->|No current record| N[404 in authorized scope]
 N --> O[Separate operation status candidate]
```
CI for 25ab8209cfe41cecd08245a2be53adda8a8d9b0d: technical 51598302587, Markdown 51598302537, FR 51598302693 completed success at run level. No machine contract edits or new runtime tests. Next 6.2.4.3.300: isolated proposal PostgreSQL DDL and local constraint harness, keeping API semantic decisions explicit. B02 OPEN.

## 6.2.4.3.300 — Isolated PostgreSQL proposal DDL
Added sql/z02-b02-activation-proposal.sql and classified it in contract-inventory.json. Candidate schema z02_b02_proposal, not production migration. Pair primary key, same-pair FK, unique reserved grant and audit event IDs, positive generation, digest shape, pending/resolved consistency, partial unique pending index, trigger preventing terminal updates, binding changes, direct terminal insert and row deletion. No active grant admission or atomic grant/outbox protocol yet; privileged TRUNCATE and restore require separate controls. Trigger does not validate ACK or remote predicates.
```mermaid
erDiagram
 PAIR_ADMISSION ||--o{ ACTIVATION_OPERATION : owns
```
Proposed local tests: duplicate pending pair, independent pairs, invalid digest/generation, mismatched resolved timestamp, immutable binding, direct terminal insert, terminal update/delete, new pending after no-effect. These are not executed. CI inventory now 70 baseline plus 8 proposals; intermediate DDL-only commit may fail inventory check. No baseline changes. Next: isolated rollback-based runtime harness, then concurrency and atomic grant/outbox design. B02 OPEN.

## 6.2.4.3.301 — Executable constraint harness
Added 09-testing-and-acceptance/scripts/test-z02-b02-ddl.py and technical CI step. Eight groups B02-SQL-01–08 (ten individual cases), nested savepoints for expected SQLSTATE, positive fixtures, final no-effect assertion and schema rollback check. Tests cover local proposal only; no grant/outbox, active admission, ACK or distributed protection proof. CI execution not yet verified.
```mermaid
flowchart LR
 DDL --> Fixtures --> Savepoints --> Assertions --> Rollback --> CI
```
Next: inspect CI and implement concurrent admission/cancellation tests. B02 OPEN.

## 6.2.4.3.302 — CI evidence, concurrency and atomic persistence
Verified e34a041d2dc4b1bef6c992e0dc02d0348a2ccef8 technical run 51599015252 job 159482844774: static B02 proposal PASS, all ten B02-SQL cases PASS, schema rollback PASS. FR 51599015257 and Markdown 51599015308 success.
Added test-z02-b02-concurrency.py and CI step: CC-01 competing pending insert commit, CC-02 rollback then second wins, CC-03 NO_EFFECT wins against COMMITTED update, CC-04 reverse. Independent connections, observed pg_blocking_pids, bounded waits, exact final rows. New CI not yet verified. COMMITTED here is operation state only, not a valid grant.
Next physical slice: pair guard locked first; local live-grant slot unique by directed pair; pending admission and live slot mutually exclusive via one authoritative admission row; same-pair operation/grant binding; COMMITTED operation, grant, admission transfer and one logical outbox event in one transaction. NO_EFFECT releases admission with no grant/outbox. Restrict direct writes; rollback and lost-response tests; do not claim ACK or remote predicate proof. No baseline schema changes.
```mermaid
flowchart TD
 A[Lock pair] --> B[Verify pending and protected predicates]
 B --> C[Single local transaction]
 C --> D[Grant]
 C --> E[Terminal outcome]
 C --> F[Admission transfer]
 C --> G[Outbox]
 D --> H[Commit or rollback all]
 E --> H
 F --> H
 G --> H
```
B02 OPEN. Next: implement isolated atomic persistence slice and verify concurrency CI.

## 6.2.4.3.303 — Atomic persistence fixture
Verified 5bb5f2af7982ef82a37f451dd6a966b07d2176e0 technical run 51599387032 job 159484091405: B02-CC-01–04 PASS with blocking observed and final rows verified. FR 51599387024 and Markdown 51599386989 success.
Added isolated sql/z02-b02-atomic-proposal.sql, inventory classification, test-z02-b02-atomic.py and CI step. Fixture locks pair then operation, creates grant_fact and grant_outbox then COMMITTED in one transaction, or NO_EFFECT without facts. Admission trigger rejects new operation when fixture grant exists. AT01 commit, AT02 replay, AT03 occupied pair, AT04 cancellation and new admission, AT05 duplicate event causes rollback of partial grant insertion; outer schema rollback. Not yet executed. Inventory 70 baseline +9 proposals.
```mermaid
flowchart LR
 PairLock --> OperationLock --> Resolve
 Resolve --> GrantFact --> Outbox --> Committed
 Resolve --> NoEffect
```
Fixture only: grant_fact is not actual ClientGrant; outbox has no event payload; direct writes bypass protocol; no revocation, actual ACK, generation authority or remote predicate protection. Replay checks terminal state only, not request digest. No claim of lost-response transport testing. Next verify CI, harden write boundary and test concurrent atomic protocol. B02 OPEN.

## 6.2.4.3.304 — Write boundary and local generation
Verified eb635acc32f2105caf9ed5717a6cb03fdb48e025 technical run 51599642143 job 159484963799: static atomic proposal, AT01–05 and rollback PASS. FR 51599642128 and Markdown 51599642153 success.
Extended atomic proposal with local generation singleton, bound SECURITY DEFINER fixture (fixed search_path, qualified objects), revoked PUBLIC execution of both functions. Non-owner transactional test role receives only schema usage and bound function execution. WB01 direct update and raw function denied; WB02 wrong digest/generation rejected; WB03 bound commit/replay; WB04 stale generation after increment leaves pending/no facts. Existing CI step executes updated tests; new results unverified.
```mermaid
flowchart LR
 Role --> BoundFunction --> GenerationLock --> PairLock --> OperationLock --> Fixture
 Role -. denied .-> DirectWrite
```
Local generation is restored with DB and cannot prove recovery fencing; external authority remains required. Fixture boolean is not real authorization, digest is caller-supplied and not recomputed, event and outcome command binding incomplete, owner bypass remains, no production role migration or concurrent atomic protocol tests. Next: CI, concurrent atomic races and external recovery authority design. B02 OPEN.

## 6.2.4.3.305 — Concurrent atomic protocol and B06 recovery authority
Verified a2dfc7e5ff29c934669e62a6522182dc8b332b0f technical run 51605982213 job 159506069462: WB01–04 and rollback PASS; FR 51605982211 and Markdown 51605982220 success.
Added test-z02-b02-atomic-concurrency.py and CI step. AC01 commit wins cancellation, AC02 cancellation wins commit, AC03 rollback first then second commits, AC04 concurrent commit replay retains original event. Separate connections, observed blocking, exact terminal state, grant count and outbox event ID. Owner connections test serialization, not role security. New CI unverified.
Shared B02/B06 proposal: external recovery authority must survive independently of restored DB and provide monotonic generation and exclusive writer admission. Before restore close admission, fence old writers including network partitions, drain or reconcile uncertain commits, advance generation durably, restore in quarantine, reconcile authoritative audit/operation/outbox history, install local generation under closed admission, verify all affected owners, reopen only after explicit recovery authorization. No TTL or absence of ACK proves no effect. Unknown external state keeps gate closed. External generation read alone is insufficient: old writers must be prevented from committing after cutover. No selected implementation or proven fencing mechanism yet.
```mermaid
stateDiagram-v2
 OPEN --> CLOSED: fence admission
 CLOSED --> QUARANTINE: restore
 QUARANTINE --> RECONCILING: authoritative evidence
 RECONCILING --> OPEN: verified exclusive generation
 RECONCILING --> CLOSED: uncertainty
```
No production changes. B02 and B06 OPEN. Next verify concurrent CI and define executable recovery gate evidence contract.

## 6.2.4.3.306 — Offline recovery evidence gate
Verified 8f87572137f49f75a39aa56c93838c0de89e1cd5 technical run 51610448968 job 159521113160: B02-AC-01–04 PASS with observed blocking and atomic final state. FR 51610448989 and Markdown 51610448978 success.
Added z02-recovery-gate.py and CI self-test step. Version 1 synthetic record requires previous/external/local positive integer generations (external > previous, local = external) and exact eleven check keys: admission_closed, old_writers_fenced, uncertain_commits_reconciled, external_generation_advanced, restore_quarantined, audit_history_reconciled, operation_history_reconciled, outbox_history_reconciled, owners_verified, local_generation_installed, recovery_authorization_recorded. Each requires PASS and 64 lowercase hex digest shape. Seven unittest methods cover complete model, missing checks, unknown/failure, invalid generations, invalid digest, live claim/extra keys and malformed records. No new CI evidence yet.
```mermaid
flowchart LR
 SyntheticRecord --> ShapeGate
 ShapeGate --> BLOCKED
 ShapeGate --> MODEL_COMPLETE
 MODEL_COMPLETE --> AdmissionStillClosed
```
Always execution_allowed=false. Digests are shape checks only, not verified evidence, signatures or trusted provenance; no live authority, fencing, authorization or restore execution. Next: compare external fencing alternatives and specify authoritative evidence binding and cutover tests. B02/B06 OPEN.

## 6.2.4.3.307 — External recovery authority technology decision proposal
For b4a54454dbfc582b2dafff89310faca9cc01b377 FR run 51610913336 and Markdown 51610913316 succeeded; technical run 51610913315 was in progress, job 159522653874 logs unavailable (404). No recovery gate PASS claimed.
Alternatives: A local generation in restored DB — reject, rollback can resurrect authority. B independent PostgreSQL control-plane instance plus verified infrastructure isolation — preferred candidate for planned cold recovery, no automatic failover. C consensus KV plus resource-side fencing — candidate for future HA, additional operational dependencies; lease alone insufficient. D manual offline recovery without independent durable generation — insufficient for replay protection.
Propose B only as architecture candidate: separate PostgreSQL instance/host, credentials, storage, backup and recovery lifecycle; not a schema in the restored cluster. Monotonic generation and recovery session recorded transactionally; no reset/reuse after authority loss. Independent infrastructure operator must prove old DB and all old writers cannot commit (power/storage fencing or equivalent verified isolation, including alternate routes and existing sessions). Docker Compose stop, Caddy routing, PgBouncer disconnect and password rotation alone are not proof. If infrastructure cannot prove isolation, remain closed. No automatic failover, no new distributed datastore selected. Authority loss requires separate controlled recovery, never infer generation from restored application DB.
Cutover: close admission and quarantine destination; fence source and old writers; capture durable evidence and reconcile unknown outcomes; allocate new generation by compare-and-set in independent authority; restore with no application writer credentials; reconcile Audit/Outbox/operation history; install generation; verify affected owners; explicitly authorize exclusive target; enable only target writer access. No remote check inside local commit substitutes for fencing. Authority availability loss blocks new admission; existing admitted transactions require explicit drain/fence policy.
```mermaid
flowchart TD
 A[Independent PostgreSQL authority] --> B[Recovery session and generation]
 C[Infrastructure fencing evidence] --> D{Cutover gate}
 B --> D
 E[Audit and operation reconciliation] --> D
 D -->|Verified| F[Exclusive target writer]
 D -->|Unknown| G[Closed]
 H[Old writer and source DB] -. fenced .-> G
```
DR acceptance: DR01 restore older generation; DR02 old writer with existing connection; DR03 partitioned source; DR04 authority unavailable; DR05 concurrent recovery sessions; DR06 lost generation allocation response; DR07 unknown old commit; DR08 restore authority from stale backup; DR09 wrong target identity; DR10 crash between authorization and writer enable. Require actual independent hosts and infrastructure evidence for live PASS. No implementation or deployment change, no approved topology assumed. B02/B06 OPEN.

## 6.2.4.3.308 — Generation allocation fixture
Verified de63a38ebbe582067235dd289269d832fec6011b: technical run 51611082236 job 159523216704 seven recovery gate self-tests PASS; FR 51611082301 and Markdown 51611082341 success.
Added isolated sql/z02-recovery-authority-proposal.sql and inventory (70 baseline +10 proposals), test-z02-recovery-authority.py and CI step. Authority singleton row lock serializes allocation; session ID binds expected generation and target; replay returns original generation even after abort (historical result, not admission); CAS rejects stale expected generation; partial unique index limits quarantined sessions to one. RA01 allocation, RA02 replay, RA03 conflicting binding, RA04 stale CAS, RA05 second session rejected without generation advance, RA06 abort and next allocation with historical replay. Rollback check. New CI not yet verified.
```mermaid
flowchart LR
 Request --> AuthorityLock --> ExistingSession
 ExistingSession -->|same binding| HistoricalGeneration
 ExistingSession -->|new| CAS --> QuarantinedSession
 CAS -->|mismatch| Reject
```
No OPEN state, independent host deployment, actual fencing, protected abort API, immutable history or restricted write boundary. Tests sequential; concurrency and lost response transport not tested. Next concurrent allocation, guarded abort and evidence binding. B02/B06 OPEN; 45 local checks and 22 model self-tests confirmed on prior revision; 0/9 blockers closed.

## 6.2.4.3.309 — Recovery session protection
Prior 63b5ff17 technical run 51611823011 in progress at check; FR 51611823002 and Markdown 51611822953 success. RA01–06 not yet confirmed.
Added session trigger retaining history and immutable bindings, QUARANTINED to ABORTED only; abort_fixture locks authority then session, validates target and allocated generation, idempotent abort; PUBLIC execution revoked. RA07 bound abort/replay, RA08 delete/reopen rejection. Added independent-connection RA-CC01 conflicting allocation, CC02 same-session replay, CC03 first rollback, observed blocking and final generation/session checks; CI wired.
```mermaid
stateDiagram-v2
 [*] --> QUARANTINED
 QUARANTINED --> ABORTED: bound abort
 ABORTED --> ABORTED: replay
```
No OPEN state. Owner-only fixture, direct authority updates and privileged bypass remain possible; no external deployment or fencing proof. New CI pending. Next confirm runs, restrict authority writes and bind recovery evidence. B02/B06 OPEN.

## 6.2.4.3.310 — Authority write boundary and synthetic evidence binding
Verified c91a3bc0c73334bd6dcde69a481f3b35537e6d01 technical run 51612027849 job 159526400604: RA01–08, RA-CC01–03 and rollback PASS. FR 51612027840 and Markdown 51612027923 success. 56 local PostgreSQL checks plus 22 model self-tests = 78 confirmed on that revision.
Added authority update/delete guard (increment exactly one with matching quarantined session), SECURITY DEFINER allocation/abort with fixed search_path, synthetic_evidence table and bound fixture function. Evidence binding requires current generation, matching session/target, QUARANTINED state and digest shape; exact replay returns MODEL_BOUND, conflicting digest rejects. All three functions revoked from PUBLIC; test role explicitly granted only schema usage and function execution. WB01 authority rollback/jump/delete denied; WB02 direct table writes denied; WB03 digest replay/conflict; WB04 wrong generation/target/old session; WB05 abort blocks evidence and next generation allocates. Existing CI runs new cases.
```mermaid
flowchart LR
 RestrictedRole --> BoundFunction --> AuthorityLock --> SessionLock --> SyntheticEvidence
 SyntheticEvidence --> MODEL_BOUND
 MODEL_BOUND --> AdmissionClosed
```
No OPEN state or real authorization. Digest is not recomputed or verified, no signatures, no distinct allocation/abort/evidence roles yet, no privileged owner/TRUNCATE protection, no independent deployed authority or infrastructure fencing. New CI unverified. Next separate duties and authenticated evidence design, cutover state machine without live admission, then infrastructure verification. B02/B06 OPEN.

## 6.2.4.3.311–312 — Separation of duties and authenticated evidence model
Verified 40e2f6c2b05fb9b3608f56373e49848c41f9ccf4 technical run 51612285503 job 159527268902: RA-WB01–05 and rollback PASS; FR 51612285532 and Markdown 51612285461 success. 61 PostgreSQL checks +22 self-tests =83 confirmed.
RA-SOD01 tests all six cross-role denied calls, RA-SOD02 positive evidence/abort/allocation with distinct NOLOGIN roles. Existing combined test role remains for earlier tests; no production role provisioning.
Added z02-recovery-evidence-binding.py: synthetic HMAC-SHA256 model binds version, session, generation, target, check, issuer, artifact digest and source. Three example owner mappings (infrastructure, audit, access management), seven self-tests for valid, tamper, wrong key, context replay, wrong issuer, live claim, missing fields. CI wired. Test keys public and synthetic, no production cryptography decision, no artifact content verification, no freshness/revocation or integration with SQL evidence function.
Proposed cutover states CLOSED -> QUARANTINED -> RECONCILED -> AUTHORIZED -> OPEN, with explicit independent authorization and verified exclusive writer enable; uncertainty returns CLOSED. This is conceptual, not implemented. Authorization must bind complete evidence manifest, generation, target and recovery session; separate infrastructure fencing and owner attestations, trusted issuer registry and key lifecycle required. Never authorize based on model evidence.
```mermaid
flowchart LR
 Allocator --> QuarantinedSession
 EvidenceOwners --> EvidenceVerifier
 QuarantinedSession --> EvidenceVerifier
 EvidenceVerifier --> IndependentAuthorizer
 IndependentAuthorizer --> InfrastructureGate
 InfrastructureGate --> ExclusiveWriter
```
New CI pending. B02/B06 OPEN. Next full owner evidence matrix, cutover executable model and reconciliation. No production changes.

## 6.2.4.3.313 — Recovery reconciliation and cutover model
Verified 371a39a99a5a4696f3fcb94dc637f56615494580: technical run 51612579734 job 159528257768 RA-SOD01–02 and seven authenticated evidence self-tests PASS; FR 51612579729 and Markdown 51612579746 success. 63 local PostgreSQL checks +29 self-tests =92 confirmed.
Added z02-cutover-model.py with nine required synthetic assertions: source fenced, target quarantined, current generation, audit, operations, identity, tenant, invitation and outbox reconciliation. Owner labels are preliminary; event transport is not sole authority for producer outbox, invitation reconciliation also requires Workforce proof and Counterparty facts. Complete exact manifest, bound session/generation/target, independent authorizer label and digest; MODEL_RECONCILED and MODEL_AUTHORIZED only. No OPEN path; enable always closes. Eight self-tests: complete, missing each, extra, unknown each, wrong context, wrong approver, wrong digest, no reopen. CI wired, pending. No authentication integration with previous HMAC model; records and actor labels synthetic, no durable state or actual reconciliation.
Reconciliation policy: COMMITTED requires authoritative durable business fact and corresponding outbox identity; NO_EFFECT requires authoritative terminal outcome; unknown/missing/conflicting evidence quarantines operation, never infer from absent restored rows. Preserve historical audit and operation IDs, no reissue until resolved. For each owner compare recovery generation, source/target identity, restored checkpoint, durable outcome and evidence digest; owner-specific high-water marks not yet implemented.
```mermaid
flowchart TD
 A[Quarantined target] --> B[Exact owner evidence manifest]
 B --> C{Complete and consistent?}
 C -->|No| D[Closed]
 C -->|Yes| E[MODEL_RECONCILED]
 E --> F[Independent model approval]
 F --> G[MODEL_AUTHORIZED]
 G --> D
```
Next B01/B02 distributed predicate protection: separate controlled loss from exogenous loss; no strict activation for unprotected predicates. B02/B06 OPEN; 0/24 live integration, 0/10 live DR, 0/9 blockers closed.


## Граница действующего проекта активации
Новая выдача использует отдельную activation operation и общий directed pair guard. PENDING_AUDIT — проекция зарезервированного Grant ID; NO_EFFECT сохраняет историю операции без Grant. Неизвестный исход сохраняет резерв. Для COMMITTED необходима доказуемая защита всех FR-026 условий до точки commit; повторное чтение, ACK или TTL не заменяют её. При конечном сроке договора неизвестность календарной границы или невозможность доказать commit до утраты основания блокирует активацию. Завершение договора после действительной активации само по себе не отзывает Grant. Не вводится новое основание выдачи или ослабление FR-026.

## Актуализация 24.12.2026 — AP-01

Исторические предложения о защите SIGNED и календарном commit для хозяйственного договора заменены решением FR-026/ADR-031: достоверный факт заключения (SIGNED или COMPLETED) достаточен. B02-T09 проверяет успешную выдачу после завершения выбранного договора при сохранении прочих условий; утрата достоверности требует отказа и сверки. Остальные динамические основания и доказательство сериализации остаются OPEN. Тесты не выполнены.
