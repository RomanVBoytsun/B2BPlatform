# 02. Реестр функциональных требований и трассировка

[Этап 0](README.md) · [Состав прототипа](01-scope.md) · [Карточки](03-requirements/) · [Сквозные процессы](04-processes.md)

Здесь собраны 62 требования и все 206 пунктов прототипа. Ссылка FR открывает карточку с критерием приёмки. Ссылка W ведёт к исходной строке утверждённой постановки задачи. Для каждого требования статус указан один раз. В нижней части реестра показана принадлежность каждого пункта к функциональной иерархии.

[Соответствие прежним номерам](#соответствие-прежним-номерам) · [Группы](#группы)

## Перечень требований

| ID | Наименование | Статус | Критерий | Пункты |
|---|---|---|---|---:|
| [FR-001](03-requirements/FR-001.md) | Регистрация глобальной идентичности организации | Проект | [AC-01](03-requirements/FR-001.md#ac-01) | [2](#fr-001) |
| [FR-002](03-requirements/FR-002.md) | Ведение юридических и регистрационных сведений организации | Проект | [AC-02](03-requirements/FR-002.md#ac-02) | [2](#fr-002) |
| [FR-003](03-requirements/FR-003.md) | Идентификация и сопоставление организаций | Проект | [AC-03](03-requirements/FR-003.md#ac-03) | [3](#fr-003) |
| [FR-004](03-requirements/FR-004.md) | Контроль достоверности сведений организации | Проект | [AC-04](03-requirements/FR-004.md#ac-04) | [2](#fr-004) |
| [FR-005](03-requirements/FR-005.md) | Ведение реестра сотрудников | Проект | [AC-05](03-requirements/FR-005.md#ac-05) | [7](#fr-005) |
| [FR-006](03-requirements/FR-006.md) | Ведение должностей организации | Проект | [AC-06](03-requirements/FR-006.md#ac-06) | [1](#fr-006) |
| [FR-007](03-requirements/FR-007.md) | Определение трудовой принадлежности и текущей должности | Проект | [AC-07](03-requirements/FR-007.md#ac-07) | [4](#fr-007) |
| [FR-008](03-requirements/FR-008.md) | Просмотр реестра пользователей | Проект | [AC-08](03-requirements/FR-008.md#ac-08) | [1](#fr-008) |
| [FR-009](03-requirements/FR-009.md) | Создание учётной записи физического лица | Проект | [AC-09](03-requirements/FR-009.md#ac-09) | [2](#fr-009) |
| [FR-010](03-requirements/FR-010.md) | Управление состоянием учётной записи | Проект | [AC-10](03-requirements/FR-010.md#ac-10) | [1](#fr-010) |
| [FR-011](03-requirements/FR-011.md) | Регистрация пользователя и предоставление доступа к организации | Проект | [AC-11](03-requirements/FR-011.md#ac-11) | [4](#fr-011) |
| [FR-012](03-requirements/FR-012.md) | Аутентификация и выход пользователя | Проект | [AC-12](03-requirements/FR-012.md#ac-12) | [4](#fr-012) |
| [FR-013](03-requirements/FR-013.md) | Применение предопределённых ролей и разрешений | Проект | [AC-13](03-requirements/FR-013.md#ac-13) | [4](#fr-013) |
| [FR-014](03-requirements/FR-014.md) | Установление и прекращение системной принадлежности | Проект | [AC-14](03-requirements/FR-014.md#ac-14) | [4](#fr-014) |
| [FR-015](03-requirements/FR-015.md) | Назначение и отзыв ролей пользователя | Проект | [AC-15](03-requirements/FR-015.md#ac-15) | [4](#fr-015) |
| [FR-016](03-requirements/FR-016.md) | Создание и отзыв пользовательских сессий | Проект | [AC-16](03-requirements/FR-016.md#ac-16) | [4](#fr-016) |
| [FR-017](03-requirements/FR-017.md) | Восстановление доступа к учётной записи | Проект | [AC-17](03-requirements/FR-017.md#ac-17) | [1](#fr-017) |
| [FR-018](03-requirements/FR-018.md) | Регистрация договора присоединения | Проект | [AC-18](03-requirements/FR-018.md#ac-18) | [1](#fr-018) |
| [FR-019](03-requirements/FR-019.md) | Прекращение договора присоединения | Проект | [AC-19](03-requirements/FR-019.md#ac-19) | [4](#fr-019) |
| [FR-020](03-requirements/FR-020.md) | Активация участия организации как Пользователя | Проект | [AC-20](03-requirements/FR-020.md#ac-20) | [5](#fr-020) |
| [FR-021](03-requirements/FR-021.md) | Создание тенанта организации | Проект | [AC-21](03-requirements/FR-021.md#ac-21) | [1](#fr-021) |
| [FR-022](03-requirements/FR-022.md) | Первоначальная настройка рабочего пространства | Проект | [AC-22](03-requirements/FR-022.md#ac-22) | [1](#fr-022) |
| [FR-023](03-requirements/FR-023.md) | Управление состоянием тенанта | Проект | [AC-23](03-requirements/FR-023.md#ac-23) | [4](#fr-023) |
| [FR-024](03-requirements/FR-024.md) | Переход тенанта Клиента в тип «Пользователь» | Проект | [AC-24](03-requirements/FR-024.md#ac-24) | [2](#fr-024) |
| [FR-025](03-requirements/FR-025.md) | Переход тенанта Пользователя в тип «Клиент» | Проект | [AC-25](03-requirements/FR-025.md#ac-25) | [3](#fr-025) |
| [FR-026](03-requirements/FR-026.md) | Предоставление доступа организации-Клиенту | Проект | [AC-26](03-requirements/FR-026.md#ac-26) | [7](#fr-026) |
| [FR-027](03-requirements/FR-027.md) | Контроль, отзыв и повторное предоставление клиентского доступа | Проект | [AC-27](03-requirements/FR-027.md#ac-27) | [7](#fr-027) |
| [FR-028](03-requirements/FR-028.md) | Распределение прав внутри организации-Клиента | Проект | [AC-28](03-requirements/FR-028.md#ac-28) | [5](#fr-028) |
| [FR-029](03-requirements/FR-029.md) | Управление общими и локальными настройками | Проект | [AC-29](03-requirements/FR-029.md#ac-29) | [3](#fr-029) |
| [FR-030](03-requirements/FR-030.md) | Независимый аудит значимых действий | Проект | [AC-30](03-requirements/FR-030.md#ac-30) | [2](#fr-030) |
| [FR-031](03-requirements/FR-031.md) | Использование общесистемных справочников | Проект | [AC-31](03-requirements/FR-031.md#ac-31) | [4](#fr-031) |
| [FR-032](03-requirements/FR-032.md) | Поиск и отбор локальных контрагентов | Проект | [AC-32](03-requirements/FR-032.md#ac-32) | [3](#fr-032) |
| [FR-033](03-requirements/FR-033.md) | Ведение сведений локальной карточки контрагента | Проект | [AC-33](03-requirements/FR-033.md#ac-33) | [7](#fr-033) |
| [FR-034](03-requirements/FR-034.md) | Создание и связывание локального контрагента | Проект | [AC-34](03-requirements/FR-034.md#ac-34) | [5](#fr-034) |
| [FR-035](03-requirements/FR-035.md) | Исполнение последовательных и параллельных шагов | Проект | [AC-35](03-requirements/FR-035.md#ac-35) | [4](#fr-035) |
| [FR-036](03-requirements/FR-036.md) | Выбор следующего шага по условию | Проект | [AC-36](03-requirements/FR-036.md#ac-36) | [2](#fr-036) |
| [FR-037](03-requirements/FR-037.md) | Ввод и проверка данных согласования | Проект | [AC-37](03-requirements/FR-037.md#ac-37) | [3](#fr-037) |
| [FR-038](03-requirements/FR-038.md) | Запуск процесса согласования карточки договора | Проект | [AC-38](03-requirements/FR-038.md#ac-38) | [2](#fr-038) |
| [FR-039](03-requirements/FR-039.md) | Просмотр текущего состояния процесса | Проект | [AC-39](03-requirements/FR-039.md#ac-39) | [1](#fr-039) |
| [FR-040](03-requirements/FR-040.md) | Создание и обновление задач процесса | Проект | [AC-40](03-requirements/FR-040.md#ac-40) | [1](#fr-040) |
| [FR-041](03-requirements/FR-041.md) | Выполнение предметных действий из процесса | Проект | [AC-41](03-requirements/FR-041.md#ac-41) | [2](#fr-041) |
| [FR-042](03-requirements/FR-042.md) | Контроль прав и изоляции при исполнении процессов | Проект | [AC-42](03-requirements/FR-042.md#ac-42) | [2](#fr-042) |
| [FR-043](03-requirements/FR-043.md) | Просмотр и поиск договоров организации | Проект | [AC-43](03-requirements/FR-043.md#ac-43) | [5](#fr-043) |
| [FR-044](03-requirements/FR-044.md) | Ведение карточки договора организации перевозок | Проект | [AC-44](03-requirements/FR-044.md#ac-44) | [5](#fr-044) |
| [FR-045](03-requirements/FR-045.md) | Связывание документов с договором | Проект | [AC-45](03-requirements/FR-045.md#ac-45) | [1](#fr-045) |
| [FR-046](03-requirements/FR-046.md) | Управление жизненным циклом договора | Проект | [AC-46](03-requirements/FR-046.md#ac-46) | [10](#fr-046) |
| [FR-047](03-requirements/FR-047.md) | Регистрация учётной карточки документа | Проект | [AC-47](03-requirements/FR-047.md#ac-47) | [3](#fr-047) |
| [FR-048](03-requirements/FR-048.md) | Автоматическая выдача внутреннего номера | Проект | [AC-48](03-requirements/FR-048.md#ac-48) | [1](#fr-048) |
| [FR-049](03-requirements/FR-049.md) | Регистрация внешнего юридического номера | Проект | [AC-49](03-requirements/FR-049.md#ac-49) | [4](#fr-049) |
| [FR-050](03-requirements/FR-050.md) | Организация независимых маршрутов согласования сторон | Проект | [AC-50](03-requirements/FR-050.md#ac-50) | [6](#fr-050) |
| [FR-051](03-requirements/FR-051.md) | Принятие решения по карточке договора | Проект | [AC-51](03-requirements/FR-051.md#ac-51) | [5](#fr-051) |
| [FR-052](03-requirements/FR-052.md) | Отображение персональной стартовой страницы | Проект | [AC-52](03-requirements/FR-052.md#ac-52) | [3](#fr-052) |
| [FR-053](03-requirements/FR-053.md) | Отображение очереди задач согласования | Проект | [AC-53](03-requirements/FR-053.md#ac-53) | [2](#fr-053) |
| [FR-054](03-requirements/FR-054.md) | Исполнение задачи согласования | Проект | [AC-54](03-requirements/FR-054.md#ac-54) | [2](#fr-054) |
| [FR-055](03-requirements/FR-055.md) | Просмотр контекста задачи согласования | Проект | [AC-55](03-requirements/FR-055.md#ac-55) | [2](#fr-055) |
| [FR-056](03-requirements/FR-056.md) | Внутренние личные и групповые чаты | Проект | [AC-56](03-requirements/FR-056.md#ac-56) | [5](#fr-056) |
| [FR-057](03-requirements/FR-057.md) | Межорганизационный чат | Проект | [AC-57](03-requirements/FR-057.md#ac-57) | [4](#fr-057) |
| [FR-058](03-requirements/FR-058.md) | Формирование уведомлений по событиям | Проект | [AC-58](03-requirements/FR-058.md#ac-58) | [8](#fr-058) |
| [FR-059](03-requirements/FR-059.md) | Доставка уведомлений внутри платформы | Проект | [AC-59](03-requirements/FR-059.md#ac-59) | [2](#fr-059) |
| [FR-060](03-requirements/FR-060.md) | Просмотр и обработка персональных уведомлений | Проект | [AC-60](03-requirements/FR-060.md#ac-60) | [4](#fr-060) |
| [FR-061](03-requirements/FR-061.md) | Повторная доставка уведомления после ошибки | Проект | [AC-61](03-requirements/FR-061.md#ac-61) | [2](#fr-061) |
| [FR-062](03-requirements/FR-062.md) | Поиск организаций и контрагентов по идентификационным сведениям | Проект | [AC-62](03-requirements/FR-062.md#ac-62) | [1](#fr-062) |

## Группы

- [01. Ядро](#fr-001) — FR-001–FR-030
- [02. Общие функциональные возможности](#fr-031) — FR-031–FR-046
- [03. Документооборот](#fr-047) — FR-047–FR-051
- [04. Рабочее пространство](#fr-052) — FR-052–FR-061
- [05. Управление информацией](#fr-062) — FR-062–FR-062

## Соответствие прежним номерам

До разделения 18 укрупнённых карточек номера FR и AC имели другую область действия. Ссылки слева закреплены за прежней редакцией. Для текущей проверки используйте номера справа и соответствующие критерии из перечня.

| Прежняя карточка | Текущие требования |
|---|---|
| [FR-001 · Глобальная идентичность](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-001.md) | [FR-001](#fr-001), [FR-002](#fr-002), [FR-003](#fr-003), [FR-004](#fr-004) |
| [FR-002 · Рабочее пространство](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-002.md) | [FR-021](#fr-021), [FR-022](#fr-022), [FR-023](#fr-023), [FR-024](#fr-024), [FR-025](#fr-025) |
| [FR-003 · Присоединение](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-003.md) | [FR-018](#fr-018), [FR-019](#fr-019), [FR-020](#fr-020) |
| [FR-004 · Сотрудники и должности](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-004.md) | [FR-005](#fr-005), [FR-006](#fr-006), [FR-007](#fr-007) |
| [FR-005 · Учётная запись и принадлежность](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-005.md) | [FR-008](#fr-008), [FR-009](#fr-009), [FR-010](#fr-010), [FR-011](#fr-011), [FR-014](#fr-014) |
| [FR-006 · Вход и сессия](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-006.md) | [FR-012](#fr-012), [FR-016](#fr-016), [FR-017](#fr-017) |
| [FR-007 · Ролевые полномочия](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-007.md) | [FR-013](#fr-013), [FR-015](#fr-015), [FR-028](#fr-028) |
| [FR-008 · Настройки и НСИ](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-008.md) | [FR-029](#fr-029), [FR-031](#fr-031) |
| [FR-009 · Контрагенты и поиск](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-009.md) | [FR-032](#fr-032), [FR-033](#fr-033), [FR-034](#fr-034), [FR-062](#fr-062) |
| [FR-010 · Предоставление и отзыв доступа](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-010.md) | [FR-026](#fr-026), [FR-027](#fr-027) |
| [FR-011 · Договор и его стороны](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-011.md) | [FR-043](#fr-043), [FR-044](#fr-044), [FR-046](#fr-046) |
| [FR-012 · Документы и номера](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-012.md) | [FR-045](#fr-045), [FR-047](#fr-047), [FR-048](#fr-048), [FR-049](#fr-049) |
| [FR-013 · Исполнение процесса](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-013.md) | [FR-035](#fr-035), [FR-036](#fr-036), [FR-037](#fr-037), [FR-038](#fr-038), [FR-039](#fr-039), [FR-040](#fr-040), [FR-041](#fr-041), [FR-042](#fr-042) |
| [FR-014 · Согласование и утверждение](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-014.md) | [FR-050](#fr-050), [FR-051](#fr-051) |
| [FR-015 · Рабочее место и задачи](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-015.md) | [FR-052](#fr-052), [FR-053](#fr-053), [FR-054](#fr-054), [FR-055](#fr-055) |
| [FR-016 · Чаты](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-016.md) | [FR-056](#fr-056), [FR-057](#fr-057) |
| [FR-017 · Внутренние уведомления](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-017.md) | [FR-058](#fr-058), [FR-059](#fr-059), [FR-060](#fr-060), [FR-061](#fr-061) |
| [FR-018 · Независимый аудит](https://github.com/RomanVBoytsun/B2BPlatform/blob/5f11b6d101a857415b020bf18b30902258c2945f/02-functional-requirements/stage-0/03-requirements/FR-018.md) | [FR-030](#fr-030) |

## FR-001

[FR-001](03-requirements/FR-001.md) · Регистрация глобальной идентичности организации

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление организациями | Глобальный реестр организаций | Ведение глобальной идентичности | [W001](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/01-globalnyi-reestr-organizatsii.md#L15) [W002](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/01-globalnyi-reestr-organizatsii.md#L16) |

## FR-002

[FR-002](03-requirements/FR-002.md) · Ведение юридических и регистрационных сведений организации

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление организациями | Юридические и регистрационные сведения | Ведение юридических и регистрационных сведений глобальной карточки организации | [W003](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/03-yuridicheskie-i-registratsionnye-svedeniya.md#L19) [W004](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/03-yuridicheskie-i-registratsionnye-svedeniya.md#L20) |

## FR-003

[FR-003](03-requirements/FR-003.md) · Идентификация и сопоставление организаций

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление организациями | Идентификация и сопоставление организаций | Поиск совпадений и разрешение неоднозначности | [W005](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/05-identifikatsiya-i-sopostavlenie-organizatsii.md#L15) [W006](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/05-identifikatsiya-i-sopostavlenie-organizatsii.md#L16) [W007](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/05-identifikatsiya-i-sopostavlenie-organizatsii.md#L17) |

## FR-004

[FR-004](03-requirements/FR-004.md) · Контроль достоверности сведений организации

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление организациями | Контроль достоверности сведений | Первичная проверка сведений | [W008](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/07-kontrol-dostovernosti-svedenii.md#L17) [W009](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/07-kontrol-dostovernosti-svedenii.md#L18) |

## FR-005

[FR-005](03-requirements/FR-005.md) · Ведение реестра сотрудников

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Сотрудники и должности | Реестр сотрудников | Создание карточки сотрудника | [W010](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L13) [W011](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L14) |
| 01. Ядро | Сотрудники и должности | Реестр сотрудников | Просмотр, поиск и фильтрация сотрудников | [W012](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L24) [W013](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L25) [W014](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L26) |
| 01. Ядро | Сотрудники и должности | Реестр сотрудников | Изменение сведений и отображение статуса сотрудника | [W015](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L43) [W016](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L44) |

## FR-006

[FR-006](03-requirements/FR-006.md) · Ведение должностей организации

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Сотрудники и должности | Должности | Ведение справочника должностей | [W017](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/02-dolzhnosti.md#L13) |

## FR-007

[FR-007](03-requirements/FR-007.md) · Определение трудовой принадлежности и текущей должности

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Сотрудники и должности | Трудовая принадлежность | Назначение должности сотруднику | [W018](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#L13) [W019](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#L14) [W020](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#L15) [W021](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#L16) |

## FR-008

[FR-008](03-requirements/FR-008.md) · Просмотр реестра пользователей

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Пользователи, роли и права доступа | Реестр пользователей | Просмотр реестра и карточки пользователя | [W022](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/01-reestr-polzovatelei.md#L13) |

## FR-009

[FR-009](03-requirements/FR-009.md) · Создание учётной записи физического лица

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Пользователи, роли и права доступа | Учётные записи | Создание и привязка учётной записи | [W023](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#L13) [W024](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#L14) |

## FR-010

[FR-010](03-requirements/FR-010.md) · Управление состоянием учётной записи

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Пользователи, роли и права доступа | Учётные записи | Управление состоянием учётной записи | [W025](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#L31) |

## FR-011

[FR-011](03-requirements/FR-011.md) · Регистрация пользователя и предоставление доступа к организации

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Пользователи, роли и права доступа | Регистрация и активация пользователей | Создание учётной записи пользователя на основании карточки сотрудника | [W026](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#L15) [W027](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#L16) |
| 01. Ядро | Пользователи, роли и права доступа | Регистрация и активация пользователей | Предоставление доступа пользователю | [W028](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#L24) [W029](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#L25) |

## FR-012

[FR-012](03-requirements/FR-012.md) · Аутентификация и выход пользователя

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Пользователи, роли и права доступа | Аутентификация | Вход и выход пользователя | [W030](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#L13) [W031](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#L14) [W032](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#L15) |
| 01. Ядро | Пользователи, роли и права доступа | Аутентификация | Защита аутентификации | [W033](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#L32) |

## FR-013

[FR-013](03-requirements/FR-013.md) · Применение предопределённых ролей и разрешений

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Пользователи, роли и права доступа | Роли и разрешения | Ведение системных и организационных ролей | [W034](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#L13) [W035](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#L14) [W036](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#L15) |
| 01. Ядро | Пользователи, роли и права доступа | Роли и разрешения | Ведение каталога разрешений и матрицы прав | [W037](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#L33) |

## FR-014

[FR-014](03-requirements/FR-014.md) · Установление и прекращение системной принадлежности

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Пользователи, роли и права доступа | Системная принадлежность пользователя к организации | Кадровое основание принадлежности пользователя к организации | [W038](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#L15) [W039](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#L16) [W040](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#L17) |
| 01. Ядро | Пользователи, роли и права доступа | Системная принадлежность пользователя к организации | Изменение и прекращение системной принадлежности | [W041](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#L33) |

## FR-015

[FR-015](03-requirements/FR-015.md) · Назначение и отзыв ролей пользователя

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Пользователи, роли и права доступа | Назначения и права доступа | Назначение ролей и предоставление прав доступа | [W042](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#L13) [W043](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#L14) [W044](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#L15) |
| 01. Ядро | Пользователи, роли и права доступа | Назначения и права доступа | Отзыв ролей и прекращение предоставленных прав доступа | [W045](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#L33) |

## FR-016

[FR-016](03-requirements/FR-016.md) · Создание и отзыв пользовательских сессий

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Пользователи, роли и права доступа | Управление сессиями | Создание, завершение и отзыв сессий | [W046](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#L13) [W047](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#L14) [W048](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#L15) [W049](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#L16) |

## FR-017

[FR-017](03-requirements/FR-017.md) · Восстановление доступа к учётной записи

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Пользователи, роли и права доступа | Восстановление и администрирование доступа | Восстановление доступа | [W050](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/09-vosstanovlenie-i-administrirovanie-dostupa.md#L13) |

## FR-018

[FR-018](03-requirements/FR-018.md) · Регистрация договора присоединения

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Присоединение к платформе | Договор присоединения к платформе | Регистрация договора | [W051](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L17) |

## FR-019

[FR-019](03-requirements/FR-019.md) · Прекращение договора присоединения

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Присоединение к платформе | Договор присоединения к платформе | Прекращение договора присоединения | [W052](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L42) [W053](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L43) [W054](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L44) [W055](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L45) |

## FR-020

[FR-020](03-requirements/FR-020.md) · Активация участия организации как Пользователя

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Присоединение к платформе | Активация организации | Активация по договорному основанию | [W056](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L13) [W057](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L14) [W058](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L15) [W059](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L16) [W060](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L17) |

## FR-021

[FR-021](03-requirements/FR-021.md) · Создание тенанта организации

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление тенантами | Создание тенанта | Создание рабочего пространства | [W061](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/02-sozdanie-tenanta.md#L23) |

## FR-022

[FR-022](03-requirements/FR-022.md) · Первоначальная настройка рабочего пространства

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление тенантами | Первоначальная настройка рабочего пространства | Первоначальная настройка рабочего пространства | [W062](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/03-pervichnaya-nastroika-i-aktivatsiya.md#L13) |

## FR-023

[FR-023](03-requirements/FR-023.md) · Управление состоянием тенанта

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление тенантами | Жизненный цикл тенанта | Управление состояниями | [W063](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L13) [W064](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L14) [W065](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L15) [W066](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L16) |

## FR-024

[FR-024](03-requirements/FR-024.md) · Переход тенанта Клиента в тип «Пользователь»

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление тенантами | Жизненный цикл тенанта | Переход из типа «Клиент» в тип «Пользователь» | [W067](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L36) [W068](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L37) |

## FR-025

[FR-025](03-requirements/FR-025.md) · Переход тенанта Пользователя в тип «Клиент»

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление тенантами | Жизненный цикл тенанта | Переход из типа «Пользователь» в тип «Клиент» | [W069](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L45) [W070](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L46) [W071](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L47) |

## FR-026

[FR-026](03-requirements/FR-026.md) · Предоставление доступа организации-Клиенту

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление клиентским и гостевым доступом | Подключение Клиента | Принятие решения о предоставлении клиентского доступа | [W072](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L19) [W073](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L20) [W074](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L21) [W075](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L22) [W076](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L23) [W077](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L24) [W078](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L25) |

## FR-027

[FR-027](03-requirements/FR-027.md) · Контроль, отзыв и повторное предоставление клиентского доступа

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление клиентским и гостевым доступом | Подключение Клиента | Состояние клиентского доступа | [W079](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L33) [W080](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L34) [W081](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L35) [W082](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L36) [W083](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L37) [W084](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L38) [W085](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L39) |

## FR-028

[FR-028](03-requirements/FR-028.md) · Распределение прав внутри организации-Клиента

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Управление клиентским и гостевым доступом | Внутреннее распределение прав пользователей Клиента | Самостоятельное распределение прав внутри организации-Клиента | [W086](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L17) [W087](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L18) [W088](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L19) [W089](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L20) [W090](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L21) |

## FR-029

[FR-029](03-requirements/FR-029.md) · Управление общими и локальными настройками

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Настройки системы | Настройки платформы и организаций | Системные и организационные параметры | [W091](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/11-nastroiki-sistemy/01-nastroiki-platformy-i-organizatsii.md#L13) [W092](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/11-nastroiki-sistemy/01-nastroiki-platformy-i-organizatsii.md#L14) [W093](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/11-nastroiki-sistemy/01-nastroiki-platformy-i-organizatsii.md#L15) |

## FR-030

[FR-030](03-requirements/FR-030.md) · Независимый аудит значимых действий

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 01. Ядро | Независимый аудит | Аудит действий | Фиксация критических действий | [W094](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/12-nezavisimyi-audit/01-audit-deistvii.md#L15) [W095](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/12-nezavisimyi-audit/01-audit-deistvii.md#L16) |

## FR-031

[FR-031](03-requirements/FR-031.md) · Использование общесистемных справочников

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | НСИ — нормативно-справочная информация | Внутренние справочники | Использование фиксированных общесистемных справочников | [W096](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#L13) [W097](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#L14) [W098](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#L15) [W099](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#L16) |

## FR-032

[FR-032](03-requirements/FR-032.md) · Поиск и отбор локальных контрагентов

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление контрагентами | Реестр контрагентов | Просмотр, поиск и фильтрация локального реестра | [W100](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#L13) [W101](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#L14) [W102](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#L15) |

## FR-033

[FR-033](03-requirements/FR-033.md) · Ведение сведений локальной карточки контрагента

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление контрагентами | Карточка контрагента | Создание и изменение реквизитов контрагента | [W103](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L21) [W104](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L22) [W105](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L23) [W106](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L24) |
| 02. Общие функциональные возможности | Управление контрагентами | Карточка контрагента | Ведение контактных лиц и представителей | [W107](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L34) |
| 02. Общие функциональные возможности | Управление контрагентами | Карточка контрагента | Связанные документы и внутренние сведения | [W108](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L54) [W109](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L55) |

## FR-034

[FR-034](03-requirements/FR-034.md) · Создание и связывание локального контрагента

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление контрагентами | Контрагенты организации | Ведение локального контрагента в контуре Исполнителя | [W110](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L17) [W111](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L18) [W112](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L19) [W113](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L20) [W114](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L21) |

## FR-035

[FR-035](03-requirements/FR-035.md) · Исполнение последовательных и параллельных шагов

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление бизнес-процессами | Исполнение процессов | Последовательное выполнение шагов процесса | [W115](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#L13) [W116](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#L14) |
| 02. Общие функциональные возможности | Управление бизнес-процессами | Исполнение процессов | Параллельное согласование участниками процесса | [W117](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#L24) [W118](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#L25) |

## FR-036

[FR-036](03-requirements/FR-036.md) · Выбор следующего шага по условию

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление бизнес-процессами | Условия и маршруты | Выполнение простых условных переходов | [W119](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/05-usloviya-i-marshruty.md#L13) [W120](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/05-usloviya-i-marshruty.md#L14) |

## FR-037

[FR-037](03-requirements/FR-037.md) · Ввод и проверка данных согласования

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление бизнес-процессами | Формы и контекст процесса | Ввод и проверка данных формы | [W121](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#L13) [W122](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#L14) [W123](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#L15) |

## FR-038

[FR-038](03-requirements/FR-038.md) · Запуск процесса согласования карточки договора

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление бизнес-процессами | Запуск процессов | Запуск предопределённого процесса согласования карточки договора | [W124](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/08-zapusk-protsessov.md#L13) [W125](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/08-zapusk-protsessov.md#L14) |

## FR-039

[FR-039](03-requirements/FR-039.md) · Просмотр текущего состояния процесса

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление бизнес-процессами | Экземпляры процессов | Просмотр состояния и текущего этапа процесса | [W126](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/09-ekzemplyary-protsessov.md#L13) |

## FR-040

[FR-040](03-requirements/FR-040.md) · Создание и обновление задач процесса

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление бизнес-процессами | Интеграция с задачами и согласованиями | Создание и обновление задач через единый функционал задач | [W127](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/11-integratsiya-s-zadachami-i-soglasovaniyami.md#L13) |

## FR-041

[FR-041](03-requirements/FR-041.md) · Выполнение предметных действий из процесса

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление бизнес-процессами | Интеграция с предметными доменами | Взаимодействие предопределённых процессов с предметными функциями платформы | [W128](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/12-integratsiya-s-predmetnymi-domenami.md#L13) [W129](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/12-integratsiya-s-predmetnymi-domenami.md#L14) |

## FR-042

[FR-042](03-requirements/FR-042.md) · Контроль прав и изоляции при исполнении процессов

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление бизнес-процессами | Безопасность и изоляция процессов | Контроль прав и изоляции организаций | [W130](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/16-bezopasnost-i-izolyatsiya-protsessov.md#L13) [W131](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/16-bezopasnost-i-izolyatsiya-protsessov.md#L14) |

## FR-043

[FR-043](03-requirements/FR-043.md) · Просмотр и поиск договоров организации

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление договорами | Реестр договоров | Просмотр и поиск договоров организации | [W132](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L13) [W133](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L14) [W134](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L15) [W135](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L16) [W136](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L17) |

## FR-044

[FR-044](03-requirements/FR-044.md) · Ведение карточки договора организации перевозок

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление договорами | Карточка договора | Основные реквизиты договора | [W137](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L19) |
| 02. Общие функциональные возможности | Управление договорами | Карточка договора | Стороны, представители и подписанты | [W138](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L29) [W139](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L30) |
| 02. Общие функциональные возможности | Управление договорами | Карточка договора | Предмет и условия договора | [W140](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L40) |
| 02. Общие функциональные возможности | Управление договорами | Карточка договора | Ответственные по договору | [W141](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L51) |

## FR-045

[FR-045](03-requirements/FR-045.md) · Связывание документов с договором

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление договорами | Документы договора | Состав и связь документов с договором | [W142](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/03-dokumenty-dogovora.md#L17) |

## FR-046

[FR-046](03-requirements/FR-046.md) · Управление жизненным циклом договора

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 02. Общие функциональные возможности | Управление договорами | Жизненный цикл договора | Изменение состояния договора | [W143](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L13) [W144](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L14) [W145](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L15) [W146](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L16) [W147](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L17) [W148](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L18) |
| 02. Общие функциональные возможности | Управление договорами | Жизненный цикл договора | Изменение и публикация договора | [W149](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L27) [W150](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L28) [W151](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L29) [W152](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L30) |

## FR-047

[FR-047](03-requirements/FR-047.md) · Регистрация учётной карточки документа

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 03. Документооборот | Документооборот | Реестр документов | Регистрация документа и создание карточки | [W153](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/01-reestr-dokumentov.md#L15) [W154](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/01-reestr-dokumentov.md#L16) [W155](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/01-reestr-dokumentov.md#L17) |

## FR-048

[FR-048](03-requirements/FR-048.md) · Автоматическая выдача внутреннего номера

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 03. Документооборот | Документооборот | Нумераторы | Автоматическая выдача и резервирование номера | [W156](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L25) |

## FR-049

[FR-049](03-requirements/FR-049.md) · Регистрация внешнего юридического номера

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 03. Документооборот | Документооборот | Нумераторы | Ручная регистрация внешних номеров | [W157](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L39) [W158](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L40) [W159](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L41) [W160](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L42) |

## FR-050

[FR-050](03-requirements/FR-050.md) · Организация независимых маршрутов согласования сторон

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 03. Документооборот | Согласование и утверждение | Маршруты согласования | Использование предопределённых маршрутов согласования | [W161](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L13) [W162](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L14) |
| 03. Документооборот | Согласование и утверждение | Маршруты согласования | Запуск согласования карточки договора | [W163](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L35) [W164](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L36) [W165](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L37) [W166](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L38) |

## FR-051

[FR-051](03-requirements/FR-051.md) · Принятие решения по карточке договора

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 03. Документооборот | Согласование и утверждение | Решения по документам | Принятие решения по карточке договора | [W167](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L13) [W168](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L14) [W169](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L15) [W170](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L16) [W171](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L17) |

## FR-052

[FR-052](03-requirements/FR-052.md) · Отображение персональной стартовой страницы

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 04. Рабочее пространство | Персональное рабочее пространство | Главная страница | Стартовая панель | [W172](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/01-personalnoe-rabochee-prostranstvo/01-glavnaya-stranitsa.md#L13) [W173](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/01-personalnoe-rabochee-prostranstvo/01-glavnaya-stranitsa.md#L14) [W174](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/01-personalnoe-rabochee-prostranstvo/01-glavnaya-stranitsa.md#L15) |

## FR-053

[FR-053](03-requirements/FR-053.md) · Отображение очереди задач согласования

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 04. Рабочее пространство | Управление задачами | Очередь задач | Очередь задач согласования договоров | [W175](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/01-ochered-zadach.md#L13) [W176](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/01-ochered-zadach.md#L14) |

## FR-054

[FR-054](03-requirements/FR-054.md) · Исполнение задачи согласования

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 04. Рабочее пространство | Управление задачами | Исполнение задач | Исполнение задач согласования договоров | [W177](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/02-ispolnenie-zadach.md#L13) [W178](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/02-ispolnenie-zadach.md#L14) |

## FR-055

[FR-055](03-requirements/FR-055.md) · Просмотр контекста задачи согласования

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 04. Рабочее пространство | Управление задачами | Работа с задачей | Контекст задачи согласования договора | [W179](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/03-rabota-s-zadachei.md#L13) [W180](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/03-rabota-s-zadachei.md#L14) |

## FR-056

[FR-056](03-requirements/FR-056.md) · Внутренние личные и групповые чаты

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 04. Рабочее пространство | Чаты и коммуникации | Внутренний чат | Создание личных и групповых чатов | [W181](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L13) [W182](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L14) [W183](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L15) |
| 04. Рабочее пространство | Чаты и коммуникации | Внутренний чат | Обмен сообщениями | [W184](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L23) |
| 04. Рабочее пространство | Чаты и коммуникации | Внутренний чат | Просмотр чата | [W185](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L31) |

## FR-057

[FR-057](03-requirements/FR-057.md) · Межорганизационный чат

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 04. Рабочее пространство | Чаты и коммуникации | Межорганизационный чат | Создание межорганизационных чатов | [W186](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#L17) [W187](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#L18) [W188](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#L19) |
| 04. Рабочее пространство | Чаты и коммуникации | Межорганизационный чат | Обмен сообщениями в межорганизационном чате | [W189](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#L27) |

## FR-058

[FR-058](03-requirements/FR-058.md) · Формирование уведомлений по событиям

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 04. Рабочее пространство | Система уведомлений | Центр уведомлений | Формирование уведомлений по событиям | [W190](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L13) [W191](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L14) [W192](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L15) [W193](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L16) [W194](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L17) [W195](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L18) [W196](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L19) [W197](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L20) |

## FR-059

[FR-059](03-requirements/FR-059.md) · Доставка уведомлений внутри платформы

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 04. Рабочее пространство | Система уведомлений | Центр уведомлений | Доставка уведомлений по каналам | [W198](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L30) [W199](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L31) |

## FR-060

[FR-060](03-requirements/FR-060.md) · Просмотр и обработка персональных уведомлений

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 04. Рабочее пространство | Система уведомлений | Центр уведомлений | Просмотр и обработка уведомлений | [W200](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L45) [W201](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L46) [W202](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L47) [W203](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L48) |

## FR-061

[FR-061](03-requirements/FR-061.md) · Повторная доставка уведомления после ошибки

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 04. Рабочее пространство | Система уведомлений | Центр уведомлений | Повторная доставка и обработка ошибок | [W204](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L69) [W205](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L70) |

## FR-062

[FR-062](03-requirements/FR-062.md) · Поиск организаций и контрагентов по идентификационным сведениям

| Группа | Функционал | Функция | Подфункция | Источник |
|---|---|---|---|---|
| 05. Управление информацией | Поиск и универсальные реестры | Глобальный поиск | Поиск по метаданным доступных объектов | [W206](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/05-upravlenie-informatsiei/01-poisk-i-universalnye-reestry/02-globalnyi-poisk.md#L13) |

