# Terraform GCP Template (Multi-Environment, Terraform Cloud state)

This is a reusable Terraform template for GCP. It’s organized by environment (e.g., `dev`, `prod`) and by concern (providers, variables, network, storage, IAM, secrets, outputs).

-  State is managed in Terraform Cloud (per environment folder).
-  Secrets are handled via Secret Manager and sensitive variables (`TF_VAR_...`).
-  You can copy an environment folder to spin up new stacks fast (e.g., `envs/stage`).

## What’s included

-  GCP provider configuration (google + google-beta)
-  VPC Network + Subnet + example Firewall rules
-  GCS bucket for artifacts with versioning + optional IAM bindings
-  Service Account + optional Project-level IAM bindings
-  Secret Manager secrets + example data-source usage
-  Clean outputs for critical resource identifiers
-  Makefile helpers for `init/plan/apply/destroy`

## Commenting and readability

This template is intentionally commented so you can explain the “why” and rationale:

-  Each `.tf` file begins with quick links to the official docs for that concern.
-  Provider blocks and locals explain how project/region/zone and naming/labels are derived.
-  Network, Storage, IAM, and Secrets include rationale notes (security and ops tradeoffs).
-  Example stubs are commented out to show how to extend quickly (e.g., extra IAM, secrets).

If you add new resources, keep the same style: a header with links, short rationale comments, and clear variable usage.

## Quickstart

1. Prereqs

-  Terraform >= 1.6
-  GCP auth configured:
   -  Either `gcloud auth application-default login`
   -  Or set `GOOGLE_APPLICATION_CREDENTIALS` to a service account JSON key
-  Terraform Cloud account and org ready

2. Configure Terraform Cloud per environment

-  Open `envs/dev/versions.tf` (and `envs/prod/versions.tf`) and set:
   -  `organization = "<your-tfc-org>"`
   -  `workspaces { name = "gcp-ai-platform-dev" }` (or your naming)
-  Create matching workspaces in Terraform Cloud (or let `terraform init` prompt you)

3. Set your variables

-  Copy `envs/dev/terraform.tfvars.example` to `envs/dev/terraform.tfvars` and update values:
   -  `project_id`, `region`, `zone`, `environment`, etc.
-  For secrets, prefer environment variables over files:
   -  Example:
      ```bash
      export TF_VAR_secrets='{"openai_api_key": "<YOUR_VALUE>"}'
      ```

4. Run

-  Dev:
   ```bash
   make init ENV=dev
   make plan ENV=dev
   make apply ENV=dev
   ```
-  Prod:
   ```bash
   make init ENV=prod
   make plan ENV=prod
   make apply ENV=prod
   ```

Optional quick checks:

-  Format and validate (per env):
   ```bash
   make fmt ENV=dev
   make validate ENV=dev
   ```

5. Create more environments

-  Copy `envs/dev` to `envs/<new>` (e.g., `envs/stage`)
-  Update:
   -  `versions.tf` workspace `name` to something unique (e.g., `gcp-ai-platform-stage`)
   -  `variables.tf` default `environment = "stage"` (optional)
   -  `terraform.tfvars.example` to match

## Structure

```
.
├─ envs/
│  ├─ dev/
│  │  ├─ versions.tf          # Terraform settings + Terraform Cloud workspace
│  │  ├─ providers.tf         # google + google-beta providers + locals
│  │  ├─ variables.tf         # Input variables
│  │  ├─ network.tf           # VPC, Subnet, Firewall
│  │  ├─ storage.tf           # GCS bucket + IAM members
│  │  ├─ iam.tf               # Service account + project IAM
│  │  ├─ secrets.tf           # Secret Manager
│  │  ├─ outputs.tf           # Outputs
│  │  └─ terraform.tfvars.example
│  └─ prod/ ...               # same layout
├─ docs/
│  └─ RESOURCES.md            # Resource docs + common args
├─ .gitignore
└─ Makefile
```

## Secrets guidance

-  Prefer exporting sensitive values via environment variables so they never land in `.tfvars` or git:
   -  `TF_VAR_secrets` (JSON map) or define `secrets` inline for demo only
-  Secrets are created as Secret Manager secrets with a single replica in `var.region`
-  To reference a secret’s value in Terraform, use a data source (see comments in `secrets.tf`)

## Terraform Cloud state

This template uses the `cloud {}` block in `versions.tf` under each environment. That means:

-  You must set your Terraform Cloud `organization`
-  The `workspaces.name` must exist (or be created)
-  Each environment folder can point to a different workspace (recommended)

