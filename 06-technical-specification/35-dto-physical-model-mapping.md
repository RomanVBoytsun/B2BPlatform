# 06.35. Матрица соответствия DTO и физической модели PostgreSQL

[← К техническому заданию](README.md)

- **Статус:** нормативная cross-reference к активным сервисным DDL drafts раздела 06.
- **Назначение:** связать DTO/API-контракты с таблицами и физическими колонками, не дублируя OpenAPI и SQL.
- **Граница:** документ описывает проектируемую физическую модель. Он не утверждает, что EF Core migrations или код уже реализованы.

## 1. Правила трассировки

1. HTTP request/response DTO и их поля определяются соответствующими OpenAPI 3.1 schema; список операций приведён в [06.31](31-fr-technical-traceability-matrix.md).
2. Физическая колонка, SQL-тип, NULL/NOT NULL, DEFAULT, PK/FK/UNIQUE/CHECK и индексы определяются только активным DDL соответствующего сервиса из каталога ниже.
3. Поле DTO, отсутствующее в DDL, требует явной классификации: вычисляемое, проекционное, серверное, принадлежащее другому сервису либо дефект покрытия. Оно не добавляется в таблицу без изменения владельца/контракта и согласованного ADR.
4. Имена JSON camelCase отображаются в SQL snake_case по точному преобразованию, если таблица/сервис не указывает специальное отображение. JSON payload и snapshot поля могут храниться в JSONB и не раскладываются на колонки без прямого требования.
5. Межсервисные идентификаторы хранятся как значения/ссылки без межбазовых FK. Каждый сервис изменяет только собственные таблицы.
6. При расхождении OpenAPI и DDL это дефект документации: исправляются оба артефакта в одном изменении; нельзя самостоятельно добавлять колонку в реализации.

## 2. Активные физические таблицы и поля

### Organization

**`organization`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `organization_id` | uuid PRIMARY KEY |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |
| `subject_type` | text NOT NULL |
| `country_code` | char(2) NOT NULL |
| `registration_key` | varchar(20) NOT NULL |
| `inn` | varchar(12) NOT NULL |
| `legal_name` | text NOT NULL |
| `legal_address` | text NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |

**`identity_registration_request`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `registration_request_id` | uuid PRIMARY KEY |
| `subject_type` | text NOT NULL |
| `country_code` | char(2) NOT NULL |
| `registration_key` | varchar(20) NOT NULL |
| `inn` | varchar(12) NOT NULL |
| `legal_name` | text NOT NULL |
| `legal_address` | text NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |

**`identity_verification`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `verification_id` | uuid PRIMARY KEY |
| `registration_request_id` | uuid NOT NULL |
| `REFERENCES` | app.identity_registration_request(registration_request_id) ON DELETE RESTRICT |
| `result` | text NOT NULL CHECK (result IN ('PASSED', 'FAILED')) |
| `responsible_user_id` | uuid NOT NULL |
| `checked_at` | timestamptz NOT NULL DEFAULT now() |

**`identity_match_decision`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `decision_id` | uuid PRIMARY KEY |
| `registration_request_id` | uuid NOT NULL |
| `REFERENCES` | app.identity_registration_request(registration_request_id) ON DELETE RESTRICT |
| `decision_type` | text NOT NULL |
| `matched_organization_id` | uuid |
| `REFERENCES` | app.organization(organization_id) ON DELETE RESTRICT |
| `resulting_organization_id` | uuid |
| `REFERENCES` | app.organization(organization_id) ON DELETE RESTRICT |
| `responsible_user_id` | uuid NOT NULL |
| `decided_at` | timestamptz NOT NULL DEFAULT now() |

### Participation & Accession

**`accession_agreement`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `accession_agreement_id` | uuid PRIMARY KEY |
| `owner_organization_id` | uuid NOT NULL |
| `joining_counterparty_id` | uuid NOT NULL |
| `joining_registration_key` | text NOT NULL |
| `joining_organization_id` | uuid NULL |
| `internal_number` | text |
| `conclusion_date` | date |
| `signed_at` | timestamptz |
| `effective_date` | date NOT NULL |
| `termination_date` | date |
| `state` | text NOT NULL DEFAULT 'REGISTERED' |
| `registered_at` | timestamptz NOT NULL DEFAULT now() |
| `version` | integer NOT NULL DEFAULT 1 CHECK (version > 0) |
| `terminated_at` | timestamptz |

**`participation`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `participation_id` | uuid PRIMARY KEY |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |
| `organization_id` | uuid NOT NULL |
| `accession_agreement_id` | uuid NOT NULL |
| `REFERENCES` | app.accession_agreement(accession_agreement_id) ON DELETE RESTRICT |
| `participation_type` | text NOT NULL CHECK (participation_type = 'USER') |
| `state` | text NOT NULL DEFAULT 'PENDING' |
| `effective_from` | date NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `effective_to` | date |
| `activated_at` | timestamptz |
| `terminated_at` | timestamptz |

