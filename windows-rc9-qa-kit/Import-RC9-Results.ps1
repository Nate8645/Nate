#requires -Version 5.1
$KitDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Resolve-Path (Join-Path $KitDir "..")
$PyScript = Join-Path $RepoRoot "scripts\import-studio-results.py"
$ResultsDir = Join-Path $KitDir "results"

$py = Get-Command python -ErrorAction SilentlyContinue
if (-not $py) { $py = Get-Command python3 -ErrorAction SilentlyContinue }
if (-not $py) {
    Write-Host "[ERROR] Python 3 wurde nicht gefunden. Bitte Python 3 installieren oder JSON-Zeilen direkt kopieren." -ForegroundColor Red
    exit 1
}

& $py.Source $PyScript --dir $ResultsDir
Write-Host ""
Write-Host "Fertig! Oeffne: $ResultsDir\PARSED-SUMMARY.md" -ForegroundColor Green
