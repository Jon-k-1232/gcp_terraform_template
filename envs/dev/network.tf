############################################
# Network resources
# Docs:
# - VPC Network: https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_network
# - Subnetwork:  https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_subnetwork
# - Firewall:    https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_firewall
############################################

# Single custom-mode VPC with one regional subnet as a minimal baseline.
resource "google_compute_network" "vpc" {
  name                    = "${local.naming_prefix}-${var.vpc_name}"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
  delete_default_routes_on_create = false
}

resource "google_compute_subnetwork" "subnet" {
  name                     = "${local.naming_prefix}-${var.subnet_name}"
  ip_cidr_range            = var.subnet_ip_cidr_range
  region                   = var.region
  network                  = google_compute_network.vpc.id
  private_ip_google_access = true
  purpose                  = "PRIVATE"
  stack_type               = "IPV4_ONLY"
}

# Egress allow all (common baseline). Tighten with NAT/egress proxies as needed.
resource "google_compute_firewall" "allow_egress_all" {
  name    = "${local.naming_prefix}-egress-all"
  network = google_compute_network.vpc.name

  direction = "EGRESS"
  priority  = 65534 # Lower priority (higher number) to make room for specific rules

  allow {
    protocol = "all"
  }

  destination_ranges = ["0.0.0.0/0"]
}

# Example ingress SSH rule — for demos only. In real use, limit sources and/or use IAP/bastions.
resource "google_compute_firewall" "allow_ingress_ssh" {
  name    = "${local.naming_prefix}-allow-ssh"
  network = google_compute_network.vpc.name

  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.firewall_allowed_sources
  target_tags   = ["ssh-allowed"] # Tag instances with this to receive SSH ingress
}
