# 06.17. Детализированная модель данных базовых сервисов

- **Область:** Organization, Participation & Accession, Tenant Lifecycle, Workforce & Identity Link, Access Management.
- **Статус:** рабочая логическая модель для согласования и последующей физической реализации.
- **Правило:** атрибуты, прямо подтверждённые FR, отделены от технических полей, необходимых для реализации. Технические поля не меняют бизнес-смысл. Неопределённые кардинальности и значения не додумываются.

## 1. Общие соглашения

| Понятие | Требование |
|---|---|
| Primary identifier | UUID для новых внутренних идентификаторов; существующие типы ID из архитектуры/ADR имеют приоритет |
| Время события/изменения | timestamptz, хранение в UTC; API ISO 8601 |
| Дата без времени | date |
| Состояние | Ограниченное значение/enum, меняется только доменной командой |
| Версия записи | Технический concurrency token; конкретный механизм — xmin/row version — фиксируется реализацией единообразно |
| Tenant scope | organization_id устанавливается сервером из проверенного контекста |
| Межсервисная ссылка | Идентификатор владельца данных; не FK через границу БД |
| Удаление | Не использовать каскадное удаление для бизнес-истории и ссылок между доменами |

Типы и длины строк, кроме явно заданных форматов, должны быть утверждены в физической модели. Нельзя молча обрезать входные значения.

## 2. Organization Service

### Organization

| Поле | Логический тип | Обязательность | Изменение | Основание |
|---|---|---|---|---|
| organization_id | UUID | Да | Неизменяем | FR-001 |
| subject_type | Enum: юридическое лицо / ИП | Да | После регистрации запрещено | FR-002 |
| country | Код страны | Да | После регистрации запрещено | FR-002 |
| registration_key | Строка | Да | После регистрации запрещено | FR-002/003 |
| inn | Строка | Да | После регистрации запрещено | FR-002 |
| legal_name | Строка | Да | Разрешено организации | FR-002 |
| legal_address | Строка | Да | Разрешено организации | FR-002 |
| created_at | timestamptz | Да | Системное | Техническое |
| updated_at | timestamptz | Да | Системное | Техническое |

Ограничение: уникальность идентичности по подтверждённым регистрационным ключам обеспечивается с учётом типа субъекта и страны. Точная нормализация ключей должна быть описана валидатором. До ручного решения FR-003 автоматическая привязка запрещена.

### IdentityVerification

| Поле | Тип | Обязательность | Смысл |
|---|---|---|---|
| verification_id | UUID | Да | Идентификатор проверки |
| organization_id | UUID | Да | Проверяемая организация |
| result | Enum | Да | Результат первичной проверки |
| responsible_user_id | UUID | Да | Уполномоченный сотрудник Владельца |
| checked_at | timestamptz | Да | Время проверки |
| comment | Строка | Не определено FR | Не включать до решения |

Результат и ответственный обязательны (FR-004). Набор значений result должен соответствовать действующей форме/процессу; не вводить дополнительные статусы без подтверждения.

### IdentityMatchDecision

Содержит идентификатор решения, исходную локальную карточку (ID Counterparty Service), выбранный organization_id при сопоставлении либо результат «зарегистрировать новую», сотрудника Владельца и время решения. Решение о новой регистрации вызывает создание Organization по FR-001. Никакая локальная карточка не ссылается на Organization до подтверждения.

### IdentityRegistrationRequest

Владелец: Organization Service. Сохраняет регистрационные сведения, представленные для ручного рассмотрения: request_id, subject_type, country_code, registration_key, inn, legal_name, legal_address, created_at. Не содержит неподтверждённых дополнительных контактных данных.

### VerificationRecord

verification_id, registration_request_id, result, responsible_user_id, checked_at. Ответственный — ссылка на внутренний User ID; FK к Workforce DB отсутствует. Проверка не создаёт Organization и не является решением о сопоставлении.

### IdentityMatchDecision

decision_id, registration_request_id, decision_type, matched_organization_id (только при сопоставлении), resulting_organization_id (после успешного применения решения), responsible_user_id, decided_at. Запись решения сохраняется отдельно; решение о регистрации новой Organization требует основания FR-001. Неоднозначность не преобразуется в автоматическую привязку.

### IdentityMatchCandidate

Формируемый по запросу результат поиска по регистрационному ключу. Кандидат не является подтверждённой связью и не становится глобальной записью до ручного решения.

## 3. Participation & Accession Service

### AccessionAgreement

