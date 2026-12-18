# 06. Техническое задание

- **Статус:** первичная рабочая редакция для последовательного чтения и согласования.
- **Область:** Этап 0 — Прототип (P1).
- **Назначение:** установить проверяемые требования к реализации, интеграции, данным, интерфейсам, безопасности и приёмке.
- **Границы:** функциональный объём ограничен FR-001–FR-062. Раздел 01 «Постановка задачи» не изменяется.

## Состав технического задания

| Документ | Содержание |
|---|---|
| [01. Общие сведения и требования к системе](01-system-and-scope.md) | Назначение, область, ограничения, термины и SYS-001–SYS-012 |
| [02. Функциональные спецификации](02-functional-specifications.md) | Группировка FR, технические правила реализации и сквозные ограничения |
| [03. Требования к API и интеграциям](03-api-requirements.md) | HTTPS, OpenAPI, JSON Schema, аутентификация, ошибки, события и повторяемость |
| [04. Требования к данным и хранилищам](04-data-requirements.md) | Владение, модель Б3, логические группы данных, целостность, provisioning, миграции и восстановление |
| [05. Требования к интерфейсам, безопасности и NFR](05-ui-and-nfr.md) | Web UI, SEC, надёжность, производительность, доступность и наблюдаемость |
| [06. Контроль и приёмка](06-control-and-acceptance.md) | Методы испытаний, трассируемость, сквозной сценарий и условия приёмки |

## Источники требований и приоритет

1. [Раздел 01 — Постановка задачи](../01-task-statement/README.md): назначение, участники, бизнес-модель и границы проекта. Раздел не редактируется в рамках текущей работы.
2. [Раздел 02 — Функциональные требования](../02-functional-requirements/README.md): единственный источник функционального объёма; для прототипа — [FR-001–FR-062](../02-functional-requirements/stage-0/02-register.md) и их AC.
3. [Раздел 03 — Архитектура](../03-architecture/README.md) и принятые [ADR](../project-management/06-decision-log/README.md): границы сервисов, владение данными, взаимодействия и решения.
4. [Раздел 04 — Технологический стек](../04-technology-stack/README.md) и [раздел 05 — Модель развёртывания](../05-deployment/README.md): технологические и инфраструктурные ограничения.
5. Настоящий раздел 06: технические требования и методы подтверждения реализации.

При обнаружении противоречия между ADR и сводной архитектурой приоритет имеет ADR. Неоднозначность, не закрытая исходными решениями, фиксируется как открытый вопрос; предположение не объявляется согласованным требованием.

## Стандарт и спецификации микросервисов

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

Все двенадцать спецификаций созданы как начальные рабочие документы. Их наличие не означает готовности сервисов к разработке: незаполненные контракты, модели данных, таблицы переходов и блокирующие вопросы явно перечислены в каждом документе.

## Оценка готовности к разработке

[Промежуточная оценка готовности ТЗ](23-development-readiness-assessment.md) — критерии, оценка по направлениям и каждому из 12 микросервисов, незакрытые блокеры и последовательность дальнейшей детализации.

## Общесистемные технические контракты

| Документ | Назначение |
|---|---|
| [07. Правила проектирования API](07-api-contract-design.md) | Полнота OpenAPI-операций, ошибки, авторизация, конкурентность и версионирование |
| [08. Модель данных и целостность](08-data-dictionary-and-integrity.md) | Подтверждённые поля, идентификаторы, владение и ограничения данных |
| [09. Сквозные процессы и межсервисные границы](09-lifecycle-and-cross-service-flows.md) | Последовательности подключения, выдачи/отзыва доступа, договоров, чатов и аудита |
| [10. Модель полномочий](10-authorization-and-access-matrix.md) | Роли организаций, внутренние роли, ClientGrant и проверки доступа |
| [11. Каталог UI](11-ui-screen-and-state-catalog.md) | Пользовательские области, экраны, состояния и негативные проверки |
| [12. Каталог уведомлений](12-notification-event-catalog.md) | W190–W197, адресаты, проверка прав и повторная доставка |
| [13. Контракты предметных сущностей](13-domain-entity-contracts.md) | Логические поля Organization, Employee, Contract, DocumentCard и других сущностей |
| [14. Каталог состояний](14-state-transition-catalog.md) | Состояния Tenant, ClientGrant, Contract, Approval и Notification |
| [15. Каталог API-операций](15-api-operation-inventory.md) | Трассировка FR к операциям каждого сервиса |
| [16. Матрица проверки NFR](16-nfr-verification-matrix.md) | Методы и доказательства проверки безопасности, надёжности, производительности и эксплуатации |

