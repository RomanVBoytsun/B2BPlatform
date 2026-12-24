# 06.31. Матрица технической трассировки FR к компонентам и испытаниям

- **Назначение:** связать функциональные требования этапа 0 с владельцами технической реализации и существующими проверками.
- **Статус:** все 105 operationId связаны с HTTP-методом/маршрутом и request/response DTO-схемами; все 41 eventType связаны с producer/consumer и payload-схемой либо отмечены как внутренние. Остаток: привязка DTO-полей к физическим колонкам/ограничениям конкретных DDL, ссылки на исполняемые тестовые методы и фактические результаты.
- **Источник функционального смысла:** карточки FR-001–FR-062. Настоящий документ не переопределяет FR.

| Группа FR | Функциональная область | Владелец реализации | Основные технические артефакты | Проверки |
|---|---|---|---|---|
| FR-001–004 | Глобальная идентичность и сопоставление организаций | Organization | 11-organization-service.md; 13-domain-entity-contracts.md; organization OpenAPI; Organization DDL | ORG-01–08 |
| FR-005–017 | Сотрудники, пользователи, должности, роли и учётные записи | Workforce & Identity Link; Access Management | 14-workforce-identity-link-service.md; 17-core-services-data-model.md; Workforce/Access OpenAPI; DDL | WFL-01–10; ACM-01–03, ACM-13–ACM-23 |
| FR-018–020 | Договор присоединения и активация участия | Participation & Accession; Tenant Lifecycle | 12-participation-accession-service.md; 17-core-services-data-model.md; Participation/Tenant OpenAPI; DDL | ACC-01–21; TEN-01–09 |
| FR-021–025 | Создание, настройка, состояние и тип тенанта | Tenant Lifecycle | 13-tenant-lifecycle-service.md; 17-core-services-data-model.md; Tenant OpenAPI/DDL | TEN-01–09 |
| FR-026–028 | Предоставление, контроль и отзыв клиентского доступа | Access Management | 15-access-management-service.md; 10-authorization-and-access-matrix.md; Access OpenAPI/DDL; ADR-036/131 | ACM-04–12, ACM-13–ACM-23; OP-11 (запрет доступа ко всей истории после отзыва) |
| FR-029–031 | FR-029: единственная настройка срока приглашения W091 и W093 — этап 0; W838 и W092 относятся к этапу 2; FR-030: независимый аудит; FR-031: фиксированные общие справочные значения | Independent Audit и сервисы-владельцы справочников; FR-029: только настройка срока приглашения и изоляция | 22-independent-audit-service.md; 27-permission-catalog-proposal.md; 28-q003-q010-proposals.md; FR-029 | AUD-01–08; фиксированные справочные значения по 06.28; проверка единственной настройки срока приглашения и отсутствия иных пользовательских API/экранов настроек |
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
5. Каждый operationId имеет FR/AC, HTTP-метод/маршрут и request/response DTO schema в разделе 5 настоящей матрицы; наличие контракта не означает, что тест автоматизирован или выполнен. Каждый eventType, producer, consumer и payload schema сопоставлены в разделе 4 по каталогу 06.25; наличие схемы не подтверждает совместимость producer/consumer.
6. Замечания, требующие решения Заказчика, остаются открытыми и не закрываются технической интерпретацией.
7. Согласованная базовая матрица ролей фиксируется в 06.27; тесты ACM-13–ACM-23 проверяют её реализацию и специальные объектные ограничения.

## 2. Статус трассировки и границы проверки

Полевая и физическая трассировка DTO → логические атрибуты → таблицы/колонки/ограничения/индексы приведена в [06.35](35-dto-physical-model-mapping.md). Для 105 operationId зафиксированы HTTP-маршруты и request/response schemas в разделе 4; для 41 eventType — producer/consumer/payload schema в разделе 3.

Тестовые сценарии FR/AC и EVT-V имеют идентификаторы и ожидаемые результаты в 06.24, 06.34 и соответствующих сервисных спецификациях. Привязка к исполняемым тестовым методам/файлам возможна после создания исходного кода; она не является отсутствующим требованием ТЗ. Фактические contract, security, concurrency, integration/E2E результаты фиксируются после реализации и не заявляются до выполнения.

## 3. Пооперационная трассировка событий producer/consumer

