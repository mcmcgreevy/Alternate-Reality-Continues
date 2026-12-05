$ErrorActionPreference = 'Stop'
$sprintProject = Split-Path $PSScriptRoot -Parent
$sprintGodot = Join-Path $PSScriptRoot 'godot/Godot_v4.5.1-stable_win64_console.exe'
$previousAppData = $env:APPDATA
try {
    $env:APPDATA = Join-Path $PSScriptRoot 'appdata-s07-playtest'
    New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
    & $sprintGodot --headless --path $sprintProject --script 'tools/prepare_s07_playtest.gd'
    if ($LASTEXITCODE -ne 0) { throw 'Could not prepare the isolated playtest.' }
    & $sprintGodot --path $sprintProject
} finally {
    $env:APPDATA = $previousAppData
}
