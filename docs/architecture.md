# Architecture

## The problem this solves

A red-team lab that runs C2 off a single internet-facing box teaches the wrong
lessons. The team server ends up exposed, every operator connects to the same
host that the implants call home to, and when that host is identified the whole
engagement — history, session state, loot — is on the burned machine.

Real operations split the two concerns. The host that implants talk to is cheap,
public, and disposable. The host the operators work from is private, durable,
and never directly reachable from the target side. This lab is built the same
way, at lab scale.

## Components

### Team server — durable, private

A single [Sliver](https://github.com/BishopFox/sliver) server runs **inside the
lab**, on an isolated VLAN (in my case the red-team segment of the
[HomeLab](https://github.com/Gerrrt/HomeLab), behind pfSense with default-deny to
everything else). It runs in multiplayer mode so operator clients connect over
mTLS with per-operator configs.

It is never assigned a public address and never has a port forwarded to it. The
only ingress it accepts is the C2 listener, and the only thing allowed to reach
that listener is the redirector tier, over a single WireGuard tunnel. Operators
reach it on the management plane (SSH / the lab VPN), which is a different path
entirely from the one implants use.

### Redirectors — disposable, public

One or more small cloud VPS hosts (the Terraform targets DigitalOcean droplets;
any provider works) sit in front of the team server. Each runs an HTTPS
listener with a Let's Encrypt certificate for the engagement domain and does
exactly one job: decide whether an inbound request is C2 traffic.

- **If it matches the C2 profile** (path, method, headers, and the expected
  request shape), the request is proxied over the WireGuard tunnel to the team
  server's listener.
- **If it does not**, it is served or redirected to a benign decoy — a real
  site, a 302 to a vendor page, whatever the engagement's cover story is.
  Scanners, researchers, and stray browsers never see the C2 endpoint and never
  reach the team server.

Redirectors hold no state. Burn one and you destroy it and apply a new one; the
engagement does not notice.

### Management plane — separate from everything

Provisioning (Terraform) and configuration (Ansible) reach the redirectors over
SSH with key auth only — password auth and root login are disabled by the
`common` role. The team server is reached over the lab VPN. Neither path shares
anything with the implant to redirector to team-server data path, so identifying
C2 infrastructure tells an observer nothing about how operators get in.

## Data flow

```mermaid
flowchart TB
    implant["Implant (lab target)"]
    subgraph public["Public - disposable"]
        redir["HTTPS redirector / nginx or mod_rewrite / Let's Encrypt"]
        decoy["Decoy site"]
    end
    subgraph lab["Lab - private, default-deny"]
        wg["WireGuard endpoint"]
        sliver["Sliver team server / mTLS multiplayer"]
    end
    operator["Operator client"]

    implant -- "HTTPS, matches C2 profile" --> redir
    redir -- "matched: proxy over tunnel" --> wg
    wg --> sliver
    redir -- "not matched: everything else" --> decoy
    operator -- "lab VPN + mTLS (management plane)" --> sliver
```

## Why these boundaries

| Boundary | Enforced by | What it buys |
|----------|-------------|--------------|
| Team server has no public IP | Lab firewall (pfSense), no port-forward | The durable host is never a direct target |
| Only redirectors reach the listener | WireGuard + cloud firewall allowlist | Identifying a redirector does not grant access to the server |
| Redirector admits only C2-profile traffic | nginx/mod_rewrite rules keyed to the profile | Incidental scanners never touch C2; the server sees only intended traffic |
| Management path is separate from the C2 path | SSH keys / lab VPN, distinct from the tunnel | Burning the C2 side does not expose operator access |

## Scaling the lab

The redirector module takes a count. Two common shapes:

- **Short-haul / long-haul:** one redirector tier for interactive sessions and a
  separate tier for low-and-slow beacons, so a burned interactive redirector
  does not cost you the long-haul channel.
- **Per-domain:** one redirector per engagement domain, each with its own
  certificate and decoy, so domains can be rotated independently.

Both are just a higher `redirector_count` plus per-instance variables; the
module does not change.

## What this lab is for

The point of building C2 infrastructure *correctly* in a lab is not to practice
hiding. It is to generate the traffic and host-side artifacts that detection
engineering has to work against, end to end — the same reason the
[HomeLab](https://github.com/Gerrrt/HomeLab) exists and the same question
[opseclint](https://github.com/ezekiellabs/opseclint) asks: *what would a
defender see?* A redirector that filters on the C2 profile, a listener that
speaks mTLS, a beacon on a jittered interval — each leaves a signature, and a
detection that fires against this lab is a detection that proves something.
