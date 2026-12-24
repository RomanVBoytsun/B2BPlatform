# 6.2.4 — Сверка архитектурной проработки чата с Git

Статус: аналитический архив и backlog, не нормативная спецификация. Источник — доступные фрагменты и сводка чата, не полный дословный экспорт. Принятые ADR и FR имеют приоритет. Номера CP/ORG из чата не являются номерами принятых ADR.

## 6.2.4.3 Counterparty Service (подразделы 1–126)

| Тема | Сохранённое предложение / проверка | Статус |
|---|---|---|
| Границы | Локальные карточки, контакты, классификация, история связи с глобальной идентичностью; не IAM, не юридический реестр, не договоры | Сверить с 06 и FR |
| Идентификаторы | counterpartyId, ownerOrganizationId, contactId, userId, membershipId, invitationId, onboardingProcessId; не смешивать контакт, пользователя, членство и право | Аналитика; отдельный legalEntityId не вводить без ADR |
| Сопоставление | Имя, email, домен, телефон и адрес только кандидаты; история связи и происхождение данных; не переносить локальные сведения между организациями | Проверить ручное решение FR-003 |
| Карточка | DRAFT/ACTIVE/ARCHIVED/MERGED; UNLINKED/MATCH_PENDING/LINKED/REVIEW_REQUIRED/DISPUTED; локальное слияние не глобальное | Альтернативные состояния, не утверждены |
| Приглашение | ORGANIZATION_ONBOARDING, ESTABLISH_RELATIONSHIP, CONTACT_ENGAGEMENT; membership вне сервиса; CREATED/ISSUED/ACCEPTED/REVOKED/EXPIRED/DECLINED/SUPERSEDED; доставка отдельно | Альтернативная модель, ADR-148 имеет приоритет |
| Секреты | Одноразовый токен, hash, атомарное принятие, подтверждение адресата, POST вместо GET, перевыпуск инвалидирует старый; защищённая доставка без секрета в общем outbox | Проверить контракт; 256 бит — предложение, 72 часа отклонены в пользу трёх календарных дней |
| Bootstrap | Только авторитетный Access Management; стабильный operationId; не выдавать права пригласившему; не повторять после удаления администратора | ADR-148; резерв, порядок принятия и ACK аудита обязательны |
| AuthorityEvidence | Версионированное доказательство полномочий, отдельный Verification Service, проверка отзыва перед commit | Не переносить: проверка полномочий вне платформы |
| Workflow | IDENTITY_VERIFICATION → ORGANIZATION_RESOLUTION → AUTHORITY_VERIFICATION → ORGANIZATION_PROVISIONING → ADMIN_BOOTSTRAP → AUTHORIZATION_PROPAGATION → COUNTERPARTY_LINKING → FINALIZATION; READY/RUNNING/WAITING_EXTERNAL/RETRY_SCHEDULED/MANUAL_REVIEW/COMPLETED/CANCELLED/FAILED_TERMINAL | Альтернативный процесс; не заменяет ADR-148 |
| Надёжность | Idempotency, optimistic locking, outbox/inbox, lease/fencing, retry с backoff, forward recovery, сверка неизвестного результата | Проверить общие контракты |
| Хранение | PostgreSQL, составные FK, RLS, AEAD/HMAC, ротация ключей | RLS не заменяет Б3; криптографические параметры не утверждены |
| DR | Не допустить повторного принятия приглашения, назначения или реактивации отозванного доступа; fail closed при неполной истории | Проверить ADR-138/148 |
| NFR | 99.9%, p95 200/500/300/500 мс, RPO 5 мин, RTO 60 мин, Kubernetes/HA | Не утверждены; измерять по действующей NFR-матрице |

## 6.2.4.4 Organization Service (подразделы 1–127)