Каталог 06.25 является нормативным источником eventType, producer и consumer. Таблица ниже фиксирует трассировку каждого из 41 событий к payload-схеме. Для 38 межсервисных событий схема обязательна. Три внутренних события не имеют отдельного межсервисного payload-контракта и не должны трактоваться как внешние события интеграции. Наличие ссылки на схему не означает прохождения проверки реального payload или producer/consumer compatibility; это выполняется по EVT-V01–EVT-V27 в 06.34 после появления исполняемых producer/consumer.

| EventType | Producer | Consumer | Payload schema |
|---|---|---|---|
| `organization.identity-registered.v1` | Organization | Participation, Tenant Lifecycle, Counterparty | [organization-identity-registered-v1.schema.json](schemas/organization-identity-registered-v1.schema.json) |
| `organization.details-changed.v1` | Organization | Counterparty | [organization-details-changed-v1.schema.json](schemas/organization-details-changed-v1.schema.json) |
| `organization.identity-match-confirmed.v1` | Organization | Counterparty | [organization-identity-match-confirmed-v1.schema.json](schemas/organization-identity-match-confirmed-v1.schema.json) |
| `organization.verification-recorded.v1` | Organization | Participation | [organization-verification-recorded-v1.schema.json](schemas/organization-verification-recorded-v1.schema.json) |
| `accession.agreement-registered.v1` | Participation | Tenant Lifecycle | [accession-agreement-registered-v1.schema.json](schemas/accession-agreement-registered-v1.schema.json) |
| `accession.agreement-signed.v1` | Participation | Independent Audit | [accession-agreement-signed-v1.schema.json](schemas/accession-agreement-signed-v1.schema.json) |
| `participation.activated.v1` | Participation | Tenant Lifecycle, Access Management, Communication | [participation-activated-v1.schema.json](schemas/participation-activated-v1.schema.json) |
| `participation.terminated.v1` | Participation | Tenant Lifecycle, Access Management, Communication | [participation-terminated-v1.schema.json](schemas/participation-terminated-v1.schema.json) |
| `tenant.created.v1` | Tenant Lifecycle | Tenant Lifecycle (внутреннее) | Внутреннее событие без отдельной payload-схемы |
| `tenant.provisioning-started.v1` | Tenant Lifecycle | Internal Provisioner | [tenant-provisioning-started-v1.schema.json](schemas/tenant-provisioning-started-v1.schema.json) |
| `tenant.ready.v1` | Tenant Lifecycle | Participation, Workforce | [tenant-ready-v1.schema.json](schemas/tenant-ready-v1.schema.json) |
| `tenant.type-changed.v1` | Tenant Lifecycle | Access Management, Workspace, Communication | [tenant-type-changed-v1.schema.json](schemas/tenant-type-changed-v1.schema.json) |
| `tenant.state-changed.v1` | Tenant Lifecycle | Access Management, Workspace, Communication | [tenant-state-changed-v1.schema.json](schemas/tenant-state-changed-v1.schema.json) |
| `workforce.employee-changed.v1` | Workforce | Workspace | [workforce-employee-changed-v1.schema.json](schemas/workforce-employee-changed-v1.schema.json) |
| `workforce.employment-started.v1` | Workforce | Access Management | [workforce-employment-started-v1.schema.json](schemas/workforce-employment-started-v1.schema.json) |
| `workforce.employment-ended.v1` | Workforce | Access Management | [workforce-employment-ended-v1.schema.json](schemas/workforce-employment-ended-v1.schema.json) |
| `workforce.user-created.v1` | Workforce | Access Management, Independent Audit, Communication | [workforce-user-created-v1.schema.json](schemas/workforce-user-created-v1.schema.json) |
| `workforce.account-state-changed.v1` | Workforce | Access Management, Keycloak adapter, Independent Audit, Communication | [workforce-account-state-changed-v1.schema.json](schemas/workforce-account-state-changed-v1.schema.json) |
| `access.role-assigned.v1` | Access Management | Workspace, Audit, Communication | [access-role-assigned-v1.schema.json](schemas/access-role-assigned-v1.schema.json) |
| `access.role-revoked.v1` | Access Management | Workspace, Audit, Communication | [access-role-revoked-v1.schema.json](schemas/access-role-revoked-v1.schema.json) |
| `access.client-granted.v1` | Access Management | Counterparty, Communication, Audit, Tenant Lifecycle | [access-client-granted-v1.schema.json](schemas/access-client-granted-v1.schema.json) |
| `access.client-revoking.v1` | Access Management | Counterparty, Communication, Audit | [access-client-revoking-v1.schema.json](schemas/access-client-revoking-v1.schema.json) |
| `access.client-revoked.v1` | Access Management | Counterparty, Communication, Audit, Tenant Lifecycle | [access-client-revoked-v1.schema.json](schemas/access-client-revoked-v1.schema.json) |
| `counterparty.created.v1` | Counterparty | Workspace | [counterparty-created-v1.schema.json](schemas/counterparty-created-v1.schema.json) |
| `counterparty.updated.v1` | Counterparty | Workspace | [counterparty-updated-v1.schema.json](schemas/counterparty-updated-v1.schema.json) |
| `counterparty.organization-linked.v1` | Counterparty | Workspace | [counterparty-organization-linked-v1.schema.json](schemas/counterparty-organization-linked-v1.schema.json) |
| `contract.created.v1` | Contract | Communication, Audit | [contract-created-v1.schema.json](schemas/contract-created-v1.schema.json) |
| `contract.signed.v1` | Contract | Counterparty, Communication, Audit | [contract-signed-v1.schema.json](schemas/contract-signed-v1.schema.json) |
| `contract.completed.v1` | Contract | Counterparty, Communication, Audit | [contract-completed-v1.schema.json](schemas/contract-completed-v1.schema.json) |
| `contract.cancelled.v1` | Contract | Workflow, Counterparty, Communication, Audit | [contract-cancelled-v1.schema.json](schemas/contract-cancelled-v1.schema.json) |
| `contract.document-linked.v1` | Contract | Counterparty | [contract-document-linked-v1.schema.json](schemas/contract-document-linked-v1.schema.json) |
| `contract.document-unlinked.v1` | Contract | Counterparty | [contract-document-unlinked-v1.schema.json](schemas/contract-document-unlinked-v1.schema.json) |
| `contract.submitted-for-approval.v1` | Contract | Workflow, Communication, Audit | [contract-submitted-for-approval-v1.schema.json](schemas/contract-submitted-for-approval-v1.schema.json) |
| `approval.task-created.v1` | Workflow | Workspace, Communication | [approval-task-created-v1.schema.json](schemas/approval-task-created-v1.schema.json) |
| `approval.decision-recorded.v1` | Workflow | Contract, Workspace, Communication, Audit | [approval-decision-recorded-v1.schema.json](schemas/approval-decision-recorded-v1.schema.json) |
| `approval.route-completed.v1` | Workflow | Contract, Workspace, Communication, Audit | [approval-route-completed-v1.schema.json](schemas/approval-route-completed-v1.schema.json) |
| `contract.status-changed.v1` | Contract | Counterparty, Communication, Audit | [contract-status-changed-v1.schema.json](schemas/contract-status-changed-v1.schema.json) |
| `document.registered.v1` | Document Registry | Independent Audit | [document-registered-v1.schema.json](schemas/document-registered-v1.schema.json) |
| `chat.message-created.v1` | Communication | Communication Notification module | [chat-message-created-v1.schema.json](schemas/chat-message-created-v1.schema.json) |
| `notification.created.v1` | Communication | Workspace/UI delivery | [notification-created-v1.schema.json](schemas/notification-created-v1.schema.json) |
| `notification.delivered.v1` | Communication | Communication | Внутреннее событие без отдельной payload-схемы |

