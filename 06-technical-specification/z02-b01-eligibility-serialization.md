# Z02-B01 — Eligibility serialization (approach agreed, technical closure OPEN)

ADR-148 requires eligible affiliation, email confirmation and audit before initial assignment; loss of grounds must deny protected operations. ADR-131 applies to existing ClientGrant, not initial assignment. No distributed ACID or new service.

![Ordering](../03-architecture/images/z02-b01-eligibility.svg)

## Alternatives
A: repeat remote reads/version checks — reject: loss can commit between read and assignment.
B: durable owner guard with close-admission, cancel-or-resolve and drain — preferred for review, conditional on semantics below.
C: relocate all authority to one database — reject for current boundaries; requires architecture change.

## Proposed B
Workforce owns eligibility guard keyed by confirmed subject/target affiliation, monotonic epoch and durable holds keyed by assignment operation. Acquire under local guard only if current Account/Employment/affiliation eligible; bind operation, reservation, target, subject, epoch and request hash. No bearer permit, no expiry-based release. Tenant Lifecycle owns reservation and pair fencing; Access Management owns assignment outcome. All commands authenticated and idempotent. No network under local lock.

On loss request, Workforce atomically closes admission and records durable intent; protected new operations must deny immediately through authoritative Workforce checks (including existing sessions). Revoke sessions independently; no waiting for role resolution to deny access. Resolve each outstanding hold through Access Management's same target guard as final assignment. If cancellation wins, persist terminal no-effect even before prepare; if commit wins, preserve historical role and deny use. Unknown retains hold and closed admission. Finalize loss and release hold only on durable terminal result. Never reopen old epoch. Multiple loss requests coalesce or serialize; no independent reopen. Do not wait for ACK to impose restriction.

Critical limitation: this orders *finalized* eligibility loss versus role commit, not loss request versus role commit. A role can commit after admission closes but before cancellation wins; it must be unusable, and historical bootstrap may be consumed. If requirements prohibit even historical assignment after loss request or require immediate terminal Employment/Account transition, B is insufficient. The customer agreed to the historical-role tradeoff; mandatory termination timing remains unresolved. do not silently delay mandatory termination. External Keycloak block or out-of-band loss cannot be serialized by a Workforce guard alone. B04/B05/B06 dependencies remain.

Invitation acceptance is a separate effect: use distinct hold purpose and authoritative Tenant Lifecycle acceptance outcome; cancellation tombstone at that owner must serialize with acceptance. Do not reuse assignment hold or infer eligibility from consumed link. Expiry and email proof authority remain B07.

## Race table
| Ordering | Expected outcome |
|---|---|
| close before acquire | deny hold |
| cancel before prepare/commit | terminal no-effect, no role |
| commit before cancel | preserve historical role; deny protected use after close |
| close then commit then cancel | same historical effect; customer-agreed tradeoff |
| timeout/partition | closed admission, retain hold, reconcile original operation |
| restore stale guard | lockdown per B06 |

## Verification
Extend IT-05–09: independent sessions and barriers for each ordering, duplicate commands, lost response, late ACK, direct Keycloak block, concurrent loss, restore. Assert authoritative role/fact/outcome, no new protected access after close, no false no-effect. NOT RUN. Loss-request versus historical-commit tradeoff is agreed; mandatory termination timing and enforcement across protected entry points remain open.

## Customer agreement — 2026-12-24
Customer stated «все согласовано» after presentation of B01 including the close-before-commit race and historical bootstrap consequence. Record agreement with proposed approach and disclosed tradeoff, not evidence of implementation or amendment of ADR-148. Mandatory termination timing, external Keycloak loss, enforcement and B04/B05/B06 dependencies still require technical reconciliation. B01 remains technically OPEN; tests NOT RUN.

## Уточнение AP-03 (24.12.2026)

ET-01–ET-08 определяют целевую архитектуру: закрытие организационного допуска предшествует прекращению Employment либо атомарно с ним; незавершённое назначение не задерживает обязательное прекращение. Исторический commit роли допустим в ранее согласованных границах, но не возвращает допуск. Независимое состояние Keycloak проверяется при новом защищённом пользовательском допуске; неизвестность запрещает допуск. Мгновенное обнаружение не гарантируется. Прежние открытые вопросы реализации остаются техническими задачами, испытания NOT RUN.
