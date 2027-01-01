# Журнал согласованных решений (ADR)

[← Управление проектом](../README.md)

## Реестр решений

Реестр содержит решения, ещё не перенесённые в предметную проектную документацию. Действующие положения перенесённых решений закреплены в соответствующих разделах; история карточек сохранена в Git.

| ID | Дата | Решение | Статус |
|---|---|---|---|
| [ADR-003](ADR-003-tenant-lifecycle-ownership.md) | 2026-12-12 | Разделение управления жизненным циклом тенанта и административного контроля | Принято |
| [ADR-005](ADR-005-authority-and-permissions.md) | 2026-12-12 | Разделение юридических полномочий и технических прав с контролем соответствия | Принято |
| [ADR-006](ADR-006-technical-commercial-usage.md) | 2026-12-12 | Разделение технического и коммерческого учёта пользователей и использования | Принято |
| [ADR-007](ADR-007-settings-and-security-policies.md) | 2026-12-12 | Разделение инфраструктуры настроек и владения политиками безопасности | Принято |
| [ADR-008](ADR-008-audit-and-logging.md) | 2026-12-12 | Разделение предметных, технических журналов и независимого аудита | Принято |
| [ADR-010](ADR-010-person-employee-user-account.md) | 2026-12-12 | Разделение физического лица, сотрудника, периода работы, пользователя и учётной записи | Принято |
| [ADR-011](ADR-011-tenant-backup-ownership.md) | 2026-12-12 | Разделение предметного управления резервированием тенанта и технического резервного копирования | Принято |
| [ADR-016](ADR-016-counterparty-profile.md) | 2026-12-12 | Разделение глобальной организации, локальной карточки контрагента и клиентской связи | Принято с уточнением [04.06](../../docs/04-architecture/04.06-multitenancy-architecture.md) |
| [ADR-017](ADR-017-business-process-orchestration.md) | 2026-12-12 | Координация сквозных операций владельцами предметных бизнес-процессов | Принято |
| [ADR-018](ADR-018-prototype-scenario-scope.md) | 2026-12-12 | Определение состава прототипа через минимальные сквозные бизнес-сценарии | Принято |
| [ADR-021](ADR-021-owner-business-contour.md) | 2026-12-12 | Отдельный хозяйственный контур Владельца на базе Owner Business DB | Принято |
| [ADR-035](ADR-035-client-historical-read-access.md) | 2026-12-12 | Сохранение Клиенту доступа к истории завершённых договорных отношений после отзыва доступа | Заменено [03.02.26](../../docs/03-functional-requirements/03.02-requirements-register/03.02.26-fr-027.md) |
| [ADR-038](ADR-038-owner-client-access-parity.md) | 2026-12-12 | Единые правила предоставления клиентского доступа для Владельца и Пользователя | Заменено [02.02](../../docs/02-task-statement/02.02-participants-and-business-model.md) |
| [ADR-042](ADR-042-client-login-status-messages.md) | 2026-12-12 | Разные сообщения при входе в зависимости от состояния клиентских связей | Принято |
| [ADR-043](ADR-043-task-statement-scope.md) | 2026-12-12 | Текущий этап — постановка задачи, детализация функциональных требований отложена | Принято |
| [ADR-049](ADR-049-production-after-prototype.md) | 2026-12-12 | Переход к промышленной эксплуатации после прототипа с дальнейшим развитием на работающей платформе | Принято |
| [ADR-056](ADR-056-prototype-external-signing-record.md) | 2026-12-13 | Первоначальное решение о регистрации факта внешнего подписания документов в прототипе | Историческое решение, уточнено ADR-106 |
| [ADR-060](ADR-060-exclude-external-integrations-from-prototype.md) | 2026-12-13 | Исключение внешних интеграций из прототипа | Принято |
| [ADR-061](ADR-061-minimal-workspace-in-prototype.md) | 2026-12-13 | Минимальный состав рабочего пространства в прототипе | Принято |
| [ADR-062](ADR-062-exclude-reporting-and-analytics-from-prototype.md) | 2026-12-13 | Исключение отчётности и аналитики из прототипа | Принято |
| [ADR-064](ADR-064-exclude-powers-and-proxies-from-prototype.md) | 2026-12-13 | Исключение полномочий и доверенностей из прототипа | Принято |
| [ADR-067](ADR-067-exclude-data-import-export-from-prototype.md) | 2026-12-13 | Исключение импорта и экспорта данных из прототипа | Принято |
| [ADR-069](ADR-069-limited-independent-audit-in-prototype.md) | 2026-12-13 | Ограниченный состав независимого аудита в прототипе | Принято с уточнениями ADR-106 и [03.02.29. FR-030](../../docs/03-functional-requirements/03.02-requirements-register/03.02.29-fr-030.md) |
| [ADR-074](ADR-074-reconciliation-of-prototype-functional-matrix.md) | 2026-12-14 | Сверка функциональной матрицы с согласованным составом прототипа | Принято |
| [ADR-075](ADR-075-pilot-before-production.md) | 2026-12-14 | Пилотная эксплуатация как отдельная стадия до промышленного запуска | Принято |
| [ADR-076](ADR-076-task-statement-boundary-and-technology-group.md) | 2026-12-15 | Повторный аудит границ постановки задачи и вывод технологической группы из бизнес-функциональной модели | Принято |
| [ADR-077](ADR-077-prototype-technology-baseline.md) | 2026-12-15 | Возврат предварительного технологического baseline прототипа в постановку задачи и уточнение PostgreSQL/маршрутизации | Принято |
| [ADR-078](ADR-078-client-global-identity-without-tenant.md) | 2026-12-15 | Глобальная идентичность организации-Клиента без собственного тенанта | Принято с уточнением [04.06](../../docs/04-architecture/04.06-multitenancy-architecture.md) |
| [ADR-079](ADR-079-user-organization-affiliation-without-employment.md) | 2026-12-15 | Системная принадлежность пользователя к организации без обязательной кадровой записи | Принято с уточнением [04.06](../../docs/04-architecture/04.06-multitenancy-architecture.md) |
| [ADR-082](ADR-082-user-accounting-and-usage-ownership.md) | 2026-12-15 | Разделение индивидуальных учётных записей и агрегированных технических показателей пользователей | Принято |
| [ADR-084](ADR-084-contract-management-boundaries.md) | 2026-12-15 | Разграничение общей модели договора, документооборота и клиентского доступа | Принято |
| [ADR-085](ADR-085-document-management-deduplication.md) | 2026-12-15 | Устранение дублирования в группе «Документооборот» | Принято |
| [ADR-086](ADR-086-workspace-task-mail-notification-chat-boundaries.md) | 2026-12-15 | Уточнение границ задач, почты, уведомлений и клиентского чата | Принято |
| [ADR-087](ADR-087-integration-management-deduplication.md) | 2026-12-15 | Устранение дублирования и уточнение границ управления интеграциями | Принято |
| [ADR-088](ADR-088-reporting-operations-and-knowledge-base-boundaries.md) | 2026-12-15 | Разграничение отчётности, оперативного контроля и базы знаний | Принято |
| [ADR-090](ADR-090-specialized-activities-deduplication-and-boundaries.md) | 2026-12-15 | Устранение дублирования и уточнение границ специализированной деятельности | Принято |
| [ADR-091](ADR-091-owner-specialized-activity-boundaries.md) | 2026-12-15 | Уточнение границ ИТ-аутсорсинга и устранение дублирования коммерческого управления платформой | Принято |
| [ADR-092](ADR-092-task-statement-cross-check.md) | 2026-12-15 | Сквозная сверка бизнес-модели, состава прототипа и сводной функциональной модели | Принято |
| [ADR-095](ADR-095-prototype-invitation-expiry-and-single-use.md) | 2026-12-15 | Не включать срок действия и одноразовость приглашений в прототип | Принято |
| [ADR-096](ADR-096-exclude-automated-platform-maintenance.md) | 2026-12-15 | Не автоматизировать плановое обслуживание платформы | Принято |
| [ADR-099](ADR-099-defer-powers-and-local-counterparty-fields.md) | 2026-12-15 | Отложить детализацию полномочий и локальных полей контрагента до соответствующих этапов | Принято |
| [ADR-104](ADR-104-limit-prototype-numbering.md) | 2026-12-15 | Ограничить нумерацию прототипа договорами и официальной корреспонденцией | Принято |
| [ADR-106](ADR-106-prototype-external-signing-stage-2.md) | 2026-12-16 | Перенести регистрацию внешнего подписания договоров полностью на этап 2 | Принято |
| [ADR-107](ADR-107-approve-contract-card-without-file-versions.md) | 2026-12-16 | Согласовывать в прототипе карточку договора без файловых редакций | Принято |
| [ADR-116](ADR-116-exclude-attachments-and-resolution-processing.md) | 2026-12-16 | Исключить вложения и обработку по резолюциям из прототипа | Принято |
| [ADR-127](ADR-127-database-per-organization-and-microservice.md) | 2026-12-17 | Отдельная БД на организацию и микросервис | Принято |
| [ADR-128](ADR-128-postgresql-outbox-inbox-workers-for-prototype.md) | 2026-12-17 | PostgreSQL Outbox/Inbox и .NET Workers для прототипа | Принято |
| [ADR-129](ADR-129-independent-audit-postgresql-database-for-prototype.md) | 2026-12-17 | Отдельная PostgreSQL DB независимого аудита для прототипа | Принято |
| [ADR-130](ADR-130-minimal-person-user-account-model-for-prototype.md) | 2026-12-17 | Минимальная модель Person–Employee–Employment–User–Account для прототипа | Принято |
| [ADR-131](ADR-131-versioned-serialized-client-access-revocation.md) | 2026-12-17 | Версионирование и сериализация операций при отзыве клиентского доступа | Принято; уточнено 19.12.2026 (F-01) |
| [ADR-132](ADR-132-audit-acknowledgement-policy-for-prototype.md) | 2026-12-17 | Политика подтверждения независимого аудита для критических операций прототипа | Принято |
| [ADR-138](ADR-138-pgbackrest-backup-and-restore-for-prototype.md) | 2026-12-17 | pgBackRest для резервирования и восстановления прототипа | Принято |
| [ADR-139](ADR-139-technology-stack-approval.md) | 2026-12-17 | Согласование технологического стека прототипа | Принято Заказчиком |
| [ADR-140](ADR-140-deployment-environments.md) | 2026-12-17 | Состав окружений модели развёртывания | Принято Заказчиком |
| [ADR-142](ADR-142-infrastructure-component-placement.md) | 2026-12-17 | Размещение PostgreSQL, Keycloak, Caddy и резервирования прототипа | Принято Заказчиком |
| [ADR-143](ADR-143-deployment-and-release-sequence.md) | 2026-12-17 | Порядок развёртывания, продвижения версий и отката прототипа | Принято Заказчиком |
| [ADR-144](ADR-144-shared-versioned-infrastructure-ddl.md) | 2026-12-18 | Единая версионируемая DDL-модель инфраструктурных таблиц | Принято Заказчиком |
| [ADR-145](ADR-145-manual-contract-number-entry-in-prototype.md) | 2026-12-18 | Ручной ввод внутренних номеров договоров в прототипе | Принято Заказчиком |
| [ADR-146](ADR-146-legal-contract-identity-authoritative-scope.md) | 2026-12-19 | Составной юридический ключ и авторитетный контур | Принято Заказчиком |
| [ADR-147](ADR-147-registration-of-concluded-contracts.md) | 2026-12-19 | Регистрация заключённых договоров | Принято Заказчиком |
| [ADR-148](ADR-148-initial-client-administrator-and-invitations.md) | 2026-12-20 | Первоначальный администратор и приглашения | Принято Заказчиком |
| [ADR-149](ADR-149-local-linux-engine-without-desktop.md) | 2026-12-25 | Локальная Linux-среда | Принято Заказчиком |
