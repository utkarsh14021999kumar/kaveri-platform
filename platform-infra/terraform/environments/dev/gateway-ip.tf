# ADR-0017: reserved global IPv4 for the DEV Gateway (gke-l7-global-external-managed).
# Terraform owns the address so it survives Gateway re-creation and DEV pause/resume.
resource "google_compute_global_address" "gateway" {
  project      = var.project_id
  name         = "kaveri-dev-gw-ip"
  description  = "DEV Gateway API external IP (ADR-0017)"
  address_type = "EXTERNAL"
  ip_version   = "IPV4"
  labels       = local.common_labels
}

output "gateway_ip_address" {
  description = "Reserved global IPv4 for the DEV Gateway (ADR-0017)"
  value       = google_compute_global_address.gateway.address
}
