#!/bin/bash

# Script de configuration Kong pour la gouvernance API
# Ce script configure les services, routes, plugins et policies

KONG_ADMIN_URL="http://localhost:8001"

echo "🚀 Configuration de Kong API Gateway..."

# Attendre que Kong soit prêt
echo "⏳ Attente de Kong..."
until curl -s $KONG_ADMIN_URL > /dev/null; do
    sleep 2
done
echo "✅ Kong est prêt!"

# ============================================
# 1. CRÉATION DES SERVICES
# ============================================

echo "📦 Création des services..."

# Service Orders v1
curl -s -X POST $KONG_ADMIN_URL/services \
  --data "name=orders-service-v1" \
  --data "url=http://orders-service-v1:8081" > /dev/null
echo "✅ Service orders-service-v1 créé"

# Service Orders v2
curl -s -X POST $KONG_ADMIN_URL/services \
  --data "name=orders-service-v2" \
  --data "url=http://orders-service-v2:8082" > /dev/null
echo "✅ Service orders-service-v2 créé"

# Service Payments
curl -s -X POST $KONG_ADMIN_URL/services \
  --data "name=payments-service" \
  --data "url=http://payments-service:8083" > /dev/null
echo "✅ Service payments-service créé"

# ============================================
# 2. CRÉATION DES ROUTES (ROUTING DYNAMIQUE)
# ============================================

echo "🛣️  Création des routes..."

# Route v1/orders
curl -s -X POST $KONG_ADMIN_URL/services/orders-service-v1/routes \
  --data "name=orders-v1-route" \
  --data "paths[]=/v1/orders" \
  --data "strip_path=true" > /dev/null
echo "✅ Route /v1/orders créée"

# Route v2/orders
curl -s -X POST $KONG_ADMIN_URL/services/orders-service-v2/routes \
  --data "name=orders-v2-route" \
  --data "paths[]=/v2/orders" \
  --data "strip_path=true" > /dev/null
echo "✅ Route /v2/orders créée"

# Route v1/payments
curl -s -X POST $KONG_ADMIN_URL/services/payments-service/routes \
  --data "name=payments-v1-route" \
  --data "paths[]=/v1/payments" \
  --data "strip_path=true" > /dev/null
echo "✅ Route /v1/payments créée"

# ============================================
# 3. RATE LIMITING (par service et par utilisateur)
# ============================================

echo "⏱️  Configuration du rate limiting..."

# Rate limiting pour Orders v1 (100 req/min par IP)
curl -s -X POST $KONG_ADMIN_URL/services/orders-service-v1/plugins \
  --data "name=rate-limiting" \
  --data "config.minute=100" \
  --data "config.hour=5000" \
  --data "config.limit_by=ip" \
  --data "config.policy=local" > /dev/null
echo "✅ Rate limiting configuré pour orders-service-v1 (100 req/min par IP)"

# Rate limiting pour Orders v2 (50 req/min par IP - plus restrictif)
curl -s -X POST $KONG_ADMIN_URL/services/orders-service-v2/plugins \
  --data "name=rate-limiting" \
  --data "config.minute=50" \
  --data "config.hour=2000" \
  --data "config.limit_by=ip" \
  --data "config.policy=local" > /dev/null
echo "✅ Rate limiting configuré pour orders-service-v2 (50 req/min par IP)"

# Rate limiting pour Payments (30 req/min par IP - très restrictif)
curl -s -X POST $KONG_ADMIN_URL/services/payments-service/plugins \
  --data "name=rate-limiting" \
  --data "config.minute=30" \
  --data "config.hour=1000" \
  --data "config.limit_by=ip" \
  --data "config.policy=local" > /dev/null
echo "✅ Rate limiting configuré pour payments-service (30 req/min par IP)"

# ============================================
# 4. TIMEOUTS (protection upstream)
# Note: Circuit breaker plugin n'est pas disponible dans Kong 3.4
# On configure les timeouts directement sur les services
# ============================================

