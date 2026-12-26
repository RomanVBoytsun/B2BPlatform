# 06.22. Матрица межсервисных контрактов

## Взаимодействия и владельцы

| Источник | Получатель | Назначение | Контракт | FR/ADR |
|---|---|---|---|---|
| Participation & Accession | Organization | Найти/подтвердить global identity | HTTPS API | FR-001–004, 018 |
| Participation & Accession | Tenant Lifecycle | Запросить создание/получить подтверждение готовности; изменение типа и состояния остаётся у Tenant Lifecycle | HTTPS command + result | FR-020–023 |
| Document Registry | Participation & Accession | Проверить договор присоединения и получить обе стороны перед регистрацией/чтением внешнего юридического номера | Закрытый HTTPS GET `getAccessionRegistrationReference`; возвращает ownerOrganizationId и joiningOrganizationId; service identity + Actor Context по API-012 при пользовательской инициативе | FR-049 |

| Participation & Accession | Document Registry | Зарегистрировать/прочитать внешний юридический номер договора присоединения от имени стороны, определённой Actor Context; уникальность по составному юридическому ключу FR-049: Заказчик + Исполнитель + вид договора + юридическая дата + внешний номер либо канонический признак «б/н»; организация-регистратор в ключ не входит | HTTPS API; service identity + проверенный Actor Context | FR-049 |
| Participation & Accession | Access Management | При прекращении ACTIVE периода инициировать отзыв выданных ClientGrant; PENDING не отзывает права другого периода, полученные grants сохраняются | Авторитетное закрытие допуска до TERMINATED; Outbox event participation.terminated.v1 → обработка Access Management | FR-019, FR-027, ADR-131 |
| Tenant Lifecycle | Provisioner | Создать БД/роли/размещение | Закрытый внутренний API | ADR-127, PR |
| Tenant Lifecycle | Workforce | Проверить принадлежность и действительность первого администратора | HTTPS API | FR-022 |
| Tenant Lifecycle | Access Management | Назначить фиксированную роль «Администратор» первому сотруднику после подтверждения Workforce | HTTPS command + result | FR-022, FR-015 |
| Workforce | Keycloak | Создать/связать/блокировать внешнюю учётную запись в разрешённом объёме | Admin API / OIDC | FR-009–012, 016–017 |
| Workforce | Access Management | Передать факт начала/прекращения Employment для управления правами по соответствующему кадровому основанию | Outbox event workforce.employment-started.v1 / workforce.employment-ended.v1 | FR-007, FR-014, FR-016 |
| Workforce | Access Management | Получить read-only проекцию назначенных ролей для карточки User | HTTPS internal API | FR-008, FR-013, FR-015 |
| Workforce | Access Management | Передать состояние Account для применения политики доступа; Workforce не изменяет RoleAssignment | Outbox event workforce.account-state-changed.v1 | FR-010, FR-016 |
| Backend services | Access Management | Проверить разрешение и получить operation permit | HTTPS internal API | FR-013–016, 026–028, ADR-131 |
| Access Management | Independent Audit | Критическое событие доступа | Outbox → internal API | FR-030, ADR-132 |
| Access Management | Workforce | Проверить User, действующее Employment и организационную принадлежность для назначения роли | HTTPS internal API | FR-008–016 |
| Counterparty | Organization | Читать глобальные реквизиты и подтвердить ссылку | HTTPS API | FR-002–004, 033–034 |
| Counterparty | Contract | Получить разрешённые сведения договоров, связанных с локальной карточкой | HTTPS API; Contract остаётся владельцем договора | FR-033, FR-043–046 |
| Counterparty | Document Registry | Получить разрешённые сведения связанных карточек документов | HTTPS API; Document Registry остаётся владельцем карточки | FR-033, FR-047–049 |
| Access Management | Counterparty | Передать события выдачи, начала отзыва и окончательного отзыва ClientGrant для read-only проекции | Outbox events access.client-granted.v1 / access.client-revoking.v1 / access.client-revoked.v1 | FR-026–027, ADR-029/131/132 |
| Contract | Workflow & Approval | Запустить процесс и получить итог | Command + result event | FR-046, 050–051 |
| Workflow & Approval | Workspace | Создать/обновить/закрыть задачи | Outbox event | FR-040, 052–055 |
| Workflow & Approval | Independent Audit | Передать обязательный аудиторский факт итогового решения | Outbox → `acceptAuditEvent`; синхронный ACK после устойчивой фиксации | FR-030, FR-046, FR-050–051, ADR-132 |
| Workflow & Approval | Contract | Передать итог независимых маршрутов обеих сторон только после ACK Independent Audit | Internal HTTPS command `applyApprovalResult` с approvalRevision; Contract повторно проверяет ревизию и меняет статус в собственной БД | FR-046, 050–051, ADR-132 |
| Contract | Document Registry | `registerDocumentForContract`: создать DocumentCard с Idempotency-Key, получить document_id; затем сохранить ContractDocumentReference в собственной БД | HTTPS API с bearer/service identity и Actor Context по API-012; две локальные транзакции, безопасный повтор | FR-047 |
| Document Registry | Contract | Проверить договор организации перевозок и получить обе стороны перед регистрацией/чтением внешнего юридического номера | Закрытый HTTPS GET `getContractRegistrationReference`; возвращает customerOrganizationId и executorOrganizationId; service identity + Actor Context по API-012 при пользовательской инициативе | FR-044, FR-049 |
| Contract | Document Registry | Зарегистрировать/получить список внешних юридических номеров договора организации перевозок от имени стороны, определённой Actor Context; уникальность по составному юридическому ключу FR-049: Заказчик + Исполнитель + вид договора + юридическая дата + внешний номер либо канонический признак «б/н»; организация-регистратор в ключ не входит | HTTPS API; service identity + проверенный Actor Context | FR-044, FR-049 |
| Contract | Workforce | Проверить Employee и его принадлежность соответствующей стороне при назначении ответственного | HTTPS internal API | FR-044/W141, FR-007 |
| Business services | Communication | События для уведомлений; маршрутизация W190/W191/W195 по [06.12](12-notification-event-catalog.md) | Outbox events | FR-058–061 |
| Access Management | Tenant Lifecycle | Факты предоставления и окончательного отзыва ClientGrant для повторной оценки оснований | Outbox events access.client-granted.v1 / access.client-revoked.v1 | FR-020–023, 026–027 |
| Communication | Access Management | Проверить актуальность доступа к чату/уведомлению | HTTPS internal API | FR-027, 057, 060 |
| All services | Independent Audit | Только значимые действия пяти категорий ADR-069; не каждое доменное событие автоматически аудируется | Локальный Outbox → `acceptAuditEvent`; категория берётся из закрытого enum ADR-069 | FR-030, ADR-069, ADR-128/129/132 |

