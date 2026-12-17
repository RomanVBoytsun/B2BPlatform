# Frontend: среда сборки и библиотеки

## Вывод

Выбранный frontend-набор предварительно совместим по опубликованным требованиям пакетов. Для новой SPA на React рекомендуется сохранить React 19.3.1, TypeScript 7.0.2, Ant Design 6.7.4, Vite 8.4.4, @vitejs/plugin-react 6.3.1, React Router 8.5.5 и keycloak-js 26.2.5. Фактическая установка, type-check, production build и браузерные проверки остаются обязательными.

## Node.js и npm: актуализация patch

На 17.12.2026 Node.js 26.15.1 — актуальный LTS patch; он опубликован 17.12.2026 и поставляется с npm 11.21.3. Он заменяет прежнюю фиксацию Node.js 26.15.0.

Проверка Docker Hub подтверждает: официальный multi-arch tag `node:26.15.1-bookworm-slim` отсутствует; опубликованный `node:26.15-bookworm-slim` фактически содержит Node 26.15.0. Чтобы не смешивать patch versions, выбирается собственный frontend build image: закреплённый digest официального `debian:bookworm-slim`, установка Node.js 26.15.1 из официального Linux tarball, проверка подписи `SHASUMS256.txt.asc` и SHA-256 архива, установка npm 11.21.3, затем фиксация digest собственного образа. Node archive публикует подписанные SHASUMS и Linux AMD64/ARM64 binaries. Это воспроизводимее, чем собирать приложение на Node 26.15.0, но требует собственного Dockerfile и отдельного SBOM/scan. До создания и проверки этого образа frontend build image остаётся открытым условием.

Node.js 26.15.1 удовлетворяет требованиям Vite 8 (`^20.19.0 || >=22.12.0`) и React Router 8 (Node >=22.22.0). npm 11.21.3 входит в дистрибутив Node 26.15.1. npm распространяется по Artistic License 2.0; это бесплатная open-source лицензия, её нужно учитывать в составе инструментов.

## React, Vite и плагин

- React и React DOM 19.3.1 — стабильный выпуск 19.3.1 от 14.10.2026.
- Vite 8.4.4 — стабильный patch ветки 8.4; Vite 8 использует Rolldown для production bundling и требует Node 20.19+ либо 22.12+.
- @vitejs/plugin-react 6.3.1 — официальный React plugin для Vite; его peer dependency диапазоны должны быть подтверждены `npm ci --strict-peer-deps` в lock-файле проекта.
- Сочетание Vite 8.4.4 + plugin-react 6.3.1 + React 19.3.1 удовлетворяет опубликованным диапазонам совместимости, но ещё не проходило сборку проекта.

## React Router 8

React Router 8.5.5 требует Node 22.22.0+, React/React DOM 19.2.7+ и Vite 7+. Выбранные Node 26.15.1, React 19.3.1 и Vite 8.4.4 удовлетворяют минимальным требованиям.

React Router 8 опубликован как ESM-only. Пакет `react-router-dom` удалён: DOM API импортируются из `react-router` и `react-router/dom`. Это необходимо учитывать в шаблонах и обучающих материалах команды. Для выбранной SPA не требуется вводить серверный framework только ради маршрутизации; использовать клиентский SPA mode и проверить итоговую конфигурацию.

## TypeScript 7

TypeScript 7.0.2 — стабильный релиз native Go implementation. Это новая архитектура компилятора, а не обычный patch TypeScript 6: старый Compiler API не предоставляется в прежнем виде. Поэтому нельзя автоматически включать инструменты, которые зависят от старого TypeScript Compiler API, без проверки совместимости. В текущем наборе нет обязательных `ts-node`, `ts-jest` или `typescript-eslint`; Vite 8 использует Rolldown/OXC pipeline и не требует TypeScript Compiler API для транспиляции.

Ant Design 6.7.4 объявляет peer dependencies React и React DOM >=18.0.0; React 19.3.1 удовлетворяет этому диапазону. Ant Design v6 — актуальная основная ветка; поддержка v5 завершает обычное обслуживание в конце 2026 года. `@ant-design/icons` 6.3.4 соответствует линии Ant Design 6.

TypeScript 7.0.2 остаётся основным кандидатом, 6.0.3 не является параллельно поддерживаемой второй версией: использовать fallback только при конкретной подтверждённой несовместимости. Проверить `tsc --noEmit`, типы React 19.3.4/React DOM 19.3.0 и редакторский language service в VS Code.

