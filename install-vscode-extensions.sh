#!/bin/sh
# Installs the extensions in vscode-extensions.txt before VS Code connects for
# the first time. Safe to re-run: it only installs what is missing.
#
# VS Code puts its server into the RDE at the first connection, so there is none
# yet. This script downloads one to a temporary directory, installs with it and
# deletes it. The extensions stay in ~/.vscode-server/extensions, where every
# version of the VS Code server looks for them.
#
# Needs OpenSSL 3 (libssl.so.3) for the signature check: image rde 0.1.5 or later.

LIST="$(cd "$(dirname "$0")" && pwd)/vscode-extensions.txt"
SERVER_DATA="$HOME/.vscode-server"
EXTENSIONS="$SERVER_DATA/extensions"

missing=""
for id in $(sed 's/#.*//' "$LIST" | tr 'A-Z' 'a-z'); do
    # Installed as <id>-<version>, e.g. golang.go-0.52.2
    ls -d "$EXTENSIONS/$id"-[0-9]* >/dev/null 2>&1 || missing="$missing $id"
done
if [ -z "$missing" ]; then
    echo ">> All VS Code extensions are already installed."
    exit 0
fi

case "$(uname -m)" in
    x86_64) arch=x64 ;;
    aarch64 | arm64) arch=arm64 ;;
    *) echo ">> Warning: no VS Code server for $(uname -m)."; exit 1 ;;
esac

tmp=$(mktemp -d "${TMPDIR:-/tmp}/vscode-server.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' INT TERM

echo ">> Downloading the VS Code server to install extensions..."
if ! curl -fsSL -o "$tmp/server.tgz" "https://update.code.visualstudio.com/latest/server-linux-$arch/stable" ||
    ! tar -xzf "$tmp/server.tgz" -C "$tmp" --strip-components=1; then
    echo ">> Warning: the VS Code server could not be downloaded. No extensions installed."
    exit 1
fi

mkdir -p "$EXTENSIONS"
failed=""
for id in $missing; do
    # One at a time, so that one broken extension does not stop the others.
    if "$tmp/bin/code-server" --server-data-dir "$SERVER_DATA" --extensions-dir "$EXTENSIONS" \
        --install-extension "$id" >"$tmp/log" 2>&1; then
        echo ">> Installed $id"
    else
        echo ">> Warning: $id was not installed: $(grep -m 1 -E "^Error while|^Extension .* not found" "$tmp/log" | cut -c 1-200)"
        failed="$failed $id"
    fi
done
[ -z "$failed" ]