## Обязательные свойства

Workflow запускает и возвращает результаты по approvalRevision, не contractVersion. Перед окончательным результатом Workflow получает устойчивый ACK Independent Audit по ADR-132. До ACK Contract остаётся ON_APPROVAL. После ACK Contract применяет итог только своей текущей ревизии; события и локальные FK обеспечивают идентичность экземпляра. `approval.route-completed.v1` передаёт routeState COMPLETED или REJECTED согласно модели ProcessRoute.

1. Producer владеет семантикой события и версией схемы.
2. Consumer не изменяет данные producer напрямую.
3. Синхронная команда применяется только там, где нужен немедленный результат; длительные операции имеют operation ID и состояние.
4. Событие публикуется после фиксации локальной транзакции через Outbox.
5. Consumer дедуплицирует event_id и фиксирует Inbox вместе с локальным эффектом.
6. Порядок событий определяется aggregate/entity ID и sequence/version; запоздалое событие не перезаписывает более новое состояние.
7. Таймаут не доказывает неуспех команды; результат запрашивается по operation ID.
8. Access Management — авторитетный владелец ClientGrant и permit.
9. Contract — владелец статуса договора; Workflow — владелец процесса/шагов; Workspace — только проекция задач.
10. Communication проверяет доступ на чтение/отправку, а не доверяет факту доставки уведомления.


### Завершение согласования и аудиторское подтверждение

Workflow фиксирует завершение независимых маршрутов обеих сторон и формирует обязательный аудиторский факт. До устойчивого ACK от `acceptAuditEvent` окончательный результат не передаётся Contract. После ACK Workflow вызывает `applyApprovalResult` с `approvalRevision`; Contract проверяет актуальную ревизию и самостоятельно меняет статус. Повторная доставка и ACK идемпотентны. При недоступности Independent Audit договор остаётся ON_APPROVAL.

### Прекращение участия организации

Participation & Accession сначала обеспечивает авторитетное закрытие допуска конкретного периода, затем фиксирует прекращение договора и периода участия и публикует participation.terminated.v1 с previousState. При прекращении ACTIVE Access Management отзывает выданные этой организацией ClientGrant, сохраняя полученные ею grants. Прекращение PENDING не отзывает действующие права другого периода. Tenant Lifecycle независимо оценивает оставшиеся клиентские основания и определяет тип/состояние тенанта. Participation не изменяет ClientGrant или Tenant напрямую. Событие означает факт прекращения участия, но не подтверждение завершения downstream-операций; результаты обрабатываются и подтверждаются владельцами соответствующих данных.


