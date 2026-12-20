# 02. Реестр функциональных требований

[← 02. Функциональные требования](../README.md)

Реестр содержит **62 функциональных требования** этапа 0, объединённых в **19 функционалов**. Требования сгруппированы по направлениям платформы. Для каждого указаны идентификатор, название, основание в постановке задачи и статус согласования. Идентификатор FR открывает карточку с описанием поведения и критериями приёмки; обозначение W ведёт к исходному пункту работ. Уровень сложности S/M/L указан в карточке.

## Содержание реестра

- [01. Ядро](#group-01) — организации, сотрудники, роли, тенанты, межорганизационный доступ, настройки и аудит.
- [02. Общие функциональные возможности](#group-02) — справочники, контрагенты, бизнес-процессы и договоры.
- [03. Документооборот](#group-03) — документы, их согласование и утверждение.
- [04. Рабочее пространство](#group-04) — личное рабочее пространство, задачи, чаты и уведомления.
- [05. Управление информацией](#group-05) — поиск и универсальные реестры.

<a name="group-01"></a>

## 01. Ядро

### 01.02. Управление организациями

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-001"></a>[FR-001](03-requirements/FR-001.md) | Регистрация глобальной идентичности организации | [W001–W002](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/01-globalnyi-reestr-organizatsii.md#L15-L16) | Согласовано |
| <a name="fr-002"></a>[FR-002](03-requirements/FR-002.md) | Ведение юридических и регистрационных сведений организации | [W003–W004](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/03-yuridicheskie-i-registratsionnye-svedeniya.md#L19-L20) | Согласовано |
| <a name="fr-003"></a>[FR-003](03-requirements/FR-003.md) | Идентификация и сопоставление организаций | [W005–W007](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/05-identifikatsiya-i-sopostavlenie-organizatsii.md#L15-L17) | Согласовано |
| <a name="fr-004"></a>[FR-004](03-requirements/FR-004.md) | Контроль достоверности сведений организации | [W008–W009](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/07-kontrol-dostovernosti-svedenii.md#L17-L18) | Согласовано |

### 01.03. Сотрудники и должности

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-005"></a>[FR-005](03-requirements/FR-005.md) | Ведение реестра сотрудников | [W010–W011](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L13-L14), [W012–W014](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L24-L26), [W015–W016](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L43-L44) | Согласовано |
| <a name="fr-006"></a>[FR-006](03-requirements/FR-006.md) | Ведение должностей организации | [W017](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/02-dolzhnosti.md#L13) | Согласовано |
| <a name="fr-007"></a>[FR-007](03-requirements/FR-007.md) | Определение трудовой принадлежности и текущей должности | [W018–W021](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#L13-L16) | Согласовано |

### 01.04. Пользователи, роли и права доступа

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-008"></a>[FR-008](03-requirements/FR-008.md) | Просмотр реестра пользователей | [W022](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/01-reestr-polzovatelei.md#L13) | Согласовано |
| <a name="fr-009"></a>[FR-009](03-requirements/FR-009.md) | Создание учётной записи физического лица | [W023–W024](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#L13-L14) | Согласовано |
| <a name="fr-010"></a>[FR-010](03-requirements/FR-010.md) | Управление состоянием учётной записи | [W025](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#L31) | Согласовано |
| <a name="fr-011"></a>[FR-011](03-requirements/FR-011.md) | Регистрация пользователя и предоставление доступа к организации | [W026–W027](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#L15-L16), [W028–W029](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#L24-L25) | Согласовано |
| <a name="fr-012"></a>[FR-012](03-requirements/FR-012.md) | Аутентификация и выход пользователя | [W030–W032](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#L13-L15), [W033](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#L32) | Согласовано |
| <a name="fr-013"></a>[FR-013](03-requirements/FR-013.md) | Применение предопределённых ролей и разрешений | [W034–W036](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#L13-L15), [W037](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#L33) | Согласовано |
| <a name="fr-014"></a>[FR-014](03-requirements/FR-014.md) | Установление и прекращение системной принадлежности | [W038–W040](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#L15-L17), [W041](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#L33) | Согласовано |
| <a name="fr-015"></a>[FR-015](03-requirements/FR-015.md) | Назначение и отзыв ролей пользователя | [W042–W044](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#L13-L15), [W045](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#L33) | Согласовано |
| <a name="fr-016"></a>[FR-016](03-requirements/FR-016.md) | Создание и отзыв пользовательских сессий | [W046–W049](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#L13-L16) | Согласовано |
| <a name="fr-017"></a>[FR-017](03-requirements/FR-017.md) | Восстановление доступа к учётной записи | [W050](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/09-vosstanovlenie-i-administrirovanie-dostupa.md#L13) | Согласовано |

### 01.06. Присоединение к платформе

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-018"></a>[FR-018](03-requirements/FR-018.md) | Регистрация договора присоединения | [W051](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L17) | Согласовано |
| <a name="fr-019"></a>[FR-019](03-requirements/FR-019.md) | Прекращение договора присоединения | [W052–W055](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L42-L45) | Согласовано |
| <a name="fr-020"></a>[FR-020](03-requirements/FR-020.md) | Активация участия организации как Пользователя | [W056–W060](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L13-L17) | Согласовано |

### 01.07. Управление тенантами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-021"></a>[FR-021](03-requirements/FR-021.md) | Создание тенанта организации | [W061](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/02-sozdanie-tenanta.md#L23) | Согласовано |
| <a name="fr-022"></a>[FR-022](03-requirements/FR-022.md) | Первоначальная настройка рабочего пространства | [W062](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/03-pervichnaya-nastroika-i-aktivatsiya.md#L13) | Согласовано |
| <a name="fr-023"></a>[FR-023](03-requirements/FR-023.md) | Управление состоянием тенанта | [W063–W066](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L13-L16) | Согласовано |
| <a name="fr-024"></a>[FR-024](03-requirements/FR-024.md) | Переход тенанта Клиента в тип «Пользователь» | [W067–W068](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L36-L37) | Согласовано |
| <a name="fr-025"></a>[FR-025](03-requirements/FR-025.md) | Переход тенанта Пользователя в тип «Клиент» | [W069–W071](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L45-L47) | Согласовано |

### 01.08. Управление клиентским и гостевым доступом

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-026"></a>[FR-026](03-requirements/FR-026.md) | Предоставление доступа организации-Клиенту | [W072–W078](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L19-L25) | Согласовано |
| <a name="fr-027"></a>[FR-027](03-requirements/FR-027.md) | Контроль, отзыв и повторное предоставление клиентского доступа | [W079–W085](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L33-L39) | Согласовано |
| <a name="fr-028"></a>[FR-028](03-requirements/FR-028.md) | Распределение прав внутри организации-Клиента | [W086–W090](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L17-L21) | Согласовано |

### 01.11. Настройки системы

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-029"></a>[FR-029](03-requirements/FR-029.md) | Управление общими и локальными настройками | [W091–W093](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/11-nastroiki-sistemy/01-nastroiki-platformy-i-organizatsii.md#L13-L15) | Частично: W091 только срок приглашения, W093 — этап 0; остальные W091/W092 — этап 2 |

### 01.12. Независимый аудит

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-030"></a>[FR-030](03-requirements/FR-030.md) | Независимый аудит значимых действий | [W094–W095](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/12-nezavisimyi-audit/01-audit-deistvii.md#L15-L16) | Согласовано |

<a name="group-02"></a>

## 02. Общие функциональные возможности

### 02.01. НСИ — нормативно-справочная информация

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-031"></a>[FR-031](03-requirements/FR-031.md) | Использование общесистемных справочников | [W096–W099](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#L13-L16) | Согласовано |

### 02.02. Управление контрагентами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-032"></a>[FR-032](03-requirements/FR-032.md) | Поиск и отбор локальных контрагентов | [W100–W102](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#L13-L15) | Согласовано |
| <a name="fr-033"></a>[FR-033](03-requirements/FR-033.md) | Ведение сведений локальной карточки контрагента | [W103–W106](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L21-L24), [W107](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L34), [W108–W109](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L54-L55) | Согласовано |
| <a name="fr-034"></a>[FR-034](03-requirements/FR-034.md) | Создание и связывание локального контрагента | [W110–W114](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L17-L21) | Согласовано |

### 02.03. Управление бизнес-процессами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-035"></a>[FR-035](03-requirements/FR-035.md) | Исполнение последовательных и параллельных шагов | [W115–W116](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#L13-L14), [W117–W118](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#L24-L25) | Согласовано |
| <a name="fr-036"></a>[FR-036](03-requirements/FR-036.md) | Выбор следующего шага по условию | [W119–W120](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/05-usloviya-i-marshruty.md#L13-L14) | Отложено до этапа 1 продукта; запланировано |
| <a name="fr-037"></a>[FR-037](03-requirements/FR-037.md) | Ввод и проверка данных согласования | [W121–W123](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#L13-L15) | Согласовано |
| <a name="fr-038"></a>[FR-038](03-requirements/FR-038.md) | Запуск процесса согласования карточки договора | [W124–W125](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/08-zapusk-protsessov.md#L13-L14) | Согласовано |
| <a name="fr-039"></a>[FR-039](03-requirements/FR-039.md) | Просмотр текущего состояния процесса | [W126](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/09-ekzemplyary-protsessov.md#L13) | Согласовано |
| <a name="fr-040"></a>[FR-040](03-requirements/FR-040.md) | Создание и обновление задач процесса | [W127](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/11-integratsiya-s-zadachami-i-soglasovaniyami.md#L13) | Согласовано |
| <a name="fr-041"></a>[FR-041](03-requirements/FR-041.md) | Выполнение предметных действий из процесса | [W128–W129](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/12-integratsiya-s-predmetnymi-domenami.md#L13-L14) | Согласовано |
| <a name="fr-042"></a>[FR-042](03-requirements/FR-042.md) | Контроль прав и изоляции при исполнении процессов | [W130–W131](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/16-bezopasnost-i-izolyatsiya-protsessov.md#L13-L14) | Согласовано |

### 02.04. Управление договорами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-043"></a>[FR-043](03-requirements/FR-043.md) | Просмотр и поиск договоров организации | [W132–W136](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L13-L17) | Согласовано |
| <a name="fr-044"></a>[FR-044](03-requirements/FR-044.md) | Ведение карточки договора организации перевозок | [W137](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L19), [W138–W139](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L29-L30), [W140](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L40), [W141](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L51) | Согласовано |
| <a name="fr-045"></a>[FR-045](03-requirements/FR-045.md) | Связывание документов с договором | [W142](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/03-dokumenty-dogovora.md#L17) | Согласовано |
| <a name="fr-046"></a>[FR-046](03-requirements/FR-046.md) | Управление жизненным циклом договора | [W143–W148](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L13-L18), [W149–W152](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L27-L30) | Согласовано |

<a name="group-03"></a>

## 03. Документооборот

### 03.01. Документооборот

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-047"></a>[FR-047](03-requirements/FR-047.md) | Регистрация учётной карточки документа | [W153–W155](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/01-reestr-dokumentov.md#L15-L17) | Согласовано |
| <a name="fr-048"></a>[FR-048](03-requirements/FR-048.md) | Ручной ввод внутреннего номера договора | [W156](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L25) | Согласовано |
| <a name="fr-049"></a>[FR-049](03-requirements/FR-049.md) | Регистрация внешнего юридического номера | [W157–W160](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L39-L42) | Согласовано |

### 03.03. Согласование и утверждение

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-050"></a>[FR-050](03-requirements/FR-050.md) | Организация независимых маршрутов согласования сторон | [W161–W162](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L13-L14), [W163–W166](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L35-L38) | Согласовано |
| <a name="fr-051"></a>[FR-051](03-requirements/FR-051.md) | Принятие решения по карточке договора | [W167–W171](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L13-L17) | Согласовано |

<a name="group-04"></a>

## 04. Рабочее пространство

### 04.01. Персональное рабочее пространство

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-052"></a>[FR-052](03-requirements/FR-052.md) | Отображение персональной стартовой страницы | [W172–W174](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/01-personalnoe-rabochee-prostranstvo/01-glavnaya-stranitsa.md#L13-L15) | Согласовано |

### 04.02. Управление задачами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-053"></a>[FR-053](03-requirements/FR-053.md) | Отображение очереди задач согласования | [W175–W176](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/01-ochered-zadach.md#L13-L14) | Согласовано |
| <a name="fr-054"></a>[FR-054](03-requirements/FR-054.md) | Исполнение задачи согласования | [W177–W178](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/02-ispolnenie-zadach.md#L13-L14) | Согласовано |
| <a name="fr-055"></a>[FR-055](03-requirements/FR-055.md) | Просмотр контекста задачи согласования | [W179–W180](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/03-rabota-s-zadachei.md#L13-L14) | Согласовано |

### 04.05. Чаты и коммуникации

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-056"></a>[FR-056](03-requirements/FR-056.md) | Внутренние личные и групповые чаты | [W181–W183](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L13-L15), [W184](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L23), [W185](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L31) | Согласовано |
| <a name="fr-057"></a>[FR-057](03-requirements/FR-057.md) | Межорганизационный чат | [W186–W188](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#L17-L19), [W189](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#L27) | Согласовано; W188 отложено |

### 04.06. Система уведомлений

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-058"></a>[FR-058](03-requirements/FR-058.md) | Формирование уведомлений по событиям | [W190–W197](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L13-L20) | Согласовано |
| <a name="fr-059"></a>[FR-059](03-requirements/FR-059.md) | Доставка уведомлений внутри платформы | [W198–W199](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L30-L31) | Согласовано |
| <a name="fr-060"></a>[FR-060](03-requirements/FR-060.md) | Просмотр и обработка персональных уведомлений | [W200–W203](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L45-L48) | Согласовано |
| <a name="fr-061"></a>[FR-061](03-requirements/FR-061.md) | Повторная доставка уведомления после ошибки | [W204–W205](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L69-L70) | Согласовано |

<a name="group-05"></a>

## 05. Управление информацией

### 05.01. Поиск и универсальные реестры

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-062"></a>[FR-062](03-requirements/FR-062.md) | Поиск организаций и контрагентов по идентификационным сведениям | [W206](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/05-upravlenie-informatsiei/01-poisk-i-universalnye-reestry/02-globalnyi-poisk.md#L13) | Согласовано |
