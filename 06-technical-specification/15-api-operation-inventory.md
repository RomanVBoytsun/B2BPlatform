# 06.15. Каталог API-операций по функциональным требованиям

[← К техническому заданию](README.md)

## Назначение

Каталог обеспечивает трассировку FR к необходимым операциям. Он не задаёт окончательные URL и DTO; эти элементы должны быть оформлены в OpenAPI по [общему стандарту API](07-api-contract-design.md).

| Сервис | Операции, необходимые по функциональному объёму | FR |
|---|---|---|
| Organization | Register identity; get organization; update legal name/address; search accessible organizations by name or registration details; list match candidates by registration key; confirm match; record verification result | FR-001–004, FR-062 |
| Participation & Accession | Register accession agreement with optional internalNumber; updateAccessionAgreement uses Idempotency-Key + If-Match and is owner-only before signing; markAccessionAgreementSigned requires the number and Idempotency-Key + If-Match; get agreement; provide minimal registration reference (getAccessionRegistrationReference) for external legal number validation; confirm effective date/status; activate participation; terminate participation | FR-018–020, FR-048 |
| Tenant Lifecycle | Create-or-get tenant; get tenant; set initial administrator/readiness; change tenant type; change lifecycle state; get placement; request provisioning | FR-021–025 |
| Workforce & Identity Link | Create/list/get/update employee; search/filter employees; create/rename positions; start/end employment; list/get/create User; create/link external Account through Keycloak; change/get Account state; get Keycloak synchronization operation; resolve validated issuer/subject; protected recovery; confirm Person; establish/end affiliation; validate basis and initial administrator; select current position | FR-005–010, FR-012, FR-014, FR-017 |
| Access Management | List fixed roles/permissions; assign role; revoke role; evaluate permission; grant client access; get grant state; begin revocation; issue permit; release permit; reconcile in-flight operations | FR-013–016, FR-026–028, FR-042 |
| Counterparty | List/search own local cards; create/get/update local fields and 0..N contact persons; link verified global identity; read global details read-only; list linked contracts/documents; consume ClientGrant lifecycle events for read-only ClientFlag projection. Local fields remain private to owner after ClientGrant; one linked card per ownerOrganizationId + OrganizationId | FR-032–034, FR-062, ADR-029/131/132 |
| Contract | List/search with incoming/outgoing scope and filters; create draft with server-derived ownerOrganizationId and optional internalNumber; create DRAFT for previously concluded contracts through registerConcludedContract using the same contract.create permission plus owner scope; mandatory date/number only at markContractSigned; only ownerOrganizationId may set/change internalNumber before SIGNED; updateContractDraft uses Idempotency-Key + If-Match; markContractSigned requires a number and Idempotency-Key + If-Match; provide minimal registration reference (getContractRegistrationReference) for external legal number validation; register DocumentCard for contract (registerDocumentForContract, FR-047); link/unlink existing Document Card; list linked Document Cards; submit for approval; apply confirmed Workflow result; complete; cancel; get history | FR-043–048 |
| Document Registry | Create DocumentCard (Contract coordinates FR-047); get/list/search; register/list party-specific external legal numbers for both supported contract types; verify document-card reference; validate both target parties through owner service reference APIs | FR-045, FR-047, FR-049 |
| Workflow & Approval | OpenAPI operations: startApprovalProcess; configureApprovalRouteParticipants (own route only, before activation); getApprovalProcess; getMyApprovalRoute; submitApprovalDecision. Route closure, result publication to Contract and task publication are internal state transitions/events, not separate public endpoints. | FR-035, FR-037–042, FR-050–051 |
| Workspace | OpenAPI operations: getPersonalDashboard; listMyTasks; getTaskContext. Task projection refresh is event-driven/internal processing, not a separate public endpoint in the current OpenAPI draft. | FR-052–055 |
| Communication | OpenAPI operations: listAvailableChats; createChat; getChat; listChatMessages; sendChatMessage; listMyNotifications; markNotificationRead. Notification creation and retry are event-driven/internal processing, not separate public endpoints in the current OpenAPI draft. | FR-056–061 |
| Independent Audit | OpenAPI operations: acceptAuditEvent; queryAuditEvents. Durable acceptance response is part of acceptAuditEvent; a separate acknowledge endpoint is not defined in the current OpenAPI draft. | FR-030 |

