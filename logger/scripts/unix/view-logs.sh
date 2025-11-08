#!/bin/bash
# Session Logger - View Logs (Mac/Linux)
# View session logs with various options

# Parse command line arguments
LAST_LINES=100
SHOW_ALL=false
FOLLOW=false
LIST=false
SESSION_ID=""
SHOW_METADATA=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -l|--last)
            LAST_LINES="$2"
            shift 2
            ;;
        -a|--all)
            SHOW_ALL=true
            shift
            ;;
        -f|--follow)
            FOLLOW=true
            shift
            ;;
        --list)
            LIST=true
            shift
            ;;
        -s|--session)
            SESSION_ID="$2"
            shift 2
            ;;
        -m|--metadata)
            SHOW_METADATA=true
            shift
            ;;
        -h|--help)
            echo ""
            echo "Usage: ./view-logs.sh [options]"
            echo ""
            echo "Options:"
            echo "  -l, --last N      Show last N lines (default: 100)"
            echo "  -a, --all         Show all lines"
            echo "  -f, --follow      Follow log in real-time"
            echo "  --list            List all sessions"
            echo "  -s, --session ID  View specific session"
            echo "  -m, --metadata    Show session metadata"
            echo "  -h, --help        Show this help"
            echo ""
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Determine script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Load configuration
CONFIG_PATH="$PROJECT_ROOT/config/config.json"
if [[ ! -f "$CONFIG_PATH" ]]; then
    CONFIG_PATH="$PROJECT_ROOT/config/config.default.json"
fi

if [[ ! -f "$CONFIG_PATH" ]]; then
    echo ""
    echo "ERROR: Configuration file not found!"
    echo ""
    exit 1
fi

# Parse config
if command -v jq &> /dev/null; then
    SESSION_DIR=$(jq -r '.sessionDirectory' "$CONFIG_PATH")
    METADATA_DIR=$(jq -r '.metadataDirectory' "$CONFIG_PATH")
else
    SESSION_DIR=$(python3 -c "import json; print(json.load(open('$CONFIG_PATH'))['sessionDirectory'])")
    METADATA_DIR=$(python3 -c "import json; print(json.load(open('$CONFIG_PATH'))['metadataDirectory'])")
fi

SESSION_DIR="$PROJECT_ROOT/$SESSION_DIR"
METADATA_DIR="$PROJECT_ROOT/$METADATA_DIR"

if [[ ! -d "$SESSION_DIR" ]]; then
    echo ""
    echo "No logs directory found!"
    echo "Run: ./scripts/unix/start-logging.sh"
    echo ""
    exit 1
fi

# List all sessions
if [[ "$LIST" == "true" ]]; then
    echo ""
    echo "============================================"
    echo "  ALL SESSIONS"
    echo "============================================"
    echo ""

    if ! ls -t "$SESSION_DIR"/session_*.txt &> /dev/null; then
        echo "  No sessions found."
    else
        for session_file in $(ls -t "$SESSION_DIR"/session_*.txt); do
            session_id=$(basename "$session_file" | sed 's/session_//' | sed 's/.txt//')
            file_date=$(date -r "$session_file" +"%Y-%m-%d %H:%M:%S")
            file_size=$(du -h "$session_file" | cut -f1)
            echo "  [$session_id] - $file_date ($file_size)"
        done
    fi

    echo ""
    echo "============================================"
    echo ""
    exit 0
fi

# Determine which log file to view
if [[ -n "$SESSION_ID" ]]; then
    LOG_FILE="$SESSION_DIR/session_${SESSION_ID}.txt"
    if [[ ! -f "$LOG_FILE" ]]; then
        echo ""
        echo "Session not found: $SESSION_ID"
        echo "Use --list to see all sessions"
        echo ""
        exit 1
    fi
else
    # Get latest session file
    LOG_FILE=$(ls -t "$SESSION_DIR"/session_*.txt 2>/dev/null | head -1)
fi

if [[ ! -f "$LOG_FILE" ]]; then
    echo ""
    echo "No session logs found!"
    echo "Run: ./scripts/unix/start-logging.sh"
    echo ""
    exit 1
fi

SESSION_ID_FROM_FILE=$(basename "$LOG_FILE" | sed 's/session_//' | sed 's/.txt//')

# Show metadata
if [[ "$SHOW_METADATA" == "true" ]]; then
    METADATA_PATH="$METADATA_DIR/session_${SESSION_ID_FROM_FILE}.json"

    echo ""
    echo "============================================"
    echo "  SESSION METADATA"
    echo "============================================"
    echo ""

    if [[ -f "$METADATA_PATH" ]]; then
        if command -v jq &> /dev/null; then
            echo "  Session ID: $(jq -r '.sessionId' "$METADATA_PATH")"
            echo "  Start Time: $(jq -r '.startTime' "$METADATA_PATH")"
            END_TIME=$(jq -r '.endTime' "$METADATA_PATH")
            if [[ "$END_TIME" != "null" ]]; then
                echo "  End Time: $END_TIME"
                DURATION=$(jq -r '.stats.duration' "$METADATA_PATH")
                DURATION_HMS=$(printf "%02d:%02d:%02d" $((DURATION/3600)) $((DURATION%3600/60)) $((DURATION%60)))
                echo "  Duration: $DURATION_HMS"
            else
                echo "  Status: Active"
            fi
            echo ""
            echo "  Computer: $(jq -r '.host.computerName' "$METADATA_PATH")"
            echo "  User: $(jq -r '.host.userName' "$METADATA_PATH")"
            echo "  Working Dir: $(jq -r '.host.workingDirectory' "$METADATA_PATH")"
            echo ""
            if [[ "$END_TIME" != "null" ]]; then
                echo "  Commands: $(jq -r '.stats.commandsExecuted' "$METADATA_PATH")"
                echo "  Errors: $(jq -r '.stats.errorsEncountered' "$METADATA_PATH")"
            fi
        else
            cat "$METADATA_PATH"
        fi
    else
        echo "  No metadata file found."
    fi

    echo ""
    echo "============================================"
    echo ""
    exit 0
fi

# Display log file
FILE_SIZE=$(du -h "$LOG_FILE" | cut -f1)
FILE_DATE=$(date -r "$LOG_FILE" +"%Y-%m-%d %H:%M:%S")

echo ""
echo "============================================"
echo "  SESSION LOG"
echo "============================================"
echo "  Session ID: $SESSION_ID_FROM_FILE"
echo "  File: $(basename "$LOG_FILE")"
echo "  Modified: $FILE_DATE"
echo "  Size: $FILE_SIZE"
echo ""

if [[ "$FOLLOW" == "true" ]]; then
    echo "  Following (Ctrl+C to stop)..."
    echo ""
    tail -f -n 20 "$LOG_FILE"
elif [[ "$SHOW_ALL" == "true" ]]; then
    cat "$LOG_FILE"
else
    tail -n "$LAST_LINES" "$LOG_FILE"
fi

echo ""
echo "============================================"
echo ""
