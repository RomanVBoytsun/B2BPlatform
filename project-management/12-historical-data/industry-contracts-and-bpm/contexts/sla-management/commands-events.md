# SLA Management — команды и события

**Статус:** исторический материал для последующих продуктовых этапов; не меняет объём Этапа 0, утверждённые полномочия, этапность, технологическую основу и статусы испытаний. [Границы применения и содержание](../../README.md).

Исходный SHA-256: `a5bb6c0ef53128b2f470da67c9ee4650604a6df5ffbba928a2d2a93c422ea38f`. Содержательная часть сохранена; старые переходы приведены как текстовые названия, связи внутри сохранённого комплекта — относительные ссылки.

---

**Статус:** логическая семантика; типоспецифичные API/event schemas и реализация Not Run.

## Команды — кандидаты
- ValidateSLACalendarRevision
- CompileSLACalendarSnapshot
- ActivateSLAProfile
- AmendSLAProfileForFuturePeriod
- StartSLAMeasurement
- RecordSLAEvent
- RequestSLAPause
- ApproveSLAPause
- RejectSLAPause
- EndSLAPause
- RevokeSLAPause
- RequestSLAException
- ApproveSLAException
- RejectSLAException
- ApplySLAPause
- ResumeSLAMeasurement
- ApplySLAException
- CalculateSLA
- RecalculateSLA
- RegisterSLADispute
- ResolveSLADispute
- EscalateSLA
- ResolveSLAEscalation
- ReconcileSLAOperation

Команды проверяют scope, договорное основание, версии профиля/Calendar Revision/Calendar Snapshot/tzdb/правил, полномочия и expected aggregate version. Ручная корректировка требует основания и не удаляет исходные факты.

## События — кандидаты
- SLACalendarSnapshotCompiled / SLACalendarCompilationRejected
- SLAProfileActivated / SLAProfileRevisionCreated
- SLAMeasurementStarted
- SLAEventRecorded
- SLAPauseRequested / SLAPauseApproved / SLAPauseRejected / SLAPauseEnded / SLAPauseRevoked
- SLAExceptionRequested / SLAExceptionApproved / SLAExceptionRejected / SLAExceptionApplied
- SLAPauseApplied / SLAMeasurementResumed
- SLAExceptionApplied
- SLAMetricMeasurementStarted / SLAMetricMeasurementStopped
- SLACalculationCompleted / SLACalculationSuperseded
- SLABreachDetected / SLABreachDisputed / SLABreachSuperseded / SLABreachClearedByRecalculation
- SLADisputeRegistered / SLADisputeResolved
- SLAEscalationRaised / SLAEscalationDelivered / SLAEscalationAcknowledged / SLAEscalationFailed / SLAEscalationResolved / SLAEscalationSuperseded
- SLAReconciliationRequired / SLAReconciled

Входящее событие соответствует [контракту DP-10 → DP-11](event-contracts.md): общий envelope, source revision, occurred_at/recorded_at, actor/authority, subject correlation, scope, evidence и типоспецифичный payload. Дедупликация строится по устойчивому ключу источника; поздние события инициируют контролируемый пересчёт, а не отбрасываются по времени поступления.
