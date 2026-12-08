terraform {
  required_version = ">= 1.6.0"

  # The module declares its provider source so digitalocean resolves to
  # digitalocean/digitalocean (not the default hashicorp/ namespace).
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.43"
    }
  }
}
