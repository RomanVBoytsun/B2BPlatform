# Frontend

## Технологии

| Компонент | Версия |
|---|---:|
| Node.js | 26.15.1 LTS |
| npm | 11.21.3 |
| React / React DOM | 19.3.1 |
| TypeScript | 7.0.2 |
| Ant Design | 6.7.4 |
| @ant-design/icons | 6.3.4 |
| Vite | 8.4.4 |
| @vitejs/plugin-react | 6.3.1 |
| React Router | 8.5.5 |
| keycloak-js | 26.2.5 |

## Сборка и публикация

Vite формирует статические ресурсы frontend. В целевой среде их обслуживает Caddy; отдельный Node.js runtime/server для production не требуется.

Официальный Docker tag Node.js 26.15.1 отсутствует. Для сборки создаётся собственный multi-arch build image на закреплённом digest Debian Bookworm Slim. Node.js устанавливается из официального подписанного архива с проверкой подписи SHASUMS и SHA-256. Для образа фиксируются digest, SBOM и результаты Trivy.

Зависимости фиксируются package-lock.json. Установка выполняется через npm ci.

## Маршрутизация и идентификация

React Router используется в SPA-режиме. React Router 8 — ESM-only; DOM API импортируются из react-router и react-router/dom. Пакет react-router-dom не используется.

keycloak-js 26.2.5 обеспечивает Authorization Code + PKCE S256. Адаптер требует secure context: HTTPS или localhost. Асинхронные операции входа, выхода и обновления сессии должны ожидаться как Promise.

