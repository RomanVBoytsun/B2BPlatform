# Отраслевые договоры, исполнение, SLA, приёмка и развитие BPM

Исторические материалы, сохранённые для анализа на последующих продуктовых этапах. [Действующая архитектура](../../../03-architecture/prototype-baseline.md) и [реестр Этапа 0](../../../02-functional-requirements/stage-0/02-register.md) имеют приоритет. Старые типы, модели, распределение контуров и статусы не устанавливают реализацию. Устаревшая модель CT-001 и самостоятельные правила прежней авторизации не перенесены.

## Отраслевые договорные модели

- [Каталог хозяйственных договоров CT-002–015](contract-model/02-industry-contract-types.md).
- [CT-014 — договор ИТ-аутсорсинга](contract-model/07-it-outsourcing-contract.md).
- [CT-015 — договор сопровождения продуктов на платформе 1С](contract-model/08-onec-support-contract.md).
- [Owner Business — совместная модель CT-014 и CT-015](contract-model/09-owner-business-common-model.md).
- [Перевозочные договоры — CT-002 / CT-003 / CT-012](contract-model/10-transport-contract-group.md).
- [Договоры ремонта и обслуживания — CT-004 / CT-008](contract-model/11-wagon-maintenance-contract-group.md).
- [Договоры управления вагонным парком — CT-006 / CT-007 / CT-013 / CT-009](contract-model/12-wagon-fleet-contract-group.md).
- [Договоры отстоя и выбытия подвижного состава — CT-005 / CT-010 / CT-011](contract-model/13-wagon-storage-disposal-contract-group.md).
- [Общие хозяйственные возможности договоров](contract-model/14-unified-contract-model.md).
- [Матрица применимости общих возможностей — CT-002–015](contract-model/15-unified-model-applicability.md).
- [Сквозная матрица договорной модели CT-002–015](contract-model/16-cross-contract-domain-matrix.md).

## Доменные контексты

### contract-management

- [Contract Management — DDD-паспорт](contexts/contract-management/README.md).
- [Contract Management — команды и события](contexts/contract-management/commands-events.md).
- [Contract Management — межконтекстные контракты](contexts/contract-management/context-contracts.md).
- [Contract Management — владение данными, транзакции и безопасность](contexts/contract-management/data-ownership.md).
- [Contract Management — доменная модель](contexts/contract-management/domain-model.md).
- [Contract Management — оценка сервисной границы](contexts/contract-management/service-boundary-assessment.md).

### it-outsourcing

- [CT-014 — DDD-паспорт](contexts/it-outsourcing/README.md).
- [Навигационный аудит DDD-контекста CT-014](contexts/it-outsourcing/audit.md).
- [CT-014 — команды и доменные события](contexts/it-outsourcing/commands-events.md).
- [CT-014 — межконтекстные контракты](contexts/it-outsourcing/context-contracts.md).
- [CT-014 — оценка сервисных границ](contexts/it-outsourcing/service-boundary-assessment.md).
- [CT-014 — базовые переходы состояний](contexts/it-outsourcing/state-transitions.md).
- [CT-014 — реестр открытых технических решений](contexts/it-outsourcing/technical-decisions.md).
- [CT-014 — индивидуальный реестр трассируемости](contexts/it-outsourcing/traceability.md).
- [CT-014 — сценарии проверки транзакций](contexts/it-outsourcing/transaction-test-cases.md).
- [CT-014 — транзакции и конкурентные операции](contexts/it-outsourcing/transactions.md).
- [CT-014 — кандидаты специализированных UC](contexts/it-outsourcing/use-cases.md).

### service-fulfilment

- [Service Fulfilment — DDD-паспорт](contexts/service-fulfilment/README.md).
- [Service Fulfilment — команды и события](contexts/service-fulfilment/commands-events.md).
- [Service Fulfilment — межконтекстные контракты](contexts/service-fulfilment/context-contracts.md).
- [Service Fulfilment — владение данными, транзакции и безопасность](contexts/service-fulfilment/data-ownership.md).
- [Service Fulfilment — доменная модель](contexts/service-fulfilment/domain-model.md).
- [Service Fulfilment — оценка сервисной границы](contexts/service-fulfilment/service-boundary-assessment.md).

### sla-management

