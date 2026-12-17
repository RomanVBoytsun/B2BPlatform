# Итог анализа технологического стека — этап 4

**Срез анализа и согласования: 17.12.2026.** Заказчик согласовал матрицу технологического стека с указанными условиями; решение зарегистрировано в [ADR-139](../project-management/06-decision-log/ADR-139-technology-stack-approval.md). Документ фиксирует утверждённый baseline и оставшиеся условия технической верификации. Он не подтверждает фактическую сборку, тестирование или эксплуатационную готовность прототипа.

## Решение Заказчика

Матрица согласована в представленном составе. Условные решения и последующие проверки сохраняются без трактовки как выполненные: образовательная лицензия Docker Desktop, создание собственного Node.js build image, locked restore/build/test, интеграционные проверки, полный SBOM и аудит транзитивных лицензий. Этап 4 завершён; этап 5 «Модель развёртывания» не начат.

![Согласованный технологический стек B2BPlatform](technology-stack-overview.webp)

## 1. Результат по направлениям

| Направление | Предварительный выбор | Результат анализа |
|---|---|---|
| IDE и рабочая станция | VS Code + C# + C# Dev Kit + Remote - WSL; Windows 11 x64; Ubuntu WSL 2 | Выбор согласован как рабочая модель; SDK 11.0.101 должен быть доступен внутри WSL для IntelliSense/build/test/debug |
| Локальные контейнеры | Docker Desktop 4.103.0 + WSL 2 backend + WSL integration | Условно: образовательная лицензия для четырёх участников должна быть подтверждена; Docker VMM не выбран для основного Testcontainers стенда |
| Целевой сервер | Ubuntu Server 26.04 LTS + Docker Engine 29.10.2 + Compose 5.8.1 + Buildx 0.39.1 | Предварительно выбран; проверяется на фактическом сервере и архитектуре |
| Перенос | Один Dockerfile/Compose проект; PostgreSQL через pgBackRest backup/restore | Модель определена; T13 не выполнен |
| Backend | .NET/ASP.NET Core 11.0.1; SDK 11.0.101; EF Core 11.0.1; Npgsql 11.0.0; единый стек 12 логических микросервисов | Совместимость диапазонов пакетов подтверждена; ADR-128 контекст синхронизирован с .NET 11; роли PostgreSQL включают Backup Agent по ADR-136; сборка/restore/test не выполнены |
| Testing | xUnit v3 4.0.4; VSTest adapter 4.0.2; Microsoft.NET.Test.Sdk 18.13.0; Testcontainers 4.17.0; Playwright .NET 1.66.0 | NuGet metadata и release notes совместимы с net11; выбрать только VSTest, не смешивать с MTP без отдельной настройки |
| Observability | OpenTelemetry 1.22.0; instrumentation 1.21.0; Jaeger 2.23.0 | Hosting package имеет net11 asset; instrumentation packages требуют locked restore; Jaeger только диагностический, без роли аудита |
| Frontend | Node.js 26.15.1 LTS/npm 11.21.3; React 19.3.1; TypeScript 7.0.2; Ant Design 6.7.4; Vite 8.4.4/plugin-react 6.3.1; React Router 8.5.5; keycloak-js 26.2.5 | Peer ranges удовлетворены; лицензии прямых пакетов сверены. Официального Docker tag 26.15.1 нет; принято собрать свой build image на digest-pinned Debian Bookworm Slim из подписанного Node archive; build image, SBOM и scan ещё предстоят. |
| Data / Identity | PostgreSQL 18.7; Keycloak 26.8.3 | PostgreSQL 19.0 не выбран до официального подтверждения совместимости Keycloak; Keycloak 26.8.3 актуален |
| Database services | PgBouncer 1.26.2; pgBackRest 2.60.1 | PgBouncer 1.26.2 — security release от 15.12.2026; pgBackRest сохраняет ADR-138 |
| Edge / security | Caddy 2.11.9; HTTPS/TLS на всех предусмотренных сетевых участках | Кандидаты сохранены; TLS/CA/SAN и отказ при неверном сертификате не испытаны |
| Supply-chain | Trivy 0.77.0; SPDX SBOM; provenance; digest pinning | Набор определён; фактический аудит невозможен до появления манифестов, lock-файлов и образов |

