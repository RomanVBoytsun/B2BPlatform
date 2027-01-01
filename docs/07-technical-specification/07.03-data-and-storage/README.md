# 07.03. Данные и хранилища

[← 07. Техническое задание](../README.md)

Подраздел определяет структуру, размещение, принадлежность и ограничения целостности данных B2B-платформы.

## Стандарт модели данных микросервиса

Модель каждого микросервиса содержит следующие обязательные разделы.

| № | Раздел | Содержание |
|---|---|---|
| 1 | Назначение модели | Область применения |
| 2 | Размещение данных | БД, организационный контекст |
| 3 | Логическая модель | Сущности и агрегаты |
| 4 | Диаграмма сущностей и связей | ERD |
| 5 | Словарь данных | Атрибуты, типы, обязательность |
| 6 | Ограничения целостности | PK, FK, UNIQUE, CHECK |
| 7 | Межсервисные ссылки | Внешние идентификаторы и владельцы |
| 8 | Индексы | Подтверждённые сценарии доступа |
| 9 | Транзакционность и конкурентность | Версии, атомарность, блокировки |
| 10 | История и хранение | Неизменяемость, удаление, сроки хранения |
| 11 | Физическая модель | PostgreSQL DDL и соответствие EF Core |

Модели должны соответствовать [07.02. Спецификации микросервисов](../07.02-microservice-specifications/README.md). Неподтверждённые атрибуты, кардинальности и состояния не вводятся. Межсервисные внешние ключи запрещены. Предметные сценарии из 07.02 не дублируются.

ERD описывает сущности и связи. Диаграммы последовательности UML поясняют транзакционные границы, конкурентные изменения, уникальность и межсервисные ссылки.

```mermaid
erDiagram
 LOCAL_COUNTERPARTY ||--o{ CONTACT_PERSON : contains
 LOCAL_COUNTERPARTY {
 uuid counterparty_id PK
 uuid owner_organization_id
 uuid organization_id "nullable"
 string local_name
 }
 CONTACT_PERSON {
 uuid contact_person_id PK
 uuid counterparty_id FK
 string full_name
 }
```

Пример логической связи, не полный словарь данных.

```mermaid
sequenceDiagram
 actor U as Пользователь
 participant S as Микросервис
 participant D as Локальная PostgreSQL DB
 participant W as Outbox Worker
 U->>S: Предметная команда
 S->>S: Проверить условия
 S->>D: BEGIN
 S->>D: Изменить предметные данные app
 S->>D: Сохранить событие infra.outbox_event
 alt Все изменения допустимы
 D-->>S: COMMIT
 W->>D: Получить событие для доставки
 else Ошибка
 D-->>S: ROLLBACK
 end
```

DDL-черновики не считаются проверенными миграциями. Предварительные технические предложения не являются утверждёнными решениями.

