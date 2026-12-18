# 06.13. Логические контракты предметных сущностей

## Статус

Рабочая логическая модель, построенная по FR-001–FR-062. Она фиксирует подтверждённые поля и разделение источников. Это не физическая ER-модель и не SQL DDL. Для каждого атрибута тип БД, длина, nullable, индексы и ограничения должны быть перенесены в модель владельца данных и проверены по стандарту.

## Organization — глобальная организация

Владелец: Organization Service.

| Атрибут | Источник/назначение | Правило |
|---|---|---|
| organization_id | Постоянный идентификатор | Присваивается при создании, неизменяемый |
| subject_type | Тип субъекта | Юридическое лицо или ИП в границах прототипа |
| country_code | Страна регистрации | Для прототипа российские организации и ИП |
| registration_key | ОГРН или ОГРНИП | Основной ключ идентификации |
| inn | ИНН | Неизменяем после регистрации |
| legal_name | Наименование | Организация может изменять |
| legal_address | Юридический адрес | Организация может изменять |
| identity_verification | Результат первичной проверки | Включает результат и ответственного сотрудника |
| identity_match_decision | Решение о сопоставлении | Только ручное решение уполномоченного сотрудника Владельца |

Основание: FR-001–004. Тип субъекта, страна, registration_key, ИНН и organization_id не редактируются после регистрации; наименование и юридический адрес редактируются организацией. Неоднозначное совпадение не создаёт автоматическую связь.

## IdentityRegistrationRequest, VerificationRecord и IdentityMatchDecision

Владелец: Organization Service. Эти записи сохраняют процесс рассмотрения идентичности отдельно от глобальной Organization.

### IdentityRegistrationRequest

Содержит идентификатор запроса, тип субъекта, страну регистрации, регистрационный ключ, ИНН, наименование, юридический адрес и время создания. Состав основан на FR-001–004; дополнительные контактные и персональные поля не добавляются без функционального основания.

### VerificationRecord

Содержит идентификатор проверки, идентификатор запроса, результат, внутренний User ID ответственного сотрудника Владельца и время проверки. Это запись факта первичной проверки, а не решение о регистрации или сопоставлении.

### IdentityMatchDecision

Содержит идентификатор решения, идентификатор запроса, вид ручного решения, выбранный organization_id при сопоставлении с существующей записью, итоговый organization_id, ответственного внутреннего User ID и время решения. История решений не перезаписывается. Автоматическое связывание и слияние запрещены.

### IdentityMatchCandidate

Временный результат поиска по регистрационному ключу для ручного рассмотрения. Кандидат не является подтверждённой связью и не создаёт Organization.

## LocalCounterparty, references и ClientGrantProjection

Владелец локальных карточек: Counterparty Service; каждая карточка принадлежит конкретному owner_organization_id.

**LocalCounterparty** содержит подтверждённые FR-032–034 сведения: counterparty_id, owner_organization_id, nullable organization_id после подтверждённого связывания, local_name, country_code, registration_numbers, legal_address, postal_address, responsible_employee_id, internal_comment и системные даты/версию. Банковские реквизиты исключены.

После связывания глобальные юридические/регистрационные сведения читаются из Organization Service и не становятся независимой редактируемой копией. Точный состав дополнительных локальных хозяйственных сведений и контактных лиц остаётся в Q-010.

**CounterpartyContractReference** — связь counterparty_id ↔ contract_id. Статус и содержание договора принадлежат Contract Service; межсервисного FK нет.

**CounterpartyDocumentReference** — связь counterparty_id ↔ document_card_id. Карточка документа принадлежит Document Registry; межсервисного FK нет.

**ContactPerson** — предметная область подтверждена FR-033, но поля, множественность и жизненный цикл не определены. Не материализовать неподтверждённые атрибуты до решения Q-010.

**ClientGrantProjection** — read-only проекция Access Management: owner_organization_id, client_organization_id, grant_id, grant_state, access_version, source_event_id, updated_at. Counterparty не владеет Grant и не использует проекцию как разрешение. clientFlag отображается как действующий только при ACTIVE.

Уникальность локальной карточки по паре owner_organization_id + organization_id не устанавливается до решения Q-010. Карточки разных Исполнителей независимы даже при одной глобальной Organization.

