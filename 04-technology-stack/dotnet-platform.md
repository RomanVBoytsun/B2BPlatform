# .NET 11: разработка, сборка и Linux runtime

## Выбор версии и поддержка

На 17.12.2026 актуальный стабильный выпуск — .NET 11.0.1, SDK 11.0.101 (выпуск 08.12.2026). .NET 11 относится к STS и поддерживается до 14.11.2028. .NET 10 относится к LTS, но на эту дату его срок поддержки также заканчивается 14.11.2028. Следовательно, выбор .NET 11 не даёт более длинного календарного окна поддержки, чем .NET 10; основание выбора — разработка с использованием текущего поколения платформы и согласованность зависимостей, а не преимущество по сроку поддержки.

Обязательное правило: поддерживать актуальный patch .NET 11 в течение всего жизненного цикла. При выходе следующего поколения или приближении конца поддержки отдельно планировать переход, не оставлять проект на неподдерживаемом runtime.

## IDE и SDK разработчиков

Для Visual Studio требуется версия 2026 18.12 или выше для официально поддерживаемой разработки с .NET 11. Visual Studio 2026 18.0+ поддерживает .NET 10, но не является минимально поддерживаемой версией для target framework net11.0. При выборе Visual Studio для всех четырёх рабочих станций это требование должно быть проверено. Visual Studio Code с C# Dev Kit может использовать установленный .NET SDK; этот вариант также требует общего закрепления версии SDK.

Закреплённая версия SDK — 11.0.101. Для Windows доступен официальный установщик. Для воспроизводимой командной сборки и CI использовать SDK container image mcr.microsoft.com/dotnet/sdk:11.0.101-resolute, закрепляя digest в манифесте после проверки. Официальные теги существуют для Linux AMD64 и ARM64 на базе Ubuntu 26.04.

## Сборка и развёртывание в контейнерах

Рекомендуемая модель:
- SDK image используется для restore, build, test и создания migration bundles;
- ASP.NET runtime image используется для запуска API/worker приложений;
- SDK и компилятор не попадают в runtime image;
- целевой Linux-хост не требует установки .NET SDK или ASP.NET Runtime на ОС: среда выполнения поставляется внутри контейнера;
- локальные и серверные образы собираются из одних Dockerfile с multi-stage build.

Для runtime предварительно закреплён официальный образ mcr.microsoft.com/dotnet/aspnet:11.0.1-resolute. Перед окончательной фиксацией проверить digest, manifest и фактические платформы linux/amd64 и linux/arm64. Для SDK использовать mcr.microsoft.com/dotnet/sdk:11.0.101-resolute. Не использовать плавающий тег latest.

Отдельное замечание по установке SDK непосредственно на Ubuntu 26.04: Microsoft Learn указывает поддержку .NET 11 на этой ОС, но в таблице package feeds .NET 11 не обозначен как пакет built-in Ubuntu feed или .NET backports. Поэтому установка SDK на Linux-хост не является базовым способом сборки проекта; SDK container image снимает зависимость от различий пакетных каналов хоста.

## EF Core и Npgsql

Для новой разработки предварительно согласованный набор:
- Microsoft.EntityFrameworkCore 11.0.1 и Relational 11.0.1;
- Npgsql.EntityFrameworkCore.PostgreSQL 11.0.0;
- Npgsql 11.0.0.

Провайдер Npgsql 11.0.0 предназначен для net11.0 и требует EF Core/Relational версии не ниже 11.0.0 и ниже 12.0.0, а также Npgsql не ниже 11.0.0. Таким образом, выбранные версии удовлетворяют заявленным диапазонам зависимостей. Это подтверждает согласованность метаданных пакетов, но не заменяет restore/build/test.

Провайдер EF Core 11 добавляет поддержку ряда возможностей PostgreSQL 18, в том числе temporal constraints WITHOUT OVERLAPS и JSON expression indexes. Использовать эти возможности только там, где они обоснованы моделью данных и принятыми архитектурными решениями.

В Npgsql EF provider 11 переименован класс NpgsqlServiceCollectionExtensions в NpgsqlEntityFrameworkServiceCollectionExtensions. Обычные вызовы extension methods менять не требуется; прямые ссылки на старый класс нужно исправить. После обновления пакетов все проекты должны быть пересобраны.

## Открытые проверки

Совместимость Testcontainers 4.17.0, xUnit v3 4.0.4, Playwright .NET 1.66.0, OpenTelemetry .NET 1.22.0 и остальных тестовых/диагностических пакетов с net11.0 должна подтверждаться фактическим locked restore, build и test. Совместимость по нижнему target framework или NuGet metadata сама по себе не является результатом испытания.

## Официальные источники

- [Политика поддержки .NET](https://dotnet.microsoft.com/en-us/platform/support/policy)
- [Выпуск .NET 11.0.1](https://github.com/dotnet/core/blob/main/release-notes/11.0/11.0.1/11.0.1.md)
- [Установка .NET на Windows и матрица Visual Studio](https://learn.microsoft.com/en-us/dotnet/core/install/windows)
- [Официальные теги .NET SDK images](https://github.com/dotnet/dotnet-docker/blob/main/README.sdk.md)
- [Официальные теги ASP.NET runtime images](https://github.com/dotnet/dotnet-docker/blob/main/README.aspnet.md)
- [Npgsql EF Core 11 release notes](https://www.npgsql.org/efcore/release-notes/11.0.html)
- [Npgsql EF Core provider 11.0.0 и зависимости](https://www.nuget.org/packages/Npgsql.EntityFrameworkCore.PostgreSQL/11.0.0)
- [Testcontainers 4.17.0](https://www.nuget.org/packages/Testcontainers/4.17.0)
