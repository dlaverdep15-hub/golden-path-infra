# Organización de evaluación: vence a los 60 días y tarda cerca de una hora en crearse.
resource "google_apigee_organization" "main" {
  project_id          = var.project_id
  analytics_region    = var.region
  billing_type        = "EVALUATION"
  runtime_type        = "CLOUD"
  disable_vpc_peering = true
}

resource "google_apigee_instance" "main" {
  name                 = "gp-${var.env}"
  location             = var.region
  org_id               = google_apigee_organization.main.id
  consumer_accept_list = [var.project_id]
}

resource "google_apigee_environment" "main" {
  name   = var.env
  org_id = google_apigee_organization.main.id
}

resource "google_apigee_instance_attachment" "main" {
  instance_id = google_apigee_instance.main.id
  environment = google_apigee_environment.main.name
}

resource "google_apigee_envgroup" "main" {
  name      = var.env
  org_id    = google_apigee_organization.main.id
  hostnames = [local.api_host]
}

resource "google_apigee_envgroup_attachment" "main" {
  envgroup_id = google_apigee_envgroup.main.id
  environment = google_apigee_environment.main.name
}

# Secretos que usan los proxies; el valor se carga fuera de Terraform.
resource "google_apigee_environment_keyvaluemaps" "secrets" {
  env_id = google_apigee_environment.main.id
  name   = "gp-secrets"

  # El mapa se escribe en el runtime: el ambiente debe estar ya conectado a la instancia.
  depends_on = [google_apigee_instance_attachment.main]
}
