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
