# 06. Техническое задание

[← На главную](../README.md)

## Оглавление

- [06.00. Общие положения](06.00-general-provisions.md)
- [06.01. Общесистемные требования](06.01-system-requirements.md)
- [06.02. Пользовательский интерфейс](06.02-user-interface.md)
- [06.03. Спецификации микросервисов](06.03-microservice-specifications.md)
- [06.04. API и интеграционные контракты](06.04-api-and-integration-contracts.md)
- [06.05. Данные и хранилища](06.05-data-and-storage.md)
- [06.06. Сквозные процессы и механизмы](06.06-cross-cutting-processes.md)
- [06.07. Технические требования к реализации](06.07-implementation-requirements.md)
- [06.08. Контроль и приёмка](06.08-control-and-acceptance.md)
- [06.09. Открытые вопросы](06.09-open-questions.md)

На период переноса: [прежнее оглавление и исходные материалы](README-before-restructure.md). Подразделы подготовлены структурно; содержание переносится последовательно.

---

## Предыдущая редакция — материалы к переносу

- **Область:** Этап 0 — Прототип (P1).
- **Назначение:** установить требования к реализации, интеграции, данным, интерфейсам, безопасности и приёмке.
- **Границы:** функциональный объём ограничен 60 действующими FR этапа 0 (FR-001–FR-062, исключая FR-011 и FR-036). Раздел 01 «Постановка задачи» не изменяется.

### Целевая структура раздела (согласована)

| Номер | Подраздел |
|---|---|
| 06.00 | Общие положения |
| 06.01 | Общесистемные требования |
| 06.02 | Пользовательский интерфейс |
| 06.03 | Спецификации микросервисов |
| 06.04 | API и интеграционные контракты |
| 06.05 | Данные и хранилища |
| 06.06 | Сквозные процессы и механизмы |
| 06.07 | Технические требования к реализации |
| 06.08 | Контроль и приёмка |
| 06.09 | Открытые вопросы |

Последовательность реализации, интеграции и развёртывания выделяется в самостоятельный раздел 07 после ТЗ. Методика тестирования сохраняется и согласовывается до начала разработки.

Перенос выполняется последовательно, без удаления исходных материалов до проверки полноты. До завершения переноса действуют существующие ссылки и идентификаторы документов. Согласование структуры не означает согласования содержания ТЗ.

### Порядок документарной сверки этапа 6

Сначала проверяются UX/UI и пользовательские сценарии (6.1), затем сервисные спецификации, API, события, DDL и сквозные алгоритмы (6.2). Архивные материалы legacy не являются нормативными. Отдельно проверяется синхронизация ADR-145–148. Документарная сверка не означает приёмку или разрешение на разработку; формальные согласования этапов 3–5 остаются открытыми.

### Состав технического задания

| Документ | Содержание |
|---|---|
| [01. Общие сведения и требования к системе](01-system-and-scope.md) | Назначение, область, ограничения, термины и SYS-001–SYS-012 |
| [02. Функциональные спецификации](02-functional-specifications.md) | Группировка FR, технические правила реализации и сквозные ограничения |
| [03. Требования к API и интеграциям](03-api-requirements.md) | HTTPS, OpenAPI, JSON Schema, аутентификация, ошибки, события и повторяемость |
| [04. Требования к данным и хранилищам](04-data-requirements.md) | Владение, модель Б3, логические группы данных, целостность, provisioning, миграции и восстановление |
| [05. Требования к интерфейсам, безопасности и NFR](05-ui-and-nfr.md) | Web UI, SEC, надёжность, производительность, доступность и наблюдаемость |
| [06. Контроль и приёмка](06-control-and-acceptance.md) | Методы испытаний, трассируемость, сквозной сценарий и условия приёмки |

### Источники требований и приоритет

