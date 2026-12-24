# Backend: разработка и сборка .NET

[← Назад к технологическому стеку](README.md)

Состав backend-технологий и закреплённые версии приведены в [каталоге технологического стека](README.md).

## Разработка

- IDE: Visual Studio Code с расширениями C# и C# Dev Kit через Remote - WSL.
- SDK должен быть доступен внутри Ubuntu WSL 2 для IntelliSense, design-time build, тестового обнаружения и отладки.
- Для всех разработчиков используется единый набор расширений и настроек workspace.

## Сборка и runtime

- Сборка, restore, тестирование и создание migration bundles выполняются в SDK container image.
- Приложения запускаются в отдельном ASP.NET runtime image.
- Используется multi-stage build; SDK и компилятор не включаются в runtime image.
- На целевом Linux-хосте не требуется устанавливать .NET SDK или ASP.NET Runtime вне контейнеров.
- Для локальной сборки и Linux-развёртывания используются общие Dockerfile.

## Доступ к данным и миграции

- Для каждого микросервиса создаётся отдельный EF Core Migration Bundle.
- Bundle запускается от имени Service Migrator; runtime-роли не выполняют DDL.
- Миграции выполняются напрямую к соответствующей БД PostgreSQL, не через runtime-пул PgBouncer.
- Версии EF Core, провайдера и драйвера определяются только каталогом стека.

## API и схемы

- Синхронные контракты: HTTPS/JSON с OpenAPI 3.1.
- События: JSON с JSON Schema Draft 2020-12 через PostgreSQL Outbox/Inbox.
- Для генератора ASP.NET Core явно задаётся OpenAPI 3.1; значение по умолчанию не используется.

## Проверка пакетов (24.12.2026)

- [EF Core 11.0.1](https://www.nuget.org/packages/Microsoft.EntityFrameworkCore/11.0.1) опубликован, целевая платформа .NET 11. Все пакеты Microsoft.EntityFrameworkCore.* закрепляются на одной версии.
- [Npgsql EF Core 11.0.0](https://www.nuget.org/packages/Npgsql.EntityFrameworkCore.PostgreSQL/11.0.0) опубликован, целевая платформа .NET 11.
- [Npgsql 11.0.0](https://www.nuget.org/packages/Npgsql/11.0.0) опубликован; целевая платформа .NET 10 допускает использование на .NET 11.

Наличие пакетов и совместимость целевых платформ подтверждены по NuGet. Полный граф зависимостей, restore, сборка, миграции и работа с PostgreSQL/PgBouncer остаются предметом технической верификации. Версии baseline не изменены.
