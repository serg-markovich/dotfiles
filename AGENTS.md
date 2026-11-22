# AGENTS.md — Rules & Environment for AI Assistants

This repository is a **chezmoi source state** (templates for home-directory configs), not an application.
There is no build step, no test framework, and no project-level package manager.

## Tech Stack

- **Languages:** POSIX `sh` (`install.sh`), `bash` (`scripts/check-hardcoded-paths.sh`), `zsh` (`dot_zshrc`).
- **Config manager:** [chezmoi](https://www.chezmoi.io) (installed from `get.chezmoi.io`).
- **Secret encryption:** `age` (ASCII-armored; recipient configured in `.chezmoi.toml.tmpl`).
- **Git hooks / lint:** `pre-commit` + `gitleaks` v8.21.2 (`.pre-commit-config.yaml`).
- **CI:** GitHub Actions (`.github/workflows/`), Ubuntu 24.04.
- **Package manifests:** `packages-apt.txt` (apt), `packages-snap.txt` (snap), `vscode-extensions.txt` (VS Code).
- **Runtime versions:** not pinned. CI uses `python-version: '3.12'` and the `ubuntu:24.04` image. Local chezmoi/age versions: `[UNKNOWN / NEEDS CHECK]`.

## Commands

Bootstrap on a new machine:

```bash
# Full bootstrap (downloads install.sh and applies the repo)
sh -c "$(curl -fsLS https://raw.githubusercontent.com/serg-markovich/dotfiles/main/install.sh)"

# Run the bootstrap locally from a clone
./install.sh

# Equivalent to what install.sh does
chezmoi init --apply --keep-going serg-markovich
```

Day-to-day work:

```bash
chezmoi diff                 # show differences between source state and $HOME
chezmoi apply                # apply changes
chezmoi edit ~/.zshrc        # edit a managed file
chezmoi add ~/.gitconfig     # start managing a file
chezmoi add --encrypt ~/.ssh/id_ed25519   # add a secret (age)
```

Lint / checks:

```bash
pre-commit run --all-files                      # both hooks (hardcoded-path + gitleaks)
scripts/check-hardcoded-paths.sh $(git ls-files 'dot_*' 'private_dot_*')
gitleaks detect --source .                      # if gitleaks is installed locally
```

Build / test: **none** (not applicable to dotfiles). Do not invent `npm test` / `make` targets.

## Architecture & Boundaries

- **Entrypoint:** `install.sh` → `chezmoi init --apply --keep-going serg-markovich`.
- **Managed configs (source state), repository root:**
  - `dot_zshrc` → `~/.zshrc`
  - `dot_gitconfig` → `~/.gitconfig`
  - `dot_gitignore_global` → `~/.gitignore_global`
  - `private_dot_config/private_Code/User/settings.json` → `~/.config/Code/User/settings.json`
  - `private_dot_ssh/id_ed25519.pub` → `~/.ssh/id_ed25519.pub`
  - `private_dot_ssh/encrypted_private_id_ed25519.age` → `~/.ssh/id_ed25519` (decrypted via age)
- **chezmoi configuration:** `.chezmoi.toml.tmpl` (age identity/recipient), `.chezmoiignore` (what not to apply).
- **Scripts:** `scripts/` — lint utilities only, no business logic.
- **CI:** `.github/workflows/` — `lint-dotfiles.yml` (pre-commit) and `verify-bootstrap.yml` (clean container).
- **Package manifests:** `packages-apt.txt`, `packages-snap.txt`, `vscode-extensions.txt` — reference snapshots, **not applied automatically**.

### chezmoi naming conventions

| Prefix/suffix | Meaning |
|---|---|
| `dot_` | becomes `.` (`dot_zshrc` → `.zshrc`) |
| `private_` | mode `0600` |
| `encrypted_` | decrypted via age on apply |
| `.tmpl` | Go template |

## Coding Conventions & Guardrails

- **Never hardcode `/home/<user>/`** in `dot_*` and `private_dot_*` files — use `$HOME`. Enforced by `scripts/check-hardcoded-paths.sh`.
- **Never commit plaintext secrets.** Add them only via `chezmoi add --encrypt`; non-git secrets live in `~/.secrets` (ignored by `.chezmoiignore`).
- **Do not change the age recipient** in `.chezmoi.toml.tmpl` without re-encrypting `encrypted_*` files — otherwise apply cannot decrypt.
- **Do not drop the executable bit** on `install.sh` and `scripts/check-hardcoded-paths.sh` (CI runs `chmod +x`, but local `pre-commit` relies on the bit).
- **`install.sh` and `.secrets` are excluded from apply** via `.chezmoiignore`; do not "fix" that.
- **Keep `install.sh` working** — `verify-bootstrap.yml` runs it; do not change flags (`--keep-going`) without updating the workflow.
- **Shell style:** `set -euo pipefail` in bash scripts, `set -e` in `install.sh`; no third-party dependencies.
- **Do not add** `package.json`, bundlers, or test frameworks — this is not an application.
