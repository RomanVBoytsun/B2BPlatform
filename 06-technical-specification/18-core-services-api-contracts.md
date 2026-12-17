# 06.18. Проект API-контрактов базовых сервисов

- **Статус:** проект контрактов для согласования; не объявляется действующим API до утверждения.
- **Формат:** REST/JSON over HTTPS; OpenAPI 3.1.
- **Версионирование в проекте:** /api/v1. Это предлагаемая единая техническая конвенция для всех сервисов, а не отдельное бизнес-решение.
- **Идентификаторы:** UUID; время ISO 8601.
- **Ошибки:** единая безопасная структура code/message/correlationId; детали по 07-api-contract-design.md.

## 1. Organization Service

| Method | Path | Назначение | Доступ |
|---|---|---|---|
| POST | /api/v1/organizations/identity-registrations | Создать запрос на регистрацию/рассмотрение идентичности | Уполномоченный сотрудник Владельца |
| GET | /api/v1/organizations/{organizationId} | Получить глобальную карточку | Владелец/сама организация в разрешённом scope |
| PATCH | /api/v1/organizations/{organizationId}/legal-details | Изменить наименование/юридический адрес | Уполномоченный пользователь этой организации |
| GET | /api/v1/organizations/match-candidates?registrationKey= | Поиск кандидатов по регистрационному ключу | Уполномоченный сотрудник Владельца |
| POST | /api/v1/organizations/{organizationId}/identity-verifications | Зафиксировать результат первичной проверки | Уполномоченный сотрудник Владельца |
| POST | /api/v1/organizations/identity-match-decisions | Подтвердить сопоставление либо решение о новой записи | Уполномоченный сотрудник Владельца |

Правила PATCH: разрешены только legal_name и legal_address. subject_type, country, registration_key, INN, organization_id неизменяемы после регистрации (FR-002). Решение сопоставления не должно автоматически связывать карточку до явного подтверждения (FR-003).

Пример запроса изменения разрешённых реквизитов:
```json
{ "legalName": "Новое наименование", "legalAddress": "Юридический адрес" }
```
Пример ответа:
```json
{ "organizationId": "uuid", "legalName": "Новое наименование", "legalAddress": "Юридический адрес", "updatedAt": "2026-12-17T12:00:00Z" }
```

## 2. Participation & Accession Service

| Method | Path | Назначение | Доступ |
|---|---|---|---|
| POST | /api/v1/accession-agreements | Зарегистрировать договор присоединения | Уполномоченный сотрудник Владельца |
| GET | /api/v1/accession-agreements/{agreementId} | Получить карточку | Уполномоченный сотрудник Владельца/участвующая организация в доступном объёме |
| POST | /api/v1/accession-agreements/{agreementId}/activate-participation | Активировать участие после effective date и TenantReady | Уполномоченный сотрудник Владельца |
| POST | /api/v1/accession-agreements/{agreementId}/terminate | Зафиксировать прекращение | Уполномоченный сотрудник Владельца |
| GET | /api/v1/organizations/{organizationId}/participation | Получить состояние участия | Уполномоченный контур |

Команда активации должна быть идемпотентна и отклоняться до наступления даты вступления в силу или до подтверждения готовности тенанта. Participation не выполняет tenant provisioning (FR-020).

## 3. Tenant Lifecycle Service

| Method | Path | Назначение | Доступ |
|---|---|---|---|
| POST | /internal/api/v1/tenants | Идемпотентный create-or-get по organizationId и основанию | Только доверенные сервисы/Provisioning orchestrator |
| GET | /internal/api/v1/tenants/{tenantId} | Получить состояние тенанта | Доверенные сервисы |
| POST | /internal/api/v1/tenants/{tenantId}/initialization | Начать/продолжить первичную настройку | Уполномоченный контур |
| POST | /internal/api/v1/tenants/{tenantId}/ready | Подтвердить готовность после проверок | Только доверенный внутренний вызов |
| PATCH | /internal/api/v1/tenants/{tenantId}/type | Сменить тип Клиент/Пользователь | Уполномоченный внутренний процесс |
| POST | /internal/api/v1/tenants/{tenantId}/termination | Прекратить при утрате всех оснований | Уполномоченный внутренний процесс |
| GET | /internal/api/v1/tenants/{tenantId}/placements | Получить каталог размещений | Только сервисы платформенного контура |
| POST | /internal/api/v1/tenants/{tenantId}/provisioning | Запустить/повторить provisioning | Только Provisioner |

Tenant API не принимает от браузера имя физической БД, connection string, пароль или произвольный service_id. Создание тенанта уникально по organization_id. TenantReady возможен только после обязательных provisioning/migrations.

## 4. Workforce & Identity Link Service

