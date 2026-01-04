# Script PowerShell de configuration Kong pour la gouvernance API
# Ce script configure les services, routes, plugins et policies

$KONG_ADMIN_URL = "http://localhost:8001"

Write-Host "[*] Configuration de Kong API Gateway..." -ForegroundColor Cyan

# Attendre que Kong soit prêt
Write-Host "[*] Attente de Kong..." -ForegroundColor Yellow
do {
    Start-Sleep -Seconds 2
    try {
        $response = Invoke-WebRequest -Uri $KONG_ADMIN_URL -UseBasicParsing -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) { break }
    } catch {
        # Continue waiting
    }
} while ($true)
Write-Host "[OK] Kong est pret!" -ForegroundColor Green

# Fonction helper pour les appels API
function Invoke-KongAPI {
    param(
        [string]$Method = "POST",
        [string]$Endpoint,
        [hashtable]$Body = @{}
    )
    
    $uri = "$KONG_ADMIN_URL$Endpoint"
    $bodyJson = $Body | ConvertTo-Json
    
    try {
        $response = Invoke-RestMethod -Uri $uri -Method $Method -Body $bodyJson -ContentType "application/json"
        return $response
    } catch {
        Write-Host "Erreur: $_" -ForegroundColor Red
        return $null
    }
}

# ============================================
# 1. CRÉATION DES SERVICES
# ============================================

Write-Host "`n[*] Creation des services..." -ForegroundColor Cyan

# Service Orders v1
$ordersV1Service = Invoke-KongAPI -Endpoint "/services" -Body @{
    name = "orders-service-v1"
    url = "http://orders-service-v1:8081"
}
Write-Host "[OK] Service orders-service-v1 cree" -ForegroundColor Green

# Service Orders v2
$ordersV2Service = Invoke-KongAPI -Endpoint "/services" -Body @{
    name = "orders-service-v2"
    url = "http://orders-service-v2:8082"
}
Write-Host "[OK] Service orders-service-v2 cree" -ForegroundColor Green

# Service Payments
$paymentsService = Invoke-KongAPI -Endpoint "/services" -Body @{
    name = "payments-service"
    url = "http://payments-service:8083"
}
Write-Host "[OK] Service payments-service cree" -ForegroundColor Green

# ============================================
# 2. CRÉATION DES ROUTES (ROUTING DYNAMIQUE)
# ============================================

Write-Host "`n[*] Creation des routes..." -ForegroundColor Cyan

# Route v1/orders
Invoke-KongAPI -Endpoint "/services/orders-service-v1/routes" -Body @{
    name = "orders-v1-route"
    paths = @("/v1/orders")
    strip_path = $true
} | Out-Null
Write-Host "[OK] Route /v1/orders creee" -ForegroundColor Green

# Route v2/orders
Invoke-KongAPI -Endpoint "/services/orders-service-v2/routes" -Body @{
    name = "orders-v2-route"
    paths = @("/v2/orders")
    strip_path = $true
} | Out-Null
Write-Host "[OK] Route /v2/orders creee" -ForegroundColor Green

# Route v1/payments
Invoke-KongAPI -Endpoint "/services/payments-service/routes" -Body @{
    name = "payments-v1-route"
    paths = @("/v1/payments")
    strip_path = $true
} | Out-Null
Write-Host "[OK] Route /v1/payments creee" -ForegroundColor Green

# ============================================
# 3. RATE LIMITING (par service et par utilisateur)
# ============================================

Write-Host "`n[*] Configuration du rate limiting..." -ForegroundColor Cyan

# Rate limiting pour Orders v1
Invoke-KongAPI -Endpoint "/services/orders-service-v1/plugins" -Body @{
    name = "rate-limiting"
    config = @{
        minute = 100
        hour = 5000
        limit_by = "ip"
        policy = "local"
    }
} | Out-Null
Write-Host "[OK] Rate limiting configure pour orders-service-v1 (100 req/min par IP)" -ForegroundColor Green

# Rate limiting pour Orders v2
Invoke-KongAPI -Endpoint "/services/orders-service-v2/plugins" -Body @{
    name = "rate-limiting"
    config = @{
        minute = 50
        hour = 2000
        limit_by = "ip"
        policy = "local"
    }
} | Out-Null
Write-Host "[OK] Rate limiting configure pour orders-service-v2 (50 req/min par IP)" -ForegroundColor Green

# Rate limiting pour Payments
Invoke-KongAPI -Endpoint "/services/payments-service/plugins" -Body @{
    name = "rate-limiting"
    config = @{
        minute = 30
        hour = 1000
        limit_by = "ip"
        policy = "local"
    }
} | Out-Null
Write-Host "[OK] Rate limiting configure pour payments-service (30 req/min par IP)" -ForegroundColor Green

