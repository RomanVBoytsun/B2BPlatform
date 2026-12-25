# 06.1. PostgreSQL: роли, права и подготовка БД

- **Статус:** техническая модель для прототипа; требует стендовой проверки.
- **Область:** PostgreSQL 18.7, модель Б3, PgBouncer, provisioning и EF Core migration bundle.
- **Архитектурные основания:** ADR-127, ADR-135, ADR-136, ADR-137; T-01, T-02, T-03, T-05.
- **Граница:** документ описывает минимальную техническую реализацию согласованных решений. Он не вводит новые пользовательские функции и не расширяет прототип.

## 1. Базовая модель

Для каждой пары `organization_id + service_id` создаётся отдельная БД. Внутри одного микросервиса используется единый набор сервисных ролей; runtime-учётная запись имеет права только на БД этого микросервиса. Это сохраняет принятое упрощение прототипа: компрометация сервисной runtime/migrator/provisioner-учётной записи может затронуть несколько организационных БД одного микросервиса, но не БД других сервисов.

PgBouncer используется только для runtime-подключений. Provisioning и migration bundle подключаются напрямую к PostgreSQL с отдельными учётными записями. Выбор БД выполняется серверным кодом после проверки доверенного `organization_id` и собственного `service_id`; клиент не задаёт имя БД, пользователя или connection string.

Выделенная глобальная БД Workforce создаётся один раз как платформенная service-owned БД, отдельно от provisioning Б3. Доступ получают только роли Workforce по существующей модели ADR-136; PUBLIC CONNECT отзывается, runtime не получает DDL. Имя задаётся доверенной конфигурацией, не organization_id. Включение в backup inventory обязательно.

## 2. Именование

Имена ниже — шаблон. Фактические короткие коды микросервисов задаются централизованным справочником конфигурации прототипа.

| Объект | Шаблон | Пример назначения |
|---|---|---|
| Владелец схемы и БД | `svc_<code>_owner` | `NOLOGIN`, отдельный для микросервиса |
| Provisioner | `svc_<code>_provisioner` | `LOGIN`, только создание БД сервиса |
| Migrator | `svc_<code>_migrator` | `LOGIN`, применение миграций сервиса |
| Runtime | `svc_<code>_runtime` | `LOGIN`, штатные DML-операции |
| Backup Agent | `pg_backup_agent` | Отдельная роль pgBackRest по ADR-138 |
| БД организации | `b2b_<code>_<organization_uuid_hex>` | Физическое имя из доверенной пары Б3 |

Имя БД генерируется сервером. `<code>` — короткий фиксированный код микросервиса; `organization_uuid_hex` — UUID организации без дефисов. Имена укладываются в ограничение PostgreSQL на длину идентификатора. Значение не принимается от клиента. Перед созданием проверяются допустимый код сервиса, формат UUID и соответствие записи каталога.

## 3. Роли кластера

Роли создаются инфраструктурным Cluster Admin один раз для каждого микросервиса. Пароли и SCRAM-секреты задаются отдельно через защищённый канал; реальные секреты не записываются в SQL-файлы, Git или журналы.

```sql
-- Пример для условного микросервиса ctr.
-- Выполняется Cluster Admin в административной БД.

CREATE ROLE svc_ctr_owner
    NOLOGIN NOINHERIT
    NOSUPERUSER NOCREATEDB NOCREATEROLE
    NOREPLICATION NOBYPASSRLS;

CREATE ROLE svc_ctr_provisioner
    LOGIN NOINHERIT
    NOSUPERUSER CREATEDB NOCREATEROLE
    NOREPLICATION NOBYPASSRLS
    CONNECTION LIMIT 3;

GRANT svc_ctr_owner TO svc_ctr_provisioner
    WITH INHERIT FALSE, SET TRUE;

CREATE ROLE svc_ctr_migrator
    LOGIN NOINHERIT
    NOSUPERUSER NOCREATEDB NOCREATEROLE
    NOREPLICATION NOBYPASSRLS
    CONNECTION LIMIT 3;

GRANT svc_ctr_owner TO svc_ctr_migrator
    WITH INHERIT FALSE, SET TRUE;

CREATE ROLE svc_ctr_runtime
    LOGIN NOINHERIT
    NOSUPERUSER NOCREATEDB NOCREATEROLE
    NOREPLICATION NOBYPASSRLS;
```

