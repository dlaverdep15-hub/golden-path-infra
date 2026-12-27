#!/usr/bin/env bash
# Carga en Apigee un token de GitHub de solo lectura, limitado a los repositorios de demostración.
# Se pide en la terminal; no queda en el historial ni en el repositorio.
set -euo pipefail
: "${PROJECT_ID:?}"
read -rsp "Token fine-grained (Contents: Read): " gh_token
echo
url="https://apigee.googleapis.com/v1/organizations/$PROJECT_ID/environments/${APIGEE_ENV:-demo}/keyvaluemaps/gp-secrets/entries"
printf '{"name":"github-token","value":"%s"}' "$gh_token" |
  curl -sSf -X POST "$url" -H "Authorization: Bearer $(gcloud auth print-access-token)" \
    -H "Content-Type: application/json" --data @- >/dev/null
echo "Token cargado."
