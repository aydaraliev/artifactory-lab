# Отчёт по MSE ДЗ_1 и ДЗ_2: JFrog Artifactory

**Репозиторий:** https://github.com/aydaraliev/artifactory-lab
**Стенд:** `releases-docker.jfrog.io/jfrog/artifactory-oss:latest` (Artifactory `7.161.26`) + `postgres:16-alpine`
**Пароли:** во всех скриптах пароль берётся из переменной окружения `ART_PASSWORD`, в git нет ни пароля admin, ни токенов (в `docker-compose.yml` только стандартный пароль БД из шаблона стенда).

- [ДЗ_1: task01-task15](#дз_1-task01-task15)
- [ДЗ_2: pro01-pro10](#дз_2-pro01-pro10)

---

# ДЗ_1: task01-task15

## task01 · Запуск стенда (`docker compose ps`)
```text
NAME                   IMAGE                                                   COMMAND                  SERVICE       CREATED         STATUS                                     PORTS
artifactory            releases-docker.jfrog.io/jfrog/artifactory-oss:latest   "/usr/local/bin/fips…"   artifactory   5 seconds ago   Up Less than a second (health: starting)   0.0.0.0:8081-8082->8081-8082/tcp, [::]:8081-8082->8081-8082/tcp
artifactory-postgres   postgres:16-alpine                                      "docker-entrypoint.s…"   postgres      6 seconds ago   Up 5 seconds (healthy)                     5432/tcp
```

## task02 · Ожидание готовности (healthcheck)
Вывод `curl -i http://localhost:8082/router/api/v1/system/health` (тело отформатировано через `python3 -m json.tool`), все 9 сервисов `HEALTHY`:
```text
HTTP/1.1 200 OK
```
```json
{
    "router": {
        "node_id": "a42e7186f3d9",
        "state": "HEALTHY",
        "message": "OK",
        "required_service_types": [
            "jfrt",
            "jfac",
            "jfmd",
            "jffe",
            "jfob",
            "jfcfg",
            "jfevt",
            "jftpl",
            "jfbus"
        ]
    },
    "services": [
        {
            "service_id": "jfac@01macrt3zjs10w0qskfj8m1p9t",
            "node_id": "a42e7186f3d9",
            "state": "HEALTHY",
            "message": "OK"
        },
        {
            "service_id": "jfbus@01macrszgq3y3g0y9apvcf1gcc",
            "node_id": "a42e7186f3d9",
            "state": "HEALTHY",
            "message": "OK"
        },
        {
            "service_id": "jfcfg@01macrt3zjs10w0qskfj8m1p9t",
            "node_id": "a42e7186f3d9",
            "state": "HEALTHY",
            "message": "OK"
        },
        {
            "service_id": "jfevt@01macrt3zjs10w0qskfj8m1p9t",
            "node_id": "a42e7186f3d9",
            "state": "HEALTHY",
            "message": "OK"
        },
        {
            "service_id": "jffe@01macrt3zjs10w0qskfj8m1p9t",
            "node_id": "a42e7186f3d9",
            "state": "HEALTHY",
            "message": "OK"
        },
        {
            "service_id": "jfmd@01macrt3yxc50bb5y2p9aw7q5y",
            "node_id": "a42e7186f3d9",
            "state": "HEALTHY",
            "message": "OK"
        },
        {
            "service_id": "jfob@01macrszgq3y3g0y9apvcf1gcc",
            "node_id": "a42e7186f3d9",
            "state": "HEALTHY",
            "message": "OK"
        },
        {
            "service_id": "jfrt@01macrt7gvvjrp1qpvrwqm16ng",
            "node_id": "a42e7186f3d9",
            "state": "HEALTHY",
            "message": "OK"
        },
        {
            "service_id": "jftpl@0000",
            "node_id": "a42e7186f3d9",
            "state": "HEALTHY",
            "message": "OK"
        }
    ]
}
```
`curl -o /dev/null -w "%{http_code}\n" http://localhost:8082/ui/` вернул `200`.

## task03 · Вход в интерфейс и смена пароля
Зашёл на `http://localhost:8082` под `admin` / `password`, в мастере первого запуска сменил пароль и попал на главный экран.

![Главный экран Artifactory OSS](screenshots/task03-main-screen.png)

## task04 · Создание репозитория `myapp-local` в UI
Создал локальный репозиторий типа Generic с ключом `myapp-local`.

![Список репозиториев с myapp-local](screenshots/task04-repositories.png)

## task05 · Список репозиториев через API
```json
[ {
  "key" : "example-repo-local",
  "description" : "Example artifactory repository",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/example-repo-local",
  "packageType" : "Generic"
}, {
  "key" : "myapp-local",
  "description" : "",
  "type" : "LOCAL",
  "url" : "http://localhost:8081/artifactory/myapp-local",
  "packageType" : "Generic"
} ]
```

## task06 · Сборка приложения и архива (`tar -tzf myapp-1.0.0.tar.gz`)
```text
-rw-rw-r-- 1 aliev-de aliev-de 211 Dec 21 18:16 myapp-1.0.0.tar.gz
./
./VERSION
./main.py
```

## task07 · Публикация артефакта (`task07-upload/upload.sh`)
```json
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "created" : "2026-12-21T17:16:59.673Z",
  "createdBy" : "admin",
  "downloadUri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "mimeType" : "application/x-gzip",
  "size" : "211",
  "checksums" : {
    "sha1" : "11d8bdbfefb39b36a4391480f0c105e373a93d36",
    "md5" : "4f295bc6401fc8e8d858fad42ab84e6f",
    "sha256" : "f45b1eecc70a108ab51b18865c6f3bb802dd5349c47c910f5c965a9764538ef0"
  },
  "originalChecksums" : {
    "sha256" : "f45b1eecc70a108ab51b18865c6f3bb802dd5349c47c910f5c965a9764538ef0"
  },
  "uri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz"
}
```

## task08 · Артефакт в UI (контрольные суммы)
![Панель файла myapp-1.0.0.tar.gz с контрольными суммами](screenshots/task08-artifact-checksums.png)

SHA-256 в интерфейсе (`f45b1eec...538ef0`) совпадает с суммой из ответа API в task07.

## task09 · Скачивание артефакта (`ls -la`)
```text
-rw-rw-r-- 1 aliev-de aliev-de 211 Dec 21 18:16 myapp-1.0.0.tar.gz
```

## task10 · Проверка целостности (SHA-256)
Локальная сумма и сумма из Storage API совпадают:
```text
f45b1eecc70a108ab51b18865c6f3bb802dd5349c47c910f5c965a9764538ef0  myapp-1.0.0.tar.gz
    "sha256" : "f45b1eecc70a108ab51b18865c6f3bb802dd5349c47c910f5c965a9764538ef0"
```

## task11 · Выпуск версии `1.0.1`
Загрузил `myapp-1.0.1.tar.gz` (`size: 219`, `sha256: ca329453c82726beed4117fca8a8eed6a516ad4b5efba62fdab8720dc67bd968`). Версии `1.0.0` и `1.0.1` лежат рядом.

![Дерево артефактов с версиями 1.0.0 и 1.0.1](screenshots/task11-two-versions.png)

## task12 · Паспорт артефакта через API
```json
{
  "repo" : "myapp-local",
  "path" : "/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "created" : "2026-12-21T17:16:59.673Z",
  "createdBy" : "admin",
  "lastModified" : "2026-12-21T17:16:59.673Z",
  "modifiedBy" : "admin",
  "lastUpdated" : "2026-12-21T17:16:59.706Z",
  "downloadUri" : "http://localhost:8081/artifactory/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz",
  "mimeType" : "application/x-gzip",
  "size" : "211",
  "checksums" : {
    "sha1" : "11d8bdbfefb39b36a4391480f0c105e373a93d36",
    "md5" : "4f295bc6401fc8e8d858fad42ab84e6f",
    "sha256" : "f45b1eecc70a108ab51b18865c6f3bb802dd5349c47c910f5c965a9764538ef0"
  },
  "originalChecksums" : {
    "sha256" : "f45b1eecc70a108ab51b18865c6f3bb802dd5349c47c910f5c965a9764538ef0"
  },
  "uri" : "http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz"
}
```

## task13 · Конвейер bash (`task13-pipe/info.sh`)
Строка конвейера:
```bash
curl -s -u "admin:$PASSWORD" \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz \
  | grep "sha256" | cut -d'"' -f4 | sort -u
```
Вывод:
```text
f45b1eecc70a108ab51b18865c6f3bb802dd5349c47c910f5c965a9764538ef0
```

## task14 · Загрузка с проверкой контрольной суммы (`checked-upload.sh`)
- С верным заголовком `X-Checksum-Sha256` пришёл `HTTP-код: 201`, файл принят.
- С неверной суммой `0000` пришёл `HTTP-код: 409` (`Checksum policy 'LocalRepoChecksumPolicy: CLIENT' rejected the artifact`).
- После отказа на сервере осталась прежняя сумма `ca329453c82726beed4117fca8a8eed6a516ad4b5efba62fdab8720dc67bd968`.

## task15 · Поиск по хранилищу (AQL)
- Первый запрос (`"name": {"$match": "myapp*"}`) нашёл 3 файла (`total: 3`).
- Чтобы оставить только версию `1.0.0`, сделал такой запрос:
```text
items.find({"repo": "myapp-local", "path": {"$match": "myapp/1.0.0*"}})
```
Результат (`total: 1`):
```json
{
  "results" : [ {
    "repo" : "myapp-local",
    "path" : "myapp/1.0.0",
    "name" : "myapp-1.0.0.tar.gz",
    "type" : "file",
    "size" : 211
  } ],
  "range" : { "start_pos" : 0, "end_pos" : 1, "total" : 1 }
}
```

---

# ДЗ_2: pro01-pro10

## pro01 · Retention (`pro01-cleanup/cleanup.sh`)
Скрипт: [pro01-cleanup/cleanup.sh](pro01-cleanup/cleanup.sh) (метод `-X DELETE`, `KEEP=2`).

```text
Найдено версий: 5, оставляем последние 2
Удалено: 1.0.0
Удалено: 1.0.1
Удалено: 1.0.2
--- Проверка оставшихся версий ---
    "uri" : "/1.0.3",
    "uri" : "/1.0.4",
```

**Приём с `$((total - KEEP))`:** `head -n -2` (всё, кроме последних 2 строк) работает только в GNU coreutils, BSD-версия `head` на macOS отрицательное число не принимает. Поэтому скрипт считает версии через `wc -l` и передаёт `head` обычное положительное число `$((total - KEEP))`. После `sort -V` это первые `total - KEEP` строк, то есть самые старые версии, их и удаляем. Работает одинаково в Linux и macOS.

## pro02 · Скрипт публикации (`pro02-publish/publish.sh`)
Скрипт: [pro02-publish/publish.sh](pro02-publish/publish.sh) (`tar -czf "$ART_NAME" -C myapp .`, проверка `HTTP 201`, проверка совпадения `myapp/VERSION` с аргументом `$1`).

```text
$ ./publish.sh 1.1.0
Опубликовано: myapp-local/myapp/1.1.0/myapp-1.1.0.tar.gz (HTTP 201)

$ ART_PASSWORD=wrongpass ./publish.sh 1.1.0
Ошибка публикации: HTTP 401
bad_pw_exit=1
```

## pro03 · Скрипт деплоя (`pro03-deploy/deploy.sh`)
Скрипт: [pro03-deploy/deploy.sh](pro03-deploy/deploy.sh) (`tail -n 1`, `tar -xzf "/tmp/$file" -C deploy`).

Два запуска подряд (до и после публикации `1.1.1`):
```text
Последняя версия: 1.1.0
Развёрнута версия: 1.1.0
Опубликовано: myapp-local/myapp/1.1.1/myapp-1.1.1.tar.gz (HTTP 201)
Последняя версия: 1.1.1
Развёрнута версия: 1.1.1
```

## pro04 · Права доступа (UI)
В UI создал пользователя `developer` (`dev@example.com`) и разрешение `myapp-dev` на репозиторий `myapp-local` с правами Read и Deploy/Cache, без Delete/Overwrite.

- Загрузка от `developer` (`PUT myapp-local/developer-test/test.txt`): `HTTP-код: 201`
- Удаление от `developer` (`DELETE myapp-local/developer-test/test.txt`): `HTTP-код: 403` (`Not enough permissions to delete/overwrite all artifacts`)
- Уборка от `admin`: `HTTP-код: 204`

**Почему CI-пользователю не дают удалять:** CI должен только публиковать новые версии, больше ему ничего не нужно. Если запретить удаление и перезапись, уже выпущенные версии нельзя случайно стереть скриптом очистки. Если токен CI утечёт, с ним тоже не получится удалить или подменить старые пакеты.

## pro05 · Секреты вне кода
Изменённая строка в `pro02-publish/publish.sh` (в остальных скриптах такая же):
```bash
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
```
- Запуск без переменной `ART_PASSWORD`:
```text
./publish.sh: line 7: ART_PASSWORD: Задайте переменную ART_PASSWORD
no_env_exit=1
```
- С `export ART_PASSWORD=...` скрипт отработал: `Опубликовано: myapp-local/myapp/1.2.0/myapp-1.2.0.tar.gz (HTTP 201)`.
- Проверил `~/.netrc` (`chmod 600`): `curl -n http://localhost:8081/artifactory/api/repositories` вернул список репозиториев с кодом `200`. Временный `~/.netrc` после проверки удалил.

```text
$ curl -n -s -o /dev/null -w "HTTP %{http_code}\n" http://localhost:8081/artifactory/api/repositories
HTTP 200
$ curl -n -s http://localhost:8081/artifactory/api/repositories | grep -c "\"key\""
6
```

**Что выбрать для CI-сервера:** переменные окружения из хранилища секретов (например, GitHub Secrets). Секрет попадает только в нужный шаг, в логах он скрыт, и на диске ничего не остаётся. А файл `~/.netrc` может остаться на общем раннере или попасть в бэкап.

## pro06 · Remote-репозиторий (`maven-central`) и кэш
Создал Maven remote-репозиторий `maven-central` для `https://repo1.maven.org/maven2`.

| Запрос (`junit-4.13.2.jar`, 384 581 байт) | HTTP | Время (`real`) |
| --- | --- | --- |
| 1-й запрос (кэш пустой, файл берётся из `repo1.maven.org`) | 200 | `0.297 s` |
| 2-й запрос (файл уже в кэше Artifactory) | 200 | `0.009 s` (примерно в 33 раза быстрее) |

![Кэш junit-4.13.2.jar в maven-central-cache](screenshots/pro06-maven-cache.png)

**Чем remote отличается от local:** в `local` мы сами кладём свои артефакты, и они хранятся только там. `remote` просто проксирует внешний реестр (`repo1.maven.org`) и кэширует то, что у него запросили. Руками в него ничего не загружают, файлы сами появляются в `maven-central-cache` после первого запроса.

## pro07 · Virtual-репозиторий (`myapp-all`)
Создал Maven virtual-репозиторий `myapp-all` и добавил в него `maven-central`.
- Запрос `curl -s -u "admin:$ART_PASSWORD" -o /dev/null -w "%{http_code}\n" http://localhost:8081/artifactory/myapp-all/junit/junit/4.13.2/junit-4.13.2.jar` вернул `200`.

**Вопрос из шага 3 (порядок поиска):** если один и тот же путь есть в нескольких репозиториях, virtual отдаёт первый найденный, то есть смотрит сверху вниз. Если `remote` стоит выше `local`, кто-то может выложить во внешний реестр пакет с таким же именем, как у нашего внутреннего, но с версией побольше, и он подтянется вместо нашего. Это называется dependency confusion. Чтобы так не вышло, `local` ставят первым, а для `remote` настраивают include/exclude.

## pro08 · Promotion (`myapp-dev-local` → `myapp-prod-local`)
Версию `1.2.0` собрал один раз, загрузил в `myapp-dev-local`, скачал оттуда и без пересборки загрузил в `myapp-prod-local`.

```text
SHA-256 local promo.tar.gz : da8d94565dd945ed98bafe54b2f6aaf59de97268609051d019861579dc382b86
SHA-256 myapp-dev-local    : da8d94565dd945ed98bafe54b2f6aaf59de97268609051d019861579dc382b86
SHA-256 myapp-prod-local   : da8d94565dd945ed98bafe54b2f6aaf59de97268609051d019861579dc382b86
```

**Что плохого в схеме "для прода пересоберём заново":** новая сборка может отличаться от той, которую уже проверили. Между сборками могут обновиться зависимости или базовый образ, либо в сборку попадёт другой коммит. Тогда в прод уедет то, что никто не тестировал, и потом сложно понять, откуда баг. Поэтому в прод переносят готовый артефакт, а не собирают его заново.

## pro09 · Мини-CI/CD (`pro09-pipeline/pipeline.sh`)
Скрипт: [pro09-pipeline/pipeline.sh](pro09-pipeline/pipeline.sh).

```text
$ ./pipeline.sh 1.3.0
=== Этап 1: публикация 1.3.0 ===
Опубликовано: myapp-local/myapp/1.3.0/myapp-1.3.0.tar.gz (HTTP 201)
=== Этап 2: деплой ===
Последняя версия: 1.3.0
Развёрнута версия: 1.3.0
=== Этап 3: проверка ===
OK: в продуктиве версия 1.3.0

$ ./pipeline.sh 9.9.9
=== Этап 1: публикация 9.9.9 ===
Ошибка: версия в myapp/VERSION (1.3.0) не совпадает с запрошенной (9.9.9)
bad_ver_exit=1
```

## pro10 · GitHub Actions (`pro10-ci/publish.yml`)
Файл лежит в [pro10-ci/publish.yml](pro10-ci/publish.yml). В `.github/workflows/` я его не клал, потому что без внешнего Artifactory он бы падал на каждом пуше:
```yaml
      - name: Упаковать артефакт
        run: tar -czf myapp-${{ github.run_number }}.tar.gz -C myapp .

      - name: Опубликовать в Artifactory
        run: |
          CODE=$(curl -s -o /dev/null -w "%{http_code}" \
            -u "${{ secrets.ART_USER }}:${{ secrets.ART_PASSWORD }}" \
            -T myapp-${{ github.run_number }}.tar.gz \
            "${{ secrets.ART_URL }}/myapp-local/myapp/${{ github.run_number }}/myapp-${{ github.run_number }}.tar.gz")
          if [ "$CODE" != "201" ]; then
            echo "Публикация не удалась: HTTP $CODE"
            exit 1
          fi
          echo "Опубликовано, код $CODE"
```

**Чем CI отличается от запуска `publish.sh` на ноутбуке:** CI каждый раз стартует на чистой машине (`ubuntu-latest`), поэтому не бывает "у меня локально работало" из-за других версий утилит или лишних файлов. Он сам запускается на каждый push, в нём остаётся история запусков, а пароль берётся из `Secrets` и не лежит на ноутбуках разработчиков.
