# 06.31. Матрица технической трассировки FR к компонентам и испытаниям

- **Назначение:** связать функциональные требования этапа 0 с владельцами технической реализации и существующими проверками.
- **Статус:** группировка FR и владельцев дополнена пооперационной трассировкой FR/AC и диапазонов тестов в спецификациях 06.S01–06.S12. Остаток: точные поля DTO/сущностей, event producer/consumer и ссылки на исполняемые тесты/результаты.
- **Источник функционального смысла:** карточки FR-001–FR-062. Настоящий документ не переопределяет FR.

| Группа FR | Функциональная область | Владелец реализации | Основные технические артефакты | Проверки |
|---|---|---|---|---|
| FR-001–004 | Глобальная идентичность и сопоставление организаций | Organization | 11-organization-service.md; 13-domain-entity-contracts.md; organization OpenAPI; Organization DDL | ORG-01–08 |
| FR-005–017 | Сотрудники, пользователи, должности, роли и учётные записи | Workforce & Identity Link; Access Management | 14-workforce-identity-link-service.md; 17-core-services-data-model.md; Workforce/Access OpenAPI; DDL | WFL-01–10; ACM-01–03, ACM-13–ACM-23 |
| FR-018–020 | Договор присоединения и активация участия | Participation & Accession; Tenant Lifecycle | 12-participation-accession-service.md; 17-core-services-data-model.md; Participation/Tenant OpenAPI; DDL | ACC-01–21; TEN-01–09 |
| FR-021–025 | Создание, настройка, состояние и тип тенанта | Tenant Lifecycle | 13-tenant-lifecycle-service.md; 17-core-services-data-model.md; Tenant OpenAPI/DDL | TEN-01–09 |
| FR-026–028 | Предоставление, контроль и отзыв клиентского доступа | Access Management | 15-access-management-service.md; 10-authorization-and-access-matrix.md; Access OpenAPI/DDL; ADR-036/131 | ACM-04–12, ACM-13–ACM-23; OP-11 (запрет доступа ко всей истории после отзыва) |
| FR-029–031 | Настройки, независимый аудит и общие справочники | Владельцы соответствующих функций; Independent Audit | 22-independent-audit-service.md; 27-permission-catalog-proposal.md; 16-nfr-verification-matrix.md | AUD-01–08; минимальный состав справочников по 06.28 |
| FR-032–034, FR-062 | Локальные контрагенты и глобальная связь | Counterparty; Organization | 16-counterparty-service.md; 13-domain-entity-contracts.md; Counterparty OpenAPI/DDL; решения 06.28 | CP-01–14 |
| FR-035–042 | Исполнение процессов, формы, запуск, задачи, предметные действия, изоляция; FR-036 условные переходы отложены за пределы прототипа | Workflow & Approval; Workspace; Contract | 19-workflow-approval-service.md; 29-workflow-execution-specification.md; 20-workspace-service.md; 17-contract-service.md; Workflow/Workspace/Contract OpenAPI and DDL | WF-01–17; WS-01–07; FR-036/AC-36 не является gate прототипа |
| FR-043–046 | Карточка договора и жизненный цикл | Contract | 17-contract-service.md; 13/14/20 docs; Contract OpenAPI/DDL | CON-01–09, CON-12–CON-32 |
| FR-047 | Регистрация учётной карточки документа | Document Registry; Contract coordinator | 18-document-registry-service.md; 17-contract-service.md; Document Registry/Contract OpenAPI and DDL | DOC-01–DOC-104 |
| FR-048 | Ручной ввод внутреннего номера договора | Contract Service; Participation & Accession Service | 17-contract-service.md; 12-participation-accession-service.md; Contract/Participation OpenAPI | CON-01, CON-10–CON-30, ACC-08–ACC-21 |
| FR-049 | Регистрация внешнего юридического номера | Document Registry | 18-document-registry-service.md; Document Registry OpenAPI/DDL; 24 remaining service test cases | DOC-04–DOC-06, DOC-34–DOC-41, DOC-49–DOC-50, DOC-98–DOC-104 |
| FR-050–051 | Независимые маршруты и решения сторон | Workflow & Approval; Contract | 19-workflow-approval-service.md; 29-workflow-execution-specification.md; 17-contract-service.md; Workflow/Contract OpenAPI and DDL | WF-01–17; CON-05–07 |
| FR-052–055 | Стартовая страница, очередь, исполнение и контекст задач | Workspace; Workflow | 20-workspace-service.md; 19-workflow-approval-service.md; 30-ui-form-and-state-specification.md; Workspace/Workflow OpenAPI and DDL | WS-01–07 |
| FR-056–057 | Внутренние и межорганизационные чаты | Communication; Access Management | 21-communication-service.md; 15-access-management-service.md; 25-event-catalog-and-schemas.md; Communication OpenAPI and DDL | COM-01–09 |
| FR-058–061 | Пользовательские уведомления и повторная доставка | Communication; Independent Audit | 21-communication-service.md; 22-independent-audit-service.md; 25-event-catalog-and-schemas.md; Communication/Audit OpenAPI and DDL | NOT-01–08; AUD-03, AUD-07 |
| FR-062 | Дополнительная связь/поиск локального контрагента | Counterparty; Organization | Counterparty Service specification and API; 06.28 | CP-01–14 |

