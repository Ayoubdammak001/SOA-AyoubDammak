# Script PowerShell d'arrêt de l'architecture API Gateway

Write-Host "[*] Arret de l'architecture API Gateway..." -ForegroundColor Yellow

docker-compose down

Write-Host "[OK] Services arretes!" -ForegroundColor Green

