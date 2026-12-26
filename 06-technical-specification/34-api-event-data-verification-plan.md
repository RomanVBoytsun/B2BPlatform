# 06.34. План контрактной верификации API, событий и сервисных границ

- **Область:** 12 микросервисов Этапа 0, их OpenAPI 3.1, JSON Schema, DDL и межсервисные контракты.
- **Назначение:** определить обязательные автоматизированные проверки перед реализацией и при изменении контрактов.
- **Статус:** спецификация проверок; не является отчётом о выполненных тестах.
- **Источники истины:** FR-001–FR-062, ADR, спецификации сервисов 06.S01–06.S12, OpenAPI drafts, Event Catalog, DDL drafts.

## 1. Обязательные уровни верификации

| Уровень | Объект | Проверка | Условие прохождения |
|---|---|---|---|
| L1 | OpenAPI | Парсинг YAML и OpenAPI 3.1 validation | Нет синтаксических и структурных ошибок |
| L2 | OpenAPI | Проверка всех ссылок $ref, operationId и уникальности operationId | Все ссылки разрешены; operationId уникальны |
| L3 | OpenAPI | Request/response schema validation | Позитивные и негативные примеры соответствуют схемам |
| L4 | Security | Security scheme и permission/scope каждого operationId | Нет публичного endpoint без явного основания; проверяется scope организации и объекта |
| L5 | JSON Schema | Draft 2020-12 validation для envelope и payload | Все схемы валидны; примеры producer соответствуют схеме |
| L6 | Events | Producer/consumer compatibility | Producer выпускает согласованный eventType; consumer корректно обрабатывает версию |
| L7 | DDL | PostgreSQL 18.7 parse/apply в изолированной БД | DDL применим с нуля; ограничения и индексы создаются |
| L8 | Migrations | EF Core migration up/down и повторное применение | Чистая установка и обновление поддерживаются; destructive changes контролируются |
| L9 | Integration | Контрактные тесты API и межсервисных сценариев | Проверены успех, отказ, повтор, конфликт и недоступность зависимости |
| L10 | Traceability | FR/AC → operationId/eventType → data → test | У каждой операции и каждого события есть функциональное основание и проверка |

## 2. Инвентаризация OpenAPI operationId

Следующие operationId извлечены из текущих OpenAPI drafts. Их наличие не означает, что операции прошли валидацию или согласование.

| Сервис | operationId |
|---|---|
| Organization | registerOrganizationIdentity; getOrganization; updateOrganizationLegalDetails; findOrganizationMatchCandidates; recordOrganizationIdentityVerification; decideOrganizationIdentityMatch; searchAccessibleOrganizations; getOrganizationLinkEvidence; initializeOwnerOrganization |
| Participation & Accession | registerAccessionAgreement; updateAccessionAgreement; getAccessionAgreement; markAccessionAgreementSigned; getAccessionRegistrationReference; activateParticipation; terminateAccessionAgreement; getOrganizationParticipation; validateAccessionRegistrationBasis |
| Tenant Lifecycle | createOrGetTenant; getTenant; initializeTenant; markTenantReady; changeTenantType; terminateTenant; getTenantPlacements; activateTenant; getTenantReadiness; prepareTenantType; beginRecovery; getRecoveryStatus; recordRecoveryEvidence; authorizeRecoveryResume; checkRecoveryAdmission |
| Workforce & Identity Link | listEmployees; createEmployee; getEmployee; updateEmployee; listPositions; createPosition; updatePosition; startEmployment; terminateEmployment; listUsers; createUser; getUser; createOrLinkAccount; changeAccountState; resolveUserByExternalIdentity; getAccountState; getAccountOperation; initiateAccountRecovery |
| Access Management | listFixedRoles; listRolePermissions; listUserRoleAssignments; assignUserRole; getRoleAssignment; revokeRoleAssignment; evaluatePermission; getEffectivePermissions; grantClientAccess; getClientGrant; getGrantByPair; getGrantHistory; beginClientGrantRevocation; getRevocationOperation; acquireOperationPermit; releaseOperationPermit; listActivePermits; reconcileOperationPermit; validateClientAccessRegistrationBasis |
| Counterparty | listLocalCounterparties; createLocalCounterparty; getLocalCounterparty; updateLocalCounterparty; linkCounterpartyToOrganization; listCounterpartyContracts; listCounterpartyDocuments; validateIdentitySource |
| Contract | listContracts; createTransportContract; registerConcludedContract; getContract; updateContractDraft; getContractRegistrationReference; submitContractForApproval; applyApprovalResult; markContractSigned; completeContract; cancelContract; getContractHistory; registerDocumentForContract; linkDocumentToContract; listContractDocuments; unlinkDocumentFromContract; validateContractRegistrationBasis |
| Document Registry | listDocumentCards; createDocumentCard; getDocumentCard; registerExternalLegalNumber; listExternalLegalNumbers; verifyDocumentCardReference; reserveContractLegalNumbers; settleContractLegalNumbers |
| Workflow & Approval | startApprovalProcess; configureApprovalRouteParticipants; getApprovalProcess; getMyApprovalRoute; submitApprovalDecision |
| Workspace | getPersonalDashboard; listMyTasks; getTaskContext |
| Communication | listAvailableChats; createChat; getChat; listChatMessages; sendChatMessage; listMyNotifications; markNotificationRead |
| Independent Audit | acceptAuditEvent; queryAuditEvents |

**Инвентаризировано: 120 operationId в 12 OpenAPI drafts.** Набор совпадает один к одному с инвентаризацией 06.15. Трассировка операций Organization и связанных проверок основания, источника и связывания — в [06.04.01. API Organization Service](06.04-api-contracts/06.04.01-organization-service.md); остальной объём сверяется в соответствующих подразделах. Это проектная трассировка, а не подтверждение автоматизации или выполнения тестов; field-level mapping, producer/consumer и исполняемые тестовые методы остаются в остатке 06.31.

### Дополнительные проверки Contract