**Контроль полноты:** 41 eventType; 39 payload-схемных связей; 38 межсервисных схем и 3 внутренних события. Два внутренних события (`tenant.created.v1`, `notification.delivered.v1`) не имеют отдельной схемы; `chat.message-created.v1` имеет внутреннюю межмодульную схему, но не является межсервисным контрактом.

## 4. Пооперационная трассировка DTO и HTTP-контрактов

Для всех 105 operationId зафиксированы HTTP-метод/маршрут и request/response schema, определяющие состав полей DTO. Полный перечень полей, типы, required/nullability, enum и ограничения содержатся в соответствующей OpenAPI-схеме; повторное копирование тех же полей в матрицу не создаётся. Обозначение `inline` означает, что схема задана непосредственно в операции; `—` означает, что тело запроса или успешный ответ не предусмотрены; `response:Name` ссылается на общий компонент ответа OpenAPI. Владение предметными полями определяется 06.13, 06.17, 06.20 и 06.26; межсервисные идентификаторы не создают межбазовые FK.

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
| Participation & Accession | `markAccessionAgreementSigned` | `POST /api/v1/accession-agreements/{agreementId}/mark-signed` | `inline` | — |
| Participation & Accession | `getAccessionRegistrationReference` | `GET /internal/api/v1/accession-agreements/{agreementId}/registration-reference` | — | `inline` |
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
| Workforce & Identity Link | `listEmployees` | `GET /api/v1/employees` | — | `Employee` |
| Workforce & Identity Link | `createEmployee` | `POST /api/v1/employees` | — | — |
| Workforce & Identity Link | `getEmployee` | `GET /api/v1/employees/{employeeId}` | — | — |
| Workforce & Identity Link | `updateEmployee` | `PATCH /api/v1/employees/{employeeId}` | — | — |
| Workforce & Identity Link | `listPositions` | `GET /api/v1/positions` | `inline` | `Position` |
| Workforce & Identity Link | `createPosition` | `POST /api/v1/positions` | `inline` | — |
| Workforce & Identity Link | `updatePosition` | `PATCH /api/v1/positions/{positionId}` | `inline` | — |
| Workforce & Identity Link | `startEmployment` | `POST /api/v1/employees/{employeeId}/employments` | `inline` | — |
| Workforce & Identity Link | `terminateEmployment` | `POST /api/v1/employments/{employmentId}/terminate` | `inline` | — |
| Workforce & Identity Link | `listUsers` | `GET /api/v1/users` | `inline` | `UserSummary` |
| Workforce & Identity Link | `createUser` | `POST /api/v1/users` | `inline` | — |
| Workforce & Identity Link | `getUser` | `GET /api/v1/users/{userId}` | — | — |
| Workforce & Identity Link | `createOrLinkAccount` | `POST /api/v1/users/{userId}/accounts` | `inline` | — |
| Workforce & Identity Link | `changeAccountState` | `PUT /api/v1/accounts/{accountReferenceId}/state` | `inline` | — |
| Workforce & Identity Link | `getAccountOperation` | `GET /api/v1/account-operations/{operationId}` | — | — |
| Workforce & Identity Link | `resolveUserByExternalIdentity` | `POST /internal/api/v1/identities/resolve` | `inline` | — |
| Workforce & Identity Link | `getAccountState` | `GET /api/v1/accounts/{accountReferenceId}` | — | — |
| Workforce & Identity Link | `initiateAccountRecovery` | `POST /api/v1/account-recovery` | `inline` | — |
| Access Management | `listFixedRoles` | `GET /api/v1/roles` | — | `Role` |
| Access Management | `listUserRoleAssignments` | `GET /api/v1/users/{userId}/role-assignments` | `inline` | `RoleAssignment` |
| Access Management | `assignUserRole` | `POST /api/v1/users/{userId}/role-assignments` | `inline` | `RoleAssignment` |
| Access Management | `revokeRoleAssignment` | `POST /api/v1/role-assignments/{assignmentId}/revoke` | — | `RoleAssignment` |
| Access Management | `listRolePermissions` | `GET /api/v1/roles/{roleCode}/permissions` | — | `Permission` |
| Access Management | `getEffectivePermissions` | `GET /api/v1/users/{userId}/effective-permissions` | — | `Permission` |
| Access Management | `evaluatePermission` | `POST /internal/api/v1/permissions/evaluate` | `inline` | `inline` |
| Access Management | `getRoleAssignment` | `GET /api/v1/role-assignments/{assignmentId}` | — | — |
| Access Management | `grantClientAccess` | `POST /api/v1/client-grants` | `ClientGrantCreate` | `ClientGrant` |
| Access Management | `getClientGrant` | `GET /api/v1/client-grants/{grantId}` | — | `ClientGrant` |
| Access Management | `beginClientGrantRevocation` | `POST /api/v1/client-grants/{grantId}/revocation` | — | `ClientGrant` |
| Access Management | `acquireOperationPermit` | `POST /internal/api/v1/client-grants/{grantId}/permits` | `OperationPermitRequest` | `OperationPermit` |
| Access Management | `releaseOperationPermit` | `POST /internal/api/v1/operation-permits/{operationId}/release` | — | `OperationPermit` |
| Access Management | `getGrantByPair` | `GET /api/v1/client-grants/by-pair/{executorOrganizationId}/{clientOrganizationId}` | — | — |
| Access Management | `getGrantHistory` | `GET /api/v1/client-grants/by-pair/{executorOrganizationId}/{clientOrganizationId}/history` | — | `ClientGrant` |
| Access Management | `getRevocationOperation` | `GET /api/v1/client-grants/{grantId}/revocation-operation` | — | `inline` |
| Access Management | `listActivePermits` | `GET /internal/api/v1/operation-permits` | — | `OperationPermit` |
| Access Management | `reconcileOperationPermit` | `POST /internal/api/v1/operation-permits/{operationId}/reconciliation` | `inline` | — |
| Counterparty | `listLocalCounterparties` | `GET /api/v1/counterparties` | — | `LocalCounterparty` |
| Counterparty | `createLocalCounterparty` | `POST /api/v1/counterparties` | — | — |
| Counterparty | `getLocalCounterparty` | `GET /api/v1/counterparties/{counterpartyId}` | — | — |
| Counterparty | `updateLocalCounterparty` | `PATCH /api/v1/counterparties/{counterpartyId}` | — | — |
| Counterparty | `listCounterpartyContracts` | `GET /api/v1/counterparties/{counterpartyId}/contracts` | — | `inline` |
| Counterparty | `listCounterpartyDocuments` | `GET /api/v1/counterparties/{counterpartyId}/documents` | — | `inline` |
| Counterparty | `linkCounterpartyToOrganization` | `POST /api/v1/counterparties/{counterpartyId}/identity-link` | `inline` | — |
| Contract | `listContracts` | `GET /api/v1/contracts` | — | — |
| Contract | `createTransportContract` | `POST /api/v1/contracts` | — | — |
| Contract | `registerConcludedContract` | `POST /api/v1/contracts/register-concluded` | `ConcludedContractRegistration` | `Contract` |
| Contract | `getContract` | `GET /api/v1/contracts/{contractId}` | — | — |
| Contract | `updateContractDraft` | `PATCH /api/v1/contracts/{contractId}` | — | — |
| Contract | `getContractRegistrationReference` | `GET /internal/api/v1/contracts/{contractId}/registration-reference` | — | `inline` |
| Contract | `submitContractForApproval` | `POST /api/v1/contracts/{contractId}/submit-for-approval` | — | — |
| Contract | `applyApprovalResult` | `POST /internal/api/v1/contracts/{contractId}/approval-result` | — | — |
| Contract | `markContractSigned` | `POST /api/v1/contracts/{contractId}/mark-signed` | `inline` | — |
| Contract | `completeContract` | `POST /api/v1/contracts/{contractId}/complete` | `inline` | — |
| Contract | `cancelContract` | `POST /api/v1/contracts/{contractId}/cancel` | `inline` | — |
| Contract | `getContractHistory` | `GET /api/v1/contracts/{contractId}/history` | — | `ContractHistoryEntry` |
| Contract | `registerDocumentForContract` | `POST /api/v1/contracts/{contractId}/document-registration` | `DocumentCardCreate` | `inline` |
| Contract | `linkDocumentToContract` | `POST /api/v1/contracts/{contractId}/documents` | `inline` | `inline` |
| Contract | `listContractDocuments` | `GET /api/v1/contracts/{contractId}/documents` | — | `inline` |
| Contract | `unlinkDocumentFromContract` | `DELETE /api/v1/contracts/{contractId}/documents/{documentCardId}` | — | — |
| Document Registry | `listDocumentCards` | `GET /api/v1/documents` | — | `DocumentCard` |
| Document Registry | `createDocumentCard` | `POST /internal/api/v1/documents` | — | — |
| Document Registry | `getDocumentCard` | `GET /api/v1/documents/{documentId}` | — | — |
| Document Registry | `registerExternalLegalNumber` | `POST /api/v1/external-legal-numbers` | — | `ExternalLegalNumber` |
| Document Registry | `listExternalLegalNumbers` | `GET /api/v1/external-legal-numbers/{registeredObjectType}/{registeredObjectId}` | — | `ExternalLegalNumber` |
| Document Registry | `verifyDocumentCardReference` | `GET /internal/api/v1/documents/{documentId}/reference-check` | — | — |
| Document Registry | reserveContractLegalNumbers | PUT /internal/api/v1/legal-number-reservations/{operationId} | LegalNumberReservationRequest | — |
| Document Registry | settleContractLegalNumbers | PUT /internal/api/v1/legal-number-reservations/{operationId}/settlement | LegalNumberSettlement | — |
| Workflow & Approval | `startApprovalProcess` | `POST /internal/api/v1/approval-processes` | `inline` | — |
| Workflow & Approval | `getApprovalProcess` | `GET /api/v1/approval-processes/{processId}` | — | — |
| Workflow & Approval | `getMyApprovalRoute` | `GET /api/v1/approval-processes/{processId}/my-route` | — | `ApprovalStep` |
| Workflow & Approval | `configureApprovalRouteParticipants` | `PUT /api/v1/approval-processes/{processId}/my-route/participants` | `inline` | — |
| Workflow & Approval | `submitApprovalDecision` | `POST /api/v1/approval-steps/{stepId}/decisions` | `inline` | — |
| Workspace | `getPersonalDashboard` | `GET /api/v1/workspace/dashboard` | — | — |
| Workspace | `listMyTasks` | `GET /api/v1/workspace/tasks` | — | `TaskProjection` |
| Workspace | `getTaskContext` | `GET /api/v1/workspace/tasks/{taskId}` | — | — |
| Communication | `listAvailableChats` | `GET /api/v1/chats` | `inline` | `Chat` |
| Communication | `createChat` | `POST /api/v1/chats` | `inline` | — |
| Communication | `getChat` | `GET /api/v1/chats/{chatId}` | — | — |
| Communication | `listChatMessages` | `GET /api/v1/chats/{chatId}/messages` | `inline` | `Message` |
| Communication | `sendChatMessage` | `POST /api/v1/chats/{chatId}/messages` | `inline` | — |
| Communication | `listMyNotifications` | `GET /api/v1/notifications` | — | `Notification` |
| Communication | `markNotificationRead` | `POST /api/v1/notifications/{notificationId}/read` | — | — |
| Independent Audit | `acceptAuditEvent` | `POST /internal/api/v1/audit-events` | — | — |
| Independent Audit | `queryAuditEvents` | `GET /api/v1/audit-events` | — | `AuditEvent` |

