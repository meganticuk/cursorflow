#!/bin/bash
# Session Logger - Stop Logging (Mac/Linux)
# Gracefully stops the current logging session and updates metadata

# Check if logging is active
if [[ "${SESSION_LOGGER_ACTIVE:-}" != "true" ]]; then
    echo ""
    echo "============================================"
    echo "  STOPPING SESSION LOGGING"
    echo "============================================"
    echo ""
    echo "  No active logging session found."
    echo ""
    echo "============================================"
    echo ""
    exit 0
fi

SESSION_FILE="${SESSION_LOGGER_FILE:-}"
METADATA_FILE="${SESSION_LOGGER_METADATA:-}"
SESSION_START="${SESSION_LOGGER_START:-}"
SESSION_ID="${SESSION_LOGGER_ID:-}"

echo ""
echo "============================================"
echo "  STOPPING SESSION LOGGING"
echo "============================================"
echo ""

# Calculate duration
if [[ -n "$SESSION_START" ]]; then
    START_EPOCH=$(date -d "$SESSION_START" +%s 2>/dev/null || date -j -f "%Y-%m-%dT%H:%M:%SZ" "$SESSION_START" +%s 2>/dev/null || echo "0")
    END_EPOCH=$(date +%s)
    DURATION=$((END_EPOCH - START_EPOCH))
    DURATION_HMS=$(printf "%02d:%02d:%02d" $((DURATION/3600)) $((DURATION%3600/60)) $((DURATION%60)))
else
    DURATION="0"
    DURATION_HMS="00:00:00"
fi

# Write closing marker to session file
if [[ -n "$SESSION_FILE" ]] && [[ -f "$SESSION_FILE" ]]; then
    cat >> "$SESSION_FILE" << EOF

================================================================================
SESSION END: $(date +"%Y-%m-%d %H:%M:%S")
Duration: $DURATION_HMS
Session ID: $SESSION_ID
================================================================================
EOF
    echo "  Session log saved:"
    echo "    $SESSION_FILE"
fi

# Update metadata if exists
if [[ -n "$METADATA_FILE" ]] && [[ -f "$METADATA_FILE" ]]; then
    END_TIME=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    # Count commands and errors (simple heuristics)
    COMMAND_COUNT=0
    ERROR_COUNT=0
    if [[ -f "$SESSION_FILE" ]]; then
        COMMAND_COUNT=$(grep -c "^[$#>]" "$SESSION_FILE" 2>/dev/null || echo "0")
        ERROR_COUNT=$(grep -ci "error\|exception\|failed" "$SESSION_FILE" 2>/dev/null || echo "0")
    fi

    # Update metadata using python or perl
    if command -v python3 &> /dev/null; then
        python3 << EOF
import json
with open("$METADATA_FILE", "r") as f:
    meta = json.load(f)
meta["endTime"] = "$END_TIME"
meta["stats"]["duration"] = $DURATION
meta["stats"]["commandsExecuted"] = $COMMAND_COUNT
meta["stats"]["errorsEncountered"] = $ERROR_COUNT
with open("$METADATA_FILE", "w") as f:
    json.dump(meta, f, indent=2)
EOF
    fi

    echo "  Metadata updated:"
    echo "    $METADATA_FILE"
    echo ""
    echo "  Session Stats:"
    echo "    Duration: $DURATION_HMS"
    echo "    Commands: $COMMAND_COUNT"
fi

# Clear environment variables
unset SESSION_LOGGER_ACTIVE
unset SESSION_LOGGER_FILE
unset SESSION_LOGGER_METADATA
unset SESSION_LOGGER_START
unset SESSION_LOGGER_ID
unset SESSION_LOGGER_PID

echo ""
echo "  Logging stopped successfully!"
echo ""
echo "============================================"
echo ""

# Exit the script session
exit 0
