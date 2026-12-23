# ADR-025 — PostgreSQL HA и отказовые домены

**Область:** исторический технический проект для последующих этапов; не действующая модель развёртывания, не принятое решение о технологии, сроках, ролях, версии или числе узлов. Исторический статус Accepted не означает согласование в текущем проекте, испытания не выполнялись при объединении. [Границы и содержание](../README.md).

---

## Контекст

Prototype использует один PostgreSQL instance с отдельными логическими БД. Это общий физический, административный и отказовый домен. Production требует отдельного проектирования доступности, восстановления и ограничения радиуса отказа.

## Решение

1. Логическое разделение Central Owner DB, Owner Business DB, IAM DB и Tenant DB сохраняется независимо от физической топологии.
2. Для Production критичные PostgreSQL clusters проектируются по паттерну единственного Primary, Standby в независимом failure domain, quorum/consensus, failover controller и fencing старого Primary.
3. Promotion Standby запрещён, пока fencing прежнего Primary не подтверждён. При неоднозначности действует fail-closed.
4. Backup и WAL archive находятся в отдельном административном и отказовом домене; backup считается пригодным только после фактического restore.
5. PITR и восстановление отдельной Tenant DB из общего cluster backup выполняются через изолированную recovery environment и Recovery Gate.
6. Cluster-level fencing не заменяет tenant-level fencing при переносе Tenant DB; оба механизма проверяются совместно.
7. Синхронная/асинхронная репликация, количество узлов/зон и целевые RTO/RPO выбираются по NFR и измерениям.

## Последствия

- Prototype не объявляется HA и не обещает автоматический failover.
- Patroni, etcd/Consul и другие средства остаются кандидатами, а не утверждённым стеком.
- Нужны PoC-HA-01, restore drills, runbooks, мониторинг и доказательства реальных отказовых доменов.

## Связанные документы

- [PostgreSQL HA и отказовые домены](postgresql-ha-and-failure-domains.md)
- [Production topology](../production-topology-draft.md)
- [PoC-HA-01](poc-postgresql-ha.md)
