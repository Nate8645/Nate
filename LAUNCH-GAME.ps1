<#
.SYNOPSIS
    STEAL & SURVIVE 2027 (v2.0.0-rc2) — One-Click Windows Roblox Studio Launcher!
    Executes all 8 verified production launch steps safely (zero forced reinstalls,
    low-end hardware & limited disk space aware, zero automatic Roblox publishing!).

.PARAMETER SkipToolCheck
    Skip optional external tool checks (Rojo / Rokit / StyLua / Selene / Lune).

.PARAMETER SkipOpenStudio
    Validate & build everything without launching Roblox Studio GUI (useful for CI/checks).

.PARAMETER LowDiskMode
    Skip creating redundant backups when free disk space is low (< 2 GB).

.EXAMPLE
    .\LAUNCH-GAME.ps1
    .\LAUNCH-GAME.ps1 -SkipOpenStudio
#>

[CmdletBinding()]
param(
    [switch]$SkipToolCheck,
    [switch]$SkipOpenStudio,
    [switch]$LowDiskMode
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$RbxlxPath = Join-Path $RepoRoot 'releases\StealAndSurvive2027.rbxlx'
$ConstantsPath = Join-Path $RepoRoot 'src\shared\Constants.luau'
$McpExamplePath = Join-Path $RepoRoot '.mcp.json.example'
$McpLocalPath = Join-Path $RepoRoot '.mcp.json'
$BuildScript = Join-Path $RepoRoot 'scripts\build-rbxlx.py'

function Write-Step {
    param([int]$Num, [string]$Title)
    Write-Host ""
    Write-Host "[$Num/8] $Title" -ForegroundColor Cyan
    Write-Host ("-" * 68) -ForegroundColor DarkGray
}

function Write-Ok([string]$Msg)   { Write-Host "  [OK]   $Msg" -ForegroundColor Green }
function Write-Warn([string]$Msg) { Write-Host "  [WARN] $Msg" -ForegroundColor Yellow }
function Write-Info([string]$Msg) { Write-Host "  [INFO] $Msg" -ForegroundColor Gray }

Clear-Host
Write-Host "====================================================================" -ForegroundColor Magenta
Write-Host "   STEAL & SURVIVE 2027  —  ONE-CLICK LAUNCHER (v2.0.0-rc2)" -ForegroundColor White
Write-Host "   100 Creatures | 12 Worlds | 12 UI Panels | Zero Pay-to-Win" -ForegroundColor DarkCyan
Write-Host "====================================================================" -ForegroundColor Magenta

# ============================================================================
# STEP 1: Check Windows System Requirements (low-end & low-disk aware!)
# ============================================================================
Write-Step 1 "Checking System Requirements (RAM, CPU, Disk Space, OS)"
$lowSpecDetected = $false
try {
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $ramGB = if ($os) { [math]::Round($os.TotalVisibleMemorySize / 1MB, 1) } else { 0 }
    $freeRamGB = if ($os) { [math]::Round($os.FreePhysicalMemory / 1MB, 1) } else { 0 }
    $cpuCores = [Environment]::ProcessorCount
    $driveLetter = (Split-Path -Qualifier $RepoRoot).TrimEnd(':')
    $drive = Get-PSDrive -Name $driveLetter -ErrorAction SilentlyContinue
    $freeDiskGB = if ($drive -and $drive.Free) { [math]::Round($drive.Free / 1GB, 2) } else { 0 }

    Write-Info "PowerShell $($PSVersionTable.PSVersion) | CPU threads: $cpuCores | RAM: $ramGB GB ($freeRamGB GB free) | Drive ${driveLetter}: $freeDiskGB GB free"

    if ($ramGB -gt 0 -and $ramGB -lt 8) {
        Write-Warn "Less than 8 GB RAM detected ($ramGB GB). Tip: close browser tabs before pressing Play in Studio, and enable 'Mobile Low-GFX Mode' inside the in-game MENU panel!"
        $lowSpecDetected = $true
    } else {
        Write-Ok "Memory OK ($ramGB GB total)."
    }

    if ($freeDiskGB -gt 0 -and $freeDiskGB -lt 1.5) {
        Write-Warn "Low disk space ($freeDiskGB GB free). Automatically skipping extra copies (LowDiskMode)."
        $LowDiskMode = $true
    } else {
        Write-Ok "Disk space OK ($freeDiskGB GB free on ${driveLetter}:)."
    }
} catch {
    Write-Warn "Could not query WMI hardware stats (continuing safely): $_"
}

# ============================================================================
# STEP 2: Detect Roblox Studio Installation (never forces reinstall!)
# ============================================================================
Write-Step 2 "Detecting Roblox Studio Installation"
$studioExe = $null
$studioCandidates = @()
$versionsDir = Join-Path $env:LOCALAPPDATA 'Roblox\Versions'
if (Test-Path $versionsDir) {
    $found = Get-ChildItem -Path $versionsDir -Filter 'RobloxStudioBeta.exe' -Recurse -Depth 2 -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($found) { $studioExe = $found.FullName }
}
if (-not $studioExe) {
    $progX86 = Join-Path ${env:ProgramFiles(x86)} 'Roblox\Versions'
    if (Test-Path $progX86) {
        $found = Get-ChildItem -Path $progX86 -Filter 'RobloxStudioBeta.exe' -Recurse -Depth 2 -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($found) { $studioExe = $found.FullName }
    }
}

if ($studioExe) {
    Write-Ok "Found Roblox Studio: $studioExe"
} else {
    Write-Warn "Roblox Studio not detected in %LOCALAPPDATA%\Roblox\Versions."
    Write-Info "Download FREE directly from: https://create.roblox.com/ (zero reinstall forced by this script)."
}

# ============================================================================
# STEP 3: Check Project Version, Git Branch & Schema Integrity
# ============================================================================
Write-Step 3 "Checking Project Version & Source Integrity"
$gameVersion = "unknown"
$schemaVersion = "unknown"
if (Test-Path $ConstantsPath) {
    $cText = Get-Content -Raw -Encoding UTF8 $ConstantsPath
    if ($cText -match 'GAME_VERSION\s*=\s*"([^"]+)"') { $gameVersion = $Matches[1] }
    if ($cText -match 'DATA_SCHEMA_VERSION\s*=\s*(\d+)') { $schemaVersion = $Matches[1] }
}
$luauCount = (Get-ChildItem -Path (Join-Path $RepoRoot 'src') -Filter '*.luau' -Recurse -ErrorAction SilentlyContinue).Count
$wavCount = (Get-ChildItem -Path (Join-Path $RepoRoot 'assets\audio') -Filter '*.wav' -ErrorAction SilentlyContinue).Count
$gitCommit = try { (& git -C $RepoRoot rev-parse --short HEAD 2>$null) } catch { "n/a" }
$gitBranch = try { (& git -C $RepoRoot rev-parse --abbrev-ref HEAD 2>$null) } catch { "n/a" }

Write-Ok "Game Version: v$gameVersion | Save Schema: v$schemaVersion"
Write-Ok "Source Scripts: $luauCount .luau files | Synthesized Audio: $wavCount .wav files"
Write-Info "Git: branch '$gitBranch' @ $gitCommit"

# ============================================================================
# STEP 4: Detect Missing Optional Free Tools (NEVER auto-installs bloat!)
# ============================================================================
Write-Step 4 "Checking Optional Free Developer Tools (No Forced Installs)"
$pythonCmd = $null
foreach ($cand in @('python', 'python3', 'py')) {
    if (Get-Command $cand -ErrorAction SilentlyContinue) {
        $pythonCmd = $cand
        break
    }
}
if ($pythonCmd) { Write-Ok "Python found ($pythonCmd) — can rebuild .rbxlx locally." }
else            { Write-Warn "Python not installed — will use pre-built releases\StealAndSurvive2027.rbxlx directly!" }

if (-not $SkipToolCheck) {
    $optTools = @(
        @{ Name = 'rojo';   Why = 'Optional live folder <-> Studio sync' },
        @{ Name = 'rokit';  Why = 'Optional Roblox toolchain manager' },
        @{ Name = 'stylua'; Why = 'Optional Luau code formatter' },
        @{ Name = 'selene'; Why = 'Optional Luau linter' },
        @{ Name = 'lune';   Why = 'Optional local Luau runtime' }
    )
    $missing = @()
    foreach ($t in $optTools) {
        if (Get-Command $t.Name -ErrorAction SilentlyContinue) {
            Write-Ok "$($t.Name) detected"
        } else {
            Write-Info "$($t.Name) not installed ($($t.Why)) — NOT required to open .rbxlx!"
            $missing += $t.Name
        }
    }
    if ($missing.Count -gt 0) {
        Write-Info "Tip: To install optional free tools anytime, run .\INSTALL-TOOLS.ps1 (approx. 60 MB)."
    }
} else {
    Write-Info "Skipped optional tool check (-SkipToolCheck)."
}

# ============================================================================
# STEP 5: Validate or Rebuild .rbxlx Deliverable (Low-Disk Friendly!)
# ============================================================================
Write-Step 5 "Validating / Building releases\StealAndSurvive2027.rbxlx"
$needBuild = -not (Test-Path $RbxlxPath)
if (-not $needBuild -and $pythonCmd -and (Test-Path $BuildScript)) {
    $rbxlxTime = (Get-Item $RbxlxPath).LastWriteTimeUtc
    $newestSrc = Get-ChildItem -Path (Join-Path $RepoRoot 'src') -Filter '*.luau' -Recurse |
        Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
    if ($newestSrc -and $newestSrc.LastWriteTimeUtc -gt $rbxlxTime) {
        Write-Info "Newer .luau source detected ($($newestSrc.Name)) — refreshing .rbxlx..."
        $needBuild = $true
    }
}

if ($needBuild) {
    if ($pythonCmd -and (Test-Path $BuildScript)) {
        Write-Info "Running $pythonCmd scripts\build-rbxlx.py ..."
        & $pythonCmd $BuildScript
        if ($LASTEXITCODE -ne 0) {
            throw "build-rbxlx.py failed with exit code $LASTEXITCODE"
        }
        Write-Ok "Fresh .rbxlx built cleanly!"
    } elseif (-not (Test-Path $RbxlxPath)) {
        throw "Missing releases\StealAndSurvive2027.rbxlx AND Python is unavailable. Re-download the release archive!"
    } else {
        Write-Warn "Source is newer than .rbxlx, but Python is not installed — using existing .rbxlx."
    }
} else {
    Write-Ok "Pre-built .rbxlx is already up-to-date (no unnecessary rebuild!)."
}

$rbxlxItem = Get-Item $RbxlxPath
$sizeKB = [math]::Round($rbxlxItem.Length / 1024, 1)
$xmlCheck = Select-String -Path $RbxlxPath -Pattern '<roblox ' -Quiet
if (-not $xmlCheck -or $rbxlxItem.Length -lt 100000) {
    throw "releases\StealAndSurvive2027.rbxlx failed basic XML/size integrity check!"
}
$hash = (Get-FileHash -Path $RbxlxPath -Algorithm SHA256).Hash.Substring(0, 16)
Write-Ok "Verified: $($rbxlxItem.Name) ($sizeKB KB, SHA-256 prefix: $hash...)"

# Check placeholder monetization warning (never publishes automatically!)
Write-Info "Note: Game Pass & Dev Product IDs stay 0 by default until you follow docs\MONETIZATION_ACTIVATION_GUIDE.md."

# ============================================================================
# STEP 6: Prepare Local Official Roblox Studio MCP Connection (2026 mcp.bat)
# ============================================================================
Write-Step 6 "Preparing Official Local Roblox Studio MCP Connection"
$mcpBat = Join-Path $env:LOCALAPPDATA 'Roblox\mcp.bat'
if (Test-Path $mcpBat) {
    Write-Ok "Official Roblox Studio built-in MCP launcher found: $mcpBat"
    if (-not (Test-Path $McpLocalPath) -and (Test-Path $McpExamplePath) -and (-not $LowDiskMode)) {
        Write-Info "Optional MCP template available at .mcp.json.example (note: Roblox/studio-rust-mcp-server was archived April 2026; use Studio's built-in mcp.bat!)."
    } elseif (Test-Path $McpLocalPath) {
        Write-Ok "Local .mcp.json already configured."
    }
    Write-Info "In Studio: File -> Beta Features / Settings -> Enable 'Assistant MCP' to connect locally."
} else {
    Write-Info "Built-in %LOCALAPPDATA%\Roblox\mcp.bat not present yet (update Roblox Studio to 2026.04+ when convenient — optional!)."
}

# ============================================================================
# STEP 7: Open Roblox Studio with releases\StealAndSurvive2027.rbxlx
# ============================================================================
Write-Step 7 "Launching Roblox Studio (Zero Automatic Cloud Publish)"
if ($SkipOpenStudio) {
    Write-Info "Skipped launching GUI (-SkipOpenStudio). Ready file: $RbxlxPath"
} elseif ($studioExe) {
    Write-Info "Opening $RbxlxPath in Roblox Studio..."
    Start-Process -FilePath $studioExe -ArgumentList "`"$RbxlxPath`""
    Write-Ok "Roblox Studio launch requested! (First load may take 15–45 seconds on lower-end PCs.)"
} else {
    Write-Warn "Studio executable not found — attempting default Windows file association or Explorer highlight..."
    Start-Process explorer.exe -ArgumentList "/select,`"$RbxlxPath`""
    Write-Info "Double-click StealAndSurvive2027.rbxlx once Roblox Studio is installed."
}

# ============================================================================
# STEP 8: Display Interactive Quick Studio Test Guide (Full list: S1–S25)
# ============================================================================
Write-Step 8 "Quick Studio QA Playtest Checklist (Full Guide: docs\STUDIO_QA_PLAYBOOK.md)"
Write-Host @"
  1. Press F5 (Play Solo) -> Check Output panel:
     • Expect: "[SS27 Server] Ready" & "[SS27 Client] Ready — v$gameVersion"
     • Expect: 0 red errors! (DataStore warning is normal on unpublished local file.)

  2. First 60 Seconds Test:
     • Walk to the glowing Golden creature near your base gate -> hold E to grab -> walk home!
     • Check top currency bar ticks up (+Energy/s) and press C (Vault Collect).

  3. Test ALL 12 Bottom Dock UI Panels (zero dead buttons!):
     [BASE] [BAG] [CODEX (100!)] [FUSE] [CRAFT (12)] [CLAN]
     [WORLDS (12)] [PVP] [QUESTS] [SHOP (14 + Confirm + Restore)] [A11Y (12 langs + AR RTL)] [MENU]

  4. Test Mobile & Gamepad (Device Emulator in Studio Test tab):
     • Phone emulation: scroll bottom dock horizontally, verify >=48px touch targets.
     • Enable Low-GFX Mode in MENU if testing on lower-end hardware.
     • Optional Controller: LB/RB cycles tabs, B closes panel, X vault, Y shield, L2 dash.

  5. When Ready for Real Cloud Publish (MANUAL ONLY — this script never auto-publishes!):
     • Follow docs\PUBLISHING_GUIDE.md & docs\MONETIZATION_ACTIVATION_GUIDE.md
     • Bulk-import 20 WAV audio files from assets\audio\ via Studio Asset Manager
     • Run Local Server (2+ Players) in Studio Test tab to verify fair vault heist & friendly PvP duel!
"@ -ForegroundColor White

if ($lowSpecDetected) {
    Write-Warn "Low-Spec Tip: In Studio, set File -> Studio Settings -> Rendering -> Editor Quality Level to Level03 for smooth editing!"
}

Write-Host "====================================================================" -ForegroundColor Green
Write-Host "  ALL 8 STEPS COMPLETE — Have fun testing STEAL & SURVIVE 2027!" -ForegroundColor Green
Write-Host "====================================================================" -ForegroundColor Green
