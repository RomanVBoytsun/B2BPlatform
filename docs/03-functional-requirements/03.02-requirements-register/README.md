# 03.02. Реестр функциональных требований

[← 03. Функциональные требования](../README.md)

Реестр содержит **60 функциональных требований этапа 0**, объединённых в **19 функционалов** по направлениям платформы.

Для каждого требования указаны идентификатор (FR), наименование, основание в постановке задачи (W) и статус согласования.

Карточки требований содержат описание функциональности, критерии приёмки и оценку сложности (S/M/L).

Статус определяет согласованную применимость требования в рамках прототипа, а не состояние его реализации.

## Содержание реестра

- [01. Ядро](#group-01) — организации, сотрудники, роли, тенанты, межорганизационный доступ, настройки и аудит.
- [02. Общие функциональные возможности](#group-02) — справочники, контрагенты, бизнес-процессы и договоры.
- [03. Документооборот](#group-03) — документы, их согласование и утверждение.
- [04. Рабочее пространство](#group-04) — личное рабочее пространство, задачи, чаты и уведомления.
- [05. Управление информацией](#group-05) — поиск и универсальные реестры.

<a name="group-01"></a>

## 01. Ядро

### 01.02. Управление организациями

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-001"></a>[FR-001](03.02.01-fr-001.md) | Регистрация глобальной идентичности организации | [W001](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.02-organization-management/02.04.01.02.01-global-organization-register.md#w001), [W002](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.02-organization-management/02.04.01.02.01-global-organization-register.md#w002) | Согласовано |
| <a name="fr-002"></a>[FR-002](03.02.02-fr-002.md) | Ведение юридических и регистрационных сведений организации | [W003](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.02-organization-management/02.04.01.02.02-legal-and-registration-information.md#w003), [W004](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.02-organization-management/02.04.01.02.02-legal-and-registration-information.md#w004) | Согласовано |
| <a name="fr-003"></a>[FR-003](03.02.03-fr-003.md) | Идентификация и сопоставление организаций | [W005](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.02-organization-management/02.04.01.02.03-organization-identification-and-matching.md#w005), [W006](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.02-organization-management/02.04.01.02.03-organization-identification-and-matching.md#w006) | Согласовано |
| <a name="fr-004"></a>[FR-004](03.02.04-fr-004.md) | Контроль достоверности сведений организации | [W008](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.02-organization-management/02.04.01.02.04-information-accuracy-monitoring.md#w008), [W009](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.02-organization-management/02.04.01.02.04-information-accuracy-monitoring.md#w009) | Согласовано |

### 01.03. Сотрудники и должности

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-005"></a>[FR-005](03.02.05-fr-005.md) | Ведение реестра сотрудников | [W010](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.01-employee-register.md#w010), [W011](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.01-employee-register.md#w011), [W012](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.01-employee-register.md#w012), [W013](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.01-employee-register.md#w013), [W014](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.01-employee-register.md#w014), [W015](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.01-employee-register.md#w015), [W016](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.01-employee-register.md#w016) | Согласовано |
| <a name="fr-006"></a>[FR-006](03.02.06-fr-006.md) | Ведение должностей организации | [W017](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.02-positions.md#w017) | Согласовано |
| <a name="fr-007"></a>[FR-007](03.02.07-fr-007.md) | Определение трудовой принадлежности и текущей должности | [W018](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.03-employment-affiliation.md#w018), [W019](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.03-employment-affiliation.md#w019), [W020](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.03-employees-and-positions/02.04.01.03.03-employment-affiliation.md#w020) | Согласовано |

### 01.04. Пользователи, роли и права доступа

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-008"></a>[FR-008](03.02.08-fr-008.md) | Просмотр реестра пользователей | [W022](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.01-user-register.md#w022) | Согласовано |
| <a name="fr-009"></a>[FR-009](03.02.09-fr-009.md) | Создание учётной записи физического лица | [W023](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.02-user-accounts.md#w023) | Согласовано |
| <a name="fr-010"></a>[FR-010](03.02.10-fr-010.md) | Управление состоянием учётной записи | [W025](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.02-user-accounts.md#w025) | Согласовано |
| <a name="fr-012"></a>[FR-012](03.02.11-fr-012.md) | Аутентификация пользователя | [W030](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.03-authentication.md#w030), [W033](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.03-authentication.md#w033) | Согласовано |
| <a name="fr-013"></a>[FR-013](03.02.12-fr-013.md) | Применение предопределённых ролей и разрешений | [W034](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.04-roles-and-permissions.md#w034), [W037](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.04-roles-and-permissions.md#w037) | Согласовано |
| <a name="fr-014"></a>[FR-014](03.02.13-fr-014.md) | Установление и прекращение системной принадлежности | [W038](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.05-user-system-affiliation-to-organization.md#w038), [W039](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.05-user-system-affiliation-to-organization.md#w039), [W041](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.05-user-system-affiliation-to-organization.md#w041) | Согласовано |
| <a name="fr-015"></a>[FR-015](03.02.14-fr-015.md) | Назначение и отзыв ролей пользователя | [W042](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.06-assignments-and-access-rights.md#w042), [W043](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.06-assignments-and-access-rights.md#w043), [W045](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.06-assignments-and-access-rights.md#w045) | Согласовано |
| <a name="fr-016"></a>[FR-016](03.02.15-fr-016.md) | Создание и отзыв пользовательских сессий | [W046](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.07-session-management.md#w046), [W047](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.07-session-management.md#w047), [W049](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.07-session-management.md#w049) | Согласовано |
| <a name="fr-017"></a>[FR-017](03.02.16-fr-017.md) | Восстановление доступа к учётной записи | [W050](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.04-users-roles-and-access-rights/02.04.01.04.08-access-restoration-and-administration.md#w050) | Согласовано |

### 01.06. Присоединение к платформе

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-018"></a>[FR-018](03.02.17-fr-018.md) | Регистрация договора присоединения | [W051](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.06-platform-onboarding/02.04.01.06.01-platform-accession-agreement.md#w051) | Согласовано |
| <a name="fr-019"></a>[FR-019](03.02.18-fr-019.md) | Прекращение договора присоединения | [W052](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.06-platform-onboarding/02.04.01.06.01-platform-accession-agreement.md#w052), [W053](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.06-platform-onboarding/02.04.01.06.01-platform-accession-agreement.md#w053) | Согласовано |
| <a name="fr-020"></a>[FR-020](03.02.19-fr-020.md) | Активация участия организации как Пользователя | [W056](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.06-platform-onboarding/02.04.01.06.02-organization-activation.md#w056), [W057](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.06-platform-onboarding/02.04.01.06.02-organization-activation.md#w057), [W058](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.06-platform-onboarding/02.04.01.06.02-organization-activation.md#w058) | Согласовано |

### 01.07. Управление тенантами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-021"></a>[FR-021](03.02.20-fr-021.md) | Создание тенанта организации | [W061](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.07-tenant-management/02.04.01.07.02-tenant-creation.md#w061) | Согласовано |
| <a name="fr-022"></a>[FR-022](03.02.21-fr-022.md) | Первоначальная настройка рабочего пространства | [W062](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.07-tenant-management/02.04.01.07.03-initial-workspace-configuration.md#w062) | Согласовано |
| <a name="fr-023"></a>[FR-023](03.02.22-fr-023.md) | Управление состоянием тенанта | [W063](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.07-tenant-management/02.04.01.07.04-tenant-lifecycle.md#w063), [W066](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.07-tenant-management/02.04.01.07.04-tenant-lifecycle.md#w066) | Согласовано |
| <a name="fr-024"></a>[FR-024](03.02.23-fr-024.md) | Переход тенанта Клиента в тип «Пользователь» | [W068](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.07-tenant-management/02.04.01.07.04-tenant-lifecycle.md#w068) | Согласовано |
| <a name="fr-025"></a>[FR-025](03.02.24-fr-025.md) | Переход тенанта Пользователя в тип «Клиент» | [W070](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.07-tenant-management/02.04.01.07.04-tenant-lifecycle.md#w070) | Согласовано |

### 01.08. Управление клиентским и гостевым доступом

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-026"></a>[FR-026](03.02.25-fr-026.md) | Предоставление доступа организации-Клиенту | [W074](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.08-client-and-guest-access-management/02.04.01.08.01-client-onboarding.md#w074), [W075](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.08-client-and-guest-access-management/02.04.01.08.01-client-onboarding.md#w075) | Согласовано |
| <a name="fr-027"></a>[FR-027](03.02.26-fr-027.md) | Контроль, отзыв и повторное предоставление клиентского доступа | [W079](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.08-client-and-guest-access-management/02.04.01.08.01-client-onboarding.md#w079), [W080](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.08-client-and-guest-access-management/02.04.01.08.01-client-onboarding.md#w080), [W081](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.08-client-and-guest-access-management/02.04.01.08.01-client-onboarding.md#w081), [W084](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.08-client-and-guest-access-management/02.04.01.08.01-client-onboarding.md#w084) | Согласовано |
| <a name="fr-028"></a>[FR-028](03.02.27-fr-028.md) | Контроль прав пользователей организации-Клиента | [W090](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.08-client-and-guest-access-management/02.04.01.08.02-internal-distribution-of-client-user-access-rights.md#w090) | Согласовано |

### 01.11. Настройки системы

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-029"></a>[FR-029](03.02.28-fr-029.md) | Управление сроком действия служебного приглашения | [W091](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.11-system-settings/02.04.01.11.01-platform-and-organization-settings.md#w091) | Согласовано |

### 01.12. Независимый аудит

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-030"></a>[FR-030](03.02.29-fr-030.md) | Независимый аудит значимых действий | [W094](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.12-independent-audit/02.04.01.12.01-action-audit.md#w094), [W095](../../02-task-statement/02.04-functionality/02.04.01-core/02.04.01.12-independent-audit/02.04.01.12.01-action-audit.md#w095) | Согласовано |

<a name="group-02"></a>

## 02. Общие функциональные возможности

### 02.01. НСИ — нормативно-справочная информация

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-031"></a>[FR-031](03.02.30-fr-031.md) | Использование общесистемных справочников | [W096](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.01-reference-data/02.04.02.01.01-internal-reference-data.md#w096) | Согласовано |

### 02.02. Управление контрагентами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-032"></a>[FR-032](03.02.31-fr-032.md) | Поиск и отбор локальных контрагентов | [W100](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.01-counterparty-register.md#w100), [W101](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.01-counterparty-register.md#w101), [W102](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.01-counterparty-register.md#w102) | Согласовано |
| <a name="fr-033"></a>[FR-033](03.02.32-fr-033.md) | Ведение сведений локальной карточки контрагента | [W103](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.02-counterparty-card.md#w103), [W104](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.02-counterparty-card.md#w104), [W105](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.02-counterparty-card.md#w105), [W107](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.02-counterparty-card.md#w107), [W108](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.02-counterparty-card.md#w108), [W109](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.02-counterparty-card.md#w109) | Согласовано |
| <a name="fr-034"></a>[FR-034](03.02.33-fr-034.md) | Создание и связывание локального контрагента | [W110](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.03-organization-counterparties.md#w110), [W113](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.02-counterparty-management/02.04.02.02.03-organization-counterparties.md#w113) | Согласовано |

### 02.03. Управление бизнес-процессами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-035"></a>[FR-035](03.02.34-fr-035.md) | Исполнение последовательных и параллельных шагов | [W115](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.04-process-execution.md#w115), [W116](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.04-process-execution.md#w116), [W117](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.04-process-execution.md#w117) | Согласовано |
| <a name="fr-037"></a>[FR-037](03.02.35-fr-037.md) | Ввод и проверка данных согласования | [W121](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.07-process-forms-and-context.md#w121), [W122](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.07-process-forms-and-context.md#w122), [W123](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.07-process-forms-and-context.md#w123) | Согласовано |
| <a name="fr-038"></a>[FR-038](03.02.36-fr-038.md) | Запуск процесса согласования карточки договора | [W124](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.08-process-initiation.md#w124), [W125](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.08-process-initiation.md#w125) | Согласовано |
| <a name="fr-039"></a>[FR-039](03.02.37-fr-039.md) | Просмотр текущего состояния процесса | [W126](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.09-process-instances.md#w126) | Согласовано |
| <a name="fr-040"></a>[FR-040](03.02.38-fr-040.md) | Создание и обновление задач процесса | [W127](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.11-task-and-approval-integration.md#w127) | Согласовано |
| <a name="fr-041"></a>[FR-041](03.02.39-fr-041.md) | Выполнение предметных действий из процесса | [W128](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.12-domain-integration.md#w128) | Согласовано |
| <a name="fr-042"></a>[FR-042](03.02.40-fr-042.md) | Контроль прав и изоляции при исполнении процессов | [W130](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.03-business-process-management/02.04.02.03.16-process-security-and-isolation.md#w130) | Согласовано |

### 02.04. Управление договорами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-043"></a>[FR-043](03.02.41-fr-043.md) | Просмотр и поиск договоров организации | [W132](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.01-contract-register.md#w132), [W133](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.01-contract-register.md#w133), [W134](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.01-contract-register.md#w134), [W135](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.01-contract-register.md#w135) | Согласовано |
| <a name="fr-044"></a>[FR-044](03.02.42-fr-044.md) | Ведение карточки договора организации перевозок | [W137](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.02-contract-card.md#w137), [W138](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.02-contract-card.md#w138), [W139](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.02-contract-card.md#w139), [W140](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.02-contract-card.md#w140), [W141](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.02-contract-card.md#w141) | Согласовано |
| <a name="fr-045"></a>[FR-045](03.02.43-fr-045.md) | Связывание документов с договором | [W142](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.03-contract-documents.md#w142) | Согласовано |
| <a name="fr-046"></a>[FR-046](03.02.44-fr-046.md) | Управление жизненным циклом договора | [W144](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.04-contract-lifecycle.md#w144), [W146](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.04-contract-lifecycle.md#w146), [W147](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.04-contract-lifecycle.md#w147), [W148](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.04-contract-lifecycle.md#w148), [W149](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.04-contract-lifecycle.md#w149), [W150](../../02-task-statement/02.04-functionality/02.04.02-general-functional-capabilities/02.04.02.04-contract-management/02.04.02.04.04-contract-lifecycle.md#w150) | Согласовано |

<a name="group-03"></a>

## 03. Документооборот

### 03.01. Документооборот

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-047"></a>[FR-047](03.02.45-fr-047.md) | Регистрация учётной карточки документа | [W153](../../02-task-statement/02.04-functionality/02.04.03-document-management/02.04.03.01-document-management/02.04.03.01.01-document-register.md#w153) | Согласовано |
| <a name="fr-048"></a>[FR-048](03.02.46-fr-048.md) | Ручной ввод внутреннего номера договора | [W156](../../02-task-statement/02.04-functionality/02.04.03-document-management/02.04.03.01-document-management/02.04.03.01.06-numbering-sequences.md#w156) | Согласовано |
| <a name="fr-049"></a>[FR-049](03.02.47-fr-049.md) | Регистрация внешнего юридического номера | [W157](../../02-task-statement/02.04-functionality/02.04.03-document-management/02.04.03.01-document-management/02.04.03.01.06-numbering-sequences.md#w157), [W160](../../02-task-statement/02.04-functionality/02.04.03-document-management/02.04.03.01-document-management/02.04.03.01.06-numbering-sequences.md#w160) | Согласовано |

### 03.03. Согласование и утверждение

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-050"></a>[FR-050](03.02.48-fr-050.md) | Организация независимых маршрутов согласования сторон | [W161](../../02-task-statement/02.04-functionality/02.04.03-document-management/02.04.03.03-review-and-approval/02.04.03.03.01-approval-routes.md#w161), [W162](../../02-task-statement/02.04-functionality/02.04.03-document-management/02.04.03.03-review-and-approval/02.04.03.03.01-approval-routes.md#w162) | Согласовано |
| <a name="fr-051"></a>[FR-051](03.02.49-fr-051.md) | Принятие решения по карточке договора | [W167](../../02-task-statement/02.04-functionality/02.04.03-document-management/02.04.03.03-review-and-approval/02.04.03.03.02-document-decisions.md#w167), [W168](../../02-task-statement/02.04-functionality/02.04.03-document-management/02.04.03.03-review-and-approval/02.04.03.03.02-document-decisions.md#w168), [W169](../../02-task-statement/02.04-functionality/02.04.03-document-management/02.04.03.03-review-and-approval/02.04.03.03.02-document-decisions.md#w169) | Согласовано |

<a name="group-04"></a>

## 04. Рабочее пространство

### 04.01. Персональное рабочее пространство

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-052"></a>[FR-052](03.02.50-fr-052.md) | Отображение персональной стартовой страницы | [W172](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.01-personal-workspace/02.04.04.01.01-home-page.md#w172) | Согласовано |

### 04.02. Управление задачами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-053"></a>[FR-053](03.02.51-fr-053.md) | Отображение очереди задач согласования | [W175](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.02-task-management/02.04.04.02.01-task-queue.md#w175) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-054"></a>[FR-054](03.02.52-fr-054.md) | Исполнение задачи согласования | [W178](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.02-task-management/02.04.04.02.02-task-execution.md#w178) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-055"></a>[FR-055](03.02.53-fr-055.md) | Просмотр контекста задачи согласования | [W179](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.02-task-management/02.04.04.02.03-task-handling.md#w179) | Согласовано; этап 0 — все указанные W в объёме. |

### 04.05. Чаты и коммуникации

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-056"></a>[FR-056](03.02.54-fr-056.md) | Внутренние личные и групповые чаты | [W181](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.05-chats-and-communications/02.04.04.05.01-internal-chat.md#w181), [W183](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.05-chats-and-communications/02.04.04.05.01-internal-chat.md#w183), [W184](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.05-chats-and-communications/02.04.04.05.01-internal-chat.md#w184), [W185](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.05-chats-and-communications/02.04.04.05.01-internal-chat.md#w185) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-057"></a>[FR-057](03.02.55-fr-057.md) | Межорганизационный чат | [W186](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.05-chats-and-communications/02.04.04.05.02-interorganization-chat.md#w186), [W187](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.05-chats-and-communications/02.04.04.05.02-interorganization-chat.md#w187), [W189](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.05-chats-and-communications/02.04.04.05.02-interorganization-chat.md#w189) | Согласовано; этап 0 — W186, W187 и W189 в объёме; чат Владельца с организацией только в роли Клиента относится к этапу 2. |

### 04.06. Система уведомлений

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-058"></a>[FR-058](03.02.56-fr-058.md) | Формирование уведомлений по событиям | [W190](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w190), [W191](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w191), [W192](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w192), [W193](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w193), [W194](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w194), [W195](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w195), [W196](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w196), [W197](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w197) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-059"></a>[FR-059](03.02.57-fr-059.md) | Доставка уведомлений внутри платформы | [W198](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w198) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-060"></a>[FR-060](03.02.58-fr-060.md) | Просмотр и обработка персональных уведомлений | [W200](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w200), [W201](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w201), [W202](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w202) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-061"></a>[FR-061](03.02.59-fr-061.md) | Повторная доставка уведомления после ошибки | [W204](../../02-task-statement/02.04-functionality/02.04.04-workspace/02.04.04.06-notification-system/02.04.04.06.01-notification-center.md#w204) | Согласовано; этап 0 — все указанные W в объёме. |

<a name="group-05"></a>

## 05. Управление информацией

### 05.01. Поиск и универсальные реестры

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-062"></a>[FR-062](03.02.60-fr-062.md) | Поиск организаций и контрагентов по идентификационным сведениям | [W206](../../02-task-statement/02.04-functionality/02.04.05-information-management/02.04.05.01-search-and-universal-registers/02.04.05.01.02-global-search.md#w206) | Согласовано; этап 0 — все указанные W в объёме. |

[Иллюстрации функциональных требований](images/README.md).