**Контроль полноты:** 105 строки, 12 сервисов. Количество операций по сервисам: Organization: 6; Participation & Accession: 8; Tenant Lifecycle: 7; Workforce & Identity Link: 18; Access Management: 18; Counterparty: 7; Contract: 16; Document Registry: 8; Workflow & Approval: 5; Workspace: 3; Communication: 7; Independent Audit: 2. Изменение OpenAPI требует синхронного обновления этой таблицы и API-V07/API-V08. Таблица фиксирует трассировку до DTO-схем, но не является результатом предметных contract tests и не подтверждает producer/consumer compatibility.

## 5. Уточнение трассировки сервисов S09–S12

| Сервис | Подтверждённые API operationId | События каталога 06.25 | Проверки |
|---|---|---|---|
| Workflow & Approval | startApprovalProcess; configureApprovalRouteParticipants; getApprovalProcess; getMyApprovalRoute; submitApprovalDecision | approval.task-created.v1; approval.decision-recorded.v1; approval.route-completed.v1 | WF-01–WF-21, включая проверку расширяемости определения/исполнения |
| Workspace | getPersonalDashboard; listMyTasks; getTaskContext | Потребляет approval.task-created.v1, approval.decision-recorded.v1, approval.route-completed.v1 | WS-01–WS-07 |
| Communication | listAvailableChats; createChat; getChat; listChatMessages; sendChatMessage; listMyNotifications; markNotificationRead | chat.message-created.v1; notification.created.v1; notification.delivered.v1; потребляет утверждённые события доступа и процессов | COM-01–COM-09; NOT-01–NOT-08 |
| Independent Audit | acceptAuditEvent; queryAuditEvents | Потребляет аудиторские события producer-сервисов; синхронный ACK возвращается из acceptAuditEvent и не является доменным событием | AUD-01–AUD-08 |

