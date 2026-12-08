# Disposable public redirector tier. The durable team server lives in the lab
# and is intentionally NOT managed here (ADR 0001, ADR 0002) — a terraform
# destroy can only ever remove throwaway cloud resources.

module "redirector" {
  source = "./modules/redirector"

  count = var.redirector_count

  name    = "${var.project_name}-redir-${count.index + 1}"
  region  = var.region
  size    = var.droplet_size
  ssh_key = var.ssh_key_fingerprint
  tags    = [var.project_name, "redirector", "disposable"]
}

# One A record per redirector under the C2 domain.
resource "digitalocean_record" "redirector" {
  count  = var.redirector_count
  domain = var.c2_domain
  type   = "A"
  name   = "${var.redirector_subdomain}${count.index + 1}"
  value  = module.redirector[count.index].ipv4
  ttl    = 300
}

# Cloud firewall: only 80/443 from anywhere (ACME + C2) and SSH from the
# operator /32. Everything else is dropped. The team-server listener is never
# reachable from here — redirectors reach it over WireGuard, out of band.
resource "digitalocean_firewall" "redirectors" {
  name        = "${var.project_name}-fw"
  droplet_ids = [for r in module.redirector : r.id]

  inbound_rule {
    protocol         = "tcp"
    port_range       = "80"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }
  inbound_rule {
    protocol         = "tcp"
    port_range       = "443"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }
  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = [var.operator_cidr]
  }

  # Outbound is left open so the redirector can reach the lab WireGuard endpoint
  # and ACME. Tighten to the known endpoints in a stricter lab.
  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
  outbound_rule {
    protocol              = "udp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}
