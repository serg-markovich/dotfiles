# dotfiles — plan

## Now
FROZEN (maintenance only): working bootstrap and CI; changed on demand. Also links the owner's rules for
Claude Code from `_hub` to `~/.claude/CLAUDE.md`.

## Next
- [ ] `packages-apt.txt` was captured on an older Ubuntu: likely broken on 24.04 (`libaio1` → `libaio1t64`, `linux-generic-hwe-22.04`, `libllvm13`).
- [ ] `verify-bootstrap.yml`: the bootstrap step ends with `|| true` and hides failures.
- [ ] README roadmap is stale (SSH encryption, manifests, clean-container check are done).

## Not now
- Auto-applying `packages-*.txt` — they stay reference snapshots.
- Version pins for chezmoi/age.

## Open questions
- Add a `LICENSE`? (Public repo without one — legal status undefined.)
