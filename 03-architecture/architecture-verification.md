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

## Контрольная модель пяти организаций

Логическая проверочная топология: В — Владелец; А и Б — Пользователи; К1 и К2 — Клиенты. А связан с Б, К1 и К2, Б — с К1. Б одновременно Пользователь и Клиент А; всего пять организаций и пять тенантов (ADR-053/121). У К1 один тенант и две независимые связи. Локальные карточки К1 у А и Б ссылаются на одну глобальную Organization, но не объединяют хозяйственные данные.

| Субъект | Разрешённая область | Негативная проверка |
|---|---|---|
| А | Собственные данные и отношения А–Б, А–К1, А–К2 | Нет доступа к внутренним данным Б или К1 вне разрешённого контекста |
| Б | Собственные данные, отношения Б–К1 и разрешённое клиентское представление А при ACTIVE Grant А → Б | Нет доступа к А–К2, внутренним данным А и управлению связью А–К1 |
| К1 | Разрешённые представления А и Б при действующих основаниях | После отзыва А недоступны данные А, сохраняется разрешённая область Б |
| К2 | Разрешённые отношения с А | Нет доступа к данным Б и К1 |
| В | Административные полномочия и отдельный собственный хозяйственный контур | Административная роль сама по себе не даёт хозяйственный доступ к другим организациям |

```mermaid
flowchart LR
 A[А] --> B[Б]
 A --> K1[К1]
 A --> K2[К2]
 B --> K1
 V[Владелец] --- P[Административный контур]
```

Стрелки между организациями обозначают направленные клиентские связи, не сетевые вызовы. Это проверочная модель AT-01–03/19, а не утверждение о наличии записей на стенде.

Дополнительная проверка ADR-053/121: отзыв А → Б не прекращает участие Б как Пользователя, его собственный тенант и предоставленную им связь Б → К1. Сценарий проверяется отдельно от отзыва А → К1.

## Указатель функциональных требований

Перечень сформирован по согласованному реестру FR этапа 0: 60 действующих требований; FR-011 и FR-036 отсутствуют в актуальном реестре. Указатель определяет первичный раздел для содержательной проверки, но не подтверждает полноту реализации или соответствия карточке FR.

