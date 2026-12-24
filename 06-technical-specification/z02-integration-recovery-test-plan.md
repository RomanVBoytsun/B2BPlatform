# Z-02 — Integration, Concurrency & Recovery Test Plan (proposal)

Status: NOT RUN. Supplements 06.19 TEN-Z02-01–08 and 06.34; does not replace AC-22/26/27/29/30. Existing baseline validation in 06.34 does not cover Z-02 proposals.

## Fixture and harness
Synthetic organizations A/B (executors), C (client), D (unrelated); two candidates, separate B3 placements, SIGNED contracts A→C/B→C, authorized and unauthorized actors. Independent Audit and Keycloak test instances. Use actual PostgreSQL transactions and separate connections, controlled clock and transport fault injection; no production data. Record fixture version, commit, schema versions, seed, operation IDs, authoritative outcomes and redacted evidence. Use barriers at durable commits, not sleeps. Test both orderings and duplicate/reordered deliveries. No new normative service.

![Fault injection](../03-architecture/images/z02-integration-recovery.svg)

## Scenarios
All rows NOT RUN; blocked means the proposed contract must be agreed before executable acceptance criteria can be finalized.

| ID | Baseline | Injection / action | Oracle |
|---|---|---|---|
| Z02-IT-01 | TEN-Z02-01 | unauthorized actor and D card ID | no mutation or disclosure |
| Z02-IT-02 | TEN-Z02-02 | GET scanner, invalid email, expired token | no acceptance/reserve |
| Z02-IT-03 | TEN-Z02-03 | A/B accept concurrently at reservation barrier | unique sequence; one live reserve; one initial role after ACK |
| Z02-IT-04 | TEN-Z02-03 | lose response after reserve commit | same operation result, no second reserve |
| Z02-IT-05 | TEN-Z02-04 | fence before prepare delivery | durable no-effect; delayed prepare cannot assign |
| Z02-IT-06 | TEN-Z02-04 | cancel after ACK before final commit | no role if cancellation wins |
| Z02-IT-07 | TEN-Z02-04 | final commit before cancel | historical role preserved; B pair unaffected |
| Z02-IT-08 | TEN-Z02-08 | duplicate/wrong/delayed ACK | no premature or duplicate activation |
| Z02-IT-09 | TEN-Z02-07 | revoke Employment/Account at final check barrier | no unauthorized assignment; BLOCKED pending remote serialization semantics |
| Z02-IT-10 | TEN-Z02-05 | existing or blocked administrator | no second bootstrap; neutral response |
| Z02-IT-11 | TEN-Z02-06 | setting change and calendar/DST boundaries | existing expiry unchanged; BLOCKED exact DST rule |
| Z02-IT-12 | TEN-Z02-03 | Keycloak success then lost response | no duplicate Account; BLOCKED authoritative uniqueness/reconciliation contract |
| Z02-IT-13 | TEN-Z02-08 | missing placement or wrong database owner | no READY or new grant |
| Z02-IT-14 | TEN-Z02-08 | contract ends before grant ACK | no ACTIVE grant; BLOCKED remote serialization |
| Z02-IT-15 | TEN-Z02-08 | first CLIENT without active incoming grant | no circular wait or early access; BLOCKED activation ordering |
| Z02-IT-16 | TEN-Z02-08 | inspect logs/outbox/audit with synthetic secret marker | no raw secret, no unauthorized PII |
| Z02-IT-17 | TEN-Z02-04 | duplicate idempotency key with different payload | conflict, no second effect |
| Z02-IT-18 | TEN-Z02-07 | restore pre-bootstrap Access Management DB | protected operations blocked until authoritative history reconciled; no second bootstrap |
| Z02-IT-19 | TEN-Z02-04 | restore pre-fence coordination DB | no stale invitation resurrection; unknown outcome remains blocked |
| Z02-IT-20 | TEN-Z02-02 | restore pre-consumption Workforce DB | consumed link not usable; block until reconciliation |
| Z02-IT-21 | TEN-Z02-08 | audit unavailable or incomplete after restore | no assumption of no effect; remain blocked |
| Z02-IT-22 | TEN-Z02-08 | restore one B3 placement | verify pair, schema, owner, grants and neighboring data unchanged |
| Z02-IT-23 | TEN-Z02-03 | final refusal then next eligible candidate | release only on authoritative no-effect; original link not reusable |
| Z02-IT-24 | TEN-Z02-07 | stage-0 admin recovery request | no replacement/recovery bypass; preserve independent rights |

## Deterministic race schedule
A: prepare → durable ACK → pause before final local commit.
B: cancel same reservation under same target guard → durable prohibition → release A.
Expected A cannot commit role. Reverse order: A commits role/fact/outcome/outbox before B; B observes COMMITTED, no automatic revoke. Unknown network result is not proof of cancellation. Test with two independent DB sessions; inspect authoritative rows and emitted events. This is a proposed local protocol, not proof of remote eligibility serialization.

## DR sequence
Follow ADR-138: block affected operations, preserve current evidence, restore cluster in isolated instance, export/import selected DB, validate catalog/rights/migrations, reconcile outbox/inbox/permits/reserves/critical history against owners and independent audit. Keycloak separate. Never infer absence from incomplete audit. Do not silently rewrite history or automatically replay confirmed effects. Resume only after documented reconciliation; otherwise remain blocked. Exact recovery fencing and completeness proof unresolved. No invented RPO/RTO thresholds; measure actual duration.

## Evidence and gates
Contract validation of proposals, real SQL constraints, transaction races, producer/consumer compatibility, E2E and DR evidence are separate gates. PASS only with observed authoritative oracle and reproducible evidence; FAIL on violated invariant; BLOCKED on unresolved design/environment; NOT RUN otherwise. Zero unauthorized effects is an invariant, not a measured result. No test execution or CI integration in this change. No approval or design freeze.
