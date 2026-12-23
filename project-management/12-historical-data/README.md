# Исторические данные

Здесь хранятся исторические документы проекта для последующего содержательного анализа. Они не заменяют действующие согласованные документы и не меняют этапность, функциональные требования, архитектуру или статус работ.

Материалы сгруппированы по целевым разделам документации, в которых после анализа и согласования могут быть закреплены результаты. Ссылки ведут на исторические материалы, а не на действующие требования. Один материал может относиться к нескольким разделам; повторная ссылка не означает копирование файла. Материалы будущих этапов продукта не расширяют состав прототипа.

## 02. Функциональные требования — будущие этапы продукта

- [Историческая детализация функций ядра](core-functional-detail-for-future-stages.md) — дополнительные бизнес-правила и варианты будущей функциональности, требующие отдельного согласования.
- [Отраслевые договорные модели](industry-contracts-and-bpm/README.md) — договорные паспорта, общие хозяйственные возможности и матрицы применимости.
- [Расширенная функциональная модель BPM](industry-contracts-and-bpm/bpm-platform.md) — кандидат для будущего развития.
- [Исторические предметные вопросы и риски](remaining-domain-and-risk-questions.md) — нерешённые предметные правила отраслевой деятельности и организаций.

## 03. Архитектура системы

- [Альтернативная архитектура: три модульных приложения и доменные границы](alternative-three-modular-applications.md) — анализ альтернативных границ приложений.
- [Отраслевые договоры, исполнение, SLA, приёмка и BPM](industry-contracts-and-bpm/README.md) — доменные контексты, агрегаты, события, инварианты и сервисные границы.
- [Предметные DDD-модели железнодорожной деятельности](industry-contracts-and-bpm/railway-domain-candidates.md).
- [Безопасный перенос, переключение и восстановление БД](database-migration-and-recovery/README.md) — проверка применимости механизмов к Б3.
- [Модель угроз, компрометация и аварийное восстановление](security-threats-and-recovery/README.md).
- [Технологическое доверие и защищённый аудит](technology-enablement-and-protected-audit/README.md) — корень доверия, секреты, ключи, служебные идентичности и независимый аудит.
- [Исторические предметные вопросы и риски](remaining-domain-and-risk-questions.md) — владение фактами, источники, согласованность, история организаций и безопасность восстановления.
- [Историческая детализация функций ядра](core-functional-detail-for-future-stages.md) — идентичность, доступ, версии модулей и конфигурации.
- [Алгоритм выдачи из нескольких источников](multi-source-pagination-candidate.md).
- [Профиль адаптеров внешних интеграций](external-integration-adapter-candidate.md).

## 04. Технологический стек

- [Технологическое доверие, защищённое хранение и промышленный мониторинг](technology-enablement-and-protected-audit/README.md) — кандидаты технологий и критерии выбора.
- [Объектное хранение](technology-enablement-and-protected-audit/object-storage-selection.md).
- [Промышленный мониторинг и наблюдаемость](technology-enablement-and-protected-audit/production-observability.md).

## 05. Модель развёртывания

- [Безопасный перенос, переключение и восстановление БД](database-migration-and-recovery/README.md) — инфраструктурные процедуры миграции и восстановления.
- [Промышленное развёртывание, доверенный выпуск и жизненный цикл архивов](production-deployment-and-archive/README.md) — топология, HA/DR, сетевые карты и инфраструктурная готовность.
- [Доверенное развёртывание](production-deployment-and-archive/trusted-deployment.md).
- [Промышленный мониторинг и наблюдаемость](technology-enablement-and-protected-audit/production-observability.md).

## 06. Техническое задание

- [Историческая детализация функций ядра](core-functional-detail-for-future-stages.md) — параметры, форматы, алгоритмы и контракты.
- [Исторические предметные вопросы и риски](remaining-domain-and-risk-questions.md) — детализация правил, периодичности проверок, защиты данных и восстановления доступа.
- [Алгоритм выдачи из нескольких источников](multi-source-pagination-candidate.md).
- [Профиль адаптеров внешних интеграций](external-integration-adapter-candidate.md).
- [Безопасный перенос, переключение и восстановление БД](database-migration-and-recovery/README.md) — технические контракты и процедуры.
- [Архив, восстановление и контролируемое уничтожение данных](production-deployment-and-archive/archive-and-controlled-destruction.md).
- [Отраслевые договоры, исполнение, SLA, приёмка и BPM](industry-contracts-and-bpm/README.md) — будущие прикладные спецификации.

## 07. Методика тестирования и приёмки

- [Профильные UC и отраслевые испытания](industry-contracts-and-bpm/verification-scenarios/README.md).
- [Проверки переноса БД и fencing](database-migration-and-recovery/verification-scenarios/README.md).
- [Модель угроз, компрометация и аварийное восстановление](security-threats-and-recovery/README.md) — сценарии проверок безопасности.
- [PoC защищённого аудита](technology-enablement-and-protected-audit/validation/poc-audit-worm.md).
- [PoC служебных идентичностей](technology-enablement-and-protected-audit/validation/poc-workload-identity.md).
- [PoC PostgreSQL HA](production-deployment-and-archive/ha/poc-postgresql-ha.md).
- [Проверки готовности среды и доказательства](production-deployment-and-archive/readiness-and-gates.md).
- [Исторические предметные вопросы и риски](remaining-domain-and-risk-questions.md) — конкурентные операции и ошибочная массовая блокировка.
- [Алгоритм выдачи из нескольких источников](multi-source-pagination-candidate.md) — проверки пагинации и отказов.

## 08. Разработка и развёртывание

- [Доверенное развёртывание](production-deployment-and-archive/trusted-deployment.md) — кандидаты процедур выпуска и развёртывания.

## 09. Тестирование и приёмка

Исторические сценарии и PoC отнесены к разделу 07. Они не являются результатами испытаний актуальной редакции.

## 10. Дорожная карта перехода к продуктиву

- [Промышленная инфраструктура и контролируемый переход](production-deployment-and-archive/production-transition.md).
- [Промышленное развёртывание, доверенный выпуск и жизненный цикл архивов](production-deployment-and-archive/README.md).
- [Технологическое доверие, защищённое хранение и промышленный мониторинг](technology-enablement-and-protected-audit/README.md).
- [Исторические предметные вопросы и риски](remaining-domain-and-risk-questions.md) — юридическая проверка обработки персональных данных до применимого допуска.

## Управление проектом

- [Исторические предметные вопросы и риски](remaining-domain-and-risk-questions.md) — кандидаты для реестров открытых вопросов и рисков.
- [Исторические решения по переносу БД](database-migration-and-recovery/historical-decisions.md) — кандидаты для анализа, не действующие ADR.
- [Историческая детализация функций ядра](core-functional-detail-for-future-stages.md) — материалы для последующих этапов.

Для раздела 01 самостоятельные материалы в данном указателе не выделены: утверждённая постановка задачи сохраняется без изменений. Группировка не является разрешением на изменение разделов 01 и 02.

[К управлению проектом](../README.md)
