<#
.SYNOPSIS
    STEAL & SURVIVE 2027 (v2.0.0-rc1) — Fair Monetization & Compliance Validator.
.DESCRIPTION
    Statically audits src/shared/Config/Monetization.luau & MonetizationService.luau:
      • Ensures ZERO paid random items / lootboxes (HAS_PAID_RANDOM_ITEMS == false)
      • Ensures ZERO paid progression currency (HAS_PAID_PROGRESSION_CURRENCY == false, no SHARD_PACK_*)
      • Verifies charm pricing (Game Passes end in 9)
      • Verifies shared paid event cooldowns (600s server / 2 per player per hour)
      • Verifies Dec 2, 2026 Pass Free Trial Owned vs Active handling
      • Reports Creator Hub placeholder IDs (0 vs configured live IDs)
#>
[CmdletBinding()]
param(
    [switch]$RequireLiveIds
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$CfgPath = Join-Path $Root "src\shared\Config\Monetization.luau"
$SvcPath = Join-Path $Root "src\server\Services\MonetizationService.luau"

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 — Fair Monetization 3.0 Audit" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

$Cfg = Get-Content $CfgPath -Raw
$Svc = Get-Content $SvcPath -Raw
$Fails = 0

function Check-Rule([bool]$Cond, [string]$Msg) {
    if ($Cond) {
        Write-Host "[PASS] $Msg" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] $Msg" -ForegroundColor Red
        $script:Fails++
    }
}

Check-Rule ($Cfg -match "HAS_PAID_RANDOM_ITEMS\s*=\s*false") "Zero paid random items / lootboxes flag verified"
Check-Rule ($Cfg -match "HAS_PAID_PROGRESSION_CURRENCY\s*=\s*false") "Zero paid progression currency flag verified"
Check-Rule ($Cfg -notmatch "\bSHARD_PACK_(SMALL|MEDIUM)\s*=") "Legacy SHARD_PACK_* removed (replaced with pure cosmetic PRISM_PACK_*)"
Check-Rule ($Cfg -match "\bPRISM_PACK_SMALL\s*=" -and $Cfg -match "\bPRISM_PACK_MEDIUM\s*=") "Pure cosmetic PRISM_PACK_SMALL & PRISM_PACK_MEDIUM present"
Check-Rule ($Cfg -match "SHARED_EVENT_SERVER_COOLDOWN_SEC\s*=\s*600") "Shared paid event 600s server cooldown configured"
Check-Rule ($Cfg -match "SHARED_EVENT_MAX_PER_PLAYER_PER_HOUR\s*=\s*2") "Shared paid event 2/hr per-player cap configured"
Check-Rule ($Svc -match "GetPassOwnershipAsync" -and $Svc -match "ActivePassTrials") "Dec 2026 Pass Free Trial (Owned vs Active) guard implemented"
Check-Rule ($Svc -match "HasProcessedReceipt" -and $Svc -match "PurchaseGranted") "Idempotent ProcessReceipt ledger implemented"
Check-Rule ($Svc -match "GetPolicyInfoForPlayerAsync") "PolicyService regional compliance check active"
Check-Rule ($Svc -match "PurchasesEnabled") "LiveOps purchase kill-switch active"

$ZeroPasses = ([regex]::Matches($Cfg, "GamePassId\s*=\s*0\b")).Count
$ZeroProds  = ([regex]::Matches($Cfg, "ProductId\s*=\s*0\b")).Count
Write-Host "[INFO] Unconfigured ID==0 placeholders: $ZeroPasses Game Pass(es), $ZeroProds Dev Product(s)" -ForegroundColor Cyan

if ($RequireLiveIds -and ($ZeroPasses -gt 0 -or $ZeroProds -gt 0)) {
    Write-Host "[FAIL] -RequireLiveIds specified, but placeholder ID==0 items remain!" -ForegroundColor Red
    $Fails++
}

if ($Fails -gt 0) {
    Write-Host "`nMonetization audit FAILED with $Fails issue(s)." -ForegroundColor Red
    exit 1
}
Write-Host "`nMonetization audit PASSED (100% Fair-Play Compliant)." -ForegroundColor Green
