output "api_host" {
  value = local.api_host
}
output "portal_host" {
  value = local.portal_host
}
output "cluster_name" {
  value = google_container_cluster.main.name
}
output "gateway_service_account" {
  value = google_service_account.gateway.email
}
