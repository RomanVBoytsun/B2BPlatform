# 06.21. API-контракты хозяйственных и коммуникационных сервисов

Методы, маршруты, operationId, DTO, заголовки и ответы описываются в OpenAPI 3.1 drafts. Операции и способы взаимодействия сверяются с FR/AC, ADR и сервисными спецификациями по [06.34](34-api-event-data-verification-plan.md). Не вводить операции сверх согласованного объёма.

## 1. Counterparty Service

[OpenAPI](openapi/counterparty-service.v1.yaml) · [06.S06](16-counterparty-service.md)

Глобальные сведения принадлежат Organization, признак Клиент — проекция состояния ClientGrant. Организационный scope определяется сервером.

## 2. Contract Service

[OpenAPI](openapi/contract-service.v1.yaml) · [06.S07](17-contract-service.md)

Contract владеет карточкой договора, внутренним номером, историей и связями с карточками документов (`ContractDocumentReference`). Внутренний номер хозяйственного договора хранится в Contract; внутренний номер договора присоединения — в Participation & Accession. Правила изменения номера до подписания — ADR-145; результат согласования поступает от Workflow через внутренний контракт.

## 3. Document Registry Service

[OpenAPI](openapi/document-registry-service.v1.yaml) · [06.S08](18-document-registry-service.md)

Document Registry владеет только учётными карточками документов и внешними юридическими номерами, их источником и датой. Он не выдаёт, не хранит и не изменяет внутренние номера договоров. `ContractDocumentReference` принадлежит Contract Service; для договора присоединения связь с Document Registry не переносит владение внутренним номером из Participation & Accession.

FR-047: Contract координирует создание карточки и сохранение связи с договором двумя локальными транзакциями. Повтор создания с тем же Idempotency-Key возвращает исходный document_id; полный успех только после сохранения ссылки, компенсационное удаление не используется. Внешние номера FR-049 регистрируются от имени подтверждённой стороны на основании minimal registration-reference API сервисов-владельцев договора; вид объекта определяется сервером, Actor Context проверяется. Номера и даты принадлежат Document Registry и не дублируются в Contract или Participation.

## 4. Workflow & Approval Service

[OpenAPI](openapi/workflow-approval-service.v1.yaml) · [06.S09](19-workflow-approval-service.md) · [06.29](29-workflow-execution-specification.md)

Решения фиксирует Workflow; итоговый статус договора меняет Contract. Внутренние переходы и публикация результатов не являются дополнительными публичными маршрутами.

## 5. Workspace Service

[OpenAPI](openapi/workspace-service.v1.yaml) · [06.S10](20-workspace-service.md)

Задачи — проекции. Решение по задаче направляется в Workflow, не меняет предметный результат непосредственно.

## 6. Communication Service

[OpenAPI](openapi/communication-service.v1.yaml) · [06.S11](21-communication-service.md)

Актуальные права проверяются при чтении и отправке межорганизационного сообщения и при переходе от уведомления к исходному объекту. Содержимое сообщений не записывается в технические логи.

## 7. Independent Audit Service

[OpenAPI](openapi/independent-audit-service.v1.yaml) · [06.S12](22-independent-audit-service.md)

Приём события аутентифицирует producer; чтение требует соответствующих полномочий. API изменения/удаления принятой записи отсутствует.

## 8. Требования к OpenAPI

Общие правила маршрутов, заголовков, схем, безопасности, ошибок, идемпотентности, конкурентности и связи с событиями — [06.03](03-api-requirements.md), [06.07](07-api-contract-design.md). Функциональная трассировка — [06.15](15-api-operation-inventory.md); план проверки — [06.34](34-api-event-data-verification-plan.md).

## A-01. Идентичность договорной стороны

Собственная организация использует organization_id; сторона-контрагент в контуре владельца — неизменяемый counterparty_id и nullable organization_id. Договор хозяйственный или присоединения регистрируется до глобальной идентификации противоположной стороны. Текущий глобальный ID разрешается по подтверждённой связи Counterparty, а не по историческому ID создания; снимки, договорные ID и юридический ключ сохраняются. Ручное сопоставление независимо от ClientGrant, не создаёт доступ. ACTIVE Grant после проверки основания, готовности и ACK — единственный признак действующего клиентского доступа. Отзыв не удаляет связь. Сбой проверки блокирует операцию; повтор использует ранее зарегистрированные договор, карточку, Organization и тенант.
