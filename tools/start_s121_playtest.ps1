param([ValidateRange(0,5)][int]$Checkpoint = 0)
$ErrorActionPreference = 'Stop'
$playtestProject = Split-Path $PSScriptRoot -Parent
$playtestGodot = Join-Path $PSScriptRoot 'godot/Godot_v4.5.1-stable_win64_console.exe'
$previousAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path $PSScriptRoot 'appdata-s121-playtest'
    New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
    & $playtestGodot --headless --path $playtestProject --script 'tools/prepare_s121_playtest.gd' -- $Checkpoint
    if ($LASTEXITCODE -ne 0) { throw 'Could not prepare the isolated door playtest.' }
    & $playtestGodot --path $playtestProject
} finally {
    $env:APPDATA = $previousAppData
}