## Keycloak JS

Keycloak JS 26.2.5 — актуальный стабильный npm adapter, опубликованный отдельно от сервера Keycloak 26.8.3. Проект adapter заявляет обратную совместимость с активно поддерживаемыми версиями сервера; скачивание официальной страницы Keycloak также показывает server 26.8.3 и JS adapter 26.2.5.

Важные особенности:
- PKCE S256 включён по умолчанию;
- `login()`, `createLoginUrl()` и `createRegisterUrl()` асинхронные — их Promise нужно ожидать;
- требуется secure context: HTTPS, `localhost` или `.localhost`; произвольный HTTP host/IP не подходит;
- пакет использует `exports` в package.json и должен импортироваться как ES module; для TypeScript проверить `moduleResolution: Bundler`.

В проекте PKCE S256 задавать явно, несмотря на default, чтобы security intent был очевиден. Совместимость конкретных login/refresh/logout/issuer/redirect flows с Keycloak 26.8.3 подтверждается только T11.

## Лицензии прямых frontend-компонентов

Проверка метаданных опубликованных npm-пакетов:

| Пакет | Версия | Лицензия |
|---|---:|---|
| node | 26.15.1 | MIT |
| npm | 11.21.3 | Artistic-2.0 |
| react / react-dom | 19.3.1 | MIT |
| typescript | 7.0.2 | Apache-2.0 |
| antd | 6.7.4 | MIT |
| @ant-design/icons | 6.3.4 | MIT |
| vite | 8.4.4 | MIT |
| @vitejs/plugin-react | 6.3.1 | MIT |
| react-router | 8.5.5 | MIT |
| keycloak-js | 26.2.5 | Apache-2.0 |

Это лицензии прямых пакетов, не транзитивное заключение. Полный аудит возможен только по `package-lock.json`, установленному `node_modules` и итоговому образу; обязательны Trivy license scan и ручная проверка `UNKNOWN`/ограничительных лицензий.

## Итоговая матрица

| Компонент | Кандидат | Статус |
|---|---:|---|
| Node.js | 26.15.1 LTS | Последний patch; требуется собственный проверяемый build image на Debian Bookworm Slim, поскольку официальный Docker tag 26.15.1 отсутствует |
| npm | 11.21.3 | Входит в Node 26.15.1; лицензия Artistic-2.0 |
| React / React DOM | 19.3.1 | Совместимость peer ranges подтверждена |
| TypeScript | 7.0.2 | Основной кандидат; проверить VS Code language service и типизацию |
| Ant Design / icons | 6.7.4 / 6.3.4 | React 19 удовлетворяет peer range; визуальные и accessibility проверки нужны |
| Vite / plugin-react | 8.4.4 / 6.3.1 | Диапазоны Node/Vite совместимы; нужен production build |
| React Router | 8.5.5 | Минимальные Node/React/Vite требования выполнены; учесть ESM-only и удаление react-router-dom |
| keycloak-js | 26.2.5 | Совместимая поддерживаемая линия; OIDC flows не испытаны |

## Статус и проверки

Frontend набор не требует отдельного Node server в целевой среде: Vite используется на этапе разработки/сборки, а production build — статические ресурсы, обслуживаемые Caddy. Node build environment не входит в runtime образ приложения.

T12 должен проверить `npm ci --strict-peer-deps`, `tsc --noEmit`, production build, ESM imports, React Router API, Ant Design и Keycloak JS. T16 должен проверить multi-arch Node build image и digest. T11 проверяет OIDC на HTTPS. До этих испытаний frontend stack остаётся предварительно выбранным.

## Официальные источники

- https://nodejs.org/en/blog/release/v26.15.1
- https://nodejs.org/en/download/archive/v26.15.1
- https://hub.docker.com/_/node/tags
- https://hub.docker.com/layers/library/node/bookworm-slim/
- https://react.dev/blog
- https://github.com/react/react/releases
- https://www.typescriptlang.org/docs/
- https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/
- https://vite.dev/guide/
- https://github.com/vitejs/vite/releases
- https://www.npmjs.com/package/@vitejs/plugin-react
- https://reactrouter.com/changelog
- https://www.npmjs.com/package/antd
- https://github.com/ant-design/ant-design/releases
- https://www.keycloak.org/downloads
- https://www.keycloak.org/docs/26.2.5/release_notes/index.html
- https://www.keycloak.org/docs/26.8.3/upgrading/
- https://github.com/keycloak/keycloak-js/releases
