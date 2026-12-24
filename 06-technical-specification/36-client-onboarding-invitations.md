# 06.36. Первоначальное подключение Клиента и приглашения (Z-02)

[← К техническому заданию](README.md)

Источник: [ADR-148](../project-management/06-decision-log/ADR-148-initial-client-administrator-and-invitations.md), [FR-022](../02-functional-requirements/stage-0/03-requirements/FR-022.md), [FR-026](../02-functional-requirements/stage-0/03-requirements/FR-026.md), FR-027/029/030/034.

## Границы и распределение ответственности

Двенадцать сервисов и Б3 сохраняются. Сведения контакта и локальный признак «Администратор на платформе» принадлежат Counterparty в БД Исполнителя. Инициатор авторизуется через существующее permission client_access.grant; это не role.assign в чужой организации. Tenant Lifecycle координирует первоначальную настройку/готовность по единому tenant_id и хранит в своём контуре техническую координацию первоначальной процедуры (идентификаторы, номер принятия, состояние/версия и резервирование); идентифицирующие сведения, секреты приглашений и кадровые записи в глобальную БД не выносятся. Workforce подтверждает личность, Employee/Employment и Account в соответствующей области, выполняет адресное подтверждение email и взаимодействует с существующим Keycloak, не предоставляя защищённый хозяйственный доступ до готовности. Access Management владеет RoleAssignment, единственностью ADMINISTRATOR и ClientGrant. Independent Audit фиксирует обязательные факты. Служебное письмо отправляет механизм подключения с настроенным транспортом; почтовый клиент, отдельный коммуникационный сервис или универсальный каталог настроек не вводятся. Служебные переходы проходят по HTTPS, без прямого чтения чужих БД.

## Процедура и целостность

1. Проверить authority инициатора, достоверный факт заключения выбранного договора и идентичность пары. Подготовить локальный контакт и tenant_id (create-or-get, не второй тенант), не открывать хозяйственный доступ.
2. Для незавершённого первоначального подключения создать адресное приглашение с уникальным ID, ссылкой на инициатора, пару, локальный контакт, адрес, purpose, issued_at, expires_at и статусом; сырые секреты не записывать в аудит и открытые логи. Одноразовый защищённый токен привязан к конкретному приглашению/контакту; сервер проверяет действительность и email. Перевыпуск/снятие признака аннулирует только незавершённые приглашения соответствующей пары. Установить expires_at по бизнес-часовой зоне из значения 3 календарных дня по умолчанию, snapshot на момент отправки; уполномоченный Владелец управляет только этим параметром.
3. После подтверждения почты и проверки обязательных условий присвоить уникальный порядковый номер успешного принятия на стороне сервера. Сериализовать первоначальное назначение по tenant_id/organization_id, исключить вторую резервацию и повторный эффект. Устойчиво зафиксировать исходную операцию до межсервисного назначения, повтор по тому же идентификатору, при окончательном отказе освободить резерв. Время отправки/первого открытия/подтверждения/принятия фиксируется сервером; приоритет — порядковый номер, не равенство меток времени. Исходное решение не может обойти утрату основания, отмену приглашения или ограничения Account/Employment.
4. Workforce создаёт/переиспользует Person/Employee/Employment/Account по FR-005–014, не создаёт вторую текущую Account или чужую принадлежность. Учётные данные подтверждает приглашённый сотрудник, не Исполнитель. Access Management в контуре целевой организации назначает единственного первоначального ADMINISTRATOR с ACK по ADR-132; обычные команды назначения не создают второго или заменяющего ADMINISTRATOR. После успешного назначения все остальные первоначальные приглашения недействительны. Tenant Lifecycle подтверждает готовность после проверки обязательных размещений, Account, Employment и назначения. Новая выдача ACTIVE — только по FR-026 с повторной проверкой условий непосредственно перед активацией после ACK.
5. При наличии назначенного администратора приглашение другой кандидатуры отвергается нейтральным уведомлением без раскрытия чужих контактных данных. Если именно существующий администратор доступен, переиспользуются текущая Account, роль и тенант; письмо служит информированию/идентификации, принятие письма не является согласием с выдачей. При недоступном администраторе приглашение недействительно; не выдавать ADMINISTRATOR в обход. Снятие признака «Клиент» не затрагивает администратора, другие приглашения и действующие связи; для действующей связи отзыв по ADR-131/132.
6. При утрате администратора запрещены административные операции и автоматическое назначение/восстановление роли. Блокировки, TERMINATED Account, отзыв IdP-сессий, прекращение Employment и серверные проверки обязательны; другие права не отзываются автоматически. Ровно один назначенный администратор — нормальное состояние после первичной настройки; временное отсутствие действующего администратора — безопасное ограничение, а не готовность нового назначения.

## Контракты и обязательные проверки до разработки

