# dotfiles — context

## Now (2026-12-08)
MAINTENANCE. Working bootstrap and CI; changed on demand.

## Next
- [ ] `packages-apt.txt` was captured on an older Ubuntu: likely broken on 24.04 (`libaio1` → `libaio1t64`, `linux-generic-hwe-22.04`, `libllvm13`).
- [ ] `verify-bootstrap.yml`: the bootstrap step ends with `|| true` and hides failures.
- [ ] README roadmap is stale (SSH encryption, manifests, clean-container check are done).

## Not now
- Auto-applying `packages-*.txt` — they stay reference snapshots.
- Version pins for chezmoi/age.

## Open questions
- Add a `LICENSE`? (Public repo without one — legal status undefined.)

## Decisions
- The age identity `~/.config/chezmoi/key.txt` is never in the repo; it is transferred separately. Without it, `--keep-going` applies everything except the SSH key.
- `dot_zshrc` sources `~/.secrets` and sets `ANTHROPIC_*` from `OPENROUTER_API_KEY`; values live only outside git.
- `dot_zshrc` silently skips missing tools (oh-my-zsh, nvm, fzf, direnv) by design.
