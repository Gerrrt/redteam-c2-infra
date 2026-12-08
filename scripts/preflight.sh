#!/usr/bin/env bash
# Preflight gate. Nothing stands up until SCOPE.md exists (the scope file is the
# first artifact of every engagement) and the required tools are installed.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0

if [[ ! -f "$repo_root/SCOPE.md" ]]; then
  echo "REFUSING: $repo_root/SCOPE.md does not exist."
  echo "  Write the scope file first:  cp SCOPE.md.example SCOPE.md && \$EDITOR SCOPE.md"
  echo "  Authorization is settled before capability. This is not skippable."
  fail=1
else
  echo "ok: SCOPE.md present"
fi

for tool in terraform ansible ansible-playbook; do
  if command -v "$tool" >/dev/null 2>&1; then
    echo "ok: $tool ($("$tool" --version 2>/dev/null | head -1))"
  else
    echo "MISSING: $tool is not installed"
    fail=1
  fi
done

if [[ "$fail" -ne 0 ]]; then
  echo "Preflight failed. Resolve the items above before standing up."
  exit 1
fi
echo "Preflight passed."
