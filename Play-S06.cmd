@echo off
setlocal
cd /d "%~dp0"
set "APPDATA=%~dp0tools\appdata-s06-playtest"
if not exist "%APPDATA%" mkdir "%APPDATA%"
set "S06_ENGINE=%~dp0tools\godot\Godot_v4.5.1-stable_win64.exe"
if not exist "%S06_ENGINE%" set "S06_ENGINE=%~dp0..\..\..\tools\godot\Godot_v4.5.1-stable_win64.exe"
if not exist "%S06_ENGINE%" (
  echo Godot 4.5.1 was not found in tools\godot.
  pause
  exit /b 1
)
echo S06 uses separate test saves. Close any previous S06 game before launching.
start "S06 movement playtest" "%S06_ENGINE%" --path "%~dp0."
endlocal
