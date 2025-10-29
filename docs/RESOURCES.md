# Resource documentation and common properties

This sheet links to the official Terraform docs and highlights common arguments/attributes you’ll likely reference during an interview.

## Providers and settings

-  Google Provider: https://registry.terraform.io/providers/hashicorp/google/latest/docs
-  Google Beta Provider: https://registry.terraform.io/providers/hashicorp/google/latest/docs/guides/provider_versions#google-beta-provider
-  Terraform settings (cloud): https://developer.hashicorp.com/terraform/language/settings/cloud

General Terraform references:

-  Terraform language overview: https://developer.hashicorp.com/terraform/language
-  Configuration syntax (blocks): https://developer.hashicorp.com/terraform/language/syntax/configuration
-  Terraform Registry (search resources): https://registry.terraform.io/
-  Variables: https://developer.hashicorp.com/terraform/language/values/variables
-  Outputs: https://developer.hashicorp.com/terraform/language/values/outputs

Google Cloud IAM roles reference:

-  https://cloud.google.com/iam/docs/understanding-roles

Provider arguments commonly used:

-  `project` – GCP project ID
-  `region` – default region
-  `zone` – default zone
-  `user_project_override` – bill usage to requester project

## Network

-  VPC Network: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_network
   -  `name`, `auto_create_subnetworks` (usually `false`), `routing_mode`, `delete_default_routes_on_create`
   -  GCP product docs: https://cloud.google.com/vpc/docs/vpc
-  Subnetwork: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_subnetwork
   -  `name`, `ip_cidr_range`, `region`, `network`, `private_ip_google_access`, `purpose`, `stack_type`
   -  GCP product docs: https://cloud.google.com/vpc/docs/subnets
-  Firewall: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_firewall
   -  `name`, `network`, `direction`, `priority`, `allow`/`deny` blocks, `source_ranges`, `target_tags`
   -  GCP product docs: https://cloud.google.com/vpc/docs/firewalls

## Storage (GCS)

-  Bucket: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket
   -  `name`, `location`, `force_destroy`, `uniform_bucket_level_access`, `versioning`, `lifecycle_rule`, `labels`
   -  GCP product docs: https://cloud.google.com/storage/docs
-  Bucket IAM Member: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_iam#google_storage_bucket_iam_member
   -  `bucket`, `role`, `member`

## IAM

-  Service Account: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_service_account
   -  `account_id`, `display_name`, `description`
   -  GCP product docs: https://cloud.google.com/iam/docs/service-accounts
-  Project IAM Member: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_project_iam#google_project_iam_member
   -  `project`, `role`, `member`
   -  Granting access guidance: https://cloud.google.com/iam/docs/granting-changing-revoking-access

## Secret Manager

-  Secret: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret
   -  `secret_id`, `replication` (use `user_managed` or `automatic` per provider version), `labels`
   -  GCP product docs: https://cloud.google.com/secret-manager/docs
-  Secret Version: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret_version
   -  `secret`, `secret_data` (sensitive)
-  Data Source: https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/secret_manager_secret_version
   -  `secret`, `version` (often `latest`)

## Patterns and tips

-  Keep environment-specific state by putting a `cloud {}` block in each env folder and unique workspace names.
-  Use `TF_VAR_...` env vars for secrets. Avoid committing secrets in `.tfvars`.
-  Prefer uniform bucket-level access and versioning for artifact buckets.
-  For IAM, prefer `member` of type `serviceAccount:...`, `user:...`, `group:...` as appropriate.
-  Use `for_each` with maps/lists to express sets of IAM bindings or secrets cleanly.
