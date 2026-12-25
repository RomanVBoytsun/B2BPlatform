# 06.26. Стандарт физической модели PostgreSQL

## 1. Назначение

Общий стандарт перехода от логической модели к физическим схемам PostgreSQL 18.7 для 12 сервисов. Не заменяет ADR-127 и профильные документы ролей, PgBouncer, provisioning и Migration Bundle.

## 2. База данных и схема

- Для каждой реально используемой пары organization_id + service_id создаётся отдельная БД по Б3.
- Внутри БД предметного сервиса используются схемы app для таблиц домена и infra для Outbox/Inbox и служебных объектов.
- Физические структуры infra определяются единым версионируемым DDL-шаблоном ADR-144; шаблон применяется отдельно к каждой БД organization_id + service_id и не создаёт общих runtime-таблиц.
- Central Owner DB, Owner Business DB, Independent Audit DB и Keycloak DB разделены.
- Не создавать общую БД всех микросервисов.
- Не использовать межсервисные FK.
- Внешние идентификаторы хранятся как UUID и проверяются через API/событийный контракт владельца.

## 3. Именование

- Таблицы и колонки: snake_case.
- Первичные ключи: <entity>_id.
- Внешние ссылки: <entity>_id с явным owner domain.
- Временные метки: created_at, updated_at, occurred_at, effective_from, effective_to по смыслу.
- Ограничения: pk_<table>, fk_<table>_<ref>, uq_<table>_<columns>, ck_<table>_<rule>.
- Индексы: ix_<table>_<columns>.

## 4. Типы

| Семантика | PostgreSQL |
|---|---|
| Идентификаторы | uuid |
| Дата без времени | date |
| Момент времени | timestamptz |
| Денежные значения, если появятся в будущем объёме | numeric(p,s), не float |
| Фиксированные коды/состояния | text + CHECK или PostgreSQL enum после оценки миграционной совместимости |
| Свободный текст | text с ограничением длины на уровне приложения/БД при наличии требования |
| Логический признак | boolean |
| Счётчики/версии | bigint/integer с ограничением неотрицательности |
| JSON | jsonb только для действительно вариативных payload/снимков, не вместо реляционной модели |

Не использовать timestamp without time zone для абсолютного времени. Не использовать float/double для точных числовых значений.

## 5. Обязательные ограничения

- NOT NULL для обязательных атрибутов.
- UNIQUE для глобальной идентичности, одного тенанта на organization_id, уникальных номеров и idempotency keys в пределах определённой области.
- CHECK для фиксированных состояний и взаимоисключающих дат/состояний.
- Индексы для всех FK и подтверждённых сценариев поиска.
- Для истории статусов/аудита не применять каскадное удаление.
- Уникальные ограничения должны обеспечивать конкурентную корректность, а не только предварительную проверку в приложении.
- Для nullable valid_to отсутствие значения означает бессрочность; не подменять специальной датой.

## 6. Транзакции и concurrency

- Локальная бизнес-операция и Outbox — одна транзакция.
- Inbox и локальный эффект consumer — одна транзакция.
- Нумерация — атомарная; предварительный SELECT MAX(number)+1 запрещён.
- Изменение версии объекта выполняется optimistic concurrency; точный механизм един для сервисов.
- Сложные распределённые процессы не оборачиваются в общую транзакцию между БД.
- Повторные операции обрабатываются через идемпотентный ключ/бизнес-уникальность.

## 7. Пример физической схемы

Пример иллюстрирует стиль, не является полной миграцией:

```sql
CREATE TABLE app.organization (
    organization_id uuid PRIMARY KEY,
    subject_type text NOT NULL,
    country_code text NOT NULL,
    registration_key text NOT NULL,
    inn text NOT NULL,
    legal_name text NOT NULL,
    legal_address text NOT NULL,
    created_at timestamptz NOT NULL,
    updated_at timestamptz NOT NULL,
    CONSTRAINT ck_organization_subject_type
        CHECK (subject_type IN ('LEGAL_ENTITY', 'SOLE_PROPRIETOR')),
    CONSTRAINT uq_organization_registration
        UNIQUE (country_code, subject_type, registration_key)
);
```

Перед применением уникальность должна быть сверена с реальными правилами FR-001–004 и форматом регистрационных ключей. Если глобальный идентификатор допускает иной тип субъекта/ключа, ограничение уточняется до миграции.

## 8. Миграции и роли

- Runtime роль не владеет объектами и не выполняет DDL.
- Service Migrator выполняет EF Core Migration Bundle.
- Provisioner использует отдельную ограниченную provisioning identity.
- Секреты не помещаются в connection string в Git или образ.
- Каждая миграция проверяется на пустой БД и обновление с предыдущей версии.
- Деструктивные миграции выполняются только по согласованной процедуре с резервной копией и проверкой восстановления.

## 9. Единая инфраструктурная DDL-модель

Канонический шаблон: [shared-infrastructure-v1.0.2.sql](sql/shared-infrastructure-v1.0.2.sql), версия 1.0.2, по ADR-144.

- Шаблон задаёт структуры `infra.outbox_event`, `infra.outbox_delivery`, `infra.inbox_event` и `infra.idempotency_record`. В Outbox сохраняется envelope 06.25: `event_type`, integer `schema_version`, `producer_service_id`, `aggregate_type`, `aggregate_id`, `aggregate_version` (PostgreSQL bigint), `operation_id`, `correlation_id`, `causation_id`, organization/tenant scope и минимальный payload. Для `aggregate_version` действует ограничение `CHECK (aggregate_version >= 1)`, согласованное с Event Envelope v1.
- Полный шаблон v1.0.2 создаёт стандартные таблицы Outbox, Outbox delivery, Inbox и Idempotency-Key в локальной БД сервиса; сервис использует только применимые компоненты. Версия шаблона фиксируется в составе Migration Bundle.
- Применение выполняется отдельно внутри каждой БД organization_id + service_id. Таблицы не разделяются между организациями или микросервисами.
- Общей инфраструктурной БД и межсервисного доступа к infra-таблицам нет; ADR-127 и ADR-128 сохраняют силу.
- Состав используемых компонентов определяется ролью сервиса как publisher, consumer и/или владельца идемпотентных команд.
- Новая версия шаблона выпускается отдельно; несовместимые изменения требуют согласованного перехода и миграций потребителей.
- Интервалы повторов, retention, параметры claim/locking, число worker и правила quarantine не задаются шаблоном.

## 10. Артефакты каждого сервиса

ERD; data dictionary; SQL DDL/EF Core model; индексы и ограничения; Migration Bundle; тесты целостности и конкурентности; проверка DB runtime/migrator/provisioner; проверка резервирования и восстановления.
