############################################
# Outputs
# Docs: https://developer.hashicorp.com/terraform/language/values/outputs
############################################

output "project_id" {
  description = "Project ID"
  value       = var.project_id
}

output "vpc_name" {
  description = "VPC network name"
  value       = google_compute_network.vpc.name
}

output "subnet_self_link" {
  description = "Subnetwork self link"
  value       = google_compute_subnetwork.subnet.self_link
}

output "bucket_name" {
  description = "Artifacts bucket name"
  value       = google_storage_bucket.artifacts.name
}

output "service_account_email" {
  description = "Service account email"
  value       = google_service_account.app.email
}
