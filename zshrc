# Main ZSH configuration. ~/.zshrc is a thin file (created by install.sh) that sources this one.

# Directory of this file, whether it was sourced through a symlink or not.
DOTFILES_DIR="${${(%):-%x}:A:h}"

# Exports first (PATH, ZSH variable, locale)
source "$DOTFILES_DIR/exports.zsh"

# Oh My Zsh (this also initialises completion; do not call compinit again)
ZSH_THEME="spaceship"
plugins=(git kubectl)
[ -s "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

# Aliases
source "$DOTFILES_DIR/aliases.zsh"

# History
setopt SHARE_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
HISTFILE=$HOME/.zsh_history
SAVEHIST=1000
HISTSIZE=999

# Autocompletion using arrow keys (based on history)
bindkey '\e[A' history-search-backward
bindkey '\e[B' history-search-forward

# Mise: language toolchains come from each repository's mise.toml (ADR-INF-007)
command -v mise >/dev/null 2>&1 && eval "$(mise activate zsh)"
