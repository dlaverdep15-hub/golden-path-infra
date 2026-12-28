# El endpoint IP está deshabilitado; las redes autorizadas no aplican al endpoint DNS con IAM.
#trivy:ignore:GCP-0061
resource "google_container_cluster" "main" {
  #checkov:skip=CKV_GCP_12:Autopilot usa Dataplane V2, que aplica NetworkPolicy
  #checkov:skip=CKV_GCP_13:Sin certificados de cliente; acceso solo por IAM
  #checkov:skip=CKV_GCP_20:El endpoint IP está deshabilitado; solo endpoint DNS con IAM
  #checkov:skip=CKV_GCP_65:Sin Google Groups en la cuenta personal de la demostración
  #checkov:skip=CKV_GCP_66:Binary Authorization queda fuera del alcance de la demostración
  #checkov:skip=CKV_GCP_61:Autopilot administra la visibilidad entre nodos
  #checkov:skip=CKV_GCP_69:Autopilot siempre usa el servidor de metadatos de GKE
  name                = "gp-${var.env}"
  location            = var.region
  enable_autopilot    = true
  network             = google_compute_network.main.id
  subnetwork          = google_compute_subnetwork.main.id
  deletion_protection = false
  resource_labels     = var.labels

  release_channel {
    channel = "REGULAR"
  }

  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  private_cluster_config {
    enable_private_nodes = true
  }

  control_plane_endpoints_config {
    dns_endpoint_config {
      allow_external_traffic = true
    }
    ip_endpoints_config {
      enabled = false
    }
  }

  cluster_autoscaling {
    auto_provisioning_defaults {
      service_account = google_service_account.nodes.email
    }
  }

  depends_on = [google_project_iam_member.nodes]
}
