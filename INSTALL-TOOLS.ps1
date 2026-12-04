<#
.SYNOPSIS
    STEAL & SURVIVE 2027 — Idempotent Windows Toolchain Installer.
.DESCRIPTION
    Checks every required tool FIRST and SKIPS anything already installed.
    Never reinstalls existing programs. Uses official sources only (winget & rokit.toml).
    Supports -CheckOnly (dry-run audit without modifying your machine).
#>
[CmdletBinding()]
param(
    [switch]$CheckOnly,
    [switch]$SkipPython,
    [switch]$SkipRokitTools
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 — Safe Toolchain Installer (Skip-Exists) " -ForegroundColor White
Write-Host "================================================================" -ForegroundColor Cyan
if ($CheckOnly) {
    Write-Host "  MODE: CHECK-ONLY (No changes will be made)" -ForegroundColor Yellow
}
Write-Host ""

function Test-Tool {
    param([string]$Command, [string]$Label, [string]$VersionArg = "--version")
    $cmd = Get-Command $Command -ErrorAction SilentlyContinue
    if ($cmd) {
        $ver = ""
        try {
            $ver = (& $Command $VersionArg 2>&1 | Select-Object -First 1) -as [string]
        } catch {
            $ver = "installed"
        }
        Write-Host ("  [SKIP - ALREADY INSTALLED] {0,-14} : {1}" -f $Label, $ver.Trim()) -ForegroundColor Green
        return $true
    }
    Write-Host ("  [MISSING]                  {0,-14} : not found in PATH" -f $Label) -ForegroundColor Yellow
    return $false
}

function Install-ViaWinget {
    param([string]$PackageId, [string]$Label)
    if ($CheckOnly) {
        Write-Host "    -> Would run: winget install --id $PackageId --exact --source winget" -ForegroundColor DarkCyan
        return
    }
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Host "    -> winget not found. Please install $Label manually from its official website." -ForegroundColor Red
        return
    }
    Write-Host "    -> Installing $Label via official winget ($PackageId)..." -ForegroundColor Cyan
    winget install --id $PackageId --exact --source winget --accept-package-agreements --accept-source-agreements
}

# 1. Core system prerequisites (NEVER reinstall if already present)
Write-Host "[1/4] Checking core system tools..." -ForegroundColor White
if (-not (Test-Tool "git" "Git")) {
    Install-ViaWinget "Git.Git" "Git"
}
if (-not $SkipPython) {
    $hasPy = Test-Tool "python" "Python 3"
    if (-not $hasPy) {
        $hasPy3 = Test-Tool "py" "Python Launcher" "-3 --version"
        if (-not $hasPy3) {
            Install-ViaWinget "Python.Python.3.12" "Python 3.12"
        }
    }
}

# 2. Check Roblox Studio (informational — download from create.roblox.com if missing)
Write-Host ""
Write-Host "[2/4] Checking Roblox Studio & Built-in MCP Server..." -ForegroundColor White
$studioExe = Get-ChildItem "$env:LOCALAPPDATA\Roblox\Versions" -Filter "RobloxStudioBeta.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if ($studioExe) {
    Write-Host "  [SKIP - ALREADY INSTALLED] Roblox Studio  : $($studioExe.FullName)" -ForegroundColor Green
} else {
    Write-Host "  [MISSING]                  Roblox Studio  : Install free from https://create.roblox.com/docs/studio/setup" -ForegroundColor Yellow
}
$mcpBat = Join-Path $env:LOCALAPPDATA "Roblox\mcp.bat"
if (Test-Path $mcpBat) {
    Write-Host "  [OK]                       Studio MCP     : $mcpBat" -ForegroundColor Green
} else {
    Write-Host "  [INFO]                     Studio MCP     : Not found yet (appears after installing/updating Roblox Studio 2026+)" -ForegroundColor DarkYellow
}

# 3. Check Rokit (official Roblox toolchain manager pinned in rokit.toml)
Write-Host ""
Write-Host "[3/4] Checking Rokit toolchain manager..." -ForegroundColor White
$rokitBinDir = Join-Path $env:USERPROFILE ".rokit\bin"
if ((Test-Path $rokitBinDir) -and ($env:PATH -notlike "*$rokitBinDir*")) {
    $env:PATH = "$rokitBinDir;$env:PATH"
}
$hasRokit = Test-Tool "rokit" "Rokit"
if (-not $hasRokit) {
    if ($CheckOnly) {
        Write-Host "    -> Would install Rokit via winget (or GitHub release from rojo-rbx/rokit)" -ForegroundColor DarkCyan
    } else {
        Write-Host "    -> Please install Rokit safely from https://github.com/rojo-rbx/rokit/releases (we do not execute unverified remote scripts automatically)." -ForegroundColor Yellow
        Write-Host "       Alternative if you have Rust/Cargo: cargo install rokit" -ForegroundColor DarkGray
    }
}

# 4. Sync pinned Roblox CLI tools from rokit.toml (skips already-installed versions!)
Write-Host ""
Write-Host "[4/4] Checking pinned Roblox dev tools (from rokit.toml)..." -ForegroundColor White
$pinned = @(
    @{ Cmd = "rojo";     Label = "Rojo" },
    @{ Cmd = "stylua";   Label = "StyLua" },
    @{ Cmd = "selene";   Label = "Selene" },
    @{ Cmd = "lune";     Label = "Lune" },
    @{ Cmd = "luau-lsp"; Label = "Luau-LSP" },
    @{ Cmd = "wally";    Label = "Wally" }
)
$missingPinned = @()
foreach ($t in $pinned) {
    if (-not (Test-Tool $t.Cmd $t.Label)) {
        $missingPinned += $t.Label
    }
}

if ($missingPinned.Count -eq 0) {
    Write-Host ""
    Write-Host "  ALL pinned Roblox tools are already installed! Nothing to reinstall." -ForegroundColor Green
} elseif (-not $SkipRokitTools -and (Get-Command rokit -ErrorAction SilentlyContinue)) {
    if ($CheckOnly) {
        Write-Host "    -> Would run: rokit install (missing: $($missingPinned -join ', '))" -ForegroundColor DarkCyan
    } else {
        Write-Host "    -> Running 'rokit install' ONLY for missing tools: $($missingPinned -join ', ')..." -ForegroundColor Cyan
        rokit install
    }
}

# Verify PATH tip for PowerShell profiles
Write-Host ""
Write-Host "Done! Recommended next step: run .\START-ROBLOX.ps1 or .\CONNECT-STUDIO.ps1" -ForegroundColor Cyan
Write-Host "Note: Free Studio plugins (Arc VFX, F3X, GapFill, AutoScale Lite) are optional — see TOOL_REGISTRY.md." -ForegroundColor DarkGray
