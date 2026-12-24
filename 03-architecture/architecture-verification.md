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

<a id="ap-07--трассировка-согласованных-инвариантов"></a>
## AA-07 — трассировка согласованных инвариантов

Согласовано 24.12.2026. Ниже архитектурные цели проверки, а не техническая методика или свидетельства. Все 40 инвариантов AGREED; испытания новой модели NOT RUN. Ссылки AT обозначают связанную область, не утверждают, что действующий AT полностью покрывает цель. Для каждой цели требуется подтверждение покрытия в разделе 06/07; при отсутствии сценария — дополнение там. EA-14 проверяется ревью границы этапа, не стендовым тестом будущей функции.

| Инвариант | Основание | ASR | Архитектурный механизм (владелец описания) | Связанная проверка | Цель проверки |
|---|---|---|---|---|---|
| EA-01 | FR-026, ADR-031/132 | ASR-04 | [service-architecture.md](service-architecture.md) | AT-13/19 | Гонка ACTIVE и ограничения |
| EA-02 | FR-026, ADR-031/132 | ASR-04 | [service-architecture.md](service-architecture.md) | AT-13/19 | Ограничение при недоступном аудите |
| EA-03 | FR-026, ADR-031/132 | ASR-10 | [service-architecture.md](service-architecture.md) | AT-07 | Нет расширения без ACK |
| EA-04 | FR-026, ADR-031/132 | ASR-10 | [service-architecture.md](service-architecture.md) | AT-07 | Поздний ACK после ограничения |
| EA-05 | FR-026, ADR-031/132 | ASR-04 | [service-architecture.md](service-architecture.md) | AT-13/19 | Недоступный authority |
| EA-06 | FR-026, ADR-031/132 | ASR-04 | [service-architecture.md](service-architecture.md) | AT-13/19 | Устаревшая проекция |
| EA-07 | FR-026, ADR-031/132 | ASR-13 | [service-architecture.md](service-architecture.md) | AT-10 | Восстановление отозванного права |
| EA-08 | FR-026, ADR-031/132 | ASR-04 | [service-architecture.md](service-architecture.md) | AT-13/19 | Независимость трёх жизненных циклов |
| EA-09 | FR-010/016/026 | ASR-04 | [service-architecture.md](service-architecture.md) | AT-13/19 | Блокировка Account и состояние IdP |
| EA-10 | FR-022/023/026 | ASR-04 | [service-architecture.md](service-architecture.md) | AT-13/19 | Раздельные состояния готовности |
| EA-11 | FR-022/023/026 | ASR-04 | [service-architecture.md](service-architecture.md) | AT-13/19 | Временный технический отказ |
| EA-12 | FR-018/014 | ASR-04 | [service-architecture.md](service-architecture.md) | AT-13/19 | Отсутствие календарного прекращения участия |
| EA-13 | FR-016/029 | ASR-04 | [service-architecture.md](service-architecture.md) | AT-13/19 | Истечение сессии и приглашения без отзыва Grant |
| EA-14 | FR-018; граница этапа 0 | ASR-04 | [service-architecture.md](service-architecture.md) | Ревью будущего этапа | Контроль проекта будущего срочного основания |
| PT-01 | FR-019, ADR-131/132 | ASR-04/06 | [service-architecture.md](service-architecture.md) | AT-02/19 | Закрытие периода до TERMINATED |
| PT-02 | FR-019, ADR-131/132 | ASR-04/06 | [service-architecture.md](service-architecture.md) | AT-02/19 | Гонка закрытия и permit |
| PT-03 | FR-019, ADR-131/132 | ASR-04/06 | [service-architecture.md](service-architecture.md) | AT-02/19 | Недоступный аудит и ещё ACTIVE Grant |
| PT-04 | FR-019, ADR-131/132 | ASR-04/06 | [service-architecture.md](service-architecture.md) | AT-02/19 | Drain и ACK |
| PT-05 | FR-019, ADR-131/132 | ASR-04/06 | [service-architecture.md](service-architecture.md) | AT-02/19 | Сохранение входящих связей |
| PT-06 | FR-019, ADR-131/132 | ASR-04/06 | [service-architecture.md](service-architecture.md) | AT-02/19 | Новый период не открывает старый |
| PT-07 | FR-019, ADR-131/132 | ASR-04/06 | [service-architecture.md](service-architecture.md) | AT-02/19 | Отмена PENDING при другом ACTIVE |
| PT-08 | FR-019, ADR-131/132 | ASR-04/06 | [service-architecture.md](service-architecture.md) | AT-02/19 | Повтор, неизвестный исход, restore |
| ET-01 | FR-016 | ASR-04 | [security-architecture.md](security-architecture.md) | AT-13 | Авторитет Keycloak |
| ET-02 | FR-016 | ASR-04 | [security-architecture.md](security-architecture.md) | AT-13 | Недействительная или неизвестная сессия |
| ET-03 | FR-014/015 | ASR-04 | [security-architecture.md](security-architecture.md) | AT-13 | Прекращение Employment независимо от роли |
| ET-04 | FR-014/015 | ASR-04 | [security-architecture.md](security-architecture.md) | AT-13 | Незавершённое назначение не задерживает прекращение |
| ET-05 | FR-014/015 | ASR-04 | [security-architecture.md](security-architecture.md) | AT-13 | Исторический commit без допуска |
| ET-06 | FR-029, ADR-148 | ASR-04 | [security-architecture.md](security-architecture.md) | Пробел AT: приглашение | Принятие на границе срока |
| ET-07 | FR-029, ADR-148 | ASR-04 | [security-architecture.md](security-architecture.md) | Пробел AT: приглашение | Своевременное принятие и поздний ACK |
| ET-08 | FR-029, ADR-148 | ASR-04 | [security-architecture.md](security-architecture.md) | Пробел AT: приглашение | Устаревший кэш или событие |
| RC-01 | ADR-138, ADR-131/132 | ASR-13 | [reliability-recovery.md](reliability-recovery.md) | AT-09/10/21 | Владение authority |
| RC-02 | ADR-138, ADR-131/132 | ASR-13 | [reliability-recovery.md](reliability-recovery.md) | AT-09/10/21 | Изоляция управляющей БД |
| RC-03 | ADR-138, ADR-131/132 | ASR-13 | [reliability-recovery.md](reliability-recovery.md) | AT-09/10/21 | Откат поколения |
| RC-04 | ADR-138, ADR-131/132 | ASR-13 | [reliability-recovery.md](reliability-recovery.md) | AT-09/10/21 | Старый writer до замены |
| RC-05 | ADR-138, ADR-131/132 | ASR-13 | [reliability-recovery.md](reliability-recovery.md) | AT-09/10/21 | Полный барьер и разрешение |
| RC-06 | ADR-138, ADR-131/132 | ASR-13 | [reliability-recovery.md](reliability-recovery.md) | AT-09/10/21 | Восстановление закрытых прав и использованной ссылки |
| RC-07 | ADR-138, ADR-131/132 | ASR-13 | [reliability-recovery.md](reliability-recovery.md) | AT-09/10/21 | Неполная история при новом поколении |
| RC-08 | ADR-138, ADR-131/132 | ASR-13 | [reliability-recovery.md](reliability-recovery.md) | AT-09/10/21 | Полная потеря authority |
| RC-09 | ADR-138, ADR-131/132 | ASR-13 | [reliability-recovery.md](reliability-recovery.md) | AT-09/10/21 | Неустранимая неопределённость |
| RC-10 | ADR-138, ADR-131/132 | ASR-13 | [reliability-recovery.md](reliability-recovery.md) | AT-09/10/21 | Изоляция соседних областей |