- [SLA Management — DP-11: DDD-паспорт](contexts/sla-management/README.md).
- [SLA Management — команды и события](contexts/sla-management/commands-events.md).
- [SLA Management — межконтекстные контракты](contexts/sla-management/context-contracts.md).
- [SLA Management — владение данными, транзакции и безопасность](contexts/sla-management/data-ownership.md).
- [SLA Management — доменная модель](contexts/sla-management/domain-model.md).
- [DP-10 → DP-11 — контракт контрольных событий SLA](contexts/sla-management/event-contracts.md).
- [DP-11 — SLA Pause, Exception, Breach и Escalation](contexts/sla-management/pause-breach-escalation.md).
- [DP-11 SLA Management — транзакционные сценарии](contexts/sla-management/transaction-test-cases.md).

### service-acceptance

- [Service Acceptance — DP-12: DDD-паспорт](contexts/service-acceptance/README.md).
- [DP-12 Service Acceptance — команды и события](contexts/service-acceptance/commands-events.md).
- [DP-12 Service Acceptance — межконтекстные контракты](contexts/service-acceptance/context-contracts.md).
- [DP-12 Service Acceptance — владение данными, транзакции и безопасность](contexts/service-acceptance/data-ownership.md).
- [DP-12 Service Acceptance — доменная модель](contexts/service-acceptance/domain-model.md).
- [DP-12 Service Acceptance — переходы состояний](contexts/service-acceptance/state-transitions.md).
- [DP-12 Service Acceptance — транзакционная граница TX-06](contexts/service-acceptance/transaction-boundary.md).
- [DP-12 Service Acceptance — транзакционные сценарии](contexts/service-acceptance/transaction-test-cases.md).

## Проект развития BPM

- [BPM Platform — расширенная функциональная модель](bpm-platform.md).

## Схемы

- [ct-014-acceptance-settlement](images/ct-014-acceptance-settlement.svg).
- [ct-014-contract-access](images/ct-014-contract-access.svg).
- [ct-014-contract-lifecycle](images/ct-014-contract-lifecycle.svg).
- [ct-014-ddd-acceptance-boundary](images/ct-014-ddd-acceptance-boundary.svg).
- [ct-014-ddd-aggregates](images/ct-014-ddd-aggregates.svg).
- [ct-014-ddd-command-event](images/ct-014-ddd-command-event.svg).
- [ct-014-ddd-contracts](images/ct-014-ddd-contracts.svg).
- [ct-014-ddd-partial-acceptance](images/ct-014-ddd-partial-acceptance.svg).
- [ct-014-ddd-responsibilities](images/ct-014-ddd-responsibilities.svg).
- [ct-014-ddd-service-options](images/ct-014-ddd-service-options.svg).
- [ct-014-ddd-state-transitions](images/ct-014-ddd-state-transitions.svg).
- [ct-014-ddd-transactions](images/ct-014-ddd-transactions.svg).
- [ct-014-execution-model](images/ct-014-execution-model.svg).
- [ct-014-execution-states](images/ct-014-execution-states.svg).
- [ct-014-financial-document-flow](images/ct-014-financial-document-flow.svg).
- [ct-014-planned-execution](images/ct-014-planned-execution.svg).
- [ct-014-planned-obligation-identity](images/ct-014-planned-obligation-identity.svg).
- [ct-014-service-fulfilment](images/ct-014-service-fulfilment.svg).
- [ct-014-service-position-versioning](images/ct-014-service-position-versioning.svg).
- [ct-014-sla-event-model](images/ct-014-sla-event-model.svg).
- [ct-014-traceability](images/ct-014-traceability.svg).
- [ct-014-workitem-task-result](images/ct-014-workitem-task-result.svg).
- [owner-business-boundaries](images/owner-business-boundaries.svg).
- [owner-business-ct014-ct015](images/owner-business-ct014-ct015.svg).
- [transport-contract-group](images/transport-contract-group.svg).
- [wagon-fleet-contract-group](images/wagon-fleet-contract-group.svg).
- [wagon-maintenance-contract-group](images/wagon-maintenance-contract-group.svg).
- [wagon-storage-disposal-contract-group](images/wagon-storage-disposal-contract-group.svg).

- [Восемь предметных DDD-моделей железнодорожной деятельности](railway-domain-candidates.md) — исторические кандидаты объектов, инвариантов и обмена фактами.

[К историческим данным](../README.md)

- [Профильные UC и отраслевые испытания](verification-scenarios/README.md) — исторические проектные сценарии, не действующая программа.