Авторитетные владельцы определяют состав, смысл, жизненный цикл и допустимое использование бизнес-данных; технологическое хранение обеспечивает изоляцию, доступность и целостность. Для юридически значимых фактов применяются согласованные правила версий, дат действия, оснований изменений и истории. Версии схем учитываются в каждой БД; несовместимая версия запрещает допуск до согласованного состояния. Требования миграций определяются ADR-134/137 и профильной спецификацией. Объектное файловое хранилище исключено из прототипа; направления последующей проработки данных определены в [04.10. Архитектура данных](../../04-architecture/04.10-data-architecture.md#направления-дальнейшей-детализации-данных).

## Подразделы

- [07.03.01. Общая организация хранилищ](07.03.01-storage-organization.md)
- [07.03.02. Общая инфраструктурная модель данных](07.03.02-shared-infrastructure-model.md)
- [07.03.03. Модель данных Organization Service](07.03.03-organization-service.md)
- [07.03.04. Модель данных Participation & Accession Service](07.03.04-participation-accession-service.md)
- [07.03.05. Модель данных Tenant Lifecycle Service](07.03.05-tenant-lifecycle-service.md)
- [07.03.06. Модель данных Workforce & Identity Link Service](07.03.06-workforce-identity-link-service.md)
- [07.03.07. Модель данных Access Management Service](07.03.07-access-management-service.md)
- [07.03.08. Модель данных Counterparty Service](07.03.08-counterparty-service.md)
- [07.03.09. Модель данных Contract Service](07.03.09-contract-service.md)
- [07.03.10. Модель данных Document Registry Service](07.03.10-document-registry-service.md)
- [07.03.11. Модель данных Workflow & Approval Service](07.03.11-workflow-approval-service.md)
- [07.03.12. Модель данных Workspace Service](07.03.12-workspace-service.md)
- [07.03.13. Модель данных Communication Service](07.03.13-communication-service.md)
- [07.03.14. Модель данных Independent Audit Service](07.03.14-independent-audit-service.md)

## SQL-материалы

Физические модели сервисов — справочные DDL-черновики, не подтверждённые EF Core Migration Bundle. Общее инфраструктурное DDL применяется отдельно к соответствующей БД; порядок и актуальная версия определяются моделью инфраструктуры. [Композиция Document Registry](scripts/bundle/document-registry-service-bundle.psql) использует [shared-infrastructure-v1.0.4.sql](scripts/baseline/shared-infrastructure-v1.0.4.sql) и [document-registry-service-draft.sql](scripts/baseline/document-registry-service-draft.sql).

Единая машинная классификация — [реестр контрактов и SQL-материалов](../07.04-api-and-integration-contracts/contract-inventory.json). Пути SQL в реестре относительны к каталогу `scripts/` этого подраздела. Каждый статус выделен в одноимённый каталог; seed-файлы находятся в `seeds/`. Исторические и предварительные материалы не смешиваются с текущим DDL. Каждый исполняемый SQL/PSQL-артефакт учитывается ровно в одной категории; текущие DDL-черновики (`baseline`) не считаются продуктивными миграциями.

| Категория | Назначение |
|---|---|
| baseline | Текущие предметные DDL-черновики, Recovery Control и каноническая инфраструктурная DDL-модель. |
| historical | Предшествующие версии и заменённые черновики, сохраняемые для истории и проверки совместимости; не включаются в текущий baseline. |
| upgrade | Текущий переход между версиями инфраструктурной модели, применяемый только по предусмотренной последовательности. |
| bundle | Исполняемая композиция SQL/PSQL с явным порядком зависимостей, не EF Core Migration Bundle. |
| seed | Самостоятельные скрипты фиксированных данных или ролей, применяемые по назначению. |
| proposal | Изолированные предварительные предложения, не входящие в штатную схему развёртывания. |

### Исторические и заменённые материалы (historical)

Исторические версии и заменённые объединённые черновики не являются действующей схемой развёртывания:

- [contract-document-draft.sql](scripts/historical/contract-document-draft.sql)
- [core-organization-tenant-draft.sql](scripts/historical/core-organization-tenant-draft.sql)
- [shared-infrastructure-v1.0.1.sql](scripts/historical/shared-infrastructure-v1.0.1.sql)
- [shared-infrastructure-v1.0.2-upgrade.sql](scripts/historical/shared-infrastructure-v1.0.2-upgrade.sql)
- [shared-infrastructure-v1.0.2.sql](scripts/historical/shared-infrastructure-v1.0.2.sql)
- [shared-infrastructure-v1.sql](scripts/historical/shared-infrastructure-v1.sql)
- [shared-infrastructure-v1.0.3.sql](scripts/historical/shared-infrastructure-v1.0.3.sql)
- [shared-infrastructure-v1.0.3-upgrade.sql](scripts/historical/shared-infrastructure-v1.0.3-upgrade.sql)

### Текущий переход (upgrade)

- [shared-infrastructure-v1.0.4-upgrade.sql](scripts/upgrade/shared-infrastructure-v1.0.4-upgrade.sql)

### Композиция (bundle)

- [document-registry-service-bundle.psql](scripts/bundle/document-registry-service-bundle.psql)

### Скрипты фиксированных данных и ролей (seed)

- [contract-party-approval-v1.sql](scripts/seeds/contract-party-approval-v1.sql) — фиксированный маршрут согласования.
- [independent-audit-cluster-roles.sql](scripts/seeds/independent-audit-cluster-roles.sql) — роли уровня кластера.
- [independent-audit-roles.sql](scripts/seeds/independent-audit-roles.sql) — роли и права в БД независимого аудита.

### Предложения (proposal)

Изолированные предложения по подключению, первоначальному администрированию и восстановлению имеют статус предварительных технических материалов, не миграций продуктивных БД:

- [client-access-activation-proposal.sql](scripts/proposal/client-access-activation-proposal.sql)
- [client-access-atomic-proposal.sql](scripts/proposal/client-access-atomic-proposal.sql)
- [initial-administration-coordination-proposal.sql](scripts/proposal/initial-administration-coordination-proposal.sql)
- [initial-administrator-assignment-proposal.sql](scripts/proposal/initial-administrator-assignment-proposal.sql)
- [administration-invitation-proposal.sql](scripts/proposal/administration-invitation-proposal.sql)
- [recovery-authority-proposal.sql](scripts/proposal/recovery-authority-proposal.sql)
