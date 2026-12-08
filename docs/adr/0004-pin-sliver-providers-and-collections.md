# ADR 0004: Pin the Sliver version, Terraform providers, and Ansible collections

## Status
Accepted.

## Context
"Install the latest" means a stand-up six months from now is a different
stand-up, and a lab that cannot be reproduced cannot be trusted to produce the
same telemetry twice.

## Decision
Pin everything that stands the lab up: the Sliver release in
`ansible/roles/sliver_teamserver/defaults`, provider versions in
`terraform/versions.tf`, and the base image slug in the redirector module.
The Ansible roles use only `ansible.builtin` modules, so there is no external
collection to drift.
Bumping a version is a deliberate, reviewed change.

## Consequences
- A stand-up is reproducible: the same inputs give the same lab.
- Detection work done against this lab stays valid, because the thing being
  detected did not silently change underneath it.
- Cost: pinned versions must be bumped on purpose to pick up fixes, which is the
  intended trade.
