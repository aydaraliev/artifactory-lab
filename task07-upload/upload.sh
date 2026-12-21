#!/usr/bin/env bash
# upload.sh — публикация готового архива в Artifactory
# Пароль берётся из переменной окружения ART_PASSWORD (см. pro05-secrets)
set -euo pipefail
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
VERSION="1.0.0"

curl -u "admin:$PASSWORD" -T "myapp-$VERSION.tar.gz" \
  "http://localhost:8081/artifactory/myapp-local/myapp/$VERSION/myapp-$VERSION.tar.gz"
