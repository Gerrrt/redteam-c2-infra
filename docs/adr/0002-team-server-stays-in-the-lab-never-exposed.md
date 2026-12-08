# ADR 0002: The team server stays in the lab and is never internet-exposed

## Status
Accepted.

## Context
The simplest setup puts the team server on a cloud host with a public listener.
It is also the setup that exposes the most valuable host to the whole internet
and couples operator access to the implant path.

## Decision
Run the team server inside the lab (the HomeLab red-team VLAN, behind pfSense,
default-deny). No public IP, no port-forward. The only ingress is the C2
listener bound to the WireGuard interface, reachable only by redirectors.
Operators connect over the lab VPN — a separate plane from the implant path.

## Consequences
- The durable host is never a direct scan or exploit target from the internet.
- Identifying C2 infrastructure (a redirector) reveals nothing about how
  operators authenticate or where they connect from.
- The lab firewall, not a cloud security group, is the backstop — which is also
  where the HomeLab's telemetry already watches.
- Cost: the team server's availability is tied to the lab and its VPN.
