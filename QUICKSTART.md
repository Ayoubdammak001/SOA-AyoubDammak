# Guide de démarrage rapide

## 🚀 Démarrage en 5 minutes

### Étape 1 : Démarrer les services

**Windows (PowerShell)** :
```powershell
.\start.ps1
```

**Linux/Mac** :
```bash
chmod +x start.sh
./start.sh
```

**Ou manuellement** :
```bash
docker-compose up -d
```

### Étape 2 : Attendre que les services soient prêts

Attendez environ 30-60 secondes que tous les services démarrent.

### Étape 3 : Configurer Kong

**Windows (PowerShell)** :
```powershell
.\kong\configure-kong.ps1
```

**Linux/Mac** :
```bash
chmod +x kong/configure-kong.sh
./kong/configure-kong.sh
```

### Étape 4 : Tester l'API

```bash
# Test simple
curl http://localhost:8000/v1/orders

# Test avec jq (si installé)
curl http://localhost:8000/v1/orders | jq
```

## ✅ Vérification

### Vérifier que tout fonctionne

1. **Kong Admin API** : http://localhost:8001
2. **Kong Admin GUI** : http://localhost:8002
3. **Prometheus** : http://localhost:9090
4. **Grafana** : http://localhost:3000 (admin/admin)
5. **Jaeger** : http://localhost:16686

### Tests rapides

```bash
# Orders v1
curl http://localhost:8000/v1/orders

# Orders v2
curl http://localhost:8000/v2/orders

# Payments
curl http://localhost:8000/v1/payments

# Version
curl http://localhost:8000/v1/orders/version
```

## 🛑 Arrêt

**Windows (PowerShell)** :
```powershell
.\stop.ps1
```

**Linux/Mac** :
```bash
./stop.sh
```

**Ou manuellement** :
```bash
docker-compose down
```

## 🐛 Problèmes courants

### Kong ne démarre pas

```bash
# Vérifier les logs
docker logs kong-gateway

# Vérifier PostgreSQL
docker logs kong-database

# Redémarrer
docker-compose restart kong
```

### Services non accessibles

```bash
# Vérifier que les services tournent
docker ps

# Vérifier les logs
docker logs orders-service-v1
docker logs orders-service-v2
docker logs payments-service
```

### Rate limiting trop restrictif

Modifier les limites dans `kong/configure-kong.sh` ou via l'Admin API.

## 📚 Documentation complète

Voir [README.md](README.md) pour la documentation complète.