## Детализация моделей, API и испытаний

| Документ | Содержание |
|---|---|
| [17. Модель данных базовых сервисов](17-core-services-data-model.md) | Поля и правила Organization, Participation, Tenant, Workforce и Access Management |
| [18. API-контракты базовых сервисов](18-core-services-api-contracts.md) | Проект REST API для первых пяти сервисов |
| [19. Тесты базовых сервисов](19-core-service-test-cases.md) | Проверяемые сценарии Organization, Participation, Tenant, Workforce и Access |
| [20. Модель данных хозяйственных сервисов](20-business-services-data-model.md) | Contract, Document Registry, Workflow, Workspace, Communication и Audit |
| [21. API-контракты хозяйственных сервисов](21-business-services-api-contracts.md) | Проект REST API остальных семи сервисов |
| [22. Матрица межсервисных контрактов](22-cross-service-contract-matrix.md) | Взаимодействия, владельцы и открытые контрактные блокеры |
| [24. Тесты остальных сервисов](24-remaining-service-test-cases.md) | Проверяемые сценарии Counterparty, Contract, Document, Workflow, Workspace, Communication и Audit |

## Контракты событий, физическая модель и права

| Документ | Содержание |
|---|---|
| [25. Каталог межсервисных событий](25-event-catalog-and-schemas.md) | Event envelope, каталог событий, правила доставки и дедупликации |
| [26. Стандарт физической модели PostgreSQL](26-postgresql-physical-model-standard.md) | Типы, ограничения, индексы, транзакции, миграции и пример DDL |
| [27. Проект каталога разрешений](27-permission-catalog-proposal.md) | Коды разрешений и вопросы распределения по трём фиксированным ролям |
| [28. Предложения по Q-003 и Q-010](28-q003-q010-proposals.md) | Минимальные справочники и предлагаемая детализация локальной карточки контрагента |

## Машинно-читаемые контракты

- [JSON Schema: Event Envelope v1](schemas/event-envelope-v1.schema.json) — общий envelope для событий Outbox/Inbox.
- [OpenAPI: Organization Service v1 (draft)](openapi/organization-service.v1.yaml) — первый машинно-читаемый API-контракт для согласования. Это проект, не утверждённый действующий endpoint.

## Машинно-читаемые API-контракты

Все файлы ниже — черновики OpenAPI 3.1 для согласования, не действующие API до утверждения. В них необходимо завершить проверки security scopes, DTO, error responses, concurrency и соответствия FR/ADR.

| Сервис | OpenAPI draft |
|---|---|
| Organization | [organization-service.v1.yaml](openapi/organization-service.v1.yaml) |
| Participation & Accession | [participation-accession-service.v1.yaml](openapi/participation-accession-service.v1.yaml) |
| Tenant Lifecycle | [tenant-lifecycle-service.v1.yaml](openapi/tenant-lifecycle-service.v1.yaml) |
| Workforce & Identity Link | [workforce-identity-link-service.v1.yaml](openapi/workforce-identity-link-service.v1.yaml) |
| Access Management | [access-management-service.v1.yaml](openapi/access-management-service.v1.yaml) |
| Contract | [contract-service.v1.yaml](openapi/contract-service.v1.yaml) |
| Document Registry | [document-registry-service.v1.yaml](openapi/document-registry-service.v1.yaml) |
| Workflow & Approval | [workflow-approval-service.v1.yaml](openapi/workflow-approval-service.v1.yaml) |
| Workspace | [workspace-service.v1.yaml](openapi/workspace-service.v1.yaml) |
| Communication | [communication-service.v1.yaml](openapi/communication-service.v1.yaml) |
| Independent Audit | [independent-audit-service.v1.yaml](openapi/independent-audit-service.v1.yaml) |