## Person, Employee, Employment и Position

Владелец: Workforce & Identity Link Service.

- **Person** — физическое лицо; атрибуты ограничиваются подтверждёнными FR/ADR. Дополнительные идентификационные документы не вводятся.
- **Employee** — кадровая запись конкретной организации: employee_id, organization_id, surname, given_name, patronymic (nullable), email, phone, person_id (nullable), created_at, updated_at. Контакты не требуют подтверждения.
- **Employment** — отдельный период трудовой принадлежности и должности: employment_id, employee_id, organization_id, position_id, effective_from, effective_to (nullable), created_at. Повторное трудоустройство создаёт новый период; история не перезаписывается. Уникальность одного текущего Employment не вводится без основания FR/ADR.
- **Position** — position_id, organization_id, name, created_at, updated_at. Переименование сохраняет position_id и существующие назначения.
- Статус Employee вычисляется по наличию действующего Employment: «Работает»/«Уволен»; отдельное редактируемое поле статуса не вводится.

## User, Account и ExternalIdentityLink

Владелец внутренних User и связей с внешней идентичностью — Workforce & Identity Link Service. Keycloak владеет внешней Account и аутентификационными секретами/сессиями.

- **User** — внутренний субъект платформы; не является Employee или Account.
- **Account** — внешняя учётная запись Keycloak. В Workforce хранится только внешний идентификатор и синхронизируемое состояние/ссылка, необходимые для FR-009/010/016; пароли, хеши, токены и сессии не хранятся.
- **ExternalIdentityLink** — user_id, issuer, subject; issuer+subject уникальны и связываются только после проверки OIDC-токена.
- FR-009: у одного Person не более одной действующей Account. Прекращённые Account сохраняются; новая действующая Account допускается после прекращения предыдущей.
- Ограничение FR-009 не устанавливает кардинальность Person–User. Иные кардинальности не выводятся сверх ADR-010/130.
- Не каждый Employee обязан иметь User/Account. Пользователь-Клиент не получает фиктивную кадровую запись.
- Связь Person–Employee–User создаётся только на подтверждённых основаниях. Сложная мульти-идентичность/мульти-профиль не входит в прототип.

## Role, Permission, RolePermission и RoleAssignment

Владелец: Access Management Service.

- **Role** — системная роль платформы. Для Этапа 0 каталог содержит Администратор, Руководитель, Сотрудник.
- **Permission** — системное атомарное разрешение, выражающее действие над ресурсом. Каталог принадлежит платформе и не редактируется организациями.
- **RolePermission** — фиксированная связь системной роли с permissions; точное наполнение утверждается Заказчиком до реализации.
- **RoleAssignment** — назначение системной роли внутреннему User в организационном scope с состоянием PENDING_AUDIT/ACTIVE/REVOKING/REVOKED и историей временных отметок.

Для Этапа 0 организационные роли и индивидуальные permissions не реализуются. Перспективная модель должна допускать отдельный слой RoleDefinition организации и его связи с системным Permission, не смешивая пользовательские определения с системным каталогом. Это направление последующих этапов, а не действующая функция.


## AccessionAgreement и Participation

Владелец: Participation & Accession Service. Договор присоединения и период участия — разные сущности.

**AccessionAgreement** хранит стороны (Владелец — Исполнитель; присоединяемая организация — Заказчик), основные реквизиты, внутренний номер, внешний номер при наличии, effective_date, termination_date, состояние REGISTERED/TERMINATED и системные временные отметки. Внутренний номер присваивается сервисом; его не передаёт клиент.

**Participation** — отдельный период участия организации как Пользователя: participation_id, organization_id, accession_agreement_id, participation_type=USER, state=PENDING/ACTIVE/TERMINATED, effective_from/effective_to, activated_at/terminated_at. Завершённые периоды сохраняются. У одной организации не более одного ACTIVE периода USER одновременно. Повторное участие создаёт отдельный период, не перезаписывая историю.

Participation не владеет tenant_id, ClientGrant или внутренними правами. Tenant Lifecycle и Access Management остаются владельцами соответствующих данных.

## Tenant

Владелец: Tenant Lifecycle Service.