| FR | Требование | Первичный подраздел |
|---|---|---|
| [FR-001](../02-functional-requirements/stage-0/03-requirements/FR-001.md) | Регистрация глобальной идентичности организации | [strategic-ddd](strategic-ddd.md) |
| [FR-002](../02-functional-requirements/stage-0/03-requirements/FR-002.md) | Ведение юридических и регистрационных сведений организации | [strategic-ddd](strategic-ddd.md) |
| [FR-003](../02-functional-requirements/stage-0/03-requirements/FR-003.md) | Идентификация и сопоставление организаций | [strategic-ddd](strategic-ddd.md) |
| [FR-004](../02-functional-requirements/stage-0/03-requirements/FR-004.md) | Контроль достоверности сведений организации | [strategic-ddd](strategic-ddd.md) |
| [FR-005](../02-functional-requirements/stage-0/03-requirements/FR-005.md) | Ведение реестра сотрудников | [strategic-ddd](strategic-ddd.md) |
| [FR-006](../02-functional-requirements/stage-0/03-requirements/FR-006.md) | Ведение должностей организации | [strategic-ddd](strategic-ddd.md) |
| [FR-007](../02-functional-requirements/stage-0/03-requirements/FR-007.md) | Определение трудовой принадлежности и текущей должности | [strategic-ddd](strategic-ddd.md) |
| [FR-008](../02-functional-requirements/stage-0/03-requirements/FR-008.md) | Просмотр реестра пользователей | [security-architecture](security-architecture.md) |
| [FR-009](../02-functional-requirements/stage-0/03-requirements/FR-009.md) | Создание учётной записи физического лица | [security-architecture](security-architecture.md) |
| [FR-010](../02-functional-requirements/stage-0/03-requirements/FR-010.md) | Управление состоянием учётной записи | [security-architecture](security-architecture.md) |
| [FR-012](../02-functional-requirements/stage-0/03-requirements/FR-012.md) | Аутентификация пользователя | [security-architecture](security-architecture.md) |
| [FR-013](../02-functional-requirements/stage-0/03-requirements/FR-013.md) | Применение предопределённых ролей и разрешений | [security-architecture](security-architecture.md) |
| [FR-014](../02-functional-requirements/stage-0/03-requirements/FR-014.md) | Установление и прекращение системной принадлежности | [security-architecture](security-architecture.md) |
| [FR-015](../02-functional-requirements/stage-0/03-requirements/FR-015.md) | Назначение и отзыв ролей пользователя | [security-architecture](security-architecture.md) |
| [FR-016](../02-functional-requirements/stage-0/03-requirements/FR-016.md) | Создание и отзыв пользовательских сессий | [security-architecture](security-architecture.md) |
| [FR-017](../02-functional-requirements/stage-0/03-requirements/FR-017.md) | Восстановление доступа к учётной записи | [security-architecture](security-architecture.md) |
| [FR-018](../02-functional-requirements/stage-0/03-requirements/FR-018.md) | Регистрация договора присоединения | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-019](../02-functional-requirements/stage-0/03-requirements/FR-019.md) | Прекращение договора присоединения | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-020](../02-functional-requirements/stage-0/03-requirements/FR-020.md) | Активация участия организации как Пользователя | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-021](../02-functional-requirements/stage-0/03-requirements/FR-021.md) | Создание тенанта организации | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-022](../02-functional-requirements/stage-0/03-requirements/FR-022.md) | Первоначальная настройка рабочего пространства | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-023](../02-functional-requirements/stage-0/03-requirements/FR-023.md) | Управление состоянием тенанта | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-024](../02-functional-requirements/stage-0/03-requirements/FR-024.md) | Переход тенанта Клиента в тип «Пользователь» | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-025](../02-functional-requirements/stage-0/03-requirements/FR-025.md) | Переход тенанта Пользователя в тип «Клиент» | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-026](../02-functional-requirements/stage-0/03-requirements/FR-026.md) | Предоставление доступа организации-Клиенту | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-027](../02-functional-requirements/stage-0/03-requirements/FR-027.md) | Контроль, отзыв и повторное предоставление клиентского доступа | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-028](../02-functional-requirements/stage-0/03-requirements/FR-028.md) | Контроль прав пользователей организации-Клиента | [multitenancy-architecture](multitenancy-architecture.md) |
| [FR-029](../02-functional-requirements/stage-0/03-requirements/FR-029.md) | Управление сроком действия служебного приглашения | [strategic-ddd](strategic-ddd.md) |
| [FR-030](../02-functional-requirements/stage-0/03-requirements/FR-030.md) | Независимый аудит значимых действий | [security-architecture](security-architecture.md) |
| [FR-031](../02-functional-requirements/stage-0/03-requirements/FR-031.md) | Использование общесистемных справочников | [strategic-ddd](strategic-ddd.md) |
| [FR-032](../02-functional-requirements/stage-0/03-requirements/FR-032.md) | Поиск и отбор локальных контрагентов | [strategic-ddd](strategic-ddd.md) |
| [FR-033](../02-functional-requirements/stage-0/03-requirements/FR-033.md) | Ведение сведений локальной карточки контрагента | [strategic-ddd](strategic-ddd.md) |
| [FR-034](../02-functional-requirements/stage-0/03-requirements/FR-034.md) | Создание и связывание локального контрагента | [strategic-ddd](strategic-ddd.md) |
| [FR-035](../02-functional-requirements/stage-0/03-requirements/FR-035.md) | Исполнение последовательных и параллельных шагов | [business-process-architecture](business-process-architecture.md) |
| [FR-037](../02-functional-requirements/stage-0/03-requirements/FR-037.md) | Ввод и проверка данных согласования | [business-process-architecture](business-process-architecture.md) |
| [FR-038](../02-functional-requirements/stage-0/03-requirements/FR-038.md) | Запуск процесса согласования карточки договора | [business-process-architecture](business-process-architecture.md) |
| [FR-039](../02-functional-requirements/stage-0/03-requirements/FR-039.md) | Просмотр текущего состояния процесса | [business-process-architecture](business-process-architecture.md) |
| [FR-040](../02-functional-requirements/stage-0/03-requirements/FR-040.md) | Создание и обновление задач процесса | [business-process-architecture](business-process-architecture.md) |
| [FR-041](../02-functional-requirements/stage-0/03-requirements/FR-041.md) | Выполнение предметных действий из процесса | [business-process-architecture](business-process-architecture.md) |
| [FR-042](../02-functional-requirements/stage-0/03-requirements/FR-042.md) | Контроль прав и изоляции при исполнении процессов | [business-process-architecture](business-process-architecture.md) |
| [FR-043](../02-functional-requirements/stage-0/03-requirements/FR-043.md) | Просмотр и поиск договоров организации | [tactical-ddd](tactical-ddd.md) |
| [FR-044](../02-functional-requirements/stage-0/03-requirements/FR-044.md) | Ведение карточки договора организации перевозок | [tactical-ddd](tactical-ddd.md) |
| [FR-045](../02-functional-requirements/stage-0/03-requirements/FR-045.md) | Связывание документов с договором | [tactical-ddd](tactical-ddd.md) |
| [FR-046](../02-functional-requirements/stage-0/03-requirements/FR-046.md) | Управление жизненным циклом договора | [tactical-ddd](tactical-ddd.md) |
| [FR-047](../02-functional-requirements/stage-0/03-requirements/FR-047.md) | Регистрация учётной карточки документа | [tactical-ddd](tactical-ddd.md) |
| [FR-048](../02-functional-requirements/stage-0/03-requirements/FR-048.md) | Ручной ввод внутреннего номера договора | [tactical-ddd](tactical-ddd.md) |
| [FR-049](../02-functional-requirements/stage-0/03-requirements/FR-049.md) | Регистрация внешнего юридического номера | [tactical-ddd](tactical-ddd.md) |
| [FR-050](../02-functional-requirements/stage-0/03-requirements/FR-050.md) | Организация независимых маршрутов согласования сторон | [business-process-architecture](business-process-architecture.md) |
| [FR-051](../02-functional-requirements/stage-0/03-requirements/FR-051.md) | Принятие решения по карточке договора | [business-process-architecture](business-process-architecture.md) |
| [FR-052](../02-functional-requirements/stage-0/03-requirements/FR-052.md) | Отображение персональной стартовой страницы | [frontend-architecture](frontend-architecture.md) |
| [FR-053](../02-functional-requirements/stage-0/03-requirements/FR-053.md) | Отображение очереди задач согласования | [frontend-architecture](frontend-architecture.md) |
| [FR-054](../02-functional-requirements/stage-0/03-requirements/FR-054.md) | Исполнение задачи согласования | [frontend-architecture](frontend-architecture.md) |
| [FR-055](../02-functional-requirements/stage-0/03-requirements/FR-055.md) | Просмотр контекста задачи согласования | [frontend-architecture](frontend-architecture.md) |
| [FR-056](../02-functional-requirements/stage-0/03-requirements/FR-056.md) | Внутренние личные и групповые чаты | [service-architecture](service-architecture.md) |
| [FR-057](../02-functional-requirements/stage-0/03-requirements/FR-057.md) | Межорганизационный чат | [service-architecture](service-architecture.md) |
| [FR-058](../02-functional-requirements/stage-0/03-requirements/FR-058.md) | Формирование уведомлений по событиям | [service-architecture](service-architecture.md) |
| [FR-059](../02-functional-requirements/stage-0/03-requirements/FR-059.md) | Доставка уведомлений внутри платформы | [service-architecture](service-architecture.md) |
| [FR-060](../02-functional-requirements/stage-0/03-requirements/FR-060.md) | Просмотр и обработка персональных уведомлений | [service-architecture](service-architecture.md) |
| [FR-061](../02-functional-requirements/stage-0/03-requirements/FR-061.md) | Повторная доставка уведомления после ошибки | [service-architecture](service-architecture.md) |
| [FR-062](../02-functional-requirements/stage-0/03-requirements/FR-062.md) | Поиск организаций и контрагентов по идентификационным сведениям | [frontend-architecture](frontend-architecture.md) |
