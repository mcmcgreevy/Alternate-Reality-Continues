@echo off
setlocal
set "APPDATA=%~dp0appdata-f05-duplicates"
if not exist "%APPDATA%\" mkdir "%APPDATA%" || exit /b 1
set "checkpoint=%~1"
if not defined checkpoint set "checkpoint=1"
"%~dp0godot\Godot_v4.5.1-stable_win64_console.exe" --headless --path "%~dp0.." --script tools/check_duplicate_access.gd -- "%checkpoint%"
if errorlevel 1 exit /b 1
start "" "%~dp0godot\Godot_v4.5.1-stable_win64.exe" --path "%~dp0.."
