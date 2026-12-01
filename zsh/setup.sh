#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ZSH_DIR="$HOME/.oh-my-zsh"
ZSHRC="$HOME/.zshrc"

for command in git curl zsh; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "Required command not found: $command" >&2
        exit 1
    fi
done

if [ ! -d "$ZSH_DIR" ]; then
    echo "Installing Oh My Zsh..."
    installer=$(mktemp)
    trap 'rm -f "$installer"' EXIT HUP INT TERM
    curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh -o "$installer"
    ZSH="$ZSH_DIR" RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh "$installer" --unattended
    rm -f "$installer"
    trap - EXIT HUP INT TERM
else
    echo "Oh My Zsh is already installed."
fi

for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    plugin_dir="$ZSH_DIR/custom/plugins/$plugin"
    if [ ! -d "$plugin_dir" ]; then
        git clone "https://github.com/zsh-users/$plugin.git" "$plugin_dir"
    fi
done

if [ -L "$ZSHRC" ] && [ "$(readlink "$ZSHRC")" = "$SCRIPT_DIR/.zshrc" ]; then
    echo "zsh configuration is already linked."
else
    if [ -e "$ZSHRC" ] || [ -L "$ZSHRC" ]; then
        backup="$ZSHRC.backup.$(date +%Y%m%d%H%M%S)"
        while [ -e "$backup" ] || [ -L "$backup" ]; do backup="$backup.1"; done
        mv "$ZSHRC" "$backup"
        echo "Backed up existing configuration to $backup"
    fi
    ln -s "$SCRIPT_DIR/.zshrc" "$ZSHRC"
    echo "Linked $ZSHRC to $SCRIPT_DIR/.zshrc"
fi

echo "Setup complete. Start a new zsh session to apply the settings."
