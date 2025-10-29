############################################
# Secret Manager
# Docs:
# - Secret:        https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret
# - SecretVersion: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret_version
# - Data source:   https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/secret_manager_secret_version
############################################

# Create secrets for each map entry. Values are sensitive.
resource "google_secret_manager_secret" "secrets" {
  for_each = var.secrets

  secret_id = "${local.naming_prefix}-${each.key}"

  replication {
    user_managed {
      replicas {
        location = var.region # Keep secret replica in the deployment region
      }
    }
  }

  labels = local.common_labels
}

resource "google_secret_manager_secret_version" "secrets" {
  for_each = var.secrets

  secret      = google_secret_manager_secret.secrets[each.key].name
  secret_data = each.value # Sensitive value passed via TF_VAR or tfvars (prefer TF_VAR)
}

# Example: To read a secret value in Terraform, you can use a data source.
# NOTE: Delete or adjust the example below if you do not have a key of "example" in var.secrets.
# data "google_secret_manager_secret_version" "example" {
#   secret  = google_secret_manager_secret.secrets["example"].name
#   version = "latest"
# }
# output "example_secret_value" {
#   value     = data.google_secret_manager_secret_version.example.secret_data
#   sensitive = true
# }
