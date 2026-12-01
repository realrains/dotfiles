#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
target="$HOME/.gitconfig"

if [ -L "$target" ] && [ "$(readlink "$target")" = "$SCRIPT_DIR/.gitconfig" ]; then
    echo "Git configuration is already linked."
else
    if [ -e "$target" ] || [ -L "$target" ]; then
        backup="$target.backup.$(date +%Y%m%d%H%M%S)"
        while [ -e "$backup" ] || [ -L "$backup" ]; do backup="$backup.1"; done
        mv "$target" "$backup"
        echo "Backed up existing configuration to $backup"
    fi
    ln -s "$SCRIPT_DIR/.gitconfig" "$target"
    echo "Linked $target to $SCRIPT_DIR/.gitconfig"
fi
