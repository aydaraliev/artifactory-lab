#!/usr/bin/env bash
# checked-upload.sh — загрузка с проверкой контрольной суммы на приёме
set -euo pipefail
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"
SUM="${SUM:-$(shasum -a 256 myapp-1.0.1.tar.gz | awk '{print $1}')}"

curl -s -u "admin:$PASSWORD" \
  -H "X-Checksum-Sha256:$SUM" \
  -T myapp-1.0.1.tar.gz \
  -w "\nHTTP-код: %{http_code}\n" \
  http://localhost:8081/artifactory/myapp-local/myapp/1.0.1-checked/myapp-1.0.1.tar.gz