### Tenant Lifecycle

**`tenant`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `tenant_id` | uuid PRIMARY KEY |
| `organization_id` | uuid NOT NULL UNIQUE |
| `tenant_type` | text NOT NULL CHECK (tenant_type IN ('OWNER', 'CLIENT', 'USER')) |
| `tenant_state` | text NOT NULL CHECK (tenant_state IN ('CREATING', 'ACTIVE', 'TERMINATED', 'DECOMMISSIONED')) |
| `setup_state` | text NOT NULL DEFAULT 'NOT_STARTED' |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |
| `activated_at` | timestamptz |
| `terminated_at` | timestamptz |
| `decommissioned_at` | timestamptz |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |


**`tenant_database_placement`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `placement_id` | uuid PRIMARY KEY |
| `tenant_id` | uuid NOT NULL |
| `organization_id` | uuid NOT NULL |
| `service_id` | varchar(32) NOT NULL |
| `database_name` | varchar(63) NOT NULL UNIQUE |
| `placement_state` | text NOT NULL |
| `last_operation_id` | uuid NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |


**`provisioning_operation`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `operation_id` | uuid PRIMARY KEY |
| `tenant_id` | uuid NOT NULL REFERENCES app.tenant(tenant_id) ON DELETE RESTRICT |
| `state` | text NOT NULL CHECK (state IN ('ACCEPTED', 'RUNNING', 'SUCCEEDED', 'FAILED')) |
| `started_at` | timestamptz NOT NULL DEFAULT now() |
| `completed_at` | timestamptz |
| `failure_code` | text |
| `idempotency_record_id` | uuid UNIQUE |

Специализированные записи подготовки типа, длительных команд и Recovery Control DB — [06.03.05. Модель данных Tenant Lifecycle Service](06.03-data-models/06.03.05-tenant-lifecycle-service.md).

### Workforce & Identity Link

**`person`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `person_id` | uuid PRIMARY KEY |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |

**`employee`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `employee_id` | uuid PRIMARY KEY |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |
| `organization_id` | uuid NOT NULL |
| `surname` | text NOT NULL |
| `given_name` | text NOT NULL |
| `patronymic` | text |
| `email` | text NOT NULL |
| `phone` | text NOT NULL |
| `person_id` | uuid REFERENCES app.person(person_id) ON DELETE RESTRICT |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |

**`position`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `position_id` | uuid PRIMARY KEY |
| `organization_id` | uuid NOT NULL |
| `name` | text NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |

**`employment`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `employment_id` | uuid PRIMARY KEY |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |
| `employee_id` | uuid NOT NULL |
| `organization_id` | uuid NOT NULL |
| `position_id` | uuid NOT NULL |
| `effective_from` | date NOT NULL |
| `effective_to` | date |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `REFERENCES` | app.employee(organization_id, employee_id) ON DELETE RESTRICT |
| `REFERENCES` | app.position(organization_id, position_id) ON DELETE RESTRICT |

**`platform_user`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `user_id` | uuid PRIMARY KEY |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |

**`user_person_link`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `user_person_link_id` | uuid PRIMARY KEY |
| `user_id` | uuid NOT NULL REFERENCES app.platform_user(user_id) ON DELETE RESTRICT |
| `person_id` | uuid NOT NULL REFERENCES app.person(person_id) ON DELETE RESTRICT |
| `linked_at` | timestamptz NOT NULL DEFAULT now() |

**`account_reference`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `account_reference_id` | uuid PRIMARY KEY |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |
| `person_id` | uuid NOT NULL REFERENCES app.person(person_id) ON DELETE RESTRICT |
| `external_account_id` | text NOT NULL |
| `account_state` | text NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |
| `terminated_at` | timestamptz |

**`external_identity_link`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `identity_link_id` | uuid PRIMARY KEY |
| `user_id` | uuid NOT NULL REFERENCES app.platform_user(user_id) ON DELETE RESTRICT |
| `issuer` | text NOT NULL |
| `subject` | text NOT NULL |
| `account_reference_id` | uuid REFERENCES app.account_reference(account_reference_id) ON DELETE RESTRICT |
| `linked_at` | timestamptz NOT NULL DEFAULT now() |

### Access Management

**`permission`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `permission_code` | text PRIMARY KEY |
| `resource_code` | text NOT NULL |
| `action_code` | text NOT NULL |
| `description` | text NOT NULL |

**`role`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `role_code` | text PRIMARY KEY |
| `role_name` | text NOT NULL |
| `role_scope` | text NOT NULL DEFAULT 'SYSTEM' |
| `is_system` | boolean NOT NULL DEFAULT true CHECK (is_system) |

**`role_permission`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `role_code` | text NOT NULL REFERENCES app.role(role_code) ON DELETE RESTRICT |
| `permission_code` | text NOT NULL REFERENCES app.permission(permission_code) ON DELETE RESTRICT |

