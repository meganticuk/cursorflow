# Session Logger

A robust, cross-platform terminal session logger that captures everything from your command-line sessions. Works on Windows (PowerShell), macOS, and Linux (Bash/Zsh).

## Features

- **Cross-Platform**: Works seamlessly on Windows, macOS, and Linux
- **Complete Session Capture**: Records all commands and output automatically
- **JSON Metadata**: Optional structured metadata for each session
- **No Hardcoded Paths**: Fully portable and repository-friendly
- **Auto-Start Support**: Optional integration with shell profiles
- **Session Management**: View, list, and analyze past sessions
- **Crash-Resistant**: Graceful handling of unexpected terminations

## Quick Start

### Installation

#### Windows (PowerShell)
```powershell
git clone https://github.com/yourusername/session-logger.git
cd session-logger
.\install.ps1
```

#### macOS / Linux
```bash
git clone https://github.com/yourusername/session-logger.git
cd session-logger
chmod +x install.sh
./install.sh
```

### Basic Usage

#### Windows
```powershell
# Start logging (dot-source to run in current session)
. .\scripts\windows\start-logging.ps1

# Do your work...

# Stop logging
.\scripts\windows\stop-logging.ps1

# View latest session
.\scripts\windows\view-logs.ps1
```

#### macOS / Linux
```bash
# Start logging (source to run in current session)
source ./scripts/unix/start-logging.sh

# Do your work...

# Stop logging
./scripts/unix/stop-logging.sh

# View latest session
./scripts/unix/view-logs.sh
```

## Installation Options

### Enable Auto-Start

To automatically start logging when you open a new terminal:

#### Windows
```powershell
.\install.ps1 -AutoStart
```

This adds the logger to your PowerShell profile (`$PROFILE`).

#### macOS / Linux
```bash
./install.sh --auto-start
```

This adds the logger to your shell profile (`~/.bashrc`, `~/.bash_profile`, or `~/.zshrc`).

## Advanced Usage

### View Logs

#### Windows
```powershell
# View last 100 lines (default)
.\scripts\windows\view-logs.ps1

# View entire session
.\scripts\windows\view-logs.ps1 -All

# Follow in real-time
.\scripts\windows\view-logs.ps1 -Follow

# List all sessions
.\scripts\windows\view-logs.ps1 -List

# View specific session
.\scripts\windows\view-logs.ps1 -SessionId 20251107_103302

# View session metadata
.\scripts\windows\view-logs.ps1 -Metadata
```

#### macOS / Linux
```bash
# View last 100 lines (default)
./scripts/unix/view-logs.sh

# View entire session
./scripts/unix/view-logs.sh --all

# Follow in real-time
./scripts/unix/view-logs.sh --follow

# List all sessions
./scripts/unix/view-logs.sh --list

# View specific session
./scripts/unix/view-logs.sh --session 20251107_103302

# View session metadata
./scripts/unix/view-logs.sh --metadata

# View last 50 lines
./scripts/unix/view-logs.sh --last 50
```

### Stop Logging

#### Windows
```powershell
# Normal stop
.\scripts\windows\stop-logging.ps1

# Force stop (if errors occur)
.\scripts\windows\stop-logging.ps1 -Force
```

#### macOS / Linux
```bash
./scripts/unix/stop-logging.sh
```

## Configuration

Configuration is stored in `config/config.json`. The default configuration:

```json
{
  "version": "1.0.0",
  "logDirectory": "./logs",
  "sessionDirectory": "./logs/sessions",
  "metadataDirectory": "./logs/metadata",
  "enableMetadata": true,
  "autoStart": false,
  "maxSessionFiles": 100,
  "timestampFormat": "yyyyMMdd_HHmmss"
}
```

### Configuration Options

- **logDirectory**: Base directory for all logs
- **sessionDirectory**: Directory for session transcript files
- **metadataDirectory**: Directory for JSON metadata files
- **enableMetadata**: Create JSON metadata files (true/false)
- **autoStart**: Auto-start logging (set via installer)
- **maxSessionFiles**: Maximum number of sessions to keep (not yet implemented)
- **timestampFormat**: Format for session timestamps

