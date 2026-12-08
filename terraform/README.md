# terraform/

Provisions the **disposable** side of the lab only: redirector droplets, their
DNS A records, and a cloud firewall. The durable team server is never managed
here (see [ADR 0001](../docs/adr/0001-redirectors-are-disposable-the-team-server-is-not.md)
and [ADR 0002](../docs/adr/0002-team-server-stays-in-the-lab-never-exposed.md)),
so `terraform destroy` can only remove throwaway infrastructure.

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars   # .gitignored
export DIGITALOCEAN_TOKEN=xxxx
terraform init
terraform plan
terraform apply
```

`terraform output redirectors` prints the name, IP, and FQDN of each
redirector — the values the Ansible inventory needs.

## Notes

- `operator_cidr` is validated to reject `0.0.0.0/0`: SSH is never open to the
  whole internet.
- The firewall allows 80/443 inbound (ACME + C2) and SSH from the operator /32.
  The team-server listener is not reachable from the cloud side at all;
  redirectors reach it over WireGuard, configured by Ansible.
- Providers and the base image slug are pinned. Bump deliberately.
- Reference implementation is DigitalOcean because external redirectors have to
  be publicly reachable. Any VPS provider works; swap the provider block and the
  `digitalocean_droplet`/`digitalocean_record`/`digitalocean_firewall` resources.
