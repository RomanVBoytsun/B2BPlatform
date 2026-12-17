# Проверка и выпуск сборки прототипа

[Каталог](README.md) · [Критерии приёмки](../02-functional-requirements/stage-0/02-register.md) · [Проверки изоляции](../03-architecture/flows.md)

## Что подтверждают источники

- [Матрица Keycloak](https://www.keycloak.org/server/db) включает PostgreSQL 18.x. Стенд должен отдельно подтвердить создание схемы, вход, обновление и блокировку пользователя на выбранной сборке.
- [Зависимости провайдера 11.0.0](https://www.nuget.org/packages/Npgsql.EntityFrameworkCore.PostgreSQL/11.0.0#dependencies-body-tab) допускают EF Core и Relational начиная с 11.0.0 и ниже 12.0.0, Npgsql от 11.0.0. Предлагаемые EF Core 11.0.1 и Npgsql 11.0.0 должны быть подтверждены восстановлением пакетов и сборкой решения; соответствие диапазонам зависимостей не заменяет интеграционное испытание.
- [Политики строк PostgreSQL](https://www.postgresql.org/docs/18/ddl-rowsecurity.html) требуют учитывать обход политик владельцем таблицы и привилегированными ролями. Рабочая роль отделяется от роли миграции. Проверки выполняются именно под рабочей ролью.
- [Документация Caddy](https://caddyserver.com/docs/caddyfile/directives/reverse_proxy) используется для настройки адресов назначения и обработки заголовков. Разрешение предметных команд остаётся в API.


- Для выбранного запуска через VSTest использовать `Microsoft.NET.Test.Sdk` 18.13.0 и `xunit.runner.visualstudio` 4.0.2. xUnit v3 4.0.4 также включает MTP v2, но режим MTP не включать одновременно с VSTest без явной настройки. Если отдельно потребуются `xunit.v3.runner.console` или `xunit.v3.runner.msbuild`, закрепить версии не ниже 4.0.3: более ранние runner-пакеты могут пропускать результаты тестов в отчётах.

### Команды аудита состава поставки

После появления lock-файлов и образов выполнять раздельно:

```bash
# Зависимости .NET и npm, включая devDependencies и лицензии
trivy fs --scanners vuln,secret,license --license-full --include-dev-deps .

# Контейнерный образ, закреплённый полным digest
trivy image --scanners vuln,secret,license --license-full <image@sha256:digest>

# Dockerfile и Compose: ошибки конфигурации, секреты
trivy config --scanners misconfig,secret .

# Отдельный SBOM образа
trivy image --format spdx-json --output image.sbom.spdx.json <image@sha256:digest>
```

Для npm перед `trivy fs` выполнить `npm ci`, чтобы `node_modules` присутствовал для определения лицензий, отсутствующих в `package-lock.json`. Для полного включения devDependencies задавать `--include-dev-deps`. Для .NET анализировать `packages.lock.json`; `.deps.json` не заменяет lock-файл, так как исключает dev-зависимости. Не считать один SBOM заменой vulnerability и license scans: это отдельные отчёты.

## Минимальный протокол стенда

Все пункты ниже имеют статус «Предстоит выполнить». Строка считается пройденной при наличии результата, идентификатора сборки и воспроизводимого протокола.

| ID | Действие | Проверяемый результат |
|---|---|---|
| T01 | Собрать интерфейс с зафиксированными зависимостями и проверить формы, маршруты, таблицы, вход и возврат через Caddy | Нет несовместимых зависимостей, ошибок типизации и обращения браузера к внутренним адресам |
| T02 | Создать базы для оператора, бизнеса Владельца, тенантов, Keycloak и аудита. Выполнить миграции с нуля и с предыдущей схемы при её наличии | Владелец каждой схемы определён, чужие подключения отвергаются, повтор запуска не теряет данные |
| T03 | Войти, сменить назначение, прекратить Employment, заблокировать учётную запись, повторить запрос с прежним токеном | Предыдущие полномочия не позволяют действие. Отдельно проверить восстановление и завершение сессии |
| T04 | Выполнить AC-01–AC-29, AC-31–AC-34, AC-43–AC-49 и AC-62 на пяти организациях. Для RLS использовать рабочую роль и повторно используемое соединение | Нет межорганизационной утечки. Из двух конкурентных выдач активна одна |
| T05 | Пройти AC-35–AC-42, AC-50–AC-55 в двух браузерных контекстах. Остановить процесс после сохранения решения до доставки | Один результат на шаг, корректный итог обеих сторон, нет повторной задачи |
| T06 | Проверить AC-30 и AC-56–AC-61. Остановить приёмник, отозвать связь, повторно запустить доставку | Отзыв действует сразу, события доставлены однократно по эффекту, секреты и чужие данные не раскрыты |
| T07 | Запустить нагрузку пяти организаций, увеличить число договоров и параллельных запросов | Протокол содержит p50, p95, долю ошибок, нагрузку БД, отставание доставки и конфигурацию. Любое нарушение изоляции блокирует сборку |
| T08 | Восстановить резервную копию в изолированном окружении и вернуть предыдущую совместимую сборку | Сверены права, договоры, выдачи, незавершённые шаги и аудит. Старая выдача не открылась |
| T09 | Одновременно выполнить отзыв и решение по договору, прервать вызов управляющего API | Неопределённый результат не выдаётся за успех. После подтверждённого отзыва новая команда не принимается |
| T10 | Проверить HTTPS на внешних и внутренних API, TLS на соединениях PgBouncer/PostgreSQL, доверие CA, проверку имени сертификата и запрет HTTP fallback | Все сетевые API защищены TLS; недоверенный, просроченный или не соответствующий имени сертификат приводит к отказу соединения; незашифрованный HTTP не обслуживает API-команды |
| T11 | Проверить связку Keycloak Server 26.8.3 + keycloak-js 26.2.5 + React 19.3.1 на доверенном HTTPS origin: Authorization Code, PKCE S256, callback, обновление и завершение сессии; проверить async API `login()`, `createLoginUrl()`, `createRegisterUrl()` и импорт `keycloak-js` через package exports | Вход, возврат в приложение, обновление и завершение сессии работают в secure context; async методы корректно ожидаются; Vite импортирует пакет через публичный export path; HTTP на произвольном host не используется; неверный issuer, redirect URI и истёкший токен отклоняются |
| T12 | Собрать клиент на Node.js 26.15.0/npm 11.21.3 с Vite 8.4.4, @vitejs/plugin-react 6.3.1, React/React DOM 19.3.1, TypeScript 7.0.2 (fallback 6.0.3 при несовместимости), @types/react 19.3.4, @types/react-dom 19.3.0, Ant Design 6.7.4 и React Router 8.5.5 | `npm ci --strict-peer-deps`, `npx tsc --noEmit` и production build проходят без конфликтов peer dependencies, ошибок типов и несовместимых плагинов; проверить native TypeScript 7.0.2 и отсутствие зависимости от Compiler API; при конкретной несовместимости допускается fallback на TypeScript 6.0.3; отдельно подтвердить, что plugin-react 6.3.1 разрешается с Vite 8.4.4 и React/React DOM 19.3.1, а React Router 8.5.5 — с React 19.3.1, типами React 19.3.4/React DOM 19.3.0 и Node 26.15.0 |
| T13 | Запустить один и тот же Compose-проект на Docker Desktop (Linux containers/WSL2) и Docker Engine на Ubuntu 26.04.1 LTS; перенести БД через pgBackRest backup/restore | Используются совместимые образы и Compose-функции; приложение запускается без Windows-зависимых путей; данные восстановлены на Linux без копирования работающего PGDATA; для PostgreSQL 18 volume смонтирован в `/var/lib/postgresql` |
| T14 | Собрать ASP.NET Core API с Microsoft.AspNetCore.OpenApi 11.0.1 и JsonSchema.Net 9.7.3; проверить OpenAPI document и события Draft 2020-12 | в `AddOpenApi` явно задано `options.OpenApiVersion = Microsoft.OpenApi.OpenApiSpecVersion.OpenApi3_1`, итоговый документ имеет `openapi: 3.1.0`, а не default 3.2; корректное событие проходит JSON Schema validation, событие с неверным типом/обязательным полем/версией отклоняется до бизнес-эффекта |
| T15 | Подключить OpenTelemetry .NET 1.22.0, ASP.NET Core/Http instrumentation 1.21.0 и OTLP Exporter к Jaeger 2.23.0 | Трассы связывают входящий HTTPS-запрос, межсервисные вызовы и PostgreSQL; секреты, токены, персональные данные и содержимое бизнес-сообщений не попадают в spans и attributes |
| T16 | Получить и проверить digest и platform manifest официальных образов PostgreSQL 18.7, Keycloak 26.8.3, Caddy 2.11.9, Jaeger 2.23.0, .NET SDK 11.0.101-resolute, ASP.NET 11.0.1-resolute, Node.js 26.15.0-bookworm-slim и Playwright .NET 1.66.0; проверить `linux/amd64` и `linux/arm64` | Для каждой целевой архитектуры доступен ожидаемый образ; версия и digest совпадают с манифестом; отсутствуют плавающие теги; состав образов и лицензии включены в SBOM |
| T17 | Собрать PgBouncer 1.26.2 из официального исходного архива и собственный PostgreSQL 18.7 image с PGDG pgBackRest 2.60.1-1.pgdg12+1; собрать multi-arch образы | Контрольные суммы источников проверены; версия бинарного файла соответствует закреплённой; `linux/amd64` и `linux/arm64` запускаются; PgBouncer проходит SCRAM/TLS и session-pooling тесты; pgBackRest выполняется внутри PostgreSQL-контейнера от OS-пользователя `postgres`, имеет доступ к PGDATA/WAL/repository и проходит backup/WAL/PITR/restore тесты; отдельный sidecar с общим PGDATA отсутствует |
| T18 | Выполнить интеграционные тесты Testcontainers core 4.17.0 с модулями PostgreSql и Keycloak на Docker Desktop 4.103.0 и Docker Engine 29.10.2; запустить Playwright .NET 1.66.0 в .NET 11 test image с браузерами той же версии | Testcontainers корректно создаёт и удаляет тестовые контейнеры на обеих платформах; Playwright запускает Chromium/Firefox/WebKit и выполняет сквозные браузерные сценарии без несовпадения версий браузеров |
| T19 | Создать PostgreSQL 18.7 контейнер с именованным volume, записать тестовые данные, пересоздать контейнер и проверить `SHOW data_directory` / `PGDATA` | Данные сохраняются; volume смонтирован в `/var/lib/postgresql`, фактический PGDATA соответствует `/var/lib/postgresql/18/docker`; анонимные тома и устаревший mount path не используются |
| T21 | На SDK 11.0.101 выполнить `dotnet restore`, `dotnet build` и `dotnet test` для API, миграционных bundle и тестовых проектов с EF Core 11.0.1, Npgsql Provider/Driver 11.0.0, Testcontainers core/PostgreSql/Keycloak 4.17.0, Microsoft.NET.Test.Sdk 18.13.0, xUnit v3 4.0.4, xunit.runner.visualstudio 4.0.2, Playwright 1.66.0 и OpenTelemetry.Extensions.Hosting 1.22.0, OpenTelemetry.Exporter.OpenTelemetryProtocol 1.22.0, Instrumentation.AspNetCore/Http 1.21.0 | Все пакеты разрешаются без downgrade/conflict; проекты собираются для `net11.0`; транзитивные зависимости зафиксированы; тестовый запуск и отчёты xUnit проходят; версии браузеров Playwright совпадают с NuGet-пакетом |
| T22 | Сгенерировать OpenAPI документ из ASP.NET Core 11.0.1 с явным `options.OpenApiVersion = Microsoft.OpenApi.OpenApiSpecVersion.OpenApi3_1` | Документ содержит `openapi: 3.1.0`; CI отклоняет случайное возвращение default OpenAPI 3.2 или иную версию |
| T23 | Настроить Keycloak 26.8.3 за Caddy 2.11.9 с HTTPS на внешнем и внутреннем участках; проверить `hostname`, `proxy-headers=xforwarded`, `proxy-trusted-addresses`, TLS certificate SAN и CA trust | Browser → Caddy и Caddy → Keycloak используют HTTPS; Keycloak формирует только HTTPS issuer/redirect/discovery URLs; запросы с поддельными forwarded headers или напрямую с недоверенного адреса не принимаются; admin/master endpoints не доступны публично |
| T24 | Настроить PgBouncer 1.26.2: TLS inbound с `client_tls_sslmode=require`, `client_tls_protocols=secure`, Npgsql с `SSL Mode=VerifyFull`; TLS outbound с `server_tls_sslmode=verify-full`, `server_tls_protocols=secure`; PostgreSQL с `ssl=on`, `ssl_min_protocol_version=TLSv1.2` | Оба сетевых участка зашифрованы; Npgsql проверяет сертификат PgBouncer и имя сервера; PgBouncer проверяет CA и имя PostgreSQL; недоверенный/просроченный/неподходящий SAN сертификат приводит к отказу; plaintext fallback отсутствует |
| T25 | Получить OIDC discovery и JWKS Keycloak из каждого внутреннего API; запросить Client Credentials и выполнить вызов разрешённого HTTPS endpoint | Все endpoint используют HTTPS и корректный issuer; валидный service token принимается только разрешённым API; неверные audience/client_id/подпись/срок отклоняются; при недоступности Keycloak анонимный fallback отсутствует |
| T33 | Перед окончательным утверждением стека сверить официальную матрицу Keycloak 26.8.3 по поддерживаемым версиям PostgreSQL и актуальную minor-версию выбранной ветки | PostgreSQL 18.x остаётся поддерживаемой и официально совместимой общей веткой; PostgreSQL 19.x не выбирается до официального подтверждения Keycloak; актуальный patch выбранной ветки закреплён и проверен на дату выпуска стека |
| T32 | В чистом `postgres:18.7-bookworm` multi-arch build установить PGDG `pgbackrest 2.60.1-1.pgdg12+1`; проверить `dpkg-query`, `pgbackrest version`, `ldd`, пользователя `postgres`, доступ к PGDATA/WAL/repository; выполнить full backup, WAL archive, PITR и restore | Пакет устанавливается для AMD64/ARM64 без конфликтов; бинарная версия 2.60.1; процесс выполняется от `postgres`; нет incremental backup; backup/PITR/restore успешно проверены на обеих архитектурах |
| T31 | На чистой Ubuntu Server 26.04.1 LTS установить Docker Engine из официального APT repository; закрепить package revision и проверить `docker version`, `docker compose version`, `docker buildx version`; сверить Desktop 4.103.0 | Ubuntu 26.04 официально поддерживается Docker; Engine 29.10.2, Compose 5.8.1 и Buildx 0.39.1 доступны для выбранной архитектуры; команды на Desktop и Linux показывают ожидаемые версии; несовпадение Buildx/Compose фиксируется до использования функций сборки |
| T30 | Для каждого .NET проекта включить `RestorePackagesWithLockFile=true`, создать и закоммитить `packages.lock.json`; для npm создать `package-lock.json`; после `npm ci` проверить Trivy scan обоих lock-файлов, `node_modules`, `--include-dev-deps` и `--license-full` | В отчёте присутствуют прямые, транзитивные и NuGet dev-зависимости; `.deps.json` не используется как единственный источник; `UNKNOWN` и Reciprocal/Restricted лицензии разобраны вручную; изменения зависимостей обновляют lock-файл воспроизводимо |
| T26 | После появления `.csproj`, `packages.lock.json`, `package.json` и `package-lock.json` выполнить locked restore (`dotnet restore --locked-mode`, `npm ci`) и Trivy license/SBOM scan для всех зависимостей | Lock-файлы полны и воспроизводимы; прямые, транзитивные и dev-зависимости определены; NuGet `packages.lock.json` включают dev dependencies; npm scan выполняется с `--include-dev-deps` и установленным `node_modules` для полного определения лицензий; нет платных/проприетарных обязательных зависимостей; AGPL k6 остаётся отдельным тестовым инструментом и не попадает в продуктовую поставку; исключения оформлены до выпуска |
| T27 | Проверить бесплатность CI: запустить обязательные сборку и тесты локально; для GitHub Actions включить budget/stop-spending и выполнить workflow только в пределах включённого бесплатного объёма | Проект можно собрать и протестировать без платных hosted runners или SaaS; превышение бесплатной квоты не создаёт расходов; GitHub Actions остаётся необязательным ускорителем |
| T28 | Настроить Jaeger 2.23.0: TLS 1.2+ на OTLP HTTP/gRPC receivers и Query HTTP listener; настроить .NET OTLP HTTP/protobuf exporter на `https://jaeger:4318`, Caddy — на HTTPS Query UI с проверкой CA/SAN | Все соединения к Jaeger зашифрованы и проверяют сертификаты; plaintext listeners не доступны; недоверенный/неподходящий сертификат приводит к отказу; трассы принимаются и отображаются; метрики не отправляются в Jaeger и не считаются сохранёнными; Query UI не доступен публично и защищён внутренним доступом/авторизацией; Jaeger остаётся диагностическим in-memory хранилищем, не аудитом |




## Разработка и CI/CD

1. При изменении кода восстановить пакеты в фиксированном режиме. Проверить компиляцию, типы, миграции, изменения OpenAPI и схем событий. Запустить xUnit на переходах и ограничениях.
2. Поднять временные БД и провайдер входа с тестовыми учётными данными. Через Testcontainers проверить транзакции и разграничение. Через Playwright проверить независимые сессии А, Б, К1 и К2.
3. Собрать образы один раз. Сохранить SHA коммита, SDK 11.0.101, runtime 11.0.1, lock-файлы, digest каждого образа, список зависимостей и лицензий, отчёт об уязвимостях и результаты тестов. Закрепить сторонние действия CI по полным SHA. Не выводить секреты в артефакты.
4. Развернуть эти же образы на изолированном стенде. Проверить восстановление, нагрузку и контрольные сценарии. Продвижение в пилот и промышленную среду отключено.

## Наблюдаемость

В журнале операции нужны время, приложение, тип действия, код результата, идентификаторы запроса и корреляции. В метриках отслеживать задержку запросов, ошибки входа, недоступность проверки прав, возраст старейшего события, повторы и задержку аудита. Не включать в метки идентификаторы физических лиц и свободный текст. По трассе должно быть видно, где остановилось согласование, без чтения договора или сообщения.

## Лицензии и обновления

Для первичного учёта сверять лицензии на тегах поставляемых версий. Основные ориентиры: MIT — .NET SDK/runtime, Microsoft.NET.Test.Sdk, Microsoft.AspNetCore.OpenApi, JsonSchema.Net, React, React DOM, React Router, Ant Design, Vite, @vitejs/plugin-react, EF Core, Testcontainers core/PostgreSql/Keycloak и Playwright; Apache-2.0 — Keycloak, keycloak-js, Caddy, TypeScript, xUnit v3, xunit.runner.visualstudio, OpenTelemetry .NET, Jaeger, Docker Engine и Docker Compose; Artistic-2.0 — npm 11.21.3; lychee-action 2.9.0 — Apache-2.0; actions/checkout 7.0.1 — MIT; PostgreSQL License — PostgreSQL и Npgsql; ISC — PgBouncer; MIT — pgBackRest; AGPL-3.0 — k6. Docker Desktop используется бесплатно в рамках образовательного сценария по условиям Docker. Для образов ОС, SDK, инструментов и транзитивных пакетов нужен реестр фактической поставки. Лицензия проекта не распространяется автоматически на всё содержимое образа. Платные SaaS-функции, облачные тарифы и платные CI runner minutes в обязательный стек не включаются.

Версии latest и stable в проверяемых окружениях запрещены. Для обновления завести изменение с причиной, перечнем зависимостей, затронутыми данными и способом отката. Для PostgreSQL выбирать актуальный исправляющий релиз 18.x после проверки. Перед миграцией сохранить тестовую копию и проверить восстановление. При несовместимом изменении схемы одного отката образа недостаточно. Повторить проверки доступа, входа и процессов, затем заменить зафиксированные версии и сохранить результат.
