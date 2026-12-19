# Independent Audit Service

- **Назначение:** Приём, хранение и разрешённое чтение аудиторских событий.
- **FR:** FR-030; ADR-008, 069, 119, 129, 132.

## Источник событий Document Registry

Регистрация учётной карточки и внешнего юридического номера Document Registry относятся к существующей категории FR-030/ADR-069 «создание и изменение договоров». Выдача внутреннего номера Contract или Participation & Accession не аудируется Document Registry. Новая категория независимого аудита не вводится. Для операций Document Registry применяется асинхронная доставка через Outbox по ADR-128; по ADR-132 они не требуют синхронного подтверждения приёма, поскольку не входят в перечень критических операций.

## Детализация независимого аудита

### Владение и назначение

Independent Audit Service — единственный владелец принятых аудиторских записей. Каждая бизнес-БД пишет собственный Outbox; передача выполняется доверенным producer по внутреннему HTTPS API. Бизнес-сервисы не имеют прямого доступа к Audit DB. Принятая аудиторская запись неизменяема: API изменения и удаления не предоставляются.

Audit DB использует `infra.inbox_event` из общего шаблона v1.0.2 по ADR-144 для дедупликации входящих событий. Запись Inbox и `app.audit_event` выполняется одной транзакцией. Собственный Outbox для Independent Audit не требуется, поскольку сервис не публикует доменные события; `event_id` в `app.audit_event` дополнительно защищён UNIQUE.

Для записи в общий Inbox применяется отображение: `event_id=eventId`; `event_type=audit.event-submission.v1`; `schema_version=1`; `producer_service_id` определяется по проверенной service identity; `operation_id=operationId`; `correlation_id=correlationId`; `causation_id` берётся из `X-Causation-Id` при наличии. `operationId` обязателен во входном `AuditEventSubmission`, чтобы соответствовать `infra.inbox_event.operation_id NOT NULL`.

### Состав аудиторского факта

Запись должна позволять установить категорию действия, субъекта, организацию, объект, время и результат. В зависимости от применимой категории дополнительно передаются operation/correlation identifiers и минимальный контекст, необходимый для объяснения действия. Полные карточки, содержимое чатов, access tokens, пароли, секреты и избыточные персональные данные не передаются.

Аудиторский факт отражает действие на момент его совершения. Последующий отзыв доступа, изменение объекта или прекращение договора не удаляет и не переписывает ранее принятый факт.

### Mapping Document Registry

Worker Document Registry преобразует локальные Outbox-факты в `AuditEventSubmission` по mapping ниже и вызывает `acceptAuditEvent`. Преобразование не меняет исходный `eventId`; повторная доставка использует тот же идентификатор.

| Поле AuditEvent | `document.registered.v1` (DocumentCard) | Outbox-факт регистрации ExternalLegalNumber |
|---|---|---|
| `eventId` | `eventId` общего Event Envelope | Стабильный `eventId` аудиторской Outbox-записи |
| `producerServiceId` | Определяется Independent Audit по проверенной service identity Document Registry | То же |
| `category` | `CONTRACT_CREATE_UPDATE` — существующая категория ADR-069 «создание и изменение договоров» | То же |
| `actorReference` | `payload.actorReference`, из проверенного Actor Context | Actor Reference из проверенного Actor Context, сохранённый в Outbox |
| `organizationId` | `payload.ownerOrganizationId` | `registering_organization_id` |
| `objectType` | `DocumentCard` | `ExternalLegalNumber` |
| `objectId` | `payload.documentId` | `external_number_id` |
| `occurredAt` | `occurredAt` общего Event Envelope | Время успешной регистрации, зафиксированное в Outbox |
| `operationId` | `operationId` общего Event Envelope | `operationId` исходной команды |
| `correlationId` | `correlationId` общего Event Envelope | `correlationId` исходной команды |
| `result` | `SUCCESS` — событие создаётся только после commit успешной регистрации | `SUCCESS` — Outbox-факт создаётся в транзакции успешной регистрации |

`producerServiceId` отсутствует во входном `AuditEventSubmission`: Independent Audit определяет его по аутентифицированной service identity из service token, проверяет разрешённость producer и сохраняет установленное значение в `producer_service_id`. В ответе и при чтении оно возвращается как read-only поле `AuditEvent.producerServiceId`. Любая попытка передать `producerServiceId` во входном теле отклоняется строгой схемой `additionalProperties: false`. `category` использует закрытый технический enum из пяти категорий ADR-069: `ORGANIZATION_LIFECYCLE`, `IDENTITY_ACCESS_MANAGEMENT`, `CONTRACT_CREATE_UPDATE`, `CONTRACT_APPROVAL`, `CLIENT_ACCESS_LIFECYCLE`. Эти коды только представляют существующие бизнес-категории и не расширяют их. Audit API сохраняет только перечисленные поля; номер документа, внешний номер, источник, полное содержимое карточки и другие реквизиты в AuditEvent не передаются. При повторе `eventId` Audit Service возвращает исходное подтверждение без создания второй записи.

| Код категории | Категория ADR-069 |
|---|---|
| `ORGANIZATION_LIFECYCLE` | Подключение и отключение организаций |
| `IDENTITY_ACCESS_MANAGEMENT` | Создание и изменение пользователей, ролей и прав доступа |
| `CONTRACT_CREATE_UPDATE` | Создание и изменение договоров |
| `CONTRACT_APPROVAL` | Согласование и утверждение карточек договоров |
| `CLIENT_ACCESS_LIFECYCLE` | Предоставление и отзыв клиентского доступа |

