#!/bin/bash

set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EMACS_FILE="$HOME/.emacs"
REPO_EMACS="$REPO_DIR/.emacs"
BACKUP_DATE=$(date +%Y%m%d)
BACKUP_FILE="$HOME/.emacs.${BACKUP_DATE}.bak"

echo "Emacs dotfiles deployment script"
echo "================================"
echo "Repository: $REPO_DIR"
echo "Target: $EMACS_FILE"

# Check if repo .emacs exists
if [[ ! -f "$REPO_EMACS" ]]; then
    echo "Error: .emacs file not found in repository at $REPO_EMACS"
    exit 1
fi

# Backup existing .emacs if it exists and is not already a symlink to our repo
if [[ -f "$EMACS_FILE" ]]; then
    if [[ -L "$EMACS_FILE" ]]; then
        CURRENT_TARGET=$(readlink "$EMACS_FILE")
        if [[ "$CURRENT_TARGET" == "$REPO_EMACS" ]]; then
            echo "✓ Symlink already points to repository .emacs"
            exit 0
        else
            echo "Found existing symlink pointing to: $CURRENT_TARGET"
            echo "Removing old symlink..."
            rm "$EMACS_FILE"
        fi
    else
        echo "Backing up existing .emacs to: $BACKUP_FILE"
        mv "$EMACS_FILE" "$BACKUP_FILE"
        echo "✓ Backup created"
    fi
elif [[ -L "$EMACS_FILE" ]]; then
    echo "Found broken symlink, removing..."
    rm "$EMACS_FILE"
fi

# Create symlink
echo "Creating symlink: $EMACS_FILE -> $REPO_EMACS"
ln -s "$REPO_EMACS" "$EMACS_FILE"

echo "✓ Deployment complete!"
echo ""
echo "Your .emacs now points to: $REPO_EMACS"
if [[ -f "$BACKUP_FILE" ]]; then
    echo "Previous .emacs backed up to: $BACKUP_FILE"
fi