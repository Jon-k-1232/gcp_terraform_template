############################################
# Variables (inputs)
# Docs:
# - Input Variables: https://developer.hashicorp.com/terraform/language/values/variables
############################################

variable "environment" {
  description = "Deployment environment name (e.g., dev, staging, prod)."
  type        = string
  default     = "prod"
}

variable "project_id" {
  description = "GCP project ID to deploy into."
  type        = string
}

variable "region" {
  description = "Default GCP region."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "Default GCP zone."
  type        = string
  default     = "us-central1-a"
}

variable "naming_prefix" {
  description = "Optional naming prefix for resources. Defaults to \"${var.environment}-${var.project_id}\" if empty."
  type        = string
  default     = ""
}

variable "additional_labels" {
  description = "Additional labels applied to resources (merged with defaults)."
  type        = map(string)
  default     = {}
}

# Network
variable "vpc_name" {
  description = "Base name for the VPC."
  type        = string
  default     = "main"
}

variable "subnet_name" {
  description = "Base name for the subnet."
  type        = string
  default     = "main"
}

variable "subnet_ip_cidr_range" {
  description = "CIDR range for the subnet."
  type        = string
  default     = "10.10.0.0/24"
}

variable "firewall_allowed_sources" {
  description = "List of CIDR blocks allowed to access exposed ports (e.g., SSH)."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# Storage
variable "gcs_bucket_name" {
  description = "Optional bucket name override. If empty, a name will be generated."
  type        = string
  default     = ""
}

variable "gcs_location" {
  description = "GCS bucket location (e.g., US, EU, or a region like us-central1)."
  type        = string
  default     = "US"
}

variable "gcs_force_destroy" {
  description = "Whether to allow deleting bucket with objects."
  type        = bool
  default     = false
}

variable "gcs_uniform_access" {
  description = "Enable uniform bucket-level access."
  type        = bool
  default     = true
}

variable "bucket_iam_members" {
  description = "Bucket-level IAM bindings to apply."
  type = list(object({
    role   = string
    member = string
  }))
  default = []
}

# IAM
variable "service_account_id" {
  description = "Service account ID (no domain, lowercase, no spaces)."
  type        = string
  default     = "app-sa"
}

variable "service_account_display_name" {
  description = "Service account display name."
  type        = string
  default     = "App Service Account"
}

variable "project_iam_members" {
  description = "Project-level IAM bindings to apply."
  type = list(object({
    role   = string
    member = string
  }))
  default = []
}

# Secrets (Secret Manager)
variable "secrets" {
  description = "Map of secret_name => secret_value to create in Secret Manager (sensitive)."
  type        = map(string)
  default     = {}
  sensitive   = true
}