1. [Раздел 01 — Постановка задачи](../01-task-statement/README.md): назначение, участники, бизнес-модель и границы проекта. Раздел не редактируется в рамках текущей работы.
2. [Раздел 02 — Функциональные требования](../02-functional-requirements/README.md): единственный источник функционального объёма; для прототипа — [60 FR этапа 0](../02-functional-requirements/stage-0/02-register.md) и их AC.
3. [Раздел 03 — Архитектура](../03-architecture/README.md) и принятые [ADR](../project-management/06-decision-log/README.md): границы сервисов, владение данными, взаимодействия и решения.
4. [Раздел 04 — Технологический стек](../04-technology-stack/README.md) и [раздел 05 — Модель развёртывания](../05-deployment/README.md): технологические и инфраструктурные ограничения.
5. Настоящий раздел 06: технические требования и методы подтверждения реализации.

При обнаружении противоречия между ADR и сводной архитектурой приоритет имеет ADR. Неоднозначность, не закрытая исходными решениями, фиксируется как открытый вопрос; предположение не объявляется согласованным требованием.

### Стандарт и спецификации микросервисов

Для всех сервисов действует единый [стандарт спецификации микросервиса](00-service-specification-standard.md). Он определяет обязательные разделы и критерии готовности спецификации к разработке.

| № | Микросервис | Спецификация |
|---:|---|---|
| 1 | Organization Service | [06.S01](11-organization-service.md) |
| 2 | Participation & Accession Service | [06.S02](12-participation-accession-service.md) |
| 3 | Tenant Lifecycle Service | [06.S03](13-tenant-lifecycle-service.md) |
| 4 | Workforce & Identity Link Service | [06.S04](14-workforce-identity-link-service.md) |
| 5 | Access Management Service | [06.S05](15-access-management-service.md) |
| 6 | Counterparty Service | [06.S06](16-counterparty-service.md) |
| 7 | Contract Service | [06.S07](17-contract-service.md) |
| 8 | Document Registry Service | [06.S08](18-document-registry-service.md) |
| 9 | Workflow & Approval Service | [06.S09](19-workflow-approval-service.md) |
| 10 | Workspace Service | [06.S10](20-workspace-service.md) |
| 11 | Communication Service | [06.S11](21-communication-service.md) |
| 12 | Independent Audit Service | [06.S12](22-independent-audit-service.md) |

Каждая спецификация определяет границы сервиса, сценарии, данные, API, события, безопасность, отказные ситуации и трассировку функциональных требований.

### Общесистемные технические контракты

| Документ | Назначение |
|---|---|
| [07. Правила проектирования API](07-api-contract-design.md) | Общие правила OpenAPI, ошибок, авторизации, конкурентности и версионирования |
| [08. Модель данных и целостность](08-data-dictionary-and-integrity.md) | Владение данными, идентификаторы и ограничения |
| [09. Сквозные процессы](09-lifecycle-and-cross-service-flows.md) | Межсервисные процессы и границы |
| [10. Модель полномочий](10-authorization-and-access-matrix.md) | Организационные роли и базовые правила доступа |
| [11. Каталог UI](11-ui-screen-and-state-catalog.md) | Области, экраны и общие состояния |
| [12. Каталог уведомлений](12-notification-event-catalog.md) | Категории W190–W197 и правила доставки |
| [13. Контракты предметных сущностей](13-domain-entity-contracts.md) | Предметные сущности, владельцы и межсервисные связи |
| [14. Каталог состояний](14-state-transition-catalog.md) | Жизненные циклы и переходы |
| [15. Каталог API-операций](15-api-operation-inventory.md) | Трассировка FR к операциям |
| [16. Матрица NFR](16-nfr-verification-matrix.md) | Методы проверки нефункциональных требований |
| [17. Модель данных базовых сервисов](17-core-services-data-model.md) | Organization, Participation, Tenant, Workforce, Access |
| [18. API базовых сервисов](18-core-services-api-contracts.md) | Ссылки на OpenAPI и требования к API базовых сервисов |
| [19. Тесты базовых сервисов](19-core-service-test-cases.md) | Сценарии первых пяти сервисов |
| [20. Модель данных хозяйственных сервисов](20-business-services-data-model.md) | Counterparty, Contract, Document, Workflow, Workspace, Communication, Audit |
| [21. API хозяйственных сервисов](21-business-services-api-contracts.md) | Ссылки на OpenAPI и требования к API остальных сервисов |
| [22. Матрица межсервисных контрактов](22-cross-service-contract-matrix.md) | Владельцы данных и взаимодействия |
| [24. Тесты остальных сервисов](24-remaining-service-test-cases.md) | Сценарии остальных сервисов |
| [25. Каталог событий](25-event-catalog-and-schemas.md) | Общий envelope и каталог событий |
| [26. Стандарт физической модели PostgreSQL](26-postgresql-physical-model-standard.md) | Типы, ограничения, индексы и миграции |
| [27. Проект каталога разрешений](27-permission-catalog-proposal.md) | Permission codes и вопросы распределения по ролям |
| [29. Исполнение процессов согласования](29-workflow-execution-specification.md) | Шаги, решения, маршруты, задачи и транзакционные правила |
| [30. Формы и состояния UI](30-ui-form-and-state-specification.md) | Поля, состояния и проверяемое поведение frontend |
| [35. Матрица DTO → физическая модель PostgreSQL](35-dto-physical-model-mapping.md) | Связь 12 сервисных DDL с таблицами и колонками |
| [36. Первоначальное подключение Клиента и приглашения (Z-02)](36-client-onboarding-invitations.md) | Утверждённые условия и границы; синхронизация API/DDL новых приглашений перед разработкой |

