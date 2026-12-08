# Lab setup

This is the first-time setup for a lab you own. If you do not own or are not
explicitly authorized to operate every host named in `SCOPE.md`, stop here.

## Prerequisites

| Tool | Version pinned in | Why |
|------|-------------------|-----|
| Terraform | `terraform/versions.tf` (`>= 1.6`) | Provisions redirectors, DNS, firewall |
| Ansible | `ansible-core` (CI pins the version) | Configures team server + redirectors; roles use only `ansible.builtin` |
| A cloud account | `terraform.tfvars` | Hosts the disposable redirectors |
| A registered domain | `terraform.tfvars` | C2 domain for the redirector cert |
| WireGuard | installed by Ansible | Tunnel between redirector and lab |
| A lab host for Sliver | your lab | The durable team server |

The team server host is **not** provisioned by Terraform — it lives in your
lab. Terraform only ever touches disposable cloud resources, so a stray
`terraform destroy` can never take out the durable side.

## 1. Write the scope file

```bash
cp SCOPE.md.example SCOPE.md
$EDITOR SCOPE.md
```

Fill in who authorized the engagement, the window, and the exact hosts and
domains in scope. `make preflight` reads this file's existence as the gate for
everything else.

## 2. Provision the redirectors

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
$EDITOR terraform.tfvars        # token, domain, ssh key, redirector_count, lab WireGuard pubkey
terraform init
terraform plan                  # read it
terraform apply
```

This creates the droplet(s), an A record per redirector under your C2 domain,
and a cloud firewall that allows only 80/443 inbound (for ACME + C2) and SSH
from your operator IP. Outputs include each redirector's IP and the values the
Ansible inventory needs.

## 3. Stand up the team server (in the lab)

Put the lab Sliver host in `ansible/inventory.ini` under `[teamserver]` and run:

```bash
cd ../ansible
cp inventory.ini.example inventory.ini
cp group_vars/all.yml.example group_vars/all.yml
$EDITOR inventory.ini group_vars/all.yml
ansible-playbook teamserver.yml
```

This installs a pinned Sliver release, runs it as a systemd service in
multiplayer mode, generates per-operator mTLS configs, and brings up the lab
side of the WireGuard tunnel. Operator configs are written to a path that is
`.gitignore`d; distribute them out of band.

## 4. Configure the redirectors

```bash
ansible-playbook redirectors.yml
```

This hardens each host (`common` role), obtains a Let's Encrypt certificate,
installs the filtered nginx config generated from your C2 profile, brings up
the redirector side of the WireGuard tunnel, and points matched traffic at the
team server's listener.

`ansible-playbook site.yml` runs both in order.

## 5. Verify

- `curl https://<c2-domain>/` from outside the lab should land on the **decoy**,
  not the team server.
- A request that matches the C2 profile path should reach the listener (test
  with a lab implant, never against anything out of scope).
- From the team server, confirm the only inbound C2 connections come from
  redirector tunnel IPs.

See [`operations.md`](./operations.md) for day-to-day use and
[`teardown.md`](./teardown.md) for leaving nothing behind.
