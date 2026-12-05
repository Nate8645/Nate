#requires -Version 5.1
<#
  Run-RC9-Studio-QA.ps1
  STEAL & SURVIVE 2027 (v3.0.0-rc9) — Interaktiver Windows 11 Roblox Studio QA-Launcher (CHF 0).
  Verändert KEINE Monetarisierungs-IDs, veröffentlicht NICHT öffentlich, berührt KEINE echten Spielerdaten.
#>
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$KitDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Resolve-Path (Join-Path $KitDir "..")
$ResultsDir = Join-Path $KitDir "results"
$PlacePath = Join-Path $RepoRoot "releases\StealAndSurvive2027.rbxlx"

if (-not (Test-Path $ResultsDir)) { New-Item -ItemType Directory -Path $ResultsDir | Out-Null }

Clear-Host
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host "  STEAL & SURVIVE 2027 (v3.0.0-rc9) — Windows 11 Studio QA Launcher" -ForegroundColor Cyan
Write-Host "  CHF 0 · Private Test Only · Zero Fabrication" -ForegroundColor DarkCyan
Write-Host "=====================================================================" -ForegroundColor Cyan
Write-Host ""

# 1. Capture real Windows 11 hardware snapshot
$HwOut = Join-Path $ResultsDir "hardware-info.txt"
try {
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $os  = Get-CimInstance Win32_OperatingSystem
    $ramGb = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
    $freeRamGb = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
    $gpus = Get-CimInstance Win32_VideoController | ForEach-Object { "$($_.Name) (Driver $($_.DriverVersion), VRAM $([math]::Round($_.AdapterRAM/1MB,0)) MB)" }
    $hwText = @(
        "CapturedAtUTC: $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'))"
        "OS: $($os.Caption) Build $($os.BuildNumber)"
        "CPU: $($cpu.Name) ($($cpu.NumberOfCores)C / $($cpu.NumberOfLogicalProcessors)T)"
        "RAM: $ramGb GB total ($freeRamGb GB free before Studio)"
        "GPUs:"
        ($gpus | ForEach-Object { "  - $_" })
    ) -join "`r`n"
    Set-Content -Path $HwOut -Value $hwText -Encoding UTF8
    Write-Host "[OK] Hardware erfasst -> results\hardware-info.txt" -ForegroundColor Green
    Write-Host $hwText -ForegroundColor Gray
} catch {
    Write-Host "[WARN] Konnte Hardware-Info nicht automatisch auslesen: $_" -ForegroundColor Yellow
}

Write-Host ""

# 2. Verify .rbxlx exists + SHA-256
if (-not (Test-Path $PlacePath)) {
    Write-Host "[ERROR] Place-Datei nicht gefunden: $PlacePath" -ForegroundColor Red
    exit 1
}
$hash = (Get-FileHash -Path $PlacePath -Algorithm SHA256).Hash.ToLowerInvariant()
$sizeBytes = (Get-Item $PlacePath).Length
Write-Host "[OK] Place gefunden: releases\StealAndSurvive2027.rbxlx ($sizeBytes Bytes)" -ForegroundColor Green
Write-Host "     SHA-256: $hash" -ForegroundColor Gray

# 3. Locate Roblox Studio installation
$StudioCandidates = @(
    Get-ChildItem -Path "$env:LOCALAPPDATA\Roblox\Versions" -Filter "RobloxStudioBeta.exe" -Recurse -ErrorAction SilentlyContinue
    Get-ChildItem -Path "C:\Program Files (x86)\Roblox\Versions" -Filter "RobloxStudioBeta.exe" -Recurse -ErrorAction SilentlyContinue
    Get-ChildItem -Path "C:\Program Files\Roblox\Versions" -Filter "RobloxStudioBeta.exe" -Recurse -ErrorAction SilentlyContinue
) | Sort-Object LastWriteTime -Descending

