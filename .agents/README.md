# Система ролей и навыков

8 ролей и 20 навыков. Это декларативные инструкции, не запущенные автономные процессы. Роли применяются при сопровождении проекта по необходимости; результат автоматических проверок подтверждается CI. Начать с [AGENTS.md](../AGENTS.md).

## Роли
- [repository-analyst](agents/repository-analyst.md) — Инвентаризирует и классифицирует материалы текущего репозитория
- [documentation-architect](agents/documentation-architect.md) — Поддерживает согласованную структуру и нормативные места
- [requirements-guardian](agents/requirements-guardian.md) — Контролирует неизменность функций, требований и этапов
- [architecture-reviewer](agents/architecture-reviewer.md) — Сверяет предметные архитектурные решения
- [technical-specification-editor](agents/technical-specification-editor.md) — Сопровождает содержательные разделы технического задания
- [consistency-auditor](agents/consistency-auditor.md) — Выявляет и разрешает доказуемые противоречия и дубли
- [technical-artifact-specialist](agents/technical-artifact-specialist.md) — Проверяет схемы, изображения и технические контракты
- [ci-verifier](agents/ci-verifier.md) — Подтверждает результат автоматического CI текущего коммита