Counterparty Service пока не имеет машинно-читаемого контракта: Q-010 оставляет неопределёнными состав локальных полей, редактирование и уникальность. Создание полного DTO до решения Заказчика было бы предположением.

## Физические модели PostgreSQL (черновики)

DDL-файлы предназначены для ревью и не являются миграциями:
- [Organization и Tenant catalog](sql/core-organization-tenant-draft.sql)
- [Workforce & Identity Link](sql/workforce-identity-link-draft.sql)
- [Contract Service](sql/contract-service-draft.sql)
- [Document Registry Service](sql/document-registry-service-draft.sql)

Перед применением каждый DDL должен быть сверён с ADR-127, границами Б3, ролями PostgreSQL и правилами миграций. Полные DDL остальных сервисов ещё не подготовлены.

## JSON Schema конкретных событий

Ниже приведены payload-контракты первой группы событий. Это drafts; перед использованием они должны пройти JSON Schema validation и согласование producer/consumer.

- [OrganizationIdentityRegistered v1](schemas/organization-identity-registered-v1.schema.json)
- [TenantReady v1](schemas/tenant-ready-v1.schema.json)
- [ClientAccessRevoked v1](schemas/access-client-revoked-v1.schema.json)
- [ContractStatusChanged v1](schemas/contract-status-changed-v1.schema.json)
- [ApprovalDecisionRecorded v1](schemas/approval-decision-recorded-v1.schema.json)
- [NotificationCreated v1](schemas/notification-created-v1.schema.json)
- [Общий Event Envelope v1](schemas/event-envelope-v1.schema.json)

## SQL DDL drafts

Это проектные файлы для ревью, не готовые миграции EF Core:
- [Organization и Tenant catalog](sql/core-organization-tenant-draft.sql)
- [Workforce & Identity Link](sql/workforce-identity-link-draft.sql)
- [Contract Service](sql/contract-service-draft.sql)
- [Document Registry Service](sql/document-registry-service-draft.sql)

## Дополнительные физические модели PostgreSQL

Черновики DDL для ревью, не готовые миграции:
- [Access Management](sql/access-management-draft.sql)
- [Workflow & Approval](sql/workflow-approval-draft.sql)
- [Communication](sql/communication-draft.sql)
- [Independent Audit](sql/independent-audit-draft.sql)

## Дополнительные схемы событий

- [ClientAccessGranted v1](schemas/access-client-granted-v1.schema.json)
- [RoleAssigned v1](schemas/access-role-assigned-v1.schema.json)
- [ApprovalTaskCreated v1](schemas/approval-task-created-v1.schema.json)
- [DocumentRegistered v1](schemas/document-registered-v1.schema.json)
- [ChatMessageCreated v1](schemas/chat-message-created-v1.schema.json)

## Требования к поставке прототипа

В составе результата должны быть:
- исходный код и воспроизводимые сборки 12 логических микросервисов и web-клиента;
- конфигурации окружений и контейнерного развёртывания без секретов;
- OpenAPI-контракты синхронных API и JSON Schema асинхронных событий;
- миграции БД и отдельные Migration Bundle соответствующих сервисов;
- тесты и протоколы по FR/AC, техническим наборам и сквозным сценариям;
- инструкции запуска, конфигурирования, резервного копирования и восстановления в границах прототипа;
- перечень версий и образов, результаты анализа состава поставки и SBOM в принятом технологическом процессе.

