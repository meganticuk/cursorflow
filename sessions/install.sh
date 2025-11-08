#!/usr/bin/env bash

set -e  # Exit on error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored messages
print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_action() {
    echo -e "${YELLOW}[ACTION]${NC} $1"
}

print_conflict() {
    echo -e "${YELLOW}[CONFLICT]${NC} $1"
}

print_copy() {
    echo -e "${GREEN}[COPY]${NC} $1"
}

echo "================================================"
echo "Cursor/Claude Session Management - Installation"
echo "================================================"
echo ""

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
SOURCE_DIR="$SCRIPT_DIR/commands"
# Build .cursor and .claude directories one level above sessions
CURSOR_TARGET_DIR="$SCRIPT_DIR/../.cursor/commands"
CLAUDE_TARGET_DIR="$SCRIPT_DIR/../.claude/commands"

# Check if source commands directory exists
if [ ! -d "$SOURCE_DIR" ]; then
    print_error "Source 'commands' directory not found at: $SOURCE_DIR"
    echo "Please run this script from the sessions directory."
    exit 1
fi

# Count files in source directory
FILE_COUNT=$(find "$SOURCE_DIR" -maxdepth 1 -name "*.md" -type f | wc -l | tr -d ' ')

if [ "$FILE_COUNT" -eq 0 ]; then
    print_error "No command files found in: $SOURCE_DIR"
    exit 1
fi

print_info "Found $FILE_COUNT command file(s) to install."
echo ""
print_info "Installing to both .cursor and .claude directories for compatibility..."
echo ""

# Create .cursor directory structure (one level above sessions)
if [ -d "$SCRIPT_DIR/../.cursor" ]; then
    print_info ".cursor directory found in parent directory."
else
    print_info ".cursor directory not found. Creating it in parent directory..."
    if mkdir -p "$SCRIPT_DIR/../.cursor"; then
        print_success "Created .cursor directory."
    else
        print_error "Failed to create .cursor directory."
        exit 1
    fi
fi

# Create .cursor/commands directory
if [ -d "$CURSOR_TARGET_DIR" ]; then
    print_info ".cursor/commands directory found."
else
    print_info ".cursor/commands directory not found. Creating it..."
    if mkdir -p "$CURSOR_TARGET_DIR"; then
        print_success "Created .cursor/commands directory."
    else
        print_error "Failed to create .cursor/commands directory."
        exit 1
    fi
fi

# Create .claude directory structure (one level above sessions)
if [ -d "$SCRIPT_DIR/../.claude" ]; then
    print_info ".claude directory found in parent directory."
else
    print_info ".claude directory not found. Creating it in parent directory..."
    if mkdir -p "$SCRIPT_DIR/../.claude"; then
        print_success "Created .claude directory."
    else
        print_error "Failed to create .claude directory."
        exit 1
    fi
fi

# Create .claude/commands directory
if [ -d "$CLAUDE_TARGET_DIR" ]; then
    print_info ".claude/commands directory found."
else
    print_info ".claude/commands directory not found. Creating it..."
    if mkdir -p "$CLAUDE_TARGET_DIR"; then
        print_success "Created .claude/commands directory."
    else
        print_error "Failed to create .claude/commands directory."
        exit 1
    fi
fi

echo ""
print_info "Checking for file conflicts..."
echo ""

# Create sessions directory if it doesn't exist
if [ ! -d "sessions" ]; then
    print_info "Creating sessions directory..."
    if mkdir -p "sessions"; then
        print_success "Created sessions directory."
    else
        print_error "Failed to create sessions directory."
        exit 1
    fi
    echo ""
fi

# Create .current-session file if it doesn't exist
if [ ! -f "sessions/.current-session" ]; then
    print_info "Creating sessions/.current-session file..."
    if touch "sessions/.current-session"; then
        print_success "Created sessions/.current-session file."
    else
        print_error "Failed to create .current-session file."
        exit 1
    fi
    echo ""
