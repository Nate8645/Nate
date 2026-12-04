<#
.SYNOPSIS
    STEAL & SURVIVE 2027 (v2.0.0-rc1) — Local Luau VM Benchmark & Scale/Economy Simulator.
.DESCRIPTION
    Runs:
      1. Official Luau VM tests + tick/soak benchmarks (scripts/run-luau-tests.py)
      2. Deterministic 30/90/365-day economy simulation (scripts/simulate-economy.py)
      3. Official 2026 Roblox quota scaling model 100 -> 5M CCU (scripts/simulate-scale.py)
    Clearly labels outputs as LOCAL SIMULATIONS (not live Roblox production telemetry).
#>
[CmdletBinding()]
param(
    [switch]$Json
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 — Local Benchmark & Simulations" -ForegroundColor Cyan
Write-Host "  (NOTE: Local VM & math models — NOT live production data!)" -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Cyan

$Py = if (Get-Command python -ErrorAction SilentlyContinue) { "python" } elseif (Get-Command python3 -ErrorAction SilentlyContinue) { "python3" } else { $null }
if (-not $Py) {
    Write-Host "[FAIL] Python 3 is required. Install from https://python.org (free)." -ForegroundColor Red
    exit 1
}

Push-Location $Root
try {
    Write-Host "`n[1/3] Running 30/90/365-Day Economy Simulation..." -ForegroundColor Cyan
    if ($Json) { & $Py scripts/simulate-economy.py --json } else { & $Py scripts/simulate-economy.py }
    if ($LASTEXITCODE -ne 0) { throw "Economy zero-P2W invariant FAILED!" }

    Write-Host "`n[2/3] Running 100 -> 5,000,000 CCU Capacity Model..." -ForegroundColor Cyan
    if ($Json) { & $Py scripts/simulate-scale.py --json } else { & $Py scripts/simulate-scale.py }
    if ($LASTEXITCODE -ne 0) { throw "Scale model failed!" }

    Write-Host "`n[3/3] Running Luau VM Test & Soak Benchmarks..." -ForegroundColor Cyan
    if (Get-Command luau -ErrorAction SilentlyContinue) {
        & $Py scripts/run-luau-tests.py
        if ($LASTEXITCODE -ne 0) { throw "Luau VM suite failed!" }
    } else {
        Write-Warning "luau CLI not found in PATH — run .\INSTALL-TOOLS.ps1 or test inside Roblox Studio."
    }
} finally {
    Pop-Location
}

Write-Host "`nBenchmarks completed successfully." -ForegroundColor Green
