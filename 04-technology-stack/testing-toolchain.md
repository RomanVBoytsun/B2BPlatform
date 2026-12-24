# Тестирование и качество

[← Назад к технологическому стеку](README.md)

Состав тестовых и диагностических инструментов и их версии приведены в [каталоге технологического стека](README.md).

## Организация тестирования

- Для xUnit используется один test host — VSTest. Microsoft Testing Platform не включается параллельно без отдельной конфигурации.
- Testcontainers поднимает реальные контейнеры PostgreSQL и Keycloak.
- Готовность контейнера определяется health/readiness checks, а не фиксированной задержкой.
- Ресурсы тестов очищаются при успехе, исключении и отмене.
- Версия Playwright package должна совпадать с версией установленных браузеров.
- Для локального запуска и CI используются одинаковые SDK, пакеты, браузеры и конфигурация.

## Наблюдаемость

Маршруты диагностических сигналов разделены:

- **Трассировки:** OpenTelemetry → OTLP → Jaeger. Jaeger используется только для распределённых трассировок и диагностики; это не хранилище прикладного аудита и не долговременное хранилище.
- **Журналы:** структурированные записи приложения выводятся в stdout/stderr контейнеров. Централизованный log backend в прототип не вводится.
- **Метрики:** численные результаты нагрузки собираются k6; показатели PostgreSQL и контейнеров снимаются доступными локальными средствами (`pg_stat_*`, `docker stats`). Отдельный metrics backend не вводится.

В traces, logs и attributes запрещено включать токены, секреты, содержимое сообщений и договоров, а также избыточные персональные данные.

## Лицензии инструментов

k6 используется только как отдельный инструмент нагрузочного тестирования и не включается в продуктовые образы. Полный аудит лицензий прямых, транзитивных и dev-зависимостей выполняется по фактическим lock-файлам и образам.

## Сверка публикаций (24.12.2026)

