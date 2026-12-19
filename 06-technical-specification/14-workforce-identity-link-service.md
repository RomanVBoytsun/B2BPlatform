# Workforce & Identity Link Service

- **Назначение:** кадровые записи, внутренние пользователи и их подтверждённые основания, связь с внешними учётными записями Keycloak.
- **FR:** FR-005–017.
- **Архитектурный владелец:** Workforce & Identity Link Service.

## 1. Границы ответственности

Workforce владеет:
- Person в объёме подтверждённых данных этапа 0;
- Employee и Employment;
- Position;
- внутренним User;
- связью User/Account с внешним субъектом Keycloak и синхронизируемым состоянием учётной записи;
- подтверждением кадрового основания доступа пользователя к организации.

Workforce не владеет:
- аутентификационными секретами, паролями, OIDC-сессиями и механизмами входа — Keycloak;
- RoleAssignment, permission catalog и вычислением полномочий — Access Management;
- ClientGrant и Operation Permit — Access Management;
- карточками организации и тенантами — Organization / Tenant Lifecycle.

Keycloak — внешний IdP. В предметной БД не хранятся пароли, password hashes, refresh tokens, session tokens или секреты Keycloak. Account в модели Workforce — ссылка и синхронизируемое состояние внешней учётной записи, а не копия механизма аутентификации.

## 2. Подтверждённые правила FR-005–017 и ADR-010/130

### 2.1. Сотрудники и должности

- Employee — кадровая карточка физического лица в конкретной организации.
- Employee может существовать без User и Account.
- Карточка содержит фамилию, имя, необязательное отчество, email и телефон; подтверждение контактов не требуется.
- Поиск выполняется по ФИО, email и телефону; фильтр — «Работает»/«Уволен».
- Статус Employee вычисляется по наличию действующего Employment и не редактируется отдельно.
- Position принадлежит организации. Переименование изменяет существующую должность и не создаёт новое назначение.
- Employment — отдельный период трудовой принадлежности и должности. Повторное трудоустройство создаёт новый Employment; прежняя история сохраняется.

### 2.2. Person, User и Account

Сущности разделяются согласно ADR-010/130:
- Person — физическое лицо;
- User — внутренний субъект платформы;
- Account — внешняя учётная запись для аутентификации;
- ExternalIdentityLink — связь внутреннего User с проверенным issuer/subject Keycloak.

FR-009 устанавливает конкретное ограничение: у одного Person может быть не более одной текущей Account. Состояния ACTIVE и BLOCKED занимают эту единственную текущую запись; BLOCKED не освобождает возможность создать вторую. Прекращённые/заменённые Account сохраняются; новая текущая Account допускается после TERMINATED/REPLACED. Это ограничение не означает «один Person — один User» и не вводит дополнительные кардинальности Person–User–Account.

Не каждый Employee обязан иметь User/Account. Связи Person–Employee–User создаются только на подтверждённых основаниях. Пользователь-Клиент не получает фиктивную кадровую запись. В прототипе не вводится сложная мульти-идентичность/мульти-профиль пользователя; независимые основания доступа, предусмотренные ADR-010/130, не смешиваются с кадровой записью.

### 2.3. Регистрация пользователя и доступ к организации

Последовательность FR-011:
1. существует Employee;
2. создаётся внутренний User и связывается с физическим лицом на подтверждённом основании;
3. создаётся/связывается внешняя Account через Keycloak;
4. Workforce подтверждает связь с Employee и organization_id;
5. организационное основание проверяется по действующему Employment;
6. Access Management независимо назначает роли.

Создание User или Account само по себе не предоставляет организационный доступ или бизнес-права.

FR-014 для этапа 0 ограничивает рабочий организационный контекст одной организацией. Доступ к ней существует только при действующем Employment. Прекращение Employment прекращает только права, полученные через это основание, и не удаляет Person, User, Account или другие независимые основания.

### 2.4. Роли и разрешения

На Этапе 0 используются три системные роли: Администратор, Руководитель, Сотрудник. Пользователю может быть назначено несколько ролей. Создание организационных ролей и индивидуальных permissions вне ролевой модели не входит в прототип. Это не постоянный архитектурный запрет: последующие этапы могут добавить организационные роли; их определение и разрешения принадлежат Access Management. Workforce не становится владельцем ролевой модели.

Workforce не назначает и не отзывает роли. Access Management владеет RoleAssignment и permission evaluation. Отображение назначенных ролей в карточке пользователя получает их из Access Management по согласованному API; это не делает Workforce владельцем назначений.

