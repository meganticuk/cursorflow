#!/bin/bash
# Session Logger - Mac/Linux Installer
# Sets up the session logger on Unix systems with optional auto-start

set -euo pipefail

# Parse arguments
AUTO_START=false
SHOW_HELP=false

for arg in "$@"; do
    case $arg in
        --auto-start)
            AUTO_START=true
            shift
            ;;
        --help|-h)
            SHOW_HELP=true
            shift
            ;;
        *)
            ;;
    esac
done

if [[ "$SHOW_HELP" == "true" ]]; then
    echo ""
    echo "Session Logger - Mac/Linux Installer"
    echo ""
    echo "Usage: ./install.sh [options]"
    echo ""
    echo "Options:"
    echo "  --auto-start    Add logger to shell profile for auto-start"
    echo "  --help, -h      Show this help message"
    echo ""
    exit 0
fi

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo ""
echo "============================================"
echo "  SESSION LOGGER - INSTALLATION"
echo "============================================"
echo ""
echo "  Installing to: $PROJECT_ROOT"
echo ""

# Create directory structure
DIRECTORIES=(
    "logs"
    "logs/sessions"
    "logs/metadata"
    "config"
)

echo "Creating directory structure..."
for dir in "${DIRECTORIES[@]}"; do
    path="$PROJECT_ROOT/$dir"
    if [[ ! -d "$path" ]]; then
        mkdir -p "$path"
        echo "  + Created: $dir"
    else
        echo "  ✓ Exists: $dir"
    fi
done

# Create config file if it doesn't exist
CONFIG_PATH="$PROJECT_ROOT/config/config.json"
DEFAULT_CONFIG_PATH="$PROJECT_ROOT/config/config.default.json"

if [[ ! -f "$CONFIG_PATH" ]]; then
    if [[ -f "$DEFAULT_CONFIG_PATH" ]]; then
        cp "$DEFAULT_CONFIG_PATH" "$CONFIG_PATH"
        echo "  + Created config file"
    else
        echo "  ! Warning: Default config not found"
    fi
else
    echo "  ✓ Config file exists"
fi

# Make scripts executable
echo ""
echo "Making scripts executable..."
chmod +x "$PROJECT_ROOT/scripts/unix/"*.sh
for script in "$PROJECT_ROOT/scripts/unix/"*.sh; do
    echo "  ✓ $(basename "$script")"
done

echo ""
echo "Installation complete!"
echo ""

# Auto-start setup
if [[ "$AUTO_START" == "true" ]]; then
    echo "============================================"
    echo "  SETTING UP AUTO-START"
    echo "============================================"
    echo ""

    # Determine shell profile
    if [[ -n "${BASH_VERSION:-}" ]]; then
        if [[ "$(uname)" == "Darwin" ]]; then
            PROFILE="$HOME/.bash_profile"
        else
            PROFILE="$HOME/.bashrc"
        fi
        SHELL_NAME="Bash"
    elif [[ -n "${ZSH_VERSION:-}" ]]; then
        PROFILE="$HOME/.zshrc"
        SHELL_NAME="Zsh"
    else
        PROFILE="$HOME/.profile"
        SHELL_NAME="Shell"
    fi

    # Create profile if it doesn't exist
    touch "$PROFILE"

    # Check if logger is already in profile
    if ! grep -q "start-logging.sh" "$PROFILE"; then
        # Add logger to profile
        cat >> "$PROFILE" << EOF

# Session Logger - Auto-start
# Added by session-logger installer
if [[ \$- == *i* ]]; then
    source "$PROJECT_ROOT/scripts/unix/start-logging.sh"
fi

EOF
        echo "  + Added to $SHELL_NAME profile"
        echo "  + Location: $PROFILE"
        echo ""
        echo "  Logging will auto-start in new terminal sessions!"
    else
        echo "  ✓ Already in $SHELL_NAME profile"
    fi
    echo ""
fi

# Usage instructions
echo "============================================"
echo "  QUICK START"
echo "============================================"
echo ""
echo "Start logging:"
echo "  source ./scripts/unix/start-logging.sh"
echo ""
echo "Stop logging:"
echo "  ./scripts/unix/stop-logging.sh"
echo ""
echo "View logs:"
echo "  ./scripts/unix/view-logs.sh"
echo "  ./scripts/unix/view-logs.sh --list"
echo "  ./scripts/unix/view-logs.sh --follow"
echo "  ./scripts/unix/view-logs.sh --metadata"
echo ""

if [[ "$AUTO_START" != "true" ]]; then
    echo "Tip: Run with --auto-start to enable auto-start"
    echo "  ./install.sh --auto-start"
    echo ""
fi

echo "============================================"
echo ""