Подтверждено: tenant_id, organization_id, тип и состояние. Один тенант на организацию-участника. Состояния: «Создаётся», «Активно», «Прекращено», «Выведено из эксплуатации». Тип и состояние — разные измерения. Клиент без собственного участия не получает тенант только ради доступа. При переходе Клиент→Пользователь используется прежний tenant_id.

## Tenant, InitialSetup и TenantDatabasePlacement

Владелец: Tenant Lifecycle Service.

**Tenant** содержит tenant_id, organization_id (уникальный), tenant_type (CLIENT/USER), tenant_state (CREATING/ACTIVE/TERMINATED/DECOMMISSIONED), setup_state (NOT_STARTED/IN_PROGRESS/READY), системные временные отметки и concurrency version. tenant_state, setup_state и состояния размещений независимы.

**TenantDatabasePlacement** описывает одну пару organization_id + service_id по Б3: placement_id, tenant_id, organization_id, service_id, database_name, placement_state (PROVISIONING/READY/MAINTENANCE/FAILED), last_operation_id и системные даты. Не хранит connection string, пароль, host/port или версию миграций. Источник версии схемы — история миграций внутри соответствующей БД.

**ProvisioningOperation** фиксирует координирующую операцию подготовки: operation_id, tenant_id, состояние, started_at/completed_at и безопасный failure_code. Технические попытки Provisioner не меняют бизнес-состояние Tenant.

## ClientGrant и OperationPermit

Владелец: Access Management Service.

**ClientGrant** — отдельный период доступа направленной пары Исполнитель→Клиент. Содержит grant_id, executor_organization_id, client_organization_id, contract_basis_id (внешняя ссылка на Contract), granted_by_user_id, state (PENDING_AUDIT/ACTIVE/REVOKING/REVOKED), access_version, version и временные отметки granted_at, audit_acknowledged_at, revocation_started_at, revoked_at. Повторная выдача после REVOKED создаёт новый grant_id; историческая запись не реактивируется.

**OperationPermit** — допуск конкретной защищённой межорганизационной операции: operation_id, grant_id, access_version, caller_service_id, operation_kind, state (ACQUIRED/RELEASED), acquired_at/released_at и сведения reconciliation. Permit не освобождается только по TTL; требуется подтверждённый исход операции сервисом-владельцем.

## Contract, ContractParty и связанные сущности

Владелец: Contract Service. Поддерживаемый тип прототипа — TRANSPORT_ORGANIZATION.

**Contract** содержит contract_id, contract_type, internal_number (вручную вводится пользователем своей организации по FR-048; после регистрации не изменяется на этапе 0),  name, subject, conclusion_date, registration_date, effective_date, valid_from, valid_to (nullable для бессрочного договора), actual_termination_date, status, customer_organization_id, executor_organization_id, contract_version и системные даты.

Внешние юридические номера, их источники и даты принадлежат Document Registry; Contract получает их только как read-only представление и не хранит в Contract.

**ContractParty** фиксирует договорную сторону конкретного экземпляра: organization_id и party_role CUSTOMER/EXECUTOR. Это ссылка на Organization, не копия глобальной записи.

**ContractPartySnapshot** сохраняет реквизиты стороны на момент подписания. После SIGNED снимок неизменяем. Набор полей ограничивается реквизитами, отражёнными в договоре (W139); юридическая проверка не выполняется.

**ContractRepresentative / ContractSignatory** хранят сведения о представителях и подписантах, указанные в карточке договора (W138). Это договорные сведения, не реестр физических лиц и не проверка юридических полномочий. Точные поля не расширяются сверх W138.

**ContractTerms** фиксирует предмет и основные условия, включая состав работ/услуг, если он входит в предмет (W140). Неподтверждённая специализированная схема условий не вводится.

**ContractResponsible** связывает договорную сторону CUSTOMER/EXECUTOR с Employee, назначенным этой стороной ответственным (W141). Принадлежность Employee проверяется через Workforce.

**ContractDocumentReference** связывает contract_id с существующим document_card_id Document Registry. Связь не создаёт копию документа и не расширяет права.

**ContractHistory** хранит append-only историю значимых изменений и переходов с инициатором, временем и operation_id. Не заменяет Independent Audit.