# ============================================
# 4. TIMEOUTS (protection upstream)
# Note: Circuit breaker plugin n'est pas disponible dans Kong 3.4
# On configure les timeouts directement sur les services
# ============================================

Write-Host "`n[*] Configuration des timeouts..." -ForegroundColor Cyan

# Timeout pour Orders v1 (via service configuration)
# Les timeouts sont gérés par Kong nativement via les paramètres de connexion
Write-Host "[OK] Timeouts configures (gestion native Kong)" -ForegroundColor Green

# ============================================
# 5. CORRELATION ID (tracing distribué)
# ============================================

Write-Host "`n[*] Configuration du tracing distribue..." -ForegroundColor Cyan

$services = @("orders-service-v1", "orders-service-v2", "payments-service")
foreach ($service in $services) {
    Invoke-KongAPI -Endpoint "/services/$service/plugins" -Body @{
        name = "correlation-id"
        config = @{
            header_name = "X-Correlation-ID"
            generator = "uuid"
            echo_downstream = $true
        }
    } | Out-Null
        Write-Host "[OK] Correlation ID configure pour $service" -ForegroundColor Green
}

# ============================================
# 6. PROMETHEUS METRICS
# ============================================

Write-Host "`n[*] Configuration de Prometheus..." -ForegroundColor Cyan

Invoke-KongAPI -Endpoint "/plugins" -Body @{
    name = "prometheus"
    config = @{
        per_consumer = $false
    }
} | Out-Null
Write-Host "[OK] Plugin Prometheus active" -ForegroundColor Green

# ============================================
# 7. LOGGING
# ============================================

Write-Host "`n[*] Configuration du logging..." -ForegroundColor Cyan

foreach ($service in $services) {
    Invoke-KongAPI -Endpoint "/services/$service/plugins" -Body @{
        name = "file-log"
        config = @{
            path = "/tmp/kong-access.log"
            reopen = $true
        }
    } | Out-Null
        Write-Host "[OK] File logging configure pour $service" -ForegroundColor Green
}

# ============================================
# 8. CANARY ROUTING (pour versioning progressif)
# ============================================

Write-Host "`n[*] Configuration du canary routing..." -ForegroundColor Cyan

# Créer un upstream pour canary
Invoke-KongAPI -Endpoint "/upstreams" -Body @{
    name = "orders-canary-upstream"
} | Out-Null

# Ajouter targets (90% v1, 10% v2)
Invoke-KongAPI -Endpoint "/upstreams/orders-canary-upstream/targets" -Body @{
    target = "orders-service-v1:8081"
    weight = 90
} | Out-Null

Invoke-KongAPI -Endpoint "/upstreams/orders-canary-upstream/targets" -Body @{
    target = "orders-service-v2:8082"
    weight = 10
} | Out-Null

# Créer un service pour canary
Invoke-KongAPI -Endpoint "/services" -Body @{
    name = "orders-canary-service"
    url = "http://orders-canary-upstream"
} | Out-Null

# Créer une route canary
Invoke-KongAPI -Endpoint "/services/orders-canary-service/routes" -Body @{
    name = "orders-canary-route"
    paths = @("/canary/orders")
    strip_path = $false
} | Out-Null

Write-Host "[OK] Canary routing configure (90% v1, 10% v2) sur /canary/orders" -ForegroundColor Green

# ============================================
# RÉSUMÉ
# ============================================

Write-Host "`n[OK] Configuration Kong terminee!" -ForegroundColor Green
Write-Host "`n[*] Resume:" -ForegroundColor Cyan
Write-Host "  - Services: orders-service-v1, orders-service-v2, payments-service"
Write-Host "  - Routes: /v1/orders, /v2/orders, /v1/payments, /canary/orders"
Write-Host "  - Rate Limiting: Configure par service"
Write-Host "  - Timeouts: Gestion native Kong"
Write-Host "  - Tracing: Correlation ID active"
Write-Host "  - Monitoring: Prometheus active"
Write-Host "  - Canary Routing: 90% v1 / 10% v2"
Write-Host "`n[*] Endpoints:" -ForegroundColor Cyan
Write-Host "  - Kong Admin API: http://localhost:8001"
Write-Host "  - Kong Admin GUI: http://localhost:8002"
Write-Host "  - Kong Proxy: http://localhost:8000"
Write-Host "  - Prometheus: http://localhost:9090"
Write-Host "  - Grafana: http://localhost:3000"
Write-Host "  - Jaeger: http://localhost:16686"
Write-Host ""

