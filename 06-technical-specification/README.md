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

## Текущий ход согласования сервисных спецификаций

Согласованы и детализированы 06.S01–06.S07: Organization, Participation & Accession, Tenant Lifecycle, Workforce & Identity Link, Access Management, Counterparty и Contract. Обновлены соответствующие OpenAPI и DDL drafts, логические модели, каталог состояний, межсервисные контракты, события и план верификации. Открытые вопросы, включая Q-010, остаются явно отмеченными; наличие черновиков не означает допуска к реализации.

Выполняется аудит [06.S08 Document Registry Service](18-document-registry-service.md). Первичный проход и последующие согласованные уточнения отражены в спецификации и связанных артефактах: внешний юридический номер для обоих договорных видов принадлежит Document Registry; Participation и Contract представляют его как read-only данные без авторитетного дублирования. Для регистрации внешних номеров проверяется тип целевого объекта через минимальные API владельцев; caller-supplied documentType не принимается. FR-047 координирует Contract Service с безопасным повтором двух локальных транзакций. В DDD Document Registry закреплён агрегат DocumentCard; внутренние номера договоров принадлежат Contract и Participation & Accession и вводятся вручную по ADR-145. Внутренний номер вручную вводится в сервисе-владельце договора в контексте организации; внешние номера регистрируются от имени стороны, определяемой Actor Context и сверяемой с обеими сторонами договора; уникальность внешнего номера соответствует FR-049 без дополнительных ограничений кардинальности. Contract и Participation представляют внешние номера коллекцией, отфильтрованной по организации текущей стороны. Contract и Participation хранят одно поле `internalNumber` текущей организации в собственных БД по ADR-127; на этапе 0 оно задаётся при регистрации и не изменяется после регистрации. `document.registered.v1` имеет единственного подтверждённого потребителя Independent Audit. Document Registry не подписывается на события Contract; договорные сведения получает через owner API, а связь с карточкой принадлежит Contract Service. Общий HTTP transport Actor Context/request/correlation IDs закреплён в 06.03/06.7 и ADR-133; OpenAPI Document Registry трассирован на FR/AC, неподтверждённое ограничение Idempotency-Key снято. Создание DocumentCard выполняется только Contract Service; Operation Permit применяется условно к ClientGrant-защищённому чтению с отдельным permit на каждый сервис. Стабильные error codes и индексы подтверждённых сценариев внесены в OpenAPI/DDL. Согласовано: регистрация карточки и внешних юридических номеров Document Registry относится к существующей категории FR-030/ADR-069 «создание и изменение договоров»; Z-S08-24 закрыт. S08-Q04 остаётся открыт для общего AuditEvent eventType/envelope/payload mapping; `document.registered.v1` используется только для создания DocumentCard и не применяется для регистрации внешних юридических номеров. S08-Q05/Z-S08-25 закрыт по ADR-144: единый DDL-шаблон v1.0.2 применяется отдельно в каждой БД сервиса; [шаблон](sql/shared-infrastructure-v1.0.2.sql). Версии v1.0.0 и v1.0.1 сохранены исторически; для обновления существующей БД предусмотрен [upgrade script](sql/shared-infrastructure-v1.0.2-upgrade.sql). Оставшиеся блокеры перечислены в спецификации. Текущий общий статус этапа 6 ведётся в [статусе проекта](../project-management/01-project-status/README.md).

Спецификации 06.S09–06.S12 расширены: зафиксированы владение и границы, основные сценарии, API-операции, транзакционные/событийные правила, проверяемые инварианты и оставшиеся решения. Полные маршруты Workflow, окончательные параметры Workspace/Communication и AuditEvent mapping остаются открытыми; их наличие не подменяется предположениями.

## Оценка готовности к разработке

[Промежуточная оценка готовности ТЗ](23-development-readiness-assessment.md) — критерии, оценка по направлениям и каждому из 12 микросервисов, незакрытые блокеры и последовательность дальнейшей детализации.

## Общесистемные технические контракты