## Обязательные свойства каждой операции

Каждая строка должна быть развёрнута в OpenAPI с:
- method/path/operationId;
- входной и выходной схемой;
- auth, permissions и scope;
- кодами ошибок;
- идемпотентностью и конкурентностью;
- локальной транзакцией и Outbox-событием;
- аудитом;
- позитивным и негативным тестом.

## Ограничения

- Не создавать CRUD, не покрытый FR.
- Не выдавать операции другого сервиса через прямой доступ к его БД.
- Внутренние API provisioning и audit не публиковать через Caddy.
- Операции с клиентским доступом принадлежат Access Management; локальный признак «Клиент» должен оставаться согласованным с ClientGrant и не быть самостоятельным альтернативным механизмом доступа.
- Итоговый статус договора принадлежит Contract Service, а исполнение шагов — Workflow & Approval.

A-04: Document Registry — reserveContractLegalNumbers (PUT internal legal-number-reservations/{operationId}), settleContractLegalNumbers (PUT internal legal-number-reservations/{operationId}/settlement); service-only. Contract creation endpoints return DRAFT; markContractSigned orchestrates reserve/settle.

## Машинный реестр для CI

| Сервис | operationId |
|---|---|
| organization | registerOrganizationIdentity; getOrganization; updateOrganizationLegalDetails; findOrganizationMatchCandidates; recordOrganizationIdentityVerification; decideOrganizationIdentityMatch; searchAccessibleOrganizations; getOrganizationLinkEvidence; initializeOwnerOrganization; getOrganizationProtectedOperationOutcome |
| participation-accession | registerAccessionAgreement; updateAccessionAgreement; getAccessionAgreement; markAccessionAgreementSigned; getAccessionRegistrationReference; activateParticipation; terminateAccessionAgreement; getOrganizationParticipation; validateAccessionRegistrationBasis; getParticipationProtectedOperationOutcome |
| tenant-lifecycle | createOrGetTenant; getTenant; initializeTenant; markTenantReady; changeTenantType; terminateTenant; getTenantPlacements; activateTenant; getTenantReadiness; prepareTenantType; beginRecovery; getRecoveryStatus; recordRecoveryEvidence; authorizeRecoveryResume; checkRecoveryAdmission |
| workforce-identity-link | listEmployees; createEmployee; getEmployee; updateEmployee; listPositions; createPosition; updatePosition; startEmployment; terminateEmployment; listUsers; createUser; getUser; createOrLinkAccount; changeAccountState; getAccountOperation; resolveUserByExternalIdentity; getAccountState; initiateAccountRecovery; confirmEmployeeIdentity; establishUserAffiliation; terminateUserAffiliation; validateUserAffiliation; validateInitialAdministrator; changeCurrentPosition |
| access-management | listFixedRoles; listUserRoleAssignments; assignUserRole; revokeRoleAssignment; listRolePermissions; getEffectivePermissions; evaluatePermission; getRoleAssignment; grantClientAccess; getClientGrant; beginClientGrantRevocation; acquireOperationPermit; releaseOperationPermit; getGrantByPair; getGrantHistory; getRevocationOperation; listActivePermits; reconcileOperationPermit; validateClientAccessRegistrationBasis; getClientGrantActivationOperation; cancelClientGrantActivation; prepareInitialAdministratorAssignment; getInitialAdministratorAssignment; cancelInitialAdministratorAssignment; openEligibilityBasis; closeEligibilityBasis; getEligibilityBasis |
| counterparty | listLocalCounterparties; createLocalCounterparty; getLocalCounterparty; updateLocalCounterparty; listCounterpartyContracts; listCounterpartyDocuments; linkCounterpartyToOrganization; validateIdentitySource |
| contract | listContracts; createTransportContract; registerConcludedContract; getContract; updateContractDraft; getContractRegistrationReference; submitContractForApproval; applyApprovalResult; markContractSigned; completeContract; cancelContract; getContractHistory; registerDocumentForContract; linkDocumentToContract; listContractDocuments; unlinkDocumentFromContract; validateContractRegistrationBasis |
| document-registry | listDocumentCards; createDocumentCard; getDocumentCard; reserveContractLegalNumbers; settleContractLegalNumbers; registerExternalLegalNumber; listExternalLegalNumbers; verifyDocumentCardReference |
| workflow-approval | startApprovalProcess; getApprovalProcess; getMyApprovalRoute; configureApprovalRouteParticipants; submitApprovalDecision |
| workspace | getPersonalDashboard; listMyTasks; getTaskContext |
| communication | listAvailableChats; createChat; getChat; listChatMessages; sendChatMessage; listMyNotifications; markNotificationRead |
| independent-audit | acceptAuditEvent; queryAuditEvents |

