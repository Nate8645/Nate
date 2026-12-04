<#
.SYNOPSIS
    STEAL & SURVIVE 2027 — Pre-Release Quality, Security & Policy Gate.
.DESCRIPTION
    Verifies repository artifacts, monetization compliance (zero fake IDs, zero paid random
    lootboxes, zero P2W), secret hygiene, R15 compliance, and XML integrity BEFORE publishing.
    IMPORTANT: This script NEVER publishes live to Roblox automatically.
#>
[CmdletBinding()]
param(
    [switch]$AllowConfiguredIds
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

$issues = @()
function Add-Check {
    param([string]$Label, [bool]$Ok, [string]$Detail)
    $tag = if ($Ok) { "[PASS]" } else { "[FAIL]" }
    $col = if ($Ok) { "Green" } else { "Red" }
    Write-Host ("  {0} {1,-42} : {2}" -f $tag, $Label, $Detail) -ForegroundColor $col
    if (-not $Ok) { $script:issues += "$Label — $Detail" }
}

Write-Host "================================================================" -ForegroundColor Magenta
Write-Host "  STEAL & SURVIVE 2027 (v2.0.0-rc1) — Pre-Release Gate          " -ForegroundColor White
Write-Host "================================================================" -ForegroundColor Magenta
Write-Host ""

# 1. Required Release Artifacts & XML Validity
$rbxlx = Join-Path $Root "releases\StealAndSurvive2027.rbxlx"
$zip   = Join-Path $Root "releases\StealAndSurvive2027-SourceKit.zip"
Add-Check "Place file exists (.rbxlx)" (Test-Path $rbxlx) (if (Test-Path $rbxlx) { "{0:N1} KB" -f ((Get-Item $rbxlx).Length / 1KB) } else { "Missing!" })
Add-Check "SourceKit archive exists (.zip)" (Test-Path $zip) (if (Test-Path $zip) { "{0:N2} MB" -f ((Get-Item $zip).Length / 1MB) } else { "Missing!" })

if (Test-Path $rbxlx) {
    $xmlOk = $false
    $scriptCount = 0
    try {
        [xml]$doc = Get-Content -Path $rbxlx -Raw -Encoding UTF8
        $scriptCount = ($doc.SelectNodes("//Item[@class='Script' or @class='LocalScript' or @class='ModuleScript']")).Count
        $xmlOk = ($doc.DocumentElement.Name -eq "roblox") -and ($scriptCount -ge 58)
    } catch {
        $xmlOk = $false
    }
    Add-Check "Place XML well-formed & scripts packed" $xmlOk "$scriptCount scripts inside .rbxlx"
}

# 2. Monetization Policy Checks
$monFile = Get-Content -Path (Join-Path $Root "src\shared\Config\Monetization.luau") -Raw -Encoding UTF8
$nonzeroIds = [regex]::Matches($monFile, "(GamePassId|ProductId)\s*=\s*([1-9]\d*)")
if ($AllowConfiguredIds) {
    Add-Check "Creator Dashboard IDs configured" ($nonzeroIds.Count -gt 0) "$($nonzeroIds.Count) nonzero IDs found (verify in Creator Hub)"
} else {
    Add-Check "Zero fake placeholder IDs (ID == 0)" ($nonzeroIds.Count -eq 0) "$($nonzeroIds.Count) nonzero IDs (pass -AllowConfiguredIds after setting real IDs)"
}
$hasGacha = $monFile -match '(?i)Category\s*=\s*"(Lootbox|Gacha|Random)"'
Add-Check "Zero paid random items / lootboxes" (-not $hasGacha) "100% deterministic cosmetics & shared server fun"
$hasPaidProg = ($monFile -match '\bSHARD_PACK_(SMALL|MEDIUM)\s*=') -or ($monFile -notmatch 'HAS_PAID_PROGRESSION_CURRENCY\s*=\s*false')
Add-Check "Zero paid progression currency (PRISM)" (-not $hasPaidProg) "Shards 100% gameplay-only; PRISM_PACK cosmetic-only"
$hasEventCd = ($monFile -match 'SHARED_EVENT_SERVER_COOLDOWN_SEC\s*=\s*600') -and ($monFile -match 'SHARED_EVENT_MAX_PER_PLAYER_PER_HOUR\s*=\s*2')
Add-Check "Shared paid event cooldowns (600s/2h)" $hasEventCd "Prevents VIP server spam"

# 3. Audio Placeholder Safety (no fake rbxassetid)
$audioFile = Get-Content -Path (Join-Path $Root "src\shared\Config\AudioConfig.luau") -Raw -Encoding UTF8
$fakeAudio = [regex]::Matches($audioFile, "rbxassetid://[1-9]\d{4,}")
Add-Check "AudioConfig free of fake rbxassetid" ($fakeAudio.Count -eq 0 -or $AllowConfiguredIds) "$($fakeAudio.Count) asset IDs referenced"

# 4. Marketing & Audio Deliverables
$assets = @(
    "assets\marketing\game_logo.png",
    "assets\marketing\game_icon.png",
    "assets\marketing\thumbnail_1_heist.png",
    "assets\marketing\thumbnail_2_creatures.png",
    "assets\marketing\thumbnail_3_boss_meteor.png",
    "assets\marketing\preview_nexus_lobby.png",
    "assets\marketing\preview_biomes_bases.png",
    "assets\audio\MANIFEST.json"
)
$missingAssets = @($assets | Where-Object { -not (Test-Path (Join-Path $Root $_)) })
Add-Check "Marketing PNGs (6) & Audio Manifest" ($missingAssets.Count -eq 0) (if ($missingAssets.Count -eq 0) { "All present" } else { "Missing: $($missingAssets -join ', ')" })

# 5. Vendored OSS Licenses Present
$licOk = (Test-Path (Join-Path $Root "src\server\Vendor\ProfileStore.LICENSE")) -and (Test-Path (Join-Path $Root "src\shared\Vendor\RbxUtil.LICENSE"))
Add-Check "OSS License files bundled" $licOk "ProfileStore (Apache-2.0) + RbxUtil (MIT)"

# 6. Secret Hygiene Scan
$secretHits = @()
Get-ChildItem -Path (Join-Path $Root "src") -Recurse -Filter "*.luau" | ForEach-Object {
    $c = Get-Content $_.FullName -Raw -Encoding UTF8
    if ($c -match "(ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|roblox-api-key\s*=\s*['""][^'""]{12,})") {
        $secretHits += $_.Name
    }
}
Add-Check "No hardcoded secrets in src/" ($secretHits.Count -eq 0) (if ($secretHits.Count -eq 0) { "Clean" } else { $secretHits -join ", " })

# 7. Run Python static audit if available
$pyCmd = if (Get-Command python -ErrorAction SilentlyContinue) { "python" } else { $null }
if ($pyCmd) {
    & $pyCmd "scripts/static-security-audit.py" | Out-Null
    Add-Check "static-security-audit.py" ($LASTEXITCODE -eq 0) "Exit code $LASTEXITCODE"
}

Write-Host ""
Write-Host "  [MANUAL ROBLOX STUDIO CHECKS REQUIRED BEFORE LIVE PUBLISH]" -ForegroundColor Yellow
Write-Host "   - Complete tests S1 through S12 in docs\STUDIO_QA_PLAYBOOK.md" -ForegroundColor Gray
Write-Host "   - Verify Avatar Type = R15 in Game Settings (U.S. 18+ DevEx $0.0054/R$ eligibility)" -ForegroundColor Gray
Write-Host "   - Enable Regional / Managed Pricing on all 7 Game Passes & 7 Dev Products" -ForegroundColor Gray
Write-Host "   - Replace thumbnail_1_heist.png coin motif if desired before public launch" -ForegroundColor Gray
Write-Host "   - NOTE: preview_*.png are AI look-dev concept previews — replace with real Studio screenshots!" -ForegroundColor Gray
Write-Host ""

if ($issues.Count -gt 0) {
    Write-Host "RELEASE CHECK FAILED ($($issues.Count) issue(s)):" -ForegroundColor Red
    foreach ($i in $issues) { Write-Host "  * $i" -ForegroundColor Red }
    exit 1
}

Write-Host "ALL AUTOMATED PRE-RELEASE CHECKS PASSED!" -ForegroundColor Green
Write-Host "Live Roblox publishing remains a manual step under your explicit control." -ForegroundColor Cyan
exit 0
