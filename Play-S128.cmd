@echo off
setlocal
cd /d "%~dp0"
set "APPDATA=%~dp0tools\appdata-s128-playtest"
if not exist "%APPDATA%" mkdir "%APPDATA%"
set "ENGINE=%~dp0tools\godot\Godot_v4.5.1-stable_win64_console.exe"
echo Choose an isolated checkpoint. Press L to load, then E and W.
echo 1  North street (16,1) facing south
echo 2  West street (5,7) facing east
echo 3  West street (5,8) facing east
echo 4  South street (16,13) facing north
choice /c 1234 /n /m "Checkpoint? "
set "POINT=%ERRORLEVEL%"
"%ENGINE%" --headless --path . --script tools/prepare_s128_playtest.gd -- %POINT%
if errorlevel 1 (
  pause
  exit /b 1
)
"%ENGINE%" --path .
