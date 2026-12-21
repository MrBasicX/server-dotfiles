#!/bin/sh

set -eu

# Check required commands
for cmd in cp grep mkdir; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: Required command '$cmd' not found." >&2
        exit 1
    fi
done

SOURCE_DIR="dotfiles"
TARGET_DIR="$HOME/.dotfiles"
BASHRC="$HOME/.bashrc"

# Validate source directory
if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: Source directory '$SOURCE_DIR' not found." >&2
    exit 1
fi

# Create target directory
if ! mkdir -p "$TARGET_DIR"; then
    echo "Error: Failed to create '$TARGET_DIR'." >&2
    exit 1
fi

# Copy dotfiles
if ! cp -pr "$SOURCE_DIR"/. "$TARGET_DIR"/; then
    echo "Error: Failed to copy dotfiles." >&2
    exit 1
fi

# Add Bash RC loader if missing
if [ -f "$BASHRC" ]; then
    if ! grep -qF '[ -f "$HOME/.dotfiles/rc" ]' "$BASHRC"; then
        cat >> "$BASHRC" <<'EOF'

# Load custom dotfiles configuration
if [ -n "$BASH" ]; then
    if [ -f "$HOME/.dotfiles/rc" ]; then
        . "$HOME/.dotfiles/rc"
    fi
fi
EOF
        echo "Added dotfiles loader to .bashrc"
    else
        echo "Dotfiles loader already exists in .bashrc"
    fi
else
    echo "Warning: $BASHRC does not exist; skipping loader installation." >&2
fi

source $HOME/.profile
echo "Dotfiles installation completed."
