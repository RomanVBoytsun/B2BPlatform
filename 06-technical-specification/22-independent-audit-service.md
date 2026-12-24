# Independent Audit Service

[← К техническому заданию](README.md)

- **Назначение:** Приём, хранение и разрешённое чтение аудиторских событий.
- **FR:** FR-030; ADR-008, 069, 119, 129, 132.

## Источник событий Document Registry

Регистрация учётной карточки и внешнего юридического номера Document Registry относятся к существующей категории FR-030/ADR-069 «создание и изменение договоров». Выдача внутреннего номера Contract или Participation & Accession не аудируется Document Registry. Новая категория независимого аудита не вводится. Для операций Document Registry применяется асинхронная доставка через Outbox по ADR-128; по ADR-132 они не требуют синхронного подтверждения приёма, поскольку не входят в перечень критических операций.

## Детализация независимого аудита

### Владение и назначение

Independent Audit Service — единственный владелец принятых аудиторских записей. Каждая бизнес-БД пишет собственный Outbox; передача выполняется доверенным producer по внутреннему HTTPS API. Бизнес-сервисы не имеют прямого доступа к Audit DB. Принятая аудиторская запись неизменяема: API изменения и удаления не предоставляются.

Audit DB использует `infra.inbox_event` из общего шаблона v1.0.2 по ADR-144 для дедупликации входящих событий. Запись Inbox и `app.audit_event` выполняется одной транзакцией. Сервис не публикует доменные события; отсутствие собственного Outbox не отменяет обязательную фиксацию факта чтения аудита по ADR-129. Способ локальной фиксации необходимо сверить с физической моделью; `event_id` в `app.audit_event` дополнительно защищён UNIQUE.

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

`producerServiceId` отсутствует во входном `AuditEventSubmission`: Independent Audit определяет его по аутентифицированной service identity из service token, проверяет разрешённость producer и сохраняет установленное значение в `producer_service_id`. В ответе и при чтении оно возвращается как read-only поле `AuditEvent.producerServiceId`. Любая попытка передать `producerServiceId` во входном теле отклоняется строгой схемой `additionalProperties: false`. `category` использует закрытый технический enum из пяти категорий ADR-069: `ORGANIZATION_LIFECYCLE`, `IDENTITY_ACCESS_MANAGEMENT`, `CONTRACT_CREATE_UPDATE`, `CONTRACT_APPROVAL`, `CLIENT_ACCESS_LIFECYCLE`. Эти пять кодов представляют исходные категории ADR-069, но не покрывают весь действующий FR-030: FR-061 требует аудит ошибок и повторов доставки уведомлений, ADR-148 — аудит приглашений и первоначального назначения. Необходимо согласовать их машинное представление с OpenAPI и DDL; существующий enum нельзя считать полным покрытием FR-030. Audit API сохраняет только перечисленные поля; номер документа, внешний номер, источник, полное содержимое карточки и другие реквизиты в AuditEvent не передаются. При повторе `eventId` Audit Service возвращает исходное подтверждение без создания второй записи.

| Код категории | Категория ADR-069 |
|---|---|
| `ORGANIZATION_LIFECYCLE` | Подключение и отключение организаций |
| `IDENTITY_ACCESS_MANAGEMENT` | Создание и изменение пользователей, ролей и прав доступа |
| `CONTRACT_CREATE_UPDATE` | Создание и изменение договоров |
| `CONTRACT_APPROVAL` | Согласование и утверждение карточек договоров |
| `CLIENT_ACCESS_LIFECYCLE` | Предоставление и отзыв клиентского доступа |

Фиксация факта внешнего подписания входит в прототип по ADR-147; электронное подписание не реализуется. Аудиторский факт изменения договора относится к CONTRACT_CREATE_UPDATE.

Для ExternalLegalNumber Outbox-аудитный факт является техническим сообщением доставки в Independent Audit, а не новым доменным событием каталога 06.25. Он фиксируется атомарно с `external_legal_number`; отдельный eventType и новая категория FR-030 не вводятся.

### Приём и чтение

- acceptAuditEvent доступен только доверенной service identity producer; событие проверяется по общему envelope и согласованной схеме payload. `correlationId` в `AuditEventSubmission` обязателен и должен совпадать с `X-Correlation-Id`; отсутствие или несовпадение приводит к `400 Bad Request` до записи Inbox/AuditEvent.
- `eventId` — единственный ключ идемпотентности `acceptAuditEvent`; отдельный `Idempotency-Key` не используется. Повтор с тем же `eventId` и идентичным содержимым возвращает исходное подтверждение без повторной записи. Тот же `eventId` с другим содержимым возвращает `409 Conflict`. Уникальность `event_id` обеспечивается БД; содержимое принятого события сверяется с исходным фактом. Успешный `acceptAuditEvent` возвращает синхронный ACK после атомарной фиксации Inbox и AuditEvent; ACK подтверждает устойчивый приём идентифицированного `eventId` и не публикуется как отдельное доменное событие.
- Inbox и сохранение записи фиксируются атомарно в Audit DB.
- queryAuditEvents требует `audit.read`, предоставленного только доверенному пользователю платформенного control plane Владельца. Обычные организационные роли не получают доступ к чтению аудита. Результат ограничивается разрешёнными категориями, объектами и scope; переданный `organizationId` является фильтром, а не основанием расширения доступа.
- Администратор организации не получает право изменять или удалять принятые записи; право чтения аудита не следует автоматически из административной роли.

