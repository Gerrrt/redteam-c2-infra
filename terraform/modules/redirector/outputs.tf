output "id" {
  value = digitalocean_droplet.this.id
}

output "name" {
  value = digitalocean_droplet.this.name
}

output "ipv4" {
  value = digitalocean_droplet.this.ipv4_address
}
