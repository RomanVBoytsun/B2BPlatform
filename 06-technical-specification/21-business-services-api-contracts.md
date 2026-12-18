# 06.21. Проект API-контрактов хозяйственных и коммуникационных сервисов

Статус: проект для согласования. Маршруты — технические предложения в едином стиле /api/v1; перед реализацией переносятся в OpenAPI и сверяются с FR/ADR. Не вводить операции сверх функционального объёма.

## 1. Counterparty Service

| Method | Path | Операция |
|---|---|---|
| GET | /api/v1/counterparties | Локальный реестр, поиск и фильтры |
| POST | /api/v1/counterparties | Создать локальную карточку |
| GET | /api/v1/counterparties/{counterpartyId} | Получить локальную карточку |
| PATCH | /api/v1/counterparties/{counterpartyId} | Изменить разрешённые локальные сведения |
| POST | /api/v1/counterparties/{counterpartyId}/identity-link | Связать с подтверждённой Organization |
| GET | /api/v1/counterparties/{counterpartyId}/global-details | Получить подтверждённые глобальные сведения |
| GET | /api/v1/counterparties/{counterpartyId}/contracts | Связанные договоры в доступном scope |
| GET | /api/v1/counterparties/{counterpartyId}/documents | Связанные карточки документов |

organization_id определяется сервером из текущего контекста. До сопоставления локальные регистрационные данные редактируемы в пределах FR; после сопоставления глобальные реквизиты доступны только для чтения. Признак Клиент меняется только согласованным ClientGrant процессом.

## 2. Contract Service

| Method | Path | Операция |
|---|---|---|
| GET | /api/v1/contracts | Реестр/поиск |
| POST | /api/v1/contracts | Создать проект договора организации перевозок |
| GET | /api/v1/contracts/{contractId} | Получить карточку |
| PATCH | /api/v1/contracts/{contractId} | Изменить разрешённые поля в допустимом состоянии |
| POST | /api/v1/contracts/{contractId}/submit-for-approval | Запустить согласование |
| POST | /api/v1/contracts/{contractId}/approval-result | Применить результат обеих сторон от Workflow |
| POST | /api/v1/contracts/{contractId}/mark-signed | Зафиксировать внешний факт подписания |
| POST | /api/v1/contracts/{contractId}/complete | Завершить договор |
| POST | /api/v1/contracts/{contractId}/cancel | Отменить до подписания |
| GET | /api/v1/contracts/{contractId}/history | Получить доступную историю |
| GET | /api/v1/contracts/{contractId}/documents | Получить связанные карточки документов в разрешённой области |

Contract Service проверяет статус и права. Workflow не обновляет Contract DB напрямую. Внешний юридический номер, источник и дата регистрируются в Document Registry; Contract API представляет их как read-only данные из сервиса-владельца и не принимает/не хранит их самостоятельно. Изменения после запуска согласования ограничиваются согласованной моделью версий карточки; точное правило требуется утвердить до реализации.

## 3. Document Registry Service

| Method | Path | Операция |
|---|---|---|
| GET | /api/v1/documents | Реестр/поиск карточек в разрешённой области |
| POST | /api/v1/documents | Создать учётную карточку |
| GET | /api/v1/documents/{documentId} | Получить карточку |
| POST | /internal/api/v1/registration-numbers/assign | Выдать внутренний номер доверенному Contract или Participation & Accession |
| POST | /api/v1/external-legal-numbers | Зарегистрировать внешний номер, источник и дату для договорного объекта по его типу и ID |
| GET | /api/v1/external-legal-numbers/{registeredObjectType}/{registeredObjectId} | Получить внешний номер, источник и дату в разрешённом scope |
| GET | /api/v1/external-legal-numbers/{registeredObjectType}/{registeredObjectId} | Получить внешний номер, источник и дату в разрешённом scope |
| GET | /internal/api/v1/documents/{documentId}/reference-check | Проверить существование и доступность карточки для Contract |

Для FR-047 Contract Service координирует регистрацию: вызывает POST `/api/v1/documents` с Idempotency-Key и Actor Context, затем фиксирует собственную ContractDocumentReference. Для проверки договорных объектов Document Registry использует `GET /internal/api/v1/contracts/{contractId}/registration-reference` и `GET /internal/api/v1/accession-agreements/{agreementId}/registration-reference`; возвращаются только ID, подтверждённый тип и ownerOrganizationId.

