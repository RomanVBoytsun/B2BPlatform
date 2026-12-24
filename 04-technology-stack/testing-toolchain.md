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

| Компонент | Baseline | Результат |
|---|---|---|
| [xunit.v3](https://www.nuget.org/packages/xunit.v3/4.0.4) | 4.0.4 | Опубликован; .NET 8+, включает xunit.v3.mtp-v2 |
| [Testcontainers](https://www.nuget.org/packages/Testcontainers/4.17.0) | 4.17.0 | Опубликован; .NET 8+ / .NET Standard 2.0 |
| [k6](https://github.com/grafana/k6/releases/tag/v2.4.0) | 2.4.0 | Опубликован |
| Microsoft.NET.Test.Sdk / xunit.runner.visualstudio | 18.13.0 / 4.0.2 | Отдельная сверка предстоит |
| Microsoft.Playwright | 1.66.0 | Отдельная сверка предстоит |
| Testcontainers.PostgreSql / Keycloak | 4.17.0 | Отдельная сверка модулей предстоит |

TS-09 (открыто): наличие транзитивного MTP v2 в xunit.v3 4.0.4 не означает его запуск. Проверить явный выбор VSTest, отсутствие параллельного запуска MTP, обнаружение и однократное выполнение тестов в локальной среде и CI. Baseline не изменён. Наличие пакетов не является результатом испытаний.

```mermaid
sequenceDiagram
    participant C as CI / разработчик
    participant V as VSTest
    participant T as Testcontainers
    participant S as PostgreSQL / Keycloak
    C->>V: Запуск тестов закреплённой сборки
    V->>T: Подготовить тестовые контейнеры
    T->>S: Запуск и readiness checks
    S-->>T: Готовность
    T-->>V: Параметры подключения
    V->>S: Интеграционные сценарии
    S-->>V: Результаты
    V->>T: Очистка ресурсов при завершении
    V-->>C: Протокол тестов
```

Схема описывает план, включая обязательную очистку при ошибке и отмене, а не выполненный тест.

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
````

Очистка обязательна также при исключении и отмене. Диаграмма описывает план, не результат испытания.