| Пакет | Baseline | Результат |
|---|---|---|
| [xunit.v3](https://feed.nuget.org/packages/xunit.v3/) | 4.0.4 | Подтверждён; зависит от xunit.v3.mtp-v2 |
| [Microsoft.NET.Test.Sdk](https://www.nuget.org/packages/Microsoft.NET.Test.Sdk) | 18.13.0 | Подтверждён |
| [Testcontainers](https://www.nuget.org/packages/Testcontainers/) | 4.17.0 | Подтверждён |
| [k6](https://github.com/grafana/k6/releases) | 2.4.0 | Подтверждён |
| [xunit.runner.visualstudio](https://www.nuget.org/packages/xunit.runner.visualstudio/4.0.2) | 4.0.2 | Подтверждён |
| [Testcontainers.PostgreSql](https://www.nuget.org/packages/Testcontainers.PostgreSql/4.17.0) | 4.17.0 | Подтверждён |
| [Testcontainers.Keycloak](https://www.nuget.org/packages/Testcontainers.Keycloak/4.17.0) | 4.17.0 | Подтверждён |
| [Microsoft.Playwright](https://www.nuget.org/packages/Microsoft.Playwright/) | 1.66.0 | Найден новый выпуск 1.66.1; точная публикация baseline требует отдельной сверки |
| [Microsoft.AspNetCore.OpenApi](https://www.nuget.org/packages/Microsoft.AspNetCore.OpenApi/11.0.1) | 11.0.1 | Подтверждён, net11.0 |
| [JsonSchema.Net](https://www.nuget.org/packages/JsonSchema.Net/9.7.3) | 9.7.3 | Подтверждён, Draft 2020-12 |

TS-10: проверить изменения Playwright 1.66.1 и совместимость браузеров в T18/T21; пакет и браузеры обновлять согласованно. Baseline не изменён. T14/T22 проверяют фактический OpenAPI 3.1 и отклонение невалидных событий до бизнес-эффекта.

### TS-09 — выбор test host

Пакет xunit.v3 4.0.4 устанавливает xunit.v3.mtp-v2. Наличие зависимости не доказывает конфликт с VSTest. Проверить фактическую конфигурацию SDK и runner, обнаружение и однократное выполнение тестов, корректный код выхода и отчёт CI. Не включать MTP как второй test host без отдельного решения. Статус открыт до воспроизводимой проверки.

### Последовательность интеграционного теста

```mermaid
sequenceDiagram
    participant C as CI / VSTest
    participant T as Testcontainers
    participant D as Docker Engine
    participant S as PostgreSQL / Keycloak
    C->>T: Инициализация тестовой среды
    T->>D: Запуск закреплённых образов
    D->>S: Создание контейнеров
    T->>S: Readiness checks
    S-->>T: Готовность
    T-->>C: Параметры подключения
    C->>S: Выполнение тестовых сценариев
    S-->>C: Результаты
    C->>T: Очистка ресурсов
    T->>D: Удаление тестовых контейнеров
    C->>C: Отчёт и код выхода
```

Очистка обязательна также при исключении и отмене. Диаграмма описывает план, не результат испытания.

## Проверка наблюдаемости и состава поставки

| Компонент | Согласованная версия | Источник для сверки публикации | Проверка |
|---|---|---|---|
| OpenTelemetry Hosting / OTLP | 1.22.0 | [NuGet](https://www.nuget.org/packages/OpenTelemetry.Extensions.Hosting/) | T15/T21/T28 |
| OpenTelemetry ASP.NET Core / Http | 1.21.0 | [NuGet](https://www.nuget.org/packages/OpenTelemetry.Instrumentation.AspNetCore/) | T15/T21 |
| Jaeger | 2.23.0 | [Releases](https://github.com/jaegertracing/jaeger/releases) | T15/T16/T28 |
| Trivy | 0.77.0 | [Releases](https://github.com/aquasecurity/trivy/releases) | T20/T26/T29/T30 |
| SPDX JSON | Формат SBOM | [SPDX](https://spdx.dev/) | T20/T29 |

Публикации точных версий и совместимость требуют подтверждения по источникам и фактическим артефактам; ссылки являются целями сверки, не доказательством. Baseline не изменён.

```mermaid
sequenceDiagram
    participant A as API / Worker
    participant O as OpenTelemetry SDK
    participant J as Jaeger
    participant L as stdout / stderr
    participant I as Independent Audit
    A->>O: Диагностический span без секретов
    O->>J: OTLP через TLS с проверкой CA и имени
    A->>L: Структурированный журнал без секретов
    A->>I: Прикладное аудиторское событие по ADR-132
    Note over O,J: Только трассировки
    Note over A,I: Аудит независим от диагностики
```

Проверить отказ при недоверенном сертификате, отсутствие чувствительных данных в сигналах и независимость прикладного аудита от доступности Jaeger. Метрики снимаются k6 и локальными средствами, отдельный backend не добавляется.

## Предварительная лицензионная матрица

Матрица отражает типичные лицензии upstream-проектов, а не проверенные лицензии конкретных версий и всех компонентов поставки. Перед выпуском сверить LICENSE/NOTICE, метаданные пакетов, условия бинарных дистрибутивов и фактические SBOM.

| Группа | Предварительная классификация | Условие |
|---|---|---|
| .NET, ASP.NET Core, EF Core, React, Vite, Ant Design, TypeScript | MIT / Apache-2.0 в зависимости от проекта | Проверить точные пакеты и уведомления |
| Npgsql, PostgreSQL, PgBouncer | PostgreSQL License / BSD-подобные | Проверить LICENSE конкретных версий |
| Keycloak, Caddy, OpenTelemetry, Jaeger, Trivy, Testcontainers .NET, Playwright | Apache-2.0 / MIT в зависимости от проекта | Проверить пакеты, образы и браузерные компоненты отдельно |
| pgBackRest | MIT | Проверить пакет PGDG и зависимости |
| Node.js / npm | MIT / Artistic-2.0 и сторонние лицензии | Проверить официальный архив и NOTICE |
| k6 | AGPL-3.0 | Отдельный тестовый инструмент; не включать в продуктовые образы |
| Docker Engine / Compose / Buildx | Apache-2.0 и сторонние лицензии | Проверить конкретные пакеты |
| Docker Desktop, Windows, VS Code / C# Dev Kit | Отдельные условия поставщика | Проверить право использования каждого участника; не считать автоматически open source |
| Ubuntu / Debian и базовые образы | Смешанные лицензии | Инвентаризация всех OS-пакетов по SBOM |

### Допуск поставки (T20/T26/T27/T29/T30/T36)

- Зафиксировать версии, lock-файлы, digest и состав каждого образа.
- Разделить runtime, build и test зависимости, не исключая dev-зависимости из аудита.
- Проверить LICENSE/NOTICE и обязательства распространения; неизвестные или ограничительные лицензии направить на ручное рассмотрение.
- Проверить индивидуальные права на Docker Desktop и C# Dev Kit, а также бесплатный локальный маршрут сборки и тестирования.
- Сохранить отчёты и основания исключений с идентификатором сборки. При отсутствии доказательств статус остаётся «Предстоит».

```mermaid
sequenceDiagram
    participant C as CI / разработчик
    participant B as Lock-файлы и образы
    participant T as Trivy / SBOM
    participant R as Проверяющий
    C->>B: Зафиксировать версии и digest
    C->>T: Анализ исходников и образов
    T->>B: Инвентаризация зависимостей
    T-->>R: SPDX JSON и отчёты лицензий
    R->>R: Проверить неизвестные лицензии и условия
    alt Есть нерешённые ограничения
        R-->>C: Допуск не подтверждён
    else Все условия подтверждены
        R-->>C: Протокол лицензионной проверки
    end
```

Фактический лицензионный аудит не выполнен. Согласованный стек не изменён.
