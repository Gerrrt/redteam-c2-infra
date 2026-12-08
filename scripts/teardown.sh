#!/usr/bin/env bash
# Destroy the disposable tier. Cannot touch the team server (Terraform never
# managed it). Prompts unless FORCE=1.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root/terraform"

if [[ "${FORCE:-0}" == "1" ]]; then
  terraform destroy -auto-approve
else
  terraform destroy
fi

echo
echo "Disposable infrastructure destroyed. Now finish the teardown checklist:"
echo "  docs/teardown.md  (archive history/loot, revoke certs, rotate operator configs)"