**`role_assignment`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `role_assignment_id` | uuid PRIMARY KEY |
| `organization_id` | uuid NOT NULL |
| `user_id` | uuid NOT NULL |
| `role_code` | text NOT NULL REFERENCES app.role(role_code) ON DELETE RESTRICT |
| `assigned_by_user_id` | uuid NOT NULL |
| `state` | text NOT NULL CHECK (state IN ('PENDING_AUDIT', 'ACTIVE', 'REVOKING', 'REVOKED')) |
| `assigned_at` | timestamptz NOT NULL DEFAULT now() |
| `audit_acknowledged_at` | timestamptz |
| `revocation_started_at` | timestamptz |
| `revocation_audit_acknowledged_at` | timestamptz |
| `revoked_at` | timestamptz |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |
| `AND` | revocation_started_at IS NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL) |
| `AND` | revocation_started_at IS NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL) |
| `AND` | revocation_started_at IS NOT NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL) |
| `AND` | revocation_started_at IS NOT NULL AND revocation_audit_acknowledged_at IS NOT NULL AND revoked_at IS NOT NULL |
| `AND` | audit_acknowledged_at <= revocation_started_at |
| `AND` | revocation_started_at <= revocation_audit_acknowledged_at |
| `AND` | revocation_audit_acknowledged_at <= revoked_at) |

**`client_grant`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `client_grant_id` | uuid PRIMARY KEY |
| `executor_organization_id` | uuid NOT NULL |
| `client_organization_id` | uuid NOT NULL |
| `contract_basis_id` | uuid NOT NULL |
| `state` | text NOT NULL CHECK (state IN ('PENDING_AUDIT', 'ACTIVE', 'REVOKING', 'REVOKED')) |
| `access_version` | bigint NOT NULL DEFAULT 1 CHECK (access_version > 0) |
| `granted_by_user_id` | uuid NOT NULL |
| `granted_at` | timestamptz NOT NULL DEFAULT now() |
| `audit_acknowledged_at` | timestamptz |
| `revocation_started_at` | timestamptz |
| `revocation_audit_acknowledged_at` | timestamptz |
| `revoked_at` | timestamptz |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |
| `AND` | revocation_started_at IS NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL) |
| `AND` | revocation_started_at IS NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL) |
| `AND` | revocation_started_at IS NOT NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL) |
| `AND` | revocation_started_at IS NOT NULL AND revocation_audit_acknowledged_at IS NOT NULL AND revoked_at IS NOT NULL |
| `AND` | audit_acknowledged_at <= revocation_started_at |
| `AND` | revocation_started_at <= revocation_audit_acknowledged_at |
| `AND` | revocation_audit_acknowledged_at <= revoked_at) |

**`operation_permit`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `operation_id` | uuid PRIMARY KEY |
| `client_grant_id` | uuid NOT NULL REFERENCES app.client_grant(client_grant_id) ON DELETE RESTRICT |
| `access_version` | bigint NOT NULL |
| `caller_service_id` | text NOT NULL |
| `operation_kind` | text NOT NULL |
| `state` | text NOT NULL CHECK (state IN ('ACQUIRED', 'RELEASED')) |
| `acquired_at` | timestamptz NOT NULL DEFAULT now() |
| `released_at` | timestamptz |
| `reconciliation_state` | text NOT NULL DEFAULT 'NOT_REQUIRED' |
| `reconciled_at` | timestamptz |
| `reconciliation_evidence_id` | text |

### Counterparty

**`local_counterparty`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `counterparty_id` | uuid PRIMARY KEY |
| `owner_organization_id` | uuid NOT NULL |
| `organization_id` | uuid |
| `local_name` | text NOT NULL |
| `country_code` | text NOT NULL |
| `registration_numbers` | jsonb NOT NULL DEFAULT '[]'::jsonb |
| `legal_address` | text |
| `postal_address` | text |
| `interaction_description` | text |
| `responsible_employee_id` | uuid |
| `internal_comment` | text |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |

**`contact_person`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `contact_person_id` | uuid PRIMARY KEY |
| `counterparty_id` | uuid NOT NULL |
| `REFERENCES` | app.local_counterparty(counterparty_id) ON DELETE RESTRICT |
| `full_name` | text NOT NULL CHECK (char_length(btrim(full_name)) > 0) |
| `position_title` | text |
| `phone` | text |
| `email` | text |
| `comment` | text |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |

**`counterparty_contract_reference`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `counterparty_contract_reference_id` | uuid PRIMARY KEY |
| `counterparty_id` | uuid NOT NULL |
| `REFERENCES` | app.local_counterparty(counterparty_id) ON DELETE RESTRICT |
| `contract_id` | uuid NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |

