# The DigitalOcean token is supplied via the DIGITALOCEAN_TOKEN environment
# variable or var.do_token. Never commit it; terraform.tfvars is .gitignored.
provider "digitalocean" {
  token = var.do_token
}