fi

# Copy files and handle conflicts
CURSOR_COPIED=0
CURSOR_RENAMED=0
CURSOR_FAILED=0
CLAUDE_COPIED=0
CLAUDE_RENAMED=0
CLAUDE_FAILED=0

# Function to copy files to a target directory
copy_to_directory() {
    local TARGET_DIR=$1
    local DIR_NAME=$2
    local COPIED_VAR=$3
    local RENAMED_VAR=$4
    local FAILED_VAR=$5

    print_info "Installing to $DIR_NAME..."
    echo ""

    for SOURCE_FILE in "$SOURCE_DIR"/*.md; do
        [ -e "$SOURCE_FILE" ] || continue

        FILENAME=$(basename "$SOURCE_FILE")
        TARGET_FILE="$TARGET_DIR/$FILENAME"

        if [ -f "$TARGET_FILE" ]; then
            # File exists, need to rename
            BASE_NAME="${FILENAME%.md}"
            COUNTER=1

            while true; do
                NEW_NAME="${BASE_NAME}-${COUNTER}.md"
                NEW_TARGET="$TARGET_DIR/$NEW_NAME"

                if [ ! -f "$NEW_TARGET" ]; then
                    break
                fi

                COUNTER=$((COUNTER + 1))
            done

            print_conflict "$FILENAME already exists in $DIR_NAME"
            print_action "Copying as $NEW_NAME"

            if cp "$SOURCE_FILE" "$NEW_TARGET"; then
                eval "$RENAMED_VAR=\$(( \$$RENAMED_VAR + 1 ))"
            else
                print_error "Failed to copy $FILENAME to $DIR_NAME"
                eval "$FAILED_VAR=\$(( \$$FAILED_VAR + 1 ))"
            fi
        else
            # No conflict, copy normally
            print_copy "$FILENAME → $DIR_NAME"

            if cp "$SOURCE_FILE" "$TARGET_FILE"; then
                eval "$COPIED_VAR=\$(( \$$COPIED_VAR + 1 ))"
            else
                print_error "Failed to copy $FILENAME to $DIR_NAME"
                eval "$FAILED_VAR=\$(( \$$FAILED_VAR + 1 ))"
            fi
        fi
    done
    echo ""
}

# Copy to both directories
copy_to_directory "$CURSOR_TARGET_DIR" ".cursor/commands" "CURSOR_COPIED" "CURSOR_RENAMED" "CURSOR_FAILED"
copy_to_directory "$CLAUDE_TARGET_DIR" ".claude/commands" "CLAUDE_COPIED" "CLAUDE_RENAMED" "CLAUDE_FAILED"

echo "================================================"
echo "Installation Summary"
echo "================================================"
echo ""
echo ".cursor/commands:"
echo "  Files copied: $CURSOR_COPIED"
echo "  Files renamed: $CURSOR_RENAMED"
echo "  Files failed: $CURSOR_FAILED"
echo ""
echo ".claude/commands:"
echo "  Files copied: $CLAUDE_COPIED"
echo "  Files renamed: $CLAUDE_RENAMED"
echo "  Files failed: $CLAUDE_FAILED"
echo ""

TOTAL_FAILED=$((CURSOR_FAILED + CLAUDE_FAILED))

if [ "$TOTAL_FAILED" -gt 0 ]; then
    print_warning "Some files failed to copy. Please check permissions."
    exit 1
fi

print_success "Installation complete!"
echo ""
echo "You can now use the following commands in Cursor or Claude Code:"
echo "  /project:session-start [name]   - Start a new session"
echo "  /project:session-update [notes] - Update current session"
echo "  /project:session-end            - End current session"
echo "  /project:session-current        - View current session"
echo "  /project:session-list           - List all sessions"
echo "  /project:session-help           - Show help"
echo ""
echo "Session files will be stored in: $SCRIPT_DIR"
echo ""
