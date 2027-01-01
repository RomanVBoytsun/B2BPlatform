# ADR-144. Единая версионируемая DDL-модель инфраструктурных таблиц

[← Журнал согласованных решений (ADR)](README.md)

- **Дата:** 2026-12-18
- **Статус:** Принято Заказчиком
- **Решение:** Использовать единый версионируемый DDL-шаблон Outbox/Inbox/Idempotency-Key, который применяется отдельно внутри собственной БД каждого микросервиса и организационного storage scope.

## Контекст

ADR-127 устанавливает отдельную БД для каждой используемой пары organization_id + service_id. ADR-128 требует локального Outbox в одной транзакции с бизнес-изменением и атомарного Inbox с бизнес-эффектом получателя; общей runtime-таблицы Outbox/Inbox для всех сервисов и организаций быть не должно. 06.7 устанавливает общий контракт идемпотентности команд, а [07.03.01. Общая организация хранилищ](../../docs/07-technical-specification/07.03-data-and-storage/07.03.01-storage-organization.md) — стандарт физической модели PostgreSQL.

При подготовке 06.S08 обнаружено отсутствие единого физического DDL-контракта для инфраструктурных таблиц. Независимые определения в каждом сервисе создавали бы риск расхождения структуры и ограничений.

## Принятое решение

1. На дату решения каноническая версия общей инфраструктурной DDL-модели — [v1.0.2](../../docs/07-technical-specification/07.03-data-and-storage/scripts/shared-infrastructure-v1.0.2.sql).
2. Шаблон определяет единые структуры `infra.outbox_event`, `infra.outbox_delivery`, `infra.inbox_event` и `infra.idempotency_record`, их ключи, ограничения и индексы.
3. DDL-шаблон применяется отдельно к каждой БД пары organization_id + service_id. Таблицы физически принадлежат соответствующей БД и сервису.
4. Общей runtime-БД, общей таблицы для нескольких сервисов/организаций и межсервисного доступа к инфраструктурным таблицам не создаётся. Это сохраняет ADR-127 и ADR-128.
5. Полный шаблон v1.0.2 разворачивает стандартные таблицы Outbox, Outbox delivery, Inbox и Idempotency-Key в собственной БД сервиса. Сервис использует только применимые компоненты; наличие локальной неиспользуемой таблицы не даёт доступа к данным другого сервиса и не меняет владение.
6. Версия 1.0.1 уточнила тип `schema_version` как integer и привела сохраняемый Outbox envelope к полям 06.25 (`aggregate_type`, `operation_id`, `tenant_id`). Версия 1.0.2 устанавливает для `aggregate_version` ограничение `>= 1`, согласованное с общим Event Envelope и схемами событий. Версии 1.0.0 и 1.0.1 сохраняются как исторические редакции. Для существующих БД предусмотрен upgrade script `shared-infrastructure-v1.0.2-upgrade.sql`: перед изменением ограничения он проверяет отсутствие строк с `aggregate_version < 1` и останавливается при их наличии. Сервисные миграции фиксируют используемую версию; несовместимые изменения не применяются без согласованного перехода.
7. Общая модель не определяет конкретные интервалы повторов, retention, число worker, алгоритм claim/locking или параметры quarantine; эти детали остаются в пределах ADR-128 и спецификаций сервисов.
8. Runtime role не получает DDL-права. Применение выполняется Service Migrator согласно [07.06.04. Миграции БД и EF Core Migration Bundle](../../docs/07-technical-specification/07.06-implementation-requirements/07.06.04-database-migrations-and-ef-core-bundle.md).

## Актуализация версии

Согласованная действующая модель [07.03.02](../../docs/07-technical-specification/07.03-data-and-storage/07.03.02-shared-infrastructure-model.md) использует [DDL v1.0.4](../../docs/07-technical-specification/07.03-data-and-storage/scripts/shared-infrastructure-v1.0.4.sql) и [upgrade v1.0.3→v1.0.4](../../docs/07-technical-specification/07.03-data-and-storage/scripts/shared-infrastructure-v1.0.4-upgrade.sql) для локального барьера и защищённых процедур доставки. Предыдущие [v1.0.0](../../docs/07-technical-specification/07.03-data-and-storage/scripts/shared-infrastructure-v1.sql), [v1.0.1](../../docs/07-technical-specification/07.03-data-and-storage/scripts/shared-infrastructure-v1.0.1.sql), v1.0.2 и [v1.0.3](../../docs/07-technical-specification/07.03-data-and-storage/scripts/shared-infrastructure-v1.0.3.sql) сохраняются для трассируемости; правило локального владения не изменяется. Исполнимость актуального DDL не подтверждается миграцией ADR.

## Последствия

- Все сервисы используют совместимый физический контракт инфраструктурных механизмов.
- Outbox/Inbox и idempotency остаются в собственной БД сервиса; изоляция ADR-127 сохраняется.
- Обновление инфраструктурной модели требует версионирования и координации сервисных миграций.
- Сервисы используют только необходимые компоненты; общий DDL не означает общей БД или общего владельца данных.

## Проверяемые условия

1. Шаблон можно применить к пустой PostgreSQL 18.7 DB.
2. Тот же шаблон независимо применяется к двум разным сервисным БД; физические таблицы и данные не пересекаются.
3. Бизнес-изменение и Outbox фиксируются одной локальной транзакцией.
4. Inbox и бизнес-эффект фиксируются одной локальной транзакцией.
5. Повтор event_id не дублирует эффект.
6. Повтор Idempotency-Key с тем же fingerprint возвращает исходный результат; с другим fingerprint даёт конфликт.
7. Ни одна runtime identity одного сервиса не имеет доступа к infra-таблицам БД другого сервиса.

## Связанные материалы

- [ADR-127 — отдельная БД на организацию и микросервис](ADR-127-database-per-organization-and-microservice.md)
- [ADR-128 — PostgreSQL Outbox/Inbox и .NET Workers](ADR-128-postgresql-outbox-inbox-workers-for-prototype.md)
- [ADR-133 — минимальные контракты межсервисного взаимодействия](ADR-133-minimal-interservice-contracts-for-prototype.md)
- [06.7 — общие правила проектирования API-контрактов](../../docs/07-technical-specification/07.04-api-and-integration-contracts/README.md)
- [07.03.02. Общая инфраструктурная модель данных](../../docs/07-technical-specification/07.03-data-and-storage/07.03.02-shared-infrastructure-model.md)
- [Канонический DDL-шаблон v1.0.2](../../docs/07-technical-specification/07.03-data-and-storage/scripts/shared-infrastructure-v1.0.2.sql)
- [Миграция с v1.0.1 на v1.0.2](../../docs/07-technical-specification/07.03-data-and-storage/scripts/shared-infrastructure-v1.0.2-upgrade.sql)