- Реестр включает только договоры в разрешённой области; недоступный договор не раскрывается даже по точному номеру.
- Направление INCOMING/OUTGOING определяется договорной ролью Заказчика/Исполнителя.
- Внутренний номер хозяйственного договора принадлежит Исполнителю как владельцу, которого Contract Service назначает сервером из проверенного Actor Context; ownerOrganizationId не выбирается клиентом. Номер может отсутствовать при создании; только владелец может указать/исправить его в DRAFT, ON_APPROVAL и APPROVED. markContractSigned требует непустой номер и итоговую conclusion_date, устанавливает системный signed_at и фиксирует снимки реквизитов; после SIGNED изменение запрещено. Для ранее заключённого договора registerConcludedContract создаёт DRAFT CONCLUDED без Workflow и ClientGrant после проверки сторон; дата и номер обязательны лишь при отдельной markContractSigned; команда идемпотентна. Ручная регистрация способа/доказательств внешнего подписания не входит в прототип (ADR-106/145). Document Registry не генерирует и не хранит внутренний номер.
- Назначенный ответственный Employee принадлежит соответствующей стороне; чужой Employee не может быть назначен.
- Статус APPROVED устанавливается только после подтверждённых положительных результатов обеих сторон от Workflow.
- Отказ закрывает текущий цикл без статуса REJECTED; После отказа NEW возвращается в DRAFT с новой approval_revision; повтор той же ревизии не создаёт второй цикл.
- SIGNED фиксирует переход жизненного цикла после подтверждения внешнего подписания; `signed_at` — системное время перехода. Снимки реквизитов обеих сторон после SIGNED неизменяемы; способ/доказательства подписи не регистрируются в прототипе (ADR-106).
- CANCELLED недоступен после SIGNED; COMPLETED возможен только из SIGNED.
- При NULL valid_to договор бессрочный и не завершается автоматически.
- Завершение/отмена договора не отзывает ClientGrant.
- Связывание Document Card не создаёт/не удаляет карточку и не расширяет права; недоступный документ отклоняется.
- Повторное связывание одной пары contract_id/document_card_id идемпотентно.

### Дополнительные проверки Participation & Accession

- Внутренний номер договора присоединения может отсутствовать при создании; его владелец — Владелец платформы.
- Только уполномоченный сотрудник Владельца платформы может указать/исправить номер до signed_at; присоединяемая организация не может его менять.
- markAccessionAgreementSigned отклоняется при NULL/пустом internal_number; при успехе signed_at и accession.agreement-signed.v1 фиксируются атомарно.
- После signed_at изменение внутреннего номера запрещено; повторная доставка accession.agreement-signed.v1 не повторяет downstream-эффект.

### Дополнительные проверки Counterparty

- Создание локальной карточки не создаёт Organization, Tenant или ClientGrant.
- Связывание допускается только при подтверждённом решении о конкретной карточке, её владельце и глобальном ID; произвольный UUID не является доказательством. См. [06.04.01. API Organization Service](06.04-api-contracts/06.04.01-organization-service.md).
- Для связанной карточки действует UNIQUE(owner_organization_id, organization_id); до сопоставления дубликаты по названию/адресу не блокируются.
- Две карточки разных Исполнителей, связанные с одной Organization, сохраняют независимые локальные данные.
- Связи Contract/Document Registry содержат только внешние ID; прямой доступ к чужим БД и изменение чужих объектов запрещены.
- Дубликаты и запоздавшие access.client-granted/revoking/revoked события не должны восстанавливать устаревший ClientFlag; проверяются grant_id, aggregate_version/access_version в пределах одного Grant, сверка текущей пары при смене Grant ID и Inbox deduplication (CP-08/09).
- clientFlag не используется как источник авторизации; после отзыва защищённый запрос отклоняется Access Management независимо от состояния локальной проекции.
- ContactPerson: 0..N, обязательное ФИО, остальные поля необязательны; interaction_description, responsible_employee_id и internal_comment доступны только владельцу карточки и не раскрываются через ClientGrant.

## 3. Универсальная матрица тестов для каждой операции

Для каждой операции, где применимо, должны быть подготовлены проверки:

1. Успешный запрос с минимальным допустимым набором данных.
2. Успешный запрос со всеми разрешёнными необязательными полями.
3. Отсутствие каждого обязательного поля по отдельности.
4. Некорректный формат идентификатора, даты, enum и строкового значения.
5. Неаутентифицированный пользовательский вызов.
6. Межсервисный вызов с неизвестной/отозванной service identity, неверным issuer/audience или сроком токена.
7. Аутентифицированный вызов без permission.
8. Попытка назначения/отзыва роли без подтверждения обязательного аудита; права не должны вступать в силу преждевременно.
9. Попытка выдать ClientGrant без подтверждённого Contract/Tenant basis или до Audit acknowledgement.
10. Гонка acquire/revoke/release и reconciliation permit; TTL не считается подтверждением завершения.
11. Вызов с чужим organization_id/tenant_id/object_id.
12. Подмена Actor Context, несоответствие Actor Context подтверждённому User или service identity.
13. Вызов с отозванным/приостановленным доступом, если операция зависит от ClientGrant. Для REVOKING проверить запрет нового permit чтения; для REVOKED проверить отказ в доступе к текущим и завершённым договорам, документам и истории, в том числе через поиск, задачи, чаты, уведомления и сохранённые ссылки. Нет утечки метаданных/счётчиков; данные и история аудита сохраняются; другие связи действуют (FR-027, ADR-036, OP-11).
14. Отсутствующий/неактуальный Operation Permit для операции, которая его требует; наличие permit для операции, которой он не требуется, не должно быть обязательным условием.
15. Повтор идентичного запроса с тем же Idempotency-Key.
16. Повтор с тем же ключом и отличающимся телом.
17. Параллельные запросы с одним ключом — максимум один бизнес-эффект.
18. Конкурентное изменение с устаревшим If-Match/версией.
19. Отсутствующий объект и объект вне разрешённого scope.
20. Недоступность обязательной зависимости.
21. Проверка, что отказ не оставляет частично изменённого состояния.
22. Проверка audit event для операций, которые по требованиям должны аудироваться.

Для GET-операций не применяются тесты идемпотентности команд, если они не имеют побочного эффекта. Operation Permit проверяется только для защищённых межорганизационных операций по ADR-131. Для каждой операции фиксируется обоснованный набор применимых тестов.

## 4. Обязательные межсервисные сценарии