| Документ | Назначение |
|---|---|
| [07. Правила проектирования API](07-api-contract-design.md) | Общие правила OpenAPI, ошибок, авторизации, конкурентности и версионирования |
| [08. Модель данных и целостность](08-data-dictionary-and-integrity.md) | Владение данными, идентификаторы и ограничения |
| [09. Сквозные процессы](09-lifecycle-and-cross-service-flows.md) | Межсервисные процессы и границы |
| [10. Модель полномочий](10-authorization-and-access-matrix.md) | Организационные роли и базовые правила доступа |
| [11. Каталог UI](11-ui-screen-and-state-catalog.md) | Области, экраны и общие состояния |
| [12. Каталог уведомлений](12-notification-event-catalog.md) | Категории W190–W197 и правила доставки |
| [13. Контракты предметных сущностей](13-domain-entity-contracts.md) | Логические модели |
| [14. Каталог состояний](14-state-transition-catalog.md) | Жизненные циклы и переходы |
| [15. Каталог API-операций](15-api-operation-inventory.md) | Трассировка FR к операциям |
| [16. Матрица NFR](16-nfr-verification-matrix.md) | Методы проверки нефункциональных требований |
| [17. Модель данных базовых сервисов](17-core-services-data-model.md) | Organization, Participation, Tenant, Workforce, Access |
| [18. API базовых сервисов](18-core-services-api-contracts.md) | Проектные маршруты первых пяти сервисов |
| [19. Тесты базовых сервисов](19-core-service-test-cases.md) | Сценарии первых пяти сервисов |
| [20. Модель данных хозяйственных сервисов](20-business-services-data-model.md) | Contract, Document, Workflow, Workspace, Communication, Audit |
| [21. API хозяйственных сервисов](21-business-services-api-contracts.md) | Проектные маршруты остальных сервисов |
| [22. Матрица межсервисных контрактов](22-cross-service-contract-matrix.md) | Владельцы данных и взаимодействия |
| [23. Оценка готовности](23-development-readiness-assessment.md) | Текущая оценка и остаток |
| [24. Тесты остальных сервисов](24-remaining-service-test-cases.md) | Сценарии остальных сервисов |
| [25. Каталог событий](25-event-catalog-and-schemas.md) | Общий envelope и каталог событий |
| [26. Стандарт физической модели PostgreSQL](26-postgresql-physical-model-standard.md) | Типы, ограничения, индексы и миграции |
| [27. Проект каталога разрешений](27-permission-catalog-proposal.md) | Permission codes и вопросы распределения по ролям |
| [28. Предложения Q-003/Q-010](28-q003-q010-proposals.md) | Предложения для решения Заказчика |
| [29. Исполнение процессов согласования](29-workflow-execution-specification.md) | Шаги, решения, маршруты, задачи и транзакционные правила |
| [30. Формы и состояния UI](30-ui-form-and-state-specification.md) | Поля, состояния и проверяемое поведение frontend |

## Машинно-читаемые API-контракты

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

Counterparty OpenAPI ограничен подтверждёнными FR-033/034 полями. Полный DTO и расширенные операции остаются незавершёнными до решения Q-010.

## Физические модели PostgreSQL (DDL drafts)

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

## JSON Schema событий

JSON-синтаксис файлов проверен. Полная проверка по JSON Schema и совместимости producer/consumer ещё требуется.

- [Общий Event Envelope v1](schemas/event-envelope-v1.schema.json)
- [OrganizationIdentityRegistered v1](schemas/organization-identity-registered-v1.schema.json)
- [TenantReady v1](schemas/tenant-ready-v1.schema.json)
- [ClientAccessGranted v1](schemas/access-client-granted-v1.schema.json)
- [ClientAccessRevoked v1](schemas/access-client-revoked-v1.schema.json)
- [RoleAssigned v1](schemas/access-role-assigned-v1.schema.json)
- [ContractStatusChanged v1](schemas/contract-status-changed-v1.schema.json)
- [ApprovalDecisionRecorded v1](schemas/approval-decision-recorded-v1.schema.json)
- [ApprovalTaskCreated v1](schemas/approval-task-created-v1.schema.json)
- [DocumentRegistered v1](schemas/document-registered-v1.schema.json)
- [ChatMessageCreated v1](schemas/chat-message-created-v1.schema.json)
- [NotificationCreated v1](schemas/notification-created-v1.schema.json)

## Интерактивные UI-прототипы

[Открыть каталог UI-прототипов](ui-prototypes/README.md) — автономный демонстрационный интерфейс с обзором, задачами, договорами, контрагентами, чатами и уведомлениями. Прототип использует демонстрационные данные и не подключён к backend.

## Трассировка функциональных требований

[31. Матрица FR → сервисы → технические артефакты → проверки](31-fr-technical-traceability-matrix.md) — первичная трассировка по функциональным группам. Пооперационная трассировка до operationId, eventType и автоматизированного теста остаётся следующим уровнем детализации.

## Карта экранов и покрытие UI-прототипа

[33. Карта экранов и демонстрационных модулей](33-ui-screen-map-and-demo-coverage.md) — состав верхнего меню, перечень экранов, различие интерактивных сценариев и демонстрационных проекций, ограничения и критерии приёмки UI-прототипа.

## План технической верификации

[34. План контрактной верификации API, событий и сервисных границ](34-api-event-data-verification-plan.md) — инвентаризация 76 operationId, обязательные уровни OpenAPI/JSON Schema/DDL проверки, межсервисные сценарии и gate допуска сервиса к реализации. Документ задаёт план проверок и не утверждает, что они уже выполнены.

## Навигационная модель интерфейса

[32. Спецификация горизонтальной навигации](32-horizontal-navigation-specification.md) — верхняя панель, раскрывающиеся меню, организационный контекст, глобальный поиск и адаптивность.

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
