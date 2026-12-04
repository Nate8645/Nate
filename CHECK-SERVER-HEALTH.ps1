<#
.SYNOPSIS
    STEAL & SURVIVE 2027 (v2.0.0-rc1) — Local Server Config & Resilience Health Check.
.DESCRIPTION
    Audits project configuration (`default.project.json`, security settings, StreamingEnabled,
    deprecated Teleport APIs, admin exposure, Git sync status, and optional Roblox status URL note).
    Zero cost, never sends credentials or makes unauthorized load calls.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 — Architecture & Health Inspector" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

$Issues = 0
$Proj = Get-Content (Join-Path $Root "default.project.json") -Raw | ConvertFrom-Json

function Assert-Check([bool]$Ok, [string]$Label) {
    if ($Ok) { Write-Host "[OK]   $Label" -ForegroundColor Green }
    else     { Write-Host "[WARN] $Label" -ForegroundColor Yellow; $script:Issues++ }
}

$RawProj = Get-Content (Join-Path $Root "default.project.json") -Raw
Assert-Check ($RawProj -match '"StreamingEnabled"\s*:\s*true') "Workspace.StreamingEnabled = true"
Assert-Check ($RawProj -match '"LoadStringEnabled"\s*:\s*false') "ServerScriptService.LoadStringEnabled = false (no RCE)"
Assert-Check ($RawProj -match '"HttpEnabled"\s*:\s*false') "HttpService.HttpEnabled = false (least privilege)"

# Scan src/ for deprecated Teleport ReserveServer APIs or dangerous dynamic calls
$LuauFiles = Get-ChildItem -Path (Join-Path $Root "src") -Filter "*.luau" -Recurse | Where-Object { $_.FullName -notmatch "\\Vendor\\" }
$DeprecatedHits = @()
foreach ($f in $LuauFiles) {
    $txt = Get-Content $f.FullName -Raw
    if ($txt -match ":\s*ReserveServer(Async)?\s*\(") { $DeprecatedHits += $f.Name }
    if ($txt -match "\bgetfenv\s*\(" -or $txt -match "\bsetfenv\s*\(" -or $txt -match "\bloadstring\s*\(") { $DeprecatedHits += "$($f.Name)(dynamic)" }
}
Assert-Check ($DeprecatedHits.Count -eq 0) "Zero deprecated ReserveServer*() or loadstring/getfenv calls across $($LuauFiles.Count) first-party scripts"

# Verify core resilience & distributed services exist
$RequiredServices = @(
    "AuditLogService.luau",
    "CrossServerService.luau",
    "MatchmakingService.luau",
    "LiveOpsService.luau",
    "CraftingService.luau",
    "ClanService.luau",
    "DataService.luau",
    "SecurityService.luau",
    "MonetizationService.luau"
)
foreach ($s in $RequiredServices) {
    $p = Join-Path $Root "src\server\Services\$s"
    Assert-Check (Test-Path $p) "Core service present: $s"
}

if (Get-Command git -ErrorAction SilentlyContinue) {
    Push-Location $Root
    try {
        $branch = git rev-parse --abbrev-ref HEAD
        $commit = git rev-parse --short HEAD
        $dirty = @(git status --porcelain).Count
        Write-Host "[INFO] Git branch=$branch HEAD=$commit uncommitted_files=$dirty" -ForegroundColor Cyan
    } finally {
        Pop-Location
    }
}

Write-Host "`nHealth check complete: $Issues warning(s)." -ForegroundColor Cyan
Write-Host "For live Roblox platform outages, check official: https://status.roblox.com" -ForegroundColor DarkGray
if ($Issues -gt 0) { exit 1 }
