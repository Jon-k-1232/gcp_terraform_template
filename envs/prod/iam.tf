############################################
# IAM resources
# Docs:
# - Service Account:    https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_service_account
# - Project IAM Member: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_project_iam#google_project_iam_member
############################################

resource "google_service_account" "app" {
  account_id   = var.service_account_id
  display_name = var.service_account_display_name
  description  = "Service account for application workloads"
}

# Non-authoritative: adds members to existing bindings. Prefer binding/policy resources for
# authoritative management if you want Terraform to own the full set of members for a role.
resource "google_project_iam_member" "project" {
  for_each = { for pm in var.project_iam_members : "${pm.role}-${pm.member}" => pm }

  project = var.project_id
  role    = each.value.role
  member  = each.value.member
}
