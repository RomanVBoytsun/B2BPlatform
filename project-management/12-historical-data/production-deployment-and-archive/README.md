# Промышленное развёртывание, доверенный выпуск и жизненный цикл архивов

Исторические материалы сохранены для анализа на следующих этапах проекта. Не заменяют [нормативную модель развёртывания](../../../05-deployment/README.md), [стек](../../../04-technology-stack/README.md) и утверждённую архитектуру. Старые конфигурации прототипа, Compose/Caddy/PowerShell, установочные команды, ресурсный бюджет и старые network/DB mappings не перенесены. Архивные сроки не утверждены; проверочные сценарии не считаются выполненными.

## Содержание

- [Архив, восстановление и контролируемое уничтожение данных](archive-and-controlled-destruction.md)
- [ADR-025 — PostgreSQL HA и отказовые домены](ha/adr-025-postgresql-ha.md)
- [PoC-HA-01 — PostgreSQL HA, fencing, backup и DR](ha/poc-postgresql-ha.md)
- [PostgreSQL HA, отказовые домены и инфраструктурное восстановление](ha/postgresql-ha-and-failure-domains.md)
- [Карта фактических узлов и сетевой адресации](node-map-method.md)
- [Production — топология Draft v0.1](production-topology-draft.md)
- [Промышленная инфраструктура и контролируемый переход](production-transition.md)
- [Проверки готовности среды, допуск и доказательства](readiness-and-gates.md)
- [Trusted Deployment — доверенное развёртывание](trusted-deployment.md)

[К историческим данным](../README.md)
