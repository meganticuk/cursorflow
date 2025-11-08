@echo off
setlocal enabledelayedexpansion

echo ================================================
echo Cursor/Claude Session Management - Installation
echo ================================================
echo.

:: Get the directory where the script is located
set "SCRIPT_DIR=%~dp0"
set "SOURCE_DIR=%SCRIPT_DIR%commands"
:: Build .cursor and .claude directories one level above sessions
set "CURSOR_TARGET_DIR=%SCRIPT_DIR%..\.cursor\commands"
set "CLAUDE_TARGET_DIR=%SCRIPT_DIR%..\.claude\commands"

:: Check if source commands directory exists
if not exist "%SOURCE_DIR%" (
    echo [ERROR] Source 'commands' directory not found at: %SOURCE_DIR%
    echo Please run this script from the sessions directory.
    exit /b 1
)

:: Count files in source directory
set "FILE_COUNT=0"
for %%F in ("%SOURCE_DIR%\*.md") do set /a FILE_COUNT+=1

if %FILE_COUNT% EQU 0 (
    echo [ERROR] No command files found in: %SOURCE_DIR%
    exit /b 1
)

echo Found %FILE_COUNT% command file(s) to install.
echo.
echo Installing to both .cursor and .claude directories for compatibility...
echo.

:: Create .cursor directory structure (one level above sessions)
if exist "%SCRIPT_DIR%..\.cursor" (
    echo [INFO] .cursor directory found in parent directory.
) else (
    echo [INFO] .cursor directory not found. Creating it in parent directory...
    mkdir "%SCRIPT_DIR%..\.cursor"
    if errorlevel 1 (
        echo [ERROR] Failed to create .cursor directory.
        exit /b 1
    )
    echo [SUCCESS] Created .cursor directory.
)

:: Create .cursor\commands directory
if exist "%CURSOR_TARGET_DIR%" (
    echo [INFO] .cursor\commands directory found.
) else (
    echo [INFO] .cursor\commands directory not found. Creating it...
    mkdir "%CURSOR_TARGET_DIR%"
    if errorlevel 1 (
        echo [ERROR] Failed to create .cursor\commands directory.
        exit /b 1
    )
    echo [SUCCESS] Created .cursor\commands directory.
)

:: Create .claude directory structure (one level above sessions)
if exist "%SCRIPT_DIR%..\.claude" (
    echo [INFO] .claude directory found in parent directory.
) else (
    echo [INFO] .claude directory not found. Creating it in parent directory...
    mkdir "%SCRIPT_DIR%..\.claude"
    if errorlevel 1 (
        echo [ERROR] Failed to create .claude directory.
        exit /b 1
    )
    echo [SUCCESS] Created .claude directory.
)

:: Create .claude\commands directory
if exist "%CLAUDE_TARGET_DIR%" (
    echo [INFO] .claude\commands directory found.
) else (
    echo [INFO] .claude\commands directory not found. Creating it...
    mkdir "%CLAUDE_TARGET_DIR%"
    if errorlevel 1 (
        echo [ERROR] Failed to create .claude\commands directory.
        exit /b 1
    )
    echo [SUCCESS] Created .claude\commands directory.
)

echo.
echo [INFO] Checking for file conflicts...
echo.

:: Create sessions directory if it doesn't exist
if not exist "sessions" (
    echo [INFO] Creating sessions directory...
    mkdir "sessions"
    if errorlevel 1 (
        echo [ERROR] Failed to create sessions directory.
        exit /b 1
    )
    echo [SUCCESS] Created sessions directory.
    echo.
)

:: Create .current-session file if it doesn't exist
if not exist "sessions\.current-session" (
    echo [INFO] Creating sessions\.current-session file...
    type nul > "sessions\.current-session"
    if errorlevel 1 (
        echo [ERROR] Failed to create .current-session file.
        exit /b 1
    )
    echo [SUCCESS] Created sessions\.current-session file.
    echo.
)

:: Copy files to .cursor directory
set "CURSOR_COPIED=0"
set "CURSOR_RENAMED=0"
set "CURSOR_FAILED=0"

echo [INFO] Installing to .cursor\commands...
echo.

