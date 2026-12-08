terraform {
  required_version = ">= 1.6.0"

  # Providers are pinned (ADR 0004). Bump deliberately.
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.43"
    }
  }
}