### Машинно-читаемые API-контракты

Все файлы — проекты OpenAPI 3.1, не утверждённые действующие API. Перед реализацией обязательны lint, проверка ссылок, DTO, security scopes, ошибок и соответствия FR/ADR.

| Сервис | OpenAPI draft |
|---|---|
| Organization | [organization-service.v1.yaml](openapi/organization-service.v1.yaml) |
| Participation & Accession | [participation-accession-service.v1.yaml](openapi/participation-accession-service.v1.yaml) |
| Tenant Lifecycle | [tenant-lifecycle-service.v1.yaml](openapi/tenant-lifecycle-service.v1.yaml) |
| Workforce & Identity Link | [workforce-identity-link-service.v1.yaml](openapi/workforce-identity-link-service.v1.yaml) |
| Access Management | [access-management-service.v1.yaml](openapi/access-management-service.v1.yaml) |
| Counterparty | [counterparty-service.v1.yaml](openapi/counterparty-service.v1.yaml) |
| Contract | [contract-service.v1.yaml](openapi/contract-service.v1.yaml) |
| Document Registry | [document-registry-service.v1.yaml](openapi/document-registry-service.v1.yaml) |
| Workflow & Approval | [workflow-approval-service.v1.yaml](openapi/workflow-approval-service.v1.yaml) |
| Workspace | [workspace-service.v1.yaml](openapi/workspace-service.v1.yaml) |
| Communication | [communication-service.v1.yaml](openapi/communication-service.v1.yaml) |
| Independent Audit | [independent-audit-service.v1.yaml](openapi/independent-audit-service.v1.yaml) |

Counterparty OpenAPI, DTO и DDL синхронизированы с закрытым Q-010/06.28: LocalCounterparty, ContactPerson 0..N, локальные поля и privacy boundary после ClientGrant. Дополнительные неподтверждённые поля не вводятся.

### Физические модели PostgreSQL (DDL drafts)

Это черновики для ревью, не EF Core migrations и не готовые к применению скрипты. Каждый сервис размещается в отдельной БД по модели Б3.

- [Organization Service](sql/organization-service-draft.sql)
- [Tenant Lifecycle Service](sql/tenant-lifecycle-service-draft.sql)
- [Participation & Accession](sql/participation-accession-draft.sql)
- [Workforce & Identity Link](sql/workforce-identity-link-draft.sql)
- [Access Management](sql/access-management-draft.sql)
- [Counterparty](sql/counterparty-service-draft.sql)
- [Contract Service](sql/contract-service-draft.sql)
- [Document Registry Service](sql/document-registry-service-draft.sql)
- [Workflow & Approval](sql/workflow-approval-draft.sql)
- [Workspace](sql/workspace-service-draft.sql)
- [Communication](sql/communication-draft.sql)
- [Independent Audit](sql/independent-audit-draft.sql)