| Сценарий | Участники | Проверяемый результат |
|---|---|---|
| Регистрация и сопоставление организации | Organization → Tenant Lifecycle / Counterparty | Глобальная запись появляется только после решения; локальная связь не создаёт доступ |
| Переход договора организации перевозок в SIGNED | Contract → Counterparty/Communication/Audit | Внутренний номер владельца обязателен; системный signed_at, снимки реквизитов и contract.signed.v1 фиксируются атомарно; ручная регистрация способа/доказательств подписи исключена по ADR-106 |
| Переход договора присоединения в SIGNED | Participation & Accession → Independent Audit | Внутренний номер обязателен; системный signed_at и accession.agreement-signed.v1 фиксируются атомарно; ручная регистрация способа/доказательств подписи исключена по ADR-106 |
| Присоединение Пользователя | Participation & Accession → Tenant Lifecycle | Участие активируется только после даты вступления и подтверждения TenantReady |
| Изменение типа тенанта | Tenant Lifecycle → зависимые сервисы | Сохраняется tenant_id и organization_id; тип меняется без создания второго тенанта |
| Предоставление клиентского доступа | Contract → Access Management → Communication/другие потребители | Доступ выдаётся Исполнителем на пару организаций при допустимом договорном основании |
| Отзыв клиентского доступа | Access Management → все защищённые сервисы | Новые операции блокируются; сохранённые ссылки не обходят проверку |
| Договорное согласование | Contract → Workflow → Workspace/Communication → Contract | Два независимых маршрута; договор утверждается только после положительных итогов обеих сторон |
| Решение по шагу | Workflow → Workspace/Communication | Решение атомарно; задача обновляется идемпотентно; другая сторона не видит внутренний шаг |
| Регистрация документа | Document Registry → Contract | Связь по идентификатору; нет прямого доступа к чужой БД |
| Аудит операции | Producer → Independent Audit | Событие коррелируется с исходной операцией; повтор не создаёт дубль |

## 5. Проверки событий

Event payloads, подлежащие контрактной верификации (наличие и полнота отдельных схем проверяются как часть gate):
- OrganizationIdentityRegistered v1;
- TenantReady v1;
- ClientAccessGranted v1;
- ClientAccessRevoked v1;
- RoleAssigned v1;
- ContractStatusChanged v1;
- `contract.signed.v1` — [contract-signed-v1.schema.json](schemas/contract-signed-v1.schema.json);
- `accession.agreement-signed.v1` — [accession-agreement-signed-v1.schema.json](schemas/accession-agreement-signed-v1.schema.json);
- ApprovalDecisionRecorded v1;
- ApprovalTaskCreated v1;
- DocumentRegistered v1;
- ChatMessageCreated v1;
- NotificationCreated v1.