Регистрация факта внешнего подписания не входит в прототип (ADR-106).

Для ExternalLegalNumber Outbox-аудитный факт является техническим сообщением доставки в Independent Audit, а не новым доменным событием каталога 06.25. Он фиксируется атомарно с `external_legal_number`; отдельный eventType и новая категория FR-030 не вводятся.

### Приём и чтение

- acceptAuditEvent доступен только доверенной service identity producer; событие проверяется по общему envelope и согласованной схеме payload. `correlationId` в `AuditEventSubmission` обязателен и должен совпадать с `X-Correlation-Id`; отсутствие или несовпадение приводит к `400 Bad Request` до записи Inbox/AuditEvent.
- `eventId` — единственный ключ идемпотентности `acceptAuditEvent`; отдельный `Idempotency-Key` не используется. Повтор с тем же `eventId` и идентичным содержимым возвращает исходное подтверждение без повторной записи. Тот же `eventId` с другим содержимым возвращает `409 Conflict`. Уникальность `event_id` обеспечивается БД; содержимое принятого события сверяется с исходным фактом. Успешный `acceptAuditEvent` возвращает синхронный ACK после атомарной фиксации Inbox и AuditEvent; ACK подтверждает устойчивый приём идентифицированного `eventId` и не публикуется как отдельное доменное событие.
- Inbox и сохранение записи фиксируются атомарно в Audit DB.
- queryAuditEvents требует `audit.read`, предоставленного только доверенному пользователю платформенного control plane Владельца. Обычные организационные роли не получают доступ к чтению аудита. Результат ограничивается разрешёнными категориями, объектами и scope; переданный `organizationId` является фильтром, а не основанием расширения доступа.
- Администратор организации не получает право изменять или удалять принятые записи; право чтения аудита не следует автоматически из административной роли.

### Транзакции и подтверждение

Producer фиксирует бизнес-изменение и Outbox одной локальной транзакцией. Доставка выполняется at-least-once. Для критических операций синхронное подтверждение Audit Service требуется только в пределах ADR-132; обычные операции завершаются после устойчивой записи Outbox. При недоступности Audit Service критическая операция не подтверждается как завершённая, а обычная сохраняет обязательство доставки для повтора. Ограничения доступа применяются немедленно и не ждут аудита.

### API

`acceptAuditEvent` возвращает подтверждение приёма в HTTP-ответе после commit. Отдельный `audit.event-accepted.v1` не используется; producer завершает ожидающую критическую операцию по успешному ACK, сверяя `eventId` и idempotency.

| operationId | Назначение | Ограничение | FR/AC | Проверки |
|---|---|---|---|---|
| acceptAuditEvent | Принять событие | Только доверенный producer; проверка envelope/payload; идемпотентность по eventId | FR-030/AC-30 | AUD-01–07 |
| queryAuditEvents | Прочитать разрешённые записи | Отдельное полномочие чтения, scope и фильтры; только чтение | FR-030/AC-30 | AUD-08 |

### Проверяемые инварианты

- Бизнес-сервис не может читать/изменять Audit DB напрямую.
- Producer не может подменить service identity и произвольный scope.
- `producer_service_id` определяется по проверенной service identity на стороне Independent Audit; входной payload не может задать или подменить producer.
- Один eventId создаёт не более одной записи.
- Принятая запись не обновляется и не удаляется.
- Запись сохраняет субъект, организацию, объект, время, категорию и результат.
- Отзыв доступа не удаляет исторический аудиторский факт.
- Чтение аудита требует отдельного полномочия и не наследуется автоматически из роли администратора.
- События не содержат секретов и избыточного содержимого объектов.


## Соответствие стандарту спецификации 06.00

Документ является краткой сервисной точкой входа. Нормативные детали обязательных разделов стандарта расположены без дублирования:

| Раздел стандарта 06.00 | Нормативный источник |
|---|---|
| Паспорт, FR/AC и границы | Настоящий документ; FR-030/AC-30; ADR-069/128/132 |
| Границы данных и владельцы | [06.13](13-domain-entity-contracts.md), [06.20](20-business-services-data-model.md#7-independent-audit), [06.26](26-postgresql-physical-model-standard.md) |
| Акторы и сценарии | Настоящий документ; [06.34](34-api-event-data-verification-plan.md) |
| Операции, DTO, API и ошибки | [OpenAPI Independent Audit](openapi/independent-audit-service.v1.yaml), [06.07](07-api-contract-design.md) |
| Состояния и переходы | Настоящий документ; [06.14](14-state-transition-catalog.md) |
| События и payload | [06.25](25-event-catalog-and-schemas.md), настоящий документ |
| Транзакции, Inbox, ACK и аудит | Настоящий документ; [06.03](03-api-requirements.md), [ADR-132](../project-management/06-decision-log/ADR-132-audit-acknowledgement-policy-for-prototype.md) |
| Полномочия и безопасность | [06.10](10-authorization-and-access-matrix.md), [06.27](27-permission-catalog-proposal.md) |
| Отказы и повторная доставка | Настоящий документ; [06.34](34-api-event-data-verification-plan.md) |
| NFR и тесты | [06.16](16-nfr-verification-matrix.md), [AUD-01–AUD-08](24-remaining-service-test-cases.md), [06.06](06-control-and-acceptance.md) |
| Трассировка и открытые ограничения | [06.31](31-fr-technical-traceability-matrix.md), [06.34](34-api-event-data-verification-plan.md) |
