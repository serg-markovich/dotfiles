# PLAN — dotfiles

## Goal

Reproducible workstation setup (zsh, git, VS Code) via chezmoi: one command bootstraps a new machine; secrets via age, checks via gitleaks + pre-commit + CI.

## Status

MAINTENANCE — a working setup with automated bootstrap and CI; not under active development, maintained on demand.

## Next steps

- [ ] Maintain as needed: new packages in `packages-*.txt` / `vscode-extensions.txt`, edits to `dot_*` files.
- [ ] TODO: no standing tasks — update this plan at the first real change.

## Not now

- Changing the age recipient without re-encrypting `encrypted_*` — breaks decryption.
- Auto-applying `packages-*.txt` — they are reference snapshots, not applied.

## Open questions

- Should the package lists be synced with the actual machine state (versions of chezmoi/age are currently TODO in AGENTS.md)?

## Links

- [AGENTS.md](../AGENTS.md), [CONTEXT.md](../CONTEXT.md), [README.md](../README.md)
- `../_hub/context/` — shared workspace context.