**`counterparty_document_reference`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `counterparty_document_reference_id` | uuid PRIMARY KEY |
| `counterparty_id` | uuid NOT NULL |
| `REFERENCES` | app.local_counterparty(counterparty_id) ON DELETE RESTRICT |
| `document_card_id` | uuid NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |

**`client_grant_projection`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `owner_organization_id` | uuid NOT NULL |
| `client_organization_id` | uuid NOT NULL |
| `grant_id` | uuid NOT NULL |
| `grant_state` | text NOT NULL CHECK (grant_state IN ('PENDING_AUDIT', 'ACTIVE', 'REVOKING', 'REVOKED')) |
| `access_version` | bigint NOT NULL CHECK (access_version > 0) |
| `aggregate_version` | bigint NOT NULL CHECK (aggregate_version > 0) |
| `source_event_id` | uuid NOT NULL |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |

### Contract

**`contract`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `contract_id` | uuid PRIMARY KEY |
| `contract_type` | text NOT NULL CHECK (contract_type = 'TRANSPORT_ORGANIZATION') |
| `internal_number` | text |
| `owner_organization_id` | uuid NOT NULL |
| `name` | text NOT NULL |
| `subject` | text NOT NULL |
| `conclusion_date` | date |
| `registration_date` | date |
| `effective_date` | date |
| `valid_from` | date NOT NULL |
| `valid_to` | date |
| `actual_termination_date` | date |
| `status` | text NOT NULL CHECK (status IN ('DRAFT','ON_APPROVAL','APPROVED','SIGNED','COMPLETED','CANCELLED')) |
| `signed_at` | timestamptz |
| `customer_counterparty_id` | uuid NOT NULL |
| `customer_organization_id` | uuid NULL |
| `executor_organization_id` | uuid NOT NULL |
| `contract_version` | integer NOT NULL DEFAULT 1 CHECK (contract_version > 0) |
| `approval_revision` | integer NOT NULL DEFAULT 1 CHECK (approval_revision > 0) |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |

**`contract_party`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `contract_party_id` | uuid PRIMARY KEY |
| `contract_id` | uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT |
| `party_organization_id` | uuid NULL |
| `party_counterparty_id` | uuid NULL; обязательно для CUSTOMER |
| `party_role` | text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')) |
| `created_at` | timestamptz NOT NULL DEFAULT now() |

**`contract_party_snapshot`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `snapshot_id` | uuid PRIMARY KEY |
| `contract_id` | uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT |
| `party_role` | text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')) |
| `snapshot_data` | jsonb NOT NULL |
| `captured_at` | timestamptz NOT NULL |
| `AND` | snapshot_data ?& ARRAY['organizationId','subjectType','countryCode','registrationKey','inn','legalName','legalAddress'] |
| `AND` | (jsonb_typeof(snapshot_data->'organizationId') = 'string' OR (party_role = 'CUSTOMER' AND jsonb_typeof(snapshot_data->'organizationId') = 'null')) |
| `AND` | jsonb_typeof(snapshot_data->'subjectType') = 'string' |
| `AND` | snapshot_data->>'subjectType' IN ('LEGAL_ENTITY','SOLE_PROPRIETOR') |
| `AND` | snapshot_data->>'countryCode' = 'RU' |
| `AND` | jsonb_typeof(snapshot_data->'registrationKey') = 'string' |
| `AND` | char_length(btrim(snapshot_data->>'registrationKey')) > 0 |
| `AND` | jsonb_typeof(snapshot_data->'inn') = 'string' |
| `AND` | char_length(btrim(snapshot_data->>'inn')) > 0 |
| `AND` | jsonb_typeof(snapshot_data->'legalName') = 'string' |
| `AND` | char_length(btrim(snapshot_data->>'legalName')) > 0 |
| `AND` | jsonb_typeof(snapshot_data->'legalAddress') = 'string' |
| `AND` | char_length(btrim(snapshot_data->>'legalAddress')) > 0 |
| `AND` | snapshot_data - ARRAY['organizationId','subjectType','countryCode','registrationKey','inn','legalName','legalAddress'] = '{}'::jsonb |

**`contract_representative`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `representative_id` | uuid PRIMARY KEY |
| `contract_id` | uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT |
| `party_role` | text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')) |
| `representative_data` | jsonb NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |

**`contract_signatory`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `signatory_id` | uuid PRIMARY KEY |
| `contract_id` | uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT |
| `party_role` | text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')) |
| `signatory_data` | jsonb NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |

**`contract_terms`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `contract_id` | uuid PRIMARY KEY REFERENCES app.contract(contract_id) ON DELETE RESTRICT |
| `subject` | text NOT NULL CHECK (char_length(btrim(subject)) > 0) |
| `main_conditions` | text NOT NULL CHECK (char_length(btrim(main_conditions)) > 0) |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |

**`contract_responsible`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `contract_id` | uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT |
| `party_role` | text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')) |
| `employee_id` | uuid NOT NULL |
| `assigned_at` | timestamptz NOT NULL DEFAULT now() |

