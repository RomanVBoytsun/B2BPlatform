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
| Версия записи | Технический concurrency token; у изменяемых агрегатов, публикующих события, — положительная монотонная version (или contract_version), фиксируемая атомарно с Outbox; остальные concurrency tokens определяются реализацией |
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
| country_code | Код страны (RU для прототипа) | Да | После регистрации запрещено | FR-002 |
| registration_key | Строка | Да | После регистрации запрещено | FR-002/003 |
| inn | Строка | Да | После регистрации запрещено | FR-002 |
| legal_name | Строка | Да | Разрешено организации | FR-002 |
| legal_address | Строка | Да | Разрешено организации | FR-002 |
| version | bigint | Да | Положительная, увеличивается атомарно с изменением и Outbox | 06.25 |
| created_at | timestamptz | Да | Системное | Техническое |
| updated_at | timestamptz | Да | Системное | Техническое |

Ограничение: уникальность идентичности по подтверждённым регистрационным ключам обеспечивается с учётом типа субъекта и страны. Точная нормализация ключей должна быть описана валидатором. До ручного решения FR-003 автоматическая привязка запрещена.

### IdentityRegistrationRequest

Владелец: Organization Service. Сохраняется до и независимо от создания Organization. Сохраняет регистрационные сведения, представленные для ручного рассмотрения: registration_request_id, subject_type, country_code, registration_key, inn, legal_name, legal_address, created_at. Не содержит неподтверждённых дополнительных контактных данных.

<a id="identityverification"></a>

### VerificationRecord

Неизменяемая запись: verification_id, registration_request_id, result, responsible_user_id, checked_at. Результат и ответственный обязательны по FR-004; значения result соответствуют подтверждённому процессу. Дополнительное поле comment не вводится без отдельного основания. Ответственный — ссылка на внутренний User ID; FK к Workforce DB отсутствует. Проверка не создаёт Organization и не является решением о сопоставлении.

### IdentityMatchDecision

decision_id, registration_request_id, decision_type, matched_organization_id (только при сопоставлении), resulting_organization_id (после успешного применения решения), responsible_user_id, decided_at. Неизменяемая запись решения и история предыдущих решений сохраняются отдельно; решение о регистрации новой Organization требует основания FR-001. Неоднозначность не преобразуется в автоматическую привязку.

### IdentityMatchCandidate

Формируемый по запросу результат поиска по регистрационному ключу. Кандидат не является подтверждённой связью и не становится глобальной записью до ручного решения. Срок и способ хранения поисковой выдачи не закрепляются как бизнес-история без отдельного основания.

## 3. Participation & Accession Service

### AccessionAgreement

Подтверждённые данные FR-018: стороны (Владелец — Исполнитель; присоединяющаяся организация — Заказчик), основные реквизиты и внутренний номер Владельца, который может отсутствовать до подписания, дата вступления в силу. Внешние юридические номера, их источники и даты принадлежат Document Registry, не хранятся в AccessionAgreement и возвращаются коллекцией текущей стороны. Типы и точный состав реквизитов договора присоединения должны совпадать с его FR/документом карточки договора; не использовать Contract организации перевозок как ту же предметную сущность.

| Поле | Логический тип | Обязательность |
|---|---|---|
| accession_agreement_id | UUID | Да |
| owner_organization_id | UUID | Да; назначается сервером из платформенного контура, клиентом не передаётся; неизменяем |
| joining_counterparty_id | UUID | Да; неизменяем, локальная карточка Владельца |
| joining_registration_key | Строка | Да; неизменяемый юридический ключ |
| joining_organization_id | UUID или NULL | ID при регистрации; текущий ID разрешается через Counterparty |
| internal_number | Строка или NULL | Может отсутствовать до подписания; изменяется только Владельцем платформы; обязателен и неизменяем после подписания |
| effective_date | date | Да |
| conclusion_date | date или NULL | Фактическая юридическая дата; обязательна при signed_at; после фиксации неизменяема |
| termination_date | date | До прекращения отсутствует |
| state | REGISTERED / TERMINATED | Да |
| registered_at | timestamptz | Да, системная отметка регистрации |
| signed_at | timestamptz или NULL | NULL до подписания; фиксирует подписание |
| version | integer | Положительная версия для If-Match и aggregateVersion событий; увеличивается при каждом изменении |
| terminated_at | timestamptz | До прекращения отсутствует |

`conclusion_date` — фактическая юридическая дата заключения, вводимая Владельцем отдельно от `signed_at`; `signed_at` — системное UTC-время фиксации. Состояние договора после фиксации подписания остаётся REGISTERED. Document Registry получает `conclusion_date` только через registration-reference для договора с заполненным signed_at. Договор присоединения не является договором перевозки.

<a id="participation-period"></a>

### Participation

