# Архитектурная проработка B2BPlatform

Рабочий раздел подготовки и согласования архитектуры. Принятые FR и ADR являются ограничениями. Предложения не считаются решениями до отдельного согласования.

## Пакеты
- [01. Архитектурная основа и C4](01-architecture-foundation.md)
- [02. DDD и модель данных](02-ddd-and-data-ownership.md)
- [03. Безопасность и изоляция](03-security-and-isolation.md)
- [04. Взаимодействие компонентов и надёжность](04-component-interactions-and-reliability.md)
- [05. Сквозное согласование и перечень решений](05-architecture-consolidation-and-decisions.md)
- [06. Предложение гибридной микросервисной архитектуры](06-hybrid-microservices-proposal.md) — 12 логических сервисов и схемы.
- [Схема совместного развёртывания](images/co-located-microservices-deployment.svg) — отдельные процессы/контейнеры на одном узле.
- [07. Сравнение моделей хранения тенантов](07-tenant-storage-options-comparison.md) — безопасность, эксплуатация, резервирование и восстановление.
- [Модель хранения Б3](images/per-organization-per-microservice-storage.svg) — отдельная БД для каждой пары «организация × микросервис».
- [ADR-129: отдельная PostgreSQL DB независимого аудита](../06-decision-log/ADR-129-independent-audit-postgresql-database-for-prototype.md) — принято для этапа 0.
- [ADR-130: минимальная модель Person–Employee–Employment–User–Account](../06-decision-log/ADR-130-minimal-person-user-account-model-for-prototype.md) — принято для этапа 0.
- [ADR-131: версия и сериализация отзыва доступа](../06-decision-log/ADR-131-versioned-serialized-client-access-revocation.md) — принято для прототипа.
- [ADR-132: подтверждение аудита критических операций прототипа](../06-decision-log/ADR-132-audit-acknowledgement-policy-for-prototype.md) — принято.
- [ADR-133: минимальные межсервисные контракты прототипа](../06-decision-log/ADR-133-minimal-interservice-contracts-for-prototype.md) — принято.
- [08. Согласованная архитектурная основа прототипа](08-prototype-architecture-baseline.md) — свод DEC-ARCH-01–10, 12 микросервисов и проверки T-01–T-14.
- [09. T-01 — анализ изоляции хранилищ Б3](09-t01-storage-isolation-analysis.md) — архитектурная основа подготовлена к техническому проектированию прототипа; минимальный доступ к PostgreSQL, каталог Tenant Lifecycle Service и проверки T01-01–T01-10; стендовые испытания не выполнены.
- [10. T-02 — жизненный цикл БД организации](10-t02-tenant-database-lifecycle.md) — правила создания, готовности и последующих переходов БД тенанта.
- [11. T-03 — управление размещением и доступностью БД](11-t03-database-placement-management.md) — регистрация, получение сведений о размещении и поведение при недоступности.
- [12. T-04 — резервирование и восстановление БД](12-t04-database-backup-and-restore.md) — ежедневная резервная копия, WAL/PITR и независимое восстановление БД Б3.
- [13. T-05 — миграции структуры БД](13-t05-database-schema-migrations.md) — владение миграциями, применение версий и обработка ошибок для прототипа.