**`contract_document_reference`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `contract_document_reference_id` | uuid PRIMARY KEY |
| `contract_id` | uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT |
| `document_card_id` | uuid NOT NULL |
| `linked_by_user_id` | uuid NOT NULL |
| `linked_at` | timestamptz NOT NULL DEFAULT now() |

**`contract_history`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `history_id` | uuid PRIMARY KEY |
| `contract_id` | uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT |
| `change_type` | text NOT NULL |
| `previous_status` | text |
| `new_status` | text |
| `initiated_by_user_id` | uuid NOT NULL |
| `operation_id` | uuid NOT NULL |
| `occurred_at` | timestamptz NOT NULL DEFAULT now() |
| `change_context` | jsonb |

### Document Registry

**`document_card`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `document_id` | uuid NOT NULL |
| `document_type` | text |
| `document_number` | text |
| `document_date` | date |
| `author_sender` | text |
| `owner_organization_id` | uuid NOT NULL |
| `status` | text |
| `responsible_employee_id` | uuid |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |

**`external_legal_number` — юридическая идентичность**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `external_number_id` | uuid PRIMARY KEY |
| `registered_object_type` | text NOT NULL CHECK (TRANSPORT_ORGANIZATION / ACCESSION_AGREEMENT) |
| `registered_object_id` | uuid NOT NULL |
| `document_type` | text NOT NULL |
| `customer_registration_key` | text NOT NULL |
| `customer_organization_id` | uuid NULL |
| `executor_organization_id` | uuid NOT NULL |
| `conclusion_date` | date NOT NULL |
| `external_number` | text NOT NULL; explicit б/н canonicalized |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| UNIQUE | customer + executor + document_type + conclusion_date + external_number |

**`external_legal_number_registration` — факт регистрации стороны**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `registration_id` | uuid PRIMARY KEY |
| `external_number_id` | uuid NOT NULL FK external_legal_number |
| `registering_organization_id` | uuid NOT NULL |
| `source` | text NOT NULL |
| `external_number_date` | date NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| UNIQUE | external_number_id + registering_organization_id |

### Workflow & Approval
**`process_definition`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `process_definition_code` | text NOT NULL, часть PK |
| `process_definition_version` | integer NOT NULL CHECK (> 0), часть PK |
| `definition_state` | text NOT NULL: DRAFT/PUBLISHED/RETIRED |
| `definition_hash` | text NULL до публикации |
| `published_at` | timestamptz NULL только для DRAFT |

**`process_step_definition`** — шаги неизменяемой версии определения: code/version, `step_definition_code`, `step_type_code`, положительный `step_type_version`, `execution_mode`, `decision_policy_code`, `assignment_policy_code`; составной FK на process_definition.

**`process_transition_definition`** — переходы графа определения: `transition_definition_id`, code/version, from/to step code, `transition_type` (SEQUENTIAL/PARALLEL/CONDITIONAL), nullable `condition_code`, nullable `condition_version`, `priority`. CONDITIONAL требует непустые condition_code и положительную condition_version; остальные типы не допускают эти поля.

**`process_transition_execution`** — результат исполнения перехода: `transition_execution_id`, `process_instance_id`, process definition code/version, `transition_definition_id`, `from_step_id`, nullable `to_step_id`, `evaluation_outcome`, nullable `condition_result`, `evaluated_at`. Составные FK фиксируют принадлежность перехода и обоих шагов одной версии/экземпляру; SELECTED требует to_step_id.


**`process_instance`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `process_instance_id` | uuid PRIMARY KEY |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |
| `contract_id` | uuid NOT NULL |
| `approval_revision` | integer NOT NULL |
| `process_definition_code` | text NOT NULL, FK на process_definition |
| `process_definition_version` | integer NOT NULL CHECK (> 0), FK на process_definition |
| `state` | text NOT NULL |
| `started_by_user_id` | uuid NOT NULL |
| `started_at` | timestamptz NOT NULL DEFAULT now() |
| `completed_at` | timestamptz |
| `outcome` | text |

**`process_route`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `route_id` | uuid PRIMARY KEY |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |
| `process_instance_id` | uuid NOT NULL |
| `REFERENCES` | app.process_instance (process_instance_id) ON DELETE RESTRICT |
| `organization_id` | uuid NOT NULL |
| `route_state` | text NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `completed_at` | timestamptz |

**`process_step`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `step_id` | uuid PRIMARY KEY |
| `version` | bigint NOT NULL DEFAULT 1 CHECK (version > 0) |
| `route_id` | uuid NOT NULL |
| `process_instance_id` | uuid NOT NULL |
| `process_definition_code` | text NOT NULL, FK с process_instance |
| `process_definition_version` | integer NOT NULL, FK с process_instance |
| `step_definition_code` | text NOT NULL, FK на process_step_definition |
| `sequence_number` | integer NOT NULL |
| `parallel_group` | text |
| `assigned_user_id` | uuid NOT NULL |
| `assigned_role_code` | text |
| `state` | text NOT NULL |
| `opened_at` | timestamptz |
| `closed_at` | timestamptz |
| `REFERENCES` | app.process_route (route_id, process_instance_id) ON DELETE RESTRICT |
| `OR` | (step_definition_code = 'PARTY_APPROVAL' AND sequence_number = 2 AND parallel_group IS NULL) |