## 1. Правила использования матрицы

Сквозные проверки всех OpenAPI (синтаксис и ссылки, service identity, корреляция и Actor Context, повтор, обязательные зависимости, согласованность выдачи списков) — API-V01–API-V08 в [06.34](34-api-event-data-verification-plan.md#8-единые-требования-к-http-контрактам). Они дополняют предметные FR/AC тесты. Контрактные проверки событий EVT-V01–EVT-V27 в [06.34](34-api-event-data-verification-plan.md#5-проверки-событий) покрывают версии/формат, ClientGrant, TenantReady, назначения и решения Workflow, уведомления W190/W191/W195, допустимые переходы Contract, все 38 межсервисных payload-контрактов, версии агрегатов, прекращение PENDING/ACTIVE, подтверждённые состояния Account и Tenant.

1. FR остаётся единственным источником функционального объёма и AC.
2. Технические документы конкретизируют способ реализации, не меняя смысл FR.
3. Один предметный объект имеет одного владельца данных; другие сервисы используют API/events и не обращаются к чужой БД.
4. Наличие тест-кейса в таблице не означает, что он автоматизирован или выполнен.
5. Каждый operationId имеет FR/AC и диапазон проверочных сценариев в таблице API соответствующей спецификации; наличие сценария не означает, что тест автоматизирован или выполнен. EventType и producer/consumer связываются отдельно по 06.25/06.34.
6. Замечания, требующие решения Заказчика, остаются открытыми и не закрываются технической интерпретацией.
7. Согласованная базовая матрица ролей фиксируется в 06.27; тесты ACM-13–ACM-23 проверяют её реализацию и специальные объектные ограничения.

## 2. Остаток по трассировке

Для завершения полной трассировки необходимо добавить:
- точные поля request/response DTO и физические/логические поля сущностей для каждого operationId;
- eventType, producer и consumer к каждому межсервисному переходу;
- однозначную связь каждого сценария с исполняемым тестовым методом/файлом;
- результаты запуска предметных contract, security, concurrency и integration/E2E тестов. FR/AC и диапазоны проверочных сценариев для всех 102 operationId уже указаны в API-таблицах соответствующих спецификаций.



## 5. Пооперационная трассировка DTO и HTTP-контрактов

Для всех 102 operationId зафиксированы HTTP-метод/маршрут и request/response schema, определяющие состав полей DTO. Полный перечень полей, типы, required/nullability, enum и ограничения содержатся в соответствующей OpenAPI-схеме; повторное копирование тех же полей в матрицу не создаётся. Обозначение `inline` означает, что схема задана непосредственно в операции; `—` означает, что тело запроса или успешный ответ не предусмотрены; `response:Name` ссылается на общий компонент ответа OpenAPI. Владение предметными полями определяется 06.13, 06.17, 06.20 и 06.26; межсервисные идентификаторы не создают межбазовые FK.

| Сервис | operationId | HTTP-контракт | Request DTO/schema | Success response DTO/schema |
|---|---|---|---|---|
| Organization | `registerOrganizationIdentity` | `POST /api/v1/organizations/identity-registrations` | `IdentityRegistrationRequest` | `OperationAccepted` |
| Organization | `getOrganization` | `GET /api/v1/organizations/{organizationId}` | — | `Organization` |
| Organization | `updateOrganizationLegalDetails` | `PATCH /api/v1/organizations/{organizationId}/legal-details` | `OrganizationLegalDetailsPatch` | `Organization` |
| Organization | `findOrganizationMatchCandidates` | `GET /api/v1/organizations/match-candidates` | — | `OrganizationMatchCandidate` |
| Organization | `recordOrganizationIdentityVerification` | `POST /api/v1/identity-registration-requests/{registrationRequestId}/verifications` | `IdentityVerification` | `IdentityVerification` |
| Organization | `decideOrganizationIdentityMatch` | `POST /api/v1/organizations/identity-match-decisions` | `IdentityMatchDecision` | `IdentityMatchDecisionResult` |
| Participation & Accession | `registerAccessionAgreement` | `POST /api/v1/accession-agreements` | `AccessionAgreementCreate` | `AccessionAgreement` |
| Participation & Accession | `updateAccessionAgreement` | `PATCH /api/v1/accession-agreements/{agreementId}` | — | `AccessionAgreement` |
| Participation & Accession | `getAccessionAgreement` | `GET /api/v1/accession-agreements/{agreementId}` | — | `AccessionAgreement` |
| Participation & Accession | `markAccessionAgreementSigned` | `POST /api/v1/accession-agreements/{agreementId}/mark-signed` | `inline` | `response:Conflict` |
| Participation & Accession | `getAccessionRegistrationReference` | `GET /internal/api/v1/accession-agreements/{agreementId}/registration-reference` | — | `response:Unavailable` |
| Participation & Accession | `activateParticipation` | `POST /api/v1/accession-agreements/{agreementId}/activate-participation` | — | `Participation` |
| Participation & Accession | `terminateAccessionAgreement` | `POST /api/v1/accession-agreements/{agreementId}/terminate` | — | `AccessionAgreement` |
| Participation & Accession | `getOrganizationParticipation` | `GET /api/v1/organizations/{organizationId}/participation` | — | `ParticipationHistory` |
| Tenant Lifecycle | `createOrGetTenant` | `POST /internal/api/v1/tenants` | `TenantCreate` | `Tenant` |
| Tenant Lifecycle | `getTenant` | `GET /internal/api/v1/tenants/{tenantId}` | — | `Tenant` |
| Tenant Lifecycle | `initializeTenant` | `POST /internal/api/v1/tenants/{tenantId}/initialization` | `TenantInitialization` | `Operation` |
| Tenant Lifecycle | `markTenantReady` | `POST /internal/api/v1/tenants/{tenantId}/ready` | — | `Tenant` |
| Tenant Lifecycle | `changeTenantType` | `PATCH /internal/api/v1/tenants/{tenantId}/type` | `inline` | `Tenant` |
| Tenant Lifecycle | `terminateTenant` | `POST /internal/api/v1/tenants/{tenantId}/termination` | — | `Tenant` |
| Tenant Lifecycle | `getTenantPlacements` | `GET /internal/api/v1/tenants/{tenantId}/placements` | — | `Placement` |
| Workforce & Identity Link | `listEmployees` | `GET /api/v1/employees` | — | `response:Conflict` |
| Workforce & Identity Link | `createEmployee` | `POST /api/v1/employees` | — | `response:Conflict` |
| Workforce & Identity Link | `getEmployee` | `GET /api/v1/employees/{employeeId}` | — | `response:Conflict` |
| Workforce & Identity Link | `updateEmployee` | `PATCH /api/v1/employees/{employeeId}` | — | `response:Conflict` |
| Workforce & Identity Link | `listPositions` | `GET /api/v1/positions` | `inline` | `response:Conflict` |
| Workforce & Identity Link | `createPosition` | `POST /api/v1/positions` | `inline` | `response:Conflict` |
| Workforce & Identity Link | `updatePosition` | `PATCH /api/v1/positions/{positionId}` | `inline` | `response:Conflict` |
| Workforce & Identity Link | `startEmployment` | `POST /api/v1/employees/{employeeId}/employments` | `inline` | `response:Conflict` |
| Workforce & Identity Link | `terminateEmployment` | `POST /api/v1/employments/{employmentId}/terminate` | `inline` | `response:Conflict` |
| Workforce & Identity Link | `listUsers` | `GET /api/v1/users` | `inline` | `response:Conflict` |
| Workforce & Identity Link | `createUser` | `POST /api/v1/users` | `inline` | `response:Conflict` |
| Workforce & Identity Link | `getUser` | `GET /api/v1/users/{userId}` | — | `response:NotFound` |
| Workforce & Identity Link | `createOrLinkAccount` | `POST /api/v1/users/{userId}/accounts` | `inline` | `response:Conflict` |
| Workforce & Identity Link | `changeAccountState` | `PUT /api/v1/accounts/{accountReferenceId}/state` | `inline` | `response:Conflict` |
| Workforce & Identity Link | `getAccountOperation` | `GET /api/v1/account-operations/{operationId}` | — | `response:NotFound` |
| Workforce & Identity Link | `resolveUserByExternalIdentity` | `POST /internal/api/v1/identities/resolve` | `inline` | `response:NotFound` |
| Workforce & Identity Link | `getAccountState` | `GET /api/v1/accounts/{accountReferenceId}` | — | `response:NotFound` |
| Workforce & Identity Link | `initiateAccountRecovery` | `POST /api/v1/account-recovery` | `inline` | — |
| Access Management | `listFixedRoles` | `GET /api/v1/roles` | — | `Role` |
| Access Management | `listUserRoleAssignments` | `GET /api/v1/users/{userId}/role-assignments` | `inline` | `RoleAssignment` |
| Access Management | `assignUserRole` | `POST /api/v1/users/{userId}/role-assignments` | `inline` | `RoleAssignment` |
| Access Management | `revokeRoleAssignment` | `POST /api/v1/role-assignments/{assignmentId}/revoke` | — | `RoleAssignment` |
| Access Management | `listRolePermissions` | `GET /api/v1/roles/{roleCode}/permissions` | — | `response:Forbidden` |
| Access Management | `getEffectivePermissions` | `GET /api/v1/users/{userId}/effective-permissions` | — | `response:Forbidden` |
| Access Management | `evaluatePermission` | `POST /internal/api/v1/permissions/evaluate` | `inline` | `response:Forbidden` |
| Access Management | `getRoleAssignment` | `GET /api/v1/role-assignments/{assignmentId}` | — | `response:NotFound` |
| Access Management | `grantClientAccess` | `POST /api/v1/client-grants` | `ClientGrantCreate` | `ClientGrant` |
| Access Management | `getClientGrant` | `GET /api/v1/client-grants/{grantId}` | — | `ClientGrant` |
| Access Management | `beginClientGrantRevocation` | `POST /api/v1/client-grants/{grantId}/revocation` | — | `ClientGrant` |
| Access Management | `acquireOperationPermit` | `POST /internal/api/v1/client-grants/{grantId}/permits` | `OperationPermitRequest` | `OperationPermit` |
| Access Management | `releaseOperationPermit` | `POST /internal/api/v1/operation-permits/{operationId}/release` | — | `OperationPermit` |
| Access Management | `getGrantByPair` | `GET /api/v1/client-grants/by-pair/{executorOrganizationId}/{clientOrganizationId}` | — | `response:NotFound` |
| Access Management | `getGrantHistory` | `GET /api/v1/client-grants/by-pair/{executorOrganizationId}/{clientOrganizationId}/history` | — | `response:Forbidden` |
| Access Management | `getRevocationOperation` | `GET /api/v1/client-grants/{grantId}/revocation-operation` | — | `response:NotFound` |
| Access Management | `listActivePermits` | `GET /internal/api/v1/operation-permits` | — | `response:Forbidden` |
| Access Management | `reconcileOperationPermit` | `POST /internal/api/v1/operation-permits/{operationId}/reconciliation` | `inline` | `response:Conflict` |
| Counterparty | `listLocalCounterparties` | `GET /api/v1/counterparties` | — | `response:Conflict` |
| Counterparty | `createLocalCounterparty` | `POST /api/v1/counterparties` | — | `response:Conflict` |
| Counterparty | `getLocalCounterparty` | `GET /api/v1/counterparties/{counterpartyId}` | — | `response:Conflict` |
| Counterparty | `updateLocalCounterparty` | `PATCH /api/v1/counterparties/{counterpartyId}` | — | `response:Conflict` |
| Counterparty | `listCounterpartyContracts` | `GET /api/v1/counterparties/{counterpartyId}/contracts` | — | `response:NotFound` |
| Counterparty | `listCounterpartyDocuments` | `GET /api/v1/counterparties/{counterpartyId}/documents` | — | `response:NotFound` |
| Counterparty | `linkCounterpartyToOrganization` | `POST /api/v1/counterparties/{counterpartyId}/identity-link` | `inline` | `response:Conflict` |
| Contract | `listContracts` | `GET /api/v1/contracts` | — | `response:Conflict` |
| Contract | `createTransportContract` | `POST /api/v1/contracts` | — | `response:Conflict` |
| Contract | `getContract` | `GET /api/v1/contracts/{contractId}` | — | `response:Conflict` |
| Contract | `updateContractDraft` | `PATCH /api/v1/contracts/{contractId}` | — | `response:Conflict` |
| Contract | `getContractRegistrationReference` | `GET /internal/api/v1/contracts/{contractId}/registration-reference` | — | `response:Unavailable` |
| Contract | `submitContractForApproval` | `POST /api/v1/contracts/{contractId}/submit-for-approval` | — | `response:Conflict` |
| Contract | `applyApprovalResult` | `POST /internal/api/v1/contracts/{contractId}/approval-result` | — | `response:Conflict` |
| Contract | `markContractSigned` | `POST /api/v1/contracts/{contractId}/mark-signed` | `inline` | `response:Conflict` |
| Contract | `completeContract` | `POST /api/v1/contracts/{contractId}/complete` | `inline` | `response:Conflict` |
| Contract | `cancelContract` | `POST /api/v1/contracts/{contractId}/cancel` | `inline` | `response:Conflict` |
| Contract | `getContractHistory` | `GET /api/v1/contracts/{contractId}/history` | — | `response:NotFound` |
| Contract | `registerDocumentForContract` | `POST /api/v1/contracts/{contractId}/document-registration` | `DocumentCardCreate` | `response:Unavailable` |
| Contract | `linkDocumentToContract` | `POST /api/v1/contracts/{contractId}/documents` | `inline` | `response:NotFound` |
| Contract | `listContractDocuments` | `GET /api/v1/contracts/{contractId}/documents` | — | `response:NotFound` |
| Contract | `unlinkDocumentFromContract` | `DELETE /api/v1/contracts/{contractId}/documents/{documentCardId}` | — | — |
| Document Registry | `listDocumentCards` | `GET /api/v1/documents` | — | `response:Unavailable` |
| Document Registry | `createDocumentCard` | `POST /internal/api/v1/documents` | — | `response:Unavailable` |
| Document Registry | `getDocumentCard` | `GET /api/v1/documents/{documentId}` | — | `response:Unavailable` |
| Document Registry | `registerExternalLegalNumber` | `POST /api/v1/external-legal-numbers` | — | `response:Unavailable` |
| Document Registry | `listExternalLegalNumbers` | `GET /api/v1/external-legal-numbers/{registeredObjectType}/{registeredObjectId}` | — | `response:Unavailable` |
| Document Registry | `verifyDocumentCardReference` | `GET /internal/api/v1/documents/{documentId}/reference-check` | — | `response:Unavailable` |
| Workflow & Approval | `startApprovalProcess` | `POST /internal/api/v1/approval-processes` | `inline` | `response:Conflict` |
| Workflow & Approval | `getApprovalProcess` | `GET /api/v1/approval-processes/{processId}` | — | `response:NotFound` |
| Workflow & Approval | `getMyApprovalRoute` | `GET /api/v1/approval-processes/{processId}/my-route` | — | `response:NotFound` |
| Workflow & Approval | `configureApprovalRouteParticipants` | `PUT /api/v1/approval-processes/{processId}/my-route/participants` | `inline` | `response:Unavailable` |
| Workflow & Approval | `submitApprovalDecision` | `POST /api/v1/approval-steps/{stepId}/decisions` | `inline` | `response:Conflict` |
| Workspace | `getPersonalDashboard` | `GET /api/v1/workspace/dashboard` | — | `response:Forbidden` |
| Workspace | `listMyTasks` | `GET /api/v1/workspace/tasks` | — | `response:Forbidden` |
| Workspace | `getTaskContext` | `GET /api/v1/workspace/tasks/{taskId}` | — | `response:NotFound` |
| Communication | `listAvailableChats` | `GET /api/v1/chats` | `inline` | `response:Conflict` |
| Communication | `createChat` | `POST /api/v1/chats` | `inline` | `response:Conflict` |
| Communication | `getChat` | `GET /api/v1/chats/{chatId}` | — | `response:NotFound` |
| Communication | `listChatMessages` | `GET /api/v1/chats/{chatId}/messages` | `inline` | `response:Conflict` |
| Communication | `sendChatMessage` | `POST /api/v1/chats/{chatId}/messages` | `inline` | `response:Conflict` |
| Communication | `listMyNotifications` | `GET /api/v1/notifications` | — | `response:Unauthorized` |
| Communication | `markNotificationRead` | `POST /api/v1/notifications/{notificationId}/read` | — | `response:NotFound` |
| Independent Audit | `acceptAuditEvent` | `POST /internal/api/v1/audit-events` | — | `response:Conflict` |
| Independent Audit | `queryAuditEvents` | `GET /api/v1/audit-events` | — | `response:Forbidden` |

**Контроль полноты:** 102 строки, 12 сервисов. Количество операций по сервисам: Organization: 6; Participation & Accession: 8; Tenant Lifecycle: 7; Workforce & Identity Link: 18; Access Management: 18; Counterparty: 7; Contract: 15; Document Registry: 6; Workflow & Approval: 5; Workspace: 3; Communication: 7; Independent Audit: 2. Изменение OpenAPI требует синхронного обновления этой таблицы и API-V07/API-V08. Таблица фиксирует трассировку до DTO-схем, но не является результатом предметных contract tests и не подтверждает producer/consumer compatibility.

## 3. Уточнение трассировки сервисов S09–S12

| Сервис | Подтверждённые API operationId | События каталога 06.25 | Проверки |
|---|---|---|---|
| Workflow & Approval | startApprovalProcess; configureApprovalRouteParticipants; getApprovalProcess; getMyApprovalRoute; submitApprovalDecision | approval.task-created.v1; approval.decision-recorded.v1; approval.route-completed.v1 | WF-01–WF-17 |
| Workspace | getPersonalDashboard; listMyTasks; getTaskContext | Потребляет approval.task-created.v1, approval.decision-recorded.v1, approval.route-completed.v1 | WS-01–WS-07 |
| Communication | listAvailableChats; createChat; getChat; listChatMessages; sendChatMessage; listMyNotifications; markNotificationRead | chat.message-created.v1; notification.created.v1; notification.delivered.v1; потребляет утверждённые события доступа и процессов | COM-01–COM-09; NOT-01–NOT-08 |
| Independent Audit | acceptAuditEvent; queryAuditEvents | Потребляет аудиторские события producer-сервисов; синхронный ACK возвращается из acceptAuditEvent и не является доменным событием | AUD-01–AUD-08 |

События в таблице — проектный каталог. Все 38 межсервисных событий имеют payload-схемы; наличие схемы не подтверждает прохождение producer/consumer испытаний. Полная совместимость и автоматизированные тесты остаются в gate 06.34.

## 4. Изменения функциональных требований по результатам аудита

Актуальные изменения FR/AC, основания и зависимые материалы ведутся в [реестре изменений раздела 02](../02-functional-requirements/stage-0/06-change-register.md). Матрица сохраняет трассировку к владельцам сервисов и проверкам; наличие сценария не означает, что тест автоматизирован или выполнен.

Для FR-036 условные переходы отложены за пределы прототипа. В 06.29 реализуется фиксированный `CONTRACT_PARTY_APPROVAL_V1` без условных ветвей; FR-035/037–042 и FR-050/051 проверяются в пределах этого маршрута.
