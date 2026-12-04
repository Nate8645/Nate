<#
.SYNOPSIS
    STEAL & SURVIVE 2027 — Local Verification & Test Runner (Windows).
.DESCRIPTION
    Runs every available local verification gate on Windows:
      1) StyLua formatting check (if installed)
      2) Selene static linter (if installed)
      3) Static security & anti-pattern audit (Python)
      4) Luau bytecode compile & 55-test VM suite (if luau/luau-compile installed)
      5) Lune smoke check (if lune installed)
    Clearly separates local automated tests from the 12 manual Roblox Studio playtests (S1-S12).
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Continue"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

$rokitBinDir = Join-Path $env:USERPROFILE ".rokit\bin"
if ((Test-Path $rokitBinDir) -and ($env:PATH -notlike "*$rokitBinDir*")) {
    $env:PATH = "$rokitBinDir;$env:PATH"
}

$failed = 0
$passed = 0
$skipped = 0

function Run-Gate {
    param([string]$Name, [scriptblock]$Block)
    Write-Host "----------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host "  GATE: $Name" -ForegroundColor Cyan
    try {
        $global:LASTEXITCODE = 0
        & $Block
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  [PASS] $Name" -ForegroundColor Green
            $script:passed++
        } else {
            Write-Host "  [FAIL] $Name (exit code $LASTEXITCODE)" -ForegroundColor Red
            $script:failed++
        }
    } catch {
        Write-Host "  [FAIL] $Name : $_" -ForegroundColor Red
        $script:failed++
    }
}

Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 — Local Automated Test Suite (Windows)   " -ForegroundColor White
Write-Host "================================================================" -ForegroundColor Cyan

# 1. StyLua
if (Get-Command stylua -ErrorAction SilentlyContinue) {
    Run-Gate "StyLua Formatting Check" {
        stylua --check src/ tests/ --glob "!src/server/Vendor/**" --glob "!src/shared/Vendor/**"
    }
} else {
    Write-Host "  [SKIP] StyLua not installed." -ForegroundColor DarkYellow
    $skipped++
}

# 2. Selene
if (Get-Command selene -ErrorAction SilentlyContinue) {
    Run-Gate "Selene Luau Linter" {
        selene src/
    }
} else {
    Write-Host "  [SKIP] Selene not installed." -ForegroundColor DarkYellow
    $skipped++
}

# 3. Python Static Security Audit
$pyCmd = if (Get-Command python -ErrorAction SilentlyContinue) { "python" }
         elseif (Get-Command python3 -ErrorAction SilentlyContinue) { "python3" }
         else { $null }

if ($pyCmd) {
    Run-Gate "Static Security & Anti-Pattern Audit" {
        & $pyCmd "scripts/static-security-audit.py"
    }
} else {
    Write-Host "  [SKIP] Python 3 not installed (required for security audit & test runner)." -ForegroundColor DarkYellow
    $skipped++
}

# 4. Luau VM 55-test suite (requires luau CLI)
if ($pyCmd -and (Get-Command luau -ErrorAction SilentlyContinue)) {
    Run-Gate "Luau VM Unit & Integration Suite (55 Tests)" {
        & $pyCmd "scripts/run-luau-tests.py"
    }
} else {
    Write-Host "  [SKIP] 'luau' CLI binary not in PATH (optional on Windows; see docs/STUDIO_QA_PLAYBOOK.md)." -ForegroundColor DarkYellow
    $skipped++
}

# 5. Lune smoke check
if (Get-Command lune -ErrorAction SilentlyContinue) {
    Run-Gate "Lune Runtime Check" {
        lune run tests/lune_check.luau
    }
} else {
    Write-Host "  [SKIP] Lune not installed." -ForegroundColor DarkYellow
    $skipped++
}

Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ("  LOCAL SUMMARY: {0} PASSED, {1} FAILED, {2} SKIPPED" -f $passed, $failed, $skipped) -ForegroundColor White
Write-Host "  NOTE: Local tests do NOT replace Roblox Studio playtests!" -ForegroundColor Yellow
Write-Host "        Run S1-S12 from docs\STUDIO_QA_PLAYBOOK.md before publishing." -ForegroundColor Yellow
Write-Host "================================================================" -ForegroundColor Cyan

if ($failed -gt 0) { exit 1 }
exit 0