$StudioExe = $StudioCandidates | Select-Object -First 1 -ExpandProperty FullName
if ($StudioExe) {
    Write-Host "[OK] Roblox Studio gefunden: $StudioExe" -ForegroundColor Green
} else {
    Write-Host "[WARN] RobloxStudioBeta.exe nicht automatisch gefunden!" -ForegroundColor Yellow
    Write-Host "       Bitte Roblox Studio installieren (create.roblox.com) und .rbxlx manuell oeffnen." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Tipp bei 8 GB RAM: Schliesse Browser-Tabs vor dem 4/8-Spieler-Local-Server-Test!" -ForegroundColor Yellow
Write-Host "Tipp GT 1030: Stelle RobloxStudioBeta.exe in Windows-Grafikeinstellungen auf NVIDIA GT 1030." -ForegroundColor Yellow

$Scripts = @{
    "1" = @{ Label = "Server Auto-QA (QA-01..QA-21)          [SERVER Command Bar]"; Path = "scripts\studio-auto-qa.luau"; Out = "server-auto-qa.txt" }
    "2" = @{ Label = "Client Visual/Mobile/Gamepad/FPS QA    [CLIENT Command Bar]"; Path = "scripts\studio-visual-mobile-gamepad-qa.luau"; Out = "client-qa-<viewport>.txt" }
    "3" = @{ Label = "Multiplayer 2/4/8P QA                  [SERVER Command Bar]"; Path = "scripts\studio-multiplayer-qa.luau"; Out = "mp-<2|4|8>p.txt" }
    "4" = @{ Label = "Isolated Live DataStore QA (PlaceId>0) [SERVER Command Bar]"; Path = "scripts\studio-datastore-qa.luau"; Out = "datastore-qa.txt" }
    "5" = @{ Label = "30s Hardware Performance Benchmark     [CLIENT Command Bar]"; Path = "scripts\studio-perf-benchmark.luau"; Out = "perf-<720p|1080p>-<low|med>.txt" }
}

while ($true) {
    Write-Host ""
    Write-Host "------------------------ AKTION WAEHLEN ------------------------" -ForegroundColor Cyan
    Write-Host "  [O] StealAndSurvive2027.rbxlx in Roblox Studio oeffnen"
    foreach ($k in @("1","2","3","4","5")) {
        Write-Host "  [$k] In Zwischenablage kopieren: $($Scripts[$k].Label)"
    }
    Write-Host "  [I] Gespeicherte Ergebnisse auswerten (PARSED-SUMMARY.md)"
    Write-Host "  [F] Ergebnis-Ordner (results\) im Explorer oeffnen"
    Write-Host "  [Q] Beenden"
    $choice = (Read-Host "Auswahl").Trim().ToUpperInvariant()

    if ($choice -eq "Q") { break }
    elseif ($choice -eq "O") {
        if ($StudioExe) {
            Start-Process -FilePath $StudioExe -ArgumentList "`"$PlacePath`""
            Write-Host "[OK] Roblox Studio gestartet..." -ForegroundColor Green
        } else {
            Start-Process -FilePath $PlacePath
            Write-Host "[OK] Standard-App fuer .rbxlx gestartet..." -ForegroundColor Green
        }
    }
    elseif ($Scripts.ContainsKey($choice)) {
        $full = Join-Path $RepoRoot $Scripts[$choice].Path
        $content = Get-Content -Path $full -Raw -Encoding UTF8
        Set-Clipboard -Value $content
        Write-Host "[COPIED] $($Scripts[$choice].Path) ist jetzt in der Zwischenablage!" -ForegroundColor Green
        Write-Host "         -> In Studio Command Bar einfuegen (Strg+V) + Enter." -ForegroundColor Gray
        Write-Host "         -> Output-Text speichern als: results\$($Scripts[$choice].Out)" -ForegroundColor Gray
    }
    elseif ($choice -eq "I") {
        & (Join-Path $KitDir "Import-RC9-Results.ps1")
    }
    elseif ($choice -eq "F") {
        Start-Process explorer.exe -ArgumentList "`"$ResultsDir`""
    }
}
