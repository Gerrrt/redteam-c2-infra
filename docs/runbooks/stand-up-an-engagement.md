# Runbook: stand up an engagement

**When:** starting a new authorized lab engagement.

1. `cp SCOPE.md.example SCOPE.md` and fill it in. Do not skip. Nothing else runs
   until this exists.
2. `make preflight` — confirms the scope file exists and the required tools are
   installed.
3. `cd terraform && cp terraform.tfvars.example terraform.tfvars`, fill in the
   token, domain, SSH key, `redirector_count`, and the lab WireGuard public key.
4. `terraform init && terraform plan` — read the plan.
5. `terraform apply` — provisions redirectors, DNS, firewall.
6. `cd ../ansible`, fill in `inventory.ini` and `group_vars/all.yml` from the
   examples and the Terraform outputs.
7. `ansible-playbook site.yml` — configures team server then redirectors.
8. Verify per [`../lab-setup.md`](../lab-setup.md) step 5: decoy answers the
   public domain, profile traffic reaches the listener, server sees only
   redirector tunnel IPs.
9. Distribute operator configs out of band. Record the engagement.
