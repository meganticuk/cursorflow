# Migration Guide

If you're upgrading from the old `logger/` directory structure to the new cross-platform version, follow these steps:

## Quick Migration

### Step 1: Backup Existing Logs (Optional)

If you have important logs in the old structure:

```powershell
# Windows
Copy-Item -Path ".\logs" -Destination ".\logs_backup" -Recurse
```

```bash
# Mac/Linux
cp -r ./logs ./logs_backup
```

### Step 2: Run the Installer

#### Windows
```powershell
.\install.ps1
```

#### macOS/Linux
```bash
chmod +x install.sh
./install.sh
```

### Step 3: Update Your Workflow

**Old way:**
```powershell
. .\logger\start-logging.ps1
.\logger\stop-logging.ps1
.\logger\view-logs.ps1
```

**New way:**
```powershell
. .\scripts\windows\start-logging.ps1
.\scripts\windows\stop-logging.ps1
.\scripts\windows\view-logs.ps1
```

Or on Mac/Linux:
```bash
source ./scripts/unix/start-logging.sh
./scripts/unix/stop-logging.sh
./scripts/unix/view-logs.sh
```

### Step 4: Delete Old Files (After Testing)

Once you've verified everything works:

**Windows:**
```powershell
Remove-Item -Path ".\logger" -Recurse -Force
Remove-Item -Path ".\logs\terminal_executions.txt" -Force
```

**Mac/Linux:**
```bash
rm -rf ./logger
rm -f ./logs/terminal_executions.txt
```

## What's Changed?

### Directory Structure

**Old:**
```
logger/
├── start-logging.ps1
├── stop-logging.ps1
├── view-logs.ps1
└── README.md
logs/
├── sessions/
└── terminal_executions.txt
```

**New:**
```
install.ps1 / install.sh
config/
├── config.default.json
└── config.json
scripts/
├── windows/
│   ├── start-logging.ps1
│   ├── stop-logging.ps1
│   └── view-logs.ps1
└── unix/
    ├── start-logging.sh
    ├── stop-logging.sh
    └── view-logs.sh
logs/
├── sessions/
└── metadata/
```

### Key Improvements

1. **No Hardcoded Paths**: Works anywhere, not tied to specific machines
2. **Cross-Platform**: Windows, macOS, and Linux support
3. **Better Configuration**: JSON config file instead of hardcoded variables
4. **Metadata**: Optional JSON metadata for each session
5. **Auto-Start Support**: Can integrate with shell profiles
6. **Better Error Handling**: Graceful failures and recovery
7. **GitHub Ready**: Proper .gitignore, LICENSE, README

### Breaking Changes

- Scripts moved from `.\logger\` to `.\scripts\windows\` or `.\scripts\unix\`
- No more hardcoded project paths (uses auto-detection)
- Config file required (auto-generated on install)

### Compatible Features

- Log files remain in `logs/sessions/` (same location)
- Same timestamp format for session files
- Same transcript capture mechanism
- View commands work similarly (with enhanced options)

## Environment Variables

**Old:**
```powershell
$env:CURRENT_SESSION_LOG
$env:CURRENT_CAPTURE_LOG
```

**New:**
```powershell
$env:SESSION_LOGGER_ACTIVE
$env:SESSION_LOGGER_FILE
$env:SESSION_LOGGER_METADATA
$env:SESSION_LOGGER_START
$env:SESSION_LOGGER_ID
```

## Troubleshooting Migration

### "Config file not found"

Run the installer:
```powershell
.\install.ps1
```

### Old logs not showing up

They should still be in `logs/sessions/`. Use:
```powershell
.\scripts\windows\view-logs.ps1 -List
```

### Want to keep using old structure?

The old `logger/` directory will continue to work, but won't get updates or cross-platform support. We recommend migrating.

## Need Help?

Open an issue on GitHub with the "migration" label.

---

Welcome to the new cross-platform session logger! 🎉
