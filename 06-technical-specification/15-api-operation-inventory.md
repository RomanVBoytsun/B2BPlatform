# 06.15. Каталог API-операций по функциональным требованиям

## Назначение

Каталог обеспечивает трассировку FR к необходимым операциям. Он не задаёт окончательные URL и DTO; эти элементы должны быть оформлены в OpenAPI по [общему стандарту API](07-api-contract-design.md).

| Сервис | Операции, необходимые по функциональному объёму | FR |
|---|---|---|
| Organization | Register identity; get organization; update legal name/address; search by registration key; list match candidates; confirm match; record verification result | FR-001–004, FR-062 |
| Participation & Accession | Register accession agreement with optional internalNumber; updateAccessionAgreement uses Idempotency-Key + If-Match and is owner-only before signing; markAccessionAgreementSigned requires the number and Idempotency-Key + If-Match; get agreement; provide minimal registration reference (getAccessionRegistrationReference) for external legal number validation; confirm effective date/status; activate participation; terminate participation | FR-018–020, FR-048 |
| Tenant Lifecycle | Create-or-get tenant; get tenant; set initial administrator/readiness; change tenant type; change lifecycle state; get placement; request provisioning | FR-021–025 |
| Workforce & Identity Link | Create/list/get/update employee; search/filter employees; create/rename positions; start/end employment; list/get/create User; create/link external Account through Keycloak; change/get Account state; get Keycloak synchronization operation; resolve validated issuer/subject; initiate Keycloak recovery | FR-005–012, FR-014, FR-017 |
| Access Management | List fixed roles/permissions; assign role; revoke role; evaluate permission; grant client access; get grant state; begin revocation; issue permit; release permit; reconcile in-flight operations | FR-013–016, FR-026–028, FR-042 |
| Counterparty | List/search own local cards; create/get/update local fields and 0..N contact persons; link verified global identity; read global details read-only; list linked contracts/documents; consume ClientGrant lifecycle events for read-only ClientFlag projection. Local fields remain private to owner after ClientGrant; one linked card per ownerOrganizationId + OrganizationId | FR-032–034, FR-062, ADR-029/131/132 |
| Contract | List/search with incoming/outgoing scope and filters; create draft with server-derived ownerOrganizationId and optional internalNumber; create DRAFT for previously concluded contracts through registerConcludedContract using the same contract.create permission plus owner scope; mandatory date/number only at markContractSigned; only ownerOrganizationId may set/change internalNumber before SIGNED; updateContractDraft uses Idempotency-Key + If-Match; markContractSigned requires a number and Idempotency-Key + If-Match; provide minimal registration reference (getContractRegistrationReference) for external legal number validation; register DocumentCard for contract (registerDocumentForContract, FR-047); link/unlink existing Document Card; list linked Document Cards; submit for approval; apply confirmed Workflow result; complete; cancel; get history | FR-043–048 |
| Document Registry | Create DocumentCard (Contract coordinates FR-047); get/list/search; register/list party-specific external legal numbers for both supported contract types; verify document-card reference; validate both target parties through owner service reference APIs | FR-045, FR-047, FR-049 |
| Workflow & Approval | OpenAPI operations: startApprovalProcess; configureApprovalRouteParticipants (own route only, before activation); getApprovalProcess; getMyApprovalRoute; submitApprovalDecision. Route closure, result publication to Contract and task publication are internal state transitions/events, not separate public endpoints. | FR-035–042, FR-050–051 |
| Workspace | OpenAPI operations: getPersonalDashboard; listMyTasks; getTaskContext. Task projection refresh is event-driven/internal processing, not a separate public endpoint in the current OpenAPI draft. | FR-052–055 |
| Communication | OpenAPI operations: listAvailableChats; createChat; getChat; listChatMessages; sendChatMessage; listMyNotifications; markNotificationRead. Notification creation and retry are event-driven/internal processing, not separate public endpoints in the current OpenAPI draft. | FR-056–061 |
| Independent Audit | OpenAPI operations: acceptAuditEvent; queryAuditEvents. Durable acceptance response is part of acceptAuditEvent; a separate acknowledge endpoint is not defined in the current OpenAPI draft. | FR-030 |

## Обязательные свойства каждой операции

Каждая строка должна быть развёрнута в OpenAPI с:
- method/path/operationId;
- входной и выходной схемой;
- auth, permissions и scope;
- кодами ошибок;
- идемпотентностью и конкурентностью;
- локальной транзакцией и Outbox-событием;
- аудитом;
- позитивным и негативным тестом.

## Ограничения

- Не создавать CRUD, не покрытый FR.
- Не выдавать операции другого сервиса через прямой доступ к его БД.
- Внутренние API provisioning и audit не публиковать через Caddy.
- Операции с клиентским доступом принадлежат Access Management; локальный признак «Клиент» должен оставаться согласованным с ClientGrant и не быть самостоятельным альтернативным механизмом доступа.
- Итоговый статус договора принадлежит Contract Service, а исполнение шагов — Workflow & Approval.

A-04: Document Registry — reserveContractLegalNumbers (PUT internal legal-number-reservations/{operationId}), settleContractLegalNumbers (PUT internal legal-number-reservations/{operationId}/settlement); service-only. Contract creation endpoints return DRAFT; markContractSigned orchestrates reserve/settle.