### Access Management: назначение ролей, ClientGrant и permit

- Workforce подтверждает User и кадровое основание; Access Management самостоятельно принимает решение о RoleAssignment. Роли и permissions не назначаются Workforce.
- Access Management проверяет договорное основание через Contract, готовность тенанта Клиента через Tenant Lifecycle и глобальные идентичности через Organization до создания ClientGrant.
- Для критических операций выдачи/отзыва и изменения полномочий Access Management ожидает Audit acknowledgement в случаях, определённых ADR-132. До подтверждения выдача не становится ACTIVE; при отзыве новые права/permit блокируются в безопасной последовательности.
- При отзыве Grant Access Management сериализует acquire/release по access_version и operation_id. Сервис-владелец защищённой операции подтверждает её результат; TTL не является доказательством завершения.
- После подтверждённого завершения Access Management публикует доменные события; Counterparty обновляет отображаемый признак «Клиент», но Access Management остаётся единственным владельцем Grant.
- В Этапе 0 используются только системные роли. Создание организационных ролей и индивидуальное назначение permissions — перспектива последующих этапов, не часть текущего контракта.


### Counterparty: локальные карточки и ClientGrant projection

- Counterparty проверяет существование глобальной Organization синхронным HTTPS-вызовом Organization Service. Успешное чтение подтверждает зарегистрированную идентичность, поскольку Organization создаётся только после ручного решения FR-003.
- Связи с Contract и Document Registry хранят только внешние ID; статусы и содержимое остаются у сервисов-владельцев.
- Access Management публикует ClientGrant lifecycle events. Counterparty обновляет единственную read-only проекцию с grant_id/access_version/aggregate_version/source_event_id, сверяет версии внутри одного Grant, при смене Grant использует getGrantByPair согласно 06.S06.
- clientFlag не является разрешением. Для каждой защищённой операции вызывающий сервис проверяет актуальный ClientGrant через Access Management.
- Локальная карточка и её сведения не объединяются с карточками других Исполнителей, даже если они связаны с одной Organization.


### Contract Service: владение договором и межсервисные границы

- Contract Service принимает и хранит вручную введённый внутренний номер текущей организации; Document Registry не участвует в его обработке.
- Contract проверяет назначаемого ответственного через Workforce. Workforce подтверждает Employee, принадлежность организации и действующее кадровое основание.
- Workflow владеет маршрутами и шагами, но не меняет Contract DB. Он передаёт итог обеих сторон; Contract самостоятельно применяет результат и меняет статус.
- Contract связывает существующую Document Card через Document Registry; связь не создаёт карточку и не расширяет права.
- Contract публикует события только после локальной фиксации состояния через Outbox. Завершение договора не меняет ClientGrant.

## A-01. Идентичность договорной стороны

Собственная организация использует organization_id; сторона-контрагент в контуре владельца — неизменяемый counterparty_id и nullable organization_id. Договор хозяйственный или присоединения регистрируется до глобальной идентификации противоположной стороны. Текущий глобальный ID разрешается по подтверждённой связи Counterparty, а не по историческому ID создания; снимки, договорные ID и юридический ключ сохраняются. Ручное сопоставление независимо от ClientGrant, не создаёт доступ. ACTIVE Grant после проверки основания, готовности и ACK — единственный признак действующего клиентского доступа. Отзыв не удаляет связь. Сбой проверки блокирует операцию; повтор использует ранее зарегистрированные договор, карточку, Organization и тенант.

| Потребитель | Источник | A-01 — проверка |
|---|---|---|
| Contract / Participation | Counterparty | owner + local ID; текущая nullable глобальная связь и юридические реквизиты; отказ при чужой карточке |
| Organization | Contract / Participation | проверка договорного основания по ID без требования глобальной записи; ручное решение |
| Access Management | Contract | SIGNED основание и актуальная подтверждённая связь локальной карточки с clientOrganizationId |
| Document Registry | Contract / Participation | устойчивый customerRegistrationKey и текущая nullable глобальная сторона |

## A-02. Подписанное основание участия

