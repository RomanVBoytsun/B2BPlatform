# DP-11 — SLA Pause, Exception, Breach и Escalation

**Статус:** исторический материал для последующих продуктовых этапов; не меняет объём Этапа 0, утверждённые полномочия, этапность, технологическую основу и статусы испытаний. [Границы применения и содержание](../../README.md).

Исходный SHA-256: `be9c8152f00192f87c970978ac3f4c4cdfebd7daeccbc8f0f2b565414c21c2aa`. Содержательная часть сохранена; старые переходы приведены как текстовые названия, связи внутри сохранённого комплекта — относительные ссылки.

---

**Статус:** Architecture Design. Логическая модель и инварианты определены; API/ER, реализация и VT-93–101 — Not Run.

## 1. Границы
- Calendar Exclusion — заранее заданный нерабочий период в юридической Calendar Revision DP-09.
- SLA Pause — временная остановка конкретного SLA Measurement по разрешённому договором основанию.
- SLA Exception — индивидуально разрешённое исключение события/периода/объёма из конкретного измерения либо применение специального правила.
- SLA Breach — результат конкретной Calculation Revision, а не финансовое начисление.
- SLA Escalation — уведомление/маршрутизация по версии политики; не меняет договор, приёмку или финансовый документ.

## 2. SLA Pause
Кандидаты сущностей: SLAPauseRequest, SLAPauseDecision, SLAPauseInterval. Обязательные поля: pause_id, measurement_id(s), contract_version/position, reason_code, requester/actor, requested_at, proposed_effective_from, approved_by/authority_decision, approved_at, effective_from, effective_to, maximum_duration/next_review_at, evidence_refs, policy_revision, decision_revision, aggregate_version и audit reference.

Жизненный цикл: Requested → Approved → Active → Ended → Applied. Дополнительные исходы: Rejected, Disputed, Revoked.

1. Запрос и решение о приостановлении — см. [раздел 01](../../../../../01-task-statement/05-platform-functionality/10-spetsializirovannaya-deyatelnost-vladeltsa/01-upravlenie-it-autsorsingom/README.md), 10.01; ретроспективное approval учитывается новой Calculation Revision.
2. Основание входит в договорный allowlist и подтверждается доказательствами начала/окончания.
3. Проверяются полномочия и segregation of duties.
4. Пауза применяется только к перечисленным measurement_id/metric mapping.
5. Активная пауза имеет maximum_duration/next_review_at и ответственного.
6. Неповторное вычитание периодов — см. [раздел 01](../../../../../01-task-statement/05-platform-functionality/10-spetsializirovannaya-deyatelnost-vladeltsa/01-upravlenie-it-autsorsingom/README.md), 10.01; технический кандидат — union при сохранении отдельных интервалов.
7. История перерасчётов — см. [раздел 01](../../../../../01-task-statement/05-platform-functionality/10-spetsializirovannaya-deyatelnost-vladeltsa/01-upravlenie-it-autsorsingom/README.md), 10.01; технический кандидат — новая Calculation Revision.
8. Отзыв основания создаёт Revoked/Disputed и контролируемый пересчёт.

## 3. SLA Exception
Exception содержит exception_id, type, reason_code, contract_version/position, measurement_id, target event/interval, requester, approver, effective interval, evidence, policy_revision, decision_revision, outcome и audit reference. DP-09 определяет юридическую допустимость и семантику; DP-11 фиксирует применение. Exception не меняет исходное событие и не является Pause. Изменение уже рассчитанного периода создаёт новую Calculation Revision.

## 4. SLA Breach
Функциональные требования к подтверждению нарушения — см. [раздел 01](../../../../../01-task-statement/05-platform-functionality/10-spetsializirovannaya-deyatelnost-vladeltsa/01-upravlenie-it-autsorsingom/README.md), 10.01; Breach ссылается на полную Calculation Revision после учёта календаря и применимых пауз/исключений. Финальный breach запрещён при PendingConfirmation критичного stop event или недостаточном календарном покрытии.

Результаты: NotEvaluated, WithinTarget, AtRisk (если определён прогнозный порог), Breached, Disputed, Superseded, ClearedByRecalculation. Идентичность: measurement_id + calculation_revision + breach_rule_revision. Dispute не останавливает измерение и не снимает breach автоматически. Денежная санкция/service credit относится к DP-13; приёмка — к DP-12.

## 5. SLA Escalation
Политика версионируется и определяет severity, time/level, recipient role/scope, channel и acknowledgement deadline. Идемпотентный ключ: breach_id + calculation_revision + escalation_policy_revision + level + recipient_scope. Состояния Raised, Delivered, Acknowledged, Failed, Resolved, Superseded — разные этапы уведомления. Сохранение истории и корректирующих решений — см. [раздел 01](../../../../../01-task-statement/05-platform-functionality/10-spetsializirovannaya-deyatelnost-vladeltsa/01-upravlenie-it-autsorsingom/README.md), 10.01; при снятии breach формируется корректирующее уведомление.

## 6. Транзакционные гарантии
Pause/Exception decision, aggregate_version и Outbox intent фиксируются одной локальной транзакцией. Calculation Revision и outbox фиксируются атомарно. Идемпотентность — по business key; конкурентные команды защищены expected_version. Распределённая транзакция с DP-09/10/12/13 не используется.

## 7. Связанные материалы
- [DDD-паспорт DP-11](README.md)
- [Доменная модель](domain-model.md)
- [Команды и события](commands-events.md)
- [Владение данными](data-ownership.md)
- [Транзакционные сценарии](transaction-test-cases.md)
- Реестр VT