### 2.5. Аутентификация, сессии и восстановление

- Вход по email/password, парольная политика, защита от перебора и OIDC-сессии реализуются Keycloak.
- Workforce инициирует создание/блокировку/разблокировку/прекращение/замену Account через доверенный Keycloak adapter/API и сохраняет ссылку/состояние результата.
- Блокировка Account приводит к запрету последующего входа и отзыву активных Keycloak-сессий.
- Прекращение Employment или одной клиентской связи не завершает всю пользовательскую сессию, если остаются другие действующие основания.
- Восстановление доступа FR-017 выполняется через Keycloak с подтверждением личности. Workforce не реализует собственный парольный механизм. Восстановление не снимает блокировку организации, прекращённое основание или отозванный ClientGrant.

## 3. Сценарии

### 3.1. Ведение кадровых данных — FR-005–007

Создание/изменение Employee, ведение Position, начало и завершение Employment выполняются уполномоченным сотрудником своей организации. Employee status вычисляется по Employment. Чужой organization_id не может быть выбран клиентом как scope.

### 3.2. Создание User и Account — FR-008–011

User создаётся после Employee в кадровом сценарии этапа 0. Account создаётся или связывается через Keycloak. FR-009: перед созданием/активацией проверяется, что у Person нет другой текущей Account (ACTIVE или BLOCKED). Проверка и активация защищены от конкурентного обхода; в локальном реестре связи Account действует уникальное ограничение на одну текущую Account для Person.

### 3.3. Аутентификация и разрешение субъекта — FR-012/014

После успешной OIDC-аутентификации доверенный backend передаёт проверенный issuer/subject. Workforce находит ExternalIdentityLink и возвращает внутренний User только при действующей Account и допустимом состоянии пользователя. Наличие User не заменяет проверку Employment, организационного scope и permissions.

### 3.4. Управление состоянием Account — FR-010/016

Workforce инициирует команду Keycloak и фиксирует результат:
- ACTIVE — вход разрешён при наличии действующих оснований;
- BLOCKED — вход запрещён, активные сессии отзываются;
- TERMINATED — запись прекращена, вход запрещён;
- REPLACED — прежняя запись прекращена в связи с заменой; новая Account имеет отдельную внешнюю идентичность.

Точный перечень внутренних технических статусов Keycloak сопоставляется с этими состояниями адаптером; они не должны механически копироваться в предметную модель.

### 3.5. Восстановление — FR-017

Пользователь проходит процедуру подтверждения личности и восстановления через Keycloak. После восстановления Workforce/Access Management повторно проверяют Account, Employment, организационные и иные основания. Роли не назначаются автоматически и блокировки не снимаются восстановлением пароля.

## 4. Логическая модель данных

<a id="person"></a>
<a id="employee"></a>
<a id="position"></a>
<a id="employment"></a>
<a id="user"></a>
<a id="externalidentitylink--account-reference"></a>

