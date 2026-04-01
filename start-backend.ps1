# ================================================================
#  ENIC Connect — Démarrage Backend (PowerShell)
#  Usage depuis enic-complete\ :
#    .\start-backend.ps1            -> H2 local (recommandé)
#    .\start-backend.ps1 aiven      -> Aiven MySQL
# ================================================================
param([string]$Profile = "local")

$ErrorActionPreference = "Stop"
$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendDir = Join-Path $scriptRoot "backend"

Write-Host ""
Write-Host "╔══════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║        ENIC Connect Backend v2.0             ║" -ForegroundColor Cyan
Write-Host "╠══════════════════════════════════════════════╣" -ForegroundColor Cyan
Write-Host "║  API  : http://localhost:8080/api            ║" -ForegroundColor Green
if ($Profile -eq "local") {
    Write-Host "║  DB   : H2 in-memory (aucune config)         ║" -ForegroundColor Green
    Write-Host "║  H2   : http://localhost:8080/api/h2-console ║" -ForegroundColor Gray
} else {
    Write-Host "║  DB   : Aiven MySQL (cloud)                  ║" -ForegroundColor Yellow
}
Write-Host "╚══════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# ── Go to backend directory ──────────────────────────────────
if (-not (Test-Path $backendDir)) {
    Write-Host "ERREUR: Dossier 'backend' introuvable: $backendDir" -ForegroundColor Red
    Write-Host "Lancez ce script depuis le dossier enic-complete\" -ForegroundColor Yellow
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}
Set-Location $backendDir
Write-Host "Répertoire: $(Get-Location)" -ForegroundColor Gray

# ── Check Maven ───────────────────────────────────────────────
$mvnFound = $null -ne (Get-Command mvn -ErrorAction SilentlyContinue)
$mvnwFound = Test-Path ".\mvnw.cmd"

if ($mvnFound) {
    $mvnVer = (mvn --version 2>&1 | Select-Object -First 1).ToString()
    Write-Host "Maven: $mvnVer" -ForegroundColor Green
    $mvnExe = "mvn"
} elseif ($mvnwFound) {
    Write-Host "Maven (wrapper mvnw.cmd)" -ForegroundColor Green
    $mvnExe = $null  # use mvnw.cmd below
} else {
    Write-Host ""
    Write-Host "ERREUR: Maven n'est pas installe." -ForegroundColor Red
    Write-Host ""
    Write-Host "Solution rapide (PowerShell admin):" -ForegroundColor Yellow
    Write-Host "  winget install Apache.Maven" -ForegroundColor White
    Write-Host ""
    Write-Host "Après installation, fermez et rouvrez PowerShell, puis relancez." -ForegroundColor Yellow
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

# ── Launch ────────────────────────────────────────────────────
$env:SPRING_PROFILES_ACTIVE = $Profile
Write-Host ""
Write-Host "Démarrage avec profil: $Profile" -ForegroundColor Cyan
Write-Host "Ctrl+C pour arrêter" -ForegroundColor Gray
Write-Host ""

if ($mvnExe) {
    & mvn spring-boot:run "-Dspring-boot.run.profiles=$Profile"
} else {
    & .\mvnw.cmd spring-boot:run "-Dspring-boot.run.profiles=$Profile"
}