Document Registry проверяет договорный объект перед регистрацией/чтением внешнего номера через минимальные внутренние операции владельцев: `GET /internal/api/v1/contracts/{contractId}/registration-reference` и `GET /internal/api/v1/accession-agreements/{agreementId}/registration-reference`. Владелец возвращает только идентификатор, тип и ownerOrganizationId. Вызов выполняется с service identity; при пользовательской инициативе передаётся Actor Context по API-012.

Связь документа с договором и получение списка карточек договора принадлежат Contract Service; Document Registry не предоставляет операцию создания/удаления такой связи. Внутренний номер выдаётся идемпотентно по фиксированным правилам организации и вида договорного объекта. Внешний юридический номер регистрируется в Document Registry непосредственно для договора организации перевозок или договора присоединения; Participation & Accession не хранит его авторитетную копию. Внутренние маршруты доступны только доверенным service identity. Если вызов выполняется по инициативе пользователя, передаётся проверяемый Actor Context по API-012. Формат номера остаётся открытым до решения Заказчика.

## 4. Workflow & Approval Service

| Method | Path | Операция |
|---|---|---|
| POST | /internal/api/v1/approval-processes | Запустить фиксированный процесс по Contract |
| GET | /api/v1/approval-processes/{processId} | Получить состояние процесса в разрешённом scope |
| GET | /api/v1/approval-processes/{processId}/my-route | Получить только маршрут своей стороны |
| GET | /api/v1/approval-processes/{processId}/my-steps | Получить шаги, доступные текущему пользователю |
| POST | /api/v1/approval-steps/{stepId}/decisions | Принять решение по активному шагу |
| POST | /internal/api/v1/approval-processes/{processId}/cancel | Закрыть процесс по допустимому основанию |
| POST | /internal/api/v1/approval-processes/{processId}/contract-result | Передать итог владельцу договора |

Решение содержит тип и комментарий; дата устанавливается сервером. participant_user_id определяется из аутентифицированного субъекта, не доверяется телу запроса.

## 5. Workspace Service

| Method | Path | Операция |
|---|---|---|
| GET | /api/v1/workspace/dashboard | Персональная стартовая панель |
| GET | /api/v1/workspace/tasks | Очередь доступных задач |
| GET | /api/v1/workspace/tasks/{taskId} | Контекст задачи |
| POST | /internal/api/v1/workspace/task-projections | Идемпотентное обновление проекции по событию |

Решение по задаче отправляется в Workflow API; TaskProjection напрямую не меняет предметный результат.

## 6. Communication Service

| Method | Path | Операция |
|---|---|---|
| GET | /api/v1/chats | Доступные диалоги |
| POST | /api/v1/chats | Создать диалог при наличии основания |
| GET | /api/v1/chats/{chatId} | Получить доступный диалог |
| GET | /api/v1/chats/{chatId}/messages | Получить текстовую историю |
| POST | /api/v1/chats/{chatId}/messages | Отправить текстовое сообщение |
| GET | /api/v1/notifications | Персональный центр уведомлений |
| POST | /api/v1/notifications/{notificationId}/read | Отметить прочитанным |
| POST | /api/v1/notifications/{notificationId}/processed | Зафиксировать обработку, если предусмотрено FR |
| POST | /internal/api/v1/notifications/delivery-retries | Повторить неуспешную доставку |

Каждое чтение/отправка межорганизационного чата повторно проверяет доступ. Содержимое сообщений не попадает в технические логи. Уведомление не заменяет проверку доступа к исходному объекту.

## 7. Independent Audit Service

| Method | Path | Операция |
|---|---|---|
| POST | /internal/api/v1/audit-events | Принять событие от доверенного producer |
| GET | /api/v1/audit-events | Поиск аудита для уполномоченного пользователя |
| GET | /api/v1/audit-events/{eventId} | Получить доступную запись |

Публичное чтение требует отдельного разрешения; producer identity проверяется сервисным токеном. API изменения/удаления принятой записи не существует.

## 8. Требования к OpenAPI

Каждая операция должна иметь request/response schema, обязательность, ограничения, enum, auth, permission, scope, полный набор ошибок, Idempotency-Key для повторяемых команд, optimistic concurrency для редактирования, события Outbox и аудит. Эти маршруты являются проектом, а не уже опубликованными endpoint.