Минимальные предметные контракты: запись/изменение локального кандидата и признака (Counterparty); создание/перевыпуск/отмена адресного приглашения по разрешённой паре, отправка и проверка одноразовой ссылки и email (координация Tenant Lifecycle/Workforce); принятие с номером и единственным резервом; первоначальный RoleAssignment после ACK (Access Management); единственная настройка срока Владельцем; обязательные результаты аудита по FR-030. Существующие API grantClientAccess/revokeClientAccess сохраняют смысл ACTIVE/REVOKING/REVOKED и не подменяют предварительное приглашение или кадровое подтверждение. Реализация — без новых сервисов, без выдачи кросс-тенантного доступа инициатору.

**Состояние технических артефактов:** это утверждённая функциональная и техническая граница Z-02. Черновики OpenAPI, инвентарь operationId, payload-схемы аудита и физические DDL для новых приглашений, единственного резерва, настройки и уникальности ADMINISTRATOR необходимо детализировать и синхронизировать перед реализацией; прежние количественные показатели контрактов не подтверждают покрытие Z-02. Не заявляется выполнение функциональных/интеграционных испытаний. Критерии AC-22/26/27/29/30 и TEN-Z02-01–08 обязательны.

## Границы этапа 2

Плановая смена, восстановление скомпрометированной УЗ администратора, аварийная смена с существующим пользователем и с новым сотрудником — этап 2. До этого никакой оператор, включая Владельца, не получает специального восстановления административной роли; общие функции безопасности и FR-017 обычного пользователя сохраняются. Согласованное направление этапа 2 приведено в ADR-148. Не вводятся резервный администратор/адрес/код и отдельная подсистема поддержки.


## 6.2.4.3.148–155 — Проект протокола отмены и fencing

Не новый ADR. Два ключа сериализации: направленная пара Исполнитель→Клиент для выпуска/отмены и целевой tenant_id для единственного первоначального назначения. При совместной операции порядок блокировок: целевой tenant, затем пара; локальные транзакции без сетевых вызовов. Технические записи Tenant Lifecycle не содержат email, токены или кадровые сведения.

### Состояния и команды

PairGate: OPEN/FROZEN/DRAINING/LOCAL_CHANGE; монотонное generation и fence, operationId, expectedCardVersion, version. DurableIntent: REQUESTED/FROZEN/DRAINING/LOCAL_APPLIED/COMPLETED/REVIEW_REQUIRED. Команды BeginChange, ResolveReservation, ConfirmLocalChange, CompleteChange — проектные имена, не утверждённые API. Повтор по operationId с неизменным смыслом; конфликт payload отклоняется. Не переиспользовать поколение после отмены, удаления кандидата или восстановления. Не считать row-local version кандидата fence.

![Протокол отмены](../03-architecture/images/z02-cancellation-fencing.svg)

```mermaid
sequenceDiagram
 participant C as Counterparty
 participant T as Tenant Lifecycle
 participant A as Access Management
 C->>T: BeginChange(operationId, generation)
 T->>T: Freeze pair; advance fence
 T->>A: Resolve or fence pending assignment
 A-->>T: Durable outcome or unknown
 alt Outcome confirmed
 T->>T: Invalidate unfinished invitations of pair
 T-->>C: Permit local change
 C->>C: Apply once; verify card version
 C->>T: ConfirmLocalChange
 T->>T: Open new generation
 else Unknown
 T->>T: Keep frozen; reconcile
 end
```

### Гонка принятия и отмены

Выпуск и успешное принятие проверяют OPEN и актуальное поколение в авторитетной транзакции Tenant Lifecycle; при принятии также проверяется единственный резерв целевого tenant. Отмена до резерва исключает принятие старого поколения. Если резерв уже существует, freeze не означает отмену завершённого назначения. Требуется сериализация отмены с точкой необратимого назначения в Access Management: предлагаемая команда fence/cancel должна атомарно конкурировать с назначением по тому же operationId и возвращать CANCELLED_NO_EFFECT, COMMITTED или UNKNOWN/PENDING. После CANCELLED_NO_EFFECT старый запрос назначения не может выполниться даже при задержке доставки. При COMMITTED роль сохраняется; при UNKNOWN не освобождать резерв и не подтверждать завершение отмены. При отсутствии доказуемого механизма такого fence протокол не готов к реализации. Проверка поколения только в Tenant Lifecycle не защищает от уже отправленной команды. Не считать ACK аудита и commit роли взаимозаменяемыми; точку необратимости согласовать с ADR-132. Повторная проверка FR-026 перед ACTIVE обязательна независимо от результата bootstrap.

### Сбои и восстановление

Freeze до локального изменения сохраняется при timeout. После локального commit и потери ответа сверять устойчивый operationId и результат Counterparty; не выполнять изменение повторно. При конфликте версии не открывать старое поколение: разрешить явное завершение без изменения с новым поколением только после сверки. При восстановлении из резервной копии не открывать gate до проверки истории резервов, отмен, назначений и аудита; монотонность fence должна быть доказана в модели DR. Независимые пары не отменяются; при успешном назначении остальные первоначальные приглашения недействительны по ADR-148.

