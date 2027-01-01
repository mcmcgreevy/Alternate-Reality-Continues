@echo off
setlocal
cd /d "%~dp0"
set "APPDATA=%~dp0tools\appdata-s130-playtest"
if not exist "%APPDATA%" mkdir "%APPDATA%"
set "ENGINE=%~dp0tools\godot\Godot_v4.5.1-stable_win64_console.exe"
echo Choose an isolated checkpoint. Press L to load, then E and W.
echo 1  Northern Gate (35,0) facing north
echo 2  Western Gate (0,36) facing west
echo 3  Southern Gate (35,63) facing south
choice /c 123 /n /m "Checkpoint? "
set "POINT=%ERRORLEVEL%"
"%ENGINE%" --headless --path . --script tools/prepare_s130_playtest.gd -- %POINT%
if errorlevel 1 (
  pause
  exit /b 1
)
"%ENGINE%" --path .
