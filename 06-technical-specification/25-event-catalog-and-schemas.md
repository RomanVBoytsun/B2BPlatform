# 06.25. Каталог межсервисных событий и схемы сообщений

- **Статус:** каталог содержит 39 межсервисных событий и 3 внутренних; для всех 39 межсервисных событий предусмотрены отдельные payload-схемы. Совместимость producer/consumer и интеграционные испытания проверяются отдельно по 06.34.
- **Формат:** JSON, JSON Schema Draft 2020-12.
- **Доставка:** Outbox/Inbox, at-least-once.
- **Важно:** приведённые имена — предлагаемые технические имена событий, не утверждённые публичные контракты. Смысл событий следует из FR/ADR; payload ограничен минимальным техническим и бизнес-контекстом.

## 1. Общий envelope

Каждое событие содержит:

| Поле | Тип | Обязательность | Правило |
|---|---|---|---|
| eventId | UUID | Да | Уникален для события, сохраняется при повторной доставке |
| eventType | string | Да | Имя события из каталога |
| schemaVersion | integer | Да | В схеме конкретного события v1 — строго 1; общий envelope допускает положительную версию |
| occurredAt | date-time | Да | UTC, ISO 8601 |
| producerService | string | Да | Код сервиса-источника |
| aggregateType | string | Да | Тип предметного агрегата |
| aggregateId | UUID | Да | ID агрегата у владельца |
| aggregateVersion | положительное целое число | Да | Монотонная версия изменения агрегата; для Contract равна `contract_version`, для AccessionAgreement — `version`, зафиксированным в той же транзакции, что и Outbox |
| operationId | UUID | Да | Идентификатор бизнес-операции |
| correlationId | UUID | Да | Сквозная корреляция |
| causationId | UUID/null | Нет | ID команды/события-причины |
| organizationId | UUID/null | По scope | Контекст организации, если применимо |
| tenantId | UUID/null | По scope | Контекст тенанта, если применимо |
| payload | object | Да | Только поля конкретного события |

Событие не содержит access token, пароли, секреты, connection strings, содержимое сообщений чата, избыточные персональные данные или целые карточки объектов.

## 2. Каталог событий

| Event type | Producer | Consumer | Назначение |
|---|---|---|---|
| organization.identity-registered.v1 | Organization | Participation, Tenant Lifecycle, Counterparty | Создана глобальная идентичность |
| organization.details-changed.v1 | Organization | Counterparty | Изменены разрешённые глобальные сведения |
| organization.identity-match-confirmed.v1 | Organization | Counterparty | Подтверждено сопоставление |
| organization.verification-recorded.v1 | Organization | Participation | Зафиксирована первичная проверка |
| accession.agreement-registered.v1 | Participation | Tenant Lifecycle | Зарегистрировано основание присоединения |
| accession.agreement-signed.v1 | Participation | Independent Audit | Зафиксирован факт внешнего подписания договора присоединения; состояние остаётся REGISTERED; signedAt — системное время фиксации, без регистрации способа/доказательств подписания; payload содержит итоговый internalNumber |
| participation.activated.v1 | Participation | Tenant Lifecycle, Access Management, Communication | Участие Пользователя активировано |
| participation.terminated.v1 | Participation | Tenant Lifecycle, Access Management, Communication | Участие Пользователя прекращено |
| tenant.created.v1 | Tenant Lifecycle | Tenant Lifecycle (внутреннее) | Создана запись Tenant в CREATING; не означает готовность |
| tenant.provisioning-started.v1 | Tenant Lifecycle | Internal Provisioner | Запущено provisioning |
| tenant.ready.v1 | Tenant Lifecycle | Participation, Workforce | Первоначальная настройка READY, lifecycle CREATING; не открывает доступ |
| tenant.type-changed.v1 | Tenant Lifecycle | Access Management, Workspace, Communication | Изменён тип тенанта |
| tenant.state-changed.v1 | Tenant Lifecycle | Access Management, Workspace, Communication | Изменено состояние тенанта |
| workforce.employee-changed.v1 | Workforce | Workspace | Создана или изменена кадровая карточка сотрудника |
| workforce.employment-started.v1 | Workforce | Access Management | Начат период трудовой принадлежности |
| workforce.employment-ended.v1 | Workforce | Access Management | Прекращён конкретный период трудовой принадлежности |
| workforce.user-created.v1 | Workforce | Access Management, Independent Audit, Communication | Создан внутренний User |
| workforce.account-state-changed.v1 | Workforce | Access Management, Keycloak adapter, Independent Audit, Communication | Подтверждено изменение состояния внешней Account в Keycloak |
| workforce.affiliation-changed.v1 | Workforce | Access Management, Independent Audit | Подтверждена или прекращена конкретная системная принадлежность |
| access.role-assigned.v1 | Access Management | Workspace, Audit, Communication | Назначена роль |
| access.role-revoked.v1 | Access Management | Workspace, Audit, Communication | Отозвана роль |
| access.client-granted.v1 | Access Management | Counterparty, Communication, Audit, Tenant Lifecycle | Предоставлен доступ пары |
| access.client-revoking.v1 | Access Management | Counterparty, Communication, Audit | Начат отзыв |
| access.client-revoked.v1 | Access Management | Counterparty, Communication, Audit, Tenant Lifecycle | Доступ отозван |
| counterparty.created.v1 | Counterparty | Workspace | Payload-схема есть | counterparty-created-v1.schema.json |
| counterparty.updated.v1 | Counterparty | Workspace | Payload-схема есть | counterparty-updated-v1.schema.json |
| counterparty.organization-linked.v1 | Counterparty | Workspace | Payload-схема есть | counterparty-organization-linked-v1.schema.json |
| contract.created.v1 | Contract | Communication, Audit | Payload-схема есть | contract-created-v1.schema.json |
| contract.signed.v1 | Contract | Counterparty, Communication, Audit | Зафиксирован переход договора в SIGNED после подтверждения внешнего подписания; signedAt — системное время перехода, без регистрации способа/доказательств подписания; payload содержит итоговый internalNumber владельца |
| contract.completed.v1 | Contract | Counterparty, Communication, Audit | Payload-схема есть | contract-completed-v1.schema.json |
| contract.cancelled.v1 | Contract | Workflow, Counterparty, Communication, Audit | Payload-схема есть | contract-cancelled-v1.schema.json |
| contract.document-linked.v1 | Contract | Counterparty | Payload-схема есть | contract-document-linked-v1.schema.json |
| contract.document-unlinked.v1 | Contract | Counterparty | Payload-схема есть | contract-document-unlinked-v1.schema.json |
| contract.submitted-for-approval.v1 | Contract | Workflow, Communication, Audit | Payload-схема есть | contract-submitted-for-approval-v1.schema.json |
| approval.task-created.v1 | Workflow | Workspace, Communication | Назначена задача |
| approval.decision-recorded.v1 | Workflow | Contract, Workspace, Communication, Audit | Зафиксировано решение шага |
| approval.route-completed.v1 | Workflow | Contract, Workspace, Communication, Audit | Payload-схема есть | approval-route-completed-v1.schema.json |
| contract.status-changed.v1 | Contract | Counterparty, Communication, Audit | Изменён статус договора |
| document.registered.v1 | Document Registry | Independent Audit | Зарегистрирована карточка; аудиторский факт принимается асинхронно по ADR-132 |
| chat.message-created.v1 | Communication | Communication Notification module | Создано сообщение |
| notification.created.v1 | Communication | Workspace/UI delivery | Создано персональное уведомление |
| notification.delivered.v1 | Communication | Communication | Уведомление доступно адресату |