События в таблице — проектный каталог. Все 38 межсервисных событий имеют payload-схемы; наличие схемы не подтверждает прохождение producer/consumer испытаний. Полная совместимость и автоматизированные тесты остаются в gate 06.34.

## 6. Изменения функциональных требований по результатам аудита

Актуальные изменения FR/AC, основания и зависимые материалы ведутся в [реестре изменений раздела 02](../02-functional-requirements/stage-0/05-change-register.md). Матрица сохраняет трассировку к владельцам сервисов и проверкам; наличие сценария не означает, что тест автоматизирован или выполнен.

FR-036 и пользовательская настройка маршрутов отложены за пределы прототипа. Архитектурная модель Workflow отделяет версионируемые определения от экземпляров и предусматривает расширяемые типы переходов/шагов; на этапе 0 используется `CONTRACT_PARTY_APPROVAL_V1` v1 только с последовательными и параллельными переходами. Условные переходы, evaluator и пользовательское определение маршрутов не реализуются. FR-035/037–042 и FR-050/051 проверяются в пределах фиксированного маршрута.

## A-01 — регрессия

| FR / AC | Сценарии |
|---|---|
| FR-001/AC-01, FR-003/AC-03, FR-034/AC-34 | A01-ORG-01, A01-CON-02 |
| FR-018/AC-18, FR-020/AC-20 | A01-ACC-01 |
| FR-026/AC-26, FR-027/AC-27 | A01-ACM-01–02, A01-CON-03 |
| FR-044/AC-44, FR-046/AC-46, FR-049/AC-49 | A01-CON-01–04, A01-DOC-01 |

