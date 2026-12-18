# 06.7. Аутентификация межсервисных вызовов

- **Статус:** техническая модель для прототипа; требует стендовой проверки.
- **Основания:** ADR-133, ADR-135, ADR-136; Keycloak как принятый IdP и .NET 11 как серверный стек.
- **Граница:** удостоверение вызывающего микросервиса для внутренних HTTPS/JSON API. Бизнес-права пользователя по-прежнему проверяет Access Management Service.

## 1. Выбранный механизм

Для внутренних синхронных вызовов используется OAuth 2.0 Client Credentials через Keycloak. Каждый микросервис имеет собственный confidential client и включённый service account. Отдельный service mesh, API Gateway и инфраструктура выдачи сертификатов для этого не вводятся.

Client Credentials подтверждает идентичность вызывающего приложения, но сам по себе не подтверждает права конечного пользователя. Получатель отдельно проверяет actor/context и, для защищённых операций, получает Operation Permit у Access Management Service.

## 2. Настройка Keycloak

Для каждого микросервиса:

1. Создаётся отдельный OIDC client с уникальным `client_id`.
2. Включается `Client authentication` и `Service accounts roles`.
3. Выдаётся только минимальная роль/permission, необходимая для конкретных внутренних API получателей.
4. `Full Scope Allowed` не включается; разрешённые scope/roles задаются явно. Для каждого внутреннего API настраивается явный audience mapper, чтобы токен предназначался конкретному получателю.
5. Client secret хранится в secret store и не включается в Git, appsettings или журналы.
6. Access token запрашивается через token endpoint realm с `grant_type=client_credentials`.

Service account Tenant Lifecycle Service используется для запросов к provisioning operations микросервисов. Provisioning operation принимает запрос только от доверенного client_id Tenant Lifecycle Service. Для lookup каталога каждый микросервис обращается к Tenant Lifecycle Service под собственной сервисной идентичностью.


## 2.1. Защищённое соединение с Keycloak и reverse proxy

- Все обращения приложений к OIDC discovery, token endpoint и JWKS Keycloak выполняются по HTTPS с проверкой цепочки доверия и имени сервера. Отключение проверки сертификата не допускается.
- Публичный hostname Keycloak задаётся полным HTTPS URL. При работе за Caddy применяется `proxy-headers=xforwarded`; `proxy-trusted-addresses` ограничивается адресом или CIDR внутренней сети Caddy. Keycloak не должен доверять forwarded headers от произвольных контейнеров.
- Caddy проксирует запросы к HTTPS listener Keycloak (TLS re-encryption). Сертификат Keycloak содержит DNS SAN, совпадающий с именем upstream; Caddy доверяет CA, выпустившему этот сертификат. HTTP upstream и `tls_insecure_skip_verify` запрещены.
- Keycloak не публикует HTTP listener в сетях приложения. Порт HTTPS доступен только Caddy и тем внутренним сервисам, которым необходимы OIDC endpoints. Прямой доступ к административным маршрутам и realm `master` из публичной сети закрыт.
- Сервисные учётные данные Client Credentials хранятся вне Git и образов, передаются в контейнер при запуске из защищённого хранилища окружения и не попадают в журналы.

