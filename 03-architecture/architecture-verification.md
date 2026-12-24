# Верификация архитектуры

[← Назад к архитектуре](README.md#содержание)

## Подход

Архитектурная проверка устанавливает соответствие FR, принятым ADR и ASR. Проверка документации не заменяет стендовые испытания.

| ASR | Проверяемое свойство | Профильный подраздел |
|---|---|---|
| ASR-01 | Глобальная идентичность | [strategic-ddd](strategic-ddd.md) |
| ASR-02 | Один тенант и переходы | [multitenancy-architecture](multitenancy-architecture.md) |
| ASR-03 | Изоляция Б3 | [data-architecture](data-architecture.md) |
| ASR-04 | Актуальные полномочия | [security-architecture](security-architecture.md) |
| ASR-05 | Person, Employee, User, Account | [tactical-ddd](tactical-ddd.md) |
| ASR-06 | Направленные клиентские связи | [multitenancy-architecture](multitenancy-architecture.md) |
| ASR-07 | Целостность договора и документа | [tactical-ddd](tactical-ddd.md) |
| ASR-08 | Процесс и предметный владелец | [business-process-architecture](business-process-architecture.md) |
| ASR-09 | Надёжная доставка | [integration-architecture](integration-architecture.md) |
| ASR-10 | Независимый аудит | [security-architecture](security-architecture.md) |
| ASR-11 | Защищённые представления и поиск | [frontend-architecture](frontend-architecture.md) |
| ASR-12 | Совместимость контрактов | [integration-architecture](integration-architecture.md) |
| ASR-13 | Восстановление и диагностика | [reliability-recovery](reliability-recovery.md) |
| ASR-14 | Границы прототипа | [logical-architecture](logical-architecture.md) |

```mermaid
flowchart LR
 F[FR и ADR] --> A[ASR и инварианты]
 A --> T[Сценарии проверки]
 T --> E[Фактические свидетельства]
 E --> R[Результат и замечания]
```

Для каждого испытания фиксируются версия, предусловия, воздействие, ожидаемый и фактический результат, свидетельство и статус. AT-01–AT-21 остаются обязательными критериями будущей стендовой проверки; их прохождение не заявляется. Методика и протоколы относятся к разделам 07 и 09. CI Markdown/FR/контрактов подтверждает только соответствующие автоматизированные проверки.


## Трассировка обязательных проверок AT

Единый подробный перечень всех 21 проверок и ожидаемых результатов ведётся в [06.8 — Техническая проверка, раздел 6](../06-technical-specification/08-technical-verification-sequence.md#6-архитектурные-проверки-at-01at-21). Здесь приведён архитектурный указатель, без дублирования технических условий.

| Проверки | Область | Архитектурный подраздел |
|---|---|---|
| AT-01, AT-03 | Изоляция и независимость отношений | [multitenancy-architecture](multitenancy-architecture.md) |
| AT-02, AT-19 | Конкурентный отзыв и допуск | [security-architecture](security-architecture.md) |
| AT-04–06 | Атомарность и доставка | [integration-architecture](integration-architecture.md) |
| AT-07–08 | Подтверждение и независимость аудита | [security-architecture](security-architecture.md) |
| AT-09–10, AT-21 | Восстановление | [reliability-recovery](reliability-recovery.md) |
| AT-11 | Независимость сервисных релизов | [service-architecture](service-architecture.md) |
| AT-12 | Совместимость контрактов | [integration-architecture](integration-architecture.md) |
| AT-13 | Идентичность и полномочия | [security-architecture](security-architecture.md) |
| AT-14 | Внешняя договорная граница | [business-process-architecture](business-process-architecture.md) |
| AT-15, AT-20 | Миграции и единый релиз | [architecture-evolution](architecture-evolution.md) |
| AT-16–18 | Подготовка, роли и маршрутизация Б3 | [data-architecture](data-architecture.md) |

Все 21 проверки обязательны; фактическое прохождение не подтверждено.

## Контрольная модель пяти организаций

Логическая проверочная топология: В — Владелец; А и Б — Пользователи; К1 и К2 — Клиенты. А связан с К1 и К2, Б — с К1. У К1 один тенант и две независимые связи. Локальные карточки К1 у А и Б ссылаются на одну глобальную Organization, но не объединяют хозяйственные данные.

| Субъект | Разрешённая область | Негативная проверка |
|---|---|---|
| А | Собственные данные и отношения А–К1, А–К2 | Нет доступа к внутренним данным Б или К1 |
| Б | Собственные данные и отношения Б–К1 | Нет доступа к А–К2 и управлению связью А–К1 |
| К1 | Разрешённые представления А и Б при действующих основаниях | После отзыва А недоступны данные А, сохраняется разрешённая область Б |
| К2 | Разрешённые отношения с А | Нет доступа к данным Б и К1 |
| В | Административные полномочия и отдельный собственный хозяйственный контур | Административная роль сама по себе не даёт хозяйственный доступ к другим организациям |

```mermaid
flowchart LR
 A[А] --> K1[К1]
 A --> K2[К2]
 B[Б] --> K1
 V[Владелец] --- P[Административный контур]
```

Стрелки А/Б → К обозначают направленные клиентские связи, не сетевые вызовы. Это проверочная модель AT-01–03/19, а не утверждение о наличии записей на стенде.
