############################################
# Providers and common locals
# Docs:
# - Google Provider: https://registry.terraform.io/providers/hashicorp/google/latest/docs
# - Beta Provider:   https://registry.terraform.io/providers/hashicorp/google/latest/docs/guides/provider_versions#google-beta-provider
#
# Provider blocks set the target project, region, and zone used by resources.
# The google-beta provider allows access to features that are not yet GA.
############################################

provider "google" {
  # Target project for API calls (can be overridden in individual resources)
  project               = var.project_id
  # Default region/zone for regional/zonals when not explicitly set
  region                = var.region
  zone                  = var.zone
  # Bill usage to requester project when relevant APIs support it
  user_project_override = true
}

provider "google-beta" {
  project               = var.project_id
  region                = var.region
  zone                  = var.zone
  user_project_override = true
}

locals {
  # Labels applied (where supported) to help with inventory/cost attribution
  common_labels = merge({
    environment = var.environment
    managed_by  = "terraform"
  }, var.additional_labels)

  # Consistent naming prefix. If not provided, use <env>-<project_id>.
  naming_prefix = var.naming_prefix != "" ? var.naming_prefix : "${var.environment}-${var.project_id}"
}
