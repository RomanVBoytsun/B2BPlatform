# Инструменты тестирования и качества .NET 11

## Вывод

Предварительный набор инструментов сохраняется. Проверка NuGet metadata и официальных release notes подтверждает совместимость выбранных основных версий с .NET 11 на уровне целевых framework/заявленной поддержки. Это не является фактическим результатом сборки или запуска: T18 и T21 остаются обязательными испытаниями.

## Матрица совместимости

| Компонент | Версия | Что подтверждено | Вывод |
|---|---:|---|---|
| xUnit v3 | 4.0.4 | Поддерживает .NET 8 и выше; release notes прямо упоминают обновление assertion source package для .NET 11 SDK | Оставить |
| xunit.runner.visualstudio | 4.0.2 | Минимальная версия исправления известной проблемы отчётов для xUnit v3 4.0.3+; VSTest adapter поддерживает VS Code Testing panel и `dotnet test` | Оставить при явном выборе VSTest |
| Microsoft.NET.Test.Sdk | 18.13.0 | Пакет имеет net8.0 assets и совместим с более новыми .NET target frameworks | Оставить |
| Testcontainers core | 4.17.0 | NuGet assets включают net10.0/net8.0 и .NET Standard; net11 потребляет совместимый net10.0 asset | Оставить, но проверить Docker API/runtime фактически |
| Testcontainers.PostgreSql | 4.17.0 | Использует Testcontainers 4.17.0; net11 потребляет совместимый asset net10.0 | Оставить |
| Testcontainers.Keycloak | 4.17.0 | Использует Testcontainers 4.17.0; net11 потребляет совместимый asset net10.0 | Оставить |
| Microsoft.Playwright | 1.66.0 | NuGet package targets .NET Standard 2.0; опубликованы соответствующие Chromium, Firefox и WebKit binaries | Оставить; отдельно проверить Linux OS dependencies и browser installation на Ubuntu 26.04 |
| OpenTelemetry.Extensions.Hosting | 1.22.0 | NuGet package содержит отдельный net11.0 asset; релиз 1.22.0 включает поддержку .NET 11 | Оставить |
| OpenTelemetry.Exporter.OpenTelemetryProtocol | 1.22.0 | Использовать согласованную линию OpenTelemetry 1.22.0; проверить net11 asset и restore с Hosting package | Оставить до locked restore |
| OpenTelemetry.Instrumentation.AspNetCore / Http | 1.21.0 | Отдельные instrumentation packages развиваются независимо от core SDK; совместимость должна подтверждаться dependency graph и сборкой | Не повышать/не понижать без проверки; T21 обязателен |

## Решение по xUnit runner

Для команды используется VSTest как единый test host: `Microsoft.NET.Test.Sdk` 18.13.0 + `xunit.runner.visualstudio` 4.0.2. Это соответствует использованию VS Code и его Testing panel. Не включать параллельно Microsoft Testing Platform (MTP) в том же test project без явной отдельной настройки и проверки: пакет xUnit v3 по умолчанию подключает MTP v2, а xUnit поддерживает оба пути запуска. В конфигурации проекта и CI явно закрепить один runner, чтобы локальный запуск, VS Code и CI выдавали одинаковые результаты.

Версия xunit.runner.visualstudio 4.0.2 важна: xUnit предупреждает, что для Core Framework 4.0.3+ необходимо использовать adapter 4.0.2 или новее, чтобы избежать проблем с отчётами результатов. Если используются отдельные `xunit.v3.runner.console` или `xunit.v3.runner.msbuild`, их версия должна быть не ниже 4.0.3; в текущий базовый набор они не добавляются.

## Testcontainers и Docker

Testcontainers остаётся оправданным способом поднимать реальные PostgreSQL и Keycloak в интеграционных тестах. Версия 4.17.0 имеет совместимые net10.0 assets, которые могут использоваться приложением/test project на net11.0. Однако NuGet target compatibility не гарантирует корректную работу с Docker Engine 29.10.2, Docker Desktop WSL 2 backend, TLS, архитектурой образов и настройками очистки контейнеров.

Обязательные проверки:
- создание/удаление PostgreSQL и Keycloak контейнеров на Docker Desktop через WSL 2 integration;
- те же тесты на Linux Docker Engine;
- корректная работа с Docker API Engine 29.10.2;
- ожидание готовности контейнеров по health/readiness checks, а не по фиксированным задержкам;
- очистка ресурсов при успешном завершении, исключении и отмене теста;
- отсутствие конфликтов портов, имён и общих томов при параллельных тестах;
- закрепление image digest тестовых контейнеров.

## Playwright

Playwright .NET 1.66.0 остаётся кандидатом для сквозных браузерных тестов. NuGet package не привязан к net11 runtime и совместим через .NET Standard 2.0. Версия NuGet-пакета и установленных браузерных binaries должна совпадать. Браузеры запускаются в отдельном тестовом контейнере либо в выделенном test runner image; готовый образ Playwright на .NET SDK 10 нельзя автоматически использовать для сборки net11 тестового проекта. Сначала проверить установку браузерных системных зависимостей на Ubuntu 26.04; если официальная поддержка этой ОС отстаёт, использовать поддерживаемую Playwright базовую ОС в тестовом контейнере, сохраняя .NET 11 SDK/runtime.

## OpenTelemetry

OpenTelemetry.Extensions.Hosting 1.22.0 — стабильный выпуск от 14.12.2026 и содержит asset net11.0. Релиз 1.22.0 явно добавляет поддержку .NET 11. Это предпочтительнее предположения о совместимости только по net10.0. Остальные пакеты OpenTelemetry должны быть одной согласованной версии core/exporter, а instrumentation packages допускаются на более ранней версии только после проверки dependency graph и интеграционного теста.

OpenTelemetry остаётся диагностическим механизмом. Он не заменяет независимый прикладной аудит и не должен получать токены, секреты, содержимое сообщений или персональные данные в attributes/spans.

## Статус

Выбор версий предварительно подтверждён по метаданным пакетов и официальным release notes. Реальная совместимость не объявляется завершённой до `dotnet restore --locked-mode`, `dotnet build`, `dotnet test` и тестов Testcontainers/Playwright на Docker Desktop и Linux. Связанные проверки — T18, T21, T28, T30, T38.

## Официальные источники

- https://xunit.net/releases/v3/4.0.4
- https://xunit.net/docs/nuget-packages-v3
- https://www.nuget.org/packages/xunit.v3/4.0.4
- https://www.nuget.org/packages/Microsoft.NET.Test.Sdk/18.13.0
- https://www.nuget.org/packages/Testcontainers/4.17.0
- https://www.nuget.org/packages/Testcontainers.PostgreSql/4.17.0
- https://www.nuget.org/packages/Testcontainers.Keycloak/4.17.0
- https://www.nuget.org/packages/Microsoft.Playwright/1.66.0
- https://playwright.dev/dotnet/docs/release-notes
- https://www.nuget.org/packages/OpenTelemetry.Extensions.Hosting/1.22.0
- https://github.com/open-telemetry/opentelemetry-dotnet/blob/core-1.22.0/RELEASENOTES.md
