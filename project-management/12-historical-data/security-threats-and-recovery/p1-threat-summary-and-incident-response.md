# Сводная карта STRIDE и реагирование на инциденты

**Статус:** историческая модель для дополнительного анализа безопасности. Не утверждает новые права, механизмы доступа, технологии, сроки отзыва, этапы реализации или результаты испытаний. [Содержание и границы использования](README.md).

Разделы 10–11 исторической архитектуры безопасности P1. SHA-256 исходного документа: `a519df4aaef24c7b6407f69d17921b0c009dffb1adbcfbc4e8d5781be341999f`.

---

## 10. Threat Model — модель угроз STRIDE

| Угроза | Пример атаки/сбоя | Обязательный контроль | Проверка |
|---|---|---|---|
| Spoofing — подмена идентичности | Поддельный JWT, IAM subject или workload | Проверка issuer/signature/audience, mTLS, workload registration, account binding | Negative auth tests, PoC workload |
| Tampering — подмена данных | Изменение tenant_id, placement, Grant или версии документа | Серверный scope, CAS/generation, DB-side fencing, неизменяемые версии | VT-36, fencing PoC, concurrency tests |
| Repudiation — отказ от действия | Отрицание критического изменения или согласования | Независимое AuditEvidence, correlation/causation, привязка approvals к версии | Audit integrity tests |
| Information Disclosure — раскрытие | IDOR, cross-tenant read, утечка PII/secret в логах или backup | Owner/Tenant isolation, server authorization, secret redaction, encryption, least privilege | Tenant isolation, log scanning, restore access tests |
| Denial of Service — отказ в обслуживании | Перегрузка Gateway, IAM, DB или брокера | Rate limits, quotas, bounded retries, circuit breakers, backup/recovery | Load and resilience tests |
| Elevation of Privilege — повышение прав | Self-approval, role escalation, stale Grant, compromised worker | SoD, CRIT, independent approval, generation, least privilege, workload isolation | SOD/CRIT tests, revoke-vs-write tests |

Обязательные сценарии для P1:
- spoofing tenant_id и подмена tenant context;
- IDOR к чужому договору, документу, задаче и файлу;
- повторное использование JWT после блокировки Account/Employment/Grant;
- конкурентный revoke-vs-commit и устаревший generation;
- захват/самоназначение первого или дополнительного администратора;
- неправомерная реактивация Tenant или Account;
- гонка decommission/migration/placement change;
- компрометация Keycloak admin, workload, CI/CD или secrets authority;
- доступ к резервным копиям и восстановленной Tenant DB;
- утечка ПДн/секретов через логи, trace, сообщения, экспорт и поддержку;
- изменение или удаление аудиторских доказательств;
- обход согласования, подмена версии параметров C2/C3 и злоупотребление CE.

Threat Model 15 и профильные тестовые спецификации остаются источниками подробных угроз/сценариев; таблица выше — сводная P1-карта, не замена полного threat register.

## 11. Incident Response и Compromise Recovery

Для инцидента безопасности применяется единый управляемый цикл:

1. **Detect — обнаружить:** сигнал Observability/Security, обращение или независимое аудиторское событие.
2. **Triage — классифицировать:** определить активы, контуры, tenant scope, возможные данные и критичность.
3. **Contain — локализовать:** CE-блокировка Account/Grant/Tenant, отзыв workload credential, изоляция компонента/сети/DB writer. CE не используется для предоставления новых прав.
4. **Preserve Evidence — сохранить доказательства:** независимый аудит, snapshots/логи с контролем целостности, временная шкала, без изменения исходных доказательств.
5. **Eradicate — устранить:** удалить вредоносный доступ/артефакт, ротировать секреты и ключи, исправить уязвимость.
6. **Recover — восстановить:** доверенное развёртывание, новая workload identity/credential, сверка Account/IAM, Grant, Tenant Placement и DB fencing; восстановление данных по Recovery Gate.
7. **Validate — проверить:** независимая проверка безопасности, доступа, целостности и отсутствия stale writer.
8. **Close — закрыть:** пост-инцидентный разбор, корректирующие меры и подтверждённый audit record.

Компрометация runtime workload не должна автоматически давать доступ к build/deploy identity, DBA, ключам аудита или секретам других тенантов. При компрометации корня доверия, ключевого issuer, IAM admin или привилегированной инфраструктуры требуется более широкий отзыв и восстановление доверия по профильной модели Compromise Recovery. Восстановление из backup не восстанавливает старые credentials, сессии или fencing epoch.
