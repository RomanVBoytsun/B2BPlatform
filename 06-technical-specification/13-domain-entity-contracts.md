# 06.13. Логические контракты предметных сущностей

Предметные сущности, их владельцы и связи между сервисами определены ниже. Детализированный состав атрибутов и ограничения ведутся в [06.17 — модель данных базовых сервисов](17-core-services-data-model.md) и [06.20 — модель данных хозяйственных и коммуникационных сервисов](20-business-services-data-model.md); жизненные циклы — в [06.14](14-state-transition-catalog.md). Физические модели подчиняются [06.26](26-postgresql-physical-model-standard.md). Межсервисные ссылки не являются межбазовыми FK.

## Organization — глобальная организация

Organization Service владеет глобальной идентичностью организации и юридическими реквизитами. Другие сервисы используют organization_id, а не самостоятельные авторитетные копии глобальных данных. Атрибуты и неизменяемые идентификаторы — [06.17, Organization](17-core-services-data-model.md#organization).

## IdentityRegistrationRequest, VerificationRecord и IdentityMatchDecision

Organization Service разделяет запрос на рассмотрение, факт первичной проверки и ручное решение. IdentityMatchCandidate — результат поиска, не подтверждённая связь. Глобальная Organization создаётся только на подтверждённом основании FR-001/003. Связь локальной карточки не устанавливается автоматически. Модель — [06.17](17-core-services-data-model.md#identityregistrationrequest).

## LocalCounterparty, references и ClientGrantProjection

Counterparty Service владеет локальной карточкой и ссылками на договоры и документы. После подтверждённого связывания с Organization глобальные юридические сведения читаются из Organization Service. ClientGrantProjection — read-only представление доступа; источником полномочий остаётся Access Management. Карточки разных Исполнителей независимы даже при одной глобальной Organization. Модель — [06.20](20-business-services-data-model.md#counterparty-service).

## Person, Employee, Employment и Position

Workforce & Identity Link Service разделяет физическое лицо, кадровую запись конкретной организации, период трудовой принадлежности и должность. Статус Employee вычисляется из действующего Employment; завершённые периоды сохраняются. Модель — [06.17](17-core-services-data-model.md#person).

## User, Account и ExternalIdentityLink

User — внутренний субъект платформы, Account — внешняя учётная запись Keycloak; связь идентичности принадлежит Workforce & Identity Link. Не каждый Employee имеет User/Account; пользователь-Клиент не получает фиктивную кадровую запись. Ограничение FR-009: не более одной текущей Account (ACTIVE или BLOCKED) на Person, без установления кардинальности Person–User. Модель — [06.17](17-core-services-data-model.md#account-reference-и-externalidentitylink).

## Role, Permission, RolePermission и RoleAssignment

Access Management владеет системным каталогом полномочий и назначениями ролей; Workforce использует только read-only представление. Модель — [06.17](17-core-services-data-model.md#permission-catalog), матрица ролей — [06.27](27-permission-catalog-proposal.md).

## AccessionAgreement и Participation

Participation & Accession владеет договором присоединения и отдельными периодами участия. Не владеет Tenant или ClientGrant. Внутренний номер договора принадлежит Владельцу платформы; его правила определены [FR-048](../02-functional-requirements/stage-0/03-requirements/FR-048.md) и [ADR-145](../project-management/06-decision-log/ADR-145-manual-contract-number-entry-in-prototype.md). Внешние юридические номера принадлежат Document Registry. Модель — [06.17](17-core-services-data-model.md#accessionagreement).

## Tenant

Tenant Lifecycle владеет тенантом; один тенант на организацию-участника, включая Клиента ([ADR-121](../project-management/06-decision-log/ADR-121-one-tenant-per-participant.md)). Изменение типа не создаёт другой tenant_id. Модель — [06.17](17-core-services-data-model.md#tenant).

## Tenant, InitialSetup и TenantDatabasePlacement

Tenant Lifecycle отдельно управляет жизненным циклом тенанта, первоначальной настройкой и размещением БД. Размещение описывает пару organization_id + service_id по Б3. Техническая операция provisioning не изменяет бизнес-состояние самостоятельно. Модель — [06.17](17-core-services-data-model.md#tenantdatabaseplacement).

## ClientGrant и OperationPermit

Access Management владеет направленной связью Исполнитель→Клиент и допусками конкретных защищённых операций. Повторная выдача создаёт новый период доступа; техническая недоступность вызывающего сервиса не доказывает завершение операции. Модель — [06.17](17-core-services-data-model.md#clientgrant), правила отзыва — [ADR-131](../project-management/06-decision-log/ADR-131-versioned-serialized-client-access-revocation.md).

## Contract, ContractParty и связанные сущности

Contract Service владеет хозяйственным договором организации перевозок, его сторонами и снимками, сведениями о представителях и подписантах, условиями, ответственными, связями с документами и предметной историей. Внутренний номер принадлежит явно назначенной организации-владельцу; правила — [FR-048](../02-functional-requirements/stage-0/03-requirements/FR-048.md) и [ADR-145](../project-management/06-decision-log/ADR-145-manual-contract-number-entry-in-prototype.md). Внешние юридические номера принадлежат Document Registry. ContractHistory не заменяет Independent Audit. Модель — [06.20](20-business-services-data-model.md#contract-service).

## Document Registry, Workflow, Workspace, Communication и Audit

Предметные модели и границы данных этих сервисов определены в [06.20](20-business-services-data-model.md). Каждый сервис владеет только своими сущностями; проекции Workspace не заменяют решение Workflow, а Independent Audit не заменяет предметную историю.

## A-01. Идентичность договорной стороны

Собственная организация использует organization_id; сторона-контрагент в контуре владельца — неизменяемый counterparty_id и nullable organization_id. Договор хозяйственный или присоединения регистрируется до глобальной идентификации противоположной стороны. Текущий глобальный ID разрешается по подтверждённой связи Counterparty, а не по историческому ID создания; снимки, договорные ID и юридический ключ сохраняются. Ручное сопоставление независимо от ClientGrant, не создаёт доступ. ACTIVE Grant после проверки основания, готовности и ACK — единственный признак действующего клиентского доступа. Отзыв не удаляет связь. Сбой проверки блокирует операцию; повтор использует ранее зарегистрированные договор, карточку, Organization и тенант.

**A-04.** Сценарий создания (creation_mode) назначается сервером неизменяемо: NEW (новый договор) либо CONCLUDED (ранее заключённый вне платформы). Обе команды создают только DRAFT. Единая команда markContractSigned с contract.mark_signed и scope владельца допускает DRAFT → SIGNED только для CONCLUDED, APPROVED → SIGNED только для NEW. При наличии предварительно указанных внешних номеров обязательны атомарная проверка и резервирование всех юридических ключей в авторитетной БД Document Registry до SIGNED; при конфликте или недоступности до подтверждения резервирования исходное состояние сохраняется. Отсутствие номера допустимо, явное «б/н» входит в ключ. Предварительный список proposedExternalNumbers (proposed_external_numbers JSONB: externalNumber, source, externalNumberDate) изменяется владельцем с contract.update + document.register до SIGNED; при создании contract.create + document.register. После согласования изменение предварительных номеров/даты/внутреннего номера не сбрасывает решения. Фиксация выполняется владельцем с contract.mark_signed (и document.register при наличии списка). Авторитетный резерв принадлежит Document Registry; Contract хранит долговечную операцию фиксации; прямого межбазового доступа нет.
