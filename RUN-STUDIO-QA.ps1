<#
.SYNOPSIS
    STEAL & SURVIVE 2027 (v2.0.0-rc1) — Interactive Windows Roblox Studio QA Runner (S1-S20).
.DESCRIPTION
    Walks through the mandatory real Roblox Studio QA checklist (docs/STUDIO_QA_PLAYBOOK.md),
    records pass/fail/notes into a timestamped local Markdown report under reports/,
    and verifies the .rbxlx place artifact exists before launching Studio.
    Zero cost, 100% local, never publishes automatically.
#>
[CmdletBinding()]
param(
    [switch]$OpenStudio,
    [switch]$ListOnly
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$PlaceFile = Join-Path $Root "releases\StealAndSurvive2027.rbxlx"
$Playbook = Join-Path $Root "docs\STUDIO_QA_PLAYBOOK.md"

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 (v2.0.0-rc1) — Studio QA Runner" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

if (-not (Test-Path $PlaceFile)) {
    Write-Warning "Missing $PlaceFile — run .\BUILD-GAME.ps1 first!"
    exit 1
}

$Cases = @(
    "S1: Clean Studio Import & Boot (0 red errors in Output)",
    "S2: First-10-Seconds Onboarding & Golden Glowfin Spawn",
    "S3: Base Plot Assignment, Vault Collect & 3-Floor Upgrade",
    "S4: Wild Creature Pickup, Carry Speed & Deposit to Pedestal",
    "S5: Deterministic 3-to-1 Fusion (Mk.I -> Mk.II -> Mk.III)",
    "S6: Newcomer Shield, Manual Dome Shield & Fair Vault Raid",
    "S7: Mid-Raid Disconnect Vault Energy Safety Refund",
    "S8: Co-op Boss Fight (Void Titan) & Shared Trophy Award",
    "S9: Daily Quests, Playtime Gifts & Shared 2x Server Hype",
    "S10: Shop UI, Fair Monetization (ID==0 safe guard, zero P2W)",
    "S11: Mobile Touch Layout (48px min target, portrait/landscape)",
    "S12: Graceful Leave / Rejoin Persistence & BindToClose",
    "S13: 50-Creature Codex & 4 New Silhouettes (mammoth/mech/griffin/whale)",
    "S14: 12 World Mutations Visuals (Frozen..Celestial)",
    "S15: Deterministic World-Resource Crafting (12 Recipes)",
    "S16: Social Clans & Roblox TextService Name/Tag Filtering",
    "S17: 12-Language Switch & Arabic (ar) RTL Layout Check",
    "S18: Accessibility (Colorblind symbols, ReducedMotion, UI Scale)",
    "S19: Dynamic Weather Cycle & Adaptive Mobile GFX Tier",
    "S20: Multi-Place Teleport Guard (PlaceId==0 message, GUID reserved)"
)

if ($ListOnly) {
    Write-Host "`nMandatory Studio QA Cases ($($Cases.Count) total):" -ForegroundColor Yellow
    $Cases | ForEach-Object { Write-Host "  [ ] $_" }
    Write-Host "`nFull instructions: $Playbook"
    exit 0
}

if ($OpenStudio) {
    Write-Host "Opening $PlaceFile in Roblox Studio..." -ForegroundColor Green
    Start-Process -FilePath $PlaceFile
}

$ReportDir = Join-Path $Root "reports"
New-Item -ItemType Directory -Force -Path $ReportDir | Out-Null
$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ReportPath = Join-Path $ReportDir "studio-qa-$Stamp.md"

$Lines = @(
    "# Real Roblox Studio QA Report — $Stamp",
    "",
    "- **Build:** v2.0.0-rc1",
    "- **Place:** ``$PlaceFile``",
    "- **Verification Class:** Real Roblox Studio Test",
    "",
    "| Case | Status | Notes |",
    "|---|---|---|"
)

$PassCount = 0; $FailCount = 0; $SkipCount = 0
foreach ($c in $Cases) {
    Write-Host "`n$c" -ForegroundColor White
    $ans = (Read-Host "  Result [P=Pass / F=Fail / S=Skip / Q=Quit]").Trim().ToUpper()
    if ($ans -eq "Q") { break }
    $status = switch ($ans) {
        "P" { $PassCount++; "PASS" }
        "F" { $FailCount++; "FAIL" }
        default { $SkipCount++; "OPEN" }
    }
    $note = Read-Host "  Optional note (Enter to skip)"
    $safeNote = ($note -replace "\|", "/")
    $Lines += "| $c | **$status** | $safeNote |"
}

$Lines += ""
$Lines += "**Summary:** $PassCount PASS | $FailCount FAIL | $SkipCount OPEN"
$Lines | Set-Content -Path $ReportPath -Encoding UTF8

Write-Host "`nSaved Studio QA report -> $ReportPath" -ForegroundColor Green
Write-Host "Summary: $PassCount PASS | $FailCount FAIL | $SkipCount OPEN" -ForegroundColor Cyan
if ($FailCount -gt 0) { exit 2 }
