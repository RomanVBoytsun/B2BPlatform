# Управление доверием, объектное хранение, защищённый аудит и промышленный мониторинг

Комплект исторических разработок для последующего технологического анализа. Ни один исторический выбор не заменяет [действующий стек](../../../04-technology-stack/README.md), [реестр расхождений](../../../04-technology-stack/discrepancies.md) или этапность основного проекта. Сохраняются кандидаты OpenBao, PKI/Workload Identity, S3/MinIO AIStor, WORM/OpenSearch, Zabbix/OpenTelemetry Collector, критерии и технические проекты — не нормативный baseline и не доказательства испытаний. Старые выборы YARP/BFF, RabbitMQ, Temporal, React Flow, AsyncAPI и устаревшие версии не переносятся как решения. Расширенная функциональная модель BPM уже находится в отдельном историческом комплекте.

## Содержание

- [Объектное хранение и критерии выбора защищённого хранилища](object-storage-selection.md)
- [Промышленный мониторинг и наблюдаемость](production-observability.md)
- [Technical Root of Trust — технический корень доверия](security/07-technical-root-of-trust.md)
- [Secrets Management — управление секретами](security/08-secrets-management.md)
- [Key Management — управление криптографическими ключами](security/09-key-management.md)
- [Service Identity — служебные идентичности](security/10-service-identity.md)
- [Independent Audit — независимый аудит](security/12-independent-audit.md)
- [Workload Identity и аутентификация служебных компонентов](security/21-workload-identity-and-service-authentication.md)
- [ADR-024 — Workload Identity и аутентификация служебных компонентов](security/adr-024-workload-identity.md)
- [PoC-AUDIT-WORM-01 — WORM Object Storage для независимого аудита](validation/poc-audit-worm.md)
- [PoC-WI-01 — Workload Identity, mTLS и tenant-bound Secrets](validation/poc-workload-identity.md)

[К историческим данным](../README.md)
