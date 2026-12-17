# Frontend

Состав frontend-технологий и закреплённые версии приведены в [каталоге технологического стека](README.md).

## Сборка и публикация

- Пакетный менеджер использует lock-файл; установка зависимостей выполняется через npm ci.
- Vite формирует статические ресурсы frontend.
- В целевой среде статические ресурсы обслуживает Caddy; отдельный Node.js runtime/server для production не требуется.
- Для воспроизводимой сборки используется собственный multi-arch build image на закреплённом digest Debian Bookworm Slim. Node.js устанавливается из официального подписанного архива с проверкой подписи и SHA-256. Для образа фиксируются digest, SBOM и результаты Trivy.

## Маршрутизация и идентификация

- React Router используется в SPA-режиме. React Router 8 — ESM-only; DOM API импортируются из react-router и react-router/dom. Пакет react-router-dom не используется.
- keycloak-js обеспечивает Authorization Code + PKCE S256.
- Адаптер требует secure context: HTTPS или localhost.
- Асинхронные операции входа, выхода и обновления сессии должны ожидаться как Promise.
