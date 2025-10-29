terraform {
  required_version = ">= 1.6.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.40"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 5.40"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  # Terraform Cloud state backend
  # IMPORTANT: Replace organization and workspace name below per environment
  cloud {
    organization = "CHANGE_ME_TFC_ORG"
    workspaces {
      name = "gcp-ai-platform-prod"
    }
  }
}
