<#
.SYNOPSIS
    STEAL & SURVIVE 2027 — 1-Click Windows Launcher & Studio Bridge.
.DESCRIPTION
    Unified entry point for Windows PCs with Roblox Studio.
    Works 100% independently of Arena.ai. Never installs anything without your permission
    and never auto-publishes live to Roblox.
#>
[CmdletBinding()]
param(
    [ValidateSet("Menu", "Launch", "OpenPlace", "RojoServe", "Build", "Test", "Install", "ReleaseCheck", "StudioQA", "VerifyAssets", "Backup", "Benchmark", "ValidateMonetization", "HealthCheck", "Rollback")]
    [string]$Action = "Menu"
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

function Write-Banner {
    Clear-Host
    Write-Host "================================================================" -ForegroundColor Cyan
    Write-Host "  STEAL & SURVIVE 2027 (v2.0.0-rc2) — Global Production Bridge  " -ForegroundColor White
    Write-Host "================================================================" -ForegroundColor Cyan
    Write-Host "  Repo Root : $Root" -ForegroundColor DarkGray
    Write-Host "  Mode      : 100% Local & Independent (Zero Arena.ai Lock-In)" -ForegroundColor DarkGray
    Write-Host ""
}

function Show-QuickStatus {
    $studioExe = Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions" -Filter "RobloxStudioBeta.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    $mcpBat    = Join-Path $env:LOCALAPPDATA "Roblox\mcp.bat"
    $placeFile = Join-Path $Root "releases\StealAndSurvive2027.rbxlx"

    $checks = @(
        @{ Name = "Roblox Studio";  Ok = [bool]$studioExe; Detail = if ($studioExe) { "Installed" } else { "Not found in LOCALAPPDATA" } },
        @{ Name = "Studio MCP";     Ok = (Test-Path $mcpBat); Detail = if (Test-Path $mcpBat) { $mcpBat } else { "Update Roblox Studio to enable" } },
        @{ Name = "Git";            Ok = [bool](Get-Command git -ErrorAction SilentlyContinue); Detail = "CLI" },
        @{ Name = "Python 3";       Ok = [bool](Get-Command python -ErrorAction SilentlyContinue); Detail = "CLI" },
        @{ Name = "Rokit";          Ok = [bool](Get-Command rokit -ErrorAction SilentlyContinue); Detail = "Toolchain" },
        @{ Name = "Rojo";           Ok = [bool](Get-Command rojo -ErrorAction SilentlyContinue); Detail = "Live Sync" },
        @{ Name = "Place .rbxlx";   Ok = (Test-Path $placeFile); Detail = if (Test-Path $placeFile) { "{0:N1} KB" -f ((Get-Item $placeFile).Length / 1KB) } else { "Run BUILD-GAME.ps1" } }
    )
    Write-Host "  [System Status]" -ForegroundColor Yellow
    foreach ($c in $checks) {
        $tag = if ($c.Ok) { "[OK]  " } else { "[MISS]" }
        $col = if ($c.Ok) { "Green" } else { "DarkYellow" }
        Write-Host ("   {0} {1,-16} : {2}" -f $tag, $c.Name, $c.Detail) -ForegroundColor $col
    }
    Write-Host ""
}

function Open-PlaceInStudio {
    $placeFile = Join-Path $Root "releases\StealAndSurvive2027.rbxlx"
    if (-not (Test-Path $placeFile)) {
        Write-Host "Place file missing — building first..." -ForegroundColor Yellow
        & (Join-Path $Root "BUILD-GAME.ps1")
    }
    Write-Host "Opening $placeFile in Roblox Studio..." -ForegroundColor Cyan
    Start-Process $placeFile
}

switch ($Action) {
    "Launch"       { & (Join-Path $Root "LAUNCH-GAME.ps1"); return }
    "OpenPlace"    { Open-PlaceInStudio; return }
    "RojoServe"    { & (Join-Path $Root "CONNECT-STUDIO.ps1"); return }
    "Build"        { & (Join-Path $Root "BUILD-GAME.ps1"); return }
    "Test"         { & (Join-Path $Root "RUN-TESTS.ps1"); return }
    "Install"              { & (Join-Path $Root "INSTALL-TOOLS.ps1"); return }
    "ReleaseCheck"         { & (Join-Path $Root "RELEASE-CHECK.ps1"); return }
    "StudioQA"             { & (Join-Path $Root "RUN-STUDIO-QA.ps1"); return }
    "VerifyAssets"         { & (Join-Path $Root "VERIFY-ASSETS.ps1"); return }
    "Backup"               { & (Join-Path $Root "BACKUP-PROJECT.ps1"); return }
    "Benchmark"            { & (Join-Path $Root "BENCHMARK-GAME.ps1"); return }
    "ValidateMonetization" { & (Join-Path $Root "VALIDATE-MONETIZATION.ps1"); return }
    "HealthCheck"          { & (Join-Path $Root "CHECK-SERVER-HEALTH.ps1"); return }
    "Rollback"             { & (Join-Path $Root "ROLLBACK-RELEASE.ps1") -ListTags; return }
}

while ($true) {
    Write-Banner
    Show-QuickStatus
    Write-Host "  Choose an action (14-Script Windows Studio Bridge):" -ForegroundColor White
    Write-Host "   [L]  ONE-CLICK 8-STEP LAUNCHER (LAUNCH-GAME.ps1 — Recommended!)" -ForegroundColor Green
    Write-Host "   [1]  Open StealAndSurvive2027.rbxlx directly in Roblox Studio" -ForegroundColor Green
    Write-Host "   [2]  Connect Studio (Rojo Live-Sync + Official Studio MCP)" -ForegroundColor Cyan
    Write-Host "   [3]  Build Game (.rbxlx + .rbxl + SourceKit.zip + SHA-256)" -ForegroundColor Cyan
    Write-Host "   [4]  Run Local Tests & Static Security Audit (577 VM tests)" -ForegroundColor Cyan
    Write-Host "   [5]  Install ONLY Missing Dev Tools (Skips Installed Tools!)" -ForegroundColor Yellow
    Write-Host "   [6]  Run Pre-Release Quality & Compliance Gate" -ForegroundColor Magenta
    Write-Host "   [7]  Interactive Studio QA Runner (S1-S25 + Markdown report)" -ForegroundColor White
    Write-Host "   [8]  Verify Assets & Release Artifact Checksums" -ForegroundColor Cyan
    Write-Host "   [9]  Run Economy (30/90/365d) & Scale (100->5M CCU) Benchmark" -ForegroundColor Cyan
    Write-Host "   [10] Validate Fair Monetization 3.0 (Zero P2W / Zero Lootbox)" -ForegroundColor Green
    Write-Host "   [11] Check Server Architecture & Config Health" -ForegroundColor Cyan
    Write-Host "   [12] Create Safe Local Project Backup (.zip + git bundle)" -ForegroundColor Yellow
    Write-Host "   [13] Safe Release Rollback Helper (List tags / Export .rbxlx)" -ForegroundColor Magenta
    Write-Host "   [Q]  Quit" -ForegroundColor DarkGray
    Write-Host ""
    $choice = (Read-Host "  Select [L/1-13/Q]").Trim().ToUpperInvariant()

    switch ($choice) {
        "L"  { & (Join-Path $Root "LAUNCH-GAME.ps1") }
        "1"  { Open-PlaceInStudio }
        "2"  { & (Join-Path $Root "CONNECT-STUDIO.ps1") }
        "3"  { & (Join-Path $Root "BUILD-GAME.ps1") }
        "4"  { & (Join-Path $Root "RUN-TESTS.ps1") }
        "5"  { & (Join-Path $Root "INSTALL-TOOLS.ps1") }
        "6"  { & (Join-Path $Root "RELEASE-CHECK.ps1") }
        "7"  { & (Join-Path $Root "RUN-STUDIO-QA.ps1") }
        "8"  { & (Join-Path $Root "VERIFY-ASSETS.ps1") }
        "9"  { & (Join-Path $Root "BENCHMARK-GAME.ps1") }
        "10" { & (Join-Path $Root "VALIDATE-MONETIZATION.ps1") }
        "11" { & (Join-Path $Root "CHECK-SERVER-HEALTH.ps1") }
        "12" { & (Join-Path $Root "BACKUP-PROJECT.ps1") }
        "13" { & (Join-Path $Root "ROLLBACK-RELEASE.ps1") -ListTags }
        "Q"  { break }
        default { Write-Host "  Unknown selection '$choice'." -ForegroundColor Red }
    }
    if ($choice -eq "Q") { break }
    Write-Host ""
    Read-Host "  Press ENTER to return to menu" | Out-Null
}