Каждая запись представляет отдельный период участия организации как Пользователя:
- participation_id — UUID, PK;
- organization_id — глобальная идентичность;
- accession_agreement_id — договорное основание;
- participation_type — USER;
- state — PENDING / ACTIVE / TERMINATED;
- effective_from — календарная дата предметной активации после ACK (nullable до активации); effective_to — дата прекращения;
- created_at — системное время создания периода;
- activated_at / terminated_at — временные отметки фиксации переходов;
- version — положительная bigint, увеличивается при изменении периода в транзакции с Outbox.

effective_to отсутствует до TERMINATED; effective_from и activated_at отсутствуют до активации, в том числе у прекращённого PENDING периода. Специализированная запись выполнения описана в [06.03.04. Модель данных Participation & Accession Service](06.03-data-models/06.03.04-participation-accession-service.md). Исторические периоды не перезаписываются; повторная команда активации идемпотентна. Одновременно допускается не более одного ACTIVE периода USER для organization_id. Повторное участие создаётся отдельной записью периода. Tenant ID принадлежит Tenant Lifecycle и не дублируется как владеющее поле Participation.

## 4. Tenant Lifecycle Service

Прекращение до активации допускается при подтверждённой утрате всех оснований; activated_at остаётся NULL. Устойчивые операции подготовки типа и Recovery Control DB — [06.03.05. Модель данных Tenant Lifecycle Service](06.03-data-models/06.03.05-tenant-lifecycle-service.md).

### Tenant

| Поле | Тип | Обязательность | Правило |
|---|---|---|---|
| tenant_id | UUID | Да | Постоянный ID |
| organization_id | UUID | Да | Уникальный владелец тенанта |
| tenant_type | Enum: Клиент / Пользователь | Да | Может изменяться по FR-024/025 |
| tenant_state | Enum: Создаётся / Активно / Прекращено / Выведено из эксплуатации | Да | Только разрешённые переходы |
| created_at / updated_at | timestamptz | Да | Системное UTC |
| activated_at | timestamptz | Нет до первой активации; null при прекращении CREATING | Факт активации |
| terminated_at | timestamptz | Нет до прекращения | Факт прекращения |
| state_reason | Ссылка на подтверждённое основание | Для прекращения | Основание FR-023 |

Уникальное ограничение: один tenant на organization_id. Состояние и тип независимы. Клиентский доступ не создаёт второй тенант. «Прекращено» сохраняет тенант и данные.

### Tenant lifecycle and setup state

Коды tenant_type: OWNER / CLIENT / USER; tenant_state: CREATING / ACTIVE / TERMINATED / DECOMMISSIONED. Независимые дополнительные поля: setup_state (NOT_STARTED / IN_PROGRESS / READY), version (optimistic concurrency token), decommissioned_at (при выводе из эксплуатации).

ACTIVE requires setup_state READY and a confirmed valid basis. TERMINATED preserves Tenant and data; DECOMMISSIONED is not an automatic consequence of termination and does not imply physical deletion.

### TenantDatabasePlacement

| Поле | Тип | Обязательность | Правило |
|---|---|---|---|
| placement_id | UUID | Да | Идентификатор записи каталога |
| tenant_id | UUID | Да | Внутренний FK к Tenant |
| organization_id | UUID | Да | Организация |
| service_id | Строковый код сервиса | Да | Сервис-владелец БД |
| database_name | Физическое имя БД, вычисленное сервером | Да | Не принимается от клиента |
| placement_state | Enum | Да | PROVISIONING / READY / MAINTENANCE / FAILED |
| last_operation_id | UUID | Да | Последняя операция provisioning |

Уникальность: одна актуальная запись размещения на пару organization_id + service_id; (tenant_id, organization_id) ссылается составным FK на соответствующий Tenant. Каталог не хранит секреты, connection strings, адреса серверов или версию схемы. Источник версии миграций — история EF Core внутри соответствующей БД. Реальное имя БД не передаётся пользовательскому клиенту. created_at / updated_at — системные временные отметки UTC.

### ProvisioningOperation

operation_id, tenant_id, состояние, started_at/completed_at и безопасный failure_code. Детали технических попыток принадлежат соответствующему provisioning component. Операция координирует подготовку; технические попытки Provisioner не меняют бизнес-состояние Tenant.

## 5. Workforce & Identity Link Service

### Person

Person, User, AccountReference, ExternalIdentityLink и устойчивые слоты Account/affiliation размещаются в глобальной БД Workforce существующего PostgreSQL 18.7 cluster. Employee, Employment и Position остаются в Б3; ссылки на глобальные идентификаторы не являются межбазовыми FK. Неопределённая операция занимает слот до авторитетной сверки. Объединённый справочный DDL маркирует GLOBAL и Б3; при развёртывании применяются только соответствующие области. Межбазовый FK Employee → Person исключён. Раздельные миграционные bundles ещё не подготовлены.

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
| version | bigint | Да | Положительная, увеличивается при изменении Employee в транзакции с Outbox |
| created_at / updated_at | timestamptz | Да | UTC |

