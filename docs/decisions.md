# Decisions

Decisions of this repo with their reasons. Do not reverse one without asking the owner.

- The age identity `~/.config/chezmoi/key.txt` is never in the repo; it is transferred separately. Without it, `--keep-going` applies everything except the SSH key.
- `dot_zshrc` sources `~/.secrets` and sets `ANTHROPIC_*` from `OPENROUTER_API_KEY`; values live only outside git.
- `dot_zshrc` silently skips missing tools (oh-my-zsh, nvm, fzf, direnv) by design.
