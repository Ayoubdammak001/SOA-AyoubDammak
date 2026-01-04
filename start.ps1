# Script PowerShell de démarrage de l'architecture API Gateway

Write-Host "[*] Demarrage de l'architecture API Gateway..." -ForegroundColor Cyan

# Vérifier que Docker est installé
try {
    docker --version | Out-Null
} catch {
    Write-Host "[X] Docker n'est pas installe. Veuillez installer Docker d'abord." -ForegroundColor Red
    exit 1
}

try {
    docker-compose --version | Out-Null
} catch {
    Write-Host "[X] Docker Compose n'est pas installe. Veuillez installer Docker Compose d'abord." -ForegroundColor Red
    exit 1
}

# Démarrer les services
Write-Host "`n[*] Demarrage des services Docker..." -ForegroundColor Cyan
docker-compose up -d

# Attendre que les services soient prêts
Write-Host "[*] Attente que les services soient prets..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# Vérifier que Kong est prêt
Write-Host "[*] Verification de Kong..." -ForegroundColor Cyan
do {
    Start-Sleep -Seconds 5
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8001" -UseBasicParsing -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) { break }
    } catch {
        Write-Host "   En attente de Kong..." -ForegroundColor Yellow
    }
} while ($true)

Write-Host "[OK] Kong est pret!" -ForegroundColor Green

# Configurer Kong
Write-Host "`n[*] Configuration de Kong..." -ForegroundColor Cyan
& .\kong\configure-kong.ps1

Write-Host "`n[OK] Architecture demarree avec succes!" -ForegroundColor Green
Write-Host "`n[*] Endpoints disponibles:" -ForegroundColor Cyan
Write-Host "  - Kong Proxy: http://localhost:8000"
Write-Host "  - Kong Admin API: http://localhost:8001"
Write-Host "  - Kong Admin GUI: http://localhost:8002"
Write-Host "  - Prometheus: http://localhost:9090"
Write-Host "  - Grafana: http://localhost:3000 (admin/admin)"
Write-Host "  - Jaeger: http://localhost:16686"
Write-Host "`n[*] Testez l'API:" -ForegroundColor Cyan
Write-Host "  curl http://localhost:8000/v1/orders"
Write-Host "  curl http://localhost:8000/v2/orders"
Write-Host "  curl http://localhost:8000/v1/payments"
Write-Host ""