**`approval_decision`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `decision_id` | uuid PRIMARY KEY |
| `step_id` | uuid NOT NULL |
| `process_instance_id` | uuid NOT NULL |
| `contract_id` | uuid NOT NULL |
| `decision_type` | text NOT NULL |
| `participant_user_id` | uuid NOT NULL |
| `comment` | text |
| `decided_at` | timestamptz NOT NULL DEFAULT now() |
| `REFERENCES` | app.process_step (step_id, process_instance_id) ON DELETE RESTRICT |
| `REFERENCES` | app.process_instance (process_instance_id, contract_id) ON DELETE RESTRICT |

### Workspace

**`task_projection`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `task_id` | uuid PRIMARY KEY |
| `source_step_id` | uuid NOT NULL |
| `process_instance_id` | uuid NOT NULL |
| `contract_id` | uuid NOT NULL |
| `organization_id` | uuid NOT NULL |
| `assigned_user_id` | uuid |
| `assigned_role_code` | text |
| `task_state` | text NOT NULL |
| `title` | text |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `updated_at` | timestamptz NOT NULL DEFAULT now() |
| `source_version` | bigint NOT NULL |

### Communication

**`chat`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `chat_id` | uuid PRIMARY KEY |
| `chat_type` | text NOT NULL |
| `owner_organization_id` | uuid |
| `executor_organization_id` | uuid |
| `client_organization_id` | uuid |
| `client_grant_id` | uuid |
| `state` | text NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |
| `AND` | executor_organization_id IS NULL AND client_organization_id IS NULL AND client_grant_id IS NULL) OR |
| `AND` | executor_organization_id IS NOT NULL AND client_organization_id IS NOT NULL |
| `AND` | executor_organization_id <> client_organization_id AND client_grant_id IS NOT NULL) |

**`chat_participant`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `chat_id` | uuid NOT NULL REFERENCES app.chat (chat_id) ON DELETE RESTRICT |
| `organization_id` | uuid NOT NULL |
| `user_id` | uuid NOT NULL |
| `membership_state` | text NOT NULL |
| `joined_at` | timestamptz NOT NULL DEFAULT now() |
| `left_at` | timestamptz |
| `OR` | (membership_state IN ('LEFT', 'REMOVED') AND left_at IS NOT NULL AND left_at >= joined_at) |

**`chat_message`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `message_id` | uuid PRIMARY KEY |
| `chat_id` | uuid NOT NULL REFERENCES app.chat (chat_id) ON DELETE RESTRICT |
| `sender_user_id` | uuid NOT NULL |
| `sender_organization_id` | uuid NOT NULL |
| `message_sequence` | bigint NOT NULL |
| `text_body` | text NOT NULL |
| `created_at` | timestamptz NOT NULL DEFAULT now() |

**`notification`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `notification_id` | uuid PRIMARY KEY |
| `recipient_user_id` | uuid NOT NULL |
| `category` | text NOT NULL |
| `source_reference` | text NOT NULL |
| `importance` | text NOT NULL |
| `relevance` | text |
| `delivery_state` | text NOT NULL |
| `occurred_at` | timestamptz NOT NULL |
| `delivered_at` | timestamptz |
| `read_at` | timestamptz |
| `processed_state` | text NOT NULL DEFAULT 'PENDING' |
| `processed_at` | timestamptz |
| `OR` | (processed_state = 'PROCESSED' AND processed_at IS NOT NULL) |

### Independent Audit

**`audit_event`**

