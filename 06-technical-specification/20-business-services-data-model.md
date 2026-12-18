# 06.20. Детализированная модель данных хозяйственных и коммуникационных сервисов

## 1. Contract Service

Contract содержит: contract_id; contract_type (в прототипе только договор организации перевозок); owner_organization_id (явно выбирается при создании из двух сторон); internal_number (nullable до SIGNED); name; subject; conclusion_date; registration_date; effective_date; valid_from; nullable valid_to (пусто означает бессрочность); nullable actual_termination_date; status; signed_at; executor_organization_id; customer_organization_id; contract_version; approval_revision; created_at; updated_at.

Внешний юридический номер договора, его источник и дата принадлежат Document Registry по FR-049. Contract Service не хранит их авторитетную копию; значение для карточки договора получает как read-only представление из Document Registry. Contract содержит owner_organization_id — явно назначенную организацию-владельца среди сторон (обычно Исполнитель). Один internal_number принадлежит владельцу: может отсутствовать до подписания, вводится/изменяется только владельцем и обязателен при SIGNED; после подписания неизменяем.

Дополнительно обязательны договорные роли сторон Заказчик/Исполнитель, представители, подписанты, снимки реквизитов обеих сторон на момент подписания, предмет и основные условия, основной ответственный сотрудник каждой стороны (FR-044). Вложенные группы данных моделируются структурированными объектами; не сохранять их как произвольный JSON без отдельного обоснования.

ContractPartySnapshot хранит реквизиты стороны, отражённые в договоре на момент подписания; создаётся в одной транзакции с фиксацией SIGNED и после подписания неизменяем. ContractTerms, ContractRepresentative, ContractSignatory и ContractResponsible замораживаются после запуска согласования; все подписанные данные защищаются от изменения. ContractResponsible связывает сторону договора с employee_id ответственного сотрудника этой стороны. Нельзя назначить сотрудника другой стороны без её полномочий.

## 2. Participation & Accession Service

AccessionAgreement содержит идентификатор, owner_organization_id, joining_organization_id, даты и состояние договора. Один internal_number договора присоединения принадлежит Владельцу платформы; может отсутствовать до signed_at, вводится/изменяется только уполномоченным сотрудником Владельца и обязателен при подписании; после signed_at неизменяем. Значение хранится в AccessionAgreement в собственной БД Participation & Accession. Внешние юридические номера, источники и даты принадлежат Document Registry и возвращаются коллекцией текущей стороны без авторитетного хранения в Participation.

## 3. Document Registry Service

DocumentCard — агрегат учётной карточки. Содержит идентификатор, вид документа, номер исходного документа (если применимо), дату, автора/отправителя, организацию-владельца, статус и ответственного сотрудника. FR-047 перечисляет состав реквизитов, но не устанавливает обязательность каждого пользовательского поля; до уточнения по S08-Q02 их nullable/required не выводится из чернового DDL. Идентификатор и владелец задаются системой.

ExternalLegalNumber — зарегистрированное значение, принадлежащее Document Registry и привязанное к подтверждённому договорному объекту. Внешний номер, источник и пользовательская дата внешнего номера (`externalNumberDate` / `external_number_date`) регистрируются вручную от имени одной из сторон; системная дата создания записи (`created_at`) хранится отдельно. Организация-регистратор определяется из Actor Context и проверяется по обеим сторонам, возвращённым сервисом-владельцем. document_type выводится сервером из подтверждённого типа объекта. Уникальность действует в пределах организации-регистратора, вида документа и внешнего номера (FR-049). Дополнительное ограничение по числу номеров одного договорного объекта не вводится: разные стороны и один регистратор могут иметь разные внешние номера, если они не нарушают ключ уникальности FR-049.

Связь с договором принадлежит Contract Service (ContractDocumentReference); Document Registry не хранит contract_id как авторитетное поле и не дублирует связь. Contract Service координирует сквозную регистрацию по FR-047: создание DocumentCard в Document Registry, затем сохранение ContractDocumentReference в своей БД. Обе операции идемпотентны и локально транзакционны; распределённой транзакции нет. Межсервисные ссылки не оформляются межбазовыми FK.

Файлы, сканы, содержание, версии и вложения не входят в прототип.

## 4. Workflow & Approval

ProcessInstance содержит process_instance_id, contract_id, approval_revision (integer), process_definition_code/version, state, started_by_user_id, started_at, completed_at, outcome. ApprovalDecision и итог каждого маршрута относятся к одной approval_revision. Изменение только internal_number увеличивает contract_version, но не меняет approval_revision и не сбрасывает решения.

ProcessRoute содержит route_id, process_instance_id, organization_id стороны маршрута и route_state. У сторон независимые маршруты.

ProcessStep содержит step_id, route_id, sequence или parallel_group, step_definition_code, назначенного пользователя/роль в пределах предусмотренной модели, state, opened_at, closed_at. Назначение не может пересекать границу стороны.

ApprovalDecision содержит decision_id, step_id, process_instance_id, contract_id, decision_type (согласование/утверждение/отказ), participant_user_id, comment, decided_at. Отказ окончательно закрывает текущий цикл; повторное решение по закрытому шагу запрещено.

Точные состояния процесса/шага и фиксированные маршруты требуют утверждения; пользовательский конструктор не создаётся.

## 5. Workspace

TaskProjection содержит устойчивый task_id, source_step_id, process_instance_id, contract_id, organization_id, assigned_user_id/role reference, task_state, created_at, updated_at. Workspace не владеет решением: authoritative state принадлежит Workflow.

Dashboard хранит только настройки, прямо предусмотренные FR-052; произвольный конструктор и виджеты не вводятся.

## 6. Communication

Chat: chat_id, chat_type (internal/interorganization), organizational scope или pair scope, created_at, state, basis_reference.

ChatParticipant: chat_id, organization_id, user_id, membership_state, joined_at, left_at. Каждая организация управляет только собственными участниками.

Message: message_id, chat_id, sender_user_id, sender_organization_id, text, created_at. Только текст; вложения не входят. Порядок сообщений детерминирован серверной последовательностью внутри чата; клиент не задаёт sender identity.

Notification: notification_id, recipient_user_id, event_category W190–W197, source_reference, occurred_at, importance, relevance, delivery_state, read_at, processed_state. Состояние прочтения персонально адресату; доставка и прочтение раздельны.

## 7. Independent Audit

AuditEvent содержит audit_event_id, event_id, producer_service_id, category, actor_reference, organization_id, object_type, object_id, occurred_at, operation_id/correlation_id, result. FR-030 требует категорию, субъекта, организацию, объект, время и результат. Дополнительные поля нужны для аутентификации источника и дедупликации. Пароли, токены, секреты и полное содержимое чатов не включаются.

## 8. Нерешённые детали

Q-010 уточняет локальные хозяйственные сведения и контактные данные контрагента. Состояния ProcessInstance/Route/Step и фиксированные маршруты должны быть утверждены до выпуска миграций Workflow. Лимиты текста и сроки хранения сообщений/уведомлений требуют решения.
