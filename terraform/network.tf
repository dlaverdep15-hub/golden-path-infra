resource "google_compute_network" "main" {
  name                    = "gp-${var.env}"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "main" {
  name                     = "gp-${var.env}"
  region                   = var.region
  network                  = google_compute_network.main.id
  ip_cidr_range            = "10.30.0.0/22"
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.32.0.0/16"
  }
  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.33.0.0/20"
  }
  log_config {
    aggregation_interval = "INTERVAL_10_MIN"
    flow_sampling        = 0.5
  }
}

# Salida de los nodos privados (GitHub, Auth0, registro de imágenes externas).
resource "google_compute_router" "main" {
  name    = "gp-${var.env}"
  region  = var.region
  network = google_compute_network.main.id
}

resource "google_compute_router_nat" "main" {
  name                               = "gp-${var.env}"
  router                             = google_compute_router.main.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

# Negación explícita por defecto; GKE agrega sus propias reglas con mayor prioridad.
resource "google_compute_firewall" "deny_ingress" {
  name          = "gp-${var.env}-deny-ingress"
  network       = google_compute_network.main.id
  priority      = 65534
  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  deny {
    protocol = "all"
  }
  log_config {
    metadata = "EXCLUDE_ALL_METADATA"
  }
}
