# 02. Реестр функциональных требований

[← 02. Функциональные требования](../README.md)

Реестр содержит **60 функциональных требований этапа 0**, объединённое в **19 функционалов** по направлениям платформы.

Для каждого требования указаны идентификатор (FR), наименование, основание в постановке задачи (W) и статус согласования.

Карточки требований содержат описание функциональности, критерии приёмки и оценку сложности (S/M/L).

Статус определяет согласованную применимость требования в рамках прототипа, а не состояние его реализации.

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
| <a name="fr-001"></a>[FR-&#8288;001](03-requirements/FR-001.md) | Регистрация глобальной идентичности организации | [W001](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/01-globalnyi-reestr-organizatsii.md#w001), [W002](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/01-globalnyi-reestr-organizatsii.md#w002) | Согласовано |
| <a name="fr-002"></a>[FR-&#8288;002](03-requirements/FR-002.md) | Ведение юридических и регистрационных сведений организации | [W003](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/03-yuridicheskie-i-registratsionnye-svedeniya.md#w003), [W004](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/03-yuridicheskie-i-registratsionnye-svedeniya.md#w004) | Согласовано |
| <a name="fr-003"></a>[FR-&#8288;003](03-requirements/FR-003.md) | Идентификация и сопоставление организаций | [W005](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/05-identifikatsiya-i-sopostavlenie-organizatsii.md#w005), [W006](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/05-identifikatsiya-i-sopostavlenie-organizatsii.md#w006) | Согласовано |
| <a name="fr-004"></a>[FR-&#8288;004](03-requirements/FR-004.md) | Контроль достоверности сведений организации | [W008](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/07-kontrol-dostovernosti-svedenii.md#w008), [W009](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/07-kontrol-dostovernosti-svedenii.md#w009) | Согласовано |

### 01.03. Сотрудники и должности

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-005"></a>[FR-&#8288;005](03-requirements/FR-005.md) | Ведение реестра сотрудников | [W010](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#w010), [W011](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#w011), [W012](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#w012), [W013](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#w013), [W014](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#w014), [W015](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#w015), [W016](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#w016) | Согласовано |
| <a name="fr-006"></a>[FR-&#8288;006](03-requirements/FR-006.md) | Ведение должностей организации | [W017](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/02-dolzhnosti.md#w017) | Согласовано |
| <a name="fr-007"></a>[FR-&#8288;007](03-requirements/FR-007.md) | Определение трудовой принадлежности и текущей должности | [W018](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#w018), [W019](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#w019), [W020](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#w020) | Согласовано |

### 01.04. Пользователи, роли и права доступа

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-008"></a>[FR-&#8288;008](03-requirements/FR-008.md) | Просмотр реестра пользователей | [W022](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/01-reestr-polzovatelei.md#w022) | Согласовано |
| <a name="fr-009"></a>[FR-&#8288;009](03-requirements/FR-009.md) | Создание учётной записи физического лица | [W023](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#w023) | Согласовано |
| <a name="fr-010"></a>[FR-&#8288;010](03-requirements/FR-010.md) | Управление состоянием учётной записи | [W025](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#w025) | Согласовано |
| <a name="fr-012"></a>[FR-&#8288;012](03-requirements/FR-012.md) | Аутентификация пользователя | [W030](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#w030), [W033](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#w033) | Согласовано |
| <a name="fr-013"></a>[FR-&#8288;013](03-requirements/FR-013.md) | Применение предопределённых ролей и разрешений | [W034](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#w034), [W037](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#w037) | Согласовано |
| <a name="fr-014"></a>[FR-&#8288;014](03-requirements/FR-014.md) | Установление и прекращение системной принадлежности | [W038](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#w038), [W039](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#w039), [W041](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#w041) | Согласовано |
| <a name="fr-015"></a>[FR-&#8288;015](03-requirements/FR-015.md) | Назначение и отзыв ролей пользователя | [W042](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#w042), [W043](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#w043), [W045](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#w045) | Согласовано |
| <a name="fr-016"></a>[FR-&#8288;016](03-requirements/FR-016.md) | Создание и отзыв пользовательских сессий | [W046](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#w046), [W047](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#w047), [W049](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#w049) | Согласовано |
| <a name="fr-017"></a>[FR-&#8288;017](03-requirements/FR-017.md) | Восстановление доступа к учётной записи | [W050](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/09-vosstanovlenie-i-administrirovanie-dostupa.md#w050) | Согласовано |

### 01.06. Присоединение к платформе

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-018"></a>[FR-&#8288;018](03-requirements/FR-018.md) | Регистрация договора присоединения | [W051](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#w051) | Согласовано |
| <a name="fr-019"></a>[FR-&#8288;019](03-requirements/FR-019.md) | Прекращение договора присоединения | [W052](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#w052), [W053](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#w053) | Согласовано |
| <a name="fr-020"></a>[FR-&#8288;020](03-requirements/FR-020.md) | Активация участия организации как Пользователя | [W056](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#w056), [W057](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#w057), [W058](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#w058) | Согласовано |

### 01.07. Управление тенантами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-021"></a>[FR-&#8288;021](03-requirements/FR-021.md) | Создание тенанта организации | [W061](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/02-sozdanie-tenanta.md#w061) | Согласовано |
| <a name="fr-022"></a>[FR-&#8288;022](03-requirements/FR-022.md) | Первоначальная настройка рабочего пространства | [W062](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/03-pervichnaya-nastroika-i-aktivatsiya.md#w062) | Согласовано |
| <a name="fr-023"></a>[FR-&#8288;023](03-requirements/FR-023.md) | Управление состоянием тенанта | [W063](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#w063), [W066](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#w066) | Согласовано |
| <a name="fr-024"></a>[FR-&#8288;024](03-requirements/FR-024.md) | Переход тенанта Клиента в тип «Пользователь» | [W068](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#w068) | Согласовано |
| <a name="fr-025"></a>[FR-&#8288;025](03-requirements/FR-025.md) | Переход тенанта Пользователя в тип «Клиент» | [W070](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#w070) | Согласовано |

### 01.08. Управление клиентским и гостевым доступом

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-026"></a>[FR-&#8288;026](03-requirements/FR-026.md) | Предоставление доступа организации-Клиенту | [W074](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#w074), [W075](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#w075) | Согласовано |
| <a name="fr-027"></a>[FR-&#8288;027](03-requirements/FR-027.md) | Контроль, отзыв и повторное предоставление клиентского доступа | [W079](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#w079), [W080](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#w080), [W081](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#w081), [W084](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#w084) | Согласовано |
| <a name="fr-028"></a>[FR-&#8288;028](03-requirements/FR-028.md) | Контроль прав пользователей организации-Клиента | [W090](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#w090) | Согласовано |

### 01.11. Настройки системы

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-029"></a>[FR-&#8288;029](03-requirements/FR-029.md) | Управление сроком действия служебного приглашения | [W091](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/11-nastroiki-sistemy/01-nastroiki-platformy-i-organizatsii.md#w091) | Согласовано |

### 01.12. Независимый аудит

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-030"></a>[FR-&#8288;030](03-requirements/FR-030.md) | Независимый аудит значимых действий | [W094](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/12-nezavisimyi-audit/01-audit-deistvii.md#w094), [W095](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/12-nezavisimyi-audit/01-audit-deistvii.md#w095) | Согласовано |

<a name="group-02"></a>

## 02. Общие функциональные возможности

### 02.01. НСИ — нормативно-справочная информация

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-031"></a>[FR-&#8288;031](03-requirements/FR-031.md) | Использование общесистемных справочников | [W096](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#w096) | Согласовано |

### 02.02. Управление контрагентами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-032"></a>[FR-&#8288;032](03-requirements/FR-032.md) | Поиск и отбор локальных контрагентов | [W100](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#w100), [W101](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#w101), [W102](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#w102) | Согласовано |
| <a name="fr-033"></a>[FR-&#8288;033](03-requirements/FR-033.md) | Ведение сведений локальной карточки контрагента | [W103](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#w103), [W104](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#w104), [W105](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#w105), [W107](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#w107), [W108](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#w108), [W109](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#w109) | Согласовано |
| <a name="fr-034"></a>[FR-&#8288;034](03-requirements/FR-034.md) | Создание и связывание локального контрагента | [W110](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#w110), [W113](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#w113) | Согласовано |

### 02.03. Управление бизнес-процессами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-035"></a>[FR-&#8288;035](03-requirements/FR-035.md) | Исполнение последовательных и параллельных шагов | [W115](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#w115), [W116](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#w116), [W117](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#w117) | Согласовано |
| <a name="fr-037"></a>[FR-&#8288;037](03-requirements/FR-037.md) | Ввод и проверка данных согласования | [W121](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#w121), [W122](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#w122), [W123](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#w123) | Согласовано |
| <a name="fr-038"></a>[FR-&#8288;038](03-requirements/FR-038.md) | Запуск процесса согласования карточки договора | [W124](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/08-zapusk-protsessov.md#w124), [W125](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/08-zapusk-protsessov.md#w125) | Согласовано |
| <a name="fr-039"></a>[FR-&#8288;039](03-requirements/FR-039.md) | Просмотр текущего состояния процесса | [W126](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/09-ekzemplyary-protsessov.md#w126) | Согласовано |
| <a name="fr-040"></a>[FR-&#8288;040](03-requirements/FR-040.md) | Создание и обновление задач процесса | [W127](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/11-integratsiya-s-zadachami-i-soglasovaniyami.md#w127) | Согласовано |
| <a name="fr-041"></a>[FR-&#8288;041](03-requirements/FR-041.md) | Выполнение предметных действий из процесса | [W128](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/12-integratsiya-s-predmetnymi-domenami.md#w128) | Согласовано |
| <a name="fr-042"></a>[FR-&#8288;042](03-requirements/FR-042.md) | Контроль прав и изоляции при исполнении процессов | [W130](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/16-bezopasnost-i-izolyatsiya-protsessov.md#w130) | Согласовано |

### 02.04. Управление договорами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-043"></a>[FR-&#8288;043](03-requirements/FR-043.md) | Просмотр и поиск договоров организации | [W132](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#w132), [W133](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#w133), [W134](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#w134), [W135](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#w135) | Согласовано |
| <a name="fr-044"></a>[FR-&#8288;044](03-requirements/FR-044.md) | Ведение карточки договора организации перевозок | [W137](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#w137), [W138](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#w138), [W139](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#w139), [W140](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#w140), [W141](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#w141) | Согласовано |
| <a name="fr-045"></a>[FR-&#8288;045](03-requirements/FR-045.md) | Связывание документов с договором | [W142](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/03-dokumenty-dogovora.md#w142) | Согласовано |
| <a name="fr-046"></a>[FR-&#8288;046](03-requirements/FR-046.md) | Управление жизненным циклом договора | [W144](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#w144), [W146](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#w146), [W147](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#w147), [W148](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#w148), [W149](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#w149), [W150](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#w150) | Согласовано |

<a name="group-03"></a>

## 03. Документооборот

### 03.01. Документооборот

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-047"></a>[FR-&#8288;047](03-requirements/FR-047.md) | Регистрация учётной карточки документа | [W153](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/01-reestr-dokumentov.md#w153) | Согласовано |
| <a name="fr-048"></a>[FR-&#8288;048](03-requirements/FR-048.md) | Ручной ввод внутреннего номера договора | [W156](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#w156) | Согласовано |
| <a name="fr-049"></a>[FR-&#8288;049](03-requirements/FR-049.md) | Регистрация внешнего юридического номера | [W157](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#w157), [W160](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#w160) | Согласовано |

### 03.03. Согласование и утверждение

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-050"></a>[FR-&#8288;050](03-requirements/FR-050.md) | Организация независимых маршрутов согласования сторон | [W161](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#w161), [W162](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#w162) | Согласовано |
| <a name="fr-051"></a>[FR-&#8288;051](03-requirements/FR-051.md) | Принятие решения по карточке договора | [W167](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#w167), [W168](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#w168), [W169](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#w169) | Согласовано |

<a name="group-04"></a>

## 04. Рабочее пространство

### 04.01. Персональное рабочее пространство

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-052"></a>[FR-&#8288;052](03-requirements/FR-052.md) | Отображение персональной стартовой страницы | [W172](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/01-personalnoe-rabochee-prostranstvo/01-glavnaya-stranitsa.md#w172) | Согласовано |

### 04.02. Управление задачами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-053"></a>[FR-&#8288;053](03-requirements/FR-053.md) | Отображение очереди задач согласования | [W175](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/01-ochered-zadach.md#w175) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-054"></a>[FR-&#8288;054](03-requirements/FR-054.md) | Исполнение задачи согласования | [W178](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/02-ispolnenie-zadach.md#w178) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-055"></a>[FR-&#8288;055](03-requirements/FR-055.md) | Просмотр контекста задачи согласования | [W179](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/03-rabota-s-zadachei.md#w179) | Согласовано; этап 0 — все указанные W в объёме. |

### 04.05. Чаты и коммуникации

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-056"></a>[FR-&#8288;056](03-requirements/FR-056.md) | Внутренние личные и групповые чаты | [W181](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#w181), [W183](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#w183), [W184](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#w184), [W185](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#w185) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-057"></a>[FR-&#8288;057](03-requirements/FR-057.md) | Межорганизационный чат | [W186](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#w186), [W187](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#w187), [W189](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#w189) | Согласовано; этап 0 — W186, W187 и W189 в объёме; чат Владельца с организацией только в роли Клиента относится к этапу 2. |

### 04.06. Система уведомлений

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-058"></a>[FR-&#8288;058](03-requirements/FR-058.md) | Формирование уведомлений по событиям | [W190](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w190), [W191](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w191), [W192](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w192), [W193](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w193), [W194](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w194), [W195](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w195), [W196](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w196), [W197](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w197) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-059"></a>[FR-&#8288;059](03-requirements/FR-059.md) | Доставка уведомлений внутри платформы | [W198](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w198) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-060"></a>[FR-&#8288;060](03-requirements/FR-060.md) | Просмотр и обработка персональных уведомлений | [W200](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w200), [W201](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w201), [W202](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w202) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-061"></a>[FR-&#8288;061](03-requirements/FR-061.md) | Повторная доставка уведомления после ошибки | [W204](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w204) | Согласовано; этап 0 — все указанные W в объёме. |

<a name="group-05"></a>

## 05. Управление информацией

### 05.01. Поиск и универсальные реестры

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-062"></a>[FR-&#8288;062](03-requirements/FR-062.md) | Поиск организаций и контрагентов по идентификационным сведениям | [W206](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/05-upravlenie-informatsiei/01-poisk-i-universalnye-reestry/02-globalnyi-poisk.md#w206) | Согласовано; этап 0 — все указанные W в объёме. |
