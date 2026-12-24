# Frontend

[← Назад к технологическому стеку](README.md)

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


## TypeScript и типы React

- Основной компилятор — TypeScript 7.0.2. TypeScript 6.0.3 является условным fallback и используется только при воспроизводимой несовместимости основного компилятора, подтверждённой T12; автоматическое переключение не допускается.
- Для React / React DOM 19.3.1 используются закреплённые `@types/react@19.3.4` и `@types/react-dom@19.3.0`. Версии согласованы с опубликованными пакетами типов и проверяются совместно через `npm ci --strict-peer-deps`, `npx tsc --noEmit` и production build.
- Все версии фиксируются в `package.json` и `package-lock.json`; диапазоны и lock-файл проверяются T12/T26. До появления frontend manifest это утверждённая версия baseline, а не результат выполненной сборки.

## Сверка публикаций npm (24.12.2026)

| Пакет | Baseline | Результат |
|---|---|---|
| [react](https://www.npmjs.com/package/react) | 19.3.1 | Опубликован |
| [@types/react](https://www.npmjs.com/package/@types/react?activeTab=versions) | 19.3.4 | Опубликован; имеется тег ts7.0 |
| [antd](https://www.npmjs.com/package/antd) | 6.7.4 | Опубликован |
| [react-router](https://www.npmjs.com/package/react-router?activeTab=versions) | 8.5.5 | Опубликован |
| [keycloak-js](https://www.npmjs.com/org/keycloak) | 26.2.5 | Опубликован |
| [vite](https://www.npmjs.com/package/vite?activeTab=versions) | 8.4.4 | Обнаружен более новый выпуск 8.4.5; кандидат на проверку по ADR-139, baseline не изменён |
| [react-dom](https://www.npmjs.com/package/react-dom?activeTab=versions) | 19.3.1 | Опубликован |
| [@types/react-dom](https://www.npmjs.com/package/@types/react-dom?activeTab=versions) | 19.3.0 | Опубликован; тег ts7.0 |
| [@ant-design/icons](https://www.npmjs.com/package/@ant-design/icons) | 6.3.4 | Опубликован |
| [@vitejs/plugin-react](https://www.npmjs.com/package/@vitejs/plugin-react?activeTab=versions) | 6.3.1 | Опубликован; доступен 6.4.0, кандидат на совместную проверку с Vite |

TypeScript 7.0.2 и резервный 6.0.3, точные диапазоны engines/peerDependencies и содержание новых выпусков требуют отдельной сверки. Публикация пакета не подтверждает совместимость полного графа. T12/T26 остаются невыполненными; обновление Vite требует проверки совместимости и изменений выпуска.

## Анализ кандидатов на обновление

- [plugin-react 6.4.0](https://github.com/vitejs/vite-plugin-react/releases): экспериментальное SSR-преобразование React Compiler и расширение диапазона oxc-transform-react. Для согласованного SPA обязательная необходимость не установлена.
- [Официальный шаблон Vite React/TypeScript](https://github.com/vitejs/vite/blob/main/packages/create-vite/template-react-ts/package.json) на дату сверки содержит Vite ^8.4.5, plugin-react ^6.3.1, React/React DOM ^19.3.1 и TypeScript ~7.1.2. Обновление Vite не требует автоматически обновлять плагин. TypeScript 7.1.2 — дополнительный кандидат, не изменение baseline.
- Проверять кандидатов раздельно относительно baseline, затем выбранную комбинацию по T12/T26. Не включать экспериментальный SSR или React Compiler без отдельной необходимости.
- Выпуски TypeScript 7.0.2, 6.0.3 и 7.1.2 подтверждены [официальным журналом Microsoft](https://github.com/microsoft/TypeScript/releases). Метаданные npm engines/peerDependencies и фактическая установка остаются непроверенными.

## Последовательность проверки совместимости

```mermaid
sequenceDiagram
    participant D as Разработчик / CI
    participant N as npm registry
    participant B as Build container
    participant T as T12 / T26
    D->>N: Получить метаданные закреплённых версий
    N-->>D: engines, peerDependencies, integrity
    D->>B: Передать manifest и lock-файл кандидата
    B->>B: npm ci --strict-peer-deps
    B->>B: tsc --noEmit и production build
    B-->>T: Результаты сборки и проверок
    alt Все проверки успешны
        T-->>D: Кандидат к согласованию по ADR-139
    else Ошибка совместимости
        T-->>D: Сохранить baseline и зарегистрировать дефект
    end
```

Схема описывает план проверки, а не выполненное испытание. Для TypeScript 7 отдельно проверяются нативные бинарные зависимости на целевых архитектурах и инструменты, использующие API компилятора. Fallback допускается только по ранее согласованному условию T12.
