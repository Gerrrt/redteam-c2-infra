# ADR 0001: Redirectors are disposable, the team server is not

## Status
Accepted.

## Context
C2 infrastructure gets identified. A domain gets categorized, an IP lands on a
block list, a redirector is fingerprinted. The question is not whether a host
burns but what it costs when it does.

## Decision
Split the infrastructure into a disposable public tier (redirectors) and a
durable private tier (the team server). Redirectors hold no state and are
managed entirely by Terraform; the team server holds all state and is never
managed by Terraform.

## Consequences
- A burned redirector is a `terraform destroy` + `terraform apply`, not a
  rebuild of the engagement.
- The team server's history, session state, and loot never sit on a host that
  faces the target side.
- Terraform physically cannot destroy the durable side, because it never
  managed it — a safety property, not a convention.
- Cost: one extra tunnel hop and the WireGuard setup between tiers.