Договор присоединения зарегистрирован (REGISTERED), факт внешнего подписания зафиксирован (signed_at заполнен), внутренний номер непустой, фактическая юридическая conclusion_date заполнена, effective_date наступила в бизнес-часовой зоне платформы, договор не прекращён. Для активации: подтверждённое вступление в силу этого договора, подтверждённая глобальная идентичность и связь локальной карточки (A-01), TenantReady, полномочие Владельца и ACK Independent Audit по ADR-132. До подтверждения подписания и вступления в силу не создаётся новая глобальная запись или тенант по этому основанию (другие основания FR-001/021 сохраняются). До авторитетного открытия допуска после ACTIVE Participation не расширяются функции Пользователя и тип CLIENT не изменяется; целевой тип подготавливается до ACTIVE, подтверждение готовности тенанта само по себе не является активацией участия. При финализации после ACK условия проверяются повторно (FR-020).

## A-03. Окончательная юридическая дата

Для юридического ключа внешнего номера используется окончательная conclusion_date из авторитетного договорного объекта: для хозяйственного договора при резервировании перед SIGNED и при окончательной регистрации в SIGNED/COMPLETED, для присоединения после фиксации signed_at при REGISTERED/прекращении подписанного договора согласно существующим правилам. До фиксации подписания изменяемая дата не является основанием окончательной регистрации внешнего юридического номера; при markContractSigned фиксируемая дата используется для резервирования по A-04. Нельзя создавать юридическую идентичность по редактируемой дате проекта. Подтверждённый registration-reference возвращает 409 до SIGNED/COMPLETED (или до signed_at присоединения). Никакой отдельный ввод подписанного времени или правка даты в Document Registry не допускается.

**A-04.** Сценарий создания (creation_mode) назначается сервером неизменяемо: NEW (новый договор) либо CONCLUDED (ранее заключённый вне платформы). Обе команды создают только DRAFT. Единая команда markContractSigned с contract.mark_signed и scope владельца допускает DRAFT → SIGNED только для CONCLUDED, APPROVED → SIGNED только для NEW. При наличии предварительно указанных внешних номеров обязательны атомарная проверка и резервирование всех юридических ключей в авторитетной БД Document Registry до SIGNED; при конфликте или недоступности до подтверждения резервирования исходное состояние сохраняется. Отсутствие номера допустимо, явное «б/н» входит в ключ. Предварительный список proposedExternalNumbers (proposed_external_numbers JSONB: externalNumber, source, externalNumberDate) изменяется владельцем с contract.update + document.register до SIGNED; при создании contract.create + document.register. После согласования изменение предварительных номеров/даты/внутреннего номера не сбрасывает решения. Фиксация выполняется владельцем с contract.mark_signed (и document.register при наличии списка). Авторитетный резерв принадлежит Document Registry; Contract хранит долговечную операцию фиксации; прямого межбазового доступа нет.

| Producer → Consumer | Операция | Явная гарантия |
|---|---|---|
| Contract → Document Registry | reserveContractLegalNumbers | Один атомарный набор до SIGNED, конфликт любого ключа отклоняет весь набор; owner scope |
| Contract → Document Registry | settleContractLegalNumbers | Долговечный COMMITTED/ABORTED, повтор до ACK, tombstone при раннем abort |

**A-06 — ClientGrant issuance:** Access Management атомарно фиксирует PENDING_AUDIT и Outbox обязательного аудиторского события. До ACK Independent Audit Grant не предоставляет permit; только после ACK и авторитетного решения Eligibility Authority по EA-01–EA-14 Access Management переводит его в ACTIVE и публикует access.client-granted.v1 для Counterparty. Counterparty обновляет отображаемую проекцию, где clientFlag=true только для ACTIVE. Повтор/конкуренция не создают второй Grant или аудиторский факт; авторизация всегда проверяется в Access Management.

**Z-02:** предварительное подключение по FR-022/026 координирует Tenant Lifecycle, Counterparty хранит локального кандидата, Workforce подтверждает email и Account/Employment в целевой организации, Access Management проверяет единственное назначение и ACK, Independent Audit получает обязательные факты. Никакого доступа Исполнителя/Владельца к чужой БД; новые точные API и DTO детализируются по [06.36](36-client-onboarding-invitations.md).

**AP-01 — контракт бизнес-ограничений:** Contract, Participation, Workforce, владельцы идентичности и Tenant Lifecycle перед управляемой утратой обязательного основания закрывают соответствующий допуск в Eligibility Authority либо выполняют переход атомарно с ним. Ответ подтверждает устойчивое ограничение; неизвестный исход требует сверки. Расширение допуска требует обязательных проверок и ACK. Имена API и схемы сообщений не утверждаются этим описанием; реализация и проверка OPEN.
