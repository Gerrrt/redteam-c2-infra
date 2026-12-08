# ADR 0003: Redirectors filter on the C2 profile, not on tool fingerprints

## Status
Accepted.

## Context
A redirector has to decide which inbound requests are C2 and which are
scanners, researchers, and stray browsers. One tempting approach is to key the
decision on tool artifacts — a specific user-agent, a default URI. Those change
the moment anything is recompiled or reconfigured, in either direction.

## Decision
Admit traffic that matches the engagement's **C2 profile** — the path, method,
header set, and request shape defined in `profiles/` and shared by the implant
config and the nginx rules. Everything else goes to the decoy. The profile is
the single source of truth for both ends.

## Consequences
- The implant and the redirector cannot drift apart; they read the same profile.
- The filter does not break when the tool is updated, because it keys on the
  agreed contract rather than on a default string.
- This mirrors the defensive principle from the companion work: *detect on the
  invariant, not the IOC.* Building the offense on the invariant is what makes
  the lab honest.
- Cost: changing the profile means regenerating implants and re-rendering the
  redirector config together.
