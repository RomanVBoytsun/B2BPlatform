# Backend: .NET 11

## Платформа

- Язык: C#.
- Платформа: .NET / ASP.NET Core 11.0.1.
- SDK: 11.0.101.
- Целевая ОС контейнеров: Linux.
- IDE: Visual Studio Code + C# + C# Dev Kit + Remote - WSL.

.NET 11 — STS; поддержка заканчивается 14.11.2028. В течение жизненного цикла необходимо устанавливать актуальные исправляющие выпуски и планировать переход до окончания поддержки.

## Разработка и сборка

SDK 11.0.101 должен быть доступен в Ubuntu WSL 2 для IntelliSense, design-time build, тестового обнаружения и отладки в VS Code.

Для воспроизводимой сборки и CI используется официальный SDK image:
- сборка и тесты: mcr.microsoft.com/dotnet/sdk:11.0.101-resolute;
- runtime: mcr.microsoft.com/dotnet/aspnet:11.0.1-resolute.

Применяется multi-stage build. SDK и компилятор не включаются в runtime image; установка .NET SDK на целевой Linux-хост не требуется. Образы закрепляются полным digest.

## Доступ к данным

- Microsoft.EntityFrameworkCore: 11.0.1.
- Microsoft.EntityFrameworkCore.Relational: 11.0.1.
- Npgsql.EntityFrameworkCore.PostgreSQL: 11.0.0.
- Npgsql: 11.0.0.

Миграции выполняются отдельным EF Core Migration Bundle для каждого микросервиса от имени Service Migrator. Runtime-роли не выполняют DDL. Прямые подключения к PostgreSQL и подключения через PgBouncer используют согласованные настройки пула и TLS.

## API и схемы

- Microsoft.AspNetCore.OpenApi 11.0.1; формат API — OpenAPI 3.1.
- JsonSchema.Net 9.7.3; формат событий — JSON Schema Draft 2020-12.
- Синхронные контракты: HTTPS/JSON.
- Асинхронная доставка: PostgreSQL Outbox/Inbox и .NET Workers.

Для OpenAPI 3.1 в ASP.NET Core явно задаётся OpenApiVersion = OpenApi3_1. Переход на другую версию формата требует изменения соответствующего архитектурного решения.

