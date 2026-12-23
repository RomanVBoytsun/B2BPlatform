# DP-11 — SLA Pause, Exception, Breach и Escalation

## 1. Разделение механизмов
- **Calendar Exclusion** — заранее заданный нерабочий/исключённый интервал в юридической Calendar Revision DP-09; формирует базовый рабочий календарь.
- **SLA Pause** — временная остановка конкретного SLA Measurement по договорному основанию после выполнения условий подтверждения.
- **SLA Exception** — индивидуально разрешённое исключение события/периода/объёма из конкретного измерения либо применение специального договорного правила.
- **SLA Breach** — результат конкретной Calculation Revision, а не финансовое начисление.
- **SLA Escalation** — уведомление/маршрутизация по версии политики; не изменяет договор, приёмку или финансовый документ.

Отсутствие ответа, спор, приостановление услуги, ожидание или назначение статуса не образуют Pause/Exception автоматически.

## 2. SLA Pause
Кандидаты сущностей: SLAPauseRequest, SLAPauseDecision, SLAPauseInterval. Обязательные атрибуты: pause_id, measurement_id(s), contract_version/position, reason_code, requester/actor, requested_at, proposed_effective_from, approved_by/authority_decision, approved_at, effective_from, effective_to, maximum_duration/next_review_at, evidence_refs, policy_revision, decision_revision, aggregate_version и audit reference.

Жизненный цикл: Requested → Approved → Active → Ended → Applied. Дополнительные исходы: Rejected, Disputed, Revoked.

Инварианты:
1. Ретроспективное approval учитывается новой Calculation Revision.
2. Основание входит в договорный allowlist, относится к стороне/услуге и подтверждается доказательствами начала и окончания.
3. Проверяются полномочия и segregation of duties; self-approval запрещён, если политика требует независимого approval.
4. Пауза применяется только к перечисленным measurement_id/metric mapping; массовое распространение на Incident запрещено без явного договорного mapping.
5. Активная пауза имеет maximum_duration/next_review_at и ответственного. Бессрочная пауза запрещена, если прямо не предусмотрена договором.
6. При проектировании использовать объединение интервалов, сохраняя отдельные решения.
7. Кандидат реализации — новая calculation revision.
8. Отзыв основания создаёт Revoked/Disputed и контролируемый пересчёт, не удаляя доказательства.

## 3. SLA Exception
Exception содержит exception_id, type, reason_code, contract_version/position, measurement_id, target event/interval, requester, approver, effective interval, evidence, policy_revision, decision_revision, outcome и audit reference. DP-09 определяет юридическую допустимость и семантику; DP-11 фиксирует применение.

Exception не меняет исходное событие и не является Pause. Изменение уже рассчитанного периода создаёт новую Calculation Revision. Exception не удаляет предыдущий Breach; при изменении результата создаётся superseding/clearing decision.

## 4. SLA Breach
Breach создаётся только на основании полной Calculation Revision после учёта календаря, применённых пауз/исключений и полноты данных. Нельзя фиксировать финальный breach при PendingConfirmation критичного stop event или недостаточном календарном покрытии.

Результаты: NotEvaluated, WithinTarget, AtRisk (только при явно определённом прогнозном пороге), Breached, Disputed, Superseded, ClearedByRecalculation. Идентичность: measurement_id + calculation_revision + breach_rule_revision. Новая редакция не перезаписывает прежний breach.

Dispute не останавливает измерение и не снимает breach автоматически. Денежная санкция/service credit относится к DP-13; приёмка — к DP-12.

## 5. SLA Escalation
Escalation Policy версионируется и определяет severity, time/level, recipient role/scope, channel и acknowledgement deadline. Идемпотентный ключ: breach_id + calculation_revision + escalation_policy_revision + level + recipient_scope.

Состояния Raised, Delivered, Acknowledged, Failed, Resolved, Superseded отражают разные этапы уведомления. Повтор доставки использует тот же notification_id. Пересчёт, снимающий breach, не удаляет отправленную эскалацию; формируется корректирующее уведомление.

## 6. Транзакционные границы
Pause/Exception decision, aggregate_version и Outbox intent фиксируются одной локальной транзакцией DP-11. Calculation revision и outbox фиксируются атомарно. Идемпотентность — по business key; конкурентные команды защищены expected_version. Распределённая транзакция с DP-09/10/12/13 не используется.

## 7. Связанные материалы
- [DDD-паспорт DP-11](README.md)
- [Доменная модель](domain-model.md)
- [Команды и события](commands-events.md)
- [Владение данными](data-ownership.md)
- [Транзакционные сценарии](transaction-test-cases.md)
- Реестр VT
