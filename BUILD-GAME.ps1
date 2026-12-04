<#
.SYNOPSIS
    STEAL & SURVIVE 2027 — Build Roblox Place (.rbxlx / .rbxl) & SourceKit.zip.
.DESCRIPTION
    Builds releases\StealAndSurvive2027.rbxlx and releases\StealAndSurvive2027-SourceKit.zip
    using scripts\build-rbxlx.py (zero-dependency Python XML builder), and also builds
    releases\StealAndSurvive2027.rbxl when Rojo is installed. Prints SHA-256 hashes.
#>
[CmdletBinding()]
param(
    [switch]$OpenAfterBuild
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

$rokitBinDir = Join-Path $env:USERPROFILE ".rokit\bin"
if ((Test-Path $rokitBinDir) -and ($env:PATH -notlike "*$rokitBinDir*")) {
    $env:PATH = "$rokitBinDir;$env:PATH"
}

Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 — Building Roblox Place Artifacts        " -ForegroundColor White
Write-Host "================================================================" -ForegroundColor Cyan

# 1. Build XML place (.rbxlx) + portable SourceKit.zip via Python
$pyCmd = if (Get-Command python -ErrorAction SilentlyContinue) { "python" }
         elseif (Get-Command python3 -ErrorAction SilentlyContinue) { "python3" }
         else { $null }

if ($pyCmd) {
    Write-Host "[1/2] Building .rbxlx & SourceKit.zip via scripts/build-rbxlx.py..." -ForegroundColor Cyan
    & $pyCmd "scripts/build-rbxlx.py"
    if ($LASTEXITCODE -ne 0) { throw "build-rbxlx.py failed with exit code $LASTEXITCODE" }
} else {
    Write-Host "[1/2] WARN: Python 3 not found — skipping build-rbxlx.py (run .\INSTALL-TOOLS.ps1)." -ForegroundColor Yellow
}

# 2. Build binary place (.rbxl) via Rojo if installed
if (Get-Command rojo -ErrorAction SilentlyContinue) {
    Write-Host "[2/2] Building binary place via Rojo (default.project.json)..." -ForegroundColor Cyan
    rojo build default.project.json --output "releases\StealAndSurvive2027.rbxl"
    if ($LASTEXITCODE -ne 0) { throw "rojo build failed with exit code $LASTEXITCODE" }
    Write-Host "  PASS: Built releases\StealAndSurvive2027.rbxl" -ForegroundColor Green
} else {
    Write-Host "[2/2] INFO: Rojo not installed — .rbxlx is already directly openable in Roblox Studio!" -ForegroundColor DarkYellow
}

# 3. Print verified sizes & SHA-256 hashes
Write-Host ""
Write-Host "Build Artifacts & SHA-256 Checksums:" -ForegroundColor White
foreach ($rel in @("releases\StealAndSurvive2027.rbxlx", "releases\StealAndSurvive2027.rbxl", "releases\StealAndSurvive2027-SourceKit.zip")) {
    $full = Join-Path $Root $rel
    if (Test-Path $full) {
        $item = Get-Item $full
        $hash = (Get-FileHash -Path $full -Algorithm SHA256).Hash.ToLowerInvariant()
        Write-Host ("  - {0,-44} {1,10:N0} B  sha256:{2}" -f $rel, $item.Length, $hash) -ForegroundColor Green
    }
}

if ($OpenAfterBuild) {
    $target = Join-Path $Root "releases\StealAndSurvive2027.rbxlx"
    if (Test-Path $target) {
        Write-Host ""
        Write-Host "Launching Roblox Studio..." -ForegroundColor Cyan
        Start-Process $target
    }
}