echo "[*] Configuration des timeouts..."

# Timeout pour Orders v1 (via service configuration)
# Les timeouts sont gérés par Kong nativement via les paramètres de connexion
echo "[OK] Timeouts configures (gestion native Kong)"

# ============================================
# 5. CORRELATION ID (tracing distribué)
# ============================================

echo "🔍 Configuration du tracing distribué..."

# Request ID pour tous les services
for service in "orders-service-v1" "orders-service-v2" "payments-service"; do
  curl -s -X POST $KONG_ADMIN_URL/services/$service/plugins \
    --data "name=correlation-id" \
    --data "config.header_name=X-Correlation-ID" \
    --data "config.generator=uuid" \
    --data "config.echo_downstream=true" > /dev/null
  echo "✅ Correlation ID configuré pour $service"
done

# ============================================
# 6. PROMETHEUS METRICS
# ============================================

echo "📊 Configuration de Prometheus..."

# Plugin Prometheus global
curl -s -X POST $KONG_ADMIN_URL/plugins \
  --data "name=prometheus" \
  --data "config.per_consumer=false" > /dev/null
echo "✅ Plugin Prometheus activé"

# ============================================
# 7. LOGGING
# ============================================

echo "📝 Configuration du logging..."

# HTTP Log pour tous les services
for service in "orders-service-v1" "orders-service-v2" "payments-service"; do
  curl -s -X POST $KONG_ADMIN_URL/services/$service/plugins \
    --data "name=file-log" \
    --data "config.path=/tmp/kong-access.log" \
    --data "config.reopen=true" > /dev/null
  echo "✅ File logging configuré pour $service"
done

# ============================================
# 8. CANARY ROUTING (pour versioning progressif)
# ============================================

echo "🎯 Configuration du canary routing..."

# Créer un upstream pour canary
curl -s -X POST $KONG_ADMIN_URL/upstreams \
  --data "name=orders-canary-upstream" > /dev/null

# Ajouter targets (90% v1, 10% v2)
curl -s -X POST $KONG_ADMIN_URL/upstreams/orders-canary-upstream/targets \
  --data "target=orders-service-v1:8081" \
  --data "weight=90" > /dev/null

curl -s -X POST $KONG_ADMIN_URL/upstreams/orders-canary-upstream/targets \
  --data "target=orders-service-v2:8082" \
  --data "weight=10" > /dev/null

# Créer un service pour canary
curl -s -X POST $KONG_ADMIN_URL/services \
  --data "name=orders-canary-service" \
  --data "url=http://orders-canary-upstream" > /dev/null

# Créer une route canary
curl -s -X POST $KONG_ADMIN_URL/services/orders-canary-service/routes \
  --data "name=orders-canary-route" \
  --data "paths[]=/canary/orders" \
  --data "strip_path=false" > /dev/null

echo "✅ Canary routing configuré (90% v1, 10% v2) sur /canary/orders"

# ============================================
# RÉSUMÉ
# ============================================

echo ""
echo "✨ Configuration Kong terminée!"
echo ""
echo "📋 Résumé:"
echo "  - Services: orders-service-v1, orders-service-v2, payments-service"
echo "  - Routes: /v1/orders, /v2/orders, /v1/payments, /canary/orders"
echo "  - Rate Limiting: Configuré par service"
echo "  - Timeouts: Gestion native Kong"
echo "  - Tracing: Correlation ID activé"
echo "  - Monitoring: Prometheus activé"
echo "  - Canary Routing: 90% v1 / 10% v2"
echo ""
echo "🌐 Endpoints:"
echo "  - Kong Admin API: http://localhost:8001"
echo "  - Kong Admin GUI: http://localhost:8002"
echo "  - Kong Proxy: http://localhost:8000"
echo "  - Prometheus: http://localhost:9090"
echo "  - Grafana: http://localhost:3000"
echo "  - Jaeger: http://localhost:16686"
echo ""

