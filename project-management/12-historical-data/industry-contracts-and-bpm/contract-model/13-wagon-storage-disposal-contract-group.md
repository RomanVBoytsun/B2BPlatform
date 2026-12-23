# Договоры отстоя и выбытия подвижного состава — исторические архитектурные и технические материалы CT-005 / CT-010 / CT-011

Кандидаты проектирования; не утверждённые границы сервисов или спецификации API.

| ID | Область | Кандидат проектирования или проверки |
|---|---|---|
| ST-11 | DDD и агрегаты | Кандидаты WagonStorageContract, StorageOrder, StoragePlacement, YardOccupancyFact, PlacementMove, ReleaseFact, StorageCharge; авторитет вместимости/занятости площадки требует отдельного владельца. |
| ST-12 | Команды, события и контракты | RegisterStorageOrder/StorageOrderRegistered, ConfirmYardEntry/YardEntryConfirmed, RecordPlacement/PlacementRecorded, RecordPlacementMove/PlacementMoved, ConfirmYardExit/YardExitConfirmed, SubmitStorageResult/StorageResultSubmitted — кандидаты. |
| ST-13 | Транзакционные гарантии | Коррекция времени версионна; технические гарантии от повторных фактов и несовместимых периодов уточняются при проектировании. |
| ST-14 | Сервисные границы | Общие договорные, приёмочные и финансовые модули; управление инфраструктурой/вместимостью — специализированная область, не микросервис автоматически. |
| ST-15 | Трассируемость и комплексный аудит | UC: заказ места, проверка вместимости, въезд, размещение, перемещение, продление, выезд, спор, приёмка и расчёт; источники фактов и PoC открыты. |
| SC-11 | DDD и агрегаты | Кандидаты ScrapSaleContract, ScrapBatch, ScrapCategory, WeighingRecord, QualityAssessment, ScrapHandover, ScrapOwnershipTransfer, ScrapSettlement; происхождение и титул обязательны. |
| SC-12 | Команды, события и контракты | RegisterScrapBatch/ScrapBatchRegistered, VerifyScrapOrigin/ScrapOriginVerified, RecordWeighing/WeighingRecorded, RecordScrapQuality/ScrapQualityRecorded, ConfirmScrapHandover/ScrapHandoverConfirmed, RecordScrapTitleTransfer/ScrapTitleTransferred — кандидаты. |
| SC-13 | Транзакционные гарантии | Уникальность партии по авторитетному источнику/бизнес-основанию; Техническая защита конкурентных корректировок требует версии и аудита. |
| SC-14 | Сервисные границы | Общие договорные, приёмочные и финансовые модули; классификация/взвешивание и реестр происхождения могут быть специализированными возможностями, границы уточнить при проектировании. |
| SC-15 | Трассируемость и комплексный аудит | UC: образование/происхождение, партия, классификация, взвешивание, качество, передача, титул, оплата, спор и корректировка; правовые требования и метрологические источники проверить. |
| DS-11 | DDD и агрегаты | Кандидаты DisposalWorksContract, DisposalOrder, RollingStockItem, DisposalPermitReference, DisposalStage, RecoveredMaterialBatch, WasteTransferRecord, DisposalResult; авторитетность разрешений/титула и материалов разграничить. |
| DS-12 | Команды, события и контракты | RegisterDisposalOrder/DisposalOrderRegistered, VerifyDisposalAuthority/DisposalAuthorityVerified, RecordDisposalStage/DisposalStageRecorded, ConfirmDisposalCompletion/DisposalCompletionConfirmed, RecordRecoveredMaterial/RecoveredMaterialRecorded, RecordWasteTransfer/WasteTransferRecorded — кандидаты. |
| DS-13 | Транзакционные гарантии | Технические гарантии защиты от повторного результата и конкурентных операций уточняются при проектировании. |
| DS-14 | Сервисные границы | Общие договорные, приёмочные и финансовые возможности; специализированные процессы площадки, безопасности и учёта материалов оцениваются вместе с CT-010 и вагонным парком. |
| DS-15 | Трассируемость и комплексный аудит | UC: проверка полномочий, разрешение, передача объекта, этапы работ, безопасность, завершение, лом/отходы, приёмка, расчёт и спор; правовые и технические PoC обязательны до реализации. |

## Открытые вопросы

- Определить авторитетные источники вместимости площадки, занятости и идентичности вагона; границы конкурентного контроля и изоляции доступа.
- Определить источники идентификации партии, классификаторы, метрологические источники и доказательства происхождения и титула.
- Уточнить технические контракты передачи отходов, разрешительные источники и интеграции.
- Уточнить правовые формулировки, разрешительные требования, тарифы, налоги, классификаторы и интеграции.
- MVP, BC, физические сервисы и PoC открыты.
