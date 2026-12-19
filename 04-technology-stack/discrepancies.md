# Расхождения технологического стека

Статус: зафиксировано для последующей оценки. Нормативным остаётся [утверждённый стек](README.md) от 17.12.2026 (ADR-139). Предыдущая редакция от 06.12.2026 приведена исключительно для сравнения. Записи не изменяют границы прототипа и не являются решениями о внедрении.

| ID | Область | Основная редакция | Предыдущая редакция |
|---|---|---|---|
| TS-D01 | Backend | .NET 11.0.1, EF Core 11, Npgsql 11 | .NET 10.0.15 LTS, EF Core 10, Npgsql 10 |
| TS-D02 | Frontend | TypeScript 7.0.2, условный fallback 6.0.3 | TypeScript 6.0.x |
| TS-D03 | Сборка frontend | npm 11.21.3, Vite 8.4.4 | pnpm 10.x, Vite 7.x |
| TS-D04 | BPM designer | Не указан в каталоге | React Flow 12.11.x |
| TS-D05 | Gateway/BFF | Caddy, без отдельного YARP | YARP 2.3.0, Caddy, BFF-модуль |
| TS-D06 | Асинхронная доставка | PostgreSQL Outbox/Inbox, .NET Workers | RabbitMQ 4.4.1, Outbox/Inbox, DLQ |
| TS-D07 | BPM runtime | Temporal исключён из прототипа | Temporal 1.32.2, SDK 1.22.0, отдельная БД, PoC |
| TS-D08 | IAM | Keycloak 26.8.3 | Keycloak 26.8.2, PoC Organizations |
| TS-D09 | Секреты и workload identity | Защищённая конфигурация окружения, TLS | OpenBao 2.7.3, динамические credentials, PKI, mTLS, Client Credentials, PoC |
| TS-D10 | Объектное хранение | Не указано в каталоге | S3-compatible, MinIO AIStor Enterprise — кандидат с лицензионным gate |
| TS-D11 | Аудит | Independent Audit Service, отдельная PostgreSQL Audit DB | WORM Object Lock, поисковая проекция OpenSearch, product gate |
| TS-D12 | Наблюдаемость | OpenTelemetry SDK, Jaeger только для трассировок, stdout/stderr, k6 | Zabbix 8.0 LTS, OpenTelemetry SDK/Collector, Jaeger |
| TS-D13 | ОС | Ubuntu Server 26.04 LTS | Ubuntu Server 24.04 LTS |
| TS-D14 | Размещение | 12 логических микросервисов | Три приложения |
| TS-D15 | Контракты событий | JSON Schema 2020-12, JsonSchema.Net | AsyncAPI 3.x + JSON Schema 2020-12 |
| TS-D16 | Пул соединений | PgBouncer 1.26.2, session pooling, Npgsql pooling=false | Не указан в сводном baseline |
| TS-D17 | Резервирование | pgBackRest 2.60.1, full + WAL/PITR, без incremental | WAL/PITR, отдельный gate промышленного HA/DR |
| TS-D18 | Caddy | 2.11.9, TLS на каждом сетевом участке | 2.11.7, TLS termination и reverse proxy |
| TS-D19 | Версионирование | Точные версии в каталоге, digest в манифестах | Major/minor в baseline, patch в lock-файлах и digest |
| TS-D20 | Этапность | Этап 4, ADR-139, программа T01–T38 | Этап 11, ADR-028, отдельные TS-01–TS-10 gates |

Все записи ожидают оценки. Отсутствие компонента в сводном каталоге не означает его исключения из всего проекта.

Охват: сопоставлены сводные каталоги и предыдущий нормативный baseline. Детальные подразделы, иллюстрации и связанные ADR ещё не сверены; перечень предварительный.

[К технологическому стеку](README.md)