Принцип членства: Provisioner и Migrator не наследуют права владельца автоматически (`INHERIT FALSE`), но могут временно принять роль владельца (`SET TRUE`). Runtime не состоит в ролях Owner или Migrator.

## 4. Создание БД

1. Tenant Lifecycle Service определяет обязательную пару Б3, проверяет состояние тенанта и инициирует provisioning соответствующего микросервиса.
2. Provisioning-операция получает доверенные `organization_id` и собственный `service_id`; имя БД вычисляет сервер. Запрос с чужим `service_id`, произвольным именем БД или адресом подключения отклоняется.
3. Provisioner подключается напрямую к PostgreSQL к служебной БД `postgres` и выполняет создание вне транзакции.
4. БД создаётся с владельцем Service Owner. Для этого Provisioner должен иметь право `CREATEDB` и членство `SET TRUE` в целевой роли владельца. Сам Provisioner не выполняет `SET ROLE` перед `CREATE DATABASE`: команда выполняется под Provisioner, который имеет `CREATEDB`, а параметр `OWNER` назначает Service Owner.
5. Используется `TEMPLATE template0`, чтобы не переносить локальные пользовательские объекты из `template1`.
6. Если БД уже существует, операция не пересоздаёт её и не меняет владельца автоматически. Она проверяет имя, владельца и состояние; несовпадение приводит к контролируемой ошибке и разбору.
7. После создания запускается отдельная операция начальной настройки БД и затем migration bundle. Tenant Lifecycle Service регистрирует размещение как готовое только после подтверждения миграций и проверки штатного подключения.

```sql
-- Выполняется Provisioner в БД postgres, вне транзакционного блока.
-- Имя и owner предварительно сформированы и проверены сервером.
CREATE DATABASE b2b_ctr_4c1a6f5e2d7b4a9c8f0e1d2c3b4a5f6e
    OWNER svc_ctr_owner
    TEMPLATE template0;
```

