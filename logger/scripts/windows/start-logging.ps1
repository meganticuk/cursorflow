# Session Logger - Start Logging
# Cross-platform session logger for terminal activity
# Run this at the start of your session to capture everything

param(
    [switch]$NoMetadata
)

# Determine script root (works even when dot-sourced)
$ScriptRoot = Split-Path -Parent $PSCommandPath
$ProjectRoot = Split-Path -Parent (Split-Path -Parent $ScriptRoot)

# Load configuration
$ConfigPath = Join-Path $ProjectRoot "config\config.json"
$DefaultConfigPath = Join-Path $ProjectRoot "config\config.default.json"

if (Test-Path $ConfigPath) {
    $Config = Get-Content $ConfigPath | ConvertFrom-Json
} elseif (Test-Path $DefaultConfigPath) {
    $Config = Get-Content $DefaultConfigPath | ConvertFrom-Json
    # Create user config from default
    Copy-Item $DefaultConfigPath $ConfigPath
} else {
    Write-Host "ERROR: Configuration file not found!" -ForegroundColor Red
    Write-Host "Please run install.ps1 first." -ForegroundColor Yellow
    exit 1
}

# Resolve paths relative to project root
$LogDir = Join-Path $ProjectRoot $Config.logDirectory
$SessionsDir = Join-Path $ProjectRoot $Config.sessionDirectory
$MetadataDir = Join-Path $ProjectRoot $Config.metadataDirectory

# Create directories if they don't exist
@($LogDir, $SessionsDir, $MetadataDir) | ForEach-Object {
    if (-not (Test-Path $_)) {
        New-Item -ItemType Directory -Path $_ -Force | Out-Null
    }
}

# Generate timestamped filename
$Timestamp = Get-Date -Format $Config.timestampFormat
$SessionFile = Join-Path $SessionsDir "session_$Timestamp.txt"
$MetadataFile = Join-Path $MetadataDir "session_$Timestamp.json"

# Stop any existing transcript gracefully
try {
    Stop-Transcript -ErrorAction SilentlyContinue | Out-Null
} catch {
    # Transcript wasn't running, that's fine
}

# Gather session metadata
$SessionStart = Get-Date
$Metadata = @{
    sessionId = $Timestamp
    startTime = $SessionStart.ToString("o")
    endTime = $null
    host = @{
        computerName = $env:COMPUTERNAME
        userName = $env:USERNAME
        osVersion = [System.Environment]::OSVersion.VersionString
        powershellVersion = $PSVersionTable.PSVersion.ToString()
        workingDirectory = (Get-Location).Path
    }
    files = @{
        sessionLog = $SessionFile
        metadata = $MetadataFile
    }
    stats = @{
        commandsExecuted = 0
        errorsEncountered = 0
        duration = $null
    }
}

# Write session header to log file
$HeaderContent = @"
================================================================================
SESSION START: $($SessionStart.ToString("yyyy-MM-dd HH:mm:ss"))
Session ID: $Timestamp
Computer: $($env:COMPUTERNAME)
User: $($env:USERNAME)
Working Directory: $((Get-Location).Path)
PowerShell Version: $($PSVersionTable.PSVersion)
================================================================================

"@

Add-Content -Path $SessionFile -Value $HeaderContent

# Start transcript
try {
    Start-Transcript -Path $SessionFile -Append | Out-Null

    # Store session info in environment for other scripts
    $env:SESSION_LOGGER_ACTIVE = "true"
    $env:SESSION_LOGGER_FILE = $SessionFile
    $env:SESSION_LOGGER_METADATA = $MetadataFile
    $env:SESSION_LOGGER_START = $SessionStart.ToString("o")
    $env:SESSION_LOGGER_ID = $Timestamp

    # Write initial metadata if enabled
    if ($Config.enableMetadata -and -not $NoMetadata) {
        $Metadata | ConvertTo-Json -Depth 10 | Set-Content -Path $MetadataFile
    }

    # Success message
    Write-Host ""
    Write-Host "============================================" -ForegroundColor Green
    Write-Host "  SESSION LOGGING STARTED" -ForegroundColor Green
    Write-Host "============================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "  Session ID: $Timestamp" -ForegroundColor Cyan
    Write-Host "  Log File: $SessionFile" -ForegroundColor Cyan
    if ($Config.enableMetadata -and -not $NoMetadata) {
        Write-Host "  Metadata: $MetadataFile" -ForegroundColor Cyan
    }
    Write-Host ""
    Write-Host "  Everything will be captured until you stop." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  To stop: .\scripts\windows\stop-logging.ps1" -ForegroundColor Gray
    Write-Host ""
    Write-Host "============================================" -ForegroundColor Green
    Write-Host ""

} catch {
    Write-Host ""
    Write-Host "ERROR: Failed to start logging!" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    exit 1
}
