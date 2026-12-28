mock_provider "google" {}

variables {
  project_id = "proyecto-de-prueba"
}

run "cluster_privado" {
  command = plan
  assert {
    condition     = google_container_cluster.main.private_cluster_config[0].enable_private_nodes
    error_message = "Los nodos no pueden tener IP pública."
  }
}

run "apigee_sin_peering" {
  command = plan
  assert {
    condition     = google_apigee_organization.main.disable_vpc_peering
    error_message = "El acceso a Apigee es por Private Service Connect."
  }
}