DDL для всех 12 сервисов представлен отдельными черновиками. Все файлы требуют проверки на целевых PostgreSQL БД, согласования ограничений и подготовки EF Core Migration Bundles. [Объединённый Organization/Tenant DDL](sql/core-organization-tenant-draft.sql) и [объединённый Contract/Document DDL](sql/contract-document-draft.sql) устарели и не должны применяться.

### JSON Schema событий

В каталоге 06.25 — 41 событие (38 межсервисных и 3 внутренних); все 38 межсервисных событий имеют payload-схемы. Подтверждение приёма аудита возвращается API `acceptAuditEvent` и не является отдельным доменным событием. JSON Schema проверяются по Draft 2020-12; совместимость producer/consumer подтверждается отдельными контрактными испытаниями по 06.34.

- [Общий Event Envelope v1](schemas/event-envelope-v1.schema.json)
- [OrganizationIdentityRegistered v1](schemas/organization-identity-registered-v1.schema.json)
- [TenantReady v1](schemas/tenant-ready-v1.schema.json)
- [ClientAccessGranted v1](schemas/access-client-granted-v1.schema.json)
- [ClientAccessRevoked v1](schemas/access-client-revoked-v1.schema.json)
- [RoleAssigned v1](schemas/access-role-assigned-v1.schema.json)
- [ContractStatusChanged v1](schemas/contract-status-changed-v1.schema.json)
- [ContractSigned v1](schemas/contract-signed-v1.schema.json)
- [AccessionAgreementSigned v1](schemas/accession-agreement-signed-v1.schema.json)
- [ApprovalDecisionRecorded v1](schemas/approval-decision-recorded-v1.schema.json)
- [ApprovalTaskCreated v1](schemas/approval-task-created-v1.schema.json)
- [DocumentRegistered v1](schemas/document-registered-v1.schema.json)
- [ChatMessageCreated v1](schemas/chat-message-created-v1.schema.json)
- [NotificationCreated v1](schemas/notification-created-v1.schema.json)
- [organization.details-changed.v1](schemas/organization-details-changed-v1.schema.json)
- [organization.identity-match-confirmed.v1](schemas/organization-identity-match-confirmed-v1.schema.json)
- [organization.verification-recorded.v1](schemas/organization-verification-recorded-v1.schema.json)
- [accession.agreement-registered.v1](schemas/accession-agreement-registered-v1.schema.json)
- [participation.activated.v1](schemas/participation-activated-v1.schema.json)
- [participation.terminated.v1](schemas/participation-terminated-v1.schema.json)
- [tenant.provisioning-started.v1](schemas/tenant-provisioning-started-v1.schema.json)
- [tenant.type-changed.v1](schemas/tenant-type-changed-v1.schema.json)
- [tenant.state-changed.v1](schemas/tenant-state-changed-v1.schema.json)
- [workforce.employee-changed.v1](schemas/workforce-employee-changed-v1.schema.json)
- [workforce.employment-started.v1](schemas/workforce-employment-started-v1.schema.json)
- [workforce.employment-ended.v1](schemas/workforce-employment-ended-v1.schema.json)
- [workforce.user-created.v1](schemas/workforce-user-created-v1.schema.json)
- [workforce.account-state-changed.v1](schemas/workforce-account-state-changed-v1.schema.json)
- [access.role-revoked.v1](schemas/access-role-revoked-v1.schema.json)
- [access.client-revoking.v1](schemas/access-client-revoking-v1.schema.json)
- [CounterpartyCreated v1](schemas/counterparty-created-v1.schema.json)
- [CounterpartyUpdated v1](schemas/counterparty-updated-v1.schema.json)
- [CounterpartyOrganizationLinked v1](schemas/counterparty-organization-linked-v1.schema.json)
- [ContractCreated v1](schemas/contract-created-v1.schema.json)
- [ContractCompleted v1](schemas/contract-completed-v1.schema.json)
- [ContractCancelled v1](schemas/contract-cancelled-v1.schema.json)
- [ContractDocumentLinked v1](schemas/contract-document-linked-v1.schema.json)
- [ContractDocumentUnlinked v1](schemas/contract-document-unlinked-v1.schema.json)
- [ContractSubmittedForApproval v1](schemas/contract-submitted-for-approval-v1.schema.json)
- [ApprovalRouteCompleted v1](schemas/approval-route-completed-v1.schema.json)

