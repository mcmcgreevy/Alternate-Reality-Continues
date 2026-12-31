@echo off
setlocal
cd /d "%~dp0"
set "APPDATA=%~dp0tools\appdata-s127-playtest"
if not exist "%APPDATA%" mkdir "%APPDATA%"
set "ENGINE=%~dp0tools\godot\Godot_v4.5.1-stable_win64_console.exe"
echo Resetting only the isolated S127 checkpoint. Press L, then E and W.
"%ENGINE%" --headless --path . --script tools/prepare_s127_playtest.gd
if errorlevel 1 (
  pause
  exit /b 1
)
if /i "%~1"=="--check" exit /b 0
"%ENGINE%" --path .
