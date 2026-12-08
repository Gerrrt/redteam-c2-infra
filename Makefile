# redteam-c2-infra — lab stand-up / teardown.
# Everything gates on preflight, which requires SCOPE.md to exist.

.PHONY: help preflight plan stand-up teardown fmt lint

help:
	@echo "preflight  - require SCOPE.md + tools before anything runs"
	@echo "plan       - terraform plan (reads scope gate first)"
	@echo "stand-up   - terraform apply + ansible site.yml"
	@echo "teardown   - terraform destroy (disposable tier only)"
	@echo "fmt        - terraform fmt"
	@echo "lint       - ansible-lint + yamllint + terraform validate"

preflight:
	@bash scripts/preflight.sh

plan: preflight
	cd terraform && terraform init -input=false && terraform plan

stand-up: preflight
	cd terraform && terraform init -input=false && terraform apply
	cd ansible && ansible-playbook site.yml

teardown:
	@bash scripts/teardown.sh

fmt:
	cd terraform && terraform fmt -recursive

lint:
	cd terraform && terraform init -backend=false -input=false && terraform validate
	cd ansible && ansible-lint || true
	yamllint ansible || true
