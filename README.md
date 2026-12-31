# dotfiles

Scott's dotfiles for m8a workspaces (Coder RDEs, Wolfi-based `m8aio/rde`).

- `install.sh`: installs Oh My Zsh and the Spaceship theme, writes a thin `~/.zshrc` that sources `zshrc` from this repo, installs Claude Code (native installer, `~/.local/bin/claude`, auto-updates), and makes zsh the default shell. Safe to re-run.
- `vscode-extensions.txt`: the VS Code extensions for every new RDE. `install-vscode-extensions.sh` installs them before VS Code connects for the first time, and can be run again after a change to the list.
- `zshrc`, `exports.zsh`, `aliases.zsh`: the shell configuration.

`~/.zshrc` is deliberately **not** a symlink into this repo: the workspace template appends its own wrappers (`m8a`, `gh`) to `~/.zshrc` on every start, and through a symlink those would end up in this repository.

Language toolchains (Go, Node, ...) are not configured here: each repository declares them in `mise.toml`, and Mise (in the image) installs them. One exception: `install.sh` installs Node 24 as the default outside of repositories, because the MCP server of the Modelog extension needs it.

Claude Code signs in on first use (`claude`). For headless use, `claude setup-token` creates a token to export as `CLAUDE_CODE_OAUTH_TOKEN`.
