#!/usr/bin/env bash
# Carga o actualiza en Apigee el token de GitHub de solo lectura. Variables: PROJECT_ID, MCP_GITHUB_TOKEN.
set -euo pipefail
: "${PROJECT_ID:?}" "${MCP_GITHUB_TOKEN:?}"
url="https://apigee.googleapis.com/v1/organizations/$PROJECT_ID/environments/${APIGEE_ENV:-demo}/keyvaluemaps/gp-secrets/entries"
auth="Authorization: Bearer $(gcloud auth print-access-token)"
body() { printf '{"name":"github-token","value":"%s"}' "$MCP_GITHUB_TOKEN"; }
method=POST
target="$url"
if curl -sf -o /dev/null -H "$auth" "$url/github-token"; then
  method=PUT
  target="$url/github-token"
fi
body | curl -sSf -o /dev/null -X "$method" "$target" -H "$auth" -H "Content-Type: application/json" --data @-
echo "Token cargado."