**Инвентаризировано: 136 операций.**

## 6.2.3 — фактическая инвентаризация OpenAPI

Снимок main: 12 файлов, 136 объявлений operationId, 136 различных идентификаторов. Подсчёт по строкам operationId со скалярным идентификатором; одноимённые свойства DTO исключены, не заменяет семантическую валидацию YAML.

| Сервис | OpenAPI | Количество | operationId |
|---|---|---:|---|
| organization | [3.1.0](openapi/organization-service.v1.yaml) | 10 | `registerOrganizationIdentity`, `getOrganization`, `updateOrganizationLegalDetails`, `findOrganizationMatchCandidates`, `recordOrganizationIdentityVerification`, `decideOrganizationIdentityMatch`, `searchAccessibleOrganizations`, `getOrganizationLinkEvidence`, `initializeOwnerOrganization`, `getOrganizationProtectedOperationOutcome` |
| participation-accession | [3.1.0](openapi/participation-accession-service.v1.yaml) | 10 | `registerAccessionAgreement`, `updateAccessionAgreement`, `getAccessionAgreement`, `markAccessionAgreementSigned`, `getAccessionRegistrationReference`, `activateParticipation`, `terminateAccessionAgreement`, `getOrganizationParticipation`, `validateAccessionRegistrationBasis`, `getParticipationProtectedOperationOutcome` |
| tenant-lifecycle | [3.1.0](openapi/tenant-lifecycle-service.v1.yaml) | 15 | `createOrGetTenant`, `getTenant`, `initializeTenant`, `markTenantReady`, `changeTenantType`, `terminateTenant`, `getTenantPlacements`, `activateTenant`, `getTenantReadiness`, `prepareTenantType`, `beginRecovery`, `getRecoveryStatus`, `recordRecoveryEvidence`, `authorizeRecoveryResume`, `checkRecoveryAdmission` |
| workforce-identity-link | [3.1.0](openapi/workforce-identity-link-service.v1.yaml) | 24 | `listEmployees`, `createEmployee`, `getEmployee`, `updateEmployee`, `listPositions`, `createPosition`, `updatePosition`, `startEmployment`, `terminateEmployment`, `listUsers`, `createUser`, `getUser`, `createOrLinkAccount`, `changeAccountState`, `getAccountOperation`, `resolveUserByExternalIdentity`, `getAccountState`, `initiateAccountRecovery`, `confirmEmployeeIdentity`, `establishUserAffiliation`, `terminateUserAffiliation`, `validateUserAffiliation`, `validateInitialAdministrator`, `changeCurrentPosition` |
| access-management | [3.1.0](openapi/access-management-service.v1.yaml) | 27 | `listFixedRoles`, `listUserRoleAssignments`, `assignUserRole`, `revokeRoleAssignment`, `listRolePermissions`, `getEffectivePermissions`, `evaluatePermission`, `getRoleAssignment`, `grantClientAccess`, `getClientGrant`, `beginClientGrantRevocation`, `acquireOperationPermit`, `releaseOperationPermit`, `getGrantByPair`, `getGrantHistory`, `getRevocationOperation`, `listActivePermits`, `reconcileOperationPermit`, `validateClientAccessRegistrationBasis`, `getClientGrantActivationOperation`, `cancelClientGrantActivation`, `prepareInitialAdministratorAssignment`, `getInitialAdministratorAssignment`, `cancelInitialAdministratorAssignment`, `openEligibilityBasis`, `closeEligibilityBasis`, `getEligibilityBasis` |
| counterparty | [3.1.0](openapi/counterparty-service.v1.yaml) | 8 | `listLocalCounterparties`, `createLocalCounterparty`, `getLocalCounterparty`, `updateLocalCounterparty`, `listCounterpartyContracts`, `listCounterpartyDocuments`, `linkCounterpartyToOrganization`, `validateIdentitySource` |
| contract | [3.1.0](openapi/contract-service.v1.yaml) | 17 | `listContracts`, `createTransportContract`, `registerConcludedContract`, `getContract`, `updateContractDraft`, `getContractRegistrationReference`, `submitContractForApproval`, `applyApprovalResult`, `markContractSigned`, `completeContract`, `cancelContract`, `getContractHistory`, `registerDocumentForContract`, `linkDocumentToContract`, `listContractDocuments`, `unlinkDocumentFromContract`, `validateContractRegistrationBasis` |
| document-registry | [3.1.0](openapi/document-registry-service.v1.yaml) | 8 | `listDocumentCards`, `createDocumentCard`, `getDocumentCard`, `reserveContractLegalNumbers`, `settleContractLegalNumbers`, `registerExternalLegalNumber`, `listExternalLegalNumbers`, `verifyDocumentCardReference` |
| workflow-approval | [3.1.0](openapi/workflow-approval-service.v1.yaml) | 5 | `startApprovalProcess`, `getApprovalProcess`, `getMyApprovalRoute`, `configureApprovalRouteParticipants`, `submitApprovalDecision` |
| workspace | [3.1.0](openapi/workspace-service.v1.yaml) | 3 | `getPersonalDashboard`, `listMyTasks`, `getTaskContext` |
| communication | [3.1.0](openapi/communication-service.v1.yaml) | 7 | `listAvailableChats`, `createChat`, `getChat`, `listChatMessages`, `sendChatMessage`, `listMyNotifications`, `markNotificationRead` |
| independent-audit | [3.1.0](openapi/independent-audit-service.v1.yaml) | 2 | `acceptAuditEvent`, `queryAuditEvents` |

### Открытые проверки

- FR-056/057: управление составом чата — проверить наличие команд добавления/исключения и полномочий, не подменять созданием нового чата.
- FR-062: поиск по наименованию и регистрационным сведениям в разрешённой области — проверить параметры и отличие от административного сопоставления.
- FR-030/061 и ADR-148: проверить enum, payload, DDL и аудит чтения; не считать структурную валидность доказательством покрытия.
- ADR-145–147: проверить разделение создания DRAFT и фиксации SIGNED, обязательность номера, юридическую дату, reserve/settle.
- ADR-131–133: проверить service-only операции, scope, ошибки, заголовки, идемпотентность, конкурентность и отказные сценарии.

Этот снимок фиксирует наличие объявлений, а не полноту FR или исполнение API. Машинные контракты на данном шаге не изменены.

6.2.3.1: Organization — добавлен проект searchAccessibleOrganizations (FR-062); административное сопоставление остаётся отдельной операцией FR-003. Требуются проверка разрешений, DTO mapping, AC-62 и синхронизация остальных таблиц трассировки. Counterparty проверяется отдельно.