Подтверждённые данные FR-018: стороны (Владелец — Исполнитель; присоединяющаяся организация — Заказчик), основные реквизиты и внутренний номер, вручную вводимый Владельцем, дата вступления в силу. Внешний юридический номер, его источник и дата принадлежат Document Registry и не хранятся в AccessionAgreement. Типы и точный состав реквизитов договора присоединения должны совпадать с его FR/документом карточки договора; не использовать Contract организации перевозок как ту же предметную сущность.

| Поле | Логический тип | Обязательность |
|---|---|---|
| accession_agreement_id | UUID | Да |
| owner_organization_id | UUID | Да |
| joining_organization_id | UUID | Да |
| internal_number | Строка | Да, вручную вводится уполномоченным сотрудником Владельца; неизменяем после регистрации на этапе 0 |
| effective_date | date | Да |
| termination_date | date | До прекращения отсутствует |
| state | Состояние по FR-018/019 | Да |

Полный набор статусов и реквизитов, включая дату заключения/регистрации, необходимо подтвердить по FR-018/019 и соответствующему документу карточки договора. Договор присоединения не является договором перевозки.

### Participation

| Поле | Тип | Обязательность | Смысл |
|---|---|---|---|
| participation_id | UUID | Да | Идентификатор участия |
| organization_id | UUID | Да | Глобальная организация |
| participation_type | Enum | Да | Участие как Пользователь |
| accession_agreement_id | UUID | Да | Договорное основание |
| effective_from | date | Да | Дата вступления |
| effective_to | date | Нет до прекращения | Дата прекращения |
| state | Enum | Да | Состояние участия |

Уникальность действующего участия Пользователя определяется организацией; повторная команда активации идемпотентна. Точная история повторных присоединений должна быть согласована с FR-019.

## 3A. Participation & Accession Service

### AccessionAgreement

- accession_agreement_id — UUID, PK;
- owner_organization_id — Владелец/Исполнитель;
- joining_organization_id — присоединяемая организация/Заказчик;
- internal_number — внутренний номер, вручную введённый уполномоченным сотрудником Владельца по FR-048; автоматическая выдача и изменение после регистрации не входят в этап 0 (ADR-145);
- effective_date — календарная дата вступления в силу;
- termination_date — nullable, дата прекращения;
- state — REGISTERED или TERMINATED;
- registered_at, terminated_at — системные временные отметки.

Состояние договора не означает активацию участия. Наступление effective_date само по себе не открывает функции Пользователя.

### Participation period

Каждая запись представляет отдельный период участия организации как Пользователя:
- participation_id — UUID, PK;
- organization_id — глобальная идентичность;
- accession_agreement_id — договорное основание;
- participation_type — USER;
- state — PENDING / ACTIVE / TERMINATED;
- effective_from / effective_to — период действия;
- activated_at / terminated_at — временные отметки фиксации переходов.

Исторические периоды не перезаписываются. Одновременно допускается не более одного ACTIVE периода USER для organization_id. Повторное участие создаётся отдельной записью периода. Tenant ID принадлежит Tenant Lifecycle и не дублируется как владеющее поле Participation.

## 4. Tenant Lifecycle Service

### Tenant

| Поле | Тип | Обязательность | Правило |
|---|---|---|---|
| tenant_id | UUID | Да | Постоянный ID |
| organization_id | UUID | Да | Уникальный владелец тенанта |
| tenant_type | Enum: Клиент / Пользователь | Да | Может изменяться по FR-024/025 |
| tenant_state | Enum: Создаётся / Активно / Прекращено / Выведено из эксплуатации | Да | Только разрешённые переходы |
| created_at | timestamptz | Да | Системное |
| activated_at | timestamptz | Нет до готовности | Факт активации |
| terminated_at | timestamptz | Нет до прекращения | Факт прекращения |
| state_reason | Ссылка на подтверждённое основание | Для прекращения | Основание FR-023 |

Уникальное ограничение: один tenant на organization_id. Состояние и тип независимы. Клиентский доступ не создаёт второй тенант. «Прекращено» сохраняет тенант и данные.

### Tenant lifecycle and setup state

Tenant stores independent fields:
- tenant_type: CLIENT / USER;
- tenant_state: CREATING / ACTIVE / TERMINATED / DECOMMISSIONED;
- setup_state: NOT_STARTED / IN_PROGRESS / READY;
- version: optimistic concurrency token;
- activated_at, terminated_at, decommissioned_at as applicable.

ACTIVE requires setup_state READY and a confirmed valid basis. TERMINATED preserves Tenant and data; DECOMMISSIONED is not an automatic consequence of termination and does not imply physical deletion.

### TenantDatabasePlacement