Состав каталога сверяется с FR/ADR; подтверждение приёма Independent Audit выполняется синхронным ответом API acceptAuditEvent по ADR-132 и не является отдельным доменным событием. Communication использует правила соответствия W190–W197 в [06.12](12-notification-event-catalog.md); техническое событие не обязательно является пользовательским уведомлением.

## 2.6. Семантика событий Contract

События contract.submitted-for-approval.v1, approval.task-created.v1, approval.decision-recorded.v1 и approval.route-completed.v1 несут положительную integer approvalRevision согласуемого содержания. Для всех четырёх событий это обязательное поле payload-схем. Envelope aggregateVersion сохраняет семантику версии собственного агрегата, не подменяется approvalRevision. `approval.decision-recorded.v1` обязательно содержит envelope.organizationId стороны, принявшей решение. `approval.task-created.v1` обязательно передаёт конкретного назначенного сотрудника `assignedUserId` по FR-040; `assignedRoleCode` может передаваться дополнительно как контекст, но не заменяет сотрудника и не является самостоятельным назначением. Workspace создаёт задачу только для конкретного пользователя.

- contract.created.v1 публикуется после устойчивого создания проекта договора. Внутренний номер на этом этапе может отсутствовать; если он указан, принадлежит owner_organization_id. Автоматическая выдача внутреннего номера Document Registry не выполняется (ADR-145).
- contract.submitted-for-approval.v1 публикуется после фиксации состояния ON_APPROVAL и успешного запуска процесса Workflow с корреляцией operation_id.
- contract.status-changed.v1 публикуется после изменения статуса самим Contract Service. JSON Schema допускает только переходы DRAFT NEW → ON_APPROVAL/CANCELLED, DRAFT CONCLUDED → SIGNED/CANCELLED, ON_APPROVAL NEW → APPROVED/DRAFT/CANCELLED, APPROVED → SIGNED/CANCELLED и SIGNED → COMPLETED по [06.14](14-state-transition-catalog.md). Повтор прежнего статуса и отсутствие изменения статуса не являются изменением статуса. Workflow не публикует событие, которое напрямую изменяет статус договора.
- contract.signed.v1 публикуется после команды перехода APPROVED NEW → SIGNED или DRAFT CONCLUDED → SIGNED и проверки обязательного internal_number; signed_at устанавливается системой как время перехода, а событие отражает изменение состояния договора, не отдельную регистрацию внешней подписи по ADR-106; `aggregateVersion` равен итоговому `contract_version` подписанной записи; payload валидируется по [contract-signed-v1.schema.json](schemas/contract-signed-v1.schema.json); envelope.organizationId должен совпадать с ownerOrganizationId в payload. В одной транзакции сохраняются signed_at, итоговый номер, снимки реквизитов обеих сторон и Outbox. Платформа не удостоверяет подпись.
- contract.completed.v1 публикуется после перехода SIGNED → COMPLETED по valid_to или подтверждённому досрочному завершению.
- contract.cancelled.v1 публикуется после допустимой отмены до SIGNED и закрытия оставшихся шагов Workflow.
- contract.document-linked.v1 / contract.document-unlinked.v1 отражают только изменение ссылки на существующую карточку Document Registry; карточка документа не создаётся и не удаляется.
- Outbox-запись создаётся в одной локальной транзакции с бизнес-изменением. Публикация и доставка выполняются после commit; повторная доставка идемпотентна. Завершение/отмена договора не отзывает ClientGrant.