### Матрица проверок (не выполнены)

| Сценарий | Ожидаемый исход |
|---|---|
| Freeze раньше принятия | Старое поколение отклонено |
| Принятие раньше freeze, команда назначения задержана | Авторитетный fence или подтверждённый commit |
| Потеря ответа Access Management | Резерв удержан до сверки |
| Два Исполнителя | Один первоначальный ADMINISTRATOR |
| Повтор BeginChange | Один intent |
| Локальный commit без ответа | Сверка без второго изменения |
| Старый fence после restore | Отказ или lockdown |
| Снятие признака Клиент | Только своя пара; действующий Grant по FR-027 |
| Недоступность аудита | Нет преждевременного завершения |

Проект не меняет ADR-148, не вводит восстановление администратора этапа 0. Открыты атомарность fence/назначения/ACK, физическое хранение технических записей, совместимость DTO и восстановление монотонности. OpenAPI/DDL не изменены, испытания и визуальная проверка SVG не выполнялись.


## 6.2.4.3.156–163 — Persistence & Internal Command Contracts (проект)

![Границы хранения](../03-architecture/images/z02-coordination-persistence.svg)

[SQL-проект координации](sql/z02-coordination-proposal.sql) — изолированная схема с ROLLBACK, не миграция. TargetState, PairGate, ChangeIntent, InitialReservation принадлежат Tenant Lifecycle; физическое размещение сверить с ADR-127. Только технические идентификаторы, без email, токенов и кадровых сведений. Counterparty хранит локальный результат изменения; Access Management — авторитетный исход назначения и запрета старой операции; Independent Audit — обязательные факты.

```mermaid
erDiagram
 TARGET_STATE ||--o{ PAIR_GATE : coordinates
 PAIR_GATE ||--o{ CHANGE_INTENT : tracks
 PAIR_GATE ||--o{ INITIAL_RESERVATION : originates
 TARGET_STATE ||--o{ INITIAL_RESERVATION : serializes
```

### Транзакции и ограничения

Блокировать TargetState затем PairGate; в одной транзакции проверить OPEN, generation, отсутствие завершённого bootstrap и действующего резерва, выделить номер принятия и сохранить резерв с устойчивым operationId. Номер уникален в пределах целевого tenant (область уникальности требует сверки с ADR-148). Частичный уникальный индекс удерживает RESERVED/DISPATCHED/UNKNOWN/COMMITTED. Освобождение только при подтверждённом отсутствии эффекта; COMMITTED не удаляется обычной процедурой. SQL не обеспечивает сам по себе допустимость переходов, монотонность, полноту истории, Outbox и ACK. bootstrap_completed — проекция, не источник полномочий.

### Внутренние команды (логические, не утверждённый OpenAPI)

| Команда | Владелец | Обязательные параметры | Результат |
|---|---|---|---|
| BeginChange | Tenant Lifecycle | operationId, tenantId, ownerOrgId, expectedGeneration, expectedCardVersion | FROZEN / CONFLICT |
| ReserveInitialAdmin | Tenant Lifecycle | operationId, invitationId, tenantId, ownerOrgId, generation, fence | RESERVED / NOT_ELIGIBLE / CONFLICT |
| ResolveOrFenceAssignment | Access Management | reservationOperationId, tenantId, fence, changeOperationId | CANCELLED_NO_EFFECT / COMMITTED / PENDING / UNKNOWN |
| ApplyCandidateChange | Counterparty | changeOperationId, ownerOrgId, cardId, expectedCardVersion, permit | APPLIED / CONFLICT |
| ConfirmLocalChange | Tenant Lifecycle | changeOperationId, generation, fence, localResultId | COMPLETED / PENDING |
| GetOperationResult | соответствующий владелец | operationId, scope | сохранённый результат / UNKNOWN |

Все команды требуют аутентификации сервиса, разрешённого scope, проверки связности идентификаторов, устойчивого operationId и хеша канонического запроса. Повтор с другим смыслом отклоняется. Не раскрывать чужие данные. Permit — проект авторитетного разрешения, не bearer-доступ; защита от устаревшего permit и его отзыв требуют согласования. Внешние вызовы вне локальных транзакций.

### Access Management и ACK

Предлагается сериализовать назначение и запрет по tenant и reservationOperationId в авторитетной БД Access Management. CANCELLED_NO_EFFECT требует долговечной записи запрета даже если команда назначения ещё не получена. PENDING/UNKNOWN не освобождают резерв. ACK сам по себе не доказывает commit роли. Точный порядок подготовки, ACK и необратимого назначения, а также повторная проверка основания и Account/Employment остаются блокерами; не вводить общий межсервисный ACID или обход ADR-132.

### Проверки

