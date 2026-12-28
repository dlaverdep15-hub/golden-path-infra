# Identidades de carga. Ninguna tiene llaves.
resource "google_service_account" "nodes" {
  account_id = "gp-nodes"
}

resource "google_service_account" "gateway" {
  account_id   = "gp-apigee"
  display_name = "Identidad con la que Apigee invoca modelos"
}

resource "google_service_account" "backstage" {
  account_id = "gp-backstage"
}

resource "google_project_iam_member" "nodes" {
  for_each = toset(["roles/container.defaultNodeServiceAccount", "roles/artifactregistry.reader"])
  project  = var.project_id
  role     = each.key
  member   = "serviceAccount:${google_service_account.nodes.email}"
}

# Única identidad de carga con permiso sobre Vertex AI.
resource "google_project_iam_member" "gateway_vertex" {
  project = var.project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.gateway.email}"
}

resource "google_service_account_iam_member" "backstage_wi" {
  service_account_id = google_service_account.backstage.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[gp/backstage]"
  depends_on         = [google_container_cluster.main]
}

# Grafana solo lee registros, incluida la auditoría de acceso a datos.
resource "google_service_account" "grafana" {
  account_id = "gp-grafana"
}

resource "google_project_iam_member" "grafana" {
  for_each = toset(["roles/logging.viewer", "roles/logging.privateLogViewer"])
  project  = var.project_id
  role     = each.key
  member   = "serviceAccount:${google_service_account.grafana.email}"
}

resource "google_service_account_iam_member" "grafana_wi" {
  service_account_id = google_service_account.grafana.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[gp/grafana]"
  depends_on         = [google_container_cluster.main]
}

# La pasarela escribe el registro por agente.
resource "google_project_iam_member" "gateway_logs" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.gateway.email}"
}

# Apigee revisa prompts y respuestas con esta identidad.
resource "google_project_iam_member" "gateway_model_armor" {
  project = var.project_id
  role    = "roles/modelarmor.user"
  member  = "serviceAccount:${google_service_account.gateway.email}"
}

data "google_project" "main" {}

# El agente de Apigee emite los tokens con los que los proxies llaman a Vertex, Model Armor y Logging.
resource "google_service_account_iam_member" "apigee_token_creator" {
  service_account_id = google_service_account.gateway.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "serviceAccount:service-${data.google_project.main.number}@gcp-sa-apigee.iam.gserviceaccount.com"
  depends_on         = [google_apigee_organization.main]
}
