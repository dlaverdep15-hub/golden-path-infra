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
  security_policy       = google_compute_security_policy.api.id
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

resource "google_compute_security_policy" "api" {
  name = "gp-api-waf"

  rule {
    # Después de las reglas web: su "allow" termina la evaluación.
    action   = "throttle"
    priority = 2000
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    rate_limit_options {
      conform_action = "allow"
      exceed_action  = "deny(429)"
      enforce_on_key = "IP"
      rate_limit_threshold {
        count        = 300
        interval_sec = 60
      }
    }
  }

  rule {
    action   = "deny(403)"
    priority = 900
    match {
      expr {
        expression = "evaluatePreconfiguredExpr('cve-canary')"
      }
    }
  }

  # En vista previa: los prompts con código generan falsos positivos.
  dynamic "rule" {
    for_each = { 1000 = "sqli-v33-stable", 1001 = "xss-v33-stable" }
    content {
      action   = "deny(403)"
      priority = rule.key
      preview  = true
      match {
        expr {
          expression = "evaluatePreconfiguredWaf('${rule.value}')"
        }
      }
    }
  }

  rule {
    action   = "allow"
    priority = 2147483647
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }
}
