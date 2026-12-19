# 06.18. API-контракты базовых сервисов

Методы, маршруты, operationId, DTO, заголовки и ответы описываются в соответствующих OpenAPI 3.1 drafts. Функциональные границы и предметные предусловия определяются FR/AC, ADR и сервисными спецификациями. OpenAPI drafts подлежат [верификации 06.34](34-api-event-data-verification-plan.md); они не считаются выпущенными API.

## 1. Organization Service

[OpenAPI](openapi/organization-service.v1.yaml) · [06.S01](11-organization-service.md)

Первичная проверка привязана к запросу регистрации идентичности, а не к ещё не созданной Organization. Изменение реквизитов не изменяет идентичность.

## 2. Participation & Accession Service

[OpenAPI](openapi/participation-accession-service.v1.yaml) · [06.S02](12-participation-accession-service.md)

Регистрация, изменение внутреннего номера, фиксация подписания, активация и прекращение участия — операции владельца договора и периода участия; подготовка тенанта выполняется Tenant Lifecycle.

## 3. Tenant Lifecycle Service

[OpenAPI](openapi/tenant-lifecycle-service.v1.yaml) · [06.S03](13-tenant-lifecycle-service.md)

Техническая подготовка и смена типа выполняются доверенным сервисным контуром. Пользовательский клиент не задаёт имя физической БД, секреты или произвольный service_id.

## 4. Workforce & Identity Link Service

[OpenAPI](openapi/workforce-identity-link-service.v1.yaml) · [06.S04](14-workforce-identity-link-service.md)

Управление сотрудниками, трудовой принадлежностью, User и ссылками на Account. Секреты и восстановление учётной записи принадлежат Keycloak.

## 5. Access Management Service

[OpenAPI](openapi/access-management-service.v1.yaml) · [06.S05](15-access-management-service.md)

Владение назначениями ролей, направленными ClientGrant и Operation Permit. Организационное основание и полномочия проверяются сервером.

## 6. Общие заголовки и конкурентность

Единый контракт — [06.03](03-api-requirements.md) и [06.07](07-api-contract-design.md), включая HTTPS, Actor Context, correlation, Idempotency-Key и If-Match/ETag.

## 7. Ошибки для проектируемых API

Семантика, структура безопасного ответа и коды ошибок — [06.07](07-api-contract-design.md#ошибки); конкретные ответы — в OpenAPI соответствующего сервиса.

## 8. Важные ограничения проекта

Функциональное покрытие — [06.15](15-api-operation-inventory.md). Отсутствующий или конфликтующий маршрут не считается автоматически согласованной функцией: покрытие проверяется по FR/AC и ADR до реализации.

## A-01. Идентичность договорной стороны

Собственная организация использует organization_id; сторона-контрагент в контуре владельца — неизменяемый counterparty_id и nullable organization_id. Договор хозяйственный или присоединения регистрируется до глобальной идентификации противоположной стороны. Текущий глобальный ID разрешается по подтверждённой связи Counterparty, а не по историческому ID создания; снимки, договорные ID и юридический ключ сохраняются. Ручное сопоставление независимо от ClientGrant, не создаёт доступ. ACTIVE Grant после проверки основания, готовности и ACK — единственный признак действующего клиентского доступа. Отзыв не удаляет связь. Сбой проверки блокирует операцию; повтор использует ранее зарегистрированные договор, карточку, Organization и тенант.