Покрытие указателем: 40/40. Полнота технических сценариев и фактическое прохождение не подтверждены. AA-07 — архитектурный проход завершён (AGREED); техническая верификация OPEN.

## Итоговая трассировка RA-07

Групповая архитектурная трассировка 60 FR этапа 0 (без FR-011/036). Не является построчной проверкой всех критериев приёмки или подтверждением реализации.

| FR | Механизм | Нормативный подраздел |
|---|---|---|
| 001–004 | Единственная глобальная идентичность, ручное сопоставление, собственные реквизиты | strategic-ddd.md |
| 005–010, 012–017 | Workforce, отдельные Person/Employee/Account, роли, EA/ET, Keycloak | strategic-ddd.md; security-architecture.md |
| 018–025 | Participation, PA/PT, Setup Readiness, один тенант, целевой и действующий тип | service-architecture.md; multitenancy-architecture.md |
| 026–028 | EA/ED, направленный Grant, permit, новый период, SIGNED/COMPLETED | service-architecture.md; security-architecture.md |
| 029–031 | ET, срок приглашения, независимый ACK, фиксированные справочники владельцев | security-architecture.md; strategic-ddd.md |
| 032–034 | Локальный Counterparty, подтверждённая связь, глобальные реквизиты без редактируемой копии | strategic-ddd.md; tactical-ddd.md |
| 035, 037–042, 050–051 | WF-01–12, единый цикл на ревизию, изоляция маршрутов, предметный владелец | business-process-architecture.md |
| 043–049 | Contract, Document Registry, ревизии, юридические ключи и резервирование | tactical-ddd.md; service-architecture.md |
| 052–055 | Workspace, авторизация до выдачи и подсчёта, задача как представление шага | frontend-architecture.md; security-architecture.md |
| 056–061 | Членство и поколение связи, персональная доставка, повтор и аудит | service-architecture.md; frontend-architecture.md |
| 062 | Авторизация до поиска и подсчёта, повторная проверка при открытии | frontend-architecture.md; security-architecture.md |

RA-07.1–07.3 устранены на уровне документации. Групповая трассировка охватывает 60/60 FR; полнота каждого критерия и техническая реализуемость не доказаны. Проверки конкурентного решения WF, восстановления RC и авторитетного допуска EA/ED остаются обязательными. Реализация OPEN; испытания NOT RUN.
