# 02. Реестр функциональных требований

[← 02. Функциональные требования](../README.md)

Реестр содержит **62 функциональных требования** этапа 0, объединённых в **19 функционалов**. Требования сгруппированы по направлениям платформы. Для каждого указаны идентификатор, название, основание в постановке задачи и статус согласования. Идентификатор FR открывает карточку с описанием поведения и критериями приёмки; обозначение W ведёт к исходному пункту работ. Уровень сложности S/M/L указан в карточке.

**Сверка с разделом 01 (21.12.2026).** В разделе 01 все W001–W206 и ещё шесть работ W455–W457, W462–W464 расположены в блоках этапа 0. Статус ниже отражает этапность источника и отдельно согласованную применимость в прототипе; он не означает фактическую реализацию или прохождение приёмки. При расхождениях ограничения карточек FR и ранее согласованные решения не отменяются изменением статуса. Для шести дополнительных W без прямой трассировки в основаниях FR приведена отдельная сверка в конце реестра.

## Содержание реестра

- [01. Ядро](#group-01) — организации, сотрудники, роли, тенанты, межорганизационный доступ, настройки и аудит.
- [02. Общие функциональные возможности](#group-02) — справочники, контрагенты, бизнес-процессы и договоры.
- [03. Документооборот](#group-03) — документы, их согласование и утверждение.
- [04. Рабочее пространство](#group-04) — личное рабочее пространство, задачи, чаты и уведомления.
- [05. Управление информацией](#group-05) — поиск и универсальные реестры.
- [Дополнительные работы этапа 0 без прямой трассировки FR](#additional-stage-0-work).

<a name="group-01"></a>

## 01. Ядро

### 01.02. Управление организациями

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-001"></a>[FR-&#8288;001](03-requirements/FR-001.md) | Регистрация глобальной идентичности организации | [W001&#8288;–&#8288;W002](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/01-globalnyi-reestr-organizatsii.md#w001) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-002"></a>[FR-&#8288;002](03-requirements/FR-002.md) | Ведение юридических и регистрационных сведений организации | [W003&#8288;–&#8288;W004](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/03-yuridicheskie-i-registratsionnye-svedeniya.md#w003) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-003"></a>[FR-&#8288;003](03-requirements/FR-003.md) | Идентификация и сопоставление организаций | [W005&#8288;–&#8288;W007](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/05-identifikatsiya-i-sopostavlenie-organizatsii.md#w005) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-004"></a>[FR-&#8288;004](03-requirements/FR-004.md) | Контроль достоверности сведений организации | [W008&#8288;–&#8288;W009](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/07-kontrol-dostovernosti-svedenii.md#w008) | Согласовано; этап 0 — все указанные W в объёме. |

### 01.03. Сотрудники и должности

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-005"></a>[FR-&#8288;005](03-requirements/FR-005.md) | Ведение реестра сотрудников | [W010&#8288;–&#8288;W011](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#w010), [W012&#8288;–&#8288;W014](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#w012), [W015&#8288;–&#8288;W016](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#w015) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-006"></a>[FR-&#8288;006](03-requirements/FR-006.md) | Ведение должностей организации | [W017](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/02-dolzhnosti.md#w017) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-007"></a>[FR-&#8288;007](03-requirements/FR-007.md) | Определение трудовой принадлежности и текущей должности | [W018&#8288;–&#8288;W021](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#w018) | Согласовано; этап 0 — все указанные W в объёме. |

### 01.04. Пользователи, роли и права доступа

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-008"></a>[FR-&#8288;008](03-requirements/FR-008.md) | Просмотр реестра пользователей | [W022](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/01-reestr-polzovatelei.md#w022) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-009"></a>[FR-&#8288;009](03-requirements/FR-009.md) | Создание учётной записи физического лица | [W023&#8288;–&#8288;W024](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#w023) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-010"></a>[FR-&#8288;010](03-requirements/FR-010.md) | Управление состоянием учётной записи | [W025](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#w025) | Согласовано; этап 0: W025 — жизненный цикл УЗ; автоматизация по кадровым событиям — этап 2. |
| <a name="fr-011"></a>[FR-&#8288;011](03-requirements/FR-011.md) | Регистрация пользователя и предоставление доступа к организации | [W026&#8288;–&#8288;W027](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#w026), [W028&#8288;–&#8288;W029](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#w028) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-012"></a>[FR-&#8288;012](03-requirements/FR-012.md) | Аутентификация и выход пользователя | [W030&#8288;–&#8288;W032](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#w030), [W033](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#w033) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-013"></a>[FR-&#8288;013](03-requirements/FR-013.md) | Применение предопределённых ролей и разрешений | [W034&#8288;–&#8288;W036](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#w034), [W037](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#w037) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-014"></a>[FR-&#8288;014](03-requirements/FR-014.md) | Установление и прекращение системной принадлежности | [W038&#8288;–&#8288;W040](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#w038), [W041](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#w041) | Согласовано; этап 0: W038–W041; восстановление администрирования при прекращении Employment последнего администратора — этап 2. |
| <a name="fr-015"></a>[FR-&#8288;015](03-requirements/FR-015.md) | Назначение и отзыв ролей пользователя | [W042&#8288;–&#8288;W044](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#w042), [W045](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#w045) | Согласовано; этап 0: W042–W045 для обычных назначений; первоначальный ADMINISTRATOR — FR-022, передача/восстановление — этап 2. |
| <a name="fr-016"></a>[FR-&#8288;016](03-requirements/FR-016.md) | Создание и отзыв пользовательских сессий | [W046&#8288;–&#8288;W049](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#w046) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-017"></a>[FR-&#8288;017](03-requirements/FR-017.md) | Восстановление доступа к учётной записи | [W050](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/09-vosstanovlenie-i-administrirovanie-dostupa.md#w050) | Согласовано с ограничением; этап 0: W050 для обычного пользователя; восстановление УЗ единственного администратора при компрометации — этап 2 (ADR-148). |

### 01.06. Присоединение к платформе

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-018"></a>[FR-&#8288;018](03-requirements/FR-018.md) | Регистрация договора присоединения | [W051](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#w051) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-019"></a>[FR-&#8288;019](03-requirements/FR-019.md) | Прекращение договора присоединения | [W052&#8288;–&#8288;W055](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#w052) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-020"></a>[FR-&#8288;020](03-requirements/FR-020.md) | Активация участия организации как Пользователя | [W056&#8288;–&#8288;W060](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#w056) | Согласовано; этап 0 — все указанные W в объёме. |

### 01.07. Управление тенантами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-021"></a>[FR-&#8288;021](03-requirements/FR-021.md) | Создание тенанта организации | [W061](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/02-sozdanie-tenanta.md#w061) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-022"></a>[FR-&#8288;022](03-requirements/FR-022.md) | Первоначальная настройка рабочего пространства | [W062](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/03-pervichnaya-nastroika-i-aktivatsiya.md#w062) | Согласовано; этап 0: W062 — первичная готовность и первое назначение администратора; последующая смена/восстановление — этап 2. |
| <a name="fr-023"></a>[FR-&#8288;023](03-requirements/FR-023.md) | Управление состоянием тенанта | [W063&#8288;–&#8288;W066](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#w063) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-024"></a>[FR-&#8288;024](03-requirements/FR-024.md) | Переход тенанта Клиента в тип «Пользователь» | [W067&#8288;–&#8288;W068](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#w067) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-025"></a>[FR-&#8288;025](03-requirements/FR-025.md) | Переход тенанта Пользователя в тип «Клиент» | [W069&#8288;–&#8288;W071](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#w069) | Согласовано; этап 0 — все указанные W в объёме. |

### 01.08. Управление клиентским и гостевым доступом

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-026"></a>[FR-&#8288;026](03-requirements/FR-026.md) | Предоставление доступа организации-Клиенту | [W072&#8288;–&#8288;W078](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#w072) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-027"></a>[FR-&#8288;027](03-requirements/FR-027.md) | Контроль, отзыв и повторное предоставление клиентского доступа | [W079&#8288;–&#8288;W085](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#w079) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-028"></a>[FR-&#8288;028](03-requirements/FR-028.md) | Распределение прав внутри организации-Клиента | [W086&#8288;–&#8288;W090](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#w086) | Согласовано; этап 0: W086–W090 в пределах обычных ролей и действующего доступа; смена/восстановление ADMINISTRATOR — этап 2. |

### 01.11. Настройки системы

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-029"></a>[FR-&#8288;029](03-requirements/FR-029.md) | Управление общими и локальными настройками | [W091&#8288;–&#8288;W093](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/11-nastroiki-sistemy/01-nastroiki-platformy-i-organizatsii.md#w091) | Расхождение с разделом 01: W091–W093 отнесены к этапу 0. Согласованный объём: W091 частично (срок приглашения по ADR-148), W093 полностью как граница изоляции; остальное W091 и W092 — этап 2. |

### 01.12. Независимый аудит

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-030"></a>[FR-&#8288;030](03-requirements/FR-030.md) | Независимый аудит значимых действий | [W094&#8288;–&#8288;W095](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/01-yadro/12-nezavisimyi-audit/01-audit-deistvii.md#w094) | Согласовано; этап 0 — все указанные W в объёме. |

<a name="group-02"></a>

## 02. Общие функциональные возможности

### 02.01. НСИ — нормативно-справочная информация

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-031"></a>[FR-&#8288;031](03-requirements/FR-031.md) | Использование общесистемных справочников | [W096&#8288;–&#8288;W099](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#w096) | Частично; раздел 01: W096–W099 — этап 0. W097–W099 в объёме; W096 — фиксированные наборы организаций и договорных объектов, но вид/статус учётной карточки документа — свободный текст (FR-047, 06.28). |

### 02.02. Управление контрагентами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-032"></a>[FR-&#8288;032](03-requirements/FR-032.md) | Поиск и отбор локальных контрагентов | [W100&#8288;–&#8288;W102](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#w100) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-033"></a>[FR-&#8288;033](03-requirements/FR-033.md) | Ведение сведений локальной карточки контрагента | [W103&#8288;–&#8288;W106](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#w103), [W107](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#w107), [W108&#8288;–&#8288;W109](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#w108) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-034"></a>[FR-&#8288;034](03-requirements/FR-034.md) | Создание и связывание локального контрагента | [W110&#8288;–&#8288;W114](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#w110) | Согласовано; этап 0 — все указанные W в объёме. |

### 02.03. Управление бизнес-процессами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-035"></a>[FR-&#8288;035](03-requirements/FR-035.md) | Исполнение последовательных и параллельных шагов | [W115&#8288;–&#8288;W116](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#w115), [W117&#8288;–&#8288;W118](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#w117) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-036"></a>[FR-&#8288;036](03-requirements/FR-036.md) | Выбор следующего шага по условию | [W119&#8288;–&#8288;W120](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/05-usloviya-i-marshruty.md#w119) | Расхождение с разделом 01: W119–W120 — этап 0 по источнику; по согласованному FR условные переходы отложены до этапа 1 продукта, в приёмку прототипа не входят. |
| <a name="fr-037"></a>[FR-&#8288;037](03-requirements/FR-037.md) | Ввод и проверка данных согласования | [W121&#8288;–&#8288;W123](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#w121) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-038"></a>[FR-&#8288;038](03-requirements/FR-038.md) | Запуск процесса согласования карточки договора | [W124&#8288;–&#8288;W125](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/08-zapusk-protsessov.md#w124) | Согласовано; этап 0: W125 и запуск по команде W124; отдельный автоматический запуск по предусмотренному событию W124 не описан в FR, требуется уточнение. |
| <a name="fr-039"></a>[FR-&#8288;039](03-requirements/FR-039.md) | Просмотр текущего состояния процесса | [W126](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/09-ekzemplyary-protsessov.md#w126) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-040"></a>[FR-&#8288;040](03-requirements/FR-040.md) | Создание и обновление задач процесса | [W127](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/11-integratsiya-s-zadachami-i-soglasovaniyami.md#w127) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-041"></a>[FR-&#8288;041](03-requirements/FR-041.md) | Выполнение предметных действий из процесса | [W128&#8288;–&#8288;W129](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/12-integratsiya-s-predmetnymi-domenami.md#w128) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-042"></a>[FR-&#8288;042](03-requirements/FR-042.md) | Контроль прав и изоляции при исполнении процессов | [W130&#8288;–&#8288;W131](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/16-bezopasnost-i-izolyatsiya-protsessov.md#w130) | Согласовано; этап 0 — все указанные W в объёме. |

### 02.04. Управление договорами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-043"></a>[FR-&#8288;043](03-requirements/FR-043.md) | Просмотр и поиск договоров организации | [W132&#8288;–&#8288;W136](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#w132) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-044"></a>[FR-&#8288;044](03-requirements/FR-044.md) | Ведение карточки договора организации перевозок | [W137](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#w137), [W138&#8288;–&#8288;W139](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#w138), [W140](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#w140), [W141](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#w141) | Согласовано; этап 0: W137–W141; внутренний номер — FR-048, внешние юридические номера — FR-049 (раздельные правила). |
| <a name="fr-045"></a>[FR-&#8288;045](03-requirements/FR-045.md) | Связывание документов с договором | [W142](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/03-dokumenty-dogovora.md#w142) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-046"></a>[FR-&#8288;046](03-requirements/FR-046.md) | Управление жизненным циклом договора | [W143&#8288;–&#8288;W148](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#w143), [W149&#8288;–&#8288;W152](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#w149) | Согласовано; этап 0 — все указанные W в объёме. |

<a name="group-03"></a>

## 03. Документооборот

### 03.01. Документооборот

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-047"></a>[FR-&#8288;047](03-requirements/FR-047.md) | Регистрация учётной карточки документа | [W153&#8288;–&#8288;W155](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/01-reestr-dokumentov.md#w153) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-048"></a>[FR-&#8288;048](03-requirements/FR-048.md) | Ручной ввод внутреннего номера договора | [W156](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#w156) | Расхождение с разделом 01: W156 — автоматическая выдача номеров на этапе 0 по источнику; по ADR-145 в прототипе только ручной внутренний номер, автоматическая нумерация — этап 2. |
| <a name="fr-049"></a>[FR-&#8288;049](03-requirements/FR-049.md) | Регистрация внешнего юридического номера | [W157&#8288;–&#8288;W160](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#w157) | Согласовано; этап 0 — все указанные W в объёме. |

### 03.03. Согласование и утверждение

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-050"></a>[FR-&#8288;050](03-requirements/FR-050.md) | Организация независимых маршрутов согласования сторон | [W161&#8288;–&#8288;W162](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#w161), [W163&#8288;–&#8288;W166](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#w163) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-051"></a>[FR-&#8288;051](03-requirements/FR-051.md) | Принятие решения по карточке договора | [W167&#8288;–&#8288;W171](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#w167) | Согласовано; этап 0 — все указанные W в объёме. |

<a name="group-04"></a>

## 04. Рабочее пространство

### 04.01. Персональное рабочее пространство

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-052"></a>[FR-&#8288;052](03-requirements/FR-052.md) | Отображение персональной стартовой страницы | [W172&#8288;–&#8288;W174](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/01-personalnoe-rabochee-prostranstvo/01-glavnaya-stranitsa.md#w172) | Согласовано; этап 0 — все указанные W в объёме. |

### 04.02. Управление задачами

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-053"></a>[FR-&#8288;053](03-requirements/FR-053.md) | Отображение очереди задач согласования | [W175&#8288;–&#8288;W176](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/01-ochered-zadach.md#w175) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-054"></a>[FR-&#8288;054](03-requirements/FR-054.md) | Исполнение задачи согласования | [W177&#8288;–&#8288;W178](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/02-ispolnenie-zadach.md#w177) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-055"></a>[FR-&#8288;055](03-requirements/FR-055.md) | Просмотр контекста задачи согласования | [W179&#8288;–&#8288;W180](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/03-rabota-s-zadachei.md#w179) | Согласовано; этап 0 — все указанные W в объёме. |

### 04.05. Чаты и коммуникации

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-056"></a>[FR-&#8288;056](03-requirements/FR-056.md) | Внутренние личные и групповые чаты | [W181&#8288;–&#8288;W183](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#w181), [W184](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#w184), [W185](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#w185) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-057"></a>[FR-&#8288;057](03-requirements/FR-057.md) | Межорганизационный чат | [W186&#8288;–&#8288;W188](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#w186), [W189](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#w189) | Расхождение с разделом 01: W186–W189 — этап 0 по источнику; в согласованном объёме W186, W187 и W189, W188 (чат Владельца с организацией только в роли Клиента) отложен. |

### 04.06. Система уведомлений

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-058"></a>[FR-&#8288;058](03-requirements/FR-058.md) | Формирование уведомлений по событиям | [W190&#8288;–&#8288;W197](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w190) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-059"></a>[FR-&#8288;059](03-requirements/FR-059.md) | Доставка уведомлений внутри платформы | [W198&#8288;–&#8288;W199](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w198) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-060"></a>[FR-&#8288;060](03-requirements/FR-060.md) | Просмотр и обработка персональных уведомлений | [W200&#8288;–&#8288;W203](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w200) | Согласовано; этап 0 — все указанные W в объёме. |
| <a name="fr-061"></a>[FR-&#8288;061](03-requirements/FR-061.md) | Повторная доставка уведомления после ошибки | [W204&#8288;–&#8288;W205](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#w204) | Согласовано; этап 0 — все указанные W в объёме. |

<a name="group-05"></a>

## 05. Управление информацией

### 05.01. Поиск и универсальные реестры

| ID | Функциональное требование | Основание | Статус |
|---|---|---|---|
| <a name="fr-062"></a>[FR-&#8288;062](03-requirements/FR-062.md) | Поиск организаций и контрагентов по идентификационным сведениям | [W206](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/05-upravlenie-informatsiei/01-poisk-i-universalnye-reestry/02-globalnyi-poisk.md#w206) | Согласовано; этап 0 — все указанные W в объёме. |

<a name="additional-stage-0-work"></a>

## Дополнительные работы этапа 0 без прямой трассировки FR

Шесть идентификаторов находятся в отдельных карточках управления бизнес-процессами раздела 01. Приведённые связи являются содержательной сверкой, а не изменением оснований FR или критериев приёмки. Идентификаторы W, ранее закреплённые за FR, сохранены.

| W | Связанные FR | Статус этапа 0 |
|---|---|---|
| [W455](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessov/12-integratsiya-s-predmetnymi-domenami.md#w455) | [FR-041 — предметные действия](03-requirements/FR-041.md) | Частично покрыто по смыслу: вызов необходимых предметных функций описан W128/W129; требование именно зарегистрированного перечня операций отдельно не определено. Требуется уточнение трассировки. |
| [W456](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessov/12-integratsiya-s-predmetnymi-domenami.md#w456) | [FR-041 — предметные действия](03-requirements/FR-041.md) | Покрыто по смыслу W128/W129 и правилом запрета изменения объекта в обход предметной функции. Прямой ссылки W456 в основании FR нет. |
| [W457](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessov/12-integratsiya-s-predmetnymi-domenami.md#w457) | [FR-041 — предметные действия](03-requirements/FR-041.md) | Не входит в объём этапа 0: сама формулировка W457 переносит производственную и специализированную интеграцию на последующие этапы. |
| [W462](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessov/16-bezopasnost-i-izolyatsiya-protsessov.md#w462) | [FR-038 — запуск процесса](03-requirements/FR-038.md), [FR-042 — права и изоляция](03-requirements/FR-042.md) | Покрыто по смыслу: проверки полномочий инициатора, прав и организационного контекста при запуске и выполнении. Прямой ссылки W462 в основаниях FR нет. |
| [W463](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessov/16-bezopasnost-i-izolyatsiya-protsessov.md#w463) | [FR-042 — права и изоляция](03-requirements/FR-042.md) | Покрыто по смыслу W130/W131 и ограничениями scope. Прямой ссылки W463 в основании FR нет. |
| [W464](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessov/16-bezopasnost-i-izolyatsiya-protsessov.md#w464) | [FR-042 — права и изоляция](03-requirements/FR-042.md), [FR-044 — карточка договора](03-requirements/FR-044.md) | Не входит в объём этапа 0: сама формулировка W464 исключает юридическую проверку доверенностей и полномочий по ADR-064; реквизиты представителей и подписантов не являются такой проверкой. |
