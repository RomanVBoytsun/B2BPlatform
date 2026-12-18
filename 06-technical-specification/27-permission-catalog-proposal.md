# 06.27. Проект каталога разрешений и матрицы ролей

## Статус

Проект технической декомпозиции разрешений по FR-005–017, FR-026–028 и другим функциональным группам. Коды разрешений — технические идентификаторы, предлагаемые для согласования. Распределение по ролям не утверждается автоматически.

## 1. Каталог разрешений

| Permission code | Область | Действие | Scope |
|---|---|---|---|
| organization.read | Глобальная организация | Просмотр разрешённых сведений | Own organization / authorized Owner process |
| organization.update_legal_details | Глобальная организация | Изменение наименования и адреса | Own organization |
| organization.identity.review | Идентичность | Поиск совпадений и ручное решение | Owner control plane |
| organization.identity.verify | Идентичность | Фиксация первичной проверки | Owner control plane |
| employee.read | Сотрудники | Просмотр/поиск | Own organization |
| employee.create | Сотрудники | Создание карточки | Own organization |
| employee.update | Сотрудники | Изменение разрешённых полей | Own organization |
| position.manage | Должности | Создание/переименование | Own organization |
| employment.manage | Трудовая принадлежность | Установление/прекращение | Own organization |
| user.read | Пользователи | Просмотр реестра/карточки | Own organization |
| user.manage | Учётные записи | Создание/блокировка/замена | Own organization |
| role.read | Роли | Просмотр фиксированных ролей/прав | Own organization |
| role.assign | Роли | Назначение/отзыв | Own organization |
| accession.manage | Договор присоединения | Регистрация/прекращение | Owner control plane |
| accession.internal_number.update | Договор присоединения | Ввод/изменение внутреннего номера до подписания | Platform owner control plane / unsigned agreement |
| accession.mark_signed | Договор присоединения | Фиксация факта подписания | Platform owner control plane / current version |
| accession.mark_signed | Договор присоединения | Фиксация факта подписания | Platform owner control plane / current version |
| tenant.read | Тенант | Просмотр состояния | Authorized Owner/own organization |
| tenant.initialize | Тенант | Первичная настройка | Owner process / own organization in assigned steps |
| counterparty.read | Контрагенты | Просмотр локальной карточки | Own organization |
| counterparty.create | Контрагенты | Создание локальной карточки | Own organization |
| counterparty.update | Контрагенты | Изменение локальных полей | Own organization |
| client_access.grant | Клиентский доступ | Предоставление | Executor organization for pair |
| client_access.revoke | Клиентский доступ | Отзыв | Executor organization for pair |
| contract.read | Договоры | Просмотр | Own organization / active ClientGrant |
| contract.create | Договоры | Создание проекта | Contract party in own scope |
| contract.owner.assign | Договоры | Явное назначение организации-владельца при создании | Initiating party must be a party; selected owner must be one of contract parties |
| contract.internal_number.update | Договоры | Ввод/изменение внутреннего номера до подписания | owner_organization_id / unsigned contract |
| contract.update | Договоры | Изменение разрешённых полей | Own party / allowed state |
| contract.submit | Договоры | Запуск согласования | Authorized contract party |
| contract.mark_signed | Договоры | Фиксация факта подписания | owner_organization_id / APPROVED / current version |
| contract.complete | Договоры | Завершение | Authorized contract party |
| document.read | Документы | Просмотр карточки | Own scope / active ClientGrant |
| document.register | Документы | Регистрация карточки | Authorized party |
| approval.route.configure_participants | Согласование | Назначение участников собственной стороны | Own route |
| approval.step.decide | Согласование | Решение по активному шагу | Assigned participant |
| workspace.read | Рабочее пространство | Просмотр панели/задач | Own user |
| chat.read | Чаты | Просмотр доступного диалога | Own org / active pair grant |
| chat.send | Чаты | Отправка текста | Own org / active pair grant |
| notification.read | Уведомления | Просмотр своих уведомлений | Own user |
| notification.mark_read | Уведомления | Отметка прочтения | Own user |
| audit.read | Аудит | Просмотр разрешённых записей | Explicit audit permission |

Каталог покрывает известные операции FR, но не разрешает добавлять новые функции. Владелец сервиса проверяет, что каждое permission связано с реальным endpoint/операцией.

## 2. Роли

Фиксированы три роли: ADMINISTRATOR, MANAGER, EMPLOYEE. Пользователь может иметь несколько ролей. Итоговые разрешения — объединение permissions всех активных назначений. Отзыв одной роли не снимает permission, который сохраняется через другую активную роль.

## 3. Неутверждённая матрица

Распределение permission codes по трём ролям остаётся на утверждение Заказчиком. Добавленные `contract.owner.assign`, `contract.internal_number.update`, `accession.internal_number.update` и `accession.mark_signed` являются предлагаемыми кодами для явного разделения полномочий; они не назначаются автоматически ни одной системной роли. Нельзя заполнить её догадкой. Для каждой строки требуется решение: Администратор / Руководитель / Сотрудник / только специальный процесс Владельца / запрет.

## 4. Обязательные инварианты

- Клиент не может самостоятельно выдать себе ClientGrant.
- Исполнитель не назначает внутренние роли сотрудникам Клиента.
- Организация не управляет сотрудниками другой организации.
- Owner identity review/verification — только уполномоченный контур Владельца.
- Решение по approval доступно только назначенному участнику активного шага.
- Audit read предоставляется отдельно и не следует автоматически из роли администратора.
- Service identity не заменяет user permission.
- Проверка всегда учитывает organization scope, объект и действие.

## 5. Вопросы на согласование

1. Какие разрешения входят в ADMINISTRATOR, MANAGER, EMPLOYEE?
2. Какие операции требуют отдельного полномочия внутри роли?
3. Кто из ролей может назначать/отзывать роли других пользователей?
4. Кто может менять поля договора и фиксировать подписание/завершение?
5. Кто может читать независимый аудит?
6. Как ограничивается назначение участников маршрута согласования?
