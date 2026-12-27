#!/usr/bin/env bash
# Uso: PROJECT_ID=... BILLING_ACCOUNT=... AUTH0_DOMAIN=xxx.us.auth0.com bash bootstrap/arranque.sh
# Usa un proyecto distinto al de Cordillera para poder borrarlo completo.
set -euo pipefail
: "${PROJECT_ID:?define PROJECT_ID}"
: "${BILLING_ACCOUNT:?define BILLING_ACCOUNT}"
: "${AUTH0_DOMAIN:?define AUTH0_DOMAIN (tenant de Auth0)}"
AUTH0_AUDIENCE="${AUTH0_AUDIENCE:-https://ai-gateway.demo}"
OWNER="${OWNER:-dlaverdep15-hub}"
BUDGET_USD="${BUDGET_USD:-200}"
here="$(cd "$(dirname "$0")" && pwd)"

for tool in gcloud terraform gh; do
  command -v "$tool" >/dev/null || { echo "Falta $tool" >&2; exit 1; }
done
gh auth status >/dev/null

gcloud projects describe "$PROJECT_ID" >/dev/null 2>&1 || gcloud projects create "$PROJECT_ID"
gcloud billing projects link "$PROJECT_ID" --billing-account="$BILLING_ACCOUNT" >/dev/null
gcloud services enable --project "$PROJECT_ID" \
  serviceusage.googleapis.com cloudresourcemanager.googleapis.com billingbudgets.googleapis.com

number="$(gcloud projects describe "$PROJECT_ID" --format='value(projectNumber)')"
if ! gcloud billing budgets list --billing-account="$BILLING_ACCOUNT" \
  --format='value(displayName)' | grep -qx "golden-path-$PROJECT_ID"; then
  gcloud billing budgets create --billing-account="$BILLING_ACCOUNT" \
    --display-name="golden-path-$PROJECT_ID" --budget-amount="${BUDGET_USD}USD" \
    --filter-projects="projects/$number" \
    --threshold-rule=percent=0.5 --threshold-rule=percent=0.9 ||
    echo "Aviso: crea la alerta de presupuesto desde la consola."
fi

sub_prefix() { gh api "repos/$1" --jq '"repo:\(.owner.login)@\(.owner.id)/\(.name)@\(.id)"'; }
terraform -chdir="$here" init -input=false
terraform -chdir="$here" apply -var "project_id=$PROJECT_ID" \
  -var "infra_sub_prefix=$(sub_prefix "$OWNER/golden-path-infra")" \
  -var "app_sub_prefix=$(sub_prefix "$OWNER/golden-path-app")"

out() { terraform -chdir="$here" output -raw "$1"; }
sa() { echo "gp-ci-$1@$PROJECT_ID.iam.gserviceaccount.com"; }
for repo in golden-path-infra golden-path-app; do
  for pair in "GCP_PROJECT_ID=$PROJECT_ID" "WIF_PROVIDER=$(out wif_provider)" \
    "AUTH0_DOMAIN=$AUTH0_DOMAIN" "AUTH0_AUDIENCE=$AUTH0_AUDIENCE"; do
    gh variable set "${pair%%=*}" --repo "$OWNER/$repo" --body "${pair#*=}"
  done
done
gh variable set TF_STATE_BUCKET --repo "$OWNER/golden-path-infra" --body "$(out state_bucket)"
gh variable set SA_PLAN --repo "$OWNER/golden-path-infra" --body "$(sa plan)"
gh variable set SA_APPLY --repo "$OWNER/golden-path-infra" --body "$(sa apply)"
gh variable set SA_PROVISION --repo "$OWNER/golden-path-app" --body "$(sa provision)"
echo "Listo. Fusiona el PR en main y aprueba el environment 'demo'."
