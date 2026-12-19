# Исторические архитектурные решения по переносу БД

**Статус:** исторический материал для анализа, не действующее решение. Прежняя модель Tenant DB должна быть адаптирована к ключу «организация × микросервис» модели Б3; прежние статусы, технологии и критерии испытаний не утверждают их применимость или фактическую реализацию. [Содержание и действующие ограничения](README.md).

Исходный SHA-256: `da3055ca9f3220221be1724e3fff9146175e9dfc6337d6dd83e86f1253232511`.

## ADR-022 — Tenant Placement Registry и управление размещением тенантов

**Статус:** Accepted — логическое архитектурное решение; физическая схема и реализация не подтверждены.

**Дата фиксации:** 2026-12-06.

### Контекст

Платформе требуется авторитетно определять, в какой Tenant DB размещены данные конкретного tenant_id, какая версия размещения актуальна и какая эпоха имеет право записи. Размещение не должно становиться клиентским параметром или источником произвольных DB endpoints.

### Решение

1. Tenant Placement Registry является модулем Tenant Lifecycle внутри Platform Management API и хранится в Central Owner DB.
2. Отдельный физический микросервис и отдельная БД для Registry этим решением не вводятся.
3. Tenant DB Resolver и Credential Issuer получают placement только через защищённый внутренний API; прямое чтение Central Owner DB запрещено.
4. На tenant_id существует одна актуальная запись размещения; история версий неизменяема для штатных прикладных ролей.
5. Registry хранит tenant_id, db_target_id, placement_version, fencing_epoch, placement_state и ссылки на операцию/доказательства, но не credentials и не connection strings.
6. Изменения выполняются явными командами с idempotency key, ожидаемыми версиями, compare-and-swap (сравнение и условное обновление), конкурентным контролем и Outbox.
7. Registry не объявляет source DB fenced по факту команды Freeze; требуется прямое подтверждение DB-side fence.

### Последствия

- Platform Management API — единственный авторитетный владелец placement.
- Resolver не может выбирать произвольную БД и не полагается на устаревший кэш для новой записи.
- Неизвестное/конфликтующее состояние приводит к fail-closed (отказу при неопределённости).
- OpenAPI 3.1 и физическая ER-модель разрабатываются отдельно.
- Конкурентность, транзакции и Outbox требуют технической детализации и испытаний.

### Не входит в решение

Физическое число кластеров, PostgreSQL HA manager, схема таблиц, индексы, API DTO, TTL кэша и production-топология.

### Связанные документы

- [Tenant Placement Registry](05-tenant-placement-registry.md)
- [Tenant Placement API и согласованность](07-tenant-placement-api-and-consistency.md)
- [Перенос Tenant DB и восстановление](08-tenant-db-migration-and-recovery.md)
- Workload Identity
- VT-36


Исходный SHA-256: `ec8c14d99b39e55e25c017a81d0663fea67b09f185f38b1dcd8373bb9add56a7`.

## ADR-023 — DB-side Fencing и безопасное переключение Tenant DB

**Статус:** Accepted — логический механизм; PostgreSQL PoC и реализация не подтверждены.

**Дата фиксации:** 2026-12-06.

### Контекст

При переносе Tenant DB старый процесс может сохранять открытое PostgreSQL-соединение и прежние credentials. Одного обновления Registry, отзыва секрета или инвалидирования connection pool недостаточно для доказательства запрета записи.

### Решение

1. Для каждого tenant_id, db_target_id и fencing_epoch применяется отдельная PostgreSQL LOGIN identity, уникальная в пределах PostgreSQL instance/cluster.
2. В каждой Tenant DB действует защищённый DB-side WriteGuard (проверка права записи внутри БД), который использует аутентифицированный session_user и актуальное состояние TenantWriteFence.
3. Проверка записи и бизнес-изменение выполняются в одной транзакции; guard удерживает блокировку строки fence до завершения транзакции.
4. Cutover получает конфликтующую блокировку той же строки, ждёт ранее допущенные транзакции, отключает старую эпоху и фиксирует fence.
5. Target получает право записи только после подтверждения source fence, проверки данных, публикации новой placement version и активации новой LOGIN identity.
6. При неопределённости обе стороны остаются закрыты для записи. Dual-write и автоматический rollback после source fence запрещены.
7. Runtime identity не владеет служебными объектами guard и не может обходить его привилегиями владельца, администратора или replication.

### Последствия

- Смена пароля той же LOGIN role не считается fencing.
- Отзыв credentials и закрытие пулов дополняют, но не заменяют DB-side guard.
- Точная SQL-реализация, уровни изоляции, покрытие всех writable объектов, partitioning, COPY, HA и производительность требуют PoC-FENCE-01.
- Защита не распространяется на злонамеренный PostgreSQL superuser/администратора хоста; эти риски ограничиваются отдельной моделью привилегий и аудитом.

### Связанные документы

- [Fencing и переключение Tenant DB](06-fencing-and-tenant-db-cutover.md)
- [Tenant Placement Registry](05-tenant-placement-registry.md)
- Service Identity и PostgreSQL roles
- PoC-FENCE-01
- VT-36-J


Исходный SHA-256: `d1715becad9cd503cdec55a2c7ee9db0864bb4790424e9330064650650e23f1d`.

## ADR-026 — Tenant DB Placement Migration и восстановление

**Статус:** Accepted — профиль Prototype; Online CDC и инструменты миграции не выбраны/не проверены.

**Дата фиксации:** 2026-12-06.

### Контекст

Перемещение Tenant DB между DB targets должно сохранять tenant_id и подтверждённые бизнес-данные, не допускать dual-write, утечки между тенантами или одновременного права записи у source и target. Перенос размещения, миграция схемы и disaster recovery — разные операции.

### Решение

1. Для Prototype обязателен Offline Consistent Copy (согласованная копия с остановкой бизнес-записи): freeze/drain, source fence, database-scoped backup/copy, restore target, validation, Registry CAS, target activation новой fencing_epoch и resume.
2. Online Copy + CDC (онлайн-копирование с захватом изменений) остаётся условным будущим режимом для MVP/Production и допускается только после отдельного PoC, подтверждающего транзакционные границы, полноту объектов и ограничения DDL/sequence/large objects/partitioning.
3. Target не принимает бизнес-запись до завершения validation, публикации placement и активации нового fence.
4. После source fence автоматический rollback запрещён; восстановление выполняется отдельной recovery operation с новой эпохой.
5. Backup/restore, schema migration, placement migration, reactivation и decommissioning остаются разными жизненными циклами.
6. Для восстановления действующего тенанта сохраняется Recovery Gate; восстановленная копия не активирует старые credentials и fencing_epoch.

### Последствия

- Prototype допускает временную недоступность записи ради доказуемой целостности.
- Инструменты backup/restore, совместимость PostgreSQL, критерии сверки, retention и допустимые окна простоя требуют PoC-MOVE-01 и PoC-5.
- RTO ≤ 4 ч / RPO ≤ 1 ч остаются критериями исходного PoC-5, а не измеренными SLA.

### Связанные документы

- [Перенос Tenant DB и восстановление](08-tenant-db-migration-and-recovery.md)
- [Tenant Placement Registry](05-tenant-placement-registry.md)
- [Fencing и переключение Tenant DB](06-fencing-and-tenant-db-cutover.md)
- PoC-MOVE-01
- PoC-5
