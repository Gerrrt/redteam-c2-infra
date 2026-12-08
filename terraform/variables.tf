variable "do_token" {
  description = "DigitalOcean API token. Prefer the DIGITALOCEAN_TOKEN env var."
  type        = string
  sensitive   = true
  default     = null
}

variable "project_name" {
  description = "Tag/name prefix for all resources, so teardown is unambiguous."
  type        = string
  default     = "redteam-c2-lab"
}

variable "region" {
  description = "DigitalOcean region for the disposable redirectors."
  type        = string
  default     = "nyc3"
}

variable "droplet_size" {
  description = "Redirector size. Redirectors are tiny; the smallest is plenty."
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "redirector_count" {
  description = "How many disposable redirectors to stand up."
  type        = number
  default     = 1

  validation {
    condition     = var.redirector_count >= 1 && var.redirector_count <= 10
    error_message = "A lab needs between 1 and 10 redirectors."
  }
}

variable "c2_domain" {
  description = "Domain managed in DigitalOcean DNS for the redirector A records."
  type        = string
}

variable "redirector_subdomain" {
  description = "Subdomain label for redirectors; the Nth gets <label><N>.<domain>."
  type        = string
  default     = "cdn"
}

variable "ssh_key_fingerprint" {
  description = "Fingerprint of the SSH key (already in your DO account) for operator access."
  type        = string
}

variable "operator_cidr" {
  description = "CIDR allowed to SSH to redirectors (your operator IP /32). Not 0.0.0.0/0."
  type        = string

  validation {
    condition     = var.operator_cidr != "0.0.0.0/0"
    error_message = "Refusing to expose SSH to the whole internet. Set operator_cidr to your /32."
  }
}