| Тема | Предложения чата | Решение сверки |
|---|---|---|
| Владение | Профиль, lifecycle, governance, структура, eligibility | Глобальная идентичность и ручное сопоставление по 06.11; прочее не расширять автоматически |
| Tenancy | 1:1, 1:N, N:1; отдельные идентификаторы | Один тенант на организацию; Б3 |
| Legal identity | Отдельный Legal Entity, registration scope, identity claim RESERVED/BOUND/RELEASED/DISPUTED | Не вводить отдельный реестр и произвольную множественность Organization; FR-001/003 |
| Lifecycle | PROVISIONED/PENDING_ACTIVATION/ACTIVE/SUSPENDED/CLOSING/CLOSED; независимые verification/bootstrap/readiness | Альтернативная модель; не менять утверждённые состояния |
| Provisioning | Persistent process, operationId, eligibility decision, отдельные шаги tenant/organization/bootstrap/activation | Сверить с Tenant Lifecycle и ADR-148; не дублировать оркестрацию |
| Governance | Versioned immutable policy, activation intervals, запрет наследования прав через корпоративную структуру | Не вводить новые API этапа 0 |
| Hierarchy | ROOT, units, parent FK в scope, hierarchy lock, recursive cycle detection, version; корпоративные связи отдельно, явная видимость | Отложенная модель; корпоративная связь не предоставляет доступ |
| Реорганизация | Не переиспользовать ID, сохранять историю, не переносить данные и права автоматически | Предложение для будущих требований |
| Реализация .91–95 | Hexagonal/DDD, domain/application/adapters, отдельные агрегаты и таблицы | Референс, не обязательный стек |
| DDL .96–105 | organizations, profiles, legal links, external references, units, hierarchy state, relations, governance policies/activations, RLS | Частичный SQL не исполнять; противоречит действующей модели в части общего tenant storage и новых сущностей |
| .106–110 | Локальные транзакции, durable provisioning, forward recovery, lifecycle guards, optimistic locking | Проверить действующие контракты; не утверждать новые переходы |
| .111–114 | REST/OpenAPI 3.1, Problem Details, If-Match, idempotency scope/hash/result | Не заменять существующий OpenAPI; повторно проверять доступ к сохранённому результату |
| .115–120 | Outbox/Inbox, CloudEvents, AsyncAPI 3.0, at-least-once, version ordering | Использовать действующий каталог событий; новые события не утверждены |
| .121–124 | Ports/adapters, timeout/retry/jitter/circuit breaker/bulkhead, expand–migrate–contract, fitness functions | Референсные практики, проверка совместимости обязательна |
| .125–127 | Риски, 72 проекта ORG-DEC, 20 fitness functions, 14 implementation risks | Сводные количества из чата, не подтверждение полноты реестров |
| .128–136 | Эксплуатационная архитектура | Уже отражена в [06.11](../../06-technical-specification/11-organization-service.md) |

## Схемы аналитических границ

```mermaid
flowchart LR
 C[Локальная карточка Counterparty] -->|ручное сопоставление| O[Глобальная Organization]
 I[Приглашение] --> A[Access Management]
 O --> T[Tenant Lifecycle]
 A --> U[Independent Audit]
 T --> B[Б3: организация × сервис]
 C -. не предоставляет права .-> A
```

```mermaid
flowchart TD
 R[Запрос идентификации] --> V[Первичная проверка]
 V --> M{Ручное решение}
 M -->|Существующая| E[Сопоставление]
 M -->|Новая и есть основание| N[Единственная Organization]
 M -->|Неоднозначность| W[Ожидание решения]
 N --> P[Отдельные процессы размещения и доступа]
```

Схемы логические, не новые API. Эксплуатационное SVG: [organization-operational-boundaries.svg](../../03-architecture/images/organization-operational-boundaries.svg).

## Проверки и незакрытые вопросы

| Проверка | Ожидаемое свойство |
|---|---|
| Конкурентная регистрация | Один глобальный ID |
| Чужой scope / поиск / повтор ответа | Нет утечки даже количества результатов |
| Конкурентное принятие приглашений | Один первоначальный ADMINISTRATOR, порядок ADR-148 |
| Потеря ответа / повтор события | Нет второго эффекта |
| Недоступность аудита | Нет преждевременного критического перехода |
| Частичное размещение | Нет ложного TenantReady |
| Восстановление старого состояния | Нет повторного bootstrap или реактивации доступа |
| Миграция | Сохранены идентификаторы, изоляция Б3 и критическая история |
| Нагрузка | Измерения по NFR-PERF-01/02 без выдуманных порогов |

Исторические CP-BLK-001–008: оригинал ADR-148, tenancy, legal identity, владелец ролей, источник доказательств, атомарность, DR, activation. Первые пять уточнены нормативными источниками в предыдущем проходе; это не означает закрытия технических проверок. Атомарность резерва/назначения/ACK и полнота истории при DR требуют проверки. Activation определяется действующими сценариями, не новой моделью из чата.

## Ограничения полноты

Дословные тексты всех подразделов, полные CP-MINV/FR/NFR/ORG-DEC, SQL и API-фрагменты недоступны в текущем контексте. Этот документ сохраняет доступную сводку, а не заявляет 100% перенос. Не проводились автоматическая валидация, тесты, полная сверка всех файлов и рендеринг схем. Следующий шаг — сверить полный экспорт чата с этим реестром и действующими контрактами, добавлять только совместимые уточнения в нормативные файлы.
