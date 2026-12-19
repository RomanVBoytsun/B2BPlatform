# 06.20. Детализированная модель данных хозяйственных и коммуникационных сервисов

Общие типы и соглашения — [06.17](17-core-services-data-model.md#1-общие-соглашения). Физические модели — [06.26](26-postgresql-physical-model-standard.md).

<a id="contract-service"></a>

## 1. Contract Service

### Contract

contract_id, contract_type=TRANSPORT_ORGANIZATION, owner_organization_id (назначается сервером как executor_organization_id из проверенного Actor Context; выбор клиентом и ручное изменение запрещены), internal_number (nullable до SIGNED, изменяется только владельцем до подписания, обязателен и неизменяем при SIGNED), name, subject, conclusion_date, registration_date, effective_date, valid_from, valid_to (nullable; отсутствие означает бессрочность), actual_termination_date (nullable), status, signed_at (nullable until SIGNED), customer_counterparty_id (обязательный), customer_organization_id (nullable, ID при создании), executor_organization_id, contract_version, approval_revision, created_at, updated_at. Внешние юридические номера, их источник и дата принадлежат Document Registry и доступны Contract только как read-only представление.

Владелец хозяйственного договора на этапе 0 всегда определяется сервером как Исполнитель из проверенного Actor Context при создании. Значение `owner_organization_id` неизменяемо; клиент не передаёт его как управляющее поле и не выбирает владельца из списка сторон (FR-044, FR-048, ADR-145).

### ContractParty и ContractPartySnapshot

ContractParty: contract_party_id, contract_id, party_organization_id (nullable для CUSTOMER), party_counterparty_id (обязателен только для CUSTOMER), party_role (CUSTOMER/EXECUTOR). ContractPartySnapshot: snapshot_id, contract_id, party_role, snapshot_data, captured_at. `snapshot_data` содержит ровно `organizationId`, `subjectType`, `countryCode`, `registrationKey`, `inn`, `legalName`, `legalAddress` из договорных реквизитов собственной Organization и локальной карточки CUSTOMER; organizationId может быть null для CUSTOMER; `party_role` и `captured_at` хранятся отдельно. Для CUSTOMER и EXECUTOR создаётся ровно по одному снимку в одной локальной транзакции с переходом в SIGNED. Снимки неизменяемы после SIGNED; последующие изменения Organization не меняют исторические реквизиты (W139).

### ContractRepresentative и ContractSignatory

Отдельные предметные группы сведений представителей и подписантов по сторонам (W138). Это данные договора, не реестр физических лиц и не проверка юридических полномочий. Не добавлять неподтверждённые атрибуты.

ContractTerms, ContractRepresentative, ContractSignatory и ContractResponsible замораживаются после запуска согласования; после SIGNED весь подписанный состав защищён от изменений. ContractTerms — типизированная структура с обязательными `subject` и `main_conditions`, соответствующая OpenAPI-схеме; произвольный JSONB не используется.

### ContractTerms

contract_id, subject, main_conditions. Оба текстовых поля обязательны и непусты; `subject` фиксирует предмет договора, `main_conditions` — основные условия в пределах подтверждённого W140. Дополнительные поля не вводятся без функционального основания.

### ContractResponsible

contract_id, party_role, employee_id, assigned_at. По одной основной записи на договорную сторону; назначение замораживается после запуска согласования; Workforce подтверждает принадлежность Employee к стороне и действующее кадровое основание. Межсервисного FK нет.

### ContractDocumentReference

contract_document_reference_id, contract_id, document_card_id, linked_by_user_id, linked_at. document_card_id принадлежит Document Registry; повторная связь одной пары не создаёт дубликат.

### ContractHistory

history_id, contract_id, change_type, previous_status, new_status, initiated_by_user_id, operation_id, occurred_at, change_context. Append-only история; изменение internal_number или conclusion_date фиксирует инициатора, прежнее и новое значение в минимальном контексте без дублирования всего договора; не заменяет Independent Audit.

## Counterparty Service

### LocalCounterparty

counterparty_id, owner_organization_id, organization_id (nullable until confirmed link), local_name, country_code (RU in prototype), registration_numbers, legal_address, postal_address, interaction_description, responsible_employee_id (nullable; Employee владельца данных), internal_comment, created_at, updated_at, version.

- owner_organization_id is assigned from verified server-side context.
- organization_id is set only after successful Organization Service lookup; Organization exists only after manual identity decision FR-003.
- after linking, global legal/registration details are read-only from Organization Service.
- one linked local card per `(owner_organization_id, organization_id)`; uniqueness applies only after linking. Unlinked cards are not deduplicated by name/address.
- `interaction_description` is the only additional local economic field; `local_name` is the working name.
- `responsible_employee_id` is optional; if present, Workforce validates active Employment in owner organization.
- `internal_comment` is optional and private to owner organization.
- no bank details.

### CounterpartyContractReference

counterparty_contract_reference_id, counterparty_id, contract_id, created_at. contract_id is an external Contract Service identifier; no cross-service FK.

### CounterpartyDocumentReference

counterparty_document_reference_id, counterparty_id, document_card_id, created_at. document_card_id is an external Document Registry identifier; no cross-service FK.

### ContactPerson

ContactPerson has cardinality 0..N per LocalCounterparty: contact_person_id, counterparty_id, full_name (required), position_title, phone, email, comment, created_at, updated_at. Only full_name is mandatory; remaining fields are nullable. Contacts are private to owner_organization_id and are not exposed to another organization after ClientGrant. The API replaces the contact list atomically only when `contacts` is supplied in an update; an omitted field leaves it unchanged.

### ClientGrantProjection

owner_organization_id, client_organization_id, grant_id, grant_state, access_version, aggregate_version (версия текущего Grant), source_event_id (событие, инициировавшее обновление/сверку), updated_at. ClientFlag вычисляется из одной строки проекции по паре owner_organization_id + подтверждённая organization_id; локальная карточка не содержит копии флага или Grant ID. This is a read-only projection of Access Management. Only ACTIVE projects clientFlag=true; REVOKING/REVOKED/PENDING_AUDIT project false. It is never an authorization source.

## 2. Participation & Accession Service

Модель ведётся в [06.17](17-core-services-data-model.md#accessionagreement).

## 3. Document Registry Service

DocumentCard — агрегат учётной карточки: document_id, document_type, document_number (номер исходного документа, если применимо), document_date, author_sender, owner_organization_id, status, responsible_employee_id. document_number не является внутренним номером договора или внешним юридическим номером FR-049. FR-047 перечисляет состав реквизитов, но не устанавливает обязательность пользовательских полей. В прототипе `document_type` и `status` — необязательные nullable-строки без enum-каталогов и статусной машины; остальные пользовательские реквизиты карточки также допускают отсутствие значения. Идентификатор и владелец задаются системой.

ExternalLegalNumber — юридическая идентичность: external_number_id, registered_object_type, registered_object_id, document_type, customer_registration_key (обязательный, из договорных реквизитов), customer_organization_id (nullable, ID при регистрации), executor_organization_id, conclusion_date, external_number, created_at. Уникальность: Заказчик + Исполнитель + вид договора + conclusion_date + внешний номер/«б/н». Отдельная ExternalLegalNumberRegistration хранит registration_id, external_number_id, registering_organization_id, source, external_number_date, created_at. Каждая сторона независимо регистрирует собственный факт с источником и датой; одна юридическая идентичность может иметь две регистрации. Повтор той же стороной возвращает её регистрацию; чтение возвращает только регистрацию стороны из Actor Context. `external_number_date` и `source` не входят в юридический ключ; системный `created_at` хранится отдельно. Стороны и вид объекта определяются по подтверждённому owner reference, document_type — сервером. Отдельная операция изменения/замены не предусмотрена; разные внешние номера одного объекта допускаются по правилам FR-049. Юридический ключ стороны не меняется после связывания; текущий глобальный ID разрешается через авторитетный registration-reference.

Связь с договором принадлежит Contract Service (ContractDocumentReference); Document Registry не хранит contract_id как авторитетное поле и не дублирует связь. Contract Service координирует сквозную регистрацию по FR-047: создание DocumentCard в Document Registry, затем сохранение ContractDocumentReference в своей БД. Обе операции идемпотентны и локально транзакционны; распределённой транзакции нет. Межсервисные ссылки не оформляются межбазовыми FK.

Файлы, сканы, содержание, версии и вложения не входят в прототип.

## 4. Workflow & Approval

ProcessInstance содержит process_instance_id, contract_id, approval_revision (integer, положительная; UNIQUE(contract_id, approval_revision)), process_definition_code/version, state, started_by_user_id, started_at, completed_at, outcome, version (положительная bigint). ApprovalDecision и итог каждого маршрута относятся к одной approval_revision. Изменение только internal_number и/или conclusion_date увеличивает contract_version, но не меняет approval_revision и не сбрасывает решения.

ProcessRoute содержит route_id, process_instance_id, organization_id стороны маршрута, route_state и version (положительная bigint). У сторон независимые маршруты.

ProcessStep содержит step_id, route_id, process_instance_id, process_definition_code/version, step_definition_code, sequence_number, parallel_group, обязательный assigned_user_id конкретного сотрудника, optional assigned_role_code как контекст, state, opened_at, closed_at и version (положительная bigint). Ссылка на definition code/version и step_definition_code должна соответствовать одной версии ProcessDefinition/ProcessStepDefinition; глобальное ограничение на два кода шага не вводится. Для `CONTRACT_PARTY_APPROVAL_V1` v1 определены только PARTY_REVIEW (sequence 1, параллельная группа REVIEW, один шаг на сотрудника) и PARTY_APPROVAL (sequence 2, один назначенный сотрудник на маршрут). Назначение не может пересекать границу стороны.

ApprovalDecision содержит decision_id, step_id, process_instance_id, contract_id, decision_type (согласование/утверждение/отказ), participant_user_id, comment, decided_at. Шаг, экземпляр и contract_id согласованы локальными составными FK; approval_revision определяется через ProcessInstance. Отказ окончательно закрывает текущий цикл; повторное решение по закрытому шагу запрещено.

Версия соответствующего агрегата увеличивается при каждом успешном изменении ProcessInstance, ProcessRoute или ProcessStep в той же транзакции с Outbox. Для `approval.route-completed.v1` aggregateVersion равен версии ProcessRoute после фиксации завершения маршрута. Состояния и фиксированный маршрут `CONTRACT_PARTY_APPROVAL_V1` определены в 06.19/06.29; пользовательский конструктор не создаётся.

## 5. Workspace

TaskProjection содержит устойчивый task_id, source_step_id, process_instance_id, contract_id, organization_id, assigned_user_id/role reference, task_state, created_at, updated_at. Workspace не владеет решением: authoritative state принадлежит Workflow.

Dashboard хранит только настройки, прямо предусмотренные FR-052; произвольный конструктор и виджеты не вводятся.

## 6. Communication

Chat: chat_id, chat_type (internal/interorganization), organizational scope или pair scope, created_at, state, basis_reference.

ChatParticipant: chat_id, organization_id, user_id, membership_state, joined_at, left_at. Каждая организация управляет только собственными участниками.

Message: message_id, chat_id, sender_user_id, sender_organization_id, text, created_at. Только текст; вложения не входят. Порядок сообщений детерминирован серверной последовательностью внутри чата; клиент не задаёт sender identity.

Notification: notification_id, recipient_user_id, event_category W190–W197, source_reference, occurred_at, importance, relevance, delivery_state, delivered_at, read_at, processed_state, processed_at. Доставка, прочтение и обработка — независимые состояния. DELIVERED требует delivered_at; read_at допускается только после доставки; PROCESSED требует processed_at, PENDING — отсутствие processed_at.

## 7. Independent Audit

AuditEvent содержит audit_event_id, event_id, producer_service_id, category, actor_reference, organization_id, object_type, object_id, occurred_at, operation_id/correlation_id, result. `category` ограничена пятью кодами ADR-069: ORGANIZATION_LIFECYCLE, IDENTITY_ACCESS_MANAGEMENT, CONTRACT_CREATE_UPDATE, CONTRACT_APPROVAL, CLIENT_ACCESS_LIFECYCLE. FR-030 требует категорию, субъекта, организацию, объект, время и результат. Дополнительные поля нужны для аутентификации источника и дедупликации. Пароли, токены, секреты и полное содержимое чатов не включаются.

## 8. Нерешённые детали

Локальная модель Counterparty и ContactPerson определена для прототипа в разделе 2. Остальные ограничения Workflow закреплены в 06.19/06.29. Лимиты текста и сроки хранения сообщений/уведомлений остаются отдельными NFR-параметрами и не расширяются без функционального основания.

## Уточнение F-03

Уникальность юридического договора определяется составным ключом: Заказчик + Исполнитель + вид договора + дата юридического договора + внешний номер (либо явный признак «б/н»). Организация-регистратор не входит в ключ. Совпадение отдельных реквизитов допускается. Полное совпадение для разных договоров отклоняется; повтор регистрации того же договора не создаёт второй юридический объект. Не заполненный номер не равнозначен «б/н». Дата договора обязательна при регистрации. Стороны определяются сервером из registration-reference; для присоединения Заказчик — присоединяющаяся организация, Исполнитель — Владелец платформы. Значение «б/н» канонизируется сервером. Внутренний номер не участвует в ключе. Межтенантное объединение относится к этапу 3; глобальная координация ключа между независимыми БД требует отдельной технической проработки.

## Уточнение F-03 / ADR-146 (2026-12-19)

На этапе 0 все операции регистрации юридических реквизитов направляются в БД Document Registry организации-владельца договора: Исполнителя для хозяйственного договора, Владельца платформы для присоединения. Владелец и обе стороны определяются сервером через подтверждённый registration-reference, права и действующее основание доступа проверяются до маршрутизации. Организация-регистратор сохраняется для аудита, но не входит в юридический ключ. Глобальный реестр не создаётся; межтенантный поиск, объединение и переход владения относятся к этапу 3. Полный ключ (Заказчик, Исполнитель, вид, юридическая дата, номер либо каноническое «б/н») закрепляется за одним договорным объектом. При совпадении ключа и объекта возвращается существующая запись без нового юридического объекта; при совпадении ключа и другом объекте — 409 EXTERNAL_NUMBER_CONFLICT. Проверка и запись атомарны; конкурентный конфликт разрешается чтением победившей записи. Доступ к существующей записи проверяется повторно; чужие реквизиты не раскрываются. Повтор с тем же Idempotency-Key и телом возвращает исходный результат; новый ключ для того же юридического ключа и объекта возвращает существующий результат (200).

A-03: conclusion_date — nullable date до SIGNED, обязательна при SIGNED/COMPLETED и неизменяема затем. signed_at — timestamptz UTC факта регистрации подписания; не входит в юридический ключ. Изменения conclusion_date и internal_number не принадлежат approval_revision, но увеличивают contract_version; окончательная дата и снимки сохраняются в той же транзакции, что SIGNED и Outbox.

**A-04.** Сценарий создания (creation_mode) назначается сервером неизменяемо: NEW (новый договор) либо CONCLUDED (ранее заключённый вне платформы). Обе команды создают только DRAFT. Единая команда markContractSigned с contract.mark_signed и scope владельца допускает DRAFT → SIGNED только для CONCLUDED, APPROVED → SIGNED только для NEW. При наличии предварительно указанных внешних номеров обязательны атомарная проверка и резервирование всех юридических ключей в авторитетной БД Document Registry до SIGNED; при конфликте или недоступности до подтверждения резервирования исходное состояние сохраняется. Отсутствие номера допустимо, явное «б/н» входит в ключ. Предварительный список proposedExternalNumbers (proposed_external_numbers JSONB: externalNumber, source, externalNumberDate) изменяется владельцем с contract.update + document.register до SIGNED; при создании contract.create + document.register. После согласования изменение предварительных номеров/даты/внутреннего номера не сбрасывает решения. Фиксация выполняется владельцем с contract.mark_signed (и document.register при наличии списка). Авторитетный резерв принадлежит Document Registry; Contract хранит долговечную операцию фиксации; прямого межбазового доступа нет.

A-04: contract_signing_operation и legal_number_reservation, их поля и ограничения определены в 06.17/06.18 и соответствующих DDL; зарегистрированные номера читаются через registered_external_legal_number. Внешние ID остаются межсервисными ссылками, без FK между БД.

**A-06 — ClientGrantProjection:** `clientFlag=true` только при `grant_state=ACTIVE`. Для `PENDING_AUDIT`, `REVOKING` и `REVOKED` признак всегда false. При PENDING_AUDIT проекция может показывать отдельное состояние незавершённого подключения, но оно не является признаком «Клиент» и не предоставляет доступ. ClientFlag — только отображаемая проекция, никогда не источник авторизации; защищённые операции проверяют актуальный ClientGrant в Access Management.

### Расширяемые определения Workflow

- `ProcessTransitionExecution`: история выбора перехода конкретным экземпляром — `process_instance_id`, code/version определения, `transition_definition_id`, `from_step_id`, nullable `to_step_id`, `evaluation_outcome` (`SELECTED`, `NOT_SELECTED`, `ERROR`), nullable `condition_result`, `evaluated_at`. Запись связывается с переходом и шагами той же версии/экземпляра; обеспечивает объяснимость выбора и последующую аналитику без чтения чужих БД.

Модель Workflow разделяет версионируемое определение и фактическое исполнение:

- `ProcessDefinition`: `process_definition_code`, `process_definition_version`, `definition_state`, `definition_hash`, `published_at`. Составной ключ code/version; опубликованные и выведенные из использования версии неизменяемы.
- `ProcessStepDefinition`: code/version определения, `step_definition_code`, `step_type_code`, `step_type_version`, `execution_mode`, `decision_policy_code`, `assignment_policy_code`. Составной FK на ProcessDefinition.
- `ProcessTransitionDefinition`: идентификатор перехода, code/version определения, исходный и целевой коды шага, `transition_type` (`SEQUENTIAL`, `PARALLEL`, `CONDITIONAL`), `condition_code`, `condition_version` и `priority`. Для CONDITIONAL обязательны condition_code и положительная condition_version; для остальных типов оба поля отсутствуют. Версии обработчиков сохраняются до завершения всех экземпляров, которые на них ссылаются. Переходы ссылаются на шаги того же определения.
- `ProcessInstance` сохраняет code/version определения, по которому создан. Ссылка обязательна и неизменяема на протяжении исполнения.
- `ProcessStep` ссылается на экземпляр и соответствующее определение шага через code/version; его `step_definition_code` не ограничивается глобальным перечнем двух текущих шагов.

На этапе 0 в реестре определений присутствует только `CONTRACT_PARTY_APPROVAL_V1` v1 с `PARTY_REVIEW` и `PARTY_APPROVAL`, без условных переходов. Новые определения и типы шагов добавляются новыми опубликованными версиями; уже запущенные экземпляры продолжают использовать прежнюю версию. Условия исполняются только зарегистрированными доверенными evaluators по стабильному condition_code; произвольные выражения и пользовательский код не сохраняются и не выполняются.
