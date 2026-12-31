# Exports

# Locale: en_US if the system has it (Wolfi images only ship C.UTF-8)
if locale -a 2>/dev/null | grep -qi '^en_US\.utf-\?8$'; then
  export LANG=en_US.UTF-8
else
  export LANG=C.UTF-8
  # Overrides an en_US value from outside, e.g. from the computer that connects
  # over SSH. Otherwise bash warns at every start: "cannot change locale".
  export LC_ALL=C.UTF-8
fi

# GPG
export GPG_TTY=$(tty 2>/dev/null)

# PATH. ~/.local/bin holds user-installed tools (claude, buf, ...). Language
# toolchains are not added here: Mise provides them.
export PATH="$HOME/.local/bin:$PATH:/usr/local/bin"

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"

# Editor (vim is in the rde image, nano is not)
export EDITOR=vim

# PNPM
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
