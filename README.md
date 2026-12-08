# redteam-c2-infra

Infrastructure-as-code for a **red-team command-and-control lab**: a Sliver team
server that stays inside an isolated lab network, fronted by disposable HTTPS
redirectors, stood up with Terraform and configured with Ansible.

> ### Authorized lab use only
>
> This repository builds offensive infrastructure for a **controlled, isolated
> lab you own or are explicitly authorized to operate**. It exists so that
> detection engineering has realistic C2 traffic to catch, not so that anyone
> can point a team server at something they do not own.
>
> Nothing here runs until a `SCOPE.md` file exists that names what the
> engagement is allowed to touch — the stand-up refuses to proceed without it.
> That is not a formality. It is the first rule of every engagement I run, and
> it is enforced in the tooling rather than trusted to memory. See
> [`SCOPE.md.example`](./SCOPE.md.example).
>
> This is **not** an evasion toolkit. The redirector filtering here is ordinary
> operational hygiene — it keeps the team server off the open internet and
> produces traffic that looks like infrastructure rather than a port scan. The
> companion [HomeLab](https://github.com/Gerrrt/HomeLab) and
> [opseclint](https://github.com/ezekiellabs/opseclint) projects are the other
> half of the table: they exist to *detect* exactly this.

## What this builds

```
                 Internet
                    │
        ┌───────────┴───────────┐
        │  HTTPS redirector(s)   │   disposable cloud VPS, Let's Encrypt TLS
        │  nginx / mod_rewrite   │   valid C2 → team server, everything else → decoy
        └───────────┬───────────┘
                    │  single locked-down upstream (WireGuard)
        ════════════╪════════════  lab boundary (default-deny)
                    │
        ┌───────────┴───────────┐
        │   Sliver team server   │   isolated lab VLAN, never internet-exposed
        │   mTLS / multiplayer   │   only the redirectors can reach the listener
        └────────────────────────┘
```

The design in one sentence: **redirectors are disposable and public, the team
server is durable and private, and the only thing that crosses the lab boundary
is one authenticated tunnel.** If a redirector is burned, you destroy it and
`terraform apply` a new one; the team server, its history, and its loot never
moved.

See [`docs/architecture.md`](./docs/architecture.md) for the full rationale and
the data flow.

## Layout

| Path | What it is |
|------|------------|
| [`terraform/`](./terraform) | Provisions redirector VPS hosts, DNS records, and a locked-down cloud firewall. Team server stays in the lab, so Terraform never touches it. |
| [`ansible/`](./ansible) | Configures the Sliver team server (lab host) and the redirectors (cloud hosts) from two inventories. |
| [`redirectors/`](./redirectors) | Standalone reference configs: a filtered nginx reverse proxy and an Apache `mod_rewrite` redirector. |
| [`profiles/`](./profiles) | Example Sliver HTTP C2 profile the redirector rules are matched against. |
| [`docs/`](./docs) | Architecture, lab setup, operations, teardown, plus ADRs and runbooks. |
| [`scripts/`](./scripts) | Preflight (scope-file gate + tool checks) and teardown wrappers. |
| [`Makefile`](./Makefile) | `make preflight`, `make plan`, `make stand-up`, `make teardown`. |

## Quick start (in a lab you own)

```bash
# 0. Write down what is in scope. Nothing runs before this exists.
cp SCOPE.md.example SCOPE.md && $EDITOR SCOPE.md

# 1. Provision disposable redirectors + DNS + firewall.
cd terraform && cp terraform.tfvars.example terraform.tfvars && $EDITOR terraform.tfvars
terraform init && terraform apply

# 2. Configure the team server (lab) and redirectors (cloud).
cd ../ansible && cp inventory.ini.example inventory.ini && $EDITOR inventory.ini
ansible-playbook site.yml

# 3. When finished, leave nothing behind.
make teardown
```

Or drive the whole thing from the repo root with `make preflight && make stand-up`.

## Design principles

- **Authorization is settled before capability.** The scope file is the first
  artifact of every engagement and everything else is younger than it.
- **The team server never touches the open internet.** Only redirectors are
  public; only redirectors can reach the listener; management is a separate
  plane.
- **Redirectors are cattle.** Pinned, reproducible, and thrown away the moment
  they are suspected. A burned redirector is a `terraform apply`, not an
  incident.
- **Filter on the invariant, not the tool.** The redirector admits traffic that
  matches the C2 profile and sends everything else to a decoy — keyed to the
  profile, not to a user-agent string that changes on recompile.
- **Pin everything.** Sliver version, Terraform providers, and Ansible
  collections are pinned so a stand-up six months from now is the same
  stand-up.
- **Written to be inherited.** ADRs explain *why*, runbooks explain *how*, and
  the teardown is documented as carefully as the stand-up.

## License

[MIT](./LICENSE). Use it in your own authorized lab.
