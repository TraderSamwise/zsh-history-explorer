#!/bin/bash
# install.sh - Installation script for zsh-history-explorer

set -e

PLUGIN_NAME="history-explorer"
PLUGIN_DIR="$HOME/.zsh/plugins/$PLUGIN_NAME"
ZSHRC="$HOME/.zshrc"

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Zsh History Explorer - Installer"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check if zsh is installed
if ! command -v zsh &> /dev/null; then
    echo "❌ Error: zsh is not installed"
    echo "Please install zsh first: brew install zsh"
    exit 1
fi

echo "✓ zsh is installed"

# Check zsh version
ZSH_VERSION=$(zsh --version | awk '{print $2}')
echo "✓ zsh version: $ZSH_VERSION"

# Create plugin directory
if [ ! -d "$PLUGIN_DIR" ]; then
    echo "Creating plugin directory: $PLUGIN_DIR"
    mkdir -p "$PLUGIN_DIR"
else
    echo "✓ Plugin directory exists: $PLUGIN_DIR"
fi

# Check if we're in the source directory (for local install)
if [ -f "./history-explorer.plugin.zsh" ]; then
    echo "Installing from local directory..."
    cp ./history-explorer.plugin.zsh "$PLUGIN_DIR/"
    cp ./README.md "$PLUGIN_DIR/" 2>/dev/null || true
    cp ./USAGE.md "$PLUGIN_DIR/" 2>/dev/null || true
    echo "✓ Plugin files copied"
else
    # Download from GitHub (if this becomes a public repo)
    echo "Note: For GitHub installation, use:"
    echo "  curl -o $PLUGIN_DIR/history-explorer.plugin.zsh <URL>"
fi

# Check if already sourced in .zshrc
if grep -q "history-explorer.plugin.zsh" "$ZSHRC" 2>/dev/null; then
    echo "✓ Plugin already configured in .zshrc"
else
    echo ""
    echo "Adding plugin to .zshrc..."

    # Add configuration to .zshrc
    cat >> "$ZSHRC" << 'EOF'

# History Explorer Plugin - Explore temporal context around commands
# Press Ctrl+E on any history command to see what was run before/after
source ~/.zsh/plugins/history-explorer/history-explorer.plugin.zsh
EOF

    echo "✓ Plugin configuration added to .zshrc"
fi

# Check if EXTENDED_HISTORY is enabled
echo ""
echo "Checking zsh history configuration..."

if grep -q "setopt.*EXTENDED_HISTORY" "$ZSHRC" 2>/dev/null; then
    echo "✓ EXTENDED_HISTORY is enabled"
else
    echo "⚠️  EXTENDED_HISTORY not found in .zshrc"
    echo ""
    read -p "Would you like to enable EXTENDED_HISTORY for timestamps? (y/N) " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "" >> "$ZSHRC"
        echo "# Enable extended history for timestamps" >> "$ZSHRC"
        echo "setopt EXTENDED_HISTORY" >> "$ZSHRC"
        echo "setopt HIST_IGNORE_DUPS" >> "$ZSHRC"
        echo "setopt HIST_FIND_NO_DUPS" >> "$ZSHRC"
        echo "✓ History options added to .zshrc"
    else
        echo "Skipped. You can enable it later by adding to .zshrc:"
        echo "  setopt EXTENDED_HISTORY"
    fi
fi

# Check history file
if [ -f "$HOME/.zsh_history" ]; then
    HIST_LINES=$(wc -l < "$HOME/.zsh_history" | tr -d ' ')
    echo "✓ History file exists with $HIST_LINES entries"
elif [ -f "$HISTFILE" ]; then
    echo "✓ History file exists at: $HISTFILE"
else
    echo "⚠️  History file not found (will be created on first use)"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Installation Complete! ✓"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "To activate the plugin, reload your shell:"
echo "  source ~/.zshrc"
echo ""
echo "Usage:"
echo "  1. Navigate to any command in history (↑/↓ or Ctrl+R)"
echo "  2. Press Ctrl+E to see temporal context"
echo "  3. Enter offset (-2, +3, etc.) to select a command"
echo ""
echo "Configuration (add to .zshrc before sourcing plugin):"
echo "  HISTEXPLORER_CONTEXT=10       # Show 10 commands (default: 5)"
echo "  HISTEXPLORER_TIMESTAMPS=0     # Hide timestamps (default: 1)"
echo "  HISTEXPLORER_KEYBIND='^X'     # Use Ctrl+X (default: Ctrl+E)"
echo ""
echo "Documentation:"
echo "  README: $PLUGIN_DIR/README.md"
echo "  Usage:  $PLUGIN_DIR/USAGE.md"
echo ""
