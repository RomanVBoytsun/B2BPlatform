# Проверки переноса БД и fencing

**Граница применимости:** проектный кандидат, не действующее решение прототипа. `placement_key` означает пару `(organization_id, service_id)`, а не идентификатор тенанта; Tenant DB в описании означает БД конкретной пары. Жизненный цикл организации/тенанта остаётся отдельным от размещения. Каталог принадлежит Tenant Lifecycle Service. Отдельная LOGIN identity на эпоху, WriteGuard, выдача credentials, управление пулами и offline/online перенос требуют проверки совместимости с ADR-127/135/136 и PgBouncer session pooling; они не заменяют действующую runtime-роль на микросервис. Численные RTO/RPO и критерии PoC — кандидаты, не утверждённые показатели. Для восстановления проверить применимость pgBackRest и WAL/PITR.

Два самостоятельных проекта PoC-MOVE-01 и PoC-FENCE-01 с условиями выполнения, сценариями гонок, проверки отказов и критериями доказательств.

- [PoC-MOVE-01 — перенос Tenant DB между DB targets](poc-tenant-db-migration.md)
- [PoC-FENCE-01 — проверка PostgreSQL DB-side WriteGuard и fencing](poc-writeguard-fencing.md)

[К историческим моделям](../README.md)