`CREATE DATABASE` не допускается выполнять внутри транзакционного блока. PostgreSQL требует `CREATEDB` у выполняющей роли и возможность `SET ROLE` к целевому владельцу при назначении другого owner. См. [CREATE DATABASE](https://www.postgresql.org/docs/18/sql-createdatabase.html) и [членство ролей](https://www.postgresql.org/docs/18/role-membership.html).

## 5. Первичная настройка новой БД

После создания БД отдельная операция подключения выполняется от Service Migrator напрямую к PostgreSQL. В параметрах Npgsql задаётся начальная роль Service Owner. Это позволяет migration/bootstrap-процессу создавать объекты от имени владельца, сохраняя `session_user` равным Migrator.

Пример параметров подключения:

```text
Host=<postgres-host>;Port=5432;Database=<db-name>;
Username=svc_ctr_migrator;Password=<secret>;
Pooling=false;Options=-c role=svc_ctr_owner
```

Секрет Migrator поступает из защищённого хранилища. Параметр `role` и имя целевой роли задаются только доверенной конфигурацией deployment job, не клиентским вводом. Перед применением bundle проверяются `session_user` и `current_user`: ожидаются Migrator и Service Owner соответственно. Возможность использования `Options=-c role=...` проверяется на PostgreSQL 18.x и закреплённой версии Npgsql.

Первичная настройка выполняется в целевой БД:

```sql
-- Текущий effective role: svc_ctr_owner.

REVOKE CONNECT, TEMPORARY ON DATABASE b2b_ctr_4c1a6f5e2d7b4a9c8f0e1d2c3b4a5f6e FROM PUBLIC;
GRANT CONNECT ON DATABASE b2b_ctr_4c1a6f5e2d7b4a9c8f0e1d2c3b4a5f6e
    TO svc_ctr_runtime, svc_ctr_migrator;

REVOKE CREATE ON SCHEMA public FROM PUBLIC;

CREATE SCHEMA app AUTHORIZATION svc_ctr_owner;
CREATE SCHEMA infra AUTHORIZATION svc_ctr_owner;

REVOKE ALL ON SCHEMA infra FROM PUBLIC;
GRANT USAGE ON SCHEMA app TO svc_ctr_runtime;

ALTER DEFAULT PRIVILEGES FOR ROLE svc_ctr_owner
    REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

ALTER DEFAULT PRIVILEGES FOR ROLE svc_ctr_owner IN SCHEMA app
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO svc_ctr_runtime;

ALTER DEFAULT PRIVILEGES FOR ROLE svc_ctr_owner IN SCHEMA app
    GRANT USAGE, SELECT ON SEQUENCES TO svc_ctr_runtime;
```

Дополнительные правила:

- Runtime не получает `CREATE` в прикладных схемах, `TEMPORARY` на уровне БД, права владения объектами, `TRUNCATE`, `TRIGGER` или административные атрибуты.
- Выполнение пользовательских функций предоставляется Runtime только явно, если оно требуется конкретному микросервису.
- Таблицы и последовательности, существовавшие до настройки default privileges, получают явные grants отдельно. Default privileges действуют только на объекты, которые впоследствии создаёт указанная роль-владелец.
- `__EFMigrationsHistory` размещается в схеме `infra`, недоступной Runtime. При конфигурации EF Core указывается `MigrationsHistoryTable("__EFMigrationsHistory", "infra")`.
- Прикладные таблицы размещаются в схеме `app`; модель EF Core использует `HasDefaultSchema("app")`.

## 6. Применение миграций

1. Для каждого микросервиса собирается собственный EF Core migration bundle (ADR-137).
2. Bundle запускается одноразовым процессом напрямую к PostgreSQL с учётной записью Service Migrator и начальной ролью Service Owner. Через PgBouncer миграции не выполняются.
3. Release job получает обязательный перечень БД от Tenant Lifecycle Service и запускает bundle для каждой БД последовательно.
4. Источник применённых миграций — `infra.__EFMigrationsHistory` в конкретной БД. Повторный запуск bundle не применяет уже завершённые миграции повторно.
5. После обхода всего обязательного списка новая версия включается только при успешном результате по всем БД; при ошибке действует ADR-134.
6. Runtime-приложение не вызывает `Database.Migrate()` и не получает пароль Migrator.

## 7. Подключение Runtime через PgBouncer

- PgBouncer принимает только внутренние подключения от серверных компонентов; публичный маршрут к нему не создаётся.
- Используется `pool_mode=session`; для подключений Npgsql через PgBouncer задано `Pooling=false`.
- Клиентское имя БД не используется. Сервер получает логическое имя размещения из Tenant Lifecycle Service и формирует подключение по фиксированному адресу PgBouncer и собственной runtime-роли.
- PgBouncer не подменяет пользователя на общий backend-user. PostgreSQL видит исходную runtime-роль микросервиса.
- `auth_type=scram-sha-256`; `auth_file` содержит SCRAM-секреты, соответствующие SCRAM-секретам PostgreSQL. При использовании SCRAM-секретов они должны совпадать на стороне PgBouncer и PostgreSQL.
- Для прикладных БД `CONNECT` и `TEMPORARY` отозваны у `PUBLIC`; `CONNECT` выдан только разрешённым ролям.
- Секреты `auth_file` хранятся вне репозитория и имеют ограниченные права файловой системы. Ротация синхронно обновляет PostgreSQL и PgBouncer.

См. [ADR-135](../project-management/06-decision-log/ADR-135-pgbouncer-postgresql-pooler-for-prototype.md) и [документацию PgBouncer](https://www.pgbouncer.org/config). SCRAM-секреты в PgBouncer должны быть идентичны backend-секретам, если PgBouncer аутентифицирует клиента и подключается к PostgreSQL от имени того же пользователя.

## 8. Ограничения полномочий и принятый риск

1. Provisioner имеет кластерное `CREATEDB`, которое PostgreSQL не ограничивает шаблоном имени БД. Поэтому проверка разрешённой пары Б3 обязательна в доверенном provisioning-коде.
2. Provisioner и Migrator могут принять Service Owner своего микросервиса. Поскольку эта роль владеет БД микросервиса для разных организаций, эти технические учётные записи обладают owner-level полномочиями в пределах БД данного сервиса. Это упрощение прототипа; оно не даёт доступа к БД других микросервисов.
3. Секреты Provisioner и Migrator не передаются Tenant Lifecycle Service, пользовательским API или Runtime. Доступ к ним имеет только соответствующая внутренняя операция/релизный процесс.
4. Для более строгого ограничения полномочий в дальнейшем можно перейти к owner/migrator ролям на каждую пару Б3, но это увеличит число ролей и сложность provisioning. В прототипе такое усложнение не вводится.

## 9. Проверки технической модели

| ID | Проверка | Ожидаемый результат |
|---|---|---|
| PG-01 | Provisioner создаёт БД с Service Owner | БД создаётся; владелец — Service Owner; транзакционный блок не используется |
| PG-02 | Provisioner пытается создать БД для чужого service_id | Запрос отклонён до DDL |
| PG-03 | Provisioner подключается к организационной БД без смены роли | Отказ по CONNECT; подключение с `Options=-c role=svc_<code>_owner` возможно только в доверенной provisioning-операции и даёт полномочия Service Owner в пределах БД этого микросервиса |
| PG-04 | Migrator подключается с `Options=-c role=...` | `session_user` — Migrator, `current_user` — Service Owner |
| PG-05 | Runtime пытается выполнить DDL | Отказ PostgreSQL |
| PG-06 | Runtime пытается подключиться к БД другого микросервиса | Отказ по CONNECT |
| PG-07 | Runtime пытается использовать `infra.__EFMigrationsHistory` | Отказ по правам схемы |
| PG-08 | Новая таблица создаётся миграцией | Default privileges выдают только предусмотренные DML-права Runtime |
| PG-09 | Повторное создание существующей БД | БД не удаляется и не пересоздаётся; выполняется проверка владельца и состояния |
| PG-10 | Повторный запуск migration bundle | Завершённые миграции не выполняются повторно |
| PG-11 | Соединение PgBouncer переиспользуется | Пользователь и права backend-сессии не меняются между разными runtime-ролями |
| PG-12 | Секреты и параметры подключения | Пароли отсутствуют в Git, артефактах сборки и журналах |

## 10. Источники и связанные решения

- [ADR-127 — БД на организацию и микросервис](../project-management/06-decision-log/ADR-127-database-per-organization-and-microservice.md)
- [ADR-135 — PgBouncer](../project-management/06-decision-log/ADR-135-pgbouncer-postgresql-pooler-for-prototype.md)
- [ADR-136 — роли PostgreSQL](../project-management/06-decision-log/ADR-136-postgresql-roles-for-prototype.md)
- [ADR-137 — EF Core migration bundle](../project-management/06-decision-log/ADR-137-ef-core-migration-bundles-for-prototype.md)
- [жизненный цикл БД — архитектура](../03-architecture/data-architecture.md)
- [размещение и доступность БД — архитектура](../03-architecture/data-architecture.md)
- [PostgreSQL 18: CREATE DATABASE](https://www.postgresql.org/docs/18/sql-createdatabase.html)
- [PostgreSQL 18: Role Membership](https://www.postgresql.org/docs/18/role-membership.html)
- [PostgreSQL 18: Privileges](https://www.postgresql.org/docs/18/ddl-priv.html)
- [Npgsql: Connection String Parameters](https://www.npgsql.org/doc/connection-string-parameters.html)
- [EF Core: Applying Migrations](https://learn.microsoft.com/en-us/ef/core/managing-schemas/migrations/applying)
- [PgBouncer: Configuration](https://www.pgbouncer.org/config)