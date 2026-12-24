# 04. Технологический стек

[← На главную](../README.md)

## Утверждённый baseline

Технологический стек прототипа согласован Заказчиком 17.12.2026. Основание: [ADR-139](../project-management/06-decision-log/ADR-139-technology-stack-approval.md).

![Согласованный технологический стек B2BPlatform](technology-stack-overview.svg)

Векторная схема является нормативной иллюстрацией и отражает утверждённую топологию на 17.12.2026. Ранее подготовленные PNG/WebP сохранены как архивные иллюстрации и не используются как актуальное описание маршрутизации и размещения.

## Каталог технологий

| Область | Технология | Версия / конфигурация | Назначение |
|---|---|---|---|
| Рабочая станция | Windows | Windows 11 x64 | ОС разработчика |
| Linux-среда разработки | Ubuntu WSL 2 | WSL 2 | Единая Linux-среда инструментов и исходников |
| IDE | Visual Studio Code | C# · C# Dev Kit · Remote - WSL | Разработка backend |
| Локальные контейнеры | Docker Desktop | 4.103.0 + WSL 2 backend | Локальная разработка; использование условно до подтверждения образовательной лицензии |
| Серверная ОС | Ubuntu Server | 26.04 LTS | Целевая Linux-платформа |
| Контейнерный движок | Docker Engine | 29.10.2 | Запуск контейнеров на Linux |
| Контейнерная конфигурация | Docker Compose | 5.8.1 plugin | Запуск приложений и инфраструктурных сервисов |
| Сборка образов | Docker Buildx | 0.39.1 | Multi-architecture builds, SBOM и provenance |
| Backend | C# / .NET | .NET 11.0.1 · SDK 11.0.101 | 12 логических микросервисов и фоновые обработчики |
| Web framework | ASP.NET Core | 11.0.1 | HTTP API |
| ORM | Entity Framework Core | 11.0.1 | Доступ к данным и миграции |
| PostgreSQL provider | Npgsql EF Core | 11.0.0 | Интеграция EF Core с PostgreSQL |
| PostgreSQL driver | Npgsql | 11.0.0 | Подключение к PostgreSQL |
| Миграции | EF Core Migrations + Migration Bundle | Отдельный bundle для каждого микросервиса | Изменение схемы отдельной ролью мигратора |
| СУБД | PostgreSQL | 18.7 | Основное реляционное хранилище; модель Б3 |
| Пул подключений | PgBouncer | 1.26.2 · session pooling | Переиспользование серверных соединений; Npgsql pooling отключён для этого пути |
| Идентификация | Keycloak | 26.8.3 · OpenID Connect | Аутентификация и управление сессиями |
| Web reverse proxy | Caddy | 2.11.9 | Внешняя точка входа, TLS и маршрутизация к публичным API |
| Резервирование | pgBackRest | 2.60.1 | Full backup, WAL archiving и PITR |
| Frontend runtime/build | Node.js / npm | 26.15.1 LTS / 11.21.3 | Установка зависимостей и сборка frontend |
| UI framework | React / React DOM | 19.3.1 | Одностраничный веб-клиент |
| Язык frontend | TypeScript | 7.0.2; fallback 6.0.3 только при воспроизводимой несовместимости | Основной компилятор и условный резервный вариант по T12 |
| Типы React | @types/react / @types/react-dom | 19.3.4 / 19.3.0 | Типы, совместимые с React / React DOM 19.3.1; проверяются совместно в T12 |
| UI components | Ant Design / @ant-design/icons | 6.7.4 / 6.3.4 | Компоненты пользовательского интерфейса |
| Frontend build | Vite / @vitejs/plugin-react | 8.4.4 / 6.3.1 | Сборка статических ресурсов |
| Маршрутизация | React Router | 8.5.5 | Клиентская маршрутизация SPA |
| Keycloak adapter | keycloak-js | 26.2.5 | OIDC-интеграция браузерного клиента |
| OpenAPI | Microsoft.AspNetCore.OpenApi | 11.0.1 · OpenAPI 3.1 | Описание HTTP API |
| JSON Schema | JsonSchema.Net | 9.7.3 · Draft 2020-12 | Проверка схем событий |
| Межсервисные взаимодействия | HTTPS / JSON / OpenAPI 3.1 | Синхронные вызовы | Контракты HTTP API |
| Асинхронные взаимодействия | PostgreSQL Outbox/Inbox + .NET Workers | At-least-once, идемпотентный эффект | Доставка событий без отдельного брокера |
| Независимый аудит | Independent Audit Service + отдельная PostgreSQL Audit DB | Отдельная роль приёмника | Хранение прикладных аудиторских событий |
| Тестовый фреймворк | xUnit v3 | 4.0.4 | Модульные и интеграционные тесты |
| Test runner | VSTest | Microsoft.NET.Test.Sdk 18.13.0 · xunit.runner.visualstudio 4.0.2 | Единый запуск тестов из CLI, VS Code и CI |
| Интеграционные тесты | Testcontainers | 4.17.0 · PostgreSql · Keycloak | Реальные контейнеры PostgreSQL и Keycloak в тестах |
| Браузерные тесты | Playwright for .NET | 1.66.0 | Сквозные браузерные сценарии |
| Нагрузочные тесты | k6 | 2.4.0 | Нагрузочное тестирование; отдельный инструмент, не входит в продуктовый образ |
| Наблюдаемость | OpenTelemetry .NET | Hosting / OTLP 1.22.0; ASP.NET Core / Http instrumentation 1.21.0 | Инструментирование сигналов; маршруты экспорта определены в testing-toolchain.md |
| Просмотр трассировок | Jaeger | 2.23.0 | Только распределённые трассировки; не принимает журналы/метрики и не заменяет аудит или долговременное хранилище |
| Анализ поставки | Trivy | 0.77.0 | CVE, секреты, конфигурации, лицензии и SBOM |
| Формат SBOM | SPDX | SPDX JSON | Инвентаризация состава образов и зависимостей |

