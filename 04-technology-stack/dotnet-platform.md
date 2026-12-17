# .NET 11: разработка, сборка и Linux runtime

## Выбор версии и поддержка

На 17.12.2026 актуальный стабильный выпуск — .NET 11.0.1, SDK 11.0.101 (выпуск 08.12.2026). .NET 11 относится к STS и поддерживается до 14.11.2028. .NET 10 относится к LTS, но на эту дату его срок поддержки также заканчивается 14.11.2028. Следовательно, выбор .NET 11 не даёт более длинного календарного окна поддержки, чем .NET 10; основание выбора — разработка с использованием текущего поколения платформы и согласованность зависимостей, а не преимущество по сроку поддержки.

Обязательное правило: поддерживать актуальный patch .NET 11 в течение всего жизненного цикла. При выходе следующего поколения или приближении конца поддержки отдельно планировать переход, не оставлять проект на неподдерживаемом runtime.

## IDE и SDK разработчиков

Среда разработки проекта — Visual Studio Code, не Visual Studio. Для C# устанавливаются официальные расширения Microsoft C# и C# Dev Kit. VS Code работает как редактор и оболочка разработки; компиляцию, restore, тестирование и запуск выполняет .NET SDK через CLI/MSBuild. C# Dev Kit обеспечивает поддержку проектов и решений, IntelliSense, навигацию, обнаружение/запуск тестов и отладку. Требование Visual Studio 2026 18.12+ к проекту не относится: оно действует для полноценной IDE Visual Studio, которую команда не выбирает.

Рекомендуемая схема на Windows с Docker Desktop/WSL 2: VS Code устанавливается в Windows; исходники находятся в файловой системе Ubuntu WSL 2; проект открывается через Remote - WSL (`code .` из каталога проекта в WSL). Расширения C# и C# Dev Kit устанавливаются/запускаются в WSL-контексте. В WSL должен быть доступен закреплённый .NET SDK 11.0.101 для IntelliSense, design-time build, тестового обнаружения и отладки. Для полностью воспроизводимых сборок и CI дополнительно используется тот же закреплённый SDK container image. Не следует полагаться только на SDK внутри Docker image для работы C# Dev Kit: редактору нужен доступный в его remote environment dotnet CLI.

Для всех четырёх разработчиков фиксируется единый набор расширений и рекомендуемых настроек workspace; версии расширений и SDK проверяются при подготовке рабочей станции. C# Dev Kit требует входа в учётную запись Microsoft/Visual Studio; до стандартизации проверить применимые условия использования и доступность необходимых функций для каждого участника.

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
- [Установка .NET и использование VS Code](https://learn.microsoft.com/en-us/dotnet/core/install/windows)
- [Работа с C# в VS Code](https://code.visualstudio.com/docs/languages/csharp)
- [Использование .NET в VS Code](https://code.visualstudio.com/docs/languages/dotnet)
- [Remote Development using WSL](https://code.visualstudio.com/docs/remote/wsl)
- [C# Dev Kit в Visual Studio Marketplace](https://marketplace.visualstudio.com/items?itemName=ms-dotnettools.csdevkit)
- [Официальные теги .NET SDK images](https://github.com/dotnet/dotnet-docker/blob/main/README.sdk.md)
- [Официальные теги ASP.NET runtime images](https://github.com/dotnet/dotnet-docker/blob/main/README.aspnet.md)
- [Npgsql EF Core 11 release notes](https://www.npgsql.org/efcore/release-notes/11.0.html)
- [Npgsql EF Core provider 11.0.0 и зависимости](https://www.nuget.org/packages/Npgsql.EntityFrameworkCore.PostgreSQL/11.0.0)
- [Testcontainers 4.17.0](https://www.nuget.org/packages/Testcontainers/4.17.0)