### Транзакции и подтверждение

Producer фиксирует бизнес-изменение и Outbox одной локальной транзакцией. Доставка выполняется at-least-once. Для критических операций синхронное подтверждение Audit Service требуется только в пределах ADR-132; обычные операции завершаются после устойчивой записи Outbox. При недоступности Audit Service критическая операция не подтверждается как завершённая, а обычная сохраняет обязательство доставки для повтора. Ограничения доступа применяются немедленно и не ждут аудита. ACK не заменяет проверку обязательных условий предметного перехода; поздний ACK не активирует ClientGrant при утрате основания.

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

## Сверка 6.2 — документарный проход

По AC-30 и ADR-132 разграничены устойчивое принятие факта и окончательный бизнес-результат. Для первоначального назначения администратора по ADR-148 требуется ACK. Аудит приглашений включает инициатора, обе организации, идентификатор контакта, изменение признака администратора, отправку, первое открытие, подтверждение email, принятие, отмену, перевыпуск, недействительность и исход назначения; секреты ссылок не сохраняются. FR-061 требует фиксировать первоначальную ошибку, каждую повторную попытку и её результат. Выявлен пробел машинного каталога категорий; не вводить произвольный enum до сквозной сверки. WORM и защита от привилегированного DBA не входят в прототип.

```mermaid
sequenceDiagram
    participant P as Предметный сервис
    participant A as Independent Audit
    participant D as Audit DB
    P->>P: Локальная транзакция изменения или ожидания и Outbox
    Note over P: Ограничения действуют сразу, новые права ожидают ACK
    loop До подтверждения устойчивого приёма
        P->>A: acceptAuditEvent со стабильным eventId
        A->>A: Проверить producer, scope и payload
        A->>D: Inbox и AuditEvent в одной транзакции
        alt Новый факт или идентичный повтор
            D-->>A: Устойчивый commit или ранее принятый факт
            A-->>P: ACK для eventId
        else Конфликт содержимого
            A-->>P: 409, требуется сверка
        else Недоступность
            Note over P: Обязательство доставки сохраняется
        end
    end
    alt Критическая операция и ACK
        P->>P: Повторно проверить обязательные условия и завершить при их выполнении
    else Обычная операция
        Note over P: Бизнес-результат не зависит от ожидания ACK
    end
```

Схема логическая; конфликт не повторяется вслепую, требуется диагностика. Проверить OpenAPI, DDL, AUD-тесты, аудит чтения и категории FR-061/ADR-148 на следующем проходе. Исполнение тестов не подтверждено.

## Сверка OpenAPI 6.2.3.12

Две операции сохранены. Уточнены проверка producer и scope, запрет подмены producer при повторе, граница ACK, обязательная фиксация чтения и HTTP 503. Пять категорий ADR-069 не покрывают FR-061 и аудит чтения ADR-129; mapping приглашений ADR-148 также требует сверки. Не расширять enum изолированно: синхронизировать JSON Schema, DDL, producer mapping и тесты. Способ локальной фиксации чтения остаётся открытым техническим вопросом.

```mermaid
sequenceDiagram
    actor U as Уполномоченный пользователь Владельца
    participant A as Independent Audit
    participant D as Audit DB
    U->>A: queryAuditEvents
    A->>A: Проверить audit.read и разрешённый scope
    alt Проверка успешна
        A->>D: Получить разрешённые записи
        A->>D: Устойчиво зафиксировать факт чтения
        alt Фиксация подтверждена
            A-->>U: Разрешённый результат
        else Фиксация недоступна
            A-->>U: 503 без записей
        end
    else Доступ не подтверждён
        A-->>U: Отказ без записей
    end
```

Логическая схема не определяет новую таблицу или категорию. AUD-01–08 не исполнены.

## 6.2.4.3.247–253 — B05 audit phase proposal
[Decision proposal](z02-b05-audit-bootstrap-history.md). Preparation receipt is not assignment success; distinct final outcome event, same operation ID. Proposed ACK binds exact producer/event/operation/target/phase/payload digest; mismatched duplicate rejected. Final delivery mandatory asynchronous subject to phase semantics agreement. No audit authority over role state. B08 schema pending, tests NOT RUN.


### Привязка событий жизненного цикла клиентского доступа

Для новых CLIENT_ACCESS_LIFECYCLE обязательны phase и requestDigest согласно OpenAPI и DDL. Владелец операции Access Management определяет канонический состав отдельно для выдачи и отзыва (06.15). Independent Audit сохраняет исходный digest и фазу; идентичность producerServiceId выводится из аутентифицированного сервиса. ACK возвращает eventId, operationId, producerServiceId, objectId, phase и requestDigest из устойчивой записи. ACK означает запись аудита, не бизнес-коммит. Повтор eventId с изменённым содержимым отклоняется. Исторические записи без привязки не используются как доказательство новой операции и не дополняются вымышленными полями.