## 2.5. Семантика событий Counterparty

- counterparty.created.v1 публикуется после создания локальной карточки. Событие не создаёт глобальную Organization, Tenant или ClientGrant.
- counterparty.updated.v1 публикуется после изменения разрешённых локальных сведений. Глобальные юридические реквизиты в Counterparty не изменяются.
- counterparty.organization-linked.v1 публикуется после успешного подтверждения существования Organization через Organization Service и фиксации organization_id. Событие не означает предоставление клиентского доступа.
- access.client-granted.v1 обновляет ClientGrantProjection как ACTIVE; access.client-revoking.v1 переводит проекцию в неактивное отображение; access.client-revoked.v1 фиксирует окончательный отзыв.
- Consumer сериализует изменения проекции пары и сравнивает access_version/aggregateVersion только внутри одного grant_id. При отсутствующей проекции или другом grant_id выполняется авторитетная сверка getGrantByPair по правилам [06.S06](16-counterparty-service.md#3-clientflag--проекция-clientgrant); подтверждённое отсутствие текущего Grant означает false, ошибки требуют безопасного повтора. Запоздалое событие предыдущего Grant не меняет новый период.
- clientFlag — только UI/read projection; для авторизации всегда требуется проверка Access Management.

## 2.4. Семантика событий Access Management

- access.role-assigned.v1 публикуется только после перехода RoleAssignment в ACTIVE и необходимого подтверждения Independent Audit по ADR-132. PENDING_AUDIT не предоставляет права и не публикует событие о действующем назначении.
- access.role-revoked.v1 публикуется после окончательного перехода RoleAssignment в REVOKED и выполнения обязательного аудита. При переходе в REVOKING права, обеспечиваемые только этим назначением, перестают предоставляться; оставшиеся ACTIVE роли продолжают действовать.
- access.client-granted.v1 публикуется только после ClientGrant ACTIVE, необходимого Audit acknowledgement и повторной проверки обязательных условий выдачи по FR-026. До этого отношения доступа не существует. Для ClientGrant lifecycle событий aggregateVersion равен версии записи ClientGrant, зафиксированной с Outbox.
- access.client-revoking.v1 публикуется после атомарного перехода в REVOKING и увеличения access_version; потребители немедленно прекращают допуск новых операций по этому Grant.
- access.client-revoked.v1 публикуется только после отсутствия активных permit, подтверждённого исхода незавершённых операций и обязательного Audit acknowledgement.
- События содержат минимальные идентификаторы и состояние; не передают permission decisions как постоянный источник истины. Потребитель проверяет актуальное состояние у Access Management для защищённых операций.
- Системный каталог ролей и permissions принадлежит платформе. В Этапе 0 организации не создают собственные роли; будущие организационные роли не входят в этот Event/API контракт.

## 2.3. Семантика событий Workforce & Identity Link

- workforce.employee-changed.v1 публикуется после создания/изменения кадровой карточки Employee; payload содержит только минимальные идентификаторы и изменённые безопасные атрибуты, необходимые потребителям.
- workforce.employment-started.v1 публикуется после фиксации нового периода Employment. Access Management использует событие для оценки/предоставления прав только по этому кадровому основанию; событие само не назначает роли.
- workforce.employment-ended.v1 публикуется после завершения конкретного Employment. Access Management прекращает только права, полученные через соответствующее основание; независимые основания и другие действующие клиентские связи сохраняются.
- workforce.user-created.v1 публикуется после создания внутреннего User.
- workforce.account-state-changed.v1 публикуется только после подтверждения соответствующего изменения внешней Account со стороны Keycloak. При неизвестном исходе команды событие об успешном изменении не публикуется; операция остаётся в состоянии сверки. Событие — подтверждённый результат, не команда Keycloak: adapter не отправляет повторную команду при получении/повторе этого события.
- workforce.affiliation-changed.v1 публикуется при подтверждённом ACTIVE/TERMINATED конкретного поколения принадлежности; получатели не восстанавливают права по запоздалому событию.
- События не содержат пароли, хеши, access/refresh tokens, session identifiers или данные recovery flow. Персональные данные передаются только в минимальном объёме, необходимом согласованному потребителю.
- Workforce не публикует события назначения/отзыва ролей: RoleAssignment принадлежит Access Management.

## 2.2. Семантика событий Tenant Lifecycle

- tenant.created.v1 — внутреннее событие Tenant Lifecycle: создана запись Tenant в состоянии CREATING; само событие не означает готовность, отдельная межсервисная подписка не вводится.
- tenant.provisioning-started.v1 — начата координация подготовки обязательных размещений.
- tenant.ready.v1 — envelope.organizationId и envelope.tenantId обязательны и соответствуют одноимённым полям payload; все обязательные размещения имеют состояние READY, первоначальная настройка завершена, первый администратор проверен Workforce и назначен Access Management; payload содержит setupState=READY, tenantState=CREATING и tenantType OWNER/CLIENT/USER; событие не означает активацию Tenant и не заменяет проверку договорного основания в Participation.
- tenant.type-changed.v1 — Tenant Lifecycle изменил CLIENT/USER после проверки подтверждённого основания. tenant_id и organization_id сохраняются.
- tenant.state-changed.v1 — переход CREATING→ACTIVE, CREATING→TERMINATED или ACTIVE→TERMINATED; TERMINATED сохраняет Tenant и данные, при прекращении до активации activatedAt=null. DECOMMISSIONED вне этапа 0.

События type-changed и state-changed содержат различные предыдущее и текущее значения; Tenant Lifecycle проверяет разрешённость перехода по 06.14 до записи Outbox. Событие provisioning-started фиксирует начало подготовки (setupState=IN_PROGRESS), не означает готовность и не заменяет закрытый API Provisioner.

События Access Management о предоставлении/отзыве ClientGrant обновляют подтверждённые основания, необходимые Tenant Lifecycle для определения типа/состояния. participation.terminated.v1 инициирует повторную оценку оснований, но не является командой удалить Tenant. Все события обрабатываются идемпотентно, а Tenant Lifecycle не объявляет Tenant ACTIVE до успешного завершения всех условий готовности и наличия основания.

## 2.1. Семантика событий Participation & Accession

- accession.agreement-registered.v1 публикуется после регистрации договора присоединения в состоянии REGISTERED. Наступление effective_date не означает активацию участия.
- accession.agreement-signed.v1 публикуется после фиксации внешнего подписания договора присоединения (состояние остаётся REGISTERED) с обязательным internal_number и conclusion_date; signed_at устанавливается системой как время перехода, событие отражает состояние договора и не регистрирует способ/доказательства внешней подписи по ADR-106; `aggregateVersion` равен итоговому `version` договора присоединения; payload валидируется по [accession-agreement-signed-v1.schema.json](schemas/accession-agreement-signed-v1.schema.json) и содержит agreementId, ownerOrganizationId, итоговый internalNumber и signedAt; envelope.organizationId совпадает с ownerOrganizationId. Повторная доставка идемпотентна.
- participation.activated.v1 публикуется после фиксации отдельного периода Participation в состоянии ACTIVE только после проверки REGISTERED, signed_at, непустого internal_number и conclusion_date, наступившей effective_date, отсутствия прекращения, подтверждённой глобальной идентичности, TenantReady, полномочия и ACK. Поздний ACK после прекращения не публикует participation.activated.v1.
- participation.terminated.v1 публикуется после прекращения связанного периода участия с обязательным previousState (PENDING или ACTIVE). Только прекращение ACTIVE периода инициирует отзыв ClientGrant, предоставленных организацией как Исполнителем; прекращение PENDING не отзывает действующие права другого периода. Полученные организацией ClientGrant сохраняются. Tenant Lifecycle оценивает оставшиеся основания использования тенанта и самостоятельно принимает решение о типе/состоянии тенанта.
- Событие прекращения участия не означает, что отзыв всех выданных ClientGrant и изменение типа/состояния тенанта уже завершены. Эти сервисы выполняют собственные транзакции и обеспечивают идемпотентную обработку.
- Повторная активация после прежнего завершённого периода создаёт отдельную запись периода участия; прежняя история не перезаписывается. Ранее отозванные ClientGrant автоматически не восстанавливаются.

Точные payload, correlation/causation и подтверждения обработки фиксируются в контрактной матрице и проверяются по 06.34.

## 2.7. Семантика событий Document Registry

- `document.registered.v1` публикуется Document Registry после устойчивого создания учётной карточки и записи Outbox в той же локальной транзакции. Для события создания `aggregateVersion` всегда равен `1`; отдельный счётчик версии DocumentCard в БД не вводится.
- Регистрация DocumentCard и регистрация ExternalLegalNumber относятся к существующей категории FR-030/ADR-069 «создание и изменение договоров»; новая категория аудита не вводится. Для каждой операции бизнес-изменение и Outbox-обязательство аудиторского факта фиксируются в одной локальной транзакции Document Registry. `document.registered.v1` используется только для DocumentCard и передаёт `actorReference` из проверенного Actor Context. Для ExternalLegalNumber отдельное доменное событие не вводится: в той же транзакции создаётся Outbox-аудиторский факт, преобразуемый Worker в `AuditEventSubmission` по mapping 06.S12. Внутренний номер вручную вводится и сохраняется Contract или Participation & Accession по ADR-145; Document Registry не генерирует и не аудирует его.
- Событие `document.registered.v1` не создаёт и не изменяет связь с договором. Связь `ContractDocumentReference` принадлежит Contract Service; её изменения отражаются событиями Contract.
- Единственный указанный потребитель `document.registered.v1` — Independent Audit. Contract получает идентификатор карточки синхронно в операции FR-047; Counterparty читает карточки через API Document Registry, поэтому отдельная подписка на событие не вводится. Само событие отражает существующую категорию FR-030/ADR-069 «создание и изменение договоров», а не новую категорию.
- Повторная доставка `document.registered.v1` не создаёт повторную карточку и обрабатывается через Inbox/eventId. Единственный подтверждённый потребитель — Independent Audit; payload содержит только минимальные идентификаторы и метаданные, необходимые для аудиторского факта, без полной карточки и чувствительных сведений.
- Поля AuditEvent и mapping Document Registry → Independent Audit определены в 06.S12. Операции Document Registry относятся к обычным изменениям договора и доставляются асинхронно через Outbox без синхронного ACK; критические операции и их подтверждение определяются только ADR-132.



## 2.8. Матрица покрытия payload-схемами

Матрица составлена по фактическому каталогу 06.25 и содержимому папки `schemas`. Наличие файла означает только наличие схемы в репозитории, но не подтверждает её валидацию или совместимость producer/consumer.

| Event type | Producer | Consumer | Покрытие | Ожидаемый файл |
|---|---|---|---|---|
| organization.identity-registered.v1 | Organization | Participation, Tenant Lifecycle, Counterparty | Payload-схема есть | organization-identity-registered-v1.schema.json |
| organization.details-changed.v1 | Organization | Counterparty | Payload-схема есть | organization-details-changed-v1.schema.json |
| organization.identity-match-confirmed.v1 | Organization | Counterparty | Payload-схема есть | organization-identity-match-confirmed-v1.schema.json |
| organization.verification-recorded.v1 | Organization | Participation | Payload-схема есть | organization-verification-recorded-v1.schema.json |
| accession.agreement-registered.v1 | Participation | Tenant Lifecycle | Payload-схема есть | accession-agreement-registered-v1.schema.json |
| accession.agreement-signed.v1 | Participation | Independent Audit | Payload-схема есть | accession-agreement-signed-v1.schema.json |
| participation.activated.v1 | Participation | Tenant Lifecycle, Access Management, Communication | Payload-схема есть | participation-activated-v1.schema.json |
| participation.terminated.v1 | Participation | Tenant Lifecycle, Access Management, Communication | Payload-схема есть | participation-terminated-v1.schema.json |
| tenant.created.v1 | Tenant Lifecycle | Tenant Lifecycle (внутреннее) | Внутреннее событие; отдельная межсервисная схема не требуется | — |
| tenant.provisioning-started.v1 | Tenant Lifecycle | Internal Provisioner | Payload-схема есть | tenant-provisioning-started-v1.schema.json |
| tenant.ready.v1 | Tenant Lifecycle | Participation, Workforce | Payload-схема есть | tenant-ready-v1.schema.json |
| tenant.type-changed.v1 | Tenant Lifecycle | Access Management, Workspace, Communication | Payload-схема есть | tenant-type-changed-v1.schema.json |
| tenant.state-changed.v1 | Tenant Lifecycle | Access Management, Workspace, Communication | Payload-схема есть | tenant-state-changed-v1.schema.json |
| workforce.employee-changed.v1 | Workforce | Workspace | Payload-схема есть | workforce-employee-changed-v1.schema.json |
| workforce.employment-started.v1 | Workforce | Access Management | Payload-схема есть | workforce-employment-started-v1.schema.json |
| workforce.employment-ended.v1 | Workforce | Access Management | Payload-схема есть | workforce-employment-ended-v1.schema.json |
| workforce.user-created.v1 | Workforce | Access Management, Independent Audit, Communication | Payload-схема есть | workforce-user-created-v1.schema.json |
| workforce.account-state-changed.v1 | Workforce | Access Management, Keycloak adapter, Independent Audit, Communication | Payload-схема есть | workforce-account-state-changed-v1.schema.json |
| workforce.affiliation-changed.v1 | Workforce | Access Management, Independent Audit | Payload-схема есть | workforce-affiliation-changed-v1.schema.json |
| access.role-assigned.v1 | Access Management | Workspace, Audit, Communication | Payload-схема есть | access-role-assigned-v1.schema.json |
| access.role-revoked.v1 | Access Management | Workspace, Audit, Communication | Payload-схема есть | access-role-revoked-v1.schema.json |
| access.client-granted.v1 | Access Management | Counterparty, Communication, Audit, Tenant Lifecycle | Payload-схема есть | access-client-granted-v1.schema.json |
| access.client-revoking.v1 | Access Management | Counterparty, Communication, Audit | Payload-схема есть | access-client-revoking-v1.schema.json |
| access.client-revoked.v1 | Access Management | Counterparty, Communication, Audit, Tenant Lifecycle | Payload-схема есть | access-client-revoked-v1.schema.json |
| counterparty.created.v1 | Counterparty | Workspace | Payload-схема есть | counterparty-created-v1.schema.json |
| counterparty.updated.v1 | Counterparty | Workspace | Payload-схема есть | counterparty-updated-v1.schema.json |
| counterparty.organization-linked.v1 | Counterparty | Workspace | Payload-схема есть | counterparty-organization-linked-v1.schema.json |
| contract.created.v1 | Contract | Communication, Audit | Payload-схема есть | contract-created-v1.schema.json |
| contract.signed.v1 | Contract | Counterparty, Communication, Audit | Payload-схема есть | contract-signed-v1.schema.json |
| contract.completed.v1 | Contract | Counterparty, Communication, Audit | Payload-схема есть | contract-completed-v1.schema.json |
| contract.cancelled.v1 | Contract | Workflow, Counterparty, Communication, Audit | Payload-схема есть | contract-cancelled-v1.schema.json |
| contract.document-linked.v1 | Contract | Counterparty | Payload-схема есть | contract-document-linked-v1.schema.json |
| contract.document-unlinked.v1 | Contract | Counterparty | Payload-схема есть | contract-document-unlinked-v1.schema.json |
| contract.submitted-for-approval.v1 | Contract | Workflow, Communication, Audit | Payload-схема есть | contract-submitted-for-approval-v1.schema.json |
| approval.task-created.v1 | Workflow | Workspace, Communication | Payload-схема есть | approval-task-created-v1.schema.json |
| approval.decision-recorded.v1 | Workflow | Contract, Workspace, Communication, Audit | Payload-схема есть | approval-decision-recorded-v1.schema.json |
| approval.route-completed.v1 | Workflow | Contract, Workspace, Communication, Audit | Payload-схема есть | approval-route-completed-v1.schema.json |
| contract.status-changed.v1 | Contract | Counterparty, Communication, Audit | Payload-схема есть | contract-status-changed-v1.schema.json |
| document.registered.v1 | Document Registry | Independent Audit | Payload-схема есть | document-registered-v1.schema.json |
| chat.message-created.v1 | Communication | Communication Notification module | Внутреннее событие; схема есть | — |
| notification.created.v1 | Communication | Workspace/UI delivery | Payload-схема есть | notification-created-v1.schema.json |
| notification.delivered.v1 | Communication | Communication | Внутреннее событие; отдельная межсервисная схема не требуется | — |
 |

### Итог покрытия

- Всего записей каталога: 42.
- Внутренние события одного сервиса/его модулей: 3 (`tenant.created.v1`, `chat.message-created.v1`, `notification.delivered.v1`); отдельный межсервисный payload-контракт для них не требуется. Существующая схема chat-message-created сохраняется как контракт между внутренними модулями.
- Межсервисные события: 39.
- Межсервисные payload-схемы, существующие в репозитории: 39.
- Межсервисные события без отдельной payload-схемы: 0.
- В папке также есть общая `event-envelope-v1.schema.json`; она не заменяет payload-схемы.

Все 39 межсервисных событий имеют отдельные payload-схемы. Наличие и синтаксическая корректность схемы не заменяют контрактные испытания producer/consumer.

## 2.9. Контракты событий базовых сервисов

Обязательные payload-поля и идентификатор агрегата определены в машинно-читаемых схемах. Дополнительные предметные сведения получаются через разрешённые API владельца; полные кадровые/юридические карточки и секреты не передаются. Envelope.aggregateId равен указанному payload-идентификатору. Если envelope.organizationId или envelope.tenantId обязательны для события, они совпадают с соответствующим payload scope (для accession.agreement-registered organizationId — ownerOrganizationId). Равенство между полями проверяется producer/consumer и контрактными тестами, а не средствами стандартной JSON Schema.

| Event type | aggregateType | Поле payload для aggregateId | Обязательные payload-поля |
|---|---|---|---|
| [organization.details-changed.v1](schemas/organization-details-changed-v1.schema.json) | Organization | organizationId | organizationId |
| [organization.identity-match-confirmed.v1](schemas/organization-identity-match-confirmed-v1.schema.json) | IdentityMatchDecision | decisionId | decisionId, registrationRequestId, matchedOrganizationId |
| [organization.verification-recorded.v1](schemas/organization-verification-recorded-v1.schema.json) | IdentityVerification | verificationId | verificationId, registrationRequestId, result, checkedAt |
| [accession.agreement-registered.v1](schemas/accession-agreement-registered-v1.schema.json) | AccessionAgreement | agreementId | agreementId, ownerOrganizationId, joiningCounterpartyId, joiningOrganizationId (nullable), effectiveDate, registeredAt |
| [participation.activated.v1](schemas/participation-activated-v1.schema.json) | Participation | participationId | participationId, organizationId, agreementId, activatedAt |
| [participation.terminated.v1](schemas/participation-terminated-v1.schema.json) | Participation | participationId | participationId, organizationId, agreementId, previousState, terminatedAt |
| [tenant.provisioning-started.v1](schemas/tenant-provisioning-started-v1.schema.json) | Tenant | tenantId | tenantId, organizationId, setupState |
| [tenant.type-changed.v1](schemas/tenant-type-changed-v1.schema.json) | Tenant | tenantId | tenantId, organizationId, previousType, currentType |
| [tenant.state-changed.v1](schemas/tenant-state-changed-v1.schema.json) | Tenant | tenantId | tenantId, organizationId, previousState, currentState |
| [workforce.employee-changed.v1](schemas/workforce-employee-changed-v1.schema.json) | Employee | employeeId | employeeId, organizationId |
| [workforce.employment-started.v1](schemas/workforce-employment-started-v1.schema.json) | Employment | employmentId | employmentId, employeeId, organizationId, effectiveFrom |
| [workforce.employment-ended.v1](schemas/workforce-employment-ended-v1.schema.json) | Employment | employmentId | employmentId, employeeId, organizationId, effectiveTo |
| [workforce.user-created.v1](schemas/workforce-user-created-v1.schema.json) | User | userId | userId, personId |
| [workforce.account-state-changed.v1](schemas/workforce-account-state-changed-v1.schema.json) | AccountReference | accountReferenceId | accountReferenceId, personId, accountState |
| [workforce.affiliation-changed.v1](schemas/workforce-affiliation-changed-v1.schema.json) | Affiliation | affiliationId | affiliationId, userId, organizationId, employeeId, employmentId, accountReferenceId, state |
| [access.role-revoked.v1](schemas/access-role-revoked-v1.schema.json) | RoleAssignment | roleAssignmentId | roleAssignmentId, organizationId, userId, roleCode, revokedAt |
| [access.client-revoking.v1](schemas/access-client-revoking-v1.schema.json) | ClientGrant | clientGrantId | clientGrantId, executorOrganizationId, clientOrganizationId, state, accessVersion, revocationStartedAt |

Для Organization, Participation, Employee, Employment и AccountReference aggregateVersion равен положительной версии записи: создаётся с 1, увеличивается при каждом успешном изменении в той же локальной транзакции с Outbox. Для AccessionAgreement, Tenant, RoleAssignment и ClientGrant используется существующая version. IdentityMatchDecision/IdentityVerification/UserCreated — отдельные факты создания соответствующих записей, версия события 1. Повторная доставка не меняет версию или eventId. Решение organization.identity-match-confirmed отражает только подтверждённое сопоставление с существующей Organization; создание новой идентичности отражает organization.identity-registered. Событие verification-recorded передаёт результат проверки заявки, не означает регистрацию организации.

## 2.10. Payload и версии хозяйственных событий

- События Counterparty используют `LocalCounterparty` как агрегат; `aggregateId` равен `counterpartyId`, payload содержит идентификатор карточки и владельца. `counterparty.organization-linked.v1` дополнительно передаёт подтверждённый `organizationId`.
- События Contract используют `Contract`; `aggregateId` равен `contractId`. `contract.created.v1` содержит идентификаторы договора и обеих сторон. События связи с документом передают `contractDocumentReferenceId` и `documentCardId`; карточка документа остаётся во владении Document Registry.
- `contract.submitted-for-approval.v1` передаёт `processInstanceId` и положительную `approvalRevision`. `approvalRevision` не заменяет `aggregateVersion`.
- `approval.route-completed.v1` использует `ProcessRoute` как агрегат; `aggregateId` равен `routeId`. `routeState` принимает `COMPLETED` или `REJECTED` согласно DDL ProcessRoute; событие относится к одной `approvalRevision` и стороне, указанной `organizationId`.
- `ProcessInstance`, `ProcessRoute` и `ProcessStep` имеют собственную положительную монотонную `version`, увеличиваемую в той же локальной транзакции, что и изменение записи. Для публикуемого события версия записывается в Outbox как `aggregateVersion`.
- `audit.event-accepted.v1` исключено: `acceptAuditEvent` возвращает синхронное подтверждение устойчивого приёма по `eventId`; это API acknowledgement, а не доменное событие.

| Event type | aggregateType | aggregateId | Обязательные payload-поля |
|---|---|---|---|
| counterparty.created.v1 / counterparty.updated.v1 | LocalCounterparty | counterpartyId | counterpartyId, ownerOrganizationId |
| counterparty.organization-linked.v1 | LocalCounterparty | counterpartyId | counterpartyId, ownerOrganizationId, organizationId |
| contract.created.v1 | Contract | contractId | contractId, ownerOrganizationId, customerCounterpartyId, customerOrganizationId (nullable), executorOrganizationId, creationMode, status=DRAFT |
| contract.completed.v1 / contract.cancelled.v1 | Contract | contractId | contractId, ownerOrganizationId |
| contract.document-linked.v1 / contract.document-unlinked.v1 | Contract | contractId | contractId, documentCardId, contractDocumentReferenceId |
| contract.submitted-for-approval.v1 | Contract | contractId | contractId, processInstanceId, approvalRevision |
| document.registered.v1 | DocumentCard | documentId | documentId, ownerOrganizationId, actorReference |
| approval.route-completed.v1 | ProcessRoute | routeId | routeId, processInstanceId, contractId, organizationId, approvalRevision, routeState, completedAt |


## 3. Композиция общего envelope и payload-схем

Общие поля события определяются централизованно в `event-envelope-v1.schema.json` внутри `$defs.envelope`. Каждая существующая payload-схема использует `allOf` со ссылкой на `event-envelope-v1.schema.json#/$defs/envelope` и добавляет только event-specific ограничения: `eventType`, `producerService`, `aggregateType`, специальные поля envelope и структуру `payload`. На внешнем уровне применяется `unevaluatedProperties: false`; вложенный `payload` сохраняет собственные `required`, `properties` и `additionalProperties: false`. Ссылки относительные и разрешаются в пределах каталога `schemas`. Версия Draft 2020-12 и бизнес-семантика событий не меняются.

Основной машинно-читаемый источник общих полей: [Event Envelope v1](schemas/event-envelope-v1.schema.json). Схемы отдельных событий v1 дополнительно фиксируют `schemaVersion: 1`.

## 4. Правила обработки

1. Producer записывает событие в Outbox той же транзакцией, что и бизнес-изменение.
2. Worker доставляет событие с тем же eventId при каждом повторе.
3. Consumer проверяет producer identity, eventType, schemaVersion и payload.
4. Consumer атомарно записывает eventId в Inbox и применяет локальный эффект.
5. Дубликат eventId подтверждается без повторного эффекта.
6. Событие с aggregateVersion ниже уже применённой версии не перезаписывает актуальное состояние.
7. Необрабатываемая схема/версия переводится в контролируемое ошибочное состояние с диагностикой и возможностью безопасного повтора; конкретный механизм DLQ не вводится без решения по инфраструктуре.
8. Подтверждение события означает устойчивое принятие, а не завершение всех downstream действий.

## 5. Версионирование и изменение контрактов

1. Утверждённая схема eventType v1 после выпуска неизменяема: состав и смысл полей, типы, ограничения и обязательность не меняются в рамках v1.
2. Любое несовместимое изменение payload или его бизнес-семантики оформляется новым eventType v2 и схемой `schemaVersion: 2`; схема v1 сохраняется.
3. До переключения producer все потребители должны поддерживать новую версию. В период перехода потребители принимают согласованные версии v1 и v2; producer переключается только после подтверждения готовности всех потребителей.
4. Удаление поддержки v1 допускается после подтверждённого перехода всех producer/consumer и отдельной фиксации результата в реестре изменений.
5. Изменения каталога — добавление, объединение или исключение событий — допускаются только при подтверждённой трассировке FR/ADR и отсутствии потери самостоятельного бизнес-факта. Текущий каталог сохраняется без сокращения до завершения сквозной сверки по 06.34.
6. Наличие 39 межсервисных payload-схем закрывает проектную задачу определения структуры; фактическая совместимость producer/consumer подтверждается только испытаниями по 06.34.

Критические операции и необходимость синхронного ACK определяются исключительно ADR-132; отдельный дублирующий каталог в 06.25 не ведётся.

A-01: contract.created.v1 и accession.agreement-registered.v1 передают локальный ID и nullable глобальный ID на момент создания; потребители не выдают доступ и не переписывают прошлые события после counterparty.organization-linked.v1. Событие связи инициирует сверку актуальной проекции, но не создаёт Grant.

A-03: signedAt в contract.signed.v1 и accession.agreement-signed.v1 — системное UTC-время регистрации факта внешнего подписания, не фактическая юридическая дата и не время подписания сторонами. Для A-03 дата доступна через авторитетный reference; A-04 дополнительно фиксирует conclusionDate в contract.signed.v1 (draft schema, согласованное изменение).

A-04: contract.created.v1 содержит creationMode и status=DRAFT; contract.status-changed.v1 содержит creationMode, допускает DRAFT→SIGNED только CONCLUDED и ON_APPROVAL→DRAFT только NEW; contract.signed.v1 содержит creationMode и окончательную conclusionDate отдельно от signedAt. SIGNED/Outbox атомарны после резерва; Document Registry не становится потребителем Contract events: восстановление проводится доверенными RPC и durable signing operation.
