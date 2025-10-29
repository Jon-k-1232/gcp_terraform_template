############################################
# Storage (GCS)
# Docs:
# - Bucket:       https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket
# - IAM Member:   https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_iam#google_storage_bucket_iam_member
# - Random ID:    https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/id
############################################

resource "random_id" "bucket_suffix" {
  byte_length = 2
}

locals {
  bucket_name = var.gcs_bucket_name != "" ? var.gcs_bucket_name : "${local.naming_prefix}-artifacts-${random_id.bucket_suffix.hex}"
}

resource "google_storage_bucket" "artifacts" {
  name          = local.bucket_name
  location      = var.gcs_location
  force_destroy = var.gcs_force_destroy

  # Uniform bucket-level access is a best practice
  uniform_bucket_level_access = var.gcs_uniform_access

  versioning {
    enabled = true
  }

  lifecycle_rule {
    action {
      type = "Delete"
    }
    condition {
      num_newer_versions = 10 # Keep at most 10 previous versions to control storage costs
    }
  }

  labels = local.common_labels
}

resource "google_storage_bucket_iam_member" "bucket" {
  for_each = { for bm in var.bucket_iam_members : "${bm.role}-${bm.member}" => bm }

  bucket = google_storage_bucket.artifacts.name
  role   = each.value.role
  member = each.value.member
}
