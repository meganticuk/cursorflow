# Session Logger - View Logs
# View session logs with various options

param(
    [Parameter()]
    [int]$Last = 100,

    [Parameter()]
    [switch]$All,

    [Parameter()]
    [switch]$Follow,

    [Parameter()]
    [switch]$List,

    [Parameter()]
    [string]$SessionId,

    [Parameter()]
    [switch]$Metadata
)

# Determine script root
$ScriptRoot = Split-Path -Parent $PSCommandPath
$ProjectRoot = Split-Path -Parent (Split-Path -Parent $ScriptRoot)

# Load configuration
$ConfigPath = Join-Path $ProjectRoot "config\config.json"
if (-not (Test-Path $ConfigPath)) {
    $ConfigPath = Join-Path $ProjectRoot "config\config.default.json"
}

if (-not (Test-Path $ConfigPath)) {
    Write-Host "ERROR: Configuration file not found!" -ForegroundColor Red
    exit 1
}

$Config = Get-Content $ConfigPath | ConvertFrom-Json
$SessionsDir = Join-Path $ProjectRoot $Config.sessionDirectory
$MetadataDir = Join-Path $ProjectRoot $Config.metadataDirectory

if (-not (Test-Path $SessionsDir)) {
    Write-Host ""
    Write-Host "No logs directory found!" -ForegroundColor Red
    Write-Host "Run: .\scripts\windows\start-logging.ps1" -ForegroundColor Cyan
    Write-Host ""
    exit 1
}

# List all sessions
if ($List) {
    Write-Host ""
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host "  ALL SESSIONS" -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""

    $Sessions = Get-ChildItem -Path $SessionsDir -File -Filter "session_*.txt" |
                Sort-Object LastWriteTime -Descending

    if ($Sessions.Count -eq 0) {
        Write-Host "  No sessions found." -ForegroundColor Yellow
    } else {
        foreach ($Session in $Sessions) {
            $SessionId = $Session.BaseName -replace "session_", ""
            $Size = "{0:N2} KB" -f ($Session.Length / 1KB)
            Write-Host "  [$SessionId]" -ForegroundColor Cyan -NoNewline
            Write-Host " - $($Session.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss"))" -ForegroundColor Gray -NoNewline
            Write-Host " ($Size)" -ForegroundColor DarkGray
        }
    }

    Write-Host ""
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""
    exit 0
}

# Determine which log file to view
if ($SessionId) {
    $LogFile = Get-ChildItem -Path $SessionsDir -File -Filter "session_$SessionId.txt" | Select-Object -First 1
    if (-not $LogFile) {
        Write-Host ""
        Write-Host "Session not found: $SessionId" -ForegroundColor Red
        Write-Host "Use -List to see all sessions" -ForegroundColor Yellow
        Write-Host ""
        exit 1
    }
} else {
    # Get latest session file
    $LogFile = Get-ChildItem -Path $SessionsDir -File -Filter "session_*.txt" |
               Sort-Object LastWriteTime -Descending |
               Select-Object -First 1
}

if (-not $LogFile) {
    Write-Host ""
    Write-Host "No session logs found!" -ForegroundColor Yellow
    Write-Host "Run: .\scripts\windows\start-logging.ps1" -ForegroundColor Cyan
    Write-Host ""
    exit 1
}

$SessionIdFromFile = $LogFile.BaseName -replace "session_", ""

# Show metadata
if ($Metadata) {
    $MetadataPath = Join-Path $MetadataDir "session_$SessionIdFromFile.json"

    Write-Host ""
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host "  SESSION METADATA" -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""

    if (Test-Path $MetadataPath) {
        $Meta = Get-Content $MetadataPath | ConvertFrom-Json

        Write-Host "  Session ID: $($Meta.sessionId)" -ForegroundColor Cyan
        Write-Host "  Start Time: $($Meta.startTime)" -ForegroundColor Gray
        if ($Meta.endTime) {
            Write-Host "  End Time: $($Meta.endTime)" -ForegroundColor Gray
            Write-Host "  Duration: $([TimeSpan]::FromSeconds($Meta.stats.duration).ToString("hh\:mm\:ss"))" -ForegroundColor Gray
        } else {
            Write-Host "  Status: Active" -ForegroundColor Green
        }
        Write-Host ""
        Write-Host "  Computer: $($Meta.host.computerName)" -ForegroundColor Gray
        Write-Host "  User: $($Meta.host.userName)" -ForegroundColor Gray
        Write-Host "  Working Dir: $($Meta.host.workingDirectory)" -ForegroundColor Gray
        Write-Host ""
        if ($Meta.stats.duration) {
            Write-Host "  Commands: $($Meta.stats.commandsExecuted)" -ForegroundColor Cyan
            Write-Host "  Errors: $($Meta.stats.errorsEncountered)" -ForegroundColor $(if ($Meta.stats.errorsEncountered -gt 0) { "Yellow" } else { "Gray" })
        }
    } else {
        Write-Host "  No metadata file found." -ForegroundColor Yellow
    }

    Write-Host ""
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""
    exit 0
}

# Display log file
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  SESSION LOG" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Session ID: $SessionIdFromFile" -ForegroundColor Cyan
Write-Host "  File: $($LogFile.Name)" -ForegroundColor Gray
Write-Host "  Modified: $($LogFile.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss"))" -ForegroundColor Gray
Write-Host "  Size: $("{0:N2} KB" -f ($LogFile.Length / 1KB))" -ForegroundColor Gray
Write-Host ""

if ($Follow) {
    Write-Host "  Following (Ctrl+C to stop)..." -ForegroundColor Yellow
    Write-Host ""
    Get-Content $LogFile.FullName -Wait -Tail 20
}
elseif ($All) {
    Get-Content $LogFile.FullName
}
else {
    Get-Content $LogFile.FullName | Select-Object -Last $Last
}

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
