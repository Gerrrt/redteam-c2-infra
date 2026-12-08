# Runbook: rotate a burned redirector

**When:** a redirector IP/domain is blocked, categorized, or otherwise suspect.
This is routine.

1. Note which redirector is affected (`terraform output redirectors`).
2. If only the host is burned but the domain is clean:
   - `terraform taint` the droplet (or reduce/raise `redirector_count` to cycle
     it) and `terraform apply` to get a fresh host and IP.
   - `ansible-playbook redirectors.yml --limit <new-host>` to reconfigure.
   - Update the DNS target if it did not move automatically.
3. If the domain is also burned:
   - Register/rotate to a new C2 domain in `terraform.tfvars`.
   - `terraform apply` for the new A record and cert, then rerun the playbook.
   - Regenerate implants against the new domain (`operations.md`).
4. Remove the old redirector's WireGuard peer from the team server.
5. The team server did not move. Sessions already established may need to
   re-establish on the new domain; existing loot and history are untouched.
