<#
.SYNOPSIS
    Builds, formats-checks, lints, tests, and packages STEAL & SURVIVE 2027 on Windows.
#>
$ErrorActionPreference = "Stop"

Write-Host "=== [1/5] StyLua check ===" -ForegroundColor Cyan
stylua --check src/ tests/ --glob "!src/server/Vendor/**"

Write-Host "=== [2/5] Selene lint ===" -ForegroundColor Cyan
selene src/ --exclude "src/server/Vendor/**"

Write-Host "=== [3/5] Luau unit & integration tests ===" -ForegroundColor Cyan
python scripts/run-luau-tests.py

Write-Host "=== [4/5] Rojo build (.rbxl + .rbxlx + sourcemap) ===" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path "releases" | Out-Null
rojo build default.project.json -o releases/StealAndSurvive2027.rbxl
rojo build default.project.json -o releases/StealAndSurvive2027.rbxlx
rojo sourcemap default.project.json -o sourcemap.json

Write-Host "=== [5/5] Lune place inspection ===" -ForegroundColor Cyan
lune run tests/lune_check.luau releases/StealAndSurvive2027.rbxl

Write-Host "BUILD COMPLETE! Open releases\StealAndSurvive2027.rbxl in Roblox Studio." -ForegroundColor Green
