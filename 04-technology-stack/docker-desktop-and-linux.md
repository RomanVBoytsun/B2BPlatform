# Среда разработки и перенос на Linux

[← Назад к технологическому стеку](README.md)

Подробности настройки рабочей станции и переноса контейнерной среды. Состав технологий и их версии приведены в [каталоге технологического стека](README.md).

## Рабочая станция

- Проект открывается в Visual Studio Code из Ubuntu WSL 2 через Remote - WSL.
- Исходники, репозиторий и bind-mounted файлы размещаются в Linux-файловой системе WSL 2, не в /mnt/c.
- Для полноценной работы Testcontainers из WSL требуется WSL integration и доступ к Docker Engine API.
- Используются Linux containers. Windows containers не требуются.
- Проектный профиль: минимум 16 ГБ RAM, 4 логических CPU и 100 ГБ свободного SSD; рекомендуется 32 ГБ RAM, 8+ CPU и 200 ГБ SSD.

## Локальная контейнерная среда

Docker Desktop используется только на Windows-рабочих станциях, не на сервере. Для проекта применяется WSL 2 backend. Docker VMM не используется как основной backend Testcontainers без отдельного подтверждения совместимости.

**Условие лицензирования:** Docker Desktop допускается к использованию только после подтверждения бесплатного Educational Use для каждого участника. Если условие не выполняется, локальная разработка выполняется в Linux-среде с Docker Engine.

## Единая конфигурация

Для разработки и Linux-развёртывания используется один проект Docker Compose и общие Dockerfile. Конфигурация и секреты передаются через окружение и защищённые файлы; секреты не встраиваются в образы и не хранятся в Git. Различия между хостами допускаются только через override-файлы при необходимости.

## Целевая серверная среда

Целевая платформа — Ubuntu Server LTS с Docker Engine и Compose plugin. Docker Desktop на сервер не устанавливается.

## Перенос

Контейнеры и образы на Linux пересоздаются из Dockerfile и Compose. Данные PostgreSQL переносятся через pgBackRest backup/restore по [ADR-138](../project-management/06-decision-log/ADR-138-pgbackrest-backup-and-restore-for-prototype.md). Копирование работающего PGDATA, внутреннего хранилища Docker Desktop или виртуального диска WSL 2 не используется.

## Сверка выпусков (24.12.2026)

| Компонент | Baseline | Результат |
|---|---|---|
| [Ubuntu Server](https://documentation.ubuntu.com/release-notes/26.04/) | 26.04 LTS | Подтверждён; доступен 26.04.1, стандартная поддержка до весны 2031 |
| [Docker Desktop](https://docs.docker.com/desktop/release-notes/) | 4.103.0 | Подтверждён, включает Engine 29.10.2 |
| [Docker Engine](https://docs.docker.com/engine/release-notes/29/) | 29.10.2 | Подтверждён, содержит исправления безопасности |
| [Compose](https://github.com/docker/compose/releases/tag/v5.8.1) | 5.8.1 | Подтверждён |
| [Buildx](https://github.com/docker/packaging/releases) | 0.39.1 | Публикация подтверждена; фактическая установка проверяется T13 |

Baseline не изменён. Наличие выпусков не подтверждает установку на Ubuntu 26.04, совместимость WSL или выполнение T13. Проверяются фактические версии CLI, Engine, Compose и Buildx на обеих средах, доступ Testcontainers к API, сборка и запуск общего Compose-проекта. Условие Educational Use остаётся обязательным.

## Последовательность переноса на Linux

```mermaid
sequenceDiagram
    participant D as Разработчик / WSL 2
    participant G as Git
    participant L as Linux / Docker Engine
    participant P as PostgreSQL / pgBackRest
    D->>G: Dockerfile, Compose и исходники
    L->>G: Получить закреплённую ревизию
    L->>L: Проверить версии, конфигурацию и собрать образы
    opt Перенос существующих данных
        L->>P: Восстановление по ADR-138
        P-->>L: Результат восстановления и проверки
    end
    L->>L: Запуск и проверка готовности сервисов
    L-->>D: Протокол проверки T13
```

Схема является планом проверки, а не протоколом выполненного развёртывания. Секреты передаются вне Git.
