@echo off
setlocal
cd /d "%~dp0"
set "APPDATA=%~dp0tools\appdata-s129-playtest"
if not exist "%APPDATA%" mkdir "%APPDATA%"
set "ENGINE=%~dp0tools\godot\Godot_v4.5.1-stable_win64_console.exe"
echo Choose an isolated checkpoint. Press L to load, then E and W.
echo 1  Palace (59,16) facing south
echo 2  Palace gates (52,22) facing east
choice /c 12 /n /m "Checkpoint? "
set "POINT=%ERRORLEVEL%"
"%ENGINE%" --headless --path . --script tools/prepare_s129_playtest.gd -- %POINT%
if errorlevel 1 (
  pause
  exit /b 1
)
"%ENGINE%" --path .