Статус Employee вычисляется по действующему Employment и не хранится как отдельно редактируемый атрибут.

### Position

position_id, organization_id, name, created_at, updated_at. Переименование сохраняет position_id и существующие назначения (FR-006).

### Employment

employment_id, employee_id, organization_id, position_id, effective_from, effective_to (nullable), created_at, version (положительная bigint, увеличивается в транзакции изменения периода с Outbox). Повторное трудоустройство создаёт новый Employment, прежний период сохраняется. Не вводить уникальность одного текущего Employment без прямого основания FR/ADR.

### User

user_id и системные временные отметки. User — внутренний субъект платформы, не Employee и не Account. Связи с Person и организационными основаниями создаются только на подтверждённых основаниях ADR-010/130; дополнительные кардинальности не вводятся.

### Account reference и ExternalIdentityLink

Keycloak владеет внешней Account, паролями, OIDC-сессиями и восстановлением. Workforce хранит только ссылку/внешний account identifier и синхронизируемое состояние Account, необходимые для FR-009/010/016.

ExternalIdentityLink: identity_link_id, user_id, issuer, subject, account_reference_id (nullable до завершения связывания), linked_at. issuer+subject уникальны; кардинальность User–Account сверх подтверждённых FR/ADR не устанавливается. subject принимается только после проверки OIDC-токена.

FR-009: у одного Person не более одной текущей Account (ACTIVE или BLOCKED). Account reference хранит внешний account identifier, ссылку на Person, состояния ACTIVE/BLOCKED/TERMINATED/REPLACED, системные даты и version (положительная bigint, увеличивается в транзакции подтверждённого изменения с Outbox). В глобальной service-owned БД Workforce это обеспечивается атомарной проверкой и частичным уникальным ограничением на одну текущую Account (ACTIVE или BLOCKED) для Person. BLOCKED не освобождает возможность создать вторую запись; новая Account допускается после TERMINATED/REPLACED. Прекращённая Account сохраняется. Это не устанавливает правило один Person — один User.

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

<a id="localcounterparty"></a>
<a id="counterpartycontractreference"></a>
<a id="counterpartydocumentreference"></a>
<a id="contactperson"></a>
<a id="clientgrantprojection"></a>

Модель находится в [06.20 — Counterparty Service](20-business-services-data-model.md#counterparty-service).

## 7. Неразрешённые детали физической модели

До выпуска миграций для каждого сервиса остаётся подтвердить физические длины строк, SQL enum/check constraints, индексы поиска, политику soft/hard delete, аудит изменений, индексы истории и физические имена таблиц. Q-003 и Q-010 закрыты для прототипа решениями 06.28; их согласованный состав отражён в 06.20, Counterparty DDL и OpenAPI.

## 7A. Contract Service

<a id="contract"></a>
<a id="contractparty-и-contractpartysnapshot"></a>
<a id="contractrepresentative-и-contractsignatory"></a>
<a id="contractterms"></a>
<a id="contractresponsible"></a>
<a id="contractdocumentreference"></a>
<a id="contracthistory"></a>

Модель находится в [06.20 — Contract Service](20-business-services-data-model.md#contract-service).

## A-02. Подписанное основание участия

Договор присоединения зарегистрирован (REGISTERED), факт внешнего подписания зафиксирован (signed_at заполнен), внутренний номер непустой, фактическая юридическая conclusion_date заполнена, effective_date наступила в бизнес-часовой зоне платформы, договор не прекращён. Для активации: подтверждённое вступление в силу этого договора, подтверждённая глобальная идентичность и связь локальной карточки (A-01), TenantReady, полномочие Владельца и ACK Independent Audit по ADR-132. До подтверждения подписания и вступления в силу не создаётся новая глобальная запись или тенант по этому основанию (другие основания FR-001/021 сохраняются). До ACTIVE Participation не расширяются функции Пользователя и тип CLIENT не изменяется; подтверждение готовности тенанта само по себе не является активацией участия. При финализации после ACK условия проверяются повторно (FR-020).


Access Management: client_grant_revocation_context хранит неизменяемый контекст отзыва и локальную ссылку на ClientGrant. Создание контекста и REVOKING атомарны; pair admission сериализует изменения. Отдельная запись не заменяет историю разрешений или подтверждение их завершения. Independent Audit хранит phase/request_digest; исторические данные требуют отдельной миграционной политики.


Для новой выдачи PENDING_AUDIT — проекция activation operation, не фактический период ClientGrant. Локальный FK операции на pair admission и составной FK контекста отзыва на Grant защищают соответствие направленной пары; межсервисные FK не вводятся. Порядок блокировок pair → operation → grant сохраняется.
