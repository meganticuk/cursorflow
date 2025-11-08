# Session Logger - Windows Installer
# Sets up the session logger on Windows with optional auto-start

param(
    [switch]$AutoStart,
    [switch]$Help
)

if ($Help) {
    Write-Host ""
    Write-Host "Session Logger - Windows Installer" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Usage: .\install.ps1 [options]"
    Write-Host ""
    Write-Host "Options:"
    Write-Host "  -AutoStart    Add logger to PowerShell profile for auto-start"
    Write-Host "  -Help         Show this help message"
    Write-Host ""
    exit 0
}

$ProjectRoot = $PSScriptRoot

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  SESSION LOGGER - INSTALLATION" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Installing to: $ProjectRoot" -ForegroundColor Gray
Write-Host ""

# Create directory structure
$Directories = @(
    "logs",
    "logs/sessions",
    "logs/metadata",
    "config"
)

Write-Host "Creating directory structure..." -ForegroundColor Yellow
foreach ($Dir in $Directories) {
    $Path = Join-Path $ProjectRoot $Dir
    if (-not (Test-Path $Path)) {
        New-Item -ItemType Directory -Path $Path -Force | Out-Null
        Write-Host "  + Created: $Dir" -ForegroundColor Green
    } else {
        Write-Host "  ✓ Exists: $Dir" -ForegroundColor Gray
    }
}

# Create config file if it doesn't exist
$ConfigPath = Join-Path $ProjectRoot "config\config.json"
$DefaultConfigPath = Join-Path $ProjectRoot "config\config.default.json"

if (-not (Test-Path $ConfigPath)) {
    if (Test-Path $DefaultConfigPath) {
        Copy-Item $DefaultConfigPath $ConfigPath
        Write-Host "  + Created config file" -ForegroundColor Green
    } else {
        Write-Host "  ! Warning: Default config not found" -ForegroundColor Yellow
    }
} else {
    Write-Host "  ✓ Config file exists" -ForegroundColor Gray
}

# Make scripts executable (not needed on Windows, but good practice)
Write-Host ""
Write-Host "Verifying scripts..." -ForegroundColor Yellow
$ScriptFiles = Get-ChildItem -Path (Join-Path $ProjectRoot "scripts\windows") -Filter "*.ps1"
foreach ($Script in $ScriptFiles) {
    Write-Host "  ✓ $($Script.Name)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Installation complete!" -ForegroundColor Green
Write-Host ""

# Auto-start setup
if ($AutoStart) {
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host "  SETTING UP AUTO-START" -ForegroundColor Cyan
    Write-Host "============================================" -ForegroundColor Cyan
    Write-Host ""

    $ProfilePath = $PROFILE
    $ProfileDir = Split-Path $ProfilePath -Parent

    # Create profile directory if it doesn't exist
    if (-not (Test-Path $ProfileDir)) {
        New-Item -ItemType Directory -Path $ProfileDir -Force | Out-Null
    }

    # Create profile file if it doesn't exist
    if (-not (Test-Path $ProfilePath)) {
        New-Item -ItemType File -Path $ProfilePath -Force | Out-Null
    }

    # Check if logger is already in profile
    $ProfileContent = Get-Content $ProfilePath -Raw -ErrorAction SilentlyContinue
    $LoggerLine = ". `"$ProjectRoot\scripts\windows\start-logging.ps1`""

    if ($ProfileContent -notlike "*start-logging.ps1*") {
        # Add logger to profile
        $Addition = @"

# Session Logger - Auto-start
# Added by session-logger installer
if (`$Host.Name -eq 'ConsoleHost') {
    $LoggerLine
}

"@
        Add-Content -Path $ProfilePath -Value $Addition
        Write-Host "  + Added to PowerShell profile" -ForegroundColor Green
        Write-Host "  + Location: $ProfilePath" -ForegroundColor Gray
        Write-Host ""
        Write-Host "  Logging will auto-start in new PowerShell sessions!" -ForegroundColor Yellow
    } else {
        Write-Host "  ✓ Already in PowerShell profile" -ForegroundColor Gray
    }
    Write-Host ""
}

# Usage instructions
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  QUICK START" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Start logging:" -ForegroundColor Yellow
Write-Host "  . .\scripts\windows\start-logging.ps1" -ForegroundColor Cyan
Write-Host ""
Write-Host "Stop logging:" -ForegroundColor Yellow
Write-Host "  .\scripts\windows\stop-logging.ps1" -ForegroundColor Cyan
Write-Host ""
Write-Host "View logs:" -ForegroundColor Yellow
Write-Host "  .\scripts\windows\view-logs.ps1" -ForegroundColor Cyan
Write-Host "  .\scripts\windows\view-logs.ps1 -List" -ForegroundColor Cyan
Write-Host "  .\scripts\windows\view-logs.ps1 -Follow" -ForegroundColor Cyan
Write-Host "  .\scripts\windows\view-logs.ps1 -Metadata" -ForegroundColor Cyan
Write-Host ""

if (-not $AutoStart) {
    Write-Host "Tip: Run with -AutoStart to enable auto-start" -ForegroundColor Gray
    Write-Host "  .\install.ps1 -AutoStart" -ForegroundColor DarkGray
    Write-Host ""
}

Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
