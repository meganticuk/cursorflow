# Session Logger - Stop Logging
# Gracefully stops the current logging session and updates metadata

param(
    [switch]$Force
)

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  STOPPING SESSION LOGGING" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Check if logging is active
if ($env:SESSION_LOGGER_ACTIVE -ne "true") {
    Write-Host "  No active logging session found." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""
    exit 0
}

$SessionFile = $env:SESSION_LOGGER_FILE
$MetadataFile = $env:SESSION_LOGGER_METADATA
$SessionStart = $env:SESSION_LOGGER_START
$SessionId = $env:SESSION_LOGGER_ID

try {
    # Calculate session duration
    $StartTime = [DateTime]::Parse($SessionStart)
    $EndTime = Get-Date
    $Duration = $EndTime - $StartTime

    # Stop transcript first
    Stop-Transcript | Out-Null

    # Write closing marker to session file
    if ($SessionFile -and (Test-Path $SessionFile)) {
        $ClosingMarker = @"

================================================================================
SESSION END: $($EndTime.ToString("yyyy-MM-dd HH:mm:ss"))
Duration: $($Duration.ToString("hh\:mm\:ss"))
Session ID: $SessionId
================================================================================
"@
        Add-Content -Path $SessionFile -Value $ClosingMarker
        Write-Host "  Session log saved:" -ForegroundColor Green
        Write-Host "    $SessionFile" -ForegroundColor Gray
    }

    # Update metadata if exists
    if ($MetadataFile -and (Test-Path $MetadataFile)) {
        try {
            $Metadata = Get-Content $MetadataFile | ConvertFrom-Json
            $Metadata.endTime = $EndTime.ToString("o")
            $Metadata.stats.duration = $Duration.TotalSeconds

            # Count commands and errors from log file
            if (Test-Path $SessionFile) {
                $LogContent = Get-Content $SessionFile
                # Simple heuristic: count PS> prompts as commands
                $Metadata.stats.commandsExecuted = ($LogContent | Select-String -Pattern "^PS>" -AllMatches).Count
                # Count error patterns
                $Metadata.stats.errorsEncountered = ($LogContent | Select-String -Pattern "Error|Exception|Failed" -AllMatches).Count
            }

            $Metadata | ConvertTo-Json -Depth 10 | Set-Content -Path $MetadataFile
            Write-Host "  Metadata updated:" -ForegroundColor Green
            Write-Host "    $MetadataFile" -ForegroundColor Gray
            Write-Host ""
            Write-Host "  Session Stats:" -ForegroundColor Cyan
            Write-Host "    Duration: $($Duration.ToString("hh\:mm\:ss"))" -ForegroundColor Gray
            Write-Host "    Commands: $($Metadata.stats.commandsExecuted)" -ForegroundColor Gray
        } catch {
            Write-Host "  Warning: Could not update metadata" -ForegroundColor Yellow
        }
    }

    # Clear environment variables
    $env:SESSION_LOGGER_ACTIVE = $null
    $env:SESSION_LOGGER_FILE = $null
    $env:SESSION_LOGGER_METADATA = $null
    $env:SESSION_LOGGER_START = $null
    $env:SESSION_LOGGER_ID = $null

    Write-Host ""
    Write-Host "  Logging stopped successfully!" -ForegroundColor Green

} catch {
    if ($Force) {
        # Force stop even on error
        try { Stop-Transcript -ErrorAction SilentlyContinue } catch {}
        $env:SESSION_LOGGER_ACTIVE = $null
        $env:SESSION_LOGGER_FILE = $null
        $env:SESSION_LOGGER_METADATA = $null
        $env:SESSION_LOGGER_START = $null
        $env:SESSION_LOGGER_ID = $null
        Write-Host "  Force stopped (some errors occurred)" -ForegroundColor Yellow
    } else {
        Write-Host "  Error stopping session:" -ForegroundColor Red
        Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
        Write-Host ""
        Write-Host "  Try: .\scripts\windows\stop-logging.ps1 -Force" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