for %%F in ("%SOURCE_DIR%\*.md") do (
    set "FILENAME=%%~nxF"
    set "TARGET_FILE=%CURSOR_TARGET_DIR%\!FILENAME!"

    if exist "!TARGET_FILE!" (
        :: File exists, need to rename
        set "BASE_NAME=%%~nF"
        set "COUNTER=1"

        :find_unique_name_cursor
        set "NEW_NAME=!BASE_NAME!-!COUNTER!.md"
        set "NEW_TARGET=%CURSOR_TARGET_DIR%\!NEW_NAME!"

        if exist "!NEW_TARGET!" (
            set /a COUNTER+=1
            goto find_unique_name_cursor
        )

        echo [CONFLICT] !FILENAME! already exists in .cursor\commands
        echo [ACTION] Copying as !NEW_NAME!
        copy "%%F" "!NEW_TARGET!" >nul 2>&1
        if errorlevel 1 (
            echo [ERROR] Failed to copy !FILENAME!
            set /a CURSOR_FAILED+=1
        ) else (
            set /a CURSOR_RENAMED+=1
        )
    ) else (
        :: No conflict, copy normally
        echo [COPY] !FILENAME! --^> .cursor\commands
        copy "%%F" "!TARGET_FILE!" >nul 2>&1
        if errorlevel 1 (
            echo [ERROR] Failed to copy !FILENAME!
            set /a CURSOR_FAILED+=1
        ) else (
            set /a CURSOR_COPIED+=1
        )
    )
)

echo.

:: Copy files to .claude directory
set "CLAUDE_COPIED=0"
set "CLAUDE_RENAMED=0"
set "CLAUDE_FAILED=0"

echo [INFO] Installing to .claude\commands...
echo.

for %%F in ("%SOURCE_DIR%\*.md") do (
    set "FILENAME=%%~nxF"
    set "TARGET_FILE=%CLAUDE_TARGET_DIR%\!FILENAME!"

    if exist "!TARGET_FILE!" (
        :: File exists, need to rename
        set "BASE_NAME=%%~nF"
        set "COUNTER=1"

        :find_unique_name_claude
        set "NEW_NAME=!BASE_NAME!-!COUNTER!.md"
        set "NEW_TARGET=%CLAUDE_TARGET_DIR%\!NEW_NAME!"

        if exist "!NEW_TARGET!" (
            set /a COUNTER+=1
            goto find_unique_name_claude
        )

        echo [CONFLICT] !FILENAME! already exists in .claude\commands
        echo [ACTION] Copying as !NEW_NAME!
        copy "%%F" "!NEW_TARGET!" >nul 2>&1
        if errorlevel 1 (
            echo [ERROR] Failed to copy !FILENAME!
            set /a CLAUDE_FAILED+=1
        ) else (
            set /a CLAUDE_RENAMED+=1
        )
    ) else (
        :: No conflict, copy normally
        echo [COPY] !FILENAME! --^> .claude\commands
        copy "%%F" "!TARGET_FILE!" >nul 2>&1
        if errorlevel 1 (
            echo [ERROR] Failed to copy !FILENAME!
            set /a CLAUDE_FAILED+=1
        ) else (
            set /a CLAUDE_COPIED+=1
        )
    )
)

echo.
echo ================================================
echo Installation Summary
echo ================================================
echo.
echo .cursor\commands:
echo   Files copied: %CURSOR_COPIED%
echo   Files renamed: %CURSOR_RENAMED%
echo   Files failed: %CURSOR_FAILED%
echo.
echo .claude\commands:
echo   Files copied: %CLAUDE_COPIED%
echo   Files renamed: %CLAUDE_RENAMED%
echo   Files failed: %CLAUDE_FAILED%
echo.

set /a TOTAL_FAILED=%CURSOR_FAILED%+%CLAUDE_FAILED%

if %TOTAL_FAILED% GTR 0 (
    echo [WARNING] Some files failed to copy. Please check permissions.
    exit /b 1
)

echo [SUCCESS] Installation complete!
echo.
echo You can now use the following commands in Cursor or Claude Code:
echo   /project:session-start [name]   - Start a new session
echo   /project:session-update [notes] - Update current session
echo   /project:session-end            - End current session
echo   /project:session-current        - View current session
echo   /project:session-list           - List all sessions
echo   /project:session-help           - Show help
echo.
echo Session files will be stored in: %SCRIPT_DIR%
echo.

endlocal