Дополнительно обязательны все 38 отдельных межсервисных payload-схем из [06.25](25-event-catalog-and-schemas.md#29-контракты-событий-базовых-сервисов).

Для каждого eventType обязательны:
- положительный пример;
- негативный пример с отсутствующим required field;
- пример неизвестного/недопустимого enum;
- проверка producerService, aggregateType и schemaVersion;
- проверка идемпотентной обработки eventId;
- повторная доставка одного события;
- обработка события более поздней версии;
- тест отсутствующего/неизвестного causationId;
- проверка порядка и aggregateVersion там, где порядок имеет значение;
- для `contract.signed.v1` aggregateVersion равен итоговому `contract_version` (integer); для `accession.agreement-signed.v1` — итоговому `version` (integer); значение совпадает с версией, зафиксированной вместе с Outbox;
- подтверждение, что payload не содержит секретов и лишних персональных данных.

| ID | Проверка Z-06-82–89 | Ожидаемый результат |
|---|---|---|
| EVT-V01 | Draft 2020-12, все 38 межсервисных payload-схем с локальным разрешением ссылок; v1 с schemaVersion 2, иным producer/eventType/aggregateType, лишним полем или отсутствующим required | Некорректные события отклоняются; общий envelope допускает версии от 1, каждая схема v1 — только 1 |
| EVT-V02 | События ClientGrant для Counterparty и Tenant Lifecycle | Counterparty получает GRANTED/REVOKING/REVOKED; Tenant Lifecycle получает GRANTED/REVOKED и переоценивает основания |
| EVT-V03 | tenant.created и tenant.ready; отсутствие organizationId/tenantId в ready, отличие от payload | Создание внутреннее; ready требует оба идентификатора и проверку соответствия payload до обработки |
| EVT-V04 | approval.task-created без assignedUserId, только с assignedRoleCode, с конкретным assignedUserId и с произвольной ролью; approval.decision-recorded без organizationId | assignedUserId обязателен; одна системная роль не создаёт задачу; контекст стороны решения обязателен; роль не заменяет конкретного участника FR-040 |
| EVT-V05 | W190/W191/W195 с разрешённым/запрещённым адресатом, повтором и несколькими отражениями изменения | Уведомление только по фактическому изменению и допустимому адресату; без повторов, без раскрытия закрытых сведений |
| EVT-V06 | Все разрешённые и запрещённые пары previousStatus/currentStatus, включая повтор статуса, обратный переход и отмену после SIGNED | Пропускаются только согласованные переходы из 06.14, остальные отклоняются |

| ID | Проверка Z-06-90–97 | Ожидаемый результат |
|---|---|---|
| EVT-V07 | Все 38 межсервисных payload-схем из 06.25; обязательные поля, типы/enum, producer, aggregateType, schemaVersion, запрещённые лишние поля | Неизвестные поля и некорректные события отклоняются; aggregateId и scope совпадают с payload по правилам 06.25 |
| EVT-V08 | Изменить Organization/Participation/Employee/Employment/AccountReference, повторить команду/событие, вызвать откат транзакции | version положительна и увеличивается при успешном изменении, aggregateVersion совпадает с записью в транзакции Outbox; повтор не создаёт новое событие/версию, rollback не оставляет событие |
| EVT-V09 | Прекратить PENDING и ACTIVE периоды, включая PENDING при другом действующем периоде | PENDING не отзывается как ACTIVE; права действующего периода сохраняются; ACTIVE отзывает выданные, не полученные ClientGrant |
| EVT-V10 | Подтверждённое изменение состояния Account и повторная доставка; неподтверждённая команда Keycloak | Событие только о подтверждённом результате, повторная команда Keycloak не отправляется, неподтверждённое изменение не публикуется |
| EVT-V11 | Изменение типа/состояния Tenant и запуск provisioning | Различные previous/current значения, переход соответствует 06.14; IN_PROGRESS не означает READY |

| EVT-V12 | Counterparty: counterparty.created/updated/organization-linked; Contract: contract.created/completed/cancelled/document-linked/document-unlinked/submitted-for-approval; Workflow: approval.route-completed. Проверить все десять payload-схем, producer, aggregateType/aggregateId, organization scope, approvalRevision, routeState и aggregateVersion | Каждая схема соответствует каталогу и DDL; `routeState` только COMPLETED/REJECTED; aggregateVersion принадлежит версии соответствующего агрегата и не подменяется approvalRevision |
| EVT-V13 | Завершить оба независимых маршрута; принять итог аудита; повторить ACK и доставку; смоделировать недоступность Audit Service и устаревшую approvalRevision | До устойчивого ACK Contract остаётся ON_APPROVAL; после ACK Contract применяет результат только к текущей approvalRevision; повтор не создаёт второй эффект; недоступность аудита не приводит к окончательному статусу |
| EVT-V14 | Document Registry: создать DocumentCard и зарегистрировать ExternalLegalNumber; проверить mapping Outbox → AuditEvent по всем полям, actorReference из проверенного Actor Context, organization/object scope, category, occurredAt, operationId/correlationId, result, service identity и повторную доставку | Поля соответствуют таблице mapping 06.S12; `eventId` сохраняется; producerServiceId определяется по проверенной service identity; Outbox атомарен с бизнес-изменением; повтор не создаёт второй AuditEvent; номер/источник/полное содержимое карточки не попадают в AuditEvent |
| EVT-V15 | `acceptAuditEvent`: повторить идентичное событие с тем же eventId; повторить тот же eventId с изменённым payload; отправить другое событие с новым eventId | Идентичный повтор возвращает исходный ACK; тот же eventId с другим содержимым возвращает 409; новый eventId создаёт отдельную запись; второй ключ Idempotency-Key не требуется |
| EVT-V16 | `acceptAuditEvent`: отправить корректный AuditEventSubmission с разными service identity; попытаться передать `producerServiceId` в теле; проверить сохранённое и возвращаемое значение | `producer_service_id` определяется только по проверенной service identity; неподтверждённый producer отклоняется; переданный `producerServiceId` отклоняется строгой схемой; в ответе/чтении возвращается серверное read-only значение |
| EVT-V17 | Валидировать `AuditEventSubmission` и `AuditEvent` отдельно по OpenAPI 3.1/JSON Schema 2020-12 | Входная схема принимает только поля producer; выходная — все обязательные серверные и входные поля; неизвестные поля отклоняются; композиция `allOf` не используется для расширения закрытой схемы |
| EVT-V18 | `queryAuditEvents`: вызвать без `audit.read`, с полномочием в своём scope, с чужим `organizationId` в query и с административной ролью без `audit.read` | Без полномочия доступ запрещён; query-фильтр не расширяет scope; административная роль сама по себе не даёт доступ к аудиту |
| EVT-V19 | Создать DocumentCard и проверить `document.registered.v1.aggregateVersion` | Для события создания значение равно 1; отдельный version counter в DocumentCard не требуется |
| EVT-V20 | `acceptAuditEvent`: отсутствующий, совпадающий и несовпадающий `X-Correlation-Id` и `correlationId` в теле | Оба значения обязательны и равны; несовпадение/отсутствие возвращает 400; Inbox и AuditEvent не создаются |
| EVT-V21 | `acceptAuditEvent`: передать каждую из пяти категорий ADR-069 и неизвестную категорию; проверить DDL ограничение | Пять согласованных категорий принимаются; неизвестная категория отклоняется OpenAPI и PostgreSQL; событие внешнего подписания не принимается как категория прототипа |
| EVT-V22 | Изменить payload существующего eventType v1 несовместимым образом и подготовить v2; проверить producer/consumer до и после переключения | v1 не меняется; v2 имеет отдельный eventType/schemaVersion; producer переключается только после подтверждения готовности всех consumers; v1 удаляется только после миграции всех участников |
| EVT-V23 | Для обеих сторон создать маршрут `CONTRACT_PARTY_APPROVAL_V1`; назначить 1 и несколько review-сотрудников и одного approver | Оба маршрута независимы; все review-шаги активны параллельно; финальный approver один и его шаг остаётся PENDING до всех CONFIRM |
| EVT-V24 | Попытаться назначить пользователя другой стороны, неактивного/не принадлежащего стороне пользователя, пустой review-список, двух approvers и изменить уже активный маршрут | Все некорректные назначения отклоняются; конфигурирование доступно только своей стороне до активации; Workforce подтверждает действующую принадлежность сотрудников |
| EVT-V25 | Принять CONFIRM каждым review-участником по отдельности, затем APPROVE финального участника; проверить неверные типы решений | Финальный шаг активируется только после всех CONFIRM; только CONFIRM допустим на PARTY_REVIEW, только APPROVE на PARTY_APPROVAL; чужой/повторный ответ отклоняется |
| EVT-V26 | Отказ одного review-участника и отказ финального approver; проверить второй маршрут и общий результат | Любой REJECT закрывает текущий процесс без APPROVED, отменяет незавершённые шаги и второй маршрут; повторные решения не принимаются |
| EVT-V27 | Сверить 41 eventType каталога с payload-схемами и классификацией 3 внутренних событий | Все 38 межсервисных событий имеют схему; `chat.message-created.v1` сохраняет внутреннюю межмодульную схему; `tenant.created.v1` и `notification.delivered.v1` остаются внутренними без отдельного payload-контракта; лишних/осиротевших схем нет |
| DOC-V01 | `registerExternalLegalNumber`: пустые и пробельные `externalNumber`/`source`, допустимые значения с внутренними пробелами | Пустые и состоящие только из пробелов значения отклоняются OpenAPI и SQL; внутренние пробелы и исходное значение не нормализуются; правило уникальности FR-049 не меняется |
| DOC-V02 | Создать DocumentCard без `documentType` и `status`, затем передать произвольные строковые значения | Оба поля допускают null/отсутствие; строковые значения сохраняются; enum-каталог и статусная машина не применяются |

Общий Event Envelope не заменяет payload schema конкретного события. Каталог событий должен быть сверён с матрицей межсервисных контрактов; этот документ не добавляет новые события.


## 6. Проверки DDL и миграций

| DB-V01 | Contract: обновить договор, включая изменение internal_number; проверить contract_version и updated_at | Каждый успешный UPDATE увеличивает contract_version ровно на 1; approval_revision не меняется при изменении только internal_number; конкурентный If-Match с устаревшей версией отклоняется |
| DB-V02 | Проверить ContractParty: роль CUSTOMER/EXECUTOR соответствует customer_organization_id/executor_organization_id в Contract | Нельзя сохранить сторону с чужой организацией или несовпадающей ролью; проверка выполняется в локальной БД Contract |
| DB-V03 | Проверить физическую модель ContractTerms против 06.20, OpenAPI и W140 | `subject` и `main_conditions` обязательны и непусты; SQL-типы, ограничения и DTO соответствуют 06.20/OpenAPI; неподтверждённые дополнительные поля отсутствуют. Фактическое выполнение DDL проверяется отдельно |
| DB-V04 | Проверить наличие и комплектность физических DDL/EF Core моделей для всех 12 сервисов и применение общего infra-шаблона ADR-144 | Для каждого сервиса имеется согласованная физическая модель и Migration Bundle; infra Outbox/Inbox применяется только в локальной БД сервиса |
| DB-V05 | Проверить версии всех публикующих событий агрегатов: обновление агрегата и Outbox одной транзакцией; откат транзакции; повторная команда | Версия увеличивается ровно один раз при commit, не увеличивается при rollback; событие содержит ту же aggregateVersion; повторная команда идемпотентна |



- ACC-20/21, TEN-09, CON-29/30, WF-10–13, CP-08/09, NOT-08 проверяют исправленные физические инварианты и межсервисные контракты Z-06-65–74; проверка плановая, не протокол выполнения.

Для каждой из 12 сервисных БД:
23. Создать пустую отдельную БД PostgreSQL 18.7.
24. Применить миграции с нуля.
25. Проверить наличие таблиц, PK, FK внутри БД, UNIQUE/CHECK constraints и индексов.
26. Проверить отсутствие межсервисных FK.
27. Проверить, что схема не хранит пароли, токены и connection strings.
28. Запустить минимальные тестовые вставки/обновления для ограничений.
29. Выполнить upgrade с предыдущей версии схемы.
30. Проверить повторный запуск provisioning и миграций.
31. Проверить backup/restore в соответствии с NFR/ADR.
32. Сохранить лог, версию PostgreSQL, версию миграции и результат.

SQL-файлы в репозитории пока являются DDL drafts. Они не считаются EF Core migrations и не должны применяться в рабочем окружении без ревью.

| DB-V06 | RoleAssignment и ClientGrant: все четыре состояния и комбинации audit/revocation timestamps | Только согласованные комбинации допустимы; ACTIVE требует ACK выдачи; REVOKED требует ACK отзыва и монотонный порядок временных отметок |
| DB-V07 | Tenant: CREATING/ACTIVE/TERMINATED/DECOMMISSIONED и временные отметки | Каждому состоянию соответствует ровно допустимый набор timestamp; переходы сохраняют порядок activated_at <= terminated_at <= decommissioned_at |
| DB-V08 | Communication: участник INTERNAL-чата из owner organization; участник INTERORGANIZATIONAL-чата только из executor/client; отправитель сообщения — активный участник | Участник третьей организации и отправитель без активного членства отклоняются; ACTIVE/LEFT/REMOVED согласованы с left_at |
| DB-V09 | Notification: обработка PENDING → PROCESSED независимо от delivery_state и read_at | PENDING требует processed_at IS NULL; PROCESSED требует processed_at IS NOT NULL; прочтение не означает обработку |
| DB-V10 | Workspace получает события с source_version N+1, N+1 повторно и N после N+1 | Проекция принимает N+1 один раз; повтор и устаревшая N не меняют состояние и source_version |
| DB-V11 | Independent Audit: применить shared `infra.inbox_event`; принять новое событие, повторить тот же eventId с тем же и изменённым содержимым, смоделировать rollback между Inbox и AuditEvent | Inbox и AuditEvent фиксируются атомарно; rollback не оставляет частичной записи; идентичный повтор не создаёт дубль; изменённое содержимое с тем же eventId даёт 409; `event_id` UNIQUE сохраняется |
| DB-V12 | Проверить заполнение `infra.inbox_event` при `acceptAuditEvent` | event_type=`audit.event-submission.v1`, schema_version=1, producer_service_id из service identity, operation_id/correlation_id из запроса, causation_id из заголовка при наличии; обязательные поля не NULL |
| DB-V13 | Передать `internalNumber` пустым и состоящим только из пробелов для Contract и AccessionAgreement; проверить SQL и OpenAPI | Пустые/пробельные значения отклоняются; NULL допустим до SIGNED; внутренние пробелы и исходное значение не нормализуются |
| DB-V14 | `acceptAuditEvent`: пустые/пробельные actorReference, objectType, result и producer identity | Пустые/пробельные значения отклоняются OpenAPI/DDL; обязательные реквизиты аудиторского факта не сохраняются пустыми |
| DB-V15 | Проверить `process_definition`, `process_step_definition` и `process_transition_definition`: составные ключи code/version, versioned step handlers, ссылки шагов и переходов на одну версию определения, обязательные condition_code/condition_version для CONDITIONAL | Определения, шаги и переходы согласованы в пределах версии; опубликованная версия идентифицируется code/version; произвольный исполняемый код не хранится |
| DB-V16 | Сохранить ContractPartySnapshot с полным, неполным, неверно типизированным и расширенным `snapshot_data` | Принимаются только семь полей Organization API с корректными типами; пропущенное, пустое или лишнее поле отклоняется CHECK; для CUSTOMER/EXECUTOR допускается ровно один снимок |
| DB-V17 | При `markContractSigned` получить Organization details с organizationId, не совпадающим с party_organization_id стороны | Команда отклоняется до commit; статус, signed_at, snapshots и Outbox не изменяются |
| DB-V18 | На чистом PostgreSQL 18.7 создать отдельные БД для 12 сервисов; применить shared-infrastructure-v1.0.2 и соответствующий доменный DDL; проверить ожидаемые таблицы | Все 12 DDL выполняются успешно; ожидаемые предметные таблицы и четыре инфраструктурные таблицы присутствуют в каждой БД; общих runtime-БД и cross-service FK не создаётся |
| DB-V19 | Создать ProcessInstance для опубликованной версии определения, затем добавить новую версию определения и запустить второй экземпляр | Первый экземпляр сохраняет исходные code/version и продолжает исполнение по ним; новый экземпляр использует новую версию; изменение опубликованной версии запрещено |
| DB-V20 | Проверить модель определения с последовательными, параллельными и условными типами переходов | На этапе 0 исполняются только последовательные/параллельные переходы; условный тип требует зарегистрированные condition_code/condition_version; произвольные выражения/SQL/скрипты не принимаются |
| DB-V21 | Попытаться изменить/удалить опубликованное определение v1, его шаги и переходы; затем создать отдельную версию v2 | Изменение опубликованной версии и её дочерних записей запрещено; новая версия создаётся отдельно и не изменяет ссылки существующих ProcessInstance |
| DB-V22 | Сохранить `ProcessTransitionExecution` для выбранного, невыбранного и ошибочного перехода; проверить FK экземпляра, версии определения, исходного и целевого шагов | История выбора связана с тем же ProcessInstance и версией определения; SELECTED требует целевой шаг; чужие экземпляры/версии связать невозможно |

## 7. Gate перед началом реализации сервиса

Сервис допускается к реализации по согласованному объёму, когда:
- его FR/AC определены и не имеют блокирующих противоречий;
- спецификация сервиса заполнена по стандарту 06.00;
- operationId и DTO прошли OpenAPI validation;
- event schemas согласованы с producer/consumer;
- DDL соответствует Б3 и прошёл применение на чистой БД;
- permissions и organization scope определены;
- тест-кейсы покрывают позитивные, негативные, security и concurrency сценарии;
- открытые вопросы, влияющие на сервис, либо закрыты Заказчиком, либо явно исключены из текущей реализации.

## 8. Единые требования к HTTP-контрактам

Проверки Z-06-75–81 применяются ко всем 120 операциям и выполняются перед допуском сервиса:

| ID | Проверка | Ожидаемый результат |
|---|---|---|
| API-V01 | Строгий разбор 12 YAML, дубли ключей, ссылки $ref, path parameters, required/properties, уникальность operationId | Все файлы разбираются, ссылки разрешены, 120 уникальных операций |
| API-V02 | Вызвать внутренние операции permit с пользовательским bearer token, затем с допустимой service identity | Пользовательский вызов отклонён; сервисный вызов проходит дальнейшие проверки scope и операции |
| API-V03 | Вызвать 24 операции с service identity без X-Request-Id или X-Correlation-Id, передать только один Actor header при пользовательской инициативе | Некорректный внутренний контракт отклоняется; оба Actor header нужны только при пользовательской инициативе; пользовательский bearer не даёт доверенный Actor Context |
| API-V04 | Повторить изменяющую команду с одинаковым Idempotency-Key и телом, затем с другим телом; проверить ключ короче прежних 16 символов | Первый повтор возвращает исходный результат, отличающееся тело даёт 409, произвольный минимум 16 не применяется |
| API-V05 | Повторить acquire/release/reconcile по operationId, отметку прочтения, запросы разрешения идентичности/проверки полномочия | Нет повторного предметного эффекта; противоречивые параметры permit отклоняются; recovery остаётся в Keycloak |
| API-V06 | Сделать обязательную зависимость недоступной в операции, которая требует её проверки | Безопасный 503 согласно 06.07, нет ложного успеха/раскрытия запрещённых данных; ранее принятая асинхронная операция сохраняет устойчивый статус и следует своему контракту повтора |
| API-V07 | Сверить полный набор operationId из 12 OpenAPI drafts с таблицей инвентаризации 06.34 | 120 operationId совпадают один к одному; нет отсутствующих, лишних или дублирующихся операций |
| API-V08 | Сверить параметры и response shape всех list operations с 06.7 и сервисными спецификациями | Нет неподтверждённых cursor/offset/page/limit; Document Registry, Counterparty, Access Management, Workspace, listAvailableChats и listMyNotifications возвращают полные разрешённые коллекции; Counterparty search/linked/subjectType соответствуют FR-032 и 06.28; только listChatMessages использует cursor/nextCursor; scope проверяется для каждой страницы |


- Пользовательские API используют префикс `/api/v1`, внутренние прикладные API — `/internal/api/v1`; внутренние endpoints не публикуются через Caddy.
- Для команд, требующих защиты от повторного эффекта, проверяются Idempotency-Key: одинаковый ключ/тело возвращает исходные HTTP-статус и тело ответа, одинаковый ключ/другое тело даёт 409, параллельные повторы создают не более одного бизнес-эффекта.
- Service identity и Actor Context проверяются раздельно. Actor Context не заменяет permission и организационный scope.
- HTTP-ошибки проверяются по общей семантике 400/401/403/404/409/500/503. 422/429 не считаются обязательными до отдельного решения.
- В прототипе Document Registry, Counterparty, Access Management, Workspace, `listAvailableChats` и `listMyNotifications` возвращают полные разрешённые коллекции без пагинации. `listChatMessages` использует cursor/nextCursor; размер страницы не настраивается клиентом, доступ повторно проверяется для каждой страницы. Другие операции не вводят cursor/offset/page/limit. Это набор явных контрактов прототипа, а не общий формат пагинации.

## 9. Фактические результаты автоматической проверки

- **19.12.2026 — успешно:** GitHub Actions `Technical contract validation`, run `50394861237`, commit `580c717a4afb2dee75f9ad1a0a1dd0c6ddea141b`. 
- Все 12 OpenAPI 3.1 drafts прошли проверку спецификации, включая разрешение локальных ссылок.
- Все 40 JSON Schema прошли проверку метасхемой Draft 2020-12.
- Проверено 103 значения `operationId`; дубликатов не обнаружено. Набор полностью совпадает с 06.34 API inventory: отсутствующих и лишних operationId нет. Это соответствие проверяется автоматически как API-V07.
- Каталог событий автоматически сверяется со схемами: 41 eventType (38 межсервисных, 3 внутренних), 39 payload-схем и 1 общий envelope; все межсервисные события покрыты, два события без отдельной схемы явно классифицированы как внутренние.
- Все 18 SQL-файлов из каталога `sql` прошли синтаксический разбор PostgreSQL parser `pglast`. В ходе проверки исправлено некорректное dollar quoting двух PL/pgSQL-функций Communication DDL.
- Все 12 активных сервисных DDL drafts успешно выполнены на PostgreSQL 18.7: для каждого сервиса создана отдельная тестовая БД, применён `shared-infrastructure-v1.0.2.sql`, затем доменный DDL соответствующего сервиса. После применения проверено наличие всех ожидаемых предметных таблиц и четырёх инфраструктурных таблиц Outbox/OutboxDelivery/Inbox/Idempotency в каждой БД. Устаревшие объединённые drafts и upgrade scripts в этот прогон не включались. Результат: GitHub Actions `Technical contract validation`, run `50393899792`, commit `3c91b2ca28b413eb07c9cb746750ae865c2b6cc5`.
- **19.12.2026 — успешно:** GitHub Actions `Markdown links`, run `50394861179`, commit `580c717a4afb2dee75f9ad1a0a1dd0c6ddea141b`; проверено 2 501 Markdown-ссылок, ошибок нет.
- **19.12.2026 — повторно успешно:** GitHub Actions `Technical contract validation`, run `50397597693`, commit `7d312c4d160d994f8adb697c45174f46ce506ad4`: 12 OpenAPI 3.1, 40 JSON Schema Draft 2020-12, 102 уникальных operationId с полным совпадением инвентаризации; 18 SQL-файлов прошли pglast; все 12 сервисных DDL выполнены на PostgreSQL 18.7 с shared infrastructure v1.0.2.
- **19.12.2026 — успешно:** GitHub Actions `Markdown links`, run `50397597613`, commit `7d312c4d160d994f8adb697c45174f46ce506ad4`: 2 501 ссылка, 951 уникальная, 2 184 успешные, 317 исключены настройкой, 0 ошибок.
- **Отдельно не проверено:** EF Core Migration Bundles и upgrade path существующих БД, seed data, предметные проверки ограничений/триггеров, соответствие payload реальным примерам событий, producer/consumer compatibility, интеграционные/E2E, нагрузочные и отказные испытания.

## 10. Что не подтверждено настоящим документом

- OpenAPI 3.1 validation пройдена; отдельные style/lint правила и стендовые producer/consumer испытания не выполнены. В каталоге 06.25 — 38 межсервисных событий и 3 внутренних; все 38 межсервисных событий имеют отдельные payload-схемы, использующие общий `$defs.envelope` через `allOf`. Проверка экземпляров payload и producer/consumer compatibility не выполнена.
- Все 12 активных сервисных DDL успешно выполнены на чистых PostgreSQL 18.7 БД с shared infrastructure v1.0.2. EF Core Migration Bundles, upgrade path и фактические runtime/permission проверки не выполнены.
- Не создавались и не запускались EF Core Migration Bundles.
- Не выполнялись contract, integration, load или Playwright tests.
- API-V08 определяет проверку согласованности list operations, фильтров, scope и cursor history; исполняемые контрактные тесты этих сценариев ещё не запускались.
- Не проверялись реальные права Keycloak и PostgreSQL.
- Базовая матрица permission трёх системных ролей согласована и зафиксирована в 06.27; фактическая конфигурация Keycloak проверяется отдельно.
- Создание организациями собственных ролей и индивидуальное назначение permissions не входит в Этап 0; архитектурное расширение на последующих этапах не считается реализованным.
- Q-003 и Q-010 закрыты минимальными решениями для прототипа в 06.28; S08-Q02–Q04 закрыты: DocumentCard использует nullable document_type/status без каталогов и статусной машины; списки Document Registry возвращаются без пагинации; AuditEvent mapping определён. Унификация пагинации отложена на последующий этап. Фиксированный маршрут Workflow определён в 06.19/06.29 и проверяется EVT-V23–EVT-V27.


## Уточнение F-03 / ADR-146 (2026-12-19)

На этапе 0 все операции регистрации юридических реквизитов направляются в БД Document Registry организации-владельца договора: Исполнителя для хозяйственного договора, Владельца платформы для присоединения. Владелец и обе стороны определяются сервером через подтверждённый registration-reference, права и действующее основание доступа проверяются до маршрутизации. Организация-регистратор сохраняется для аудита, но не входит в юридический ключ. Глобальный реестр не создаётся; межтенантный поиск, объединение и переход владения относятся к этапу 3. Полный ключ (Заказчик, Исполнитель, вид, юридическая дата, номер либо каноническое «б/н») закрепляется за одним договорным объектом. При совпадении ключа и объекта возвращается существующая запись без нового юридического объекта; при совпадении ключа и другом объекте — 409 EXTERNAL_NUMBER_CONFLICT. Проверка и запись атомарны; конкурентный конфликт разрешается чтением победившей записи. Доступ к существующей записи проверяется повторно; чужие реквизиты не раскрываются. Повтор с тем же Idempotency-Key и телом возвращает исходный результат; новый ключ для того же юридического ключа и объекта возвращает существующий результат (200).

## A-01. Идентичность договорной стороны

Собственная организация использует organization_id; сторона-контрагент в контуре владельца — неизменяемый counterparty_id и nullable organization_id. Договор хозяйственный или присоединения регистрируется до глобальной идентификации противоположной стороны. Текущий глобальный ID разрешается по подтверждённой связи Counterparty, а не по историческому ID создания; снимки, договорные ID и юридический ключ сохраняются. Ручное сопоставление независимо от ClientGrant, не создаёт доступ. ACTIVE Grant после проверки основания, готовности и ACK — единственный признак действующего клиентского доступа. Отзыв не удаляет связь. Сбой проверки блокирует операцию; повтор использует ранее зарегистрированные договор, карточку, Organization и тенант.

## A-02. Подписанное основание участия

Договор присоединения зарегистрирован (REGISTERED), факт внешнего подписания зафиксирован (signed_at заполнен), внутренний номер непустой, фактическая юридическая conclusion_date заполнена, effective_date наступила в бизнес-часовой зоне платформы, договор не прекращён. Для активации: подтверждённое вступление в силу этого договора, подтверждённая глобальная идентичность и связь локальной карточки (A-01), TenantReady, полномочие Владельца и ACK Independent Audit по ADR-132. До подтверждения подписания и вступления в силу не создаётся новая глобальная запись или тенант по этому основанию (другие основания FR-001/021 сохраняются). До ACTIVE Participation не расширяются функции Пользователя и тип CLIENT не изменяется; подтверждение готовности тенанта само по себе не является активацией участия. При финализации после ACK условия проверяются повторно (FR-020).

## A-03. Дата заключения и согласуемый состав

Юридическая дата заключения (conclusion_date, DATE) может отсутствовать при регистрации проекта; уполномоченный сотрудник организации-владельца вправе указать, уточнить или очистить её в DRAFT, ON_APPROVAL и APPROVED. Она не входит в согласуемый состав; изменение увеличивает contract_version с записью истории, но не approval_revision и не сбрасывает решения. При SIGNED обязательны непустой внутренний номер и conclusion_date, после SIGNED они неизменяемы. signed_at (TIMESTAMPTZ, UTC) формируется сервером при фиксации факта внешнего подписания: это не юридическая дата и не реальное время подписания сторонами. Фиксация SIGNED требует проверки итоговой даты до записи статуса, снимков и Outbox; отсутствие даты отклоняется. Для договора присоединения та же семантика distinct conclusion_date/signed_at; правила активации A-02 не меняются.

**A-04.** На этапе 0 только фиксированный двусторонний CONTRACT_PARTY_APPROVAL_V1 (две независимые стороны, встроенные последовательные и параллельные шаги). Настраиваемые маршруты, конструктор договорных БП, произвольные ветвления, многоуровневое согласование, делегирование, сроки, эскалации и расширенная аналитика договорных БП — этап 1. Только NEW запускает Workflow. При подтверждённом отказе Contract возвращается в DRAFT, повышает approval_revision; старый экземпляр и задачи закрыты, история сохранена; повторный запуск новой ревизии использует то же определение. Запоздалые результаты старой ревизии не меняют договор.

**A-04.** Сценарий создания (creation_mode) назначается сервером неизменяемо: NEW (новый договор) либо CONCLUDED (ранее заключённый вне платформы). Обе команды создают только DRAFT. Единая команда markContractSigned с contract.mark_signed и scope владельца допускает DRAFT → SIGNED только для CONCLUDED, APPROVED → SIGNED только для NEW. При наличии предварительно указанных внешних номеров обязательны атомарная проверка и резервирование всех юридических ключей в авторитетной БД Document Registry до SIGNED; при конфликте или недоступности до подтверждения резервирования исходное состояние сохраняется. Отсутствие номера допустимо, явное «б/н» входит в ключ. Предварительный список proposedExternalNumbers (proposed_external_numbers JSONB: externalNumber, source, externalNumberDate) изменяется владельцем с contract.update + document.register до SIGNED; при создании contract.create + document.register. После согласования изменение предварительных номеров/даты/внутреннего номера не сбрасывает решения. Фиксация выполняется владельцем с contract.mark_signed (и document.register при наличии списка). Авторитетный резерв принадлежит Document Registry; Contract хранит долговечную операцию фиксации; прямого межбазового доступа нет.

### A-05. Проверки применимости registration-reference и доступа

- Contract registration-reference принимает только SIGNED/COMPLETED при signed_at и conclusion_date; DRAFT, ON_APPROVAL, APPROVED и CANCELLED отклоняет 409.
- Accession registration-reference принимает REGISTERED/TERMINATED только при signed_at и conclusion_date; без подтверждения подписания отклоняет 409. TERMINATED остаётся историческим состоянием и не реактивирует Participation/Tenant.
- Document Registry перед регистрацией и чтением проверяет актуальный reference; проверка статуса не заменяет permission, сторону, scope, ClientGrant и Operation Permit.
- После отзыва ClientGrant повторно полученный или replay-ответ не должен раскрывать историю; межорганизационная выдача прекращается по ADR-131/132.
- Проверяется изоляция source/external_number_date каждой стороны, а также коды 403/404/409/503 по общей политике сокрытия объектов и ошибок.
- Матрица и регрессия: A05-CON-01–02, A05-ACC-01–03, A05-ACL-01–03, A05-DOC-01–04 в 06.24.

### A-06. Проверки выдачи ClientGrant до и после ACK

- При grantClientAccess до ACK ожидается 202 и PENDING_AUDIT; ACTIVE, permit и доступ к хозяйственным данным запрещены.
- Недоступность Independent Audit не превращает Outbox/delivery в ACK и не завершает выдачу; событие сохраняется и повторяется.
- После восстановления Audit Service и повторного подтверждения обязательных условий FR-026 исходный Grant становится ACTIVE ровно один раз; создаются один аудиторский факт и одно событие access.client-granted.v1.
- Проверить ACM-A06-08: утрата достоверности факта заключения договора, участия/полномочий Исполнителя или готовности тенанта до активации, недоступность проверки и поздний/повторный ACK не открывают доступ. Конкурентная утрата основания не должна позволять активацию по устаревшему результату проверки.
- Конкурентные команды одной пары и повторы с тем же/разными Idempotency-Key не создают второй Grant или аудиторский факт.
- Counterparty ClientFlag является проекцией: true только для ACTIVE; PENDING_AUDIT/REVOKING/REVOKED не авторизуют операции.
- До ACTIVE проверить отказ прямых ссылок, реестров, поиска, чатов и уведомлений; проверить видимое пользователю состояние незавершённого подключения.

**Z-02:** перед реализацией детализировать и проверить машинные API, физические модели, события/аудиторские payload, разрешения и настройки новых приглашений по [06.36](36-client-onboarding-invitations.md). TEN-Z02-01–08 обязательны, результаты «не выполнялись». Не считать прежнюю инвентаризацию operationId доказательством покрытия новых операций. Этап 2 — четыре сценария смены/восстановления администрирования.

## Z-02 B08 — дополнительная область проверки
[Инвентаризация и проектные схемы](z02-b08-machine-contracts.md). L1–L10 применяются к новым контрактам отдельно от прежней baseline validation. B08-T01–15 NOT RUN. Новые operationId/eventType не включены в нормативные каталоги.

**AP-01 / EA-01–EA-14:** проверить конкурентную активацию и ограничение в авторитетной границе, запрет позднего ACK после отмены, неизвестный commit и повтор без дублей, выдачу по достоверному COMPLETED, отказ при недостоверном факте, разделение Setup Readiness и Runtime Availability, недействительную сессию и запрет восстановления утраченного допуска. Сценарии не выполнены.
