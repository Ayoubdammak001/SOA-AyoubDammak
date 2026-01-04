# Script de nettoyage du projet avant depot
# Supprime tous les fichiers inutiles (build, cache, temporaires, etc.)

Write-Host "===========================================" -ForegroundColor Cyan
Write-Host "  NETTOYAGE DU PROJET" -ForegroundColor Cyan
Write-Host "===========================================" -ForegroundColor Cyan
Write-Host ""

$deleted = @()

# Dossier target/ principal
if (Test-Path "target") {
    Remove-Item -Path "target" -Recurse -Force
    $deleted += "target/"
    Write-Host "[OK] Dossier target/ supprime" -ForegroundColor Green
}

# Dossiers target/ dans les services
Get-ChildItem -Path "services" -Recurse -Directory -Filter "target" -ErrorAction SilentlyContinue | ForEach-Object {
    Remove-Item -Path $_.FullName -Recurse -Force
    $deleted += $_.FullName
    Write-Host "[OK] Dossier $($_.Name) supprime" -ForegroundColor Green
}

# Fichiers .class compiles
$classFiles = Get-ChildItem -Path "." -Recurse -File -Filter "*.class" -ErrorAction SilentlyContinue
if ($classFiles) {
    $classFiles | ForEach-Object {
        Remove-Item -Path $_.FullName -Force
    }
    $deleted += "$($classFiles.Count) fichier(s) .class"
    Write-Host "[OK] $($classFiles.Count) fichier(s) .class supprime(s)" -ForegroundColor Green
}

# Fichier HELP.md (genere par Spring Boot)
if (Test-Path "HELP.md") {
    Remove-Item -Path "HELP.md" -Force
    $deleted += "HELP.md"
    Write-Host "[OK] Fichier HELP.md supprime" -ForegroundColor Green
}

# Fichiers temporaires
$tempFiles = Get-ChildItem -Path "." -Recurse -File | Where-Object {
    $_.Extension -eq ".log" -or 
    $_.Extension -eq ".tmp" -or 
    $_.Extension -eq ".swp" -or
    $_.Extension -eq ".swo" -or
    $_.Name -like "*~*" -or
    $_.Name -like "*.bak"
} | Where-Object { $_.FullName -notlike "*\.git\*" }
if ($tempFiles) {
    $tempFiles | ForEach-Object {
        Remove-Item -Path $_.FullName -Force
    }
    $deleted += "$($tempFiles.Count) fichier(s) temporaire(s)"
    Write-Host "[OK] $($tempFiles.Count) fichier(s) temporaire(s) supprime(s)" -ForegroundColor Green
}

# Cache Python
Get-ChildItem -Path "." -Recurse -Directory | Where-Object {
    $_.Name -in @("__pycache__", ".pytest_cache", ".mypy_cache", ".cache")
} | ForEach-Object {
    Remove-Item -Path $_.FullName -Recurse -Force
    $deleted += "$($_.Name)/"
    Write-Host "[OK] Dossier $($_.Name)/ supprime" -ForegroundColor Green
}

# Presentation generee (si existe)
if (Test-Path "presentation\presentation.pptx") {
    Remove-Item -Path "presentation\presentation.pptx" -Force
    $deleted += "presentation/presentation.pptx"
    Write-Host "[OK] Fichier presentation.pptx supprime (sera regenere)" -ForegroundColor Green
}

# Fichiers IDE
if (Test-Path ".idea") {
    Remove-Item -Path ".idea" -Recurse -Force
    $deleted += ".idea/"
    Write-Host "[OK] Dossier .idea/ supprime" -ForegroundColor Green
}
if (Test-Path ".vscode") {
    Remove-Item -Path ".vscode" -Recurse -Force
    $deleted += ".vscode/"
    Write-Host "[OK] Dossier .vscode/ supprime" -ForegroundColor Green
}

# Fichiers .iml (IntelliJ)
Get-ChildItem -Path "." -Recurse -File -Filter "*.iml" -ErrorAction SilentlyContinue | ForEach-Object {
    Remove-Item -Path $_.FullName -Force
    $deleted += $_.Name
    Write-Host "[OK] Fichier $($_.Name) supprime" -ForegroundColor Green
}

Write-Host ""
Write-Host "===========================================" -ForegroundColor Green
Write-Host "  NETTOYAGE TERMINE!" -ForegroundColor Green
Write-Host "===========================================" -ForegroundColor Green
Write-Host ""

if ($deleted.Count -gt 0) {
    Write-Host "Fichiers/dossiers supprimes:" -ForegroundColor Cyan
    $deleted | ForEach-Object {
        Write-Host "  - $_" -ForegroundColor White
    }
} else {
    Write-Host "Aucun fichier a supprimer (projet deja propre)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Taille du projet:" -ForegroundColor Cyan
$size = (Get-ChildItem -Path . -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum / 1MB
Write-Host "  $([math]::Round($size, 2)) MB" -ForegroundColor Green
Write-Host ""

Write-Host "Le projet est pret pour le depot!" -ForegroundColor Green
Write-Host ""

