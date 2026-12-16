# Состав работ этапа 0

[Требования](requirements.md) · [Обзор](README.md) · [Исходная редакция](https://github.com/RomanVBoytsun/B2BPlatform/tree/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement)

Слева указан номер пункта в этой выборке. Ссылка ведёт к строке утверждённого источника. Для каждой работы указаны требование и проверка. Подфункции приведены в порядке исходных карточек. Пункты с ограничениями не образуют самостоятельных операций.

[01. Ядро](#w001) · [02. Общие функциональные возможности](#w096) · [03. Документооборот](#w153) · [04. Рабочее пространство](#w172) · [05. Управление информацией](#w206)

### Глобальный реестр организаций

01. Ядро · Управление организациями

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w001"></a>[W001](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/01-globalnyi-reestr-organizatsii.md#L15) | Ведение глобальной идентичности | Создание единственной глобальной записи организации (российского юридического лица или индивидуального предпринимателя) после подтверждения идентичности и возникновения основания для участия: первоначальная настройка Владельца, вступивший в силу договор присоединения Пользователя или решение Исполнителя предоставить клиентский доступ при наличии заключённого хозяйственного договора; запись Клиента создаётся до активации клиентской связи. | [FR-01 · AC-01](requirements.md#fr-01-глобальная-идентичность) |
| <a id="w002"></a>[W002](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/01-globalnyi-reestr-organizatsii.md#L16) | Ведение глобальной идентичности | Присвоение постоянного идентификатора организации (organization_id). | [FR-01 · AC-01](requirements.md#fr-01-глобальная-идентичность) |

### Юридические и регистрационные сведения

01. Ядро · Управление организациями

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w003"></a>[W003](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/03-yuridicheskie-i-registratsionnye-svedeniya.md#L19) | Ведение юридических и регистрационных сведений глобальной карточки организации | Ведение юридических и регистрационных сведений организации, включая наименование, тип субъекта, страну регистрации, основной регистрационный ключ (ОГРН/ОГРНИП), ИНН и юридический адрес. | [FR-01 · AC-01](requirements.md#fr-01-глобальная-идентичность) |
| <a id="w004"></a>[W004](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/03-yuridicheskie-i-registratsionnye-svedeniya.md#L20) | Ведение юридических и регистрационных сведений глобальной карточки организации | Формирование юридических и регистрационных сведений Владельца при первоначальной настройке платформы. | [FR-01 · AC-01](requirements.md#fr-01-глобальная-идентичность) |

### Идентификация и сопоставление организаций

01. Ядро · Управление организациями

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w005"></a>[W005](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/05-identifikatsiya-i-sopostavlenie-organizatsii.md#L15) | Поиск совпадений и разрешение неоднозначности | Поиск совпадений по регистрационным ключам | [FR-01 · AC-01](requirements.md#fr-01-глобальная-идентичность) |
| <a id="w006"></a>[W006](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/05-identifikatsiya-i-sopostavlenie-organizatsii.md#L16) | Поиск совпадений и разрешение неоднозначности | ручное подтверждение идентичности организации и принятие Владельцем решения о сопоставлении с существующей глобальной записью либо о регистрации новой записи | [FR-01 · AC-01](requirements.md#fr-01-глобальная-идентичность) |
| <a id="w007"></a>[W007](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/05-identifikatsiya-i-sopostavlenie-organizatsii.md#L17) | Поиск совпадений и разрешение неоднозначности | автоматическая привязка запрещена | [FR-01 · AC-01](requirements.md#fr-01-глобальная-идентичность) |

### Контроль достоверности сведений

01. Ядро · Управление организациями

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w008"></a>[W008](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/07-kontrol-dostovernosti-svedenii.md#L17) | Первичная проверка сведений | Проверка наличия обязательных регистрационных реквизитов | [FR-01 · AC-01](requirements.md#fr-01-глобальная-идентичность) |
| <a id="w009"></a>[W009](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/02-upravlenie-organizatsiyami/07-kontrol-dostovernosti-svedenii.md#L18) | Первичная проверка сведений | фиксация результата проверки и ответственного сотрудника | [FR-01 · AC-01](requirements.md#fr-01-глобальная-идентичность) |

### Реестр сотрудников

01. Ядро · Сотрудники и должности

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w010"></a>[W010](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L13) | Создание карточки сотрудника | Создание карточки сотрудника в конкретной организации (organization_id) с указанием фамилии, имени, необязательного отчества, адреса электронной почты и номера телефона. Подтверждение контактных данных не требуется. | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |
| <a id="w011"></a>[W011](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L14) | Создание карточки сотрудника | связь с соответствующим физическим лицом при наличии | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |
| <a id="w012"></a>[W012](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L24) | Просмотр, поиск и фильтрация сотрудников | Просмотр общего списка и карточек сотрудников организации | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |
| <a id="w013"></a>[W013](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L25) | Просмотр, поиск и фильтрация сотрудников | поиск по фамилии, имени, отчеству, адресу электронной почты и номеру телефона | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |
| <a id="w014"></a>[W014](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L26) | Просмотр, поиск и фильтрация сотрудников | фильтрация по статусу «Работает» или «Уволен» | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |
| <a id="w015"></a>[W015](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L43) | Изменение сведений и отображение статуса сотрудника | Изменение разрешённых сведений карточки сотрудника | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |
| <a id="w016"></a>[W016](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/01-reestr-sotrudnikov.md#L44) | Изменение сведений и отображение статуса сотрудника | отображение статуса сотрудника «Работает» или «Уволен», определяемого по наличию действующей трудовой принадлежности | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |

### Должности

01. Ядро · Сотрудники и должности

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w017"></a>[W017](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/02-dolzhnosti.md#L13) | Ведение справочника должностей | Создание должности и изменение её наименования | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |

### Трудовая принадлежность

01. Ядро · Сотрудники и должности

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w018"></a>[W018](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#L13) | Назначение должности сотруднику | Назначение сотруднику его текущей должности | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |
| <a id="w019"></a>[W019](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#L14) | Назначение должности сотруднику | фиксация действующей трудовой принадлежности сотрудника к организации | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |
| <a id="w020"></a>[W020](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#L15) | Назначение должности сотруднику | определение статуса «Работает» по наличию действующей трудовой принадлежности; при её отсутствии сотрудник имеет статус «Уволен» | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |
| <a id="w021"></a>[W021](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/03-sotrudniki-i-dolzhnosti/03-trudovaya-prinadlezhnost.md#L16) | Назначение должности сотруднику | самостоятельное кадровое состояние сотрудника отдельно не ведётся | [FR-04 · AC-04](requirements.md#fr-04-сотрудники-и-должности) |

### Реестр пользователей

01. Ядро · Пользователи, роли и права доступа

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w022"></a>[W022](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/01-reestr-polzovatelei.md#L13) | Просмотр реестра и карточки пользователя | Просмотр реестра, поиск пользователей и просмотр карточки пользователя с назначенными ролями и правами в пределах полномочий. | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |

### Учётные записи

01. Ядро · Пользователи, роли и права доступа

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w023"></a>[W023](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#L13) | Создание и привязка учётной записи | Создание учётной записи и её связь с соответствующим физическим лицом | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |
| <a id="w024"></a>[W024](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#L14) | Создание и привязка учётной записи | у одного физического лица может быть не более одной действующей учётной записи | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |
| <a id="w025"></a>[W025](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/02-uchyotnye-zapisi.md#L31) | Управление состоянием учётной записи | Активация, блокировка, разблокировка, прекращение и замена учётной записи | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |

### Регистрация и активация пользователей

01. Ядро · Пользователи, роли и права доступа

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w026"></a>[W026](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#L15) | Создание учётной записи пользователя на основании карточки сотрудника | Создание учётной записи после создания карточки сотрудника | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |
| <a id="w027"></a>[W027](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#L16) | Создание учётной записи пользователя на основании карточки сотрудника | связь учётной записи с сотрудником и его организацией | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |
| <a id="w028"></a>[W028](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#L24) | Предоставление доступа пользователю | Предоставление пользователю доступа к организации после создания учётной записи | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |
| <a id="w029"></a>[W029](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/03-registratsiya-i-aktivatsiya-polzovatelei.md#L25) | Предоставление доступа пользователю | назначение ролей и прав доступа в рамках соответствующих функций управления ролями и правами | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |

### Аутентификация

01. Ядро · Пользователи, роли и права доступа

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w030"></a>[W030](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#L13) | Вход и выход пользователя | Вход по адресу электронной почты и паролю | [FR-06 · AC-06](requirements.md#fr-06-вход-и-сессия) |
| <a id="w031"></a>[W031](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#L14) | Вход и выход пользователя | завершение сессии | [FR-06 · AC-06](requirements.md#fr-06-вход-и-сессия) |
| <a id="w032"></a>[W032](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#L15) | Вход и выход пользователя | управление восстановлением доступа | [FR-06 · AC-06](requirements.md#fr-06-вход-и-сессия) |
| <a id="w033"></a>[W033](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/04-autentifikatsiya.md#L32) | Защита аутентификации | Защита от перебора, ограничение попыток и применение парольной политики | [FR-06 · AC-06](requirements.md#fr-06-вход-и-сессия) |

### Роли и разрешения

01. Ядро · Пользователи, роли и права доступа

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w034"></a>[W034](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#L13) | Ведение системных и организационных ролей | Использование фиксированного набора предопределённых ролей организации: «Администратор», «Руководитель», «Сотрудник» | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |
| <a id="w035"></a>[W035](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#L14) | Ведение системных и организационных ролей | назначение пользователям одной или нескольких предусмотренных ролей в пределах организации | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |
| <a id="w036"></a>[W036](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#L15) | Ведение системных и организационных ролей | изменение и прекращение назначения; самостоятельное создание и настройка организациями собственных ролей не предусматриваются | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |
| <a id="w037"></a>[W037](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/05-roli-i-razresheniya.md#L33) | Ведение каталога разрешений и матрицы прав | Каталог разрешений и их связь с предопределёнными ролями; права пользователя определяются назначенными ему ролями. Индивидуальное назначение отдельных разрешений пользователю вне ролевой модели не предусматривается | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |

### Системная принадлежность пользователя к организации

01. Ядро · Пользователи, роли и права доступа

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w038"></a>[W038](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#L15) | Кадровое основание принадлежности пользователя к организации | Связь учётной записи пользователя с карточкой сотрудника конкретной организации с использованием organization_id этой организации. | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |
| <a id="w039"></a>[W039](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#L16) | Кадровое основание принадлежности пользователя к организации | предоставление доступа на основании наличия действующей трудовой принадлежности сотрудника к организации | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |
| <a id="w040"></a>[W040](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#L17) | Кадровое основание принадлежности пользователя к организации | предоставление доступа в пределах этой организации; назначение ролей и прав выполняется функционалами «Роли и разрешения» и «Назначения и права доступа» | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |
| <a id="w041"></a>[W041](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/06-sistemnaya-prinadlezhnost-polzovatelya-k-organizatsii.md#L33) | Изменение и прекращение системной принадлежности | Прекращение доступа пользователя к организации при отсутствии действующей трудовой принадлежности сотрудника | [FR-05 · AC-05](requirements.md#fr-05-учётная-запись-и-принадлежность) |

### Назначения и права доступа

01. Ядро · Пользователи, роли и права доступа

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w042"></a>[W042](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#L13) | Назначение ролей и предоставление прав доступа | Назначение пользователю предопределённой роли в организации | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |
| <a id="w043"></a>[W043](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#L14) | Назначение ролей и предоставление прав доступа | предоставление прав в соответствии с разрешениями, связанными с назначенной ролью | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |
| <a id="w044"></a>[W044](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#L15) | Назначение ролей и предоставление прав доступа | индивидуальное назначение отдельных разрешений пользователю вне ролевой модели не предусматривается | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |
| <a id="w045"></a>[W045](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/07-naznacheniya-i-prava-dostupa.md#L33) | Отзыв ролей и прекращение предоставленных прав доступа | Отзыв назначенной пользователю роли и прекращение предоставленных через неё прав доступа | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |

### Управление сессиями

01. Ядро · Пользователи, роли и права доступа

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w046"></a>[W046](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#L13) | Создание, завершение и отзыв сессий | Создание/завершение сессий | [FR-06 · AC-06](requirements.md#fr-06-вход-и-сессия) |
| <a id="w047"></a>[W047](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#L14) | Создание, завершение и отзыв сессий | отзыв при блокировке учётной записи, прекращении соответствующего основания принадлежности или утрате прав в соответствующей области | [FR-06 · AC-06](requirements.md#fr-06-вход-и-сессия) |
| <a id="w048"></a>[W048](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#L15) | Создание, завершение и отзыв сессий | прекращение одной клиентской связи прекращает доступ к соответствующему Исполнителю, но не завершает учётную запись и сессию пользователя и не затрагивает другие действующие клиентские связи | [FR-06 · AC-06](requirements.md#fr-06-вход-и-сессия) |
| <a id="w049"></a>[W049](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/08-upravlenie-sessiyami.md#L16) | Создание, завершение и отзыв сессий | обеспечение актуальности пользовательской сессии | [FR-06 · AC-06](requirements.md#fr-06-вход-и-сессия) |

### Восстановление и администрирование доступа

01. Ядро · Пользователи, роли и права доступа

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w050"></a>[W050](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/04-polzovateli-roli-prava-dostupa/09-vosstanovlenie-i-administrirovanie-dostupa.md#L13) | Восстановление доступа | Основной сценарий восстановления учётной записи и подтверждения личности | [FR-06 · AC-06](requirements.md#fr-06-вход-и-сессия) |

### Договор присоединения к платформе

01. Ядро · Присоединение к платформе

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w051"></a>[W051](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L17) | Регистрация договора | Регистрация договора присоединения с указанием основных реквизитов и даты вступления в силу. | [FR-03 · AC-03](requirements.md#fr-03-присоединение) |
| <a id="w052"></a>[W052](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L42) | Прекращение договора присоединения | При прекращении договора присоединения организация утрачивает роль Пользователя и доступ к функциям этой роли | [FR-03 · AC-03](requirements.md#fr-03-присоединение) |
| <a id="w053"></a>[W053](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L43) | Прекращение договора присоединения | отзываются все доступы, предоставленные организацией как Исполнителем. Действующие доступы, полученные ею как Клиентом от других Исполнителей, сохраняются | [FR-03 · AC-03](requirements.md#fr-03-присоединение) |
| <a id="w054"></a>[W054](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L44) | Прекращение договора присоединения | тенант, сведения о сотрудниках, учётные записи, роли и назначения прав сохраняются. При наличии действующих клиентских связей организация продолжает работу в тенанте Клиента. При отсутствии таких связей вход блокируется | [FR-03 · AC-03](requirements.md#fr-03-присоединение) |
| <a id="w055"></a>[W055](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/02-dogovor-prisoedineniya-k-platforme.md#L45) | Прекращение договора присоединения | повторное предоставление клиентского доступа после восстановления договорного основания выполняется Исполнителем заново и не восстанавливается автоматически | [FR-03 · AC-03](requirements.md#fr-03-присоединение) |

### Активация организации

01. Ядро · Присоединение к платформе

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w056"></a>[W056](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L13) | Активация по договорному основанию | Подтверждённое вступление договора присоединения к платформе в силу | [FR-03 · AC-03](requirements.md#fr-03-присоединение) |
| <a id="w057"></a>[W057](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L14) | Активация по договорному основанию | подтверждение готовности нового или существующего тенанта организации функционалом «Управление тенантами» | [FR-03 · AC-03](requirements.md#fr-03-присоединение) |
| <a id="w058"></a>[W058](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L15) | Активация по договорному основанию | активация участия организации в платформе в роли Пользователя только после подтверждения готовности тенанта | [FR-03 · AC-03](requirements.md#fr-03-присоединение) |
| <a id="w059"></a>[W059](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L16) | Активация по договорному основанию | если организация уже работает как Клиент, при активации роли Пользователя выполняется смена типа существующего тенанта | [FR-03 · AC-03](requirements.md#fr-03-присоединение) |
| <a id="w060"></a>[W060](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/06-prisoedinenie-k-platforme/03-aktivatsiya-organizatsii.md#L17) | Активация по договорному основанию | создание, первичная настройка и перевод самого тенанта в активное состояние выполняются исключительно функционалом «Управление тенантами» | [FR-03 · AC-03](requirements.md#fr-03-присоединение) |

### Создание тенанта

01. Ядро · Управление тенантами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w061"></a>[W061](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/02-sozdanie-tenanta.md#L23) | Создание рабочего пространства | Создание отдельного рабочего пространства организации с обособленными данными | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |

### Первоначальная настройка рабочего пространства

01. Ядро · Управление тенантами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w062"></a>[W062](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/03-pervichnaya-nastroika-i-aktivatsiya.md#L13) | Первоначальная настройка рабочего пространства | Первоначальная подготовка рабочего пространства к работе организации и назначение первого администратора организации | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |

### Жизненный цикл тенанта

01. Ядро · Управление тенантами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w063"></a>[W063](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L13) | Управление состояниями | Состояния тенанта: «Создаётся», «Активно», «Прекращено», «Выведено из эксплуатации» | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |
| <a id="w064"></a>[W064](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L14) | Управление состояниями | «Прекращено» — у организации прекратились все основания использования тенанта, но сам тенант сохраняется | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |
| <a id="w065"></a>[W065](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L15) | Управление состояниями | «Выведено из эксплуатации» — рабочее пространство окончательно выведено из состава действующих тенантов платформы | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |
| <a id="w066"></a>[W066](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L16) | Управление состояниями | прекращение по подтверждённому основанию | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |
| <a id="w067"></a>[W067](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L36) | Переход из типа «Клиент» в тип «Пользователь» | Основание — вступление в силу договора присоединения с Владельцем и активация роли Пользователя. | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |
| <a id="w068"></a>[W068](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L37) | Переход из типа «Клиент» в тип «Пользователь» | Организация получает функции Пользователя в существующем тенанте. Действующие клиентские связи с другими Исполнителями сохраняются. Доступы, ранее отозванные организацией как Исполнителем, автоматически не восстанавливаются. | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |
| <a id="w069"></a>[W069](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L45) | Переход из типа «Пользователь» в тип «Клиент» | При прекращении договора присоединения организация утрачивает роль Пользователя. Доступы, предоставленные ею как Исполнителем, отзываются. | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |
| <a id="w070"></a>[W070](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L46) | Переход из типа «Пользователь» в тип «Клиент» | Если у организации остаётся хотя бы одна действующая связь, в которой она выступает Клиентом, тенант получает тип «Клиент». Работа продолжается в пределах сохранившихся связей. | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |
| <a id="w071"></a>[W071](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/07-upravlenie-tenantami/04-zhiznennyi-tsikl-tenanta.md#L47) | Переход из типа «Пользователь» в тип «Клиент» | Если таких связей нет, вход блокируется. Прекращение договора само по себе не создаёт клиентскую связь и не удаляет тенант. | [FR-02 · AC-02](requirements.md#fr-02-рабочее-пространство) |

### Подключение Клиента

01. Ядро · Управление клиентским и гостевым доступом

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w072"></a>[W072](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L19) | Принятие решения о предоставлении клиентского доступа | Исполнитель самостоятельно принимает решение о предоставлении доступа организации-контрагенту | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w073"></a>[W073](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L20) | Принятие решения о предоставлении клиентского доступа | необходимым основанием является наличие заключённого хозяйственного договора между Исполнителем и организацией-контрагентом; это не обязательно должен быть первый договор между ними | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w074"></a>[W074](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L21) | Принятие решения о предоставлении клиентского доступа | при положительном решении Исполнитель устанавливает в своей локальной карточке контрагента признак «Клиент» | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w075"></a>[W075](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L22) | Принятие решения о предоставлении клиентского доступа | установка признака «Клиент» сопровождается предоставлением организации полного доступа ко всем хозяйственным действиям между этой парой организаций в рамках платформы | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w076"></a>[W076](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L23) | Принятие решения о предоставлении клиентского доступа | предоставление доступа выполняется один раз для пары организаций и распространяется на все их существующие и последующие хозяйственные отношения | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w077"></a>[W077](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L24) | Принятие решения о предоставлении клиентского доступа | отдельное решение о предоставлении доступа для каждого нового договора не требуется | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w078"></a>[W078](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L25) | Принятие решения о предоставлении клиентского доступа | Клиент не запрашивает и не подтверждает предоставление доступа; решение принимает Исполнитель | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w079"></a>[W079](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L33) | Состояние клиентского доступа | отображение действующего признака «Клиент» и состояния предоставленного доступа | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w080"></a>[W080](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L34) | Состояние клиентского доступа | отзыв доступа по решению Исполнителя путём снятия признака «Клиент» в локальной карточке контрагента | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w081"></a>[W081](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L35) | Состояние клиентского доступа | снятие признака прекращает доступ Клиента ко всем хозяйственным отношениям этой пары организаций, включая ранее созданные договоры, документы и связанные с ними сведения; ограничение распространяется на всю историю взаимодействия | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w082"></a>[W082](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L36) | Состояние клиентского доступа | прекращение доступа не удаляет договоры, документы и историю хозяйственных отношений; они сохраняются в платформе | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w083"></a>[W083](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L37) | Состояние клиентского доступа | факт предоставления и отзыва доступа фиксируется в независимом аудите | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w084"></a>[W084](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L38) | Состояние клиентского доступа | отозванный доступ не восстанавливается. Для повторного предоставления доступа Исполнитель инициирует новый процесс по правилам пункта 1. По новому решению Исполнителя начинается новый период доступа | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |
| <a id="w085"></a>[W085](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/01-podklyuchenie-klienta.md#L39) | Состояние клиентского доступа | прекращение хозяйственного договора само по себе не отзывает доступ; Исполнитель самостоятельно принимает такое решение | [FR-10 · AC-10](requirements.md#fr-10-предоставление-и-отзыв-доступа) |

### Внутреннее распределение прав пользователей Клиента

01. Ядро · Управление клиентским и гостевым доступом

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w086"></a>[W086](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L17) | Самостоятельное распределение прав внутри организации-Клиента | Клиент самостоятельно назначает своим пользователям предопределённые роли организации | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |
| <a id="w087"></a>[W087](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L18) | Самостоятельное распределение прав внутри организации-Клиента | права пользователей определяются разрешениями, связанными с назначенными ролями; индивидуальное назначение отдельных разрешений вне ролевой модели не предусматривается | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |
| <a id="w088"></a>[W088](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L19) | Самостоятельное распределение прав внутри организации-Клиента | Клиент самостоятельно определяет, какие из его пользователей получают соответствующие роли и могут выполнять хозяйственные действия в пределах предоставленного доступа | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |
| <a id="w089"></a>[W089](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L20) | Самостоятельное распределение прав внутри организации-Клиента | Исполнитель не назначает, не изменяет и не отзывает роли и права отдельных пользователей Клиента | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |
| <a id="w090"></a>[W090](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/08-klientskii-i-gostevoy-dostup/02-individualnye-prava-klienta.md#L21) | Самостоятельное распределение прав внутри организации-Клиента | Внутреннее распределение ролей Клиентом не изменяет объём доступа, предоставленного организации Исполнителем в целом | [FR-07 · AC-07](requirements.md#fr-07-ролевые-полномочия) |

### Настройки платформы и организаций

01. Ядро · Настройки системы

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w091"></a>[W091](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/11-nastroiki-sistemy/01-nastroiki-platformy-i-organizatsii.md#L13) | Системные и организационные параметры | Владелец управляет общими настройками платформы | [FR-08 · AC-08](requirements.md#fr-08-настройки-и-нси) |
| <a id="w092"></a>[W092](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/11-nastroiki-sistemy/01-nastroiki-platformy-i-organizatsii.md#L14) | Системные и организационные параметры | каждая организация самостоятельно управляет настройками своего рабочего пространства | [FR-08 · AC-08](requirements.md#fr-08-настройки-и-нси) |
| <a id="w093"></a>[W093](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/11-nastroiki-sistemy/01-nastroiki-platformy-i-organizatsii.md#L15) | Системные и организационные параметры | настройки одной организации не изменяют настройки других организаций | [FR-08 · AC-08](requirements.md#fr-08-настройки-и-нси) |

### Аудит действий

01. Ядро · Независимый аудит

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w094"></a>[W094](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/12-nezavisimyi-audit/01-audit-deistvii.md#L15) | Фиксация критических действий | Фиксация значимых событий по категориям: подключение и отключение организаций; предоставление и отзыв клиентского доступа; создание и изменение пользователей, ролей и прав доступа; создание и изменение договоров; согласование и утверждение карточек договоров | [FR-18 · AC-18](requirements.md#fr-18-независимый-аудит) |
| <a id="w095"></a>[W095](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/01-yadro/12-nezavisimyi-audit/01-audit-deistvii.md#L16) | Фиксация критических действий | сохранение сведений о зафиксированных значимых событиях в составе аудита | [FR-18 · AC-18](requirements.md#fr-18-независимый-аудит) |

### Внутренние справочники

02. Общие функциональные возможности · НСИ — нормативно-справочная информация

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w096"></a>[W096](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#L13) | Использование фиксированных общесистемных справочников | Состав и значения общесистемных справочников типов организаций, договоров и документов, необходимые для согласованных сценариев прототипа, определяются платформой | [FR-08 · AC-08](requirements.md#fr-08-настройки-и-нси) |
| <a id="w097"></a>[W097](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#L14) | Использование фиксированных общесистемных справочников | фиксированные значения статусов предоставляются соответствующими функционалами-владельцами | [FR-08 · AC-08](requirements.md#fr-08-настройки-и-нси) |
| <a id="w098"></a>[W098](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#L15) | Использование фиксированных общесистемных справочников | организации не создают и не изменяют справочники и их состав | [FR-08 · AC-08](requirements.md#fr-08-настройки-и-нси) |
| <a id="w099"></a>[W099](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/01-nsi-normativno-spravochnaya-informatsiya/01-vnutrennie-spravochniki.md#L16) | Использование фиксированных общесистемных справочников | НСИ не определяет семантику статусов, правила их применения и переходы между состояниями | [FR-08 · AC-08](requirements.md#fr-08-настройки-и-нси) |

### Реестр контрагентов

02. Общие функциональные возможности · Управление контрагентами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w100"></a>[W100](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#L13) | Просмотр, поиск и фильтрация локального реестра | Реестр в Owner Business и каждом рабочем пространстве Пользователя | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w101"></a>[W101](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#L14) | Просмотр, поиск и фильтрация локального реестра | поиск по наименованию и регистрационным реквизитам | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w102"></a>[W102](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/01-reestr-kontragentov.md#L15) | Просмотр, поиск и фильтрация локального реестра | фильтры и классификация | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |

### Карточка контрагента

02. Общие функциональные возможности · Управление контрагентами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w103"></a>[W103](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L21) | Создание и изменение реквизитов контрагента | Ведение локальных реквизитов контрагента без глобальной записи (наименование, страна, регистрационные номера, юридический и почтовый адреса). | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w104"></a>[W104](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L22) | Создание и изменение реквизитов контрагента | при наличии связи с глобальной записью — отображение подтверждённых глобальных юридических и регистрационных сведений из единого источника истины без создания независимой редактируемой копии | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w105"></a>[W105](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L23) | Создание и изменение реквизитов контрагента | Ведение основных локальных хозяйственных сведений, необходимых для представления контрагента в договорных отношениях. Банковские реквизиты в прототип не входят. | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w106"></a>[W106](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L24) | Создание и изменение реквизитов контрагента | отображение локального признака контрагента «Клиент»; принятие решения о его установке и предоставление доступа регулируются функцией «Подключение Клиента» | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w107"></a>[W107](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L34) | Ведение контактных лиц и представителей | Ведение контактных лиц организации, с которыми осуществляется взаимодействие по договору организации перевозок | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w108"></a>[W108](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L54) | Связанные документы и внутренние сведения | Связь карточки контрагента с заключёнными с ним договорами организации перевозок и связанными документами | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w109"></a>[W109](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/02-kartochka-kontragenta.md#L55) | Связанные документы и внутренние сведения | Указание внутренних комментариев и ответственного в карточке контрагента. | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |

### Контрагенты организации

02. Общие функциональные возможности · Управление контрагентами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w110"></a>[W110](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L17) | Ведение локального контрагента в контуре Исполнителя | Создание локальной карточки контрагента в учётном контуре конкретного Исполнителя независимо от наличия организации в глобальном реестре | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w111"></a>[W111](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L18) | Ведение локального контрагента в контуре Исполнителя | локальная карточка принадлежит только соответствующему Исполнителю и не становится общей для других организаций | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w112"></a>[W112](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L19) | Ведение локального контрагента в контуре Исполнителя | создание локальной карточки само по себе не создаёт глобальную запись, не присваивает organization_id и не предоставляет клиентский доступ | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w113"></a>[W113](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L20) | Ведение локального контрагента в контуре Исполнителя | после подтверждения глобальной идентичности локальная карточка связывается с существующей глобальной записью по organization_id; создание глобальной записи выполняет функционал «Управление организациями» | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |
| <a id="w114"></a>[W114](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/02-upravlenie-kontragentami/03-kontragenty-organizatsii.md#L21) | Ведение локального контрагента в контуре Исполнителя | одна глобальная организация может иметь независимые локальные карточки у разных Исполнителей; связывание с одной глобальной записью не объединяет локальные карточки и их хозяйственные сведения | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |

### Исполнение процессов

02. Общие функциональные возможности · Управление бизнес-процессами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w115"></a>[W115](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#L13) | Последовательное выполнение шагов процесса | Выполнение шагов процесса в установленной последовательности | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |
| <a id="w116"></a>[W116](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#L14) | Последовательное выполнение шагов процесса | использование данных, необходимых для выполнения последующих шагов | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |
| <a id="w117"></a>[W117](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#L24) | Параллельное согласование участниками процесса | Ожидание решений всех участников параллельного согласования | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |
| <a id="w118"></a>[W118](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/04-ispolnenie-protsessov.md#L25) | Параллельное согласование участниками процесса | предметные решения выполняются функционалом согласования документов | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |

### Условия и маршруты

02. Общие функциональные возможности · Управление бизнес-процессами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w119"></a>[W119](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/05-usloviya-i-marshruty.md#L13) | Выполнение простых условных переходов | Условные переходы по значениям данных в пределах заранее определённых процессов | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |
| <a id="w120"></a>[W120](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/05-usloviya-i-marshruty.md#L14) | Выполнение простых условных переходов | выбор следующего шага по предусмотренному для такого процесса условию | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |

### Формы и контекст процесса

02. Общие функциональные возможности · Управление бизнес-процессами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w121"></a>[W121](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#L13) | Ввод и проверка данных формы | Ввод минимальных данных, необходимых для принятия решения по согласованию карточки договора | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |
| <a id="w122"></a>[W122](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#L14) | Ввод и проверка данных формы | базовая проверка заполнения и формата | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |
| <a id="w123"></a>[W123](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/07-formy-i-kontekst-protsessa.md#L15) | Ввод и проверка данных формы | использование введённых данных в ходе предопределённого процесса согласования | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |

### Запуск процессов

02. Общие функциональные возможности · Управление бизнес-процессами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w124"></a>[W124](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/08-zapusk-protsessov.md#L13) | Запуск предопределённого процесса согласования карточки договора | Запуск предопределённого процесса согласования карточки договора вручную или при наступлении предусмотренного события | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |
| <a id="w125"></a>[W125](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/08-zapusk-protsessov.md#L14) | Запуск предопределённого процесса согласования карточки договора | фиксация инициатора и связи с исходным объектом | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |

### Экземпляры процессов

02. Общие функциональные возможности · Управление бизнес-процессами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w126"></a>[W126](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/09-ekzemplyary-protsessov.md#L13) | Просмотр состояния и текущего этапа процесса | Просмотр состояния, текущего этапа, времени запуска и завершения процесса | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |

### Интеграция с задачами и согласованиями

02. Общие функциональные возможности · Управление бизнес-процессами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w127"></a>[W127](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/11-integratsiya-s-zadachami-i-soglasovaniyami.md#L13) | Создание и обновление задач через единый функционал задач | Предопределённый процесс согласования карточки договора создаёт и обновляет связанные с ним задачи в единой очереди задач платформы | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |

### Интеграция с предметными доменами

02. Общие функциональные возможности · Управление бизнес-процессами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w128"></a>[W128](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/12-integratsiya-s-predmetnymi-domenami.md#L13) | Взаимодействие предопределённых процессов с предметными функциями платформы | Выполнение необходимых действий в рамках предопределённых договорных и документных процессов через соответствующие предметные функции платформы | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |
| <a id="w129"></a>[W129](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/12-integratsiya-s-predmetnymi-domenami.md#L14) | Взаимодействие предопределённых процессов с предметными функциями платформы | изменение бизнес-объектов выполняется функциями, ответственными за соответствующие объекты | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |

### Безопасность и изоляция процессов

02. Общие функциональные возможности · Управление бизнес-процессами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w130"></a>[W130](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/16-bezopasnost-i-izolyatsiya-protsessov.md#L13) | Контроль прав и изоляции организаций | Выполнение процесса в пределах прав пользователя и доступных ему данных | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |
| <a id="w131"></a>[W131](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/03-upravlenie-biznes-protsessami/16-bezopasnost-i-izolyatsiya-protsessov.md#L14) | Контроль прав и изоляции организаций | применение к процессам общих правил разграничения доступа между организациями | [FR-13 · AC-13](requirements.md#fr-13-исполнение-процесса) |

### Реестр договоров

02. Общие функциональные возможности · Управление договорами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w132"></a>[W132](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L13) | Просмотр и поиск договоров организации | Просмотр реестра договоров организации в рамках согласованных договорных сценариев прототипа. | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w133"></a>[W133](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L14) | Просмотр и поиск договоров организации | поиск по номеру и контрагенту | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w134"></a>[W134](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L15) | Просмотр и поиск договоров организации | фильтры по виду, статусу, периоду и ответственному | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w135"></a>[W135](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L16) | Просмотр и поиск договоров организации | раздельные списки входящих и исходящих договоров | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w136"></a>[W136](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/01-reestr-dogovorov.md#L17) | Просмотр и поиск договоров организации | отображение в общем реестре договоров во всех состояниях: «Проект», «На согласовании», «Утверждён», «Подписан», «Завершён», «Отменён» | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |

### Карточка договора

02. Общие функциональные возможности · Управление договорами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w137"></a>[W137](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L19) | Основные реквизиты договора | Ведение основных реквизитов договора (идентификатор, тип, номер и внутренний номер, наименование, предмет, даты заключения, регистрации и вступления в силу, период действия «с» и «по», фактическая дата завершения действия и статус). Если дата «по» не указана, договор является бессрочным. | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w138"></a>[W138](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L29) | Стороны, представители и подписанты | Указание контрагентов, их ролей по договору (Заказчик и Исполнитель), представителей и подписантов. | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w139"></a>[W139](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L30) | Стороны, представители и подписанты | Фиксация реквизитов сторон, отражённых в договоре на момент подписания. | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w140"></a>[W140](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L40) | Предмет и условия договора | Ведение предмета и основных условий договора, включая состав работ или услуг, если он входит в предмет договора. | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w141"></a>[W141](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/02-kartochka-dogovora.md#L51) | Ответственные по договору | Назначение основного ответственного сотрудника от каждой стороны договора — Исполнителя и Клиента | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |

### Документы договора

02. Общие функциональные возможности · Управление договорами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w142"></a>[W142](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/03-dokumenty-dogovora.md#L17) | Состав и связь документов с договором | Связь учётной карточки документа с карточкой договора | [FR-12 · AC-12](requirements.md#fr-12-документы-и-номера) |

### Жизненный цикл договора

02. Общие функциональные возможности · Управление договорами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w143"></a>[W143](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L13) | Изменение состояния договора | Состояния договора: «Проект», «На согласовании», «Утверждён», «Подписан», «Завершён», «Отменён» | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w144"></a>[W144](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L14) | Изменение состояния договора | переход в состояние «Подписан» фиксирует, что договор подписан сторонами вне платформы и договорные отношения состоялись | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w145"></a>[W145](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L15) | Изменение состояния договора | после перехода в состояние «Подписан» договор считается заключённым в рамках модели прототипа | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w146"></a>[W146](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L16) | Изменение состояния договора | договор действует с установленной даты начала; при указанной дате завершения («по») по её наступлении договор получает состояние «Завершён», а при отсутствии даты «по» договор является бессрочным | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w147"></a>[W147](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L17) | Изменение состояния договора | договор может быть завершён досрочно по соглашению сторон или иному предусмотренному основанию; в этом случае фиксируется фактическая дата завершения действия и договор получает состояние «Завершён» | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w148"></a>[W148](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L18) | Изменение состояния договора | до перехода договора в состояние «Подписан» договор может быть отменён с переводом в состояние «Отменён» | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w149"></a>[W149](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L27) | Изменение и публикация договора | Согласование и утверждение карточки договора | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w150"></a>[W150](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L28) | Изменение и публикация договора | переход в состояние «Утверждён» после положительного согласования обеими сторонами договора в их собственных рабочих пространствах | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w151"></a>[W151](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L29) | Изменение и публикация договора | перевод договора в состояние «Подписан» после фактического подписания сторонами вне платформы | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |
| <a id="w152"></a>[W152](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/02-obshchie-funktsionalnye-vozmozhnosti/04-upravlenie-dogovorami/04-zhiznennyi-tsikl-dogovora.md#L30) | Изменение и публикация договора | отображение текущего состояния договора | [FR-11 · AC-11](requirements.md#fr-11-договор-и-его-стороны) |

### Реестр документов

03. Документооборот · Документооборот

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w153"></a>[W153](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/01-reestr-dokumentov.md#L15) | Регистрация документа и создание карточки | Учёт карточек договоров организации перевозок, необходимых для согласованных договорных сценариев прототипа | [FR-12 · AC-12](requirements.md#fr-12-документы-и-номера) |
| <a id="w154"></a>[W154](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/01-reestr-dokumentov.md#L16) | Регистрация документа и создание карточки | связь документа с соответствующим договором | [FR-12 · AC-12](requirements.md#fr-12-документы-и-номера) |
| <a id="w155"></a>[W155](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/01-reestr-dokumentov.md#L17) | Регистрация документа и создание карточки | Регистрация основных учётных сведений документа (вид, номер, дата, автор/отправитель, владелец, статус и ответственный). | [FR-12 · AC-12](requirements.md#fr-12-документы-и-номера) |

### Нумераторы

03. Документооборот · Документооборот

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w156"></a>[W156](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L25) | Автоматическая выдача и резервирование номера | Автоматическая выдача внутренних номеров для договоров организации перевозок и договоров присоединения по фиксированным правилам прототипа | [FR-12 · AC-12](requirements.md#fr-12-документы-и-номера) |
| <a id="w157"></a>[W157](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L39) | Ручная регистрация внешних номеров | Регистрация внешнего юридического номера для договоров организации перевозок и договоров присоединения | [FR-12 · AC-12](requirements.md#fr-12-документы-и-номера) |
| <a id="w158"></a>[W158](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L40) | Ручная регистрация внешних номеров | указание источника и даты | [FR-12 · AC-12](requirements.md#fr-12-документы-и-номера) |
| <a id="w159"></a>[W159](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L41) | Ручная регистрация внешних номеров | связь с внутренним объектом | [FR-12 · AC-12](requirements.md#fr-12-документы-и-номера) |
| <a id="w160"></a>[W160](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/01-dokumentooborot/06-numeratory.md#L42) | Ручная регистрация внешних номеров | базовый контроль уникальности в пределах соответствующего вида документа и организации | [FR-12 · AC-12](requirements.md#fr-12-документы-и-номера) |

### Маршруты согласования

03. Документооборот · Согласование и утверждение

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w161"></a>[W161](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L13) | Использование предопределённых маршрутов согласования | Использование встроенных последовательных и параллельных маршрутов для согласования карточек договоров | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |
| <a id="w162"></a>[W162](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L14) | Использование предопределённых маршрутов согласования | назначение участников из предусмотренных платформой ролей и сотрудников | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |
| <a id="w163"></a>[W163](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L35) | Запуск согласования карточки договора | Запуск маршрута согласования карточки договора, включая её реквизиты и условия | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |
| <a id="w164"></a>[W164](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L36) | Запуск согласования карточки договора | создание заданий участникам | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |
| <a id="w165"></a>[W165](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L37) | Запуск согласования карточки договора | каждая сторона договора согласует карточку договора по независимому маршруту в собственном рабочем пространстве | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |
| <a id="w166"></a>[W166](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/01-marshruty-soglasovaniya.md#L38) | Запуск согласования карточки договора | результаты согласования обеих сторон учитываются при утверждении карточки договора | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |

### Решения по документам

03. Документооборот · Согласование и утверждение

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w167"></a>[W167](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L13) | Принятие решения по карточке договора | Согласование | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |
| <a id="w168"></a>[W168](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L14) | Принятие решения по карточке договора | утверждение | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |
| <a id="w169"></a>[W169](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L15) | Принятие решения по карточке договора | отказ | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |
| <a id="w170"></a>[W170](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L16) | Принятие решения по карточке договора | отказ является окончательным результатом рассмотрения в текущем цикле | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |
| <a id="w171"></a>[W171](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/03-dokumentooborot/03-soglasovanie-i-utverzhdenie/02-resheniya-po-dokumentam.md#L17) | Принятие решения по карточке договора | Фиксация комментария и даты принятого решения. | [FR-14 · AC-14](requirements.md#fr-14-согласование-и-утверждение) |

### Главная страница

04. Рабочее пространство · Персональное рабочее пространство

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w172"></a>[W172](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/01-personalnoe-rabochee-prostranstvo/01-glavnaya-stranitsa.md#L13) | Стартовая панель | Базовая стартовая страница пользователя и навигация к доступным ему функциям платформы | [FR-15 · AC-15](requirements.md#fr-15-рабочее-место-и-задачи) |
| <a id="w173"></a>[W173](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/01-personalnoe-rabochee-prostranstvo/01-glavnaya-stranitsa.md#L14) | Стартовая панель | отображение задач согласования договоров | [FR-15 · AC-15](requirements.md#fr-15-рабочее-место-и-задачи) |
| <a id="w174"></a>[W174](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/01-personalnoe-rabochee-prostranstvo/01-glavnaya-stranitsa.md#L15) | Стартовая панель | отображение внутренних уведомлений о значимых событиях | [FR-15 · AC-15](requirements.md#fr-15-рабочее-место-и-задачи) |

### Очередь задач

04. Рабочее пространство · Управление задачами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w175"></a>[W175](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/01-ochered-zadach.md#L13) | Очередь задач согласования договоров | Отображение задач, создаваемых предопределённым процессом согласования карточек договоров | [FR-15 · AC-15](requirements.md#fr-15-рабочее-место-и-задачи) |
| <a id="w176"></a>[W176](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/01-ochered-zadach.md#L14) | Очередь задач согласования договоров | отображение исполнителя, связанной карточки договора и состояния задачи | [FR-15 · AC-15](requirements.md#fr-15-рабочее-место-и-задачи) |

### Исполнение задач

04. Рабочее пространство · Управление задачами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w177"></a>[W177](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/02-ispolnenie-zadach.md#L13) | Исполнение задач согласования договоров | Открытие назначенной задачи согласования и переход к связанной карточке договора | [FR-15 · AC-15](requirements.md#fr-15-рабочее-место-и-задачи) |
| <a id="w178"></a>[W178](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/02-ispolnenie-zadach.md#L14) | Исполнение задач согласования договоров | завершение задачи на основании решения, принятого в функционале «Согласование и утверждение» | [FR-15 · AC-15](requirements.md#fr-15-рабочее-место-и-задачи) |

### Работа с задачей

04. Рабочее пространство · Управление задачами

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w179"></a>[W179](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/03-rabota-s-zadachei.md#L13) | Контекст задачи согласования договора | Просмотр связанной карточки договора и контекста согласования | [FR-15 · AC-15](requirements.md#fr-15-рабочее-место-и-задачи) |
| <a id="w180"></a>[W180](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/02-upravlenie-zadachami/03-rabota-s-zadachei.md#L14) | Контекст задачи согласования договора | переход к карточке договора для принятия решения по согласованию | [FR-15 · AC-15](requirements.md#fr-15-рабочее-место-и-задачи) |

### Внутренний чат

04. Рабочее пространство · Чаты и коммуникации

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w181"></a>[W181](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L13) | Создание личных и групповых чатов | Личные и групповые чаты | [FR-16 · AC-16](requirements.md#fr-16-чаты) |
| <a id="w182"></a>[W182](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L14) | Создание личных и групповых чатов | создание группы вручную | [FR-16 · AC-16](requirements.md#fr-16-чаты) |
| <a id="w183"></a>[W183](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L15) | Создание личных и групповых чатов | добавление и исключение участников в пределах прав доступа | [FR-16 · AC-16](requirements.md#fr-16-чаты) |
| <a id="w184"></a>[W184](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L23) | Обмен сообщениями | Обмен текстовыми сообщениями | [FR-16 · AC-16](requirements.md#fr-16-чаты) |
| <a id="w185"></a>[W185](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/01-vnutrennii-chat.md#L31) | Просмотр чата | Просмотр сообщений в чате | [FR-16 · AC-16](requirements.md#fr-16-чаты) |

### Межорганизационный чат

04. Рабочее пространство · Чаты и коммуникации

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w186"></a>[W186](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#L17) | Создание межорганизационных чатов | Чат между Пользователем и Клиентом при наличии действующей клиентской связи | [FR-16 · AC-16](requirements.md#fr-16-чаты) |
| <a id="w187"></a>[W187](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#L18) | Создание межорганизационных чатов | чат между Владельцем и Пользователем | [FR-16 · AC-16](requirements.md#fr-16-чаты) |
| <a id="w188"></a>[W188](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#L19) | Создание межорганизационных чатов | чат между Владельцем и Клиентом при наличии соответствующего основания для взаимодействия | [FR-16 · AC-16](requirements.md#fr-16-чаты) |
| <a id="w189"></a>[W189](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/05-chaty-i-kommunikatsii/02-klientskii-chat.md#L27) | Обмен сообщениями в межорганизационном чате | Отправка, получение и просмотр текстовых сообщений участниками чата в пределах предоставленного доступа | [FR-16 · AC-16](requirements.md#fr-16-чаты) |

### Центр уведомлений

04. Рабочее пространство · Система уведомлений

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w190"></a>[W190](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L13) | Формирование уведомлений по событиям | Формирование уведомления о создании и активации учётной записи пользователя. | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w191"></a>[W191](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L14) | Формирование уведомлений по событиям | Формирование уведомления об изменении ролей и прав доступа. | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w192"></a>[W192](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L15) | Формирование уведомлений по событиям | Формирование уведомления о создании договора. | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w193"></a>[W193](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L16) | Формирование уведомлений по событиям | Формирование уведомления о запуске и завершении согласования карточки договора. | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w194"></a>[W194](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L17) | Формирование уведомлений по событиям | Формирование уведомления об утверждении карточки договора. | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w195"></a>[W195](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L18) | Формирование уведомлений по событиям | Формирование уведомления об изменении состояния подключения организации. | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w196"></a>[W196](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L19) | Формирование уведомлений по событиям | Формирование уведомления о новых сообщениях в доступных пользователю чатах. | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w197"></a>[W197](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L20) | Формирование уведомлений по событиям | Формирование уведомления об ошибках выполнения пользовательских операций, требующих реакции пользователя. | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w198"></a>[W198](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L30) | Доставка уведомлений по каналам | Внутренний центр уведомлений и отображение уведомления в интерфейсе платформы | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w199"></a>[W199](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L31) | Доставка уведомлений по каналам | фиксация состояния обработки внутреннего уведомления | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w200"></a>[W200](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L45) | Просмотр и обработка уведомлений | Просмотр прочитанных и непрочитанных уведомлений в персональном центре. | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w201"></a>[W201](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L46) | Просмотр и обработка уведомлений | отметка прочитанным | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w202"></a>[W202](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L47) | Просмотр и обработка уведомлений | переход к исходному объекту | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w203"></a>[W203](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L48) | Просмотр и обработка уведомлений | Отображение сведений об уведомлении (источник, время, тип, важность и актуальность). | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w204"></a>[W204](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L69) | Повторная доставка и обработка ошибок | Повторная доставка уведомления при временной ошибке | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |
| <a id="w205"></a>[W205](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/04-rabochee-prostranstvo/06-sistema-uvedomlenii/01-tsentr-uvedomlenii.md#L70) | Повторная доставка и обработка ошибок | регистрация результата, ошибок и повторов в аудите | [FR-17 · AC-17](requirements.md#fr-17-внутренние-уведомления) |

### Глобальный поиск

05. Управление информацией · Поиск и универсальные реестры

| Пункт | Подфункция | Состав работ | Требование и проверка |
|---|---|---|---|
| <a id="w206"></a>[W206](https://github.com/RomanVBoytsun/B2BPlatform/blob/25b328ff397851ad2e3e35ef1acfee9f1bb68770/01-task-statement/05-platform-functionality/05-upravlenie-informatsiei/01-poisk-i-universalnye-reestry/02-globalnyi-poisk.md#L13) | Поиск по метаданным доступных объектов | Базовый поиск организаций и контрагентов по основным идентификационным сведениям в пределах данных, доступных пользователю | [FR-09 · AC-09](requirements.md#fr-09-контрагенты-и-поиск) |

