# Безопасный перенос, переключение и восстановление БД — исторические механизмы

## Материалы

- [Placement Registry — реестр размещения](05-tenant-placement-registry.md).
- [DB-side fencing и переключение](06-fencing-and-tenant-db-cutover.md).
- [API размещения, CAS и согласованность](07-tenant-placement-api-and-consistency.md).
- [Offline Consistent Copy, условный Online Copy + CDC, backup и Recovery Gate](08-tenant-db-migration-and-recovery.md).
- [Отзыв credentials, открытые соединения и изменение размещения](credential-revocation-and-cutover.md) — релевантные разделы исходного описания.

## Вопросы для последующего анализа

- Как обеспечить независимое размещение каждой пары (organization_id, service_id) и согласованную миграцию набора БД организации.
- Как проверить совместимость отдельной LOGIN identity на эпоху с действующей runtime-ролью на микросервис (ADR-127/136), а также сопоставить placement_version, fencing_epoch, CAS, drain, write guard и отозванные подключения с утверждённым каталогом хранения, PgBouncer session pooling и минимальными ролями Б3.
- Как применять Recovery Gate и проверку данных с текущим pgBackRest, WAL/PITR и независимым аудитом.
- Как доказать отсутствие одновременной записи в source/target и восстановление после отказа; отдельные PoC и приёмочные критерии обязательны до утверждения механизма.

[К историческим данным](../README.md)

- [Проверки переноса БД и fencing](verification-scenarios/README.md).
