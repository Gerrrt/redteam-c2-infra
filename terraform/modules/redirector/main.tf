# A single disposable redirector droplet. Stateless by design: nothing here is
# worth recovering, so the module is safe to taint and recreate at will.

resource "digitalocean_droplet" "this" {
  name     = var.name
  region   = var.region
  size     = var.size
  image    = var.image
  ssh_keys = [var.ssh_key]
  tags     = var.tags

  # No user_data secrets. Configuration is Ansible's job, over SSH, after the
  # host exists — so nothing sensitive lands in the droplet's metadata.
  droplet_agent = false

  graceful_shutdown = true
}
