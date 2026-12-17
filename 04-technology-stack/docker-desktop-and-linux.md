# Среда разработки и перенос на Linux

## Рабочая станция

- ОС: Windows 11 x64.
- Linux-среда: Ubuntu в WSL 2.
- IDE: Visual Studio Code с расширениями C# и C# Dev Kit через Remote - WSL.
- Исходники и рабочий каталог репозитория размещаются в Linux-файловой системе WSL 2.
- Проектный минимум: 16 ГБ RAM, 4 логических CPU и 100 ГБ свободного SSD; рекомендуется 32 ГБ RAM, 8+ CPU и 200 ГБ SSD.
- Docker Desktop 4.103.0 работает с Linux containers, WSL 2 backend и WSL integration.

## Локальная контейнерная среда

Docker Desktop используется только на Windows-рабочих станциях. Для Testcontainers необходим доступ из WSL к Docker Engine API. Docker VMM не является основным backend для проекта без отдельного подтверждения совместимости.

**Условие:** Docker Desktop допускается к использованию только после подтверждения бесплатного Educational Use для каждого участника. Если условия не выполняются, разработчик использует Docker Engine в Linux-среде.

## Целевая серверная среда

- Ubuntu Server 26.04 LTS.
- Docker Engine 29.10.2.
- Docker Compose plugin 5.8.1.
- Docker Buildx 0.39.1.

Docker Desktop на сервер не устанавливается.

## Единая конфигурация

Для разработки и Linux-развёртывания используется один проект Docker Compose и общие Dockerfile. Конфигурация и секреты передаются через окружение и защищённые файлы; секреты не встраиваются в образы и не хранятся в Git. Различия между хостами допускаются только через override-файлы при необходимости.

## Перенос

Контейнеры и образы на Linux пересоздаются из Dockerfile и Compose. Данные PostgreSQL переносятся через pgBackRest backup/restore по ADR-138. Копирование работающего PGDATA, внутреннего хранилища Docker Desktop или виртуального диска WSL 2 не используется.

