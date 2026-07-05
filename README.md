# OpenTTD GFX Builder

GitHub: [xenon007/openttd-grx-builder](https://github.com/xenon007/openttd-grx-builder)

Docker Hub: [einherji/openttd-grx-builder](https://hub.docker.com/r/einherji/openttd-grx-builder)

Это универсальная обвязка для сборки OpenTTD-плагинов и графических пакетов в контейнере.

## Что делает проект

- клонирует исходный репозиторий из `SRC_REPO`;
- запускает `make` внутри контейнера;
- складывает артефакты в примонтированную папку `dist`;
- пишет полный лог сборки в `dist/build.log`;
- публикует контейнер как `docker.io/einherji/openttd-grx-builder:latest` и версионный тег `docker.io/einherji/openttd-grx-builder:1.0.0-136` и далее по нарастающей.

## Как запускать сборку

1. Скопируй `.env.example` в `.env`.
2. Укажи `SRC_REPO`.
3. Запусти:

```bash
docker compose up --build
```

Пример `.env`:

```env
SRC_REPO=https://github.com/yourname/your-plugin.git
```

## Quick Start

```bash
cp .env.example .env
docker compose up --build
```

Чеклист публикации: [`PUBLISH.md`](/P:/projects/openttd/firs-ru/PUBLISH.md)

## Как запускать release

Для релиза используй wrapper `task`:

```bash
./task release "Release description in markdown"
```

Он сделает:
- push в `main`;
- GitHub release с описанием из второго аргумента;
- build/push Docker image с тегами `latest` и версионным тегом;
- bump `.version-build` на `+1` для следующего релиза и закоммитит этот bump в `main`.

Для быстрого просмотра без публикации:

```bash
make release-dry-run RELEASE_DESC="Draft release notes"
```

Для длинного описания лучше использовать файл:

```bash
./task release-file RELEASE.md
```

В этом режиме release body берется из `RELEASE.md`.

Если нужно сначала закоммитить изменения:

```bash
./task commit "Commit message"
```

## Цели `make`

Можно передавать цели через `command` в `compose.yaml`.

Примеры:

```yaml
services:
  plugin-build:
    command: ["bundle_tar"]
```

Это запустит `make bundle_tar`.

```yaml
services:
  plugin-build:
    command: ["tar", "bundle_tar"]
```

Это запустит `make tar bundle_tar`.

## Полезные ссылки

- GitHub: [xenon007/openttd-grx-builder](https://github.com/xenon007/openttd-grx-builder)
- Docker Hub: [einherji/openttd-grx-builder](https://hub.docker.com/r/einherji/openttd-grx-builder)

## Что попадёт в `dist`

- `build.log`
- итоговые архивы и md5-файлы, которые создаст `make`
- содержимое `generated/`, если оно есть и нужно для дальнейшей проверки
