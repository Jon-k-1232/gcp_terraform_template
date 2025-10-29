# GCP products cheat sheet (AI platform engineer edition)

Use this as a fast lookup when choosing services and composing Terraform in interviews or sprints. It includes "when to use", common gotchas, IAM roles, and Terraform links.

## How to choose quickly

-  Stateless containers: Cloud Run (serverless) → GKE (k8s) → Compute Engine (VMs)
-  Batch/ETL: Dataflow (Beam) → Dataproc (Spark) → Cloud Run Jobs → Cloud Functions
-  Data warehouse/analytics: BigQuery; lake in GCS, pipeline via Dataflow/Pub/Sub
-  Eventing: Pub/Sub for async messaging; Eventarc for events to Cloud Run
-  Models: Vertex AI (train, tune, deploy, eval); Artifact Registry for images/models; Secret Manager for keys
-  CI/CD: Cloud Build (CI) + Cloud Deploy (CD); GitHub Actions also common
-  Security: IAM least privilege, Secret Manager, VPC SC for data perimeters, CMEK for regulated data

## Core building blocks

-  Projects/folders/org: resource hierarchy and policy boundaries
-  Networking: VPC, subnets (regional), firewall rules, Cloud NAT, Serverless VPC Access
-  Identity: IAM roles, service accounts, workload identity federation (WiF)
-  State/config: Secret Manager, KMS (CMEK), Config Controller (Anthos) or Terraform

## AI/ML

-  Vertex AI overview: https://cloud.google.com/vertex-ai/docs
   -  Use for: end-to-end ML (training, tuning, pipelines, deployment, eval, monitoring)
   -  Gotchas: regions matter for quotas/models; egress costs from multi-region; service quotas
   -  IAM: roles/aiplatform.admin, roles/aiplatform.user, roles/storage.objectAdmin (for data)
-  Model Garden: https://cloud.google.com/model-garden
-  Workbench (managed notebooks): https://cloud.google.com/vertex-ai/docs/workbench
-  Feature Store: https://cloud.google.com/vertex-ai/docs/featurestore
-  Terraform: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/vertex_ai_index_endpoint (and other vertex\_\* resources in provider)

## Data platform

-  BigQuery: https://cloud.google.com/bigquery/docs
   -  Use for: analytics, lakehouse, ML (BQML), federated queries
   -  Gotchas: slot pricing vs on-demand; partition/cluster for cost/perf; authorized views
   -  Terraform: dataset https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/bigquery_dataset, table https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/bigquery_table
-  Dataflow (Beam): https://cloud.google.com/dataflow/docs
   -  Use for: streaming/ETL at scale; templates for standard jobs
   -  Gotchas: service accounts/worker SA scopes; regional worker pools; IP ranges with NAT
   -  Terraform: job https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dataflow_job
-  Dataproc (Spark): https://cloud.google.com/dataproc/docs
   -  Use for: Spark/Hadoop clusters, ephemeral or long-lived
   -  Gotchas: preemptibles, autoscaling; staging bucket permissions
   -  Terraform: cluster https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dataproc_cluster
-  Pub/Sub: https://cloud.google.com/pubsub/docs
   -  Use for: decoupled messaging, fan-out, streaming ingestion
   -  Terraform: topic https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_topic, subscription https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_subscription
-  Cloud Storage (GCS): https://cloud.google.com/storage/docs
   -  Use for: data lake, artifacts, model storage
   -  Gotchas: uniform bucket-level access; lifecycle to control costs; dual-region for durability
   -  Terraform: bucket https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket

## Compute and containers

-  Cloud Run: https://cloud.google.com/run/docs
   -  Use for: serverless containers, autoscale to zero, HTTPS by default
   -  Gotchas: concurrency tuning; min instances for cold start; request timeout
   -  Terraform: v2 service https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloud_run_v2_service
-  GKE: https://cloud.google.com/kubernetes-engine/docs
   -  Use for: container orchestration with fine-grained control
   -  Gotchas: cluster autoscaler; node pool versions; private clusters need NAT & routing
   -  Terraform: cluster https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/container_cluster
-  Compute Engine: https://cloud.google.com/compute/docs
   -  Use for: VMs, custom images, GPUs/TPUs via compatible services
   -  Terraform: instance https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_instance

## DevOps and supply chain

-  Artifact Registry: https://cloud.google.com/artifact-registry/docs
   -  Use for: container images, language packages, model artifacts
   -  Terraform: repo https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/artifact_registry_repository
-  Cloud Build: https://cloud.google.com/build/docs
   -  Use for: CI, buildpack builds, private pools
   -  Terraform: trigger https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloud_build_trigger
-  Cloud Deploy: https://cloud.google.com/deploy/docs
   -  Use for: CD pipelines to Cloud Run/GKE
-  Cloud Scheduler: https://cloud.google.com/scheduler/docs
   -  Use for: cron to Pub/Sub/HTTP
   -  Terraform: job https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloud_scheduler_job

## Networking and security

-  VPC and subnets: https://cloud.google.com/vpc/docs
   -  Terraform: network https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_network, subnetwork https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_subnetwork
-  Firewalls: https://cloud.google.com/vpc/docs/firewalls
   -  Terraform: firewall https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_firewall
-  Load balancing: https://cloud.google.com/load-balancing/docs
-  Cloud NAT: https://cloud.google.com/nat/docs/overview
   -  Terraform: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router_nat
-  Serverless VPC Access: https://cloud.google.com/vpc/docs/serverless-vpc-access
   -  Terraform: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/vpc_access_connector
-  IAM concepts: https://cloud.google.com/iam/docs
   -  Terraform: project IAM member https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_project_iam#google_project_iam_member
-  Secret Manager: https://cloud.google.com/secret-manager/docs
   -  Terraform: secret https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret, version https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret_version
-  VPC Service Controls: https://cloud.google.com/vpc-service-controls/docs

## Observability

-  Cloud Logging: https://cloud.google.com/logging/docs
-  Cloud Monitoring: https://cloud.google.com/monitoring/docs
-  Error Reporting: https://cloud.google.com/error-reporting/docs
-  Cloud Trace: https://cloud.google.com/trace/docs
-  Cloud Profiler: https://cloud.google.com/profiler/docs

## IAM roles quick picks (by task)

-  Deploy to Cloud Run: roles/run.admin + roles/iam.serviceAccountUser on the runtime SA
-  Manage GCS artifacts: roles/storage.objectAdmin (bucket-level), or roles/storage.admin for bucket mgmt
-  Manage secrets: roles/secretmanager.admin (admin) or roles/secretmanager.secretAccessor (runtime)
-  Dataflow jobs: roles/dataflow.admin + roles/storage.objectAdmin + roles/bigquery.user (workload-specific)
-  BigQuery ops: roles/bigquery.dataEditor (dataset), roles/bigquery.user (query)

## Common quotas and limits to watch

-  Cloud Run concurrency and request timeouts
-  Pub/Sub publish/ack throughput per topic/subscription
-  BigQuery streaming inserts and concurrent slots
-  GCS requests per second, multi-region vs region egress costs
-  Vertex AI regional availability and GPU/TPU availability
