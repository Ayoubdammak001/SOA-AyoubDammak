#!/bin/bash

echo "🚀 Démarrage de l'architecture API Gateway..."

# Vérifier que Docker est installé
if ! command -v docker &> /dev/null; then
    echo "❌ Docker n'est pas installé. Veuillez installer Docker d'abord."
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose n'est pas installé. Veuillez installer Docker Compose d'abord."
    exit 1
fi

# Démarrer les services
echo "📦 Démarrage des services Docker..."
docker-compose up -d

# Attendre que les services soient prêts
echo "⏳ Attente que les services soient prêts..."
sleep 30

# Vérifier que Kong est prêt
echo "🔍 Vérification de Kong..."
until curl -s http://localhost:8001 > /dev/null; do
    echo "   En attente de Kong..."
    sleep 5
done

echo "✅ Kong est prêt!"

# Configurer Kong
echo "⚙️  Configuration de Kong..."
chmod +x kong/configure-kong.sh
./kong/configure-kong.sh

echo ""
echo "✨ Architecture démarrée avec succès!"
echo ""
echo "🌐 Endpoints disponibles:"
echo "  - Kong Proxy: http://localhost:8000"
echo "  - Kong Admin API: http://localhost:8001"
echo "  - Kong Admin GUI: http://localhost:8002"
echo "  - Prometheus: http://localhost:9090"
echo "  - Grafana: http://localhost:3000 (admin/admin)"
echo "  - Jaeger: http://localhost:16686"
echo ""
echo "📡 Testez l'API:"
echo "  curl http://localhost:8000/v1/orders"
echo "  curl http://localhost:8000/v2/orders"
echo "  curl http://localhost:8000/v1/payments"
echo ""