| Физическая колонка | SQL-тип и ограничение |
|---|---|
| `audit_event_id` | uuid PRIMARY KEY |
| `event_id` | uuid NOT NULL UNIQUE |
| `producer_service_id` | text NOT NULL CHECK (char_length(btrim(producer_service_id)) > 0) |
| `category` | text NOT NULL CHECK (category IN ( |
| `actor_reference` | text NOT NULL CHECK (char_length(btrim(actor_reference)) > 0) |
| `organization_id` | uuid NOT NULL |
| `object_type` | text NOT NULL CHECK (char_length(btrim(object_type)) > 0) |
| `object_id` | uuid NOT NULL |
| `occurred_at` | timestamptz NOT NULL |
| `operation_id` | uuid NOT NULL |
| `correlation_id` | uuid NOT NULL |
| `result` | text NOT NULL CHECK (char_length(btrim(result)) > 0) |
| `accepted_at` | timestamptz NOT NULL DEFAULT now() |


## 3. Индексы и ограничения

Полный перечень PK, FK, UNIQUE, CHECK, partial/functional indexes, триггеров и функций остаётся в соответствующем активном SQL-файле. Эта матрица намеренно не пересказывает выражения ограничений: ссылка на исходный DDL является нормативной, чтобы избежать расхождения копий. Проверка выполнения 12 активных DDL на PostgreSQL 18.7 ранее пройдена; это не подтверждает EF Core Migration Bundle или upgrade path.

## 4. Связь с API и тестированием

- DTO schema и operationId: [06.31, раздел 5](31-fr-technical-traceability-matrix.md).
- EventType, producer, consumer и payload schema: [06.31, раздел 4](31-fr-technical-traceability-matrix.md).
- FR/AC и диапазоны проверок: сервисные спецификации S01–S12, [06.34](34-api-event-data-verification-plan.md) и [06.24](24-remaining-service-test-cases.md).
- Фактическая привязка к исполняемым тестовым методам появится вместе с исходным кодом и не может быть подтверждена до реализации.

## 5. Критерий изменения

Изменение DTO-поля, типа, nullable, владельца или поведения требует проверки соответствующей колонки/ограничения и обратной совместимости. Изменение DDL требует синхронного обновления OpenAPI/DTO, [06.31](31-fr-technical-traceability-matrix.md), миграционного описания и тестовых сценариев. Для межсервисного изменения дополнительно проверяются producer/consumer и JSON Schema. Не допускается обновлять только один слой контракта.

A-01: Contract.customerCounterpartyId → customer_counterparty_id (NOT NULL, owner scope); AccessionAgreement.joiningCounterpartyId → joining_counterparty_id (NOT NULL); nullable глобальные ID в физических договорных строках фиксируют состояние при регистрации, DTO чтения разрешают актуальную связь через Counterparty. ExternalLegalNumber.customer_registration_key → text NOT NULL из авторитетного registration-reference; уникальный юридический ключ не зависит от nullable organization_id.

A-02: триггер trg_participation_signed_basis перед INSERT или UPDATE OF state, accession_agreement_id для ACTIVE проверяет локальную подписанную запись REGISTERED (signed_at, internal_number, conclusion_date и отсутствие прекращения) под блокировкой договора. Наступление effective_date, актуальная идентичность, готовность и ACK проверяются сервисом. Столбцы и состояния не добавляются.

A-03: conclusionDate → contract.conclusion_date (DATE nullable до подписания, NOT NULL по ck_contract_signed_conclusion_date при SIGNED/COMPLETED), signedAt → signed_at (TIMESTAMPTZ, генерируется сервером). trg_contract_signed_number_immutability допускает изменение conclusion_date в ON_APPROVAL/APPROVED при неизменном approval_revision, запрещает после SIGNED; другие согласованные поля заморожены.

**A-04.** Сценарий создания (creation_mode) назначается сервером неизменяемо: NEW (новый договор) либо CONCLUDED (ранее заключённый вне платформы). Обе команды создают только DRAFT. Единая команда markContractSigned с contract.mark_signed и scope владельца допускает DRAFT → SIGNED только для CONCLUDED, APPROVED → SIGNED только для NEW. При наличии предварительно указанных внешних номеров обязательны атомарная проверка и резервирование всех юридических ключей в авторитетной БД Document Registry до SIGNED; при конфликте или недоступности до подтверждения резервирования исходное состояние сохраняется. Отсутствие номера допустимо, явное «б/н» входит в ключ. Предварительный список proposedExternalNumbers (proposed_external_numbers JSONB: externalNumber, source, externalNumberDate) изменяется владельцем с contract.update + document.register до SIGNED; при создании contract.create + document.register. После согласования изменение предварительных номеров/даты/внутреннего номера не сбрасывает решения. Фиксация выполняется владельцем с contract.mark_signed (и document.register при наличии списка). Авторитетный резерв принадлежит Document Registry; Contract хранит долговечную операцию фиксации; прямого межбазового доступа нет.

A-04: creationMode → contract.creation_mode (неизменяемо); proposedExternalNumbers → contract.proposed_external_numbers; operationId → contract_signing_operation.operation_id / legal_number_reservation.operation_id, contractVersion → contract_version, conclusionDate → conclusion_date; Registry request payload → request_payload; outcome → state; резервные ключи → external_legal_number.reservation_id. Полный перечень в 06.17/06.18. API reserveContractLegalNumbers и settleContractLegalNumbers только serviceAuth.

## Сверка 6.2.4 — порядок и исходный реестр

Инвентаризация: 12 сервисных OpenAPI, 106 HTTP-операций (поля DTO operationId не учитываются), 40 файлов JSON Schema событий, включая общий envelope. JSON Schema событий не заменяют HTTP DTO. Активность SQL определяется каталогом DDL, а не наличием файла в Git.

| Пакет | Проверяемая область | Статус |
|---|---|---|
| 1 | Organization, Participation, Tenant: идентификаторы, версии, nullable и даты | Первичная сверка HTTP/DDL; открытые вопросы и события |
| 2 | Workforce, Access: членство, Account, permit, версии | Первичная сверка HTTP/DDL; открытые вопросы и события |
| 3 | Counterparty: контакты и ADR-148 | Ожидает |
| 4 | Contract, Registry: ADR-145–147, reserve и settlement | Ожидает |
| 5 | Workflow, Workspace: ревизии, назначения, проекции | Ожидает |
| 6 | Communication, Audit: основания, доставка, категории | Ожидает |
| 7 | Общий envelope, межсервисные идентификаторы и итоговая трассировка | Ожидает |

Критерии: required и nullable проверяются независимо; ограничения формата, enum, диапазона, уникальности и scope сопоставляются с FR/ADR, DTO и активным SQL. Поля запросов, ответов, событий и физические колонки не обязаны совпадать один к одному. Строки REFERENCES и AND в старых таблицах ниже по смыслу являются продолжениями SQL-ограничений, а не колонками; требуется исправить их представление при сверке соответствующего сервиса. Проверка CI не заменяет выполнение DDL и тестов.

### 6.2.4.1 — первичная сверка HTTP DTO / DDL

| Сервис | Подтверждено | Открытый дефект или вопрос |
|---|---|---|
| Organization | UUID, тип субъекта, RU, уникальность country + subject + registration key | DTO не ограничивает registrationKey 20 и inn 12 символами; REJECT в результате отсутствует в DDL; version отсутствует в DTO; проверить FR и контракт конкурентности |
| Participation | agreementId → accession_agreement_id; conclusionDate → conclusion_date; внешние номера принадлежат Registry; tenantId внешний | version договора обязательна (integer); effectiveFrom nullable в DTO и SQL до активации; activatedAt / terminatedAt отражают системные моменты; версия периода bigint; устойчивый контекст операции в app.accession_operation |
| Tenant | Совпадают enum tenant/setup/placement/operation; уникальность организации и пары org/service | Placement не содержит placementId; databaseName optional; проверить технический контракт каталога, ограничения длины serviceId/databaseName и OWNER_PLATFORM basis |

Ограничения Tenant: составной FK (tenant_id, organization_id) на tenant; хронология activated_at <= terminated_at <= decommissioned_at при соответствующих состояниях. Это не колонки. Не изменены enum и обязательность полей без проверки сценариев. JSON Schema событий и runtime SQL ещё не проверены.

### 6.2.4.2 — Workforce и Access Management

| Область | Подтверждено | Открытый вопрос |
|---|---|---|
| Employee / Employment | UUID, nullable personId, даты, составные FK в пределах организации | version отсутствует в DTO при If-Match; employmentState вычисляемый; проверить отсутствие отдельной модели системного членства FR-014 |
| AccountReference | Четыре состояния; partial UNIQUE person_id для ACTIVE/BLOCKED; issuer + subject уникальны | externalAccountId optional в ответе при NOT NULL в DDL: проверить намеренное сокрытие; AccountOperation не имеет отдельной таблицы в данном draft, проверить устойчивую сверку Keycloak |
| RoleAssignment | Enum, bigint version, уникальность текущего назначения org/user/role | organizationId не представлен в DTO; проверить контекст ответа; отмена PENDING_AUDIT без поздней активации требует проверки переходов |
| ClientGrant | Направленная пара, partial UNIQUE, accessVersion и version положительные | revocationAuditAcknowledgedAt отсутствует в DTO; проверить монотонность поколения при новом grant и отмену PENDING_AUDIT; не менять enum изолированно |
| OperationPermit | UUID operationId, локальный FK grant, состояния и reconciliationState совпадают | Добавлен CHECK access_version > 0; проверить связь evidence с подтверждённым исходом, запрет release при неизвестном результате, проверку callerServiceId по токену |

Системное членство, Employment, Account и RoleAssignment не взаимозаменяемы. Отсутствие отдельной таблицы не доказывает отсутствие реализации, но требует явного mapping FR-014. Версия permit относится к поколению конкретного grant, а не к версии строки. Проверить атомарную сериализацию acquire/revoke и отсутствие TTL по ADR-131. JSON Schema событий, миграции и конкурентные тесты не исполнены.

```mermaid
sequenceDiagram
    participant S as Предметный сервис
    participant A as Access Management
    participant D as Access DB
    S->>A: acquire с operationId и expectedAccessVersion
    A->>D: Сериализовать с отзывом и проверить ACTIVE
    alt Поколение совпадает
        A->>D: Записать ACQUIRED
        A-->>S: Permit после commit
        S->>S: Выполнить операцию до известного результата
        S->>A: release после завершения
        A->>D: Зафиксировать RELEASED
    else Отзыв или устаревшая версия
        A-->>S: Отказ без permit
    end
```
