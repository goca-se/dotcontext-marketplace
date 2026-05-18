.PHONY: validate-manifest check

validate-manifest:
	@bash scripts/validate-manifest.sh

check: validate-manifest