| Поле | Тип | Обязательность | Правило |
|---|---|---|---|
| placement_id | UUID | Да | Идентификатор записи каталога |
| tenant_id | UUID | Да | Тенант |
| organization_id | UUID | Да | Организация |
| service_id | Строковый код сервиса | Да | Сервис-владелец БД |
| database_name | Физическое имя БД, вычисленное сервером | Да | Не принимается от клиента |
| placement_state | Enum | Да | PROVISIONING / READY / MAINTENANCE / FAILED |
| last_operation_id | UUID | Да | Последняя операция provisioning |
| last_operation_id | UUID | Да | Последняя операция provisioning |

Уникальность: одна актуальная запись размещения на пару organization_id + service_id. Каталог не хранит секреты, connection strings, адреса серверов или версию схемы. Источник версии миграций — история EF Core внутри соответствующей БД. Реальное имя БД не передаётся пользовательскому клиенту.

## 5. Workforce & Identity Link Service

### Person

- person_id — UUID;
- только атрибуты физического лица, подтверждённые FR/ADR;
- дополнительные документы/персональные сведения не добавляются без функционального основания.

Кардинальности Person–Employee–User не выводятся сверх ADR-010/130.

### Employee

| Поле | Тип | Обязательность | Правило |
|---|---|---|---|
| employee_id | UUID | Да | Идентификатор кадровой записи |
| organization_id | UUID | Да | Организационный scope |
| surname | Строка | Да | FR-005 |
| given_name | Строка | Да | FR-005 |
| patronymic | Строка | Нет | FR-005 |
| email | Строка | Да | Контакт, подтверждение не требуется |
| phone | Строка | Да | Контакт, подтверждение не требуется |
| person_id | UUID | Нет | Связь с Person при наличии |
| created_at / updated_at | timestamptz | Да | UTC |

Статус Employee вычисляется по действующему Employment и не хранится как отдельно редактируемый атрибут.

### Position

position_id, organization_id, name, created_at, updated_at. Переименование сохраняет position_id и существующие назначения (FR-006).

### Employment

employment_id, employee_id, organization_id, position_id, effective_from, effective_to (nullable), created_at. Повторное трудоустройство создаёт новый Employment, прежний период сохраняется. Не вводить уникальность одного текущего Employment без прямого основания FR/ADR.

### User

user_id и системные временные отметки. User — внутренний субъект платформы, не Employee и не Account. Связи с Person и организационными основаниями создаются только на подтверждённых основаниях ADR-010/130; дополнительные кардинальности не вводятся.

### Account reference и ExternalIdentityLink

Keycloak владеет внешней Account, паролями, OIDC-сессиями и восстановлением. Workforce хранит только ссылку/внешний account identifier и синхронизируемое состояние Account, необходимые для FR-009/010/016.

ExternalIdentityLink: identity_link_id, user_id, issuer, subject, account_reference_id (nullable до завершения связывания), linked_at. issuer+subject уникальны; кардинальность User–Account сверх подтверждённых FR/ADR не устанавливается. subject принимается только после проверки OIDC-токена.

FR-009: у одного Person не более одной текущей Account (ACTIVE или BLOCKED). В локальном реестре Account reference это обеспечивается атомарной проверкой и частичным уникальным ограничением на одну текущую Account (ACTIVE или BLOCKED) для Person. BLOCKED не освобождает возможность создать вторую запись; новая Account допускается после TERMINATED/REPLACED. Прекращённая Account сохраняется; новая текущая Account допускается после TERMINATED/REPLACED. Это не устанавливает правило один Person — один User.

Пароли, password hashes, access/refresh tokens и session data в предметной БД не хранятся.

### Граница RoleAssignment

RoleAssignment, каталог ролей и permissions принадлежат Access Management Service. Workforce не создаёт и не изменяет назначения. Список ролей в карточке User — read-only проекция данных Access Management.

## 6. Access Management Service

### Permission catalog

**Role** — platform-managed system role. For Stage 0: ADMINISTRATOR, MANAGER, EMPLOYEE.

**Permission** — permission_code, resource_code, action_code, description. The platform owns the catalog; organizations cannot modify it.

**RolePermission** — role_code + permission_code. The mapping is platform-managed and must be approved by the Customer before implementation.

For Stage 0 no organization-defined roles or individual permissions are implemented. Future stages may add an organization-scoped RoleDefinition and mapping to the platform Permission catalog. This is a future extension point, not a prototype capability; system roles and platform security constraints remain platform-owned.

### RoleAssignment