Сценарии описаны в 06.19 и 06.24, результаты испытаний не проставляются до реализации и стенда.

## A-02 — регрессионная трассировка

| FR / AC | Сценарии |
|---|---|
| FR-018/AC-18 | A02-ACC-01–02, A02-ACC-04 |
| FR-020/AC-20 | A02-ACC-01–04 |
| FR-021/AC-21 | A02-TEN-01 |
| FR-024/AC-24 | A02-TEN-02 |

Сценарии 06.19; испытания работающей реализации не выполнены.

## A-03 — проверочная трассировка

| FR/AC | Сценарии |
|---|---|
| FR-044/AC-44, FR-050/AC-50 | A03-CON-01–02 |
| FR-046/AC-46, FR-048/AC-48 | A03-CON-03–04 |
| FR-049/AC-49 | A03-DOC-01 |
| FR-018/AC-18 | A03-ACC-01 |

Сценарии 06.24; испытания работающего сервиса не выполнены.

**A-05:** FR-049/AC-49 — матрица состояний Contract и AccessionAgreement, registration-reference API, проверки доступа и исторических регистраций; тесты A05-CON-01–02, A05-ACC-01–03, A05-ACL-01–03, A05-DOC-01–04 в 06.24. FR-043/AC-43 и FR-027/AC-27 покрывают сохранение исторического реестра и отзыв межорганизационного доступа.