Конкурентный резерв двух пар; повтор номера/operationId; повтор с изменённым payload; fence до доставки назначения; потеря ответа после commit; устаревший permit; восстановление старого состояния; недоступность аудита. Проверять отсутствие второго эффекта и утечки scope. Не считать уникальный индекс доказательством распределённой корректности.

Статус: SQL и команды — проекты, не исполнены; OpenAPI, действующие DDL и ADR не изменены. SVG и Mermaid не проверены визуально. Z-02 открыт.


## 6.2.4.3.164–170 — Atomic Assignment & Audit ACK (проект)

Основание ADR-132 и ADR-148. В Access Management предлагается единая локальная сериализация по целевой организации для всех путей первого назначения и отмены. PREPARED/PENDING_AUDIT не дают прав. Транзакция T1 сохраняет намерение, immutable operationId, привязку к резерву и обязательный Outbox. Audit принимает event_id идемпотентно. T2 сохраняет подтверждение конкретного event_id; ACK не является назначением. T3 под той же блокировкой проверяет ACK, отсутствие запрета, отсутствие исторического назначения и действительность обязательных условий; атомарно фиксирует RoleAssignment, неизменяемый факт первого назначения, результат COMMITTED и Outbox результата. Это предлагаемая точка необратимости. Содержание событий подготовки и результата необходимо согласовать с FR-030: подготовка не должна аудироваться как завершённое назначение.

![Назначение после ACK](../03-architecture/images/z02-assignment-audit.svg)

```mermaid
stateDiagram-v2
 [*] --> PENDING_AUDIT: prepare
 [*] --> CANCELLED_NO_EFFECT: fence before prepare
 PENDING_AUDIT --> ACK_RECORDED: durable ACK
 PENDING_AUDIT --> CANCELLED_NO_EFFECT: authoritative cancel
 ACK_RECORDED --> CANCELLED_NO_EFFECT: authoritative cancel
 ACK_RECORDED --> COMMITTED: final checks and local commit
 COMMITTED --> [*]
 CANCELLED_NO_EFFECT --> [*]
```

Отмена и T3 конкурируют по одной блокировке. При отмене первой сохраняется терминальный запрет даже если prepare не получен; поздний ACK не активирует роль. При T3 первой роль сохраняется, отмена возвращает COMMITTED. Неизвестный результат — статус наблюдателя, не основание для перехода. Аудит отмены/отказа обязателен; безопасный запрет действует сразу, подтверждение завершения отмены учитывает применимую политику ACK. Отказ по утраченным условиям требует долговечного результата без эффекта, а не удаления операции.

### Незакрытая межсервисная гонка

Локальная сериализация решает гонку fence/commit, но не доказывает актуальность SIGNED, Account/Employment и иных удалённых условий в момент T3. Не считать сетевую проверку непосредственно перед T3 атомарной. Необходимо согласовать семантику авторитетных permit/резервов и отзывов с владельцами условий; при неопределённости не активировать. FR-026 повторно проверяется отдельно перед ACTIVE Grant. Не добавлять новый сервис или общий ACID. Восстановление из старой копии требует сверки истории назначения и запретов с независимым аудитом и другими владельцами; неполный аудит не доказывает отсутствие эффекта.

### Проверки (проект, не выполнены)

| Сценарий | Ожидание |
|---|---|
| ACK задержан | Нет активной роли |
| Отмена до prepare | Долговечный запрет |
| Отмена после ACK до T3 | Нет назначения |
| T3 раньше отмены | COMMITTED, роль сохраняется |
| Повтор ACK или prepare | Нет второго эффекта |
| ACK чужого event_id | Отказ |
| Утрата Employment/основания | Не активировать при неподтверждённых условиях |
| Потеря ответа T3 | Сверка operationId |
| Восстановление старой БД | Lockdown до сверки |

### Прогресс Z-02

Рабочая шкала, не оценка трудозатрат: 12 блоков. Предварительно описаны 6: Contact Identity, AdminCandidate, Cancellation/Fencing, Durable Intent Persistence, Internal Commands, Atomic Assignment/Audit ACK. Остаются Invitation Security, Workforce Integration, Tenant Readiness, OpenAPI/DDL Synchronization, Integration/Recovery Tests, Final Architecture Audit. 6/12 = 50% по числу блоков с проектной детализацией; ни один показатель не подтверждает готовность реализации. ADR и машинные контракты не изменены, тесты не выполнены. Открыты межсервисные условия, аудит-схемы, физическая модель Access Management и DR.


## 6.2.4.3.171–178 — Invitation Security Architecture (проект)

Основание ADR-148, FR-029/030, ADR-132. Адресная ссылка не является ролью, сессией или ClientGrant. Секреты и адрес хранятся только в разрешённом контуре Workforce; Tenant Lifecycle получает технические ID и подтверждённый результат, не секреты и не email. Точное физическое размещение и служебный транспорт согласовать с существующими контрактами.

![Жизненный цикл приглашения](../03-architecture/images/z02-invitation-security.svg)

### Токен и доставка

Предлагается непрозрачный случайный секрет 256 бит из CSPRNG, хранение только HMAC-SHA-256 с версией ключа в контуре проверки; сравнение constant-time. Привязка к invitationId, purpose, неизменяемому адресату и поколению. Сырой секрет доступен только ограниченному механизму доставки: при необходимости повторной доставки — отдельная зашифрованная краткоживущая запись с ограниченными правами, не общий Outbox. Удалять после подтверждённой отправки или отмены; неопределённый результат доставки не создаёт новую действующую ссылку. Если секрет утрачен, контролируемый перевыпуск по ADR-148. Не писать секрет в логи, трассировку, аудит, URL аналитики или сообщения об ошибках. HTTPS, Referrer-Policy no-referrer, Cache-Control no-store, отсутствие сторонних ресурсов на странице принятия; очистка URL после обмена на ограниченный контекст. GET не потребляет приглашение; открытие сканером письма не считается принятием. POST с защитой CSRF при cookie-контексте, ограничением попыток и нейтральными ошибками. Email подтверждается отдельной проверкой владения адресом, связанной с приглашением и сессией, не простым открытием ссылки.

### Срок

По ADR-148 три календарных дня с момента отправки в бизнес-часовой зоне платформы, не 72 часа. Предлагаемая трактовка: локальная дата/время отправки плюс N календарных дней, затем преобразование в UTC; точная политика неоднозначного/несуществующего локального времени DST и определения момента отправки при неизвестном результате транспорта требует согласования. Snapshot срока и зоны сохраняется при отправке, expires_at не пересчитывается при изменении настройки. До подтверждённого момента отправки не разрешать принятие; повтор доставки не продлевает срок. При now >= expires_at новое принятие запрещено. Истечение после устойчивого принятия не отменяет исходную процедуру автоматически; применяются проверки основания и авторитетная отмена.

### Состояния и однократность

```mermaid
stateDiagram-v2
 [*] --> PREPARED
 PREPARED --> ISSUED: confirmed dispatch
 PREPARED --> REVOKED
 ISSUED --> EXPIRED
 ISSUED --> REVOKED
 ISSUED --> ACCEPTED: verified email and atomic reservation
 ACCEPTED --> [*]
 EXPIRED --> [*]
 REVOKED --> [*]
```

ACCEPTED означает потребление ссылки, не назначение. Email verification и delivery status независимы. Tenant Lifecycle атомарно фиксирует принятие invitationId, номер и резерв по TargetState/PairGate; Workforce не объявляет успешное принятие до авторитетного результата. Подтверждение email привязано к invitationId, purpose, generation и подтверждённому субъекту; запрет повторного применения к другому приглашению. Проверка срока и актуальности должна входить в авторитетную границу принятия: точный протокол доверенного подтверждения Workforce и отзыва остаётся блокером. При потере ответа сверять исходный operationId; публичный повтор не выдаёт роль, сессию или чужой результат. При окончательном отказе резерв освобождается только после доказанного отсутствия эффекта; использованная ссылка не восстанавливается. Отмена после ACCEPTED относится к процедуре назначения через fence, не к повторному открытию токена. После успешного bootstrap все другие первоначальные приглашения недействительны; существующий администратор — отдельная информационная ветка без назначения и без подтверждения ClientGrant.

### Проверки безопасности (не выполнены)

| ID | Сценарий | Ожидание |
|---|---|---|
| Z02-SEC-01 | GET от почтового сканера | Нет принятия |
| Z02-SEC-02 | Ссылка без подтверждения email | Нет резерва |
| Z02-SEC-03 | Подмена адресата/purpose/generation | Отказ |
| Z02-SEC-04 | Два параллельных POST | Один эффект |
| Z02-SEC-05 | now = expires_at | Новое принятие запрещено |
| Z02-SEC-06 | DST и изменение настройки | Snapshot, без пересчёта |
| Z02-SEC-07 | Перевыпуск одной пары | Другие пары не затронуты |
| Z02-SEC-08 | Утечка в лог/Referer | Секрет отсутствует |
| Z02-SEC-09 | Потеря ответа принятия | Сверка без нового резерва |
| Z02-SEC-10 | Restore старой БД | Lockdown до сверки потребления/отмены |
| Z02-SEC-11 | Уже назначенный другой администратор | Нейтральный отказ |
| Z02-SEC-12 | Заблокированный администратор | Нет нового назначения |

Проектные решения: HMAC, отдельная проверка email, ограниченный контекст, модель состояний и календарная трактовка. Не утверждены точные параметры rate limit, сроки хранения, DST, транспорт, ключевой контур, авторитетный протокол подтверждения/отзыва. Аудит фиксирует факты ADR-148 без секретов; не смешивать открытие и принятие. OpenAPI/DDL не изменены, тесты не выполнены, SVG/Mermaid визуально не проверены.

### Прогресс Z-02

7/12 блоков предварительно описаны (58,3%); Invitation Security добавлен. Остаются Workforce Integration, Tenant Readiness, OpenAPI/DDL Synchronization, Integration/Recovery Tests, Final Architecture Audit. Это счётчик проектных блоков, не готовность реализации. Z-02 открыт.


## 6.2.4.3.179–186 — Workforce Integration

[Проект в спецификации Workforce](14-workforce-identity-link-service.md), [SVG](../03-architecture/images/z02-workforce-integration.svg). Сохранены Person, Employee, Employment, User, AccountReference, ExternalIdentityLink и Keycloak. Не связывать по email автоматически; ACTIVE/BLOCKED занимают единственную текущую Account по FR-009, FR-014 ограничивает действующую системную принадлежность. Не создавать вторую Account при неизвестном результате Keycloak; сверять устойчивую операцию. Подтверждённый результат Workforce не является ролью или безотзывным permit. Открыты глобальная уникальность в Б3, сопоставление идентичности, обязательные кадровые поля, идемпотентность Keycloak и отзыв основания перед назначением. Отмена не уничтожает независимые права. Тесты не выполнены.

Прогресс: 8/12 (66,7%) блоков с предварительной детализацией. Остались Tenant Readiness, OpenAPI/DDL Synchronization, Integration/Recovery Tests, Final Architecture Audit. Z-02 открыт; машинные контракты не изменены.


## 6.2.4.3.187–194 — Tenant Readiness & Client Access Activation

[Проект в Tenant Lifecycle](13-tenant-lifecycle-service.md), [SVG](../03-architecture/images/z02-tenant-readiness.svg). Разделены setup READY, Tenant ACTIVE, текущая готовность и Grant ACTIVE. Все обязательные Б3 размещения, Workforce и первоначальное назначение с ACK проверяются до setup READY; FR-026 после отдельного ACK требует повторной проверки всех оснований. Обнаружен риск циклического ожидания первого CLIENT (Tenant ACTIVE / первый Grant ACTIVE); точный порядок требует согласования, PENDING_AUDIT не даёт доступа. Открыты контракт текущей готовности и межсервисная сериализация утраты основания. 14 проектных сценариев, не выполнены.

Прогресс: 9/12 (75%) блоков предварительно описаны. Остались OpenAPI/DDL Synchronization, Integration/Recovery Tests, Final Architecture Audit. Z-02 открыт; машинные контракты не изменены.


## 6.2.4.3.195–202 — OpenAPI / DDL Synchronization (проект)

![Синхронизация](../03-architecture/images/z02-contract-synchronization.svg)

| Контур | Действующий контракт | Проект / пробел |
|---|---|---|
| Counterparty | updateLocalCounterparty, ContactPersonInput без ID | [OpenAPI proposal](openapi/counterparty-z02-proposal.yaml), [candidate SQL](sql/counterparty-z02-candidate-proposal.sql); PATCH schema пока не подключена, миграция клиентов открыта |
| Tenant Lifecycle | createOrGetTenant, markTenantReady | [coordination SQL](sql/z02-coordination-proposal.sql); внутренние команды и текущая готовность не синхронизированы |
| Workforce | createOrLinkAccount, getAccountOperation, getAccountState | Подготовка кандидата, адресное приглашение, проверка email и глобальная уникальность требуют контракта |
| Access Management | assignUserRole, grantClientAccess, acquireOperationPermit | [assignment SQL](sql/z02-initial-assignment-proposal.sql); специальная команда bootstrap/cancel и межсервисные основания открыты |
| Independent Audit | ADR-132 / FR-030 | Схемы подготовки, результата и отмены требуют сверки; не публиковать секреты |
| Events | существующий каталог | Не вводить новые нормативные события до согласования payload, владельца, версии и подписчиков |

OpenAPI proposal содержит отдельный PUT выбора кандидата и неподключённый компонент ContactPersonUpdateInput. Это не полная замена базового API; статус 409 при необходимости отмены, 503 при недоступности проверки. Формат ETag, совместимость старых клиентов, чтение выбора и стандартные error DTO требуют согласования. Не выдавать роль или приглашение через PUT.

SQL proposal Access Management моделирует локальный guard, операцию с терминальным запретом до prepare, уникальность незавершённого/завершённого назначения и исторический факт с локальным FK RoleAssignment. Не доказывает соответствие организации/типа роли, неизменяемость факта, идентичность ACK, полноту истории, права, outbox или удалённые условия; требует транзакционного протокола, backfill и DR. Существующий PENDING_AUDIT RoleAssignment необходимо согласовать с отдельной операцией, не создавать две независимые точки назначения. Не исполнять как миграцию.

### Проверки для следующего прохода

Z02-CTR-01 OpenAPI validation/ref resolution; 02 old/new PATCH compatibility; 03 same-card FK and duplicate IDs; 04 cancellation before prepare; 05 concurrent assignment; 06 ACK binding; 07 terminal fact immutability; 08 role/organization consistency; 09 no secrets in events; 10 migration/backfill and DR. Не выполнены.

Прогресс: 10/12 (83,3%) блоков имеют предварительную детализацию, включая частичную синхронизацию машинных контрактов. Полная синхронизация не достигнута. Остаются Integration/Recovery Tests и Final Architecture Audit. Базовые OpenAPI, DDL, ADR не изменены. Проекты не валидированы и не исполнены; SVG визуально не проверен. Z-02 открыт.


## 6.2.4.3.203–210 — Integration, Concurrency & Disaster Recovery Tests

[Проект плана испытаний](z02-integration-recovery-test-plan.md), [SVG](../03-architecture/images/z02-integration-recovery.svg). 24 дополнительных сценария с трассировкой TEN-Z02-01–08, детерминированными барьерами конкурентных транзакций, авторитетными критериями результата и восстановлением по ADR-138. Не заменяют AC-22/26/27/29/30. Все NOT RUN; отдельные критерии заблокированы нерешёнными контрактами. Прежняя валидация базовых DDL/OpenAPI в 06.34 не покрывает новые проекты. CI и стенд не созданы, SVG визуально не проверен.

Прогресс: 11/12 (91,7%) блоков предварительно описаны; остаётся Final Architecture Audit. Это не показатель прохождения тестов или готовности реализации. Z-02 открыт.


## 6.2.4.3.211–218 — Final Architecture Audit & Design Freeze Assessment

[Итоговый предварительный аудит](z02-final-architecture-audit.md), [SVG](../03-architecture/images/z02-freeze-gates.svg). Сверены положения ADR-148, ADR-131/132, FR-021/026 и индекс 12 проектных блоков. B01–B08 — открытые проектные/контрактные решения, B09 — барьер верификации. ADR-131 регулирует действующий ClientGrant и не является готовым протоколом первоначального назначения. FR-021 допускает подготовку по решению Исполнителя и достоверному факту заключения, но не предоставляет доступ. ACK подтверждает приём события, не окончательный commit роли.

Прогресс: 12/12 (100%) предварительной детализации по рабочей шкале. Design Freeze NOT READY, техническое закрытие Z-02 не заявляется. Следующий проход — разрешение B01–B08 и синхронизация контрактов, затем B09. Полнота переноса всей истории чатов не доказана; тесты и визуальная проверка не выполнены. Раздел 01, принятые ADR и базовые машинные контракты не изменены.


## 6.2.4.3.219–225 — Z02-B01 Eligibility Serialization

[Проект решения B01](z02-b01-eligibility-serialization.md), [SVG](../03-architecture/images/z02-b01-eligibility.svg). Предлагается durable hold у Workforce, немедленное закрытие допуска и cancel-or-resolve у владельца назначения. Критическое ограничение: commit роли может победить после закрытия допуска, но до авторитетной отмены; использование роли запрещено, исторический факт может сохраниться. Требуется согласовать допустимость такой семантики и момент прекращения Employment/Account; внешние изменения Keycloak отдельно. Принятие приглашения — отдельный эффект Tenant Lifecycle. Не считать ADR-131 готовым permit для bootstrap. B01 OPEN, проект подготовлен, тесты NOT RUN. Закрыто 0/9; подготовлен проект решения 1/8 проектных блокеров. ADR и базовые контракты неизменны.


## 6.2.4.3.226–232 — Z02-B02 ClientGrant Activation Serialization

Согласование B01 Заказчиком 24.12.2026 отражено в [B01](z02-b01-eligibility-serialization.md); техническое закрытие не заявлено. [B02](z02-b02-grant-activation.md), [SVG](../03-architecture/images/z02-b02-grant-activation.svg): после ACK предлагаются долговечные holds обязательных оснований и сериализация отмены/активации у Access Management. FR-026 запрещает ACTIVE при утрате основания; компромисс B01 неприменим. Внешняя или немедленная утрата, срок действия и отказ готовности требуют отдельного решения; до него активация по непроверяемому основанию запрещена. ADR-131 сохраняется для действующего Grant. Тесты NOT RUN, базовые контракты и ADR не изменены. Проекты 2/8 (25%), согласован подход 1/8, технически закрыто 0/9. B02 OPEN.

## 6.2.4.3.233–239 — Z02-B03 Tenant Activation Ordering
B02 approach agreement recorded 24.12.2026. [B03 proposal](z02-b03-tenant-activation.md), [SVG](../03-architecture/images/z02-b03-tenant-activation.svg). First CLIENT: CREATING + READY → Grant ACTIVE → Tenant ACTIVE; no protected access before both. Temporary nonusable grant is customer-agreed; abandonment and concurrent loss remain open. B03 OPEN, tests NOT RUN. Proposals 3/8 (37.5%), approaches agreed 2/8 (25%), technical closure 0/9. ADR and normative machine contracts unchanged.