## Проверка жизненного цикла (24.12.2026)

| Компонент | Результат сверки с поставщиком | Источник |
|---|---|---|
| .NET 11.0.1 / SDK 11.0.101 | Выпуск подтверждён; STS, поддержка до 14.11.2028 | [Политика поддержки](https://dotnet.microsoft.com/en-us/platform/support/policy), [SDK](https://dotnet.microsoft.com/en-us/download/dotnet/11.0) |
| Node.js 26.15.1 | Выпуск подтверждён; ветка 26 LTS, поддержка до конца апреля 2029 | [Загрузки](https://nodejs.org/en/download), [график](https://nodejs.org/en/blog/announcements/evolving-nodejs-release-schedule) |
| PostgreSQL 18.7 | Актуальный minor ветки 18; поддержка до 14.11.2030. Наличие ветки 19 не требует смены baseline | [Политика версий](https://www.postgresql.org/support/versioning/) |

Сверка подтверждает опубликованные версии и сроки поддержки, но не заменяет T01–T38. Перед созданием стенда повторно проверяются исправляющие выпуски и совместимость по ADR-139. Остальные компоненты подлежат отдельной сверке.

## Архитектурные и эксплуатационные правила

- Для 12 логических микросервисов применяются единые технологические стандарты и независимые границы данных и релизов.
- Для каждой пары организация × микросервис используется отдельная база данных по модели Б3.
- PostgreSQL-роли разделены: Cluster Admin, Provisioner, Service Owner (NOLOGIN), Service Migrator, Service Runtime и Backup Agent.
- Runtime-роли не выполняют DDL. Миграции запускаются отдельным Migration Bundle и ролью Service Migrator.
- PgBouncer работает в режиме session pooling. Для подключений через него Npgsql pooling отключён (Pooling=false).
- Keycloak использует PostgreSQL 18.x. Адаптер keycloak-js имеет собственную версию и не обязан совпадать с версией сервера.
- Асинхронная доставка реализуется PostgreSQL Outbox/Inbox и .NET Workers. RabbitMQ и Temporal в прототип не входят.
- Caddy является внешним Reverse Proxy. Отдельный YARP API Gateway не используется.
- Jaeger принимает только трассировки по OTLP; структурированные журналы выводятся в stdout/stderr и собираются средствами среды, показатели нагрузки снимаются k6 и доступными локальными средствами PostgreSQL/контейнеров. Отдельный backend метрик и отдельная система централизованных журналов в прототип не вводятся. Jaeger не заменяет Independent Audit Service.
- PostgreSQL резервируется через pgBackRest: full backup + WAL/PITR. Incremental backups не используются.

## Защищённый транспорт

- Все синхронные API используют HTTPS с TLS 1.2 или TLS 1.3.
- TLS с проверкой цепочки доверия и имени сервера применяется на каждом сетевом участке: браузер—Caddy, Caddy—upstream, межсервисные вызовы, микросервис—PgBouncer, PgBouncer—PostgreSQL, Keycloak—PostgreSQL и диагностические соединения с Jaeger (OTLP receivers и Query UI).
- Отключение проверки сертификатов и plaintext fallback запрещены.
- PostgreSQL использует TLS; это PostgreSQL/TLS, а не HTTPS.
- Keycloak работает за Caddy с TLS re-encryption. Административные интерфейсы не публикуются в открытый Интернет.
- Секреты передаются через защищённую конфигурацию окружения и не хранятся в Git или образах.

## Контейнерные образы

- Для .NET: SDK image mcr.microsoft.com/dotnet/sdk:11.0.101-resolute; runtime image mcr.microsoft.com/dotnet/aspnet:11.0.1-resolute.
- Для frontend создаётся собственный build image на закреплённом digest Debian Bookworm Slim с установкой официального Node.js 26.15.1 и проверкой подписи и SHA-256 архива.
- Для PostgreSQL используется postgres:18.7-bookworm; для Keycloak — quay.io/keycloak/keycloak:26.8.3; для Caddy — caddy:2.11.9-alpine; для Jaeger — cr.jaegertracing.io/jaegertracing/jaeger:2.23.0.
- Для PgBouncer 1.26.2 и pgBackRest 2.60.1 используются собственные образы на основе официальных исходников/пакетов.
- В манифестах фиксируются полные SHA-256 digest. Плавающие теги latest запрещены.
- Собственные multi-arch образы собираются для linux/amd64 и linux/arm64, когда обе архитектуры нужны целевым устройствам.

## Условия применения

- Docker Desktop 4.103.0 используется только после подтверждения права бесплатного образовательного использования для всех участников. Если условие не выполняется, применяется Docker Engine в Linux-среде разработчика; целевая серверная платформа не меняется.
- Node.js 26.15.1 build image должен быть собран из подписанного официального архива и проверен до использования.
- k6 распространяется по AGPL-3.0 и остаётся отдельным инструментом тестирования, не включаемым в продуктовую поставку.
- Полный аудит лицензий и SBOM выполняется по фактическим lock-файлам и образам.

## Связанные документы

- [Среда разработки Docker Desktop и перенос на Linux](docker-desktop-and-linux.md)
- [Платформа .NET 11](dotnet-platform.md)
- [Frontend](frontend-toolchain.md)
- [Тестирование и качество](testing-toolchain.md)
- [Программа технической верификации T01–T38](verification.md)
- [ADR-139 — согласование технологического стека](../project-management/06-decision-log/ADR-139-technology-stack-approval.md)
