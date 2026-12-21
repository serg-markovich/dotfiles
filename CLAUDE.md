# dotfiles

Public repo. A **chezmoi source state** (zsh, git, VS Code configs, SSH key), not an application:
no build, no tests, no package manager. Secrets are age-encrypted.

## Never
- Never commit plaintext secrets: add them only via `chezmoi add --encrypt`; other secrets live in `~/.secrets` (git- and apply-ignored).
- Never hardcode `/home/<user>/` in `dot_*` / `private_dot_*` files: use `$HOME` (enforced by `scripts/check-hardcoded-paths.sh`).
- Never change the age recipient in `.chezmoi.toml.tmpl` without re-encrypting all `encrypted_*` files.
- Never drop the executable bit on `install.sh` or `scripts/check-hardcoded-paths.sh`.
- Never remove `.chezmoiignore` entries: repo meta (`README.md`, `AGENTS.md`, `docs/`, ...) must not land in `$HOME`; `install.sh` and `.secrets` must not be applied.
- Never run `chezmoi apply` or `install.sh` on the real machine unless asked.
- Do not add `package.json`, bundlers, test frameworks, or Make targets beyond `verify`.

## Commands
- Verify (the CI gate): `make verify` (= `pre-commit run --all-files`: hardcoded-path check + gitleaks)
- Preview: `chezmoi diff` · Apply: `chezmoi apply` (only when asked)
- Manage files: `chezmoi edit ~/.zshrc` · `chezmoi add ~/.file` · `chezmoi add --encrypt ~/.ssh/id_ed25519`
- Bootstrap: `./install.sh` → `chezmoi init --apply --keep-going serg-markovich`

## Where things live
- Managed files at repo root: `dot_zshrc`, `dot_gitconfig`, `dot_gitignore_global`, `private_dot_config/...` (VS Code settings), `private_dot_ssh/` (public key + age-encrypted private key), `private_dot_claude/` (symlink `~/.claude/CLAUDE.md` → `_hub/docs/context/global-claude.md`; `private_` keeps `~/.claude` at 0700).
- Naming: `dot_` → `.file`, `private_` → mode 0600, `encrypted_` → age-decrypted on apply, `.tmpl` → Go template.
- `.chezmoi.toml.tmpl` — age identity/recipient; `.chezmoiignore` — what is not applied.
- `packages-*.txt`, `vscode-extensions.txt` — reference snapshots, not applied automatically.
- CI: `lint-dotfiles.yml` (pre-commit), `verify-bootstrap.yml` (bootstrap in clean `ubuntu:24.04`).

## Code conventions
- Bash scripts: `set -euo pipefail`; `install.sh`: POSIX `sh` with `set -e`; no third-party dependencies.
- `verify-bootstrap.yml` runs `install.sh`: changing its flags (`--keep-going`) requires updating the workflow.

## Done means
- `make verify` passes.

## Plan and decisions
- Plan and queue: `docs/plan.md`.
- Before architectural changes, check `docs/decisions.md`.
