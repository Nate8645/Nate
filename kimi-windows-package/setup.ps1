# ================================================================
# KIMI K3.1 PRO  ->  Claude Code Backend (Windows Setup)
# NVIDIA Build API (OpenAI-kompatibel) via claude-code-router
# Der API-Key wird NUR lokal, sicher abgefragt und NIE angezeigt/committet.
# ================================================================
# Nutzung:   powershell -ExecutionPolicy Bypass -File setup.ps1
#            powershell -ExecutionPolicy Bypass -File setup.ps1 -VerifyOnly
# ================================================================
param([switch]$VerifyOnly)

$ErrorActionPreference = "Stop"
$NVIDIA_BASE = "https://integrate.api.nvidia.com/v1"
$MODEL       = "moonshotai/kimi-k3.1-pro"
$CfgDir      = Join-Path $HOME ".claude-code-router"
$CfgFile     = Join-Path $CfgDir "config.json"

function Read-Key {
  $sec = Read-Host "NVIDIA Build API Key (Eingabe wird verborgen)" -AsSecureString
  $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
  try { [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr) }
  finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
}

# ---- Verify: read-only Modell-Liste (kostenlos, keine Generierung) ----
if ($VerifyOnly) {
  $key = Read-Key
  Write-Host "Pruefe verfuegbare Modelle..." -ForegroundColor Cyan
  $r = Invoke-RestMethod -Uri "$NVIDIA_BASE/models" -Headers @{ Authorization = "Bearer $key" }
  $kimi = $r.data | Where-Object { $_.id -match "kimi|moonshot" } | Select-Object -ExpandProperty id
  if ($kimi) { Write-Host "OK - aufrufbare Kimi-Modelle:" -ForegroundColor Green; $kimi | ForEach-Object { "  - $_" } }
  else { Write-Host "Kein Kimi-Modell fuer diesen Key sichtbar." -ForegroundColor Yellow }
  $key = $null; return
}

# ---- 1) Node.js pruefen ----
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
  throw "Node.js fehlt. Bitte zuerst installieren: https://nodejs.org (LTS)."
}

# ---- 2) claude-code-router + Claude Code installieren ----
Write-Host "Installiere @anthropic-ai/claude-code und @musistudio/claude-code-router ..." -ForegroundColor Cyan
npm install -g @anthropic-ai/claude-code @musistudio/claude-code-router

# ---- 3) Key sicher abfragen + Config schreiben ----
$key = Read-Key
New-Item -ItemType Directory -Force -Path $CfgDir | Out-Null
$cfg = @{
  LOG = $false
  API_TIMEOUT_MS = 600000
  Providers = @(@{
    name = "nvidia-kimi"
    api_base_url = "$NVIDIA_BASE/chat/completions"
    api_key = $key
    models = @($MODEL)
    transformer = @{ use = @("openai") }
  })
  Router = @{
    default     = "nvidia-kimi,$MODEL"
    background  = "nvidia-kimi,$MODEL"
    think       = "nvidia-kimi,$MODEL"
    longContext = "nvidia-kimi,$MODEL"
  }
} | ConvertTo-Json -Depth 8
Set-Content -Path $CfgFile -Value $cfg -Encoding UTF8
$key = $null
Write-Host "Config geschrieben: $CfgFile (Key nur lokal gespeichert)." -ForegroundColor Green

# ---- 4) Start-Hinweis ----
Write-Host ""
Write-Host "Fertig. Claude Code mit Kimi starten:" -ForegroundColor Green
Write-Host "    ccr code" -ForegroundColor White
Write-Host "Zurueck zu Claude (Anthropic): einfach 'claude' statt 'ccr code' nutzen -" -ForegroundColor DarkGray
Write-Host "die urspruengliche Claude-Konfiguration bleibt unveraendert." -ForegroundColor DarkGray