## Порядок разработки и контроля

1. Реализация выполняется по функциональным блокам и границам владения данными согласованной архитектуры.
2. Сначала обеспечиваются базовые инфраструктурные механизмы: роли PostgreSQL, защищённые соединения, сервисная аутентификация, provisioning, миграции, Outbox/Inbox и аудит.
3. Затем реализуются функциональные блоки и пользовательские сценарии в зависимости от их архитектурных и функциональных зависимостей.
4. Каждый блок проходит модульные, интеграционные, контрактные и негативные проверки; сквозные сценарии выполняются после готовности зависимостей.
5. Результаты испытаний фиксируются отдельно в [разделе 09 — Тестирование и приёмка](../09-testing-and-acceptance/README.md). План проверки не считается фактическим результатом.

## Открытые вопросы

В ТЗ не закрываются предположениями вопросы, которые исходный реестр оставляет открытыми:

| ID | Вопрос | Обращение в рамках ТЗ |
|---|---|---|
| [Q-002](../project-management/04-open-questions/README.md) | Детальный состав хозяйственных действий Клиента | Сохранить принцип доступа на уровне пары организаций. Не формировать матрицу действий и не проектировать дополнительные права до отдельного решения. |
| [Q-003](../project-management/04-open-questions/README.md) | Минимальный состав общих справочных данных | Предложить минимальный перечень, необходимый для сценариев FR прототипа; окончательное утверждение остаётся за Заказчиком. |
| [Q-010](../project-management/04-open-questions/README.md) | Локальные поля карточки контрагента, редактирование и уникальность | Зафиксировать разграничение глобальных и локальных сведений; конкретные поля и правила не считать утверждёнными до решения Заказчика. |

Закрытый Q-011 повторно не открывается. Вопросы будущих этапов и не относящиеся к прототипу в настоящий раздел не переносятся.

## Технические материалы прототипа

Документы ниже содержат уже выполненную техническую проработку отдельных архитектурных механизмов. Они дополняют настоящее ТЗ и не заменяют функциональные спецификации, API-контракты или протоколы испытаний.

- [01. PostgreSQL: роли, права и подготовка БД](01-postgresql-roles-and-database-provisioning.md) — роли, grants, схемы app/infra, provisioning и проверки.
- [02. PgBouncer: маршрутизация и runtime-подключения](02-pgbouncer-runtime-connections.md) — SCRAM, session pooling, Npgsql и сетевые ограничения.
- [03. Tenant Lifecycle: provisioning БД и каталог размещений](03-tenant-database-provisioning-and-catalog.md) — идемпотентное создание БД, каталог и частичные сбои.
- [04. Operation permit и отзыв клиентского доступа](04-operation-permit-and-access-revocation.md) — сериализация операций, permit и отзыв ClientGrant.
- [05. EF Core migration bundle: сборка и выполнение](05-ef-core-migration-bundle-execution.md) — подготовка и выполнение миграций.
- [06. pgBackRest: резервирование и восстановление](06-pgbackrest-backup-and-restore.md) — full backup, WAL/PITR и восстановление.
- [07. Аутентификация межсервисных вызовов](07-service-to-service-authentication.md) — Keycloak Client Credentials и проверка сервисной идентичности.
- [08. Последовательность технической проверки прототипа](08-technical-verification-sequence.md) — порядок и сквозные технические проверки.

## Граница документа

Настоящая редакция является исходной технической базой для согласования. Она не означает, что программная реализация, стендовые проверки, нагрузочные испытания, резервное восстановление или приёмка уже выполнены. Детальные физические схемы БД, окончательные DTO/URL API, численные SLA/SLO и эксплуатационные нормативы утверждаются только при наличии согласованных исходных значений и необходимых проектных решений.
