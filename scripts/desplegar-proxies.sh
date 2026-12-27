#!/usr/bin/env bash
# Importa y despliega los proxies de apigee/proxies. Requiere gcloud autenticado, zip y curl.
set -euo pipefail
: "${PROJECT_ID:?}"
AUTH0_DOMAIN="${AUTH0_DOMAIN:-}"
AUTH0_AUDIENCE="${AUTH0_AUDIENCE:-}"
if [[ -n "$AUTH0_DOMAIN" ]]; then
  : "${AUTH0_AUDIENCE:?}"
  client_id_ref="jwt.Autenticar.decoded.claim.azp"
  dirs=(apigee/proxies/*/)
  echo "Identidad: Auth0 ($AUTH0_DOMAIN)"
else
  client_id_ref="client_id"
  dirs=(apigee/proxies/*/ apigee/identidad-apigee/oauth/)
  echo "Identidad: tokens emitidos por Apigee"
fi
APIGEE_ENV="${APIGEE_ENV:-demo}"
api="https://apigee.googleapis.com/v1/organizations/$PROJECT_ID"
token="$(gcloud auth print-access-token)"
sa="gp-apigee@$PROJECT_ID.iam.gserviceaccount.com"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

for dir in "${dirs[@]}"; do
  name="$(basename "$dir")"
  cp -R "$dir/apiproxy" "$work/apiproxy"
  if [[ -z "$AUTH0_DOMAIN" && -f "$work/apiproxy/policies/Autenticar.xml" ]]; then
    cp apigee/identidad-apigee/Autenticar.xml "$work/apiproxy/policies/Autenticar.xml"
  fi
  find "$work/apiproxy" -name '*.xml' -exec sed -i \
    -e "s|__CLIENT_ID_REF__|$client_id_ref|g" \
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
