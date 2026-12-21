#!/usr/bin/env bash
# publish.sh — упаковка и публикация артефакта с проверкой результата
# Использование: ./publish.sh <версия>
set -euo pipefail

VERSION="${1:?Использование: ./publish.sh <версия>}"
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"
ART_NAME="myapp-$VERSION.tar.gz"

if [[ ! -d myapp ]]; then
  echo "Ошибка: каталог myapp/ не найден" >&2
  exit 1
fi

ACTUAL_VERSION="$(tr -d '[:space:]' < myapp/VERSION)"
if [[ "$ACTUAL_VERSION" != "$VERSION" ]]; then
  echo "Ошибка: версия в myapp/VERSION ($ACTUAL_VERSION) не совпадает с запрошенной ($VERSION)" >&2
  exit 1
fi

# 1. Упаковываем каталог myapp в архив $ART_NAME
tar -czf "$ART_NAME" -C myapp .

# 2. Загружаем и запоминаем HTTP-код ответа
CODE=$(curl -s -u "admin:$PASSWORD" -o /dev/null -w "%{http_code}" \
  -T "$ART_NAME" \
  "$ART_URL/$REPO/myapp/$VERSION/$ART_NAME")

# 3. Проверяем код успешной загрузки (201 Created)
if [[ "$CODE" == "201" ]]; then
  echo "Опубликовано: $REPO/myapp/$VERSION/$ART_NAME (HTTP $CODE)"
else
  echo "Ошибка публикации: HTTP $CODE" >&2
  exit 1
fi
