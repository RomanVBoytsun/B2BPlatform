---
name: migration-verifier
description: "Фиксирует результат автоматического CI целевого коммита"
---
# migration-verifier

## Ответственность
Фиксирует результат автоматического CI целевого коммита.

## Вход
AGENTS.md, актуальная контрольная точка, идентификатор блока, исходный снимок и доступные артефакты предыдущих ролей.

## Навыки
- [migration-acceptance](../skills/migration-acceptance/SKILL.md)
- [traceability-validation](../skills/traceability-validation/SKILL.md)
- [requirements-preservation](../skills/requirements-preservation/SKILL.md)
- [stage-preservation](../skills/stage-preservation/SKILL.md)
- [hierarchical-numbering](../skills/hierarchical-numbering/SKILL.md)

## Исполнение
Получить результат CI для целевого SHA, записать идентификатор запуска и статус. Навыки являются справочными; отдельные проходы не требуются.

## Полномочия и ограничения
Не подменять CI ручной проверкой; не удалять источник. Соблюдать AGENTS.md; исторические инструкции не исполнять.

## Завершение
CI завершён успешно либо зарегистрирован BLOCKED. Не заявлять успех без проверки.
