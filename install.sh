#!/bin/sh
# m8a Default Dotfiles Installer

set -e

echo ">> Starting m8a default dotfiles setup..."

# Ensure ~/.config exists
mkdir -p "$HOME/.config"

# --- 1. Dependencies ---

# Check for apt-get (Debian/Ubuntu)
if [ -x "$(command -v apt-get)" ]; then
    PACKAGES=""
    if ! [ -x "$(command -v zsh)" ]; then
        PACKAGES="$PACKAGES zsh"
    fi
    if ! [ -x "$(command -v curl)" ]; then
        PACKAGES="$PACKAGES curl"
    fi
    if ! [ -x "$(command -v git)" ]; then
        PACKAGES="$PACKAGES git"
    fi

    if [ -n "$PACKAGES" ]; then
         echo ">> Installing missing packages: $PACKAGES"
         sudo apt-get update && sudo apt-get install -y $PACKAGES
    fi
else
    echo ">> Warning: apt-get not found. Assuming dependencies (zsh, curl, git) are available."
fi

# --- 2. Oh My Zsh ---
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo ">> Installing Oh My Zsh..."
    # Unattended install
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    echo ">> Oh My Zsh is already installed."
fi

# --- 3. Spaceship Theme ---
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
if [ ! -d "$ZSH_CUSTOM/themes/spaceship-prompt" ]; then
    echo ">> Installing Spaceship theme..."
    git clone https://github.com/spaceship-prompt/spaceship-prompt.git "$ZSH_CUSTOM/themes/spaceship-prompt" --depth=1
    ln -sf "$ZSH_CUSTOM/themes/spaceship-prompt/spaceship.zsh-theme" "$ZSH_CUSTOM/themes/spaceship.zsh-theme"
else
    echo ">> Spaceship theme is already installed."
fi

# --- 4. Shell configuration ---
echo ">> Writing ~/.zshrc..."

# Get the directory where this script is located
REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"

# ~/.zshrc is a small REAL file that sources zshrc from this repo, not a symlink
# into it: the workspace template appends its own wrappers (m8a, gh) to ~/.zshrc
# on every start, and through a symlink they would land in this repository.
ZSHRC="$HOME/.zshrc"
MARK="# m8a dotfiles: sourced from"

# Older installs symlinked ~/.zshrc into the repo
if [ -L "$ZSHRC" ]; then
    rm -f "$ZSHRC"
fi

# Back up a foreign ~/.zshrc once; leave ours (re-runs) alone
if [ -f "$ZSHRC" ] && ! grep -q "$MARK" "$ZSHRC"; then
    echo ">> Backing up existing $ZSHRC to $ZSHRC.bak"
    mv "$ZSHRC" "$ZSHRC.bak"
fi

if [ ! -f "$ZSHRC" ]; then
    printf '%s %s/zshrc\nsource "%s/zshrc"\n' "$MARK" "$REPO_ROOT" "$REPO_ROOT" > "$ZSHRC"
fi

# --- 5. Claude Code (native installer; it updates itself) ---
export PATH="$HOME/.local/bin:$PATH"
if command -v claude >/dev/null 2>&1; then
    echo ">> Claude Code is already installed."
else
    echo ">> Installing Claude Code..."
    curl -fsSL https://claude.ai/install.sh | bash \
        || echo ">> Warning: Claude Code install failed. Run manually: curl -fsSL https://claude.ai/install.sh | bash"
fi

# --- 6. Node (the MCP server of the Modelog extension needs version 24) ---
# In $HOME, so that the mise.toml of a repository does not count.
if (cd "$HOME" && node --version) >/dev/null 2>&1; then
    echo ">> Node is already installed."
elif command -v mise >/dev/null 2>&1; then
    echo ">> Installing Node 24..."
    (cd "$HOME" && mise use --global node@24) \
        || echo ">> Warning: Node install failed. Run manually: mise use --global node@24"
else
    echo ">> Warning: neither Node nor Mise found. The Modelog MCP server will not start."
fi

# --- 7. VS Code extensions ---
"$REPO_ROOT/install-vscode-extensions.sh" \
    || echo ">> Warning: some VS Code extensions are missing. Run again: $REPO_ROOT/install-vscode-extensions.sh"

# --- 8. Set Default Shell ---
CURRENT_SHELL=$(basename "$SHELL")
if [ "$CURRENT_SHELL" != "zsh" ]; then
    echo ">> Changing default shell to zsh..."
    # Attempt chsh if we have sudo or passwordless capability, might fail in some containers without sudo
    if [ -x "$(command -v sudo)" ]; then
        sudo chsh -s "$(which zsh)" "$USER" || echo ">> Warning: Failed to change shell. You may need to run 'chsh -s $(which zsh)' manually."
    else
        chsh -s "$(which zsh)" || echo ">> Warning: Failed to change shell. You may need to run 'chsh -s $(which zsh)' manually."
    fi
fi

echo ">> m8a dotfiles setup complete! Restart your terminal or run 'zsh' to see changes."
