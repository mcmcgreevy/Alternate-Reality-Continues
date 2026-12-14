@echo off
setlocal
set "APPDATA=%~dp0appdata-s115-playtest"
if not exist "%APPDATA%\" mkdir "%APPDATA%" || exit /b 1
set "checkpoint=%~1"
if not defined checkpoint set "checkpoint=0"
"%~dp0godot\Godot_v4.5.1-stable_win64_console.exe" --headless --path "%~dp0.." --script tools/prepare_s115_playtest.gd -- "%checkpoint%"
if errorlevel 1 exit /b 1
start "" "%~dp0godot\Godot_v4.5.1-stable_win64.exe" --path "%~dp0.."
