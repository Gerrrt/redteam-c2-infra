variable "name" {
  description = "Droplet name."
  type        = string
}

variable "region" {
  type = string
}

variable "size" {
  type = string
}

variable "image" {
  description = "Base image. Pinned to a Debian LTS slug (ADR 0004)."
  type        = string
  default     = "debian-12-x64"
}

variable "ssh_key" {
  description = "SSH key fingerprint for operator access."
  type        = string
}

variable "tags" {
  type    = list(string)
  default = []
}