| Method | Path | Назначение | Доступ |
|---|---|---|---|
| POST | /api/v1/employees | Создать карточку сотрудника | Кадровое разрешение своей организации |
| GET | /api/v1/employees | Реестр/поиск/фильтр | Разрешение чтения своей организации |
| GET | /api/v1/employees/{employeeId} | Карточка сотрудника | Та же область |
| PATCH | /api/v1/employees/{employeeId} | Изменить разрешённые сведения | Кадровое разрешение |
| GET | /api/v1/positions | Список должностей | Разрешение чтения |
| POST | /api/v1/positions | Создать должность | Кадровое разрешение |
| PATCH | /api/v1/positions/{positionId} | Переименовать должность | Кадровое разрешение |
| POST | /api/v1/employees/{employeeId}/employments | Установить трудовую принадлежность | Кадровое разрешение |
| POST | /api/v1/employments/{employmentId}/terminate | Завершить трудовую принадлежность | Кадровое разрешение |
| POST | /api/v1/users | Создать внутреннюю учётную запись/связь | Администратор своей организации |
| GET | /api/v1/users | Реестр пользователей | Разрешение чтения |
| GET | /api/v1/users/{userId} | Карточка пользователя с ролями/правами | Разрешение чтения |
| POST | /internal/api/v1/identity-links/resolve | Разрешить проверенный issuer+subject в user_id | Только backend/service identity |
| POST | /internal/api/v1/users/{userId}/state | Изменить состояние записи/заблокировать | Уполномоченный внутренний процесс |

Поля employee create подтверждены FR-005: surname, givenName, patronymic (optional), email, phone. organization_id определяется сервером из tenant context. Статус Employee вычисляется из Employment, PATCH не принимает employeeStatus. Пароли и password reset credentials не проходят через этот сервис.

## 5. Access Management Service

| Method | Path | Назначение | Доступ |
|---|---|---|---|
| GET | /api/v1/roles | Получить фиксированные роли и разрешения | Разрешение чтения |
| GET | /api/v1/users/{userId}/role-assignments | Получить назначения | Администратор/сам пользователь в допустимом объёме |
| POST | /api/v1/users/{userId}/role-assignments | Назначить одну из фиксированных ролей | Администратор своей организации |
| POST | /api/v1/role-assignments/{assignmentId}/revoke | Отозвать роль | Администратор своей организации |
| POST | /api/v1/client-grants | Предоставить доступ на пару | Уполномоченный Исполнитель |
| GET | /api/v1/client-grants/{grantId} | Получить состояние выдачи | Уполномоченный Исполнитель/ограниченный адресат |
| POST | /api/v1/client-grants/{grantId}/revocation | Начать отзыв | Уполномоченный Исполнитель |
| POST | /internal/api/v1/client-grants/{grantId}/permits | Получить operation permit | Только сервис, выполняющий защищённую операцию |
| POST | /internal/api/v1/operation-permits/{operationId}/release | Освободить permit | Только сервис-владелец операции |
| POST | /internal/api/v1/client-grants/{grantId}/reconciliation | Сверить незавершённые операции | Access Management/операторский контур |

Для ClientGrant POST обязательны executor organization, client organization, contract basis reference и подтверждённое решение Исполнителя. Клиент не инициирует и не подтверждает выдачу. В запросе нельзя передать готовое «разрешение» или произвольный access_version. Permit выдаётся только при Active и актуальном поколении. В Revoking новые permit не выдаются.

## 6. Общие заголовки и конкурентность

Предлагаемые общие заголовки:
- Authorization: Bearer token;
- X-Correlation-ID: корреляция сквозного запроса;
- Idempotency-Key: для команд, повтор которых не должен создавать второй бизнес-эффект;
- If-Match/ETag: для конкурентного изменения ресурсов, если используется optimistic concurrency.

Точный обязательный набор заголовков и структура Problem Details должны быть единообразно закреплены перед выпуском OpenAPI. Не включать organization_id в доверенный контекст только потому, что он присутствует в заголовке/теле.

## 7. Ошибки для проектируемых API

400 — валидация; 401 — аутентификация; 403 — запрет; 404 — объект недоступен/не существует по политике сокрытия; 409 — конфликт состояния/версии/уникальности; 500 — внутренняя ошибка; 503 — обязательная зависимость недоступна. Ошибка содержит code, message, correlationId и при необходимости fieldErrors. Секреты и внутренние stack traces запрещены.

## 8. Важные ограничения проекта

Маршруты в этом документе — согласуемый проект API, не существующие endpoint. До реализации они должны пройти проверку FR/ADR, быть перенесены в OpenAPI и согласованы между producer/consumer. Не создавать новые бизнес-функции ради удобства REST.