- [Keycloak 26.8.3 — reverse proxy](https://www.keycloak.org/server/reverseproxy), [hostname](https://www.keycloak.org/server/hostname) и [Keycloak JS 26.2.5 release notes](https://www.keycloak.org/docs/26.2.5/release_notes/).

## 3. Проверка токена получателем

Каждый внутренний API доступен по HTTPS во внутренней сети и проверяет access token через ASP.NET Core JWT Bearer:

- подпись по ключам доверенного issuer/realm;
- точный `iss`;
- `aud`, соответствующий API получателя;
- срок действия `exp` и, если присутствует, `nbf`;
- `client_id`/`azp` и соответствие allowlist разрешённых вызывающих сервисов;
- минимальные роли/permissions для запрошенной операции.

Токен с неверным issuer, audience, подписью, сроком или неизвестным client_id отклоняется до выполнения бизнес-операции. Для недоступности Keycloak при проверке новых токенов не вводится fallback на анонимный или общий сервисный доступ; уже выданный токен может проверяться по кешированным ключам подписи до истечения срока действия.

## 4. Пользовательский контекст и Operation Permit

1. Входящий пользовательский запрос аутентифицируется отдельно по пользовательскому OIDC access token.
2. Сервис формирует внутренний контекст `actor_id`, `organization_id`, `correlation_id` и `causation_id` из проверенного пользовательского запроса и собственных серверных данных. `actor_id` — внутренний идентификатор User, разрешённый через Workforce & Identity Link Service по проверенному субъекту Keycloak; он не берётся из произвольного поля клиента.
3. При внутреннем HTTPS-вызове сервис передаёт собственный service access token и единый Actor Context в HTTP-заголовках: `X-Actor-Id` и `X-Organization-Id`. Идентичность вызывающего сервиса (`calling_service`) определяется только по проверенному `client_id`/`azp` service token и никогда не принимается из заголовка. `X-Actor-Id` и `X-Organization-Id` формирует доверенный сервис из проверенного пользовательского контекста; получатель принимает их только в связке с разрешённой service identity, проверяет пользователя и scope самостоятельно и не трактует контекст как готовое разрешение. Для пользовательского bearerAuth-запроса эти заголовки не принимаются как источник идентичности: actor и организация определяются принимающим сервисом из проверенного токена и серверных данных.
4. Для защищённого чтения/изменения получатель самостоятельно проверяет необходимые основания через Access Management Service и получает permit для собственного `service_id` и типа операции. Access Management дополнительно проверяет актуальность User/RoleAssignment и ClientGrant; один `actor_id` не является разрешением.
5. Access Management Service проверяет ClientGrant, поколение `access_version`, пользователя и целевой сервис. Без permit доступ к защищённым данным не начинается.
6. Получатель не принимает от вызывающего `organization_id`, `tenant_id`, роль или `service_id` как самостоятельное основание доступа.

В прототипе внутренние сервисы являются доверенными компонентами платформы и могут передавать подтверждённый ими actor context. Это не эквивалент делегированного OAuth-токена пользователя. Защита от компрометации доверенного микросервиса и полноценный OAuth Token Exchange не входят в текущую реализацию; при необходимости это отдельное усиление модели.

### 4.1. Единый HTTP transport-контракт запроса

Для внутренних HTTPS/JSON API применяется единый набор заголовков, соответствующий логическим полям ADR-133:

| HTTP header | Поле ADR-133 | Правило |
|---|---|---|
| `X-Request-Id` | `request_id` | Идентификатор конкретного HTTP-запроса; обязателен |
| `X-Correlation-Id` | `correlation_id` | Сквозной идентификатор цепочки вызовов; обязателен |
| `X-Causation-Id` | `causation_id` | Идентификатор непосредственной причины; передаётся, если запрос является следствием другой команды/события |
| `X-Actor-Id` | `actor` | Внутренний User ID; передаётся только для вызова по инициативе пользователя |
| `X-Organization-Id` | organization scope | Организационный контекст; передаётся только для вызова по инициативе пользователя и проверяется получателем |
| `Idempotency-Key` | `idempotency_key` | Используется изменяющей командой, если применимо по 06.7 |

`calling_service` не передаётся отдельным HTTP-заголовком: он определяется из проверенной service identity (`client_id`/`azp`). `tenant_id` и `expected_version` не вводятся как универсальные заголовки; они передаются в конкретном контракте только при наличии соответствующего функционального основания. Заголовки Actor Context не являются доказательством полномочия и не могут поступать от браузера как доверенные значения. Получатель связывает их с service token, проверяет actor и организационный scope по собственным данным. `X-Request-Id` и `X-Correlation-Id` обязательны для всех внутренних API; `X-Causation-Id` — когда имеется причинная операция.

## 5. Технические ограничения

- Внутренние endpoints не публикуются через публичные маршруты Caddy.
- Внутренние API доступны только из разрешённой серверной сети/контейнерной сети.
- Для каждого вызова используется отдельный токен вызывающего сервиса; общий client_id для всех микросервисов не создаётся.
- Токены кешируются только на стороне серверного приложения до истечения срока действия с небольшим запасом; refresh token для Client Credentials не используется.
- Client secret и access token не попадают в журналы, трассировки и сообщения об ошибках.
- Роли service account в Keycloak не заменяют PostgreSQL grants и не дают прямого доступа к БД.

## 6. Проверки стенда

| ID | Проверка | Ожидаемый результат |
|---|---|---|
| S2S-01 | Вызов внутреннего API с корректным service token | Запрос принят для разрешённого client_id |
| S2S-02 | Токен с неверным `aud` или `iss` | HTTP 401; бизнес-операция не выполняется |
| S2S-03 | Токен неизвестного client_id | HTTP 403; вызов не выполняется |
| S2S-04 | Микросервис A вызывает endpoint, разрешённый только сервису B | Отказ по allowlist/permission |
| S2S-05 | Внутренний запрос подменяет `service_id` | Получатель использует идентичность токена и отклоняет подмену |
| S2S-06 | Внутренний запрос передаёт чужой `actor_id` или `organization_id` | Access Management не выдаёт permit без проверки основания |
| S2S-07 | Keycloak недоступен при запросе нового токена | Новый вызов не получает анонимный fallback; действующий токен проверяется по сроку и подписи |
| S2S-08 | Поиск секрета в Git и логах | Client secrets и access tokens отсутствуют |

## 7. Связанные материалы

- [ADR-133 — межсервисные контракты](../project-management/06-decision-log/ADR-133-minimal-interservice-contracts-for-prototype.md)
- [ADR-131 — Operation Permit](../project-management/06-decision-log/ADR-131-versioned-serialized-client-access-revocation.md)
- [06.3 — provisioning и каталог](03-tenant-database-provisioning-and-catalog.md)
- [06.4 — Operation Permit](04-operation-permit-and-access-revocation.md)
- [Keycloak 26.8 — Service Accounts](https://www.keycloak.org/docs/26.8.1/server_admin/#_service_accounts)
- [ASP.NET Core 11 — JWT Bearer authentication](https://learn.microsoft.com/en-us/aspnet/core/security/authentication/configure-jwt-bearer-authentication?view=aspnetcore-11.0)