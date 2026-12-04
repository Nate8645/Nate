<#
.SYNOPSIS
    STEAL & SURVIVE 2027 — Connect Roblox Studio (Rojo Live-Sync + Official Studio MCP).
.DESCRIPTION
    1) Verifies the official built-in Roblox Studio MCP Server (%LOCALAPPDATA%\Roblox\mcp.bat).
       Supports Roblox Studio's Nov 2026+ MCP update (open_cloud_invoke without manual API keys!).
    2) Optionally writes local .mcp.json (gitignored, never commits personal paths or secrets).
    3) Starts `rojo serve default.project.json` on port 34872 for instant code sync in Studio.
#>
[CmdletBinding()]
param(
    [int]$Port = 34872,
    [switch]$ConfigureMcpOnly,
    [switch]$NoRojoServe
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

$rokitBinDir = Join-Path $env:USERPROFILE ".rokit\bin"
if ((Test-Path $rokitBinDir) -and ($env:PATH -notlike "*$rokitBinDir*")) {
    $env:PATH = "$rokitBinDir;$env:PATH"
}

Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 — Studio MCP & Rojo Live-Sync Bridge     " -ForegroundColor White
Write-Host "================================================================" -ForegroundColor Cyan

# 1. Inspect official built-in Roblox Studio MCP Server
$mcpBat = Join-Path $env:LOCALAPPDATA "Roblox\mcp.bat"
$mcpConfigPath = Join-Path $Root ".mcp.json"

Write-Host "[1/2] Official Roblox Studio MCP Server Check:" -ForegroundColor White
if (Test-Path $mcpBat) {
    Write-Host "  [OK] Found official MCP bridge: $mcpBat" -ForegroundColor Green
    Write-Host "       Features: Studio scene inspection, Luau execution, open_cloud_invoke (no API key needed)." -ForegroundColor DarkGray
} else {
    Write-Host "  [WARN] $mcpBat not found yet." -ForegroundColor Yellow
    Write-Host "         Install/update Roblox Studio (2026+) and enable Assistant -> MCP Server in Studio settings." -ForegroundColor DarkGray
    Write-Host "         Docs: https://create.roblox.com/docs/studio/mcp" -ForegroundColor DarkGray
}

# Generate clean local .mcp.json if missing (keep existing user file intact!)
if (-not (Test-Path $mcpConfigPath)) {
    $mcpJson = @{
        mcpServers = @{
            "Roblox_Studio" = @{
                command = "cmd.exe"
                args    = @("/c", "%LOCALAPPDATA%\Roblox\mcp.bat")
            }
        }
    } | ConvertTo-Json -Depth 4
    Set-Content -Path $mcpConfigPath -Value $mcpJson -Encoding UTF8
    Write-Host "  [OK] Created local .mcp.json (no secrets, uses %LOCALAPPDATA%\Roblox\mcp.bat)." -ForegroundColor Green
} else {
    Write-Host "  [SKIP] .mcp.json already exists — kept untouched." -ForegroundColor Green
}

Write-Host ""
Write-Host "  Claude / IDE MCP Quick Note:" -ForegroundColor Cyan
Write-Host "   - Open Roblox Studio FIRST with releases\StealAndSurvive2027.rbxlx." -ForegroundColor Gray
Write-Host "   - In Studio: File -> Beta Features / Assistant Settings -> Enable MCP Server." -ForegroundColor Gray
Write-Host "   - Keep Studio open while your local MCP client (Claude Code / Cursor / VS Code) connects." -ForegroundColor Gray

if ($ConfigureMcpOnly -or $NoRojoServe) {
    Write-Host ""
    Write-Host "MCP configuration check complete." -ForegroundColor Green
    return
}

# 2. Launch Rojo live-sync server
Write-Host ""
Write-Host "[2/2] Starting Rojo Live-Sync Server (port $Port)..." -ForegroundColor White
if (-not (Get-Command rojo -ErrorAction SilentlyContinue)) {
    Write-Host "  [INFO] Rojo CLI is not installed yet." -ForegroundColor Yellow
    Write-Host "         Run .\INSTALL-TOOLS.ps1 to install Rojo, OR simply double-click:" -ForegroundColor Gray
    Write-Host "         releases\StealAndSurvive2027.rbxlx" -ForegroundColor Green
    return
}

Write-Host "  In Roblox Studio: Plugins -> Rojo -> Connect -> localhost:$Port" -ForegroundColor Green
Write-Host "  Press Ctrl+C in this window to stop Rojo live-sync cleanly." -ForegroundColor DarkGray
Write-Host ""
rojo serve default.project.json --port $Port
