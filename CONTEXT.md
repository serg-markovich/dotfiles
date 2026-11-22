# CONTEXT.md — Technical Snapshot & Tech Debt

Project type: personal dotfiles managed with **chezmoi**. There is no application, database, or API server.

## Project Map

```
dotfiles/
├── .chezmoi.toml.tmpl        # chezmoi config: encryption = age, identity, recipient
├── .chezmoiignore            # excludes .secrets and install.sh from apply
├── .pre-commit-config.yaml   # local hardcoded-path hook + gitleaks v8.21.2
├── .github/workflows/
│   ├── lint-dotfiles.yml     # pre-commit on push/PR to main
│   └── verify-bootstrap.yml  # bootstrap in ubuntu:24.04 + smoke checks
├── install.sh                # bootstrap: installs chezmoi, runs init --apply
├── dot_zshrc                 # ~/.zshrc (oh-my-zsh, aliases, env, PATH)
├── dot_gitconfig             # ~/.gitconfig (user, aliases, rebase)
├── dot_gitignore_global      # ~/.gitignore_global (OS/editor/secrets patterns)
├── packages-apt.txt          # apt package snapshot (reference only)
├── packages-snap.txt         # snap package snapshot (reference only)
├── vscode-extensions.txt     # VS Code extension list
├── private_dot_config/private_Code/User/
│   └── settings.json         # ~/.config/Code/User/settings.json
├── private_dot_ssh/
│   ├── id_ed25519.pub        # public SSH key (not a secret)
│   └── encrypted_private_id_ed25519.age  # private key, encrypted with age
└── scripts/
    └── check-hardcoded-paths.sh  # lint: forbids /home/<user>/ in dot_* files
```

## Entrypoints & Data Flow

1. **Bootstrap:** the user runs `install.sh` (or `curl ... | sh`).
2. `install.sh` installs chezmoi from `get.chezmoi.io` and runs
   `chezmoi init --apply --keep-going serg-markovich`.
3. chezmoi clones the repo, reads `.chezmoi.toml.tmpl` (age identity `~/.config/chezmoi/key.txt`),
   honors `.chezmoiignore`, renders `.tmpl` files, and writes files into `$HOME`.
4. `encrypted_*` files are decrypted with the age key. If the key is missing, `--keep-going`
   keeps applying the rest — the SSH key is simply skipped.
5. **Checks:** `pre-commit` locally and in CI (`lint-dotfiles.yml`); `verify-bootstrap.yml`
   runs the bootstrap in a clean container and verifies `.gitconfig`, `.zshrc`, `$HOME` in PATH,
   and that SSH decryption fails safely.

## External Dependencies

- **chezmoi** — installed by `install.sh`.
- **age** — required to decrypt `encrypted_private_id_ed25519.age`; the identity file `~/.config/chezmoi/key.txt` is **not in the repo** (transferred separately).
- **gitleaks v8.21.2** — pre-commit hook (also listed in the apt manifest).
- **pre-commit** — runs hooks locally (listed in `packages-apt.txt`).
- **Shell environment (not installed by this repo):** oh-my-zsh (`~/.oh-my-zsh`), `nvm` (`~/.nvm`), `direnv`, `fzf`/`z`, `bat`/`batcat`, `kubectx`/`kubens`, `kubectl`, `terraform`, `docker`.
- **Environment variables (not stored in the repo):**
  - `OPENROUTER_API_KEY` — used by `dot_zshrc` for `ANTHROPIC_AUTH_TOKEN`.
  - `ANTHROPIC_BASE_URL` / `ANTHROPIC_MODEL` — set directly in `dot_zshrc` (not secrets).
  - `ANTHROPIC_API_KEY` — intentionally empty.
  - Local files: `~/.secrets` and `~/eigenbase/.env` (sourced in `dot_zshrc`, absent from git).
- **`.env.example`:** absent. `[UNKNOWN / NEEDS CHECK]`

## Tech Debt & Risks

- **No root `.gitignore`.** There is no junk right now, but nothing prevents accidentally committing artifacts/IDE folders. `[NEEDS CHECK]`
- **Package manifests are not automated.** `packages-apt.txt` / `packages-snap.txt` are snapshots; `install.sh` does not apply them.
- **Likely apt-manifest incompatibilities with Ubuntu 24.04:** `libaio1` (24.04 uses `libaio1t64`), `linux-generic-hwe-22.04`, `libllvm13`. `[NEEDS CHECK]` — the manifest was probably captured on an older system.
- **README Roadmap is stale:** "encrypt SSH", "export apt/snap manifest", "verify in clean Docker" are effectively done (age key, manifests, `verify-bootstrap.yml`).
- **`verify-bootstrap.yml` swallows errors:** the bootstrap step has `|| true`; real verification happens in later steps. Also `raw.githubusercontent.com/.../${{ github.sha }}` may be unavailable for a PR merge commit. `[NEEDS CHECK]`
- **Local `pre-commit` requires `pre-commit install`** — not documented in README; the `language: script` hook depends on the executable bit.
- **No version pins** for chezmoi and age; reproducibility depends on `latest`.
- **`install.sh` hardcodes the GitHub username `serg-markovich`** — expected for a personal repo, but not portable.
- **`dot_zshrc` silently skips missing dependencies** (`oh-my-zsh`, `nvm`, `fzf`, `direnv`) — the shell still starts, but with reduced functionality.
- **No tests** (acceptable for dotfiles) and no shellcheck hook, although `shellcheck` is in the apt manifest.
- **No `LICENSE`** — legal status undefined.
- **Single `main` branch, no tags** — linear history, no releases.

## Revival Effort Estimate

**Low.** The repo is small, current (last commit 2026-08-28), and already has a working bootstrap plus CI.
To run it today: install `chezmoi`/`age`, place the identity in `~/.config/chezmoi/key.txt`, run `./install.sh`; to update: refresh the apt manifest for Ubuntu 24.04 and sync the README roadmap.
