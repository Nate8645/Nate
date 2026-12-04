<#
.SYNOPSIS
    STEAL & SURVIVE 2027 (v2.0.0-rc1) — Local Timestamped Project & Config Backup.
.DESCRIPTION
    Creates a clean, verified ZIP backup outside the tracked Git release folder
    (under backups\ which is ignored/local) plus SHA-256 checksum & git bundle.
    Never modifies Git history or pushes force-updates.
#>
[CmdletBinding()]
param(
    [string]$OutputDir = ""
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    $OutputDir = Join-Path $Root "backups"
}
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ZipOut = Join-Path $OutputDir "SS27-Backup-$Stamp.zip"
$BundleOut = Join-Path $OutputDir "SS27-Git-$Stamp.bundle"

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 (v2.0.0-rc1) — Safe Project Backup" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

$Include = @("src", "tests", "scripts", "docs", "assets", "default.project.json", "rokit.toml", "stylua.toml", "selene.toml", "wally.toml")
$Existing = @($Include | ForEach-Object { Join-Path $Root $_ } | Where-Object { Test-Path $_ })
$MdFiles = @(Get-ChildItem -Path $Root -Filter "*.md" | Select-Object -ExpandProperty FullName)
$PsFiles = @(Get-ChildItem -Path $Root -Filter "*.ps1" | Select-Object -ExpandProperty FullName)

Compress-Archive -Path ($Existing + $MdFiles + $PsFiles) -DestinationPath $ZipOut -CompressionLevel Optimal -Force
$Hash = (Get-FileHash $ZipOut -Algorithm SHA256).Hash.ToLower()
"$Hash  $(Split-Path -Leaf $ZipOut)" | Set-Content -Path "$ZipOut.sha256" -Encoding ASCII
$MB = [math]::Round((Get-Item $ZipOut).Length / 1MB, 2)
Write-Host "[OK]   ZIP Backup: $ZipOut ($MB MB)" -ForegroundColor Green
Write-Host "[OK]   SHA-256:    $Hash" -ForegroundColor Green

if (Get-Command git -ErrorAction SilentlyContinue) {
    Push-Location $Root
    try {
        git bundle create $BundleOut HEAD 2>&1 | Out-Null
        Write-Host "[OK]   Git bundle: $BundleOut" -ForegroundColor Green
    } finally {
        Pop-Location
    }
}

Write-Host "`nBackup complete! Store copies off-machine before major migrations." -ForegroundColor Cyan
