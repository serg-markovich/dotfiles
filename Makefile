.PHONY: verify

# The single check for agents and CI: hardcoded-path check + gitleaks.
verify:
	@command -v pre-commit >/dev/null || { echo "pre-commit not installed: pipx install pre-commit"; exit 1; }
	pre-commit run --all-files