## File Structure

```
session-logger/
├── install.ps1              # Windows installer
├── install.sh               # Mac/Linux installer
├── README.md                # This file
├── .gitignore              # Excludes logs from git
├── config/
│   ├── config.default.json # Default configuration
│   └── config.json         # User configuration (created on install)
├── scripts/
│   ├── windows/            # PowerShell scripts
│   │   ├── start-logging.ps1
│   │   ├── stop-logging.ps1
│   │   └── view-logs.ps1
│   └── unix/               # Bash/Zsh scripts
│       ├── start-logging.sh
│       ├── stop-logging.sh
│       └── view-logs.sh
└── logs/                   # Generated logs (git-ignored)
    ├── sessions/           # Session transcripts (.txt)
    └── metadata/           # Session metadata (.json)
```

## Session Files

### Transcript Files (.txt)

Located in `logs/sessions/`, named `session_YYYYMMDD_HHMMSS.txt`

Contains complete terminal output including:
- All commands executed
- All command output
- Session start/end timestamps
- System information

Example:
```
logs/sessions/session_20251107_103302.txt
```

### Metadata Files (.json)

Located in `logs/metadata/`, named `session_YYYYMMDD_HHMMSS.json`

Contains structured session data:

```json
{
  "sessionId": "20251107_103302",
  "startTime": "2025-11-07T10:33:02Z",
  "endTime": "2025-11-07T11:45:30Z",
  "host": {
    "computerName": "MY-COMPUTER",
    "userName": "myuser",
    "osVersion": "Windows 10.0.26100",
    "powershellVersion": "5.1.26100.6899",
    "workingDirectory": "C:\\Projects\\myproject"
  },
  "files": {
    "sessionLog": "C:\\...\\logs\\sessions\\session_20251107_103302.txt",
    "metadata": "C:\\...\\logs\\metadata\\session_20251107_103302.json"
  },
  "stats": {
    "commandsExecuted": 47,
    "errorsEncountered": 2,
    "duration": 4348
  }
}
```

## Environment Variables

When logging is active, these environment variables are set:

- `SESSION_LOGGER_ACTIVE`: "true" when logging
- `SESSION_LOGGER_FILE`: Path to current session file
- `SESSION_LOGGER_METADATA`: Path to metadata file
- `SESSION_LOGGER_START`: Session start timestamp (ISO 8601)
- `SESSION_LOGGER_ID`: Session ID (timestamp)

## Troubleshooting

### Windows: "Cannot be loaded because running scripts is disabled"

Enable script execution:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### macOS/Linux: "Permission denied"

Make scripts executable:
```bash
chmod +x install.sh
chmod +x scripts/unix/*.sh
```

### "Transcript already running" error

Stop any existing transcript:
```powershell
Stop-Transcript
```

Then start logging again.

### Auto-start not working

**Windows**: Check your PowerShell profile:
```powershell
notepad $PROFILE
```

**macOS/Linux**: Check your shell profile:
```bash
cat ~/.bashrc  # or ~/.zshrc or ~/.bash_profile
```

Ensure the session logger lines are present.

## Why TXT instead of JSON?

Session transcripts are stored as `.txt` files because:

1. **Human-readable**: Open with any text editor
2. **Terminal-native**: Matches what you see in the terminal
3. **Easy to tail/follow**: Works with standard Unix tools
4. **No parsing needed**: Quick debugging and review
5. **Crash-resistant**: Partial writes are still readable

JSON metadata files provide structured data for querying and analysis while keeping the main logs human-friendly.

## Contributing

Contributions welcome! Please feel free to submit a Pull Request.

## License

MIT License - feel free to use this in your own projects!

## Support

- **Issues**: [GitHub Issues](https://github.com/yourusername/session-logger/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/session-logger/discussions)

## Changelog

### v1.0.0 (2025-11-08)
- Initial release
- Cross-platform support (Windows, macOS, Linux)
- Session transcript capture
- JSON metadata generation
- Auto-start support
- Session management and viewing

---

Made with ❤️ for developers who value complete session logging
