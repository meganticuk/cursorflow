#!/bin/bash
# Session Logger - Start Logging (Mac/Linux)
# Cross-platform session logger for terminal activity
# Run this at the start of your session to capture everything

set -euo pipefail

# Determine script directory (works with symlinks)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Load configuration
CONFIG_PATH="$PROJECT_ROOT/config/config.json"
DEFAULT_CONFIG_PATH="$PROJECT_ROOT/config/config.default.json"

if [[ -f "$CONFIG_PATH" ]]; then
    CONFIG_FILE="$CONFIG_PATH"
elif [[ -f "$DEFAULT_CONFIG_PATH" ]]; then
    CONFIG_FILE="$DEFAULT_CONFIG_PATH"
    # Create user config from default
    cp "$DEFAULT_CONFIG_PATH" "$CONFIG_PATH"
else
    echo ""
    echo "ERROR: Configuration file not found!"
    echo "Please run ./install.sh first."
    echo ""
    exit 1
fi

# Parse JSON config (requires jq or python)
if command -v jq &> /dev/null; then
    LOG_DIR=$(jq -r '.logDirectory' "$CONFIG_FILE")
    SESSION_DIR=$(jq -r '.sessionDirectory' "$CONFIG_FILE")
    METADATA_DIR=$(jq -r '.metadataDirectory' "$CONFIG_FILE")
    ENABLE_METADATA=$(jq -r '.enableMetadata' "$CONFIG_FILE")
    TIMESTAMP_FORMAT=$(jq -r '.timestampFormat' "$CONFIG_FILE")
else
    # Fallback to python if jq not available
    LOG_DIR=$(python3 -c "import json; print(json.load(open('$CONFIG_FILE'))['logDirectory'])")
    SESSION_DIR=$(python3 -c "import json; print(json.load(open('$CONFIG_FILE'))['sessionDirectory'])")
    METADATA_DIR=$(python3 -c "import json; print(json.load(open('$CONFIG_FILE'))['metadataDirectory'])")
    ENABLE_METADATA=$(python3 -c "import json; print(json.load(open('$CONFIG_FILE'))['enableMetadata'])")
    TIMESTAMP_FORMAT=$(python3 -c "import json; print(json.load(open('$CONFIG_FILE'))['timestampFormat'])")
fi

# Resolve paths relative to project root
LOG_DIR="$PROJECT_ROOT/$LOG_DIR"
SESSION_DIR="$PROJECT_ROOT/$SESSION_DIR"
METADATA_DIR="$PROJECT_ROOT/$METADATA_DIR"

# Create directories if they don't exist
mkdir -p "$LOG_DIR" "$SESSION_DIR" "$METADATA_DIR"

# Generate timestamp (convert PowerShell format to date format)
# yyyyMMdd_HHmmss -> %Y%m%d_%H%M%S
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
SESSION_FILE="$SESSION_DIR/session_${TIMESTAMP}.txt"
METADATA_FILE="$METADATA_DIR/session_${TIMESTAMP}.json"

# Gather session metadata
SESSION_START=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
COMPUTER_NAME=$(hostname)
USER_NAME=$(whoami)
OS_VERSION=$(uname -a)
SHELL_VERSION="${SHELL} ${BASH_VERSION:-${ZSH_VERSION:-unknown}}"
WORKING_DIR=$(pwd)

# Write session header
cat > "$SESSION_FILE" << EOF
================================================================================
SESSION START: $(date +"%Y-%m-%d %H:%M:%S")
Session ID: $TIMESTAMP
Computer: $COMPUTER_NAME
User: $USER_NAME
Working Directory: $WORKING_DIR
Shell: $SHELL_VERSION
================================================================================

EOF

# Start script session (equivalent to PowerShell transcript)
# Export environment variables for other scripts
export SESSION_LOGGER_ACTIVE="true"
export SESSION_LOGGER_FILE="$SESSION_FILE"
export SESSION_LOGGER_METADATA="$METADATA_FILE"
export SESSION_LOGGER_START="$SESSION_START"
export SESSION_LOGGER_ID="$TIMESTAMP"
export SESSION_LOGGER_PID="$$"

# Write metadata if enabled
if [[ "$ENABLE_METADATA" == "true" ]]; then
    cat > "$METADATA_FILE" << EOF
{
  "sessionId": "$TIMESTAMP",
  "startTime": "$SESSION_START",
  "endTime": null,
  "host": {
    "computerName": "$COMPUTER_NAME",
    "userName": "$USER_NAME",
    "osVersion": "$OS_VERSION",
    "shellVersion": "$SHELL_VERSION",
    "workingDirectory": "$WORKING_DIR"
  },
  "files": {
    "sessionLog": "$SESSION_FILE",
    "metadata": "$METADATA_FILE"
  },
  "stats": {
    "commandsExecuted": 0,
    "errorsEncountered": 0,
    "duration": null
  }
}
EOF
fi

# Success message
echo ""
echo "============================================"
echo "  SESSION LOGGING STARTED"
echo "============================================"
echo ""
echo "  Session ID: $TIMESTAMP"
echo "  Log File: $SESSION_FILE"
[[ "$ENABLE_METADATA" == "true" ]] && echo "  Metadata: $METADATA_FILE"
echo ""
echo "  Everything will be captured until you stop."
echo ""
echo "  To stop: ./scripts/unix/stop-logging.sh"
echo ""
echo "============================================"
echo ""

# Start logging using script command (works on Mac and Linux)
if [[ "$(uname)" == "Darwin" ]]; then
    # macOS version
    exec script -a -q "$SESSION_FILE"
else
    # Linux version
    exec script -a -f -q "$SESSION_FILE"
fi
