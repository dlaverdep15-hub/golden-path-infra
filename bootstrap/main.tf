# Se ejecuta una vez, a mano (bootstrap/arranque.sh). Crea estado, OIDC e identidades del pipeline.
terraform {
  required_version = ">= 1.11, < 2.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }
}

variable "project_id" {
  type = string
}
variable "region" {
  type    = string
  default = "us-central1"
}
variable "infra_sub_prefix" {
  type    = string
  default = ""
}
variable "app_sub_prefix" {
  type    = string
  default = ""
}
variable "create_ci_identities" {
  description = "false cuando el pipeline usa una federación y cuenta de servicio ya existentes"
  type        = bool
  default     = true
}

provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  subjects = {
    plan      = { sa = "plan", sub = "${var.infra_sub_prefix}:pull_request" }
    plan-main = { sa = "plan", sub = "${var.infra_sub_prefix}:ref:refs/heads/main" }
    apply     = { sa = "apply", sub = "${var.infra_sub_prefix}:environment:demo" }
    provision = { sa = "provision", sub = "${var.app_sub_prefix}:ref:refs/heads/main" }
  }

  # Únicos roles que apply puede conceder.
  grantable = [
    "roles/logging.logWriter",
    "roles/logging.viewer",
    "roles/logging.privateLogViewer",
    "roles/aiplatform.user",
    "roles/artifactregistry.reader",
    "roles/container.defaultNodeServiceAccount",
  ]

  roles = {
    plan      = ["compute.viewer", "container.clusterViewer", "apigee.readOnlyAdmin", "iam.serviceAccountViewer", "iam.securityReviewer", "serviceusage.serviceUsageViewer"]
    apply     = ["compute.networkAdmin", "compute.loadBalancerAdmin", "compute.securityAdmin", "container.admin", "apigee.admin", "iam.serviceAccountAdmin", "iam.serviceAccountUser"]
    provision = ["apigee.apiAdminV2", "apigee.developerAdmin"]
  }
}

resource "google_project_service" "apis" {
  for_each = toset([
    "aiplatform.googleapis.com", "apigee.googleapis.com", "artifactregistry.googleapis.com",
    "cloudresourcemanager.googleapis.com", "compute.googleapis.com", "container.googleapis.com",
    "iam.googleapis.com", "iamcredentials.googleapis.com", "modelarmor.googleapis.com",
    "secretmanager.googleapis.com",
    "storage.googleapis.com", "sts.googleapis.com",
  ])
  service            = each.key
  disable_on_destroy = false
}

resource "google_storage_bucket" "state" {
  #checkov:skip=CKV_GCP_62:Sin bucket de auditoría en la demostración
  name                        = "${var.project_id}-gp-tfstate"
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  versioning {
    enabled = true
  }
  depends_on = [google_project_service.apis]
}

resource "google_artifact_registry_repository" "backstage" {
  #checkov:skip=CKV_GCP_84:Cifrado administrado por Google
  repository_id = "gp-backstage"
  location      = var.region
  format        = "DOCKER"
  docker_config {
    immutable_tags = true
  }
  depends_on = [google_project_service.apis]
}

resource "google_service_account" "ci" {
  for_each   = toset([for n in ["plan", "apply", "provision"] : n if var.create_ci_identities])
  account_id = "gp-ci-${each.key}"
}

resource "google_iam_workload_identity_pool" "github" {
  count = var.create_ci_identities ? 1 : 0

  workload_identity_pool_id = "github-gp"
  depends_on                = [google_project_service.apis]
}

resource "google_iam_workload_identity_pool_provider" "github" {
  count = var.create_ci_identities ? 1 : 0

  #checkov:skip=CKV_GCP_125:La condición exige sujetos exactos; Checkov no evalúa la interpolación
  workload_identity_pool_id          = google_iam_workload_identity_pool.github[0].workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  attribute_mapping = {
    "google.subject" = "assertion.sub"
  }
  attribute_condition = "assertion.sub in ['${join("','", [for s in local.subjects : s.sub])}']"
  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account_iam_member" "federation" {
  for_each           = { for k, v in local.subjects : k => v if var.create_ci_identities }
  service_account_id = google_service_account.ci[each.value.sa].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/${google_iam_workload_identity_pool.github[0].name}/subject/${each.value.sub}"
}

resource "google_project_iam_member" "ci" {
  #checkov:skip=CKV_GCP_41:actAs a nivel de proyecto en un proyecto dedicado
  #checkov:skip=CKV_GCP_49:actAs a nivel de proyecto en un proyecto dedicado
  for_each = { for k, v in merge([for sa, roles in local.roles : { for r in roles : "${sa}-${r}" => { sa = sa, role = r } }]...) : k => v if var.create_ci_identities }
  project  = var.project_id
  role     = "roles/${each.value.role}"
  member   = "serviceAccount:${google_service_account.ci[each.value.sa].email}"
}

resource "google_project_iam_member" "apply_grants" {
  count = var.create_ci_identities ? 1 : 0

  project = var.project_id
  role    = "roles/resourcemanager.projectIamAdmin"
  member  = "serviceAccount:${google_service_account.ci["apply"].email}"
  condition {
    title      = "solo-roles-de-la-plataforma"
    expression = "api.getAttribute('iam.googleapis.com/modifiedGrantsByRole', []).hasOnly(['${join("','", local.grantable)}'])"
  }
}

resource "google_storage_bucket_iam_member" "state" {
  for_each = { for k, v in { plan = "roles/storage.objectViewer", apply = "roles/storage.objectAdmin" } : k => v if var.create_ci_identities }
  bucket   = google_storage_bucket.state.name
  role     = each.value
  member   = "serviceAccount:${google_service_account.ci[each.key].email}"
}

resource "google_artifact_registry_repository_iam_member" "push" {
  count = var.create_ci_identities ? 1 : 0

  repository = google_artifact_registry_repository.backstage.name
  location   = var.region
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.ci["provision"].email}"
}

output "state_bucket" {
  value = google_storage_bucket.state.name
}
output "wif_provider" {
  value = one(google_iam_workload_identity_pool_provider.github[*].name)
}
