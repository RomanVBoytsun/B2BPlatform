# Z02-B04 — Global identity consistency (proposal, OPEN)

FR-009/014, ADR-127/130/148. Existing workforce-identity-link-draft.sql has a partial unique current Account index and unique issuer/subject, but only within one database. It cannot enforce global uniqueness across B3. No new Person–User cardinality.

![Global identity authority](../03-architecture/images/z02-b04-global-identity.svg)

## Placement alternatives
Reject per-tenant uniqueness alone and email-based Keycloak matching. Propose one authoritative global Workforce identity partition in a dedicated service-owned platform database, subject to explicit placement approval under ADR-127; not shared business storage, not a new service, not a shared writable Central Owner schema. Person identifiers, User, confirmed links, AccountReference, identity operation and affiliation slot belong here; Employee/Employment/Position and contact details remain in B3. Global references are opaque IDs, no cross-DB FK; existing local Person FK requires redesign or explicitly nonauthoritative reference projection. No invitation secrets or personnel details globally. Identity references are still personal data and require restricted access. No automatic migration or merge.

## Account protocol
Resolve confirmed canonical Person before reservation. Ambiguous identity: no account or link, no automatic matching by name/email/phone, including email verification alone. A unique slot per Person serializes creation, linking, replacement and termination; durable operation binds person, purpose, actor scope and request hash. Reserve before external call; pending/unknown occupies slot alongside ACTIVE/BLOCKED. Persist intended external correlation before call; adapter must prove stable unique correlation and lookup in Keycloak (not assumed supported by arbitrary attributes). Prefer disabled creation, then bind exact issuer/subject and enable only under confirmed operation; deny platform authorization until both confirmed. No network under DB lock. Lost response: reconcile exact operation and trusted external identity; no blind second create or email search as proof. If no reliable external uniqueness/reconciliation mechanism exists, stop and require controlled review. Terminal no-effect requires proof of no surviving usable external account and no late creation; TTL never releases slot. BLOCKED stays current. TERMINATED/REPLACED immutable history; new account only after confirmed external disable/revocation and valid grounds, never administrator recovery bypass. Direct IdP changes must be restricted and reconciled; JWT alone not sufficient. Existing confirmed ACTIVE account reuse requires authorized binding; no disclosure of foreign employee details.

## Affiliation
Separate global slot keyed by User (not Person), binds organization, employee and employment IDs and epoch. Reserve before establishing affiliation, confirm authoritative Employment, activate only with valid grounds; deny on loss immediately, retain pending/unknown slot until old affiliation is authoritatively closed. No concurrent active affiliations; no automatic transfer or carryover roles. Local Employment may exist independently. B01 loss semantics and B06 restore lockdown apply. Global outage denies new identity/affiliation operations; protected access fails closed when authority cannot be established. Do not claim atomicity across Keycloak and PostgreSQL.

## Unresolved
Canonical Person proof/duplicate resolution process, physical placement approval, exact Keycloak correlation and out-of-band change control, global slot DDL and migration from local draft, affiliation loss race and recovery evidence. Unique IDs alone cannot prove one real human has one Person. B04 remains OPEN.

## Verification NOT RUN
B04-T01 concurrent same Person across tenants; T02 BLOCKED; T03 terminal history/new grounds; T04 ambiguous identity; T05 lost create response; T06 late external creation; T07 duplicate issuer/subject; T08 concurrent User affiliation; T09 termination and stale session; T10 external block; T11 global outage; T12 stale restore. AC-09/14 and WFL-05–09. No normative ADR/DDL/OpenAPI change.

## Customer agreement — 2026-12-24
Customer stated «все согласовано» following B04, including proposed dedicated global Workforce partition and slots. Approach agreed; canonical identity proof, Keycloak reconciliation, migration and technical evidence remain OPEN. No normative amendment.


Физическое размещение окончательно согласовано: выделенная service-owned БД Workforce в существующем кластере. Условие approval в исходном предложении выполнено; остальные технические вопросы сохраняются.
