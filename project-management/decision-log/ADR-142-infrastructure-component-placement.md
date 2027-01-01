# ADR-142. Размещение PostgreSQL, Keycloak, Caddy и резервирования прототипа

[← Журнал согласованных решений (ADR)](README.md)

- **Дата:** 2026-12-17
- **Статус:** Принято Заказчиком
- **Решение:** На едином Linux-сервере прототипа разместить PostgreSQL 18.7, PgBouncer 1.26.2, Keycloak 26.8.3 и Caddy 2.11.9 в отдельных контейнерах. pgBackRest 2.60.1 устанавливается в собственный образ PostgreSQL и выполняется внутри PostgreSQL-контейнера от OS-пользователя postgres; POSIX repository располагается на отдельном смонтированном томе.

> **Актуализация от 2026-12-25:** локальное резервирование выполняется в Ubuntu WSL 2 согласно [ADR-149](ADR-149-local-linux-engine-without-desktop.md). Остальные положения сохраняются.

## Контекст

Физическое размещение на одном Linux-сервере принято ранее (ADR-126). Сетевая сегментация закреплена ADR-141. Технологический baseline утверждён ADR-139; решения по модели Б3, PgBouncer, PostgreSQL-ролям и резервированию закреплены ADR-127, ADR-135, ADR-136 и ADR-138. Настоящее ADR сводит размещение инфраструктурных компонентов без изменения этих решений.

## Принятое решение

1. **PostgreSQL:** один контейнер PostgreSQL 18.7 и один кластер для прототипа. Central Owner DB, Owner Business storage scopes, tenant databases по модели organization_id + service_id, Independent Audit DB и Keycloak DB остаются логически разделёнными. Для PGDATA используется постоянный Docker volume, смонтированный в /var/lib/postgresql согласно официальному образу PostgreSQL 18; фактическое значение PGDATA проверяется при технической реализации.
2. **PostgreSQL roles:** Cluster Admin, Provisioner, Service Owner (NOLOGIN), Service Migrator, Service Runtime и Backup Agent остаются раздельными по ADR-136. Runtime-учётная запись каждого микросервиса имеет только необходимые DML-права на БД этого микросервиса; runtime не выполняет DDL и не получает административных полномочий.
3. **PgBouncer:** отдельный контейнер PgBouncer 1.26.2 в режиме session pooling. Обычные runtime-подключения микросервисов проходят через PgBouncer; Npgsql Pooling=false. PgBouncer не выбирает организационный контекст и БД. Provisioning, миграционные и административные подключения используют предусмотренные отдельные маршруты и роли.
4. **Keycloak:** отдельный контейнер Keycloak 26.8.3, собственная Keycloak DB и отдельная учётная запись PostgreSQL. Keycloak подключается напрямую к PostgreSQL по TLS с проверкой сертификата сервера; направление подключения через PgBouncer не вводится. Пользовательские OIDC endpoints доступны через Caddy. Административные маршруты не публикуются для общего доступа.
5. **Caddy:** отдельный контейнер Caddy 2.11.9. Он принимает внешний HTTPS-трафик, обслуживает статические ресурсы frontend и направляет запросы к десяти публичным API микросервисов и пользовательским OIDC endpoints Keycloak. Caddy не является API Gateway и не подключается к PostgreSQL.
6. **TLS:** TLS 1.2/1.3 и проверка сертификатов обязательны на всех предусмотренных синхронных участках: браузер—Caddy, Caddy—upstream, микросервис—микросервис, микросервис—PgBouncer, PgBouncer—PostgreSQL и Keycloak—PostgreSQL. Для соединений с БД применяется PostgreSQL TLS, не HTTPS.
7. **pgBackRest:** отдельный sidecar/backup-контейнер не создаётся. Пакет pgBackRest 2.60.1 устанавливается в собственный образ PostgreSQL на базе официального postgres:18.7-bookworm. Процесс запускается внутри контейнера от OS-пользователя postgres и использует локальный файловый доступ к PGDATA/WAL. Backup Agent остаётся отдельной ролью PostgreSQL по ADR-136.
8. **Backup repository:** POSIX repository располагается на отдельном смонтированном Docker volume/хранилище, не совпадающем с рабочим томом PGDATA. В прототипе не вводятся объектное хранилище, несколько репозиториев или удалённый backup host.
9. **Расписание резервирования:** на Linux-хосте systemd timer инициирует команду docker exec --user postgres для выполнения backup-команды внутри PostgreSQL-контейнера. В Ubuntu WSL 2 разработчик запускает ту же команду вручную либо планировщиком ОС. Ежедневные полные копии, непрерывный WAL, семь полных копий, PITR и логический возврат выбранных БД остаются по ADR-138.
10. **Volumes и конфигурация:** постоянные данные PostgreSQL, repository pgBackRest, данные/сертификаты Caddy и конфигурации компонентов хранятся вне эфемерного writable layer контейнеров. Секреты не встраиваются в образы и не хранятся в репозитории. Конкретные права файлов, имена volumes, параметры и точные настройки задаются при технической реализации.

В актуальной модели [06.05](../../docs/06-deployment-model/06.05-infrastructure-components.md) дополнительно явно выделены глобальная БД Workforce и Recovery Control DB компонента Recovery Authority; Jaeger — отдельный диагностический контейнер, его отказ не блокирует бизнес-операции (ADR-143). Версии компонентов определяет [05.02](../../docs/05-technology-stack/05.02-technology-register.md).

## Границы и последствия

- Все перечисленные компоненты размещаются на одном Linux-сервере прототипа; отдельные контейнеры сохраняют самостоятельные конфигурации и жизненные циклы.
- ADR не вводит новый сервер, кластер PostgreSQL, standby, автоматический failover, объектное хранилище, backup sidecar, API Gateway или service mesh.
- ADR не утверждает конкретные CPU/RAM, объёмы дисков, имена volumes, адреса, пароли, конфигурационные файлы и команды развёртывания.
- Фактическая настройка и испытания остаются последующей технической работой.
- Работа 5.4 «Размещение PostgreSQL, Keycloak, Caddy и резервирования» завершена.

## Связанные материалы

- [Модель развёртывания](../../docs/06-deployment-model/README.md)
- [ADR-126 — совместное размещение микросервисов](ADR-126-co-located-independent-microservices.md)
- [ADR-127 — модель Б3](ADR-127-database-per-organization-and-microservice.md)
- [ADR-135 — PgBouncer](ADR-135-pgbouncer-postgresql-pooler-for-prototype.md)
- [ADR-136 — роли PostgreSQL](ADR-136-postgresql-roles-for-prototype.md)
- [ADR-138 — pgBackRest](ADR-138-pgbackrest-backup-and-restore-for-prototype.md)
- [ADR-139 — технологический стек](ADR-139-technology-stack-approval.md)
- [ADR-141 — сетевая сегментация](ADR-141-deployment-network-segmentation.md)
