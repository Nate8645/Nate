<#
.SYNOPSIS
    One-click Windows Setup Script for STEAL & SURVIVE 2027 (Free-first Roblox Toolchain)
.DESCRIPTION
    Installs Rokit (toolchain manager) and pins the exact verified 2026 releases from rokit.toml:
      - Rojo 7.7.1 (sync + .rbxl/.rbxlx build)
      - Lune 0.11.2 (standalone Luau runtime for .rbxl verification)
      - Selene 0.33.0 (Roblox Luau linter)
      - StyLua 2.6.0 (Luau formatter)
      - luau-lsp 1.70.1 (VS Code strict type checking)
      - Luau 0.748 (official Luau VM & compiler)
      - Wally 0.3.2 & Pesde 0.7.6 (package managers)
    Also optionally installs the Rojo 7.7.1 Studio Plugin and writes .mcp.json for
    Roblox Studio's built-in MCP Server (Nov 2026 spec).
.NOTES
    Run inside PowerShell from the repository root:
        Set-ExecutionPolicy -Scope Process Bypass
        .\scripts\install-windows.ps1
#>

[CmdletBinding()]
param(
    [switch]$SkipPlugin,
    [switch]$ConfigureMcp,
    [switch]$BuildPlace
)

$ErrorActionPreference = "Stop"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 — Windows Toolchain Installer" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Verify prerequisites
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Warning "Git is not installed. Download free from https://git-scm.com/download/win"
}

# 2. Install Rokit if missing (official installer from rojo-rbx/rokit)
$rokitCmd = Get-Command rokit -ErrorAction SilentlyContinue
if (-not $rokitCmd) {
    Write-Host "[1/4] Downloading official Rokit v1.2.0 binary from GitHub Releases..." -ForegroundColor Yellow
    $rokitDir = Join-Path $env:USERPROFILE ".rokit\bin"
    New-Item -ItemType Directory -Force -Path $rokitDir | Out-Null
    $zipPath = Join-Path $env:TEMP "rokit-1.2.0-windows-x86_64.zip"
    $url = "https://github.com/rojo-rbx/rokit/releases/download/v1.2.0/rokit-1.2.0-windows-x86_64.zip"
    Invoke-WebRequest -Uri $url -OutFile $zipPath -UseBasicParsing
    Expand-Archive -Path $zipPath -DestinationPath $rokitDir -Force
    Remove-Item $zipPath -Force
    $env:PATH = "$rokitDir;$env:PATH"
    & "$rokitDir\rokit.exe" self-install
    Write-Host "  Installed Rokit to $rokitDir" -ForegroundColor Green
} else {
    Write-Host "[1/4] Rokit already installed: $(rokit --version)" -ForegroundColor Green
}

# 3. Install pinned toolchain from rokit.toml
Write-Host "[2/4] Installing pinned toolchain from rokit.toml..." -ForegroundColor Yellow
rokit install --no-trust-check
Write-Host "  Verifying installed tools:" -ForegroundColor Cyan
foreach ($tool in @("rojo", "lune", "selene", "stylua", "luau-lsp", "wally")) {
    if (Get-Command $tool -ErrorAction SilentlyContinue) {
        Write-Host ("  OK  {0,-10} -> {1}" -f $tool, (& $tool --version 2>&1 | Select-Object -First 1)) -ForegroundColor Green
    } else {
        Write-Warning "  MISSING $tool — restart PowerShell to reload PATH."
    }
}

# 4. Install Rojo Studio Plugin automatically into %LOCALAPPDATA%\Roblox\Plugins
if (-not $SkipPlugin) {
    Write-Host "[3/4] Installing Rojo 7.7.1 plugin into Roblox Studio..." -ForegroundColor Yellow
    try {
        rojo plugin install
        Write-Host "  Rojo plugin installed! Restart Roblox Studio if it is open." -ForegroundColor Green
    } catch {
        Write-Warning "Could not auto-install Rojo plugin (is Roblox Studio installed?). You can download Rojo.rbxm from https://github.com/rojo-rbx/rojo/releases/tag/v7.7.1"
    }
} else {
    Write-Host "[3/4] Skipped Rojo Studio plugin (-SkipPlugin)." -ForegroundColor DarkGray
}

# 5. Optional: Configure Roblox Studio built-in MCP server (Nov 2026 spec)
if ($ConfigureMcp) {
    Write-Host "[4/4] Writing .mcp.json for Roblox Studio built-in MCP Server..." -ForegroundColor Yellow
    if (Test-Path ".mcp.json.example") {
        Copy-Item ".mcp.json.example" ".mcp.json" -Force
        Write-Host "  Created .mcp.json! Enable in Studio: Assistant -> ... -> Manage MCP Servers -> Enable Studio as MCP server." -ForegroundColor Green
    }
} else {
    Write-Host "[4/4] Tip: Pass -ConfigureMcp to copy .mcp.json.example for Studio MCP." -ForegroundColor DarkGray
}

# 6. Optional: Build binary .rbxl immediately
if ($BuildPlace) {
    Write-Host "[BUILD] Building releases\StealAndSurvive2027.rbxl via Rojo..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Force -Path "releases" | Out-Null
    rojo build default.project.json -o releases\StealAndSurvive2027.rbxl
    rojo build default.project.json -o releases\StealAndSurvive2027.rbxlx
    Write-Host "  Built releases\StealAndSurvive2027.rbxl successfully!" -ForegroundColor Green
}

Write-Host ""
Write-Host "NEXT STEPS:" -ForegroundColor Cyan
Write-Host "  Option A (Instant): Double-click releases\StealAndSurvive2027.rbxlx in Roblox Studio and press F5!"
Write-Host "  Option B (Live Sync): Run 'rojo serve' here, open Studio -> Plugins -> Rojo -> Connect!"
