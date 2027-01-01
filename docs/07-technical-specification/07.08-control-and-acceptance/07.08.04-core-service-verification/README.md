# 07.08.04. Проверки базовых сервисов

[← 07.08. Контроль и приёмка](../README.md)

Статус: CLOSED.

## 1. Порядок проверок

Обязательный объект — пять базовых сервисов, их авторитетные состояния, штатные операции и локальные ограничения данных. Сценарии выполняются на конкретной сборке с данными согласно [07.08.01. Тестовые окружения и данные](../07.08.01-test-environments-and-data.md). Для каждого ID фиксируются начальное состояние, вызовы и инициатор, точные идентификаторы и поколения, наблюдаемое состояние после commit, коды/результаты API, применимые события и доказательства независимого аудита. Общие требования к покрытию и контрактным проверкам — [07.08.02. Трассировка требований](../07.08.02-requirements-traceability.md) и [07.08.03. Верификация контрактов и моделей данных](../07.08.03-contract-and-data-model-verification.md). Все варианты в одной строке проверяются отдельно. Для гонок и отказов применять управляемую остановку на заданных границах, синхронизацию конкурирующих вызовов и повтор исходной операции; время ожидания не подтверждает результат.
## 7. Исполняемые проверки и критерий покрытия

| Локальные и структурные проверки | Назначение и ограничение доказательства |
|---|---|
| [test-a02-participation.sql](../../../10-testing-and-acceptance/scripts/onboarding/test-a02-participation.sql) | Локальный guard подписанного и непрекращённого основания; не подтверждает готовность/полномочие/ACK внешних владельцев. |
| [test-client-grant-activation-basis.sql](../../../10-testing-and-acceptance/scripts/client-access/test-client-grant-activation-basis.sql), [test-audit-ack-evidence.sql](../../../10-testing-and-acceptance/scripts/audit/test-audit-ack-evidence.sql) | Точное поколение/основание, неизменяемое доказательство ACK, локальные запреты. Не проверяют подлинность живого межсервисного ответа. |
| [test-client-grant-revocation.sql](../../../10-testing-and-acceptance/scripts/client-access/test-client-grant-revocation.sql) | Монотонные переходы Grant/permit, drain и evidence. Проверки реального чтения/передачи ответа и авторитетного исхода выполняются на сервисах. |
| [test-current-onboarding.py](../../../10-testing-and-acceptance/scripts/onboarding/test-current-onboarding.py), [test-current-onboarding-concurrency.py](../../../10-testing-and-acceptance/scripts/onboarding/test-current-onboarding-concurrency.py) | Локальные ограничения и конкуренция устойчивых операций первоначального подключения, не замена межсервисным испытаниям. |
| [Documentation validation](../../../../.github/workflows/documentation-validation.yml) | Структурный и локальный технический контроль, включая DDL PostgreSQL 18.7 и модельные fixture; зелёный workflow не доказывает прохождение прикладных API или реальных Keycloak, transport и producer/consumer. |

Обязательны также точные проверки OP-01–OP-13 и PT-01–PT-08 согласно [07.05.06. Авторизация и отзыв доступа](../../07.05-cross-cutting-processes/07.05.06-authorization-and-access-revocation.md); проверки барьера восстановления по [07.05.11. Межсервисная согласованность и восстановление](../../07.05-cross-cutting-processes/07.05.11-consistency-and-recovery.md); цели EA-01–EA-14 из [Верификация архитектуры](../../../04-architecture/04.19-architecture-verification.md) (EA-14 — ревью границ будущего этапа, не функциональное испытание), регрессии B02-T01–T10 и применимые контрактные проверки B08-T01–T15 по действующим профильным контрактам. Проверки proposal/моделей выполняются изолированно и не добавляют функций текущему этапу. Отказ, повтор, незавершённость и неизвестность требуют доказательств, что авторитетное состояние и запрещённые эффекты не изменены. Доказательства выполнения распределённых и сквозных сценариев проверяются в [07.08.06. Сквозные функциональные испытания](../07.08.06-end-to-end-functional-verification/README.md) и [07.08.07. Проверки безопасности, изоляции и согласованности](../07.08.07-security-isolation-and-consistency-verification/README.md). Не засчитывать DDL, mock или oracle как исполнение функционального критерия. Положительные проверки смены/восстановления единственного администратора, автоматического управления состоянием Account по кадровым событиям, пользовательских ролей или управления НСИ вне прототипа.

Допуск по базовым сервисам требует успешных применимых сценариев, трассировки каждого AC и фактических доказательств из [10. Тестирование и приёмка](../../../10-testing-and-acceptance/README.md), с общим критерием [07.08.09. Критерии допуска и приёмки](../07.08.09-release-and-acceptance-criteria.md).

## Содержание

- [07.08.04.01. Проверки Organization Service](07.08.04.01-organization-service.md)
- [07.08.04.02. Проверки Participation & Accession Service](07.08.04.02-participation-accession-service.md)
- [07.08.04.03. Проверки Tenant Lifecycle Service](07.08.04.03-tenant-lifecycle-service.md)
- [07.08.04.04. Проверки Workforce & Identity Link Service](07.08.04.04-workforce-identity-link-service.md)
- [07.08.04.05. Проверки Access Management Service](07.08.04.05-access-management-service.md)