### Интерактивные UI-прототипы

[Открыть каталог UI-прототипов](ui-prototypes/README.md) — автономный демонстрационный интерфейс с обзором, задачами, договорами, контрагентами, чатами и уведомлениями. Прототип использует демонстрационные данные и не подключён к backend.

### Трассировка функциональных требований

[31. Матрица FR → сервисы → технические артефакты → проверки](31-fr-technical-traceability-matrix.md) — трассировка функциональных групп, всех 106 operationId до HTTP-маршрутов/request-response DTO schemas и 41 eventType до producer/consumer/payload schemas. [35. Матрица DTO → физическая модель PostgreSQL](35-dto-physical-model-mapping.md) связывает активные DDL, таблицы, колонки и SQL-ограничения с сервисами. Привязка сценариев к исполняемым тестовым методам и результаты испытаний фиксируются после появления кода.

### Карта экранов и покрытие UI-прототипа

[33. Карта экранов и демонстрационных модулей](33-ui-screen-map-and-demo-coverage.md) — состав верхнего меню, перечень экранов, различие интерактивных сценариев и демонстрационных проекций, ограничения и критерии приёмки UI-прототипа.

### План технической верификации

[34. План контрактной верификации API, событий и сервисных границ](34-api-event-data-verification-plan.md) — инвентаризация 106 operationId, обязательные уровни OpenAPI/JSON Schema/DDL проверки, межсервисные сценарии и gate допуска сервиса к реализации. Документ задаёт план проверок и не утверждает, что они уже выполнены.

### Навигационная модель интерфейса

[32. Спецификация горизонтальной навигации](32-horizontal-navigation-specification.md) — верхняя панель, раскрывающиеся меню, организационный контекст, глобальный поиск и адаптивность.

### Требования к поставке прототипа

В составе результата должны быть:
- исходный код и воспроизводимые сборки 12 логических микросервисов и web-клиента;
- конфигурации окружений и контейнерного развёртывания без секретов;
- OpenAPI-контракты синхронных API и JSON Schema асинхронных событий;
- миграции БД и отдельные Migration Bundle соответствующих сервисов;
- тесты и протоколы по FR/AC, техническим наборам и сквозным сценариям;
- инструкции запуска, конфигурирования, резервного копирования и восстановления в границах прототипа;
- перечень версий и образов, результаты анализа состава поставки и SBOM в принятом технологическом процессе.

### Порядок разработки и контроля

1. Реализация выполняется по функциональным блокам и границам владения данными согласованной архитектуры.
2. Сначала обеспечиваются базовые инфраструктурные механизмы: роли PostgreSQL, защищённые соединения, сервисная аутентификация, provisioning, миграции, Outbox/Inbox и аудит.
3. Затем реализуются функциональные блоки и пользовательские сценарии в зависимости от их архитектурных и функциональных зависимостей.
4. Каждый блок проходит модульные, интеграционные, контрактные и негативные проверки; сквозные сценарии выполняются после готовности зависимостей.
5. Результаты испытаний фиксируются отдельно в [разделе 09 — Тестирование и приёмка](../09-testing-and-acceptance/README.md). План проверки не считается фактическим результатом.

### Технические материалы прототипа

Документы ниже содержат уже выполненную техническую проработку отдельных архитектурных механизмов. Они дополняют настоящее ТЗ и не заменяют функциональные спецификации, API-контракты или протоколы испытаний.

- [06.1. PostgreSQL: роли, права и подготовка БД](01-postgresql-roles-and-database-provisioning.md) — роли, grants, схемы app/infra, provisioning и проверки.
- [06.2. PgBouncer: маршрутизация и runtime-подключения](02-pgbouncer-runtime-connections.md) — SCRAM, session pooling, Npgsql и сетевые ограничения.
- [06.3. Tenant Lifecycle: provisioning БД и каталог размещений](03-tenant-database-provisioning-and-catalog.md) — идемпотентное создание БД, каталог и частичные сбои.
- [06.4. Operation permit и отзыв клиентского доступа](04-operation-permit-and-access-revocation.md) — сериализация операций, permit и отзыв ClientGrant.
- [06.5. EF Core migration bundle: сборка и выполнение](05-ef-core-migration-bundle-execution.md) — подготовка и выполнение миграций.
- [06.6. pgBackRest: резервирование и восстановление](06-pgbackrest-backup-and-restore.md) — full backup, WAL/PITR и восстановление.
- [06.7. Аутентификация межсервисных вызовов](07-service-to-service-authentication.md) — Keycloak Client Credentials и проверка сервисной идентичности.
- [06.8. Последовательность технической проверки прототипа](08-technical-verification-sequence.md) — порядок и сквозные технические проверки.

### Граница документа

Требования раздела 06 применяются совместно с функциональными требованиями, архитектурой, ADR, технологическим стеком и моделью развёртывания. Результаты испытаний и приёмки фиксируются в разделе 09.

### Итоговая консолидация этапа 6 (проход 2)

Комплект 6.1: [каталог экранов](11-ui-screen-and-state-catalog.md), [формы](30-ui-form-and-state-specification.md), [навигация](32-horizontal-navigation-specification.md), [карта покрытия](33-ui-screen-map-and-demo-coverage.md), [HTML](ui-prototypes/index.html). HTML остаётся демонстрационным; UI-A01–06 частично устранены, предметный поиск FR-062 представлен локально. Не считать табличные проекции полноценными интерактивными формами. Формы FR-014 и FR-029 перенесены в профильные модули; визуальная и браузерная проверка не выполнены.

Комплект 6.2: 12 сервисных спецификаций, 12 baseline OpenAPI, 40 baseline JSON Schema, 18 baseline SQL по [инвентарю](contract-inventory.json). Последняя подтверждённая машинная инвентаризация — 106 уникальных operationId; исторические упоминания 105 не являются текущим инвентарём; матрицы требуют сверки. Предложения Z02 не становятся нормативными контрактами автоматически.

| Блок | Проектное решение и остаток |
|---|---|
| [B01](z02-b01-eligibility-serialization.md) | Закрытие допуска, durable hold и cancel-or-resolve; внешняя потеря eligibility остаётся ограничением |
| [B02](z02-b02-grant-activation.md) | Строгий FR-026, отдельная операция и атомарный результат; незащищённые распределённые условия блокируют активацию |
| [B03](z02-b03-tenant-activation.md) | READY отдельно от ACTIVE; доступ только после обоих необходимых состояний |
| [B04](z02-b04-global-identity.md) | Глобальная service-owned БД Workforce в существующем кластере согласована; canonical identity и Keycloak reconciliation требуют решения |
| [B05](z02-b05-audit-bootstrap-history.md) | Точное связывание ACK и неизменяемый bootstrap факт; backfill не выводится из ACK |
| [B06](z02-b06-recovery-consistency.md) | Поколение вне заменяемого набора; выборочный restore условно допустим, при полной потере authority допуск закрыт. Физический fencing не доказан |
| [B07](z02-b07-invitation-lifecycle.md) | Однократное потребление, календарный срок, привязка доказательства; отзыв proof требует решения |
| [B08](z02-b08-machine-contracts.md) | Согласование API/DDL/events и миграций; предложения отдельно от baseline |
| [B09](z02-b09-verification-evidence.md) | Существующие требования к подтверждению сохраняются; новые тестовые механизмы вне текущего объёма |

Актуальные уточнения: первый CLIENT допускает CREATING + READY → Grant ACTIVE → Tenant ACTIVE; защищённые операции требуют обоих ACTIVE и действующих полномочий. PENDING_AUDIT новой выдачи является проекцией отдельной операции. Согласованный барьер восстановления состоит из десяти предварительных условий и отдельного разрешения; неполные контрольные модели не открывают запись. Историческая CI-проверка не подтверждает последующие изменения SQL/API.