## 6.2.4.3.240–246 — Z02-B04 Global Account Uniqueness
B03 approach agreed 24.12.2026. [B04 proposal](z02-b04-global-identity.md), [SVG](../03-architecture/images/z02-b04-global-identity.svg). Global Workforce authority and durable slots proposed, B3 personnel data remains local. Dedicated Workforce DB placement is approved; identity proof and Keycloak reconciliation remain open. Proposals 4/8 (50%), agreed approaches 3/8 (37.5%), technical closure 0/9. Tests NOT RUN; normative contracts unchanged.

## 6.2.4.3.247–253 — Z02-B05 Audit & Bootstrap History
B04 approach agreed 24.12.2026. [B05 proposal](z02-b05-audit-bootstrap-history.md), [SVG](../03-architecture/images/z02-b05-audit-bootstrap.svg). Separate preparation ACK and final outcome, atomic historical fact, fail-closed backfill/restore. Proposals 5/8 (62.5%), agreed approaches 4/8 (50%), technical closure 0/9. B05 OPEN; tests NOT RUN; normative contracts unchanged.

## 6.2.4.3.254–260 — Z02-B06 Recovery Consistency
B05 approach agreed 24.12.2026. [B06 proposal](z02-b06-recovery-consistency.md), [SVG](../03-architecture/images/z02-b06-recovery-consistency.svg). Preserve evidence, isolate restore, reconcile all owners, proposed recovery generation and controlled resume. Irrecoverable ambiguity remains fail-closed. Proposals 6/8 (75%), agreed approaches 5/8 (62.5%), technical closure 0/9. B06 OPEN; tests NOT RUN; normative contracts unchanged.

## 6.2.4.3.261–267 — Z02-B07 Invitation Lifecycle
B06 approach agreed 24.12.2026. [B07 proposal](z02-b07-invitation-lifecycle.md), [SVG](../03-architecture/images/z02-b07-invitation-lifecycle.svg). Proposed confirmed transport acceptance clock, local calendar arithmetic with explicit DST policy, Tenant Lifecycle atomic consumption and Workforce restricted proof/delivery. Proof revocation, transport, clock and key policy remain OPEN. Proposals 7/8 (87.5%), agreed approaches 6/8 (75%), technical closure 0/9. Tests NOT RUN; normative contracts unchanged.

## 6.2.4.3.268–274 — Z02-B08 Machine Contracts
B07 approach agreed 24.12.2026. [B08 inventory and machine-readable slices](z02-b08-machine-contracts.md), [SVG](../03-architecture/images/z02-b08-machine-contracts.svg). Proposals 8/8 (100%), agreed approaches 7/8 (87.5%), technical closure 0/9. B08 OPEN; partial schemas and isolated SQL not validated; baseline contracts unchanged. B09 next; freeze NOT READY.

## 6.2.4.3.275 — Z02-B09 Verification Evidence & Design Freeze Readiness
[Evidence and freeze gate](z02-b09-verification-evidence.md). Baseline CI failure confirmed; proposal YAML 409 description fixed in 6f228a5, retest pending. Baseline/proposal inventory separation proposed; DDL execution skipped. Proposals 8/8, approaches agreed 7/8, technical closure 0/9. Freeze NOT READY. Next: 6.2.4.3.276.

## 6.2.4.3.276 — Z02-B09 CI Contract Inventory Separation & Remediation
B08 approach and B09 verification model agreed by customer 24.12.2026. [Explicit inventory](contract-inventory.json): 70 baseline and 7 proposal files. Commits 48037da and 09344d0 classify and separately statically validate proposals while retaining baseline checks. Prior run 51591262527 failed; new CI result not yet confirmed. Proposal SQL execution and semantic tests remain open. Scope matches existing top-level globs; .psql bundle outside scope. Approaches 8/8 (100%), technical closure 0/9. Freeze NOT READY.

```mermaid
flowchart TD
 A[Explicit inventory] --> B[70 baseline files]
 A --> C[7 proposal files]
 A --> X[Unclassified or missing: FAIL]
 B --> D[Strict baseline validation]
 C --> E[Proposal static validation]
 D --> F[Required CI gate]
 E --> F
 F --> G[Baseline PostgreSQL execution]
```
Next: 6.2.4.3.277 — CI evidence and isolated proposal SQL execution.

**Актуализация AP-01:** для ClientGrant действует EA-01–EA-14 в service-architecture.md; прежние предложения holds и текущего SIGNED заменены. Первоначальное назначение B01 сохраняет собственные правила. Технические контракты и испытания остаются открытыми.

## AP-03 — срок приглашения

ET-06–ET-08: авторитетный владелец проверяет срок при принятии приглашения; фоновое истечение не является механизмом допуска. Правомерно принятое до срока приглашение допускает продолжение процедуры после срока, включая поздний ACK, при сохранении иных обязательных оснований. Повтор не создаёт нового принятия. Проверка атомарности принятия относительно срока, конкурентных повторов и восстановления OPEN; испытания NOT RUN.
