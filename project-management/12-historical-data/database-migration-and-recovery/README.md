# Безопасный перенос, переключение и восстановление БД — исторические механизмы

Сохранено для оценки применимости к действующей [модели Б3](../../06-decision-log/ADR-127-database-per-organization-and-microservice.md): отдельная хозяйственная БД на пару «организация × микросервис». Материалы описывают прежний вариант изоляции на уровне Tenant DB и не заменяют принятые ADR, PgBouncer, pgBackRest, модель ролей и процедуры миграции, не утверждают внедрение дополнительных технологий. Прежние критерии RTO/RPO, статусы PoC и результаты не являются измеренными характеристиками текущего прототипа.

## Материалы

- [Placement Registry — реестр размещения](05-tenant-placement-registry.md).
- [DB-side fencing и переключение](06-fencing-and-tenant-db-cutover.md).
- [API размещения, CAS и согласованность](07-tenant-placement-api-and-consistency.md).
- [Offline Consistent Copy, условный Online Copy + CDC, backup и Recovery Gate](08-tenant-db-migration-and-recovery.md).
- [Отзыв credentials, открытые соединения и изменение размещения](credential-revocation-and-cutover.md) — релевантные разделы исходного описания.
- [Исторические ADR 022, 023 и 026](historical-decisions.md).

## Вопросы для последующего анализа

- Как обобщить ключ tenant_id на (organization_id, service_id) с независимым размещением каждой БД и согласованной миграцией набора БД организации.
- Как сопоставить placement_version, fencing_epoch, CAS, drain, write guard и отозванные подключения с утверждённым каталогом хранения, PgBouncer session pooling и минимальными ролями Б3.
- Как применять Recovery Gate и проверку данных с текущим pgBackRest, WAL/PITR и независимым аудитом.
- Как доказать отсутствие одновременной записи в source/target и восстановление после отказа; отдельные PoC и приёмочные критерии обязательны до утверждения механизма.

[К историческим данным](../README.md)

- [Проверки переноса БД и fencing](verification-scenarios/README.md) — исторические проектные сценарии, не действующая программа.
