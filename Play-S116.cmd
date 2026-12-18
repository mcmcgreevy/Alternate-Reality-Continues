@echo off
setlocal
cd /d "%~dp0"
set "APPDATA=%~dp0tools\appdata-s116-playtest"
if not exist "%APPDATA%" mkdir "%APPDATA%"
set "ENGINE=%~dp0tools\godot\Godot_v4.5.1-stable_win64_console.exe"
if not exist "%ENGINE%" (
  echo Godot 4.5.1 is missing from tools\godot.
  pause
  exit /b 1
)
echo Green Boar Inn - fatigue recovery
echo 1  Prepare or replace only the S116 test save
echo 0  Resume the existing test save
choice /c 10 /n /m "Choose 1 or 0: "
if errorlevel 3 exit /b 1
if errorlevel 2 goto play
if not errorlevel 1 exit /b 1
"%ENGINE%" --headless --path "%~dp0." --script tools/prepare_s116_playtest.gd
if errorlevel 1 (
  pause
  exit /b 1
)
:play
echo F9 to load. Tap W once, wait for arrival, then A and E. Enter then Y buys two hours.
"%ENGINE%" --path "%~dp0."
endlocal