## 2. Условия до окончательного согласования

1. Подтвердить образовательное право использования Docker Desktop для каждого из четырёх участников. Если оно не подтверждено, заменить Docker Desktop на бесплатную Linux-среду разработчика; целевой Linux Engine не меняется.
2. Создать и проверить собственный frontend build image с Node.js 26.15.1: digest-pinned Debian Bookworm Slim, подписанный официальный Node archive, проверка подписи SHASUMS/SHA-256, multi-arch build, SBOM и Trivy scan.
3. Получить фактические `.sln`, `.csproj`, `package.json`, lock-файлы, Dockerfile и Compose; выполнить locked restore, build, type-check, tests и Trivy scans.
4. Выполнить T13/T18: один Compose-проект и Testcontainers на Docker Desktop WSL 2 и Linux Engine; проверить перенос PostgreSQL через pgBackRest.
5. Проверить фактические digest, platform manifests, SBOM и лицензии всех прямых, транзитивных и dev dependencies. Неизвестные лицензии разобрать вручную.
6. Выполнить интеграционные проверки Keycloak/OIDC, TLS/CA/SAN, PgBouncer/PostgreSQL TLS, backup/PITR/restore и браузерных сценариев.

## 3. Сквозная сверка с архитектурными решениями

- ADR-127 задаёт Б3: отдельная БД для пары организация × микросервис и доверенный выбор размещения.
- ADR-135 согласует PgBouncer в режиме session pooling, отключение Npgsql pooling, wildcard database route и запрет принимать storage scope от клиента.
- ADR-136 разделяет Cluster Admin, Provisioner, Service Owner, Service Migrator, Service Runtime и Backup Agent.
- ADR-137 согласует отдельный migration bundle для каждого микросервиса; runtime не выполняет DDL, миграции идут напрямую к PostgreSQL.
- ADR-134 требует включать новую версию микросервиса только после успешных миграций всех его обязательных БД.
- ADR-138 задаёт pgBackRest, full backup + WAL/PITR и логическое восстановление выбранных БД из временного восстановленного кластера.
- ADR-128 использует PostgreSQL Outbox/Inbox и .NET Workers; правило подтверждения аудита и блокировки критических операций прямо ссылается на ADR-132.

Противоречий между этими решениями и выбранными компонентами стека в проверенных документах не выявлено. Фактическая корректность пулов, прав, миграций и восстановления остаётся предметом T01–T38.

## 4. Что не требуется пересматривать

- Раздел 01 «Постановка задачи» не изменяется.
- Функциональные требования FR-001–FR-062 и согласованный архитектурный baseline не открываются повторно без нового противоречия.
- Отдельный YARP API Gateway не вводится.
- RabbitMQ/Temporal не добавляются без подтверждённой необходимости.
- Jaeger не заменяет независимый аудит.
- PostgreSQL incremental backups не включаются в выбранную стратегию; используются full backup + WAL/PITR.

## 5. Заключение

Аналитический выбор основных технологий и проверка опубликованных требований/версий выполнены по трём направлениям: среда разработки и контейнеризация, backend/testing, frontend и инфраструктурные компоненты. Стек можно представить на согласование как предварительно сформированный.

Стек нельзя объявить окончательно верифицированным до выполнения условий раздела 2. Это отдельная последующая техническая проверка на реальных артефактах, а не причина повторять уже завершённый анализ версий.

## Источники анализа

- [Каталог технологического стека](README.md)
- [Docker Desktop и Linux](docker-desktop-and-linux.md)
- [.NET 11](dotnet-platform.md)
- [Инструменты тестирования](testing-toolchain.md)
- [Frontend](frontend-toolchain.md)
- [Инфраструктурные компоненты](platform-components-review.md)
- [Программа проверок](verification.md)