Docs:

-  Terraform Cloud config: https://developer.hashicorp.com/terraform/language/settings/cloud

Terraform language and registry:

-  Terraform language reference: https://developer.hashicorp.com/terraform/language
-  Terraform Registry (search resources): https://registry.terraform.io/

## Architecture overview

This stack lays down a minimal, production-leaning foundation you can extend quickly:

-  Networking
   -  1 custom-mode VPC (regional routing, no default subnets)
   -  1 regional subnet with Private Google Access (for APIs without public egress)
   -  Egress-all firewall (baseline) and an example SSH-ingress rule (tighten sources in practice)
-  Storage
   -  1 artifacts GCS bucket with versioning and lifecycle (keep <=10 versions)
   -  Optional bucket-level IAM members via variable input
-  Identity
   -  1 service account for app workloads
   -  Optional project IAM role grants via list input
-  Secrets
   -  Secret Manager secrets created from a sensitive map input (replica in var.region)

### Diagram (Mermaid)

```mermaid
flowchart LR
   subgraph Project[Google Cloud Project]
      subgraph VPC[Custom VPC]
         Subnet[Subnet - regional\nPrivate Google Access]
         FWegress[Firewall Egress All]
         FWssh[Firewall Ingress SSH - example]
      end

      GCS[(Artifacts Bucket\nVersioning + Lifecycle)]
      SA[(Service Account)]
      SM[(Secret Manager\nSecrets from var.secrets)]
   end

   Subnet --> FWegress
   Subnet --> FWssh
   SA --> GCS
   SA --> SM
```

Rendered image (optional)

![GCP architecture baseline](docs/diagrams/gcp_architecture.png)

How to export the diagram as PNG/SVG locally (optional):

```bash
# Install Mermaid CLI if needed
npm install -g @mermaid-js/mermaid-cli

# Export to PNG (from the repo root)
mmdc -i docs/diagrams/gcp_architecture.mmd -o docs/diagrams/gcp_architecture.png

# Or export to SVG
mmdc -i docs/diagrams/gcp_architecture.mmd -o docs/diagrams/gcp_architecture.svg
```

Notes:

-  Tag GCE instances with `ssh-allowed` to receive the example SSH rule (or remove the rule).
-  Prefer Serverless (Cloud Run) or private access patterns; tighten egress with NAT and more specific rules.
-  Add additional services (Cloud Run, GKE, Artifact Registry, Pub/Sub) as new files, following the same pattern.

## Rendering the Mermaid diagram

You have several easy options to view or export the diagram:

-  GitHub: Mermaid diagrams render automatically in Markdown on GitHub.

   -  Docs: https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams

-  Online (no install): Mermaid Live Editor — paste the code block and export SVG/PNG.

   -  https://mermaid.live/

-  VS Code preview: install a Mermaid-friendly Markdown preview extension.

   -  Markdown Preview Mermaid Support: https://marketplace.visualstudio.com/items?itemName=bierner.markdown-mermaid
   -  Markdown Preview Enhanced: https://marketplace.visualstudio.com/items?itemName=shd101wyy.markdown-preview-enhanced

-  CLI export (SVG/PNG/PDF) with Mermaid CLI (mmdc):
   1. Copy the Mermaid code block into a file, e.g., `diagram.mmd`.
   2. Use npx (no global install required):
      ```bash
      npx @mermaid-js/mermaid-cli -i diagram.mmd -o diagram.svg
      ```
      Or install globally and use `mmdc`:
      ```bash
      npm install -g @mermaid-js/mermaid-cli
      mmdc -i diagram.mmd -o diagram.png
      ```
   -  Mermaid docs: https://mermaid.js.org/

## GCP permissions you’ll need

-  On the target project (`var.project_id`), you’ll need roles sufficient to create the resources configured (e.g., Compute Admin, Storage Admin, Secret Manager Admin, Service Account Admin, Project IAM Admin for optional bindings).

## Common customization

-  Add more subnets/regions: duplicate the subnet block and parametrize names/cidrs
-  Add additional buckets or lifecycle rules
-  Expand IAM lists in `project_iam_members` and `bucket_iam_members`
-  Add Cloud Run, GKE, Artifact Registry, Pub/Sub, etc. as new files (keep separation by concern)

## Reference documentation

-  Resource reference and common arguments: `docs/RESOURCES.md`
-  GCP products quick links (AI platform engineer): `docs/GCP_CHEATSHEET.md`