role_assignment_id, organization_id, user_id, role_code, assigned_by_user_id, state (PENDING_AUDIT/ACTIVE/REVOKING/REVOKED), assigned_at, audit_acknowledged_at, revocation_started_at, revoked_at, version. The prototype permits only three system role codes. Assignment history is retained. Effective permissions are the union of permissions attached to all ACTIVE assignments.

### ClientGrant

client_grant_id, executor_organization_id, client_organization_id, contract_basis_id (cross-service Contract ID), state (PENDING_AUDIT/ACTIVE/REVOKING/REVOKED), access_version, version, granted_by_user_id, granted_at, audit_acknowledged_at, revocation_started_at, revoked_at. One current Grant per directed pair across PENDING_AUDIT/ACTIVE/REVOKING. A re-grant after REVOKED creates a new ID and history period.

### OperationPermit

operation_id, client_grant_id, access_version, caller_service_id, operation_kind, state (ACQUIRED/RELEASED), acquired_at, released_at, reconciliation_state, reconciled_at, reconciliation_evidence_id. Reconciliation requires confirmed completion or safe cancellation from the service that owns the operation; TTL or caller unavailability is not proof.


## 6A. Counterparty Service

### LocalCounterparty

counterparty_id, owner_organization_id, organization_id (nullable until confirmed link), local_name, country_code, registration_numbers, legal_address, postal_address, responsible_employee_id, internal_comment, created_at, updated_at, version.

- owner_organization_id is assigned from verified server-side context.
- organization_id is set only after successful Organization Service lookup; Organization exists only after manual identity decision FR-003.
- after linking, global legal/registration details are read-only from Organization Service.
- local uniqueness by owner_organization_id + organization_id is not imposed until Q-010 is resolved.
- no bank details.

### CounterpartyContractReference

counterparty_contract_reference_id, counterparty_id, contract_id, created_at. contract_id is an external Contract Service identifier; no cross-service FK.

### CounterpartyDocumentReference

counterparty_document_reference_id, counterparty_id, document_card_id, created_at. document_card_id is an external Document Registry identifier; no cross-service FK.

### ContactPerson

FR-033 confirms contact-person management, but field composition, cardinality and lifecycle are unresolved by Q-010. No physical columns or DTO are prescribed until that decision.

### ClientGrantProjection

owner_organization_id, client_organization_id, grant_id, grant_state, access_version, source_event_id, updated_at. This is a read-only projection of Access Management. Only ACTIVE projects clientFlag=true; REVOKING/REVOKED/PENDING_AUDIT project false. It is never an authorization source.

## 7. Неразрешённые детали физической модели

До выпуска миграций для каждого сервиса остаётся определить точные длины строк, SQL enum/check constraints, индексы поиска, политику soft/hard delete, аудит изменений, индексы истории и физические имена таблиц. Q-003 и Q-010 остаются открытыми; не блокировать ими несвязанные части базовых сервисов.

## 7A. Contract Service

### Contract

contract_id, contract_type=TRANSPORT_ORGANIZATION, internal_number (manually entered by the current organization), name, subject, conclusion_date, registration_date, effective_date, valid_from, valid_to (nullable), actual_termination_date, status, customer_organization_id, executor_organization_id, contract_version, created_at, updated_at. Внешние юридические номера, их источник и дата принадлежат Document Registry и доступны Contract только как read-only представление.

### ContractParty и ContractPartySnapshot

ContractParty: contract_party_id, contract_id, party_organization_id, party_role (CUSTOMER/EXECUTOR). ContractPartySnapshot сохраняет реквизиты обеих сторон на момент подписания; снимки неизменяемы после SIGNED. Поля снимка ограничиваются реквизитами, реально отражёнными в договоре (W139).

### ContractRepresentative и ContractSignatory

Отдельные предметные группы сведений представителей и подписантов по сторонам (W138). Это данные договора, не реестр физических лиц и не проверка юридических полномочий. Не добавлять неподтверждённые атрибуты.

### ContractTerms

contract_id, предмет и основные условия договора, включая состав работ/услуг, если входит в предмет (W140). Детальная типизированная схема не расширяется без функционального основания.

### ContractResponsible

contract_id, party_role, employee_id, assigned_at. По одной основной записи на договорную сторону; Workforce подтверждает принадлежность Employee к стороне и действующее кадровое основание. Межсервисного FK нет.

### ContractDocumentReference

contract_document_reference_id, contract_id, document_card_id, linked_by_user_id, linked_at. document_card_id принадлежит Document Registry; повторная связь одной пары не создаёт дубликат.

### ContractHistory

history_id, contract_id, change_type, previous_status, new_status, initiated_by_user_id, operation_id, occurred_at, change_context. Append-only история; не заменяет Independent Audit.

