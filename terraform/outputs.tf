output "redirectors" {
  description = "Redirector hosts: name, public IP, and FQDN. Feed into the Ansible inventory."
  value = [
    for i in range(var.redirector_count) : {
      name = module.redirector[i].name
      ipv4 = module.redirector[i].ipv4
      fqdn = "${var.redirector_subdomain}${i + 1}.${var.c2_domain}"
    }
  ]
}

output "c2_domain" {
  description = "The C2 domain implants point at."
  value       = var.c2_domain
}
