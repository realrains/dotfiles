#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
target="$HOME/.config/ghostty/config"

if ! command -v ghostty >/dev/null 2>&1; then
    if ! command -v brew >/dev/null 2>&1; then
        echo "Homebrew is required to install Ghostty." >&2
        exit 1
    fi
    echo "Installing Ghostty..."
    brew install --cask ghostty
else
    echo "Ghostty is already installed."
fi

mkdir -p "$(dirname -- "$target")"
if [ -L "$target" ] && [ "$(readlink "$target")" = "$SCRIPT_DIR/config" ]; then
    echo "Ghostty configuration is already linked."
else
    if [ -e "$target" ] || [ -L "$target" ]; then
        backup="$target.backup.$(date +%Y%m%d%H%M%S)"
        while [ -e "$backup" ] || [ -L "$backup" ]; do backup="$backup.1"; done
        mv "$target" "$backup"
        echo "Backed up existing configuration to $backup"
    fi
    ln -s "$SCRIPT_DIR/config" "$target"
    echo "Linked $target to $SCRIPT_DIR/config"
fi
