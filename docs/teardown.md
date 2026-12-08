# Teardown

Leaving nothing behind is part of the engagement, not an afterthought. The
teardown is documented as carefully as the stand-up because the version of you
at the end of an engagement is tired and it should not have to improvise.

## Routine teardown

```bash
make teardown          # or:
cd terraform && terraform destroy
```

`terraform destroy` removes every disposable resource: droplets, DNS records,
and the cloud firewall. Because Terraform never managed the team server, this
cannot touch the durable side.

## Checklist

- [ ] `terraform destroy` completed with no resources remaining
      (`terraform state list` is empty).
- [ ] DNS A records for the C2 domain are gone (confirm with `dig`).
- [ ] Let's Encrypt certificates for the engagement domain revoked if the domain
      is being retired.
- [ ] Team server session history and loot archived to the lab, off any cloud
      host.
- [ ] Operator configs for this engagement rotated or destroyed.
- [ ] WireGuard peer entries for the destroyed redirectors removed from the
      team server.
- [ ] `SCOPE.md` archived with the engagement record (it is `.gitignore`d, so it
      is not in the repo — keep it with the report).

## Emergency teardown

If you need everything down *now*, see
[`runbooks/emergency-teardown.md`](./runbooks/emergency-teardown.md). It favors
speed over tidiness and lists the cleanup to do afterward.
