<#
.SYNOPSIS
    STEAL & SURVIVE 2027 (v2.0.0-rc1) — Safe Git Release Rollback Helper (NO force-push!).
.DESCRIPTION
    Helps you safely inspect release tags (e.g. v1.0.0-rc2, v0.9.0-rc1), export a clean
    previous .rbxlx artifact into releases\rollback\, or preview a safe `git revert`.
    NEVER runs `git push --force` or deletes history!
#>
[CmdletBinding()]
param(
    [string]$TargetTag = "",
    [switch]$ExportPlaceOnly,
    [switch]$ListTags
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 — Safe Release Rollback Helper" -ForegroundColor Cyan
Write-Host "  (Zero-destructive: NEVER force-pushes or rewrites history)" -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Cyan

Push-Location $Root
try {
    $Tags = @(git tag --sort=-creatordate)
    if ($ListTags -or [string]::IsNullOrWhiteSpace($TargetTag)) {
        Write-Host "`nAvailable Release Tags:" -ForegroundColor Yellow
        foreach ($t in $Tags) {
            $sha = git rev-parse --short $t
            Write-Host "  - $t ($sha)"
        }
        Write-Host "`nExamples:" -ForegroundColor Cyan
        Write-Host "  .\ROLLBACK-RELEASE.ps1 -TargetTag v1.0.0-rc2 -ExportPlaceOnly"
        Write-Host "  (Then open the exported .rbxlx in Roblox Studio -> Publish to roll back live place.)"
        Write-Host "`nSee INCIDENT_RESPONSE.md & DISASTER_RECOVERY.md for full runbooks."
        exit 0
    }

    if ($Tags -notcontains $TargetTag) {
        Write-Host "[FAIL] Tag '$TargetTag' not found. Run with -ListTags." -ForegroundColor Red
        exit 1
    }

    $OutDir = Join-Path $Root "backups\rollback-$TargetTag"
    New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
    $OutFile = Join-Path $OutDir "StealAndSurvive2027-$TargetTag.rbxlx"

    $spec = "${TargetTag}:releases/StealAndSurvive2027.rbxlx"
    git show $spec > $OutFile
    $hash = (Get-FileHash $OutFile -Algorithm SHA256).Hash.ToLower()
    $kb = [math]::Round((Get-Item $OutFile).Length / 1KB, 1)

    Write-Host "[OK]   Exported clean place artifact -> $OutFile ($kb KB)" -ForegroundColor Green
    Write-Host "[OK]   SHA-256: $hash" -ForegroundColor Green
    Write-Host "`nNext steps (manual safety approval required):" -ForegroundColor Yellow
    Write-Host "  1. Open $OutFile in Roblox Studio and run smoke check."
    Write-Host "  2. In Roblox Creator Hub -> Version History, restore the matching published version,"
    Write-Host "     OR click File -> Publish to Roblox to replace HEAD safely."
    Write-Host "  3. For live DataStore: NEVER downgrade Schema v3 data — code is forward-compatible!"
    Write-Host "  4. To revert Git without force-push: git revert <bad-commit-sha>"
} finally {
    Pop-Location
}
