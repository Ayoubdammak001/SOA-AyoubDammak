# Script PowerShell de test de l'API Gateway

Write-Host "[*] Tests de l'API Gateway" -ForegroundColor Cyan
Write-Host "========================" -ForegroundColor Cyan
Write-Host ""

$KONG_PROXY = "http://localhost:8000"

# Test 1: Orders v1
Write-Host "[1] Test Orders v1" -ForegroundColor Yellow
Write-Host "   GET $KONG_PROXY/v1/orders" -ForegroundColor Gray
try {
    $response = Invoke-RestMethod -Uri "$KONG_PROXY/v1/orders" -Method Get
    $response | ConvertTo-Json -Depth 3 | Select-Object -First 20
} catch {
    Write-Host "   Erreur: $_" -ForegroundColor Red
}
Write-Host ""

# Test 2: Orders v2
Write-Host "[2] Test Orders v2" -ForegroundColor Yellow
Write-Host "   GET $KONG_PROXY/v2/orders" -ForegroundColor Gray
try {
    $response = Invoke-RestMethod -Uri "$KONG_PROXY/v2/orders" -Method Get
    $response | ConvertTo-Json -Depth 3 | Select-Object -First 20
} catch {
    Write-Host "   Erreur: $_" -ForegroundColor Red
}
Write-Host ""

# Test 3: Payments
Write-Host "[3] Test Payments" -ForegroundColor Yellow
Write-Host "   GET $KONG_PROXY/v1/payments" -ForegroundColor Gray
try {
    $response = Invoke-RestMethod -Uri "$KONG_PROXY/v1/payments" -Method Get
    $response | ConvertTo-Json -Depth 3 | Select-Object -First 20
} catch {
    Write-Host "   Erreur: $_" -ForegroundColor Red
}
Write-Host ""

# Test 4: Versioning
Write-Host "[4] Test Versioning" -ForegroundColor Yellow
Write-Host "   GET $KONG_PROXY/v1/orders/version" -ForegroundColor Gray
try {
    $response = Invoke-RestMethod -Uri "$KONG_PROXY/v1/orders/version" -Method Get
    $response | ConvertTo-Json
} catch {
    Write-Host "   Erreur: $_" -ForegroundColor Red
}
Write-Host "   GET $KONG_PROXY/v2/orders/version" -ForegroundColor Gray
try {
    $response = Invoke-RestMethod -Uri "$KONG_PROXY/v2/orders/version" -Method Get
    $response | ConvertTo-Json
} catch {
    Write-Host "   Erreur: $_" -ForegroundColor Red
}
Write-Host ""

# Test 5: Correlation ID
Write-Host "[5] Test Correlation ID" -ForegroundColor Yellow
Write-Host "   GET $KONG_PROXY/v1/orders (avec headers)" -ForegroundColor Gray
try {
    $response = Invoke-WebRequest -Uri "$KONG_PROXY/v1/orders" -Method Get
    $correlationId = $response.Headers['X-Correlation-ID']
    if ($correlationId) {
        Write-Host "   X-Correlation-ID: $correlationId" -ForegroundColor Green
    } else {
        Write-Host "   Header X-Correlation-ID non trouve" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   Erreur: $_" -ForegroundColor Red
}
Write-Host ""

# Test 6: Canary Routing
Write-Host "[6] Test Canary Routing (10 requetes)" -ForegroundColor Yellow
$versions = @()
for ($i = 1; $i -le 10; $i++) {
    try {
        $response = Invoke-RestMethod -Uri "$KONG_PROXY/canary/orders/version" -Method Get
        $versions += $response.version
        Write-Host "   Requete $i : $($response.version)" -ForegroundColor Gray
    } catch {
        Write-Host "   Requete $i : Erreur" -ForegroundColor Red
    }
}
$v1Count = ($versions | Where-Object { $_ -eq "v1" }).Count
$v2Count = ($versions | Where-Object { $_ -eq "v2" }).Count
Write-Host "   Distribution: v1=$v1Count, v2=$v2Count" -ForegroundColor Cyan
Write-Host ""

Write-Host "[OK] Tests termines!" -ForegroundColor Green

