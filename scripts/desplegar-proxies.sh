#!/usr/bin/env bash
# Importa y despliega los proxies de apigee/proxies. Requiere gcloud autenticado, zip y curl.
set -euo pipefail
: "${PROJECT_ID:?}" "${AUTH0_DOMAIN:?}" "${AUTH0_AUDIENCE:?}"
APIGEE_ENV="${APIGEE_ENV:-demo}"
api="https://apigee.googleapis.com/v1/organizations/$PROJECT_ID"
token="$(gcloud auth print-access-token)"
sa="gp-apigee@$PROJECT_ID.iam.gserviceaccount.com"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

for dir in apigee/proxies/*/; do
  name="$(basename "$dir")"
  cp -R "$dir/apiproxy" "$work/apiproxy"
  find "$work/apiproxy" -name '*.xml' -exec sed -i \
    -e "s|__AUTH0_DOMAIN__|$AUTH0_DOMAIN|g" -e "s|__AUTH0_AUDIENCE__|$AUTH0_AUDIENCE|g" \
    -e "s|__PROJECT__|$PROJECT_ID|g" {} +
  (cd "$work" && zip -qr "$name.zip" apiproxy)
  rev="$(curl -sSf -X POST "$api/apis?action=import&name=$name" \
    -H "Authorization: Bearer $token" -F "file=@$work/$name.zip" | python3 -c 'import json,sys; print(json.load(sys.stdin)["revision"])')"
  curl -sSf -X POST "$api/environments/$APIGEE_ENV/apis/$name/revisions/$rev/deployments?override=true&serviceAccount=$sa" \
    -H "Authorization: Bearer $token" >/dev/null
  echo "Desplegado $name revisión $rev"
  rm -rf "$work/apiproxy"
done
