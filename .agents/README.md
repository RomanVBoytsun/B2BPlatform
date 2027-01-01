# Система миграции

10 ролей и 22 навыка. Это декларативные инструкции, не запущенные автономные процессы. Роли используются как справочные инструкции при реконструкции, без обязательных повторных проходов. Приёмка только по автоматическому CI. Начать с AGENTS.md.

## Роли
- [migration-orchestrator](agents/migration-orchestrator.md) — Управляет очередью, состоянием и контрольными воротами
- [repository-analyst](agents/repository-analyst.md) — Инвентаризирует и классифицирует исходные материалы
- [documentation-architect](agents/documentation-architect.md) — Проектирует новую структуру и нормативные места
- [requirements-guardian](agents/requirements-guardian.md) — Контролирует неизменность функций, требований и этапов
- [architecture-reviewer](agents/architecture-reviewer.md) — Сверяет предметные архитектурные решения
- [technical-specification-editor](agents/technical-specification-editor.md) — Реконструирует содержательные блоки
- [consistency-auditor](agents/consistency-auditor.md) — Выявляет и разрешает доказуемые противоречия и дубли
- [technical-artifact-specialist](agents/technical-artifact-specialist.md) — Переносит все схемы, изображения и контракты
- [migration-verifier](agents/migration-verifier.md) — Фиксирует результат автоматического CI целевого коммита
- [repository-cleaner](agents/repository-cleaner.md) — Очищает источник после подтверждённой приёмки
