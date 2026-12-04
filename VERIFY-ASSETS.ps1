<#
.SYNOPSIS
    STEAL & SURVIVE 2027 (v2.0.0-rc1) — Asset Integrity, Budget & Manifest Verifier.
.DESCRIPTION
    Checks all local marketing PNGs, synthesized PCM WAV audio files, MANIFEST.json,
    release artifacts, and flags any oversized files or unreplaced rbxassetid placeholders.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 (v2.0.0-rc1) — Asset Verifier" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

$Errors = 0
$Warnings = 0

# 1. Verify Audio Manifest & 13 PCM WAV files
$AudioDir = Join-Path $Root "assets\audio"
$Manifest = Join-Path $AudioDir "MANIFEST.json"
if (-not (Test-Path $Manifest)) {
    Write-Host "[FAIL] Missing assets\audio\MANIFEST.json" -ForegroundColor Red
    $Errors++
} else {
    $Wavs = @(Get-ChildItem -Path $AudioDir -Filter "*.wav")
    $TotalAudioKB = [math]::Round(($Wavs | Measure-Object Length -Sum).Sum / 1024, 1)
    Write-Host "[OK]   Audio WAV count: $($Wavs.Count) ($TotalAudioKB KB total)" -ForegroundColor Green
    foreach ($w in $Wavs) {
        if ($w.Length -lt 1024) {
            Write-Host "[FAIL] Suspicious tiny WAV: $($w.Name) ($($w.Length) B)" -ForegroundColor Red
            $Errors++
        }
        $bytes = [System.IO.File]::ReadAllBytes($w.FullName)
        $sig = [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4)
        if ($sig -ne "RIFF") {
            Write-Host "[FAIL] Invalid RIFF header: $($w.Name)" -ForegroundColor Red
            $Errors++
        }
    }
}

# 2. Verify Marketing Concept Art PNGs
$MktDir = Join-Path $Root "assets\marketing"
$Pngs = @(Get-ChildItem -Path $MktDir -Filter "*.png" -ErrorAction SilentlyContinue)
$TotalImgMB = [math]::Round((($Pngs | Measure-Object Length -Sum).Sum) / 1MB, 2)
Write-Host "[OK]   Marketing PNGs (AI concept art): $($Pngs.Count) ($TotalImgMB MB total)" -ForegroundColor Green
foreach ($p in $Pngs) {
    $hdr = [System.IO.File]::ReadAllBytes($p.FullName)[0..3]
    if ($hdr[0] -ne 0x89 -or $hdr[1] -ne 0x50 -or $hdr[2] -ne 0x4E -or $hdr[3] -ne 0x47) {
        Write-Host "[FAIL] Corrupt PNG signature: $($p.Name)" -ForegroundColor Red
        $Errors++
    }
    if ($p.Length -gt 8MB) {
        Write-Host "[WARN] Large PNG (>8 MB): $($p.Name) — consider lossless optipng/pngquant" -ForegroundColor Yellow
        $Warnings++
    }
}

# 3. Verify SourceKit.zip size stays far under 128 MB Git/artifact cap
$ZipPath = Join-Path $Root "releases\StealAndSurvive2027-SourceKit.zip"
$RbxlxPath = Join-Path $Root "releases\StealAndSurvive2027.rbxlx"
foreach ($art in @($RbxlxPath, $ZipPath)) {
    if (Test-Path $art) {
        $f = Get-Item $art
        $mb = [math]::Round($f.Length / 1MB, 2)
        $hash = (Get-FileHash $art -Algorithm SHA256).Hash.ToLower()
        Write-Host "[OK]   $($f.Name): $mb MB  SHA256=$($hash.Substring(0,16))..." -ForegroundColor Green
        if ($mb -gt 100) {
            Write-Host "[WARN] Artifact nearing 128 MB cap: $mb MB" -ForegroundColor Yellow
            $Warnings++
        }
    } else {
        Write-Host "[WARN] Missing release artifact: $(Split-Path -Leaf $art) — run .\BUILD-GAME.ps1" -ForegroundColor Yellow
        $Warnings++
    }
}

# 4. Check AudioConfig placeholder IDs (honest reminder before live publish)
$AudioCfg = Join-Path $Root "src\shared\Config\AudioConfig.luau"
if (Test-Path $AudioCfg) {
    $nilCount = ([regex]::Matches((Get-Content $AudioCfg -Raw), "AssetId\s*=\s*nil")).Count
    Write-Host "[INFO] AudioConfig.luau unuploaded SFX slots (AssetId = nil): $nilCount (upload via Studio Asset Manager before live launch)" -ForegroundColor Cyan
}

Write-Host "`nAsset check finished: $Errors error(s), $Warnings warning(s)." -ForegroundColor Cyan
if ($Errors -gt 0) { exit 1 }
