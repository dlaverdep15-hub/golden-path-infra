locals {
  api_host    = "api-${replace(google_compute_global_address.api.address, ".", "-")}.nip.io"
  portal_host = "portal-${replace(google_compute_global_address.portal.address, ".", "-")}.nip.io"
}

resource "google_compute_global_address" "api" {
  name = "gp-api"
}

# La usa el Ingress de Backstage (kubernetes/backstage/ingress.yaml).
resource "google_compute_global_address" "portal" {
  name = "gp-portal"
}

resource "google_compute_region_network_endpoint_group" "apigee" {
  name                  = "gp-apigee"
  region                = var.region
  network_endpoint_type = "PRIVATE_SERVICE_CONNECT"
  psc_target_service    = google_apigee_instance.main.service_attachment
  network               = google_compute_network.main.id
  subnetwork            = google_compute_subnetwork.main.id
}

resource "google_compute_backend_service" "apigee" {
  name                  = "gp-apigee"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  protocol              = "HTTPS"
  backend {
    group = google_compute_region_network_endpoint_group.apigee.id
  }
  log_config {
    enable = true
  }
}

resource "google_compute_url_map" "api" {
  name            = "gp-api"
  default_service = google_compute_backend_service.apigee.id
}

resource "google_compute_managed_ssl_certificate" "api" {
  name = "gp-api"
  managed {
    domains = [local.api_host]
  }
}

resource "google_compute_ssl_policy" "modern" {
  name            = "gp-tls12"
  profile         = "MODERN"
  min_tls_version = "TLS_1_2"
}

resource "google_compute_target_https_proxy" "api" {
  name             = "gp-api"
  url_map          = google_compute_url_map.api.id
  ssl_certificates = [google_compute_managed_ssl_certificate.api.id]
  ssl_policy       = google_compute_ssl_policy.modern.id
}

resource "google_compute_global_forwarding_rule" "api" {
  name                  = "gp-api"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.api.id
  port_range            = "443"
  target                = google_compute_target_https_proxy.api.id
}
