# Runbook: emergency teardown

**When:** you need all public infrastructure down immediately.

1. `cd terraform && terraform destroy -auto-approve` — removes every droplet,
   DNS record, and firewall rule. This is the fastest single action and it
   cannot touch the team server (Terraform never managed it).
2. If Terraform is unavailable, from the cloud console: delete the droplets
   first (kills the listeners), then the DNS records, then the firewall.
3. On the team server: stop the Sliver service (`systemctl stop sliver-server`)
   and bring down the WireGuard interface if you want it fully dark.

## Afterward (not under time pressure)
- Confirm `terraform state list` is empty; import and destroy any orphan the
  console delete left behind.
- Revoke certs for the retired domain.
- Archive session history and loot to the lab.
- Rotate operator configs.
- Run the full checklist in [`../teardown.md`](../teardown.md).