Детальный состав Person, Employee, Position, Employment, User, Account reference и ExternalIdentityLink — [06.17](17-core-services-data-model.md#5-workforce--identity-link-service). Правила FR-009 для одной текущей Account (ACTIVE/BLOCKED) и независимость Person–User определены в разделе 2.

## 5. API

Машинно-читаемый контракт: [workforce-identity-link-service.v1.yaml](openapi/workforce-identity-link-service.v1.yaml).

| operationId | Назначение | FR/AC | Проверки |
|---|---|---|---|
| listEmployees / createEmployee / getEmployee / updateEmployee | Реестр и карточка сотрудника | FR-005/AC-05 | WFL-01–02 |
| listPositions / createPosition / updatePosition | Должности организации | FR-006/AC-06 | WFL-03 |
| startEmployment / terminateEmployment | Начало и завершение периода работы | FR-007/AC-07 | WFL-04, WFL-08 |
| listUsers / getUser | Реестр и карточка внутреннего пользователя с данными о ролях из Access Management | FR-008/AC-08 | WFL-05–06 |
| createUser | Создание внутреннего User на подтверждённом основании | FR-009/AC-09, FR-011/AC-11 | WFL-05–06 |
| createOrLinkAccount | Создание/связывание внешней Account через Keycloak; проверка подтверждённого основания | FR-009/AC-09, FR-011/AC-11 | WFL-05–06 |
| changeAccountState | Активация, блокировка, разблокировка, прекращение или замена через Keycloak | FR-010/AC-10, FR-016/AC-16 | WFL-07–09 |
| resolveUserByExternalIdentity | Разрешение проверенного issuer/subject в User | FR-011/AC-11, FR-012/AC-12, FR-014/AC-14 | WFL-06 |
| getAccountState | Получение синхронизированного состояния внешней учётной записи | FR-010/AC-10, FR-016/AC-16 | WFL-07–09 |
| getAccountOperation | Получить состояние синхронизации/команды Keycloak | FR-017/AC-17 | WFL-07, WFL-09 |
| initiateAccountRecovery | Инициация перехода к Keycloak recovery flow; не реализует восстановление пароля в Workforce | FR-012/AC-12, FR-017/AC-17 | WFL-06, WFL-09 |

Назначение/отзыв ролей и получение окончательного permission decision выполняются Access Management, не Workforce. Операции Workforce проверяют service identity, Actor Context, permission и организационный scope. В прототипе `listEmployees`, `listPositions` и `listUsers` возвращают полные коллекции в разрешённом организационном scope без пагинации; используются только явно описанные OpenAPI фильтры. Универсальный формат пагинации не вводится по правилам 06.7.

## 6. События

Workforce — producer:
- workforce.employee-changed.v1 — создание/изменение кадровой карточки;
- workforce.employment-started.v1 — начало периода Employment;
- workforce.employment-ended.v1 — прекращение периода Employment;
- workforce.user-created.v1 — создан внутренний User;
- workforce.account-state-changed.v1 — изменено состояние внешней Account после подтверждения Keycloak; событие не является командой и не инициирует повторный вызов изменения состояния в Keycloak. Employee, Employment и AccountReference используют собственную положительную version, увеличиваемую при изменении в транзакции с Outbox. Факт создания User имеет версию события 1. Payload — по 06.25.

События не содержат пароли, токены, данные сессий или избыточные персональные данные. Access Management потребляет employment-ended для прекращения прав, основанных именно на этом Employment. Блокировка Account распространяется на последующие входы и сессии через Keycloak; событие не отзывает независимые клиентские связи.

## 7. Транзакционные и интеграционные границы

- Изменение Employee/Employment/User и соответствующая Outbox-запись фиксируются одной локальной транзакцией.
- Вызовы Keycloak не входят в локальную транзакцию PostgreSQL. Для создания/изменения Account используется устойчивый operation ID и состояние выполнения; повторная обработка идемпотентна и reconciles состояние Keycloak с локальной ссылкой.
- Workforce не считает Account созданной/заблокированной до подтверждения Keycloak.
- Сбой после успешной команды Keycloak, но до локальной фиксации, восстанавливается повторной сверкой по устойчивому operation ID/внешнему идентификатору без создания дубля.
- При прекращении Employment Workforce публикует событие; Access Management самостоятельно отзывает права, полученные через соответствующее основание.
- Прямой доступ к БД Access Management и Keycloak запрещён; Keycloak Admin API вызывается отдельной service identity с минимальными правами.

## 8. Безопасность и аудит

- Кадровые операции доступны только уполномоченным сотрудникам своей организации.
- User/Account операции доступны в пределах permissions согласованной матрицы 06.27 и организационного scope; Workforce не назначает permissions и делегирует их проверку Access Management.
- Внешняя организация не управляет Employee, User или Account другой организации.
- issuer/subject принимаются только после проверки OIDC-токена; произвольный subject от клиента не разрешает User.
- Keycloak Admin API credentials и client secrets хранятся только в защищённом secret store.
- Значимые кадровые и учётные изменения передаются в Independent Audit по ADR-132.
- В логах и событиях не раскрываются секреты, токены и содержимое recovery flow.

## 9. Отказные и конкурентные сценарии

Проверяются: создание Employee без User; повторное трудоустройство; попытка изменить чужую карточку; конкурентное создание второй активной Account для одного Person; замена Account; повторная команда Keycloak; timeout с неизвестным результатом; Keycloak недоступен; блокировка с активными сессиями; прекращение Employment при наличии независимого основания; блокировка Account при наличии нескольких оснований; неверные issuer/subject; неизвестная внешняя идентичность; восстановление без подтверждения личности; попытка восстановлением снять блокировку или вернуть прекращённое основание.

## 10. Трассировка

- FR-005/AC-05 — Employee create/read/search/filter/update и вычисляемый статус.
- FR-006/AC-06 — создание/переименование Position без пересоздания назначений.
- FR-007/AC-07 — Employment periods и вычисляемый Employee status.
- FR-008/AC-08 — список и карточка User; назначенные роли читаются из Access Management.
- FR-009/AC-09 — Person и не более одной текущей Account на Person.
- FR-010/AC-10 — состояния внешней Account через Keycloak.
- FR-011/AC-11 — последовательность Employee → User → Account → организационное основание; роли принадлежат Access Management.
- FR-012/AC-12 — OIDC-вход/выход и парольная политика Keycloak.
- FR-014/AC-14 — организационный доступ на основании Employment.
- FR-017/AC-17 — восстановление через Keycloak с подтверждением личности.

FR-013 и FR-015 (назначение и отзыв ролей) реализуются Access Management; Workforce не дублирует их операции.


## Соответствие стандарту спецификации 06.00

Настоящий документ является нормативной спецификацией Workforce & Identity Link. Для исключения дублирования обязательные разделы стандарта 06.00 распределены по следующим источникам:

| Раздел стандарта | Нормативный источник |
|---|---|
| 1. Паспорт, FR/AC, ADR и статус | Настоящий документ; FR-005–017; соответствующие ADR из раздела 06 |
| 2. Границы ответственности и владельцы данных | Настоящий документ; [06.13](13-domain-entity-contracts.md); [модель данных]( 17-core-services-data-model.md ) |
| 3. Акторы, сценарии, предусловия и результаты | Настоящий документ; соответствующие FR/AC; [06.30](30-ui-form-and-state-specification.md) |
| 4. Операции, входы/выходы и побочные эффекты | Настоящий документ; [каталог API](15-api-operation-inventory.md); [контрактные таблицы]( 18-core-services-api-contracts.md ) |
| 5. Модель данных, типы и ограничения | [логическая модель](13-domain-entity-contracts.md); [модель сервиса]( 17-core-services-data-model.md ); [06.26](26-postgresql-physical-model-standard.md); [06.35](35-dto-physical-model-mapping.md) |
| 6. Состояния, переходы и конкурентность | Настоящий документ; [06.14](14-state-transition-catalog.md); [06.24](24-remaining-service-test-cases.md) |
| 7. HTTP API, DTO, ошибки и scope | [OpenAPI Workforce & Identity Link]( openapi/workforce-identity-link-service.v1.yaml ); [06.07](07-api-contract-design.md); [06.31](31-fr-technical-traceability-matrix.md) |
| 8. События, producer/consumer и payload | [06.25](25-event-catalog-and-schemas.md); [06.31](31-fr-technical-traceability-matrix.md); [06.34](34-api-event-data-verification-plan.md) |
| 9. Транзакции, Б3, Outbox/Inbox, миграции и восстановление | Настоящий документ; [06.03](03-api-requirements.md); [06.05](05-ef-core-migration-bundle-execution.md); [06.08](08-data-dictionary-and-integrity.md) |
| 10. Идентичность, полномочия и безопасность | [06.10](10-authorization-and-access-matrix.md); [06.27](27-permission-catalog-proposal.md); [ADR-131](../project-management/06-decision-log/ADR-131-versioned-serialized-client-access-revocation.md) |
| 11. Ошибки, retry, частичный отказ и сверка | Настоящий документ; [06.07](07-api-contract-design.md); [06.24](24-remaining-service-test-cases.md); [06.34](34-api-event-data-verification-plan.md) |
| 12. Аудит и наблюдаемость | [06.22](22-independent-audit-service.md); [ADR-132](../project-management/06-decision-log/ADR-132-audit-acknowledgement-policy-for-prototype.md); [06.16](16-nfr-verification-matrix.md) |
| 13. NFR | [06.16](16-nfr-verification-matrix.md); параметры, не установленные для прототипа, явно отмечены там |
| 14. Тесты | WFL-01–WFL-10 в [06.19](19-core-service-test-cases.md) и [06.24](24-remaining-service-test-cases.md); [06.34](34-api-event-data-verification-plan.md) |
| 15. Трассировка FR/AC → API/event → data → test | [06.31](31-fr-technical-traceability-matrix.md); [06.34](34-api-event-data-verification-plan.md) |
| 16. Открытые вопросы и блокирующий статус | [06.23](23-development-readiness-assessment.md); настоящий документ |

Таблица является навигационной трассировкой стандарта, а не дублирующей копией требований. При изменении нормативного источника обновляется соответствующая ссылка/содержание настоящей спецификации.
