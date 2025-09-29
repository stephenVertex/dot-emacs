#!/bin/bash

set -e

echo "Emacs Installation Script for macOS"
echo "==================================="
echo "This script will install Emacs using emacs-plus@30 with imagemagick support"
echo ""

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    echo "❌ Homebrew not found. Installing Homebrew first..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Add Homebrew to PATH for Apple Silicon Macs
    if [[ $(uname -m) == "arm64" ]]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    else
        echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/usr/local/bin/brew shellenv)"
    fi
    echo "✅ Homebrew installed successfully"
else
    echo "✅ Homebrew already installed"
fi

# Update Homebrew
echo "Updating Homebrew..."
brew update

# Add the emacs-plus tap if not already added
echo "Adding emacs-plus tap..."
brew tap d12frosted/emacs-plus 2>/dev/null || echo "✅ emacs-plus tap already added"

# Check if emacs-plus@30 is already installed
if brew list emacs-plus@30 &>/dev/null; then
    echo "✅ emacs-plus@30 already installed"
    echo "Current version:"
    brew list --versions emacs-plus@30

    read -p "Do you want to reinstall/upgrade? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Reinstalling emacs-plus@30..."
        brew reinstall emacs-plus@30 --with-imagemagick
    else
        echo "Skipping installation"
    fi
else
    echo "Installing emacs-plus@30 with imagemagick support..."
    brew install emacs-plus@30 --with-imagemagick
fi

# Create Application alias for easier access
echo "Creating Emacs.app alias in /Applications..."
if [[ -d "/Applications/Emacs.app" ]]; then
    echo "⚠️  Emacs.app already exists in /Applications"
    read -p "Replace existing alias? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "/Applications/Emacs.app"
        osascript -e 'tell application "Finder" to make alias file to posix file "/opt/homebrew/Cellar/emacs-plus@30/30.1/Emacs.app" at posix file "/Applications" with properties {name:"Emacs.app"}'
        echo "✅ Emacs.app alias created"
    fi
else
    # Find the actual installed version path
    EMACS_PATH=$(find /opt/homebrew/Cellar/emacs-plus@30 -name "Emacs.app" -type d | head -1)
    if [[ -n "$EMACS_PATH" ]]; then
        osascript -e "tell application \"Finder\" to make alias file to posix file \"$EMACS_PATH\" at posix file \"/Applications\" with properties {name:\"Emacs.app\"}"
        echo "✅ Emacs.app alias created"
    else
        echo "⚠️  Could not find Emacs.app to create alias"
    fi
fi

# Check if emacs command is available
if command -v emacs &> /dev/null; then
    echo "✅ Emacs command available at: $(which emacs)"
    echo "Version: $(emacs --version | head -1)"
else
    echo "⚠️  Emacs command not found in PATH"
    echo "You may need to restart your terminal or add /opt/homebrew/bin to your PATH"
fi

echo ""
echo "🎉 Installation complete!"
echo ""
echo "Next steps:"
echo "1. Run './deploy.sh' to set up your .emacs configuration"
echo "2. Launch Emacs from Applications or run 'emacs' in terminal"
echo "3. First launch will install packages automatically via use-package"
echo ""
echo "Optional: Start Emacs daemon for faster startup:"
echo "  brew services start d12frosted/emacs-plus/emacs-plus@30"
echo ""
echo "For GUI: Launch Emacs.app from Applications"
echo "For Terminal: Run 'emacs -nw' for terminal mode"