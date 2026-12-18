# 06.31. Матрица технической трассировки FR к компонентам и испытаниям

- **Назначение:** связать функциональные требования этапа 0 с владельцами технической реализации и существующими проверками.
- **Статус:** группировка FR и владельцев дополнена пооперационной трассировкой FR/AC и диапазонов тестов в спецификациях 06.S01–06.S12. Остаток: точные поля DTO/сущностей, event producer/consumer и ссылки на исполняемые тесты/результаты.
- **Источник функционального смысла:** карточки FR-001–FR-062. Настоящий документ не переопределяет FR.

| Группа FR | Функциональная область | Владелец реализации | Основные технические артефакты | Проверки |
|---|---|---|---|---|
| FR-001–004 | Глобальная идентичность и сопоставление организаций | Organization | 11-organization-service.md; 13-domain-entity-contracts.md; organization OpenAPI; Organization DDL | ORG-01–08 |
| FR-005–017 | Сотрудники, пользователи, должности, роли и учётные записи | Workforce & Identity Link; Access Management | 14-workforce-identity-link-service.md; 17-core-services-data-model.md; Workforce/Access OpenAPI; DDL | WFL-01–10; ACM-01–03, ACM-13–ACM-23 |
| FR-018–020 | Договор присоединения и активация участия | Participation & Accession; Tenant Lifecycle | 12-participation-accession-service.md; 17-core-services-data-model.md; Participation/Tenant OpenAPI; DDL | ACC-01–21; TEN-01–09 |
| FR-021–025 | Создание, настройка, состояние и тип тенанта | Tenant Lifecycle | 13-tenant-lifecycle-service.md; 17-core-services-data-model.md; Tenant OpenAPI/DDL | TEN-01–09 |
| FR-026–028 | Предоставление, контроль и отзыв клиентского доступа | Access Management | 15-access-management-service.md; 10-authorization-and-access-matrix.md; Access OpenAPI/DDL; ADR-036/131 | ACM-04–12, ACM-13–ACM-23; OP-11 (запрет доступа ко всей истории после отзыва) |
| FR-029–031 | Настройки, независимый аудит и общие справочники | Владельцы соответствующих функций; Independent Audit | 22-independent-audit-service.md; 27-permission-catalog-proposal.md; 16-nfr-verification-matrix.md | AUD-01–08; минимальный состав справочников по 06.28 |
| FR-032–034, FR-062 | Локальные контрагенты и глобальная связь | Counterparty; Organization | 16-counterparty-service.md; 13-domain-entity-contracts.md; Counterparty OpenAPI/DDL; решения 06.28 | CP-01–14 |
| FR-035–042 | Исполнение процессов, ветвление, формы, запуск, задачи, предметные действия, изоляция | Workflow & Approval; Workspace; Contract | 19-workflow-approval-service.md; 29-workflow-execution-specification.md; 20-workspace-service.md; 17-contract-service.md; Workflow/Workspace/Contract OpenAPI and DDL | WF-01–17; WS-01–07 |
| FR-043–046 | Карточка договора и жизненный цикл | Contract | 17-contract-service.md; 13/14/20 docs; Contract OpenAPI/DDL | CON-01–09, CON-12–CON-32 |
| FR-047 | Регистрация учётной карточки документа | Document Registry; Contract coordinator | 18-document-registry-service.md; 17-contract-service.md; Document Registry/Contract OpenAPI and DDL | DOC-01–DOC-104 |
| FR-048 | Ручной ввод внутреннего номера договора | Contract Service; Participation & Accession Service | 17-contract-service.md; 12-participation-accession-service.md; Contract/Participation OpenAPI | CON-01, CON-10–CON-30, ACC-08–ACC-21 |
| FR-049 | Регистрация внешнего юридического номера | Document Registry | 18-document-registry-service.md; Document Registry OpenAPI/DDL; 24 remaining service test cases | DOC-04–DOC-06, DOC-34–DOC-41, DOC-49–DOC-50, DOC-98–DOC-104 |
| FR-050–051 | Независимые маршруты и решения сторон | Workflow & Approval; Contract | 19-workflow-approval-service.md; 29-workflow-execution-specification.md; 17-contract-service.md; Workflow/Contract OpenAPI and DDL | WF-01–17; CON-05–07 |
| FR-052–055 | Стартовая страница, очередь, исполнение и контекст задач | Workspace; Workflow | 20-workspace-service.md; 19-workflow-approval-service.md; 30-ui-form-and-state-specification.md; Workspace/Workflow OpenAPI and DDL | WS-01–07 |
| FR-056–057 | Внутренние и межорганизационные чаты | Communication; Access Management | 21-communication-service.md; 15-access-management-service.md; 25-event-catalog-and-schemas.md; Communication OpenAPI and DDL | COM-01–09 |
| FR-058–061 | Пользовательские уведомления и повторная доставка | Communication; Independent Audit | 21-communication-service.md; 22-independent-audit-service.md; 25-event-catalog-and-schemas.md; Communication/Audit OpenAPI and DDL | NOT-01–08; AUD-03, AUD-07 |
| FR-062 | Дополнительная связь/поиск локального контрагента | Counterparty; Organization | Counterparty Service specification and API; 06.28 | CP-01–14 |

## 1. Правила использования матрицы

Сквозные проверки всех OpenAPI (синтаксис и ссылки, service identity, корреляция и Actor Context, повтор, обязательные зависимости, согласованность выдачи списков) — API-V01–API-V08 в [06.34](34-api-event-data-verification-plan.md#8-единые-требования-к-http-контрактам). Они дополняют предметные FR/AC тесты. Контрактные проверки событий EVT-V01–EVT-V27 в [06.34](34-api-event-data-verification-plan.md#5-проверки-событий) покрывают версии/формат, ClientGrant, TenantReady, назначения и решения Workflow, уведомления W190/W191/W195, допустимые переходы Contract, все 38 межсервисных payload-контрактов, версии агрегатов, прекращение PENDING/ACTIVE, подтверждённые состояния Account и Tenant.

1. FR остаётся единственным источником функционального объёма и AC.
2. Технические документы конкретизируют способ реализации, не меняя смысл FR.
3. Один предметный объект имеет одного владельца данных; другие сервисы используют API/events и не обращаются к чужой БД.
4. Наличие тест-кейса в таблице не означает, что он автоматизирован или выполнен.
5. Каждый operationId имеет FR/AC и диапазон проверочных сценариев в таблице API соответствующей спецификации; наличие сценария не означает, что тест автоматизирован или выполнен. EventType и producer/consumer связываются отдельно по 06.25/06.34.
6. Замечания, требующие решения Заказчика, остаются открытыми и не закрываются технической интерпретацией.
7. Согласованная базовая матрица ролей фиксируется в 06.27; тесты ACM-13–ACM-23 проверяют её реализацию и специальные объектные ограничения.

## 2. Остаток по трассировке

Для завершения полной трассировки необходимо добавить:
- точные поля request/response DTO и физические/логические поля сущностей для каждого operationId;
- eventType, producer и consumer к каждому межсервисному переходу;
- однозначную связь каждого сценария с исполняемым тестовым методом/файлом;
- результаты запуска предметных contract, security, concurrency и integration/E2E тестов. FR/AC и диапазоны проверочных сценариев для всех 102 operationId уже указаны в API-таблицах соответствующих спецификаций.



## 3. Уточнение трассировки сервисов S09–S12

| Сервис | Подтверждённые API operationId | События каталога 06.25 | Проверки |
|---|---|---|---|
| Workflow & Approval | startApprovalProcess; configureApprovalRouteParticipants; getApprovalProcess; getMyApprovalRoute; submitApprovalDecision | approval.task-created.v1; approval.decision-recorded.v1; approval.route-completed.v1 | WF-01–WF-17 |
| Workspace | getPersonalDashboard; listMyTasks; getTaskContext | Потребляет approval.task-created.v1, approval.decision-recorded.v1, approval.route-completed.v1 | WS-01–WS-07 |
| Communication | listAvailableChats; createChat; getChat; listChatMessages; sendChatMessage; listMyNotifications; markNotificationRead | chat.message-created.v1; notification.created.v1; notification.delivered.v1; потребляет утверждённые события доступа и процессов | COM-01–COM-09; NOT-01–NOT-08 |
| Independent Audit | acceptAuditEvent; queryAuditEvents | Потребляет аудиторские события producer-сервисов; синхронный ACK возвращается из acceptAuditEvent и не является доменным событием | AUD-01–AUD-08 |

События в таблице — проектный каталог. Все 38 межсервисных событий имеют payload-схемы; наличие схемы не подтверждает прохождение producer/consumer испытаний. Полная совместимость и автоматизированные тесты остаются в gate 06.34.

## Уточнение F-03 / ADR-146 (2026-12-19)

На этапе 0 все операции регистрации юридических реквизитов направляются в БД Document Registry организации-владельца договора: Исполнителя для хозяйственного договора, Владельца платформы для присоединения. Владелец и обе стороны определяются сервером через подтверждённый registration-reference, права и действующее основание доступа проверяются до маршрутизации. Организация-регистратор сохраняется для аудита, но не входит в юридический ключ. Глобальный реестр не создаётся; межтенантный поиск, объединение и переход владения относятся к этапу 3. Полный ключ (Заказчик, Исполнитель, вид, юридическая дата, номер либо каноническое «б/н») закрепляется за одним договорным объектом. При совпадении ключа и объекта возвращается существующая запись без нового юридического объекта; при совпадении ключа и другом объекте — 409 EXTERNAL_NUMBER_CONFLICT. Проверка и запись атомарны; конкурентный конфликт разрешается чтением победившей записи. Доступ к существующей записи проверяется повторно; чужие реквизиты не раскрываются. Повтор с тем же Idempotency-Key и телом возвращает исходный результат; новый ключ для того же юридического ключа и объекта возвращает существующий результат (200).