**A-06:** FR-026/AC-26 — решение о выдаче, PENDING_AUDIT, ACK, авторитетное решение EA-01–EA-14 и активный ClientGrant; FR-027/AC-27 — симметричная незавершённая стадия выдачи/отзыва; FR-030/AC-30 — обязательный ACK и один аудиторский факт. Испытания ACM-A06-01–08 в 06.19 покрывают недоступность аудита, восстановление, конкуренцию, повторы, защищённые каналы и проекцию ClientFlag.
**Архитектурная готовность Workflow к расширению:** FR-035–042, FR-050–051 трассируются к 06.19/06.29 и модели ProcessDefinition/StepDefinition/TransitionDefinition в 06.20/DDL. Проверки WF-18–WF-21 и DB-V15/DB-V19–DB-V22 подтверждают фиксацию версии определения и обработчиков, неизменяемость опубликованной версии, сохранение истории выбора переходов, отделение Contract от графа исполнения и безопасную границу для будущих условных переходов. FR-036 остаётся вне функционального объёма этапа 0.

**Z-02 / ADR-148:** FR-022/026/027/029/030/034 → [06.36](36-client-onboarding-invitations.md), Tenant Lifecycle, Counterparty, Workforce, Access Management, Independent Audit; TEN-Z02-01–08 в 06.19 и AC соответствующих FR. FR-014/015/017 ограничены единственным первым ADMINISTRATOR; четыре сценария смены/восстановления — этап 2. Машинные контракты, новые operationId/аудиторские payload и DDL приглашений ещё требуют согласованной синхронизации перед разработкой.

**AP-01:** FR-026/AC-26 → EA-01–EA-14 → 06.15, 06.22, Z02-B02 → ACM-05B, ACM-A06-01–08, B02-T01–10. Трассировка не подтверждает выполнение испытаний.
