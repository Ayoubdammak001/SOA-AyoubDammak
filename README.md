# Projet 4 : Gouvernance API avec API Gateway

Ce projet implémente une architecture de gouvernance API complète utilisant **Kong** comme API Gateway pour gérer le routage, le versioning, les quotas, le monitoring et les politiques de sécurité.

## 🎯 Objectifs

- **Routage dynamique** : Découverte automatique des services et routage basé sur les URLs
- **Versioning d'API** : Coexistence de plusieurs versions (v1, v2) avec canary routing
- **Rate Limiting / Quotas** : Protection contre la surcharge par service, utilisateur ou IP
- **Circuit Breaker** : Protection des services upstream avec retry automatique
- **Monitoring** : Métriques, logs et traces centralisés via Prometheus, Grafana et Jaeger
- **Sécurité** : Authentification JWT et autorisation OAuth2 (préparé pour projets 5 et 6)
- **Tracing distribué** : Propagation de traceId pour le suivi des requêtes

## 🏗️ Architecture

```
┌─────────────┐
│   Client    │
└──────┬──────┘
       │
       ▼
┌─────────────────────────────────────┐
│      Kong API Gateway (8000)       │
│  ┌───────────────────────────────┐  │
│  │  Routing / Versioning         │  │
│  │  Rate Limiting                │  │
│  │  Circuit Breaker               │  │
│  │  Correlation ID                │  │
│  │  Prometheus Metrics            │  │
│  └───────────────────────────────┘  │
└──────┬──────────────────┬───────────┘
       │                  │
       ▼                  ▼
┌─────────────┐   ┌─────────────┐
│ Orders v1   │   │ Orders v2   │
│  (8081)     │   │  (8082)      │
└─────────────┘   └─────────────┘
       │
       ▼
┌─────────────┐
│ Payments    │
│  (8083)     │
└─────────────┘
```

## 📦 Composants

### Services

1. **Kong API Gateway** (port 8000)
   - Proxy API
   - Admin API (8001)
   - Admin GUI (8002)

2. **Orders Service v1** (port 8081)
   - Version 1 de l'API de commandes

3. **Orders Service v2** (port 8082)
   - Version 2 de l'API de commandes (nouvelle structure)

4. **Payments Service** (port 8083)
   - Service de gestion des paiements

### Monitoring & Observabilité

- **Prometheus** (port 9090) : Collecte des métriques
- **Grafana** (port 3000) : Dashboards de visualisation
- **Jaeger** (port 16686) : Tracing distribué

### Base de données

- **PostgreSQL** : Base de données pour Kong (configuration, plugins)

## 🚀 Démarrage rapide

### Prérequis

- Docker et Docker Compose
- Java 17+ (pour build local des services)
- Maven 3.9+ (pour build local)

### Installation

1. **Cloner et naviguer dans le projet**
```bash
cd SOA-AyoubDammak
```

2. **Démarrer tous les services**
```bash
docker-compose up -d
```

3. **Attendre que tous les services soient prêts** (environ 30-60 secondes)

4. **Configurer Kong**
   
   **Sur Linux/Mac :**
   ```bash
   chmod +x kong/configure-kong.sh
   ./kong/configure-kong.sh
   ```
   
   **Sur Windows (PowerShell) :**
   ```powershell
   .\kong\configure-kong.ps1
   ```

5. **Vérifier que tout fonctionne**
```bash
# Tester l'API Gateway
curl http://localhost:8000/v1/orders

# Vérifier les métriques Prometheus
curl http://localhost:9090/metrics

# Accéder à Grafana
# http://localhost:3000 (admin/admin)
```

## 📡 Endpoints API

### Via API Gateway (Kong)

Toutes les requêtes passent par Kong sur le port **8000** :

- **Orders v1** : `http://localhost:8000/v1/orders`
- **Orders v2** : `http://localhost:8000/v2/orders`
- **Payments** : `http://localhost:8000/v1/payments`
- **Canary Routing** : `http://localhost:8000/canary/orders` (90% v1, 10% v2)

### Accès direct aux services (pour debug)

- Orders v1 : `http://localhost:8081/orders`
- Orders v2 : `http://localhost:8082/orders`
- Payments : `http://localhost:8083/payments`

## 🔧 Fonctionnalités

### 1. Routage dynamique

Kong route automatiquement les requêtes vers les services appropriés :

```bash
# Route vers Orders v1
curl http://localhost:8000/v1/orders

# Route vers Orders v2
curl http://localhost:8000/v2/orders

# Route vers Payments
curl http://localhost:8000/v1/payments
```

### 2. Versioning

Les versions coexistent et peuvent être appelées indépendamment :

- `/v1/orders` → Service Orders v1
- `/v2/orders` → Service Orders v2 (nouvelle structure JSON)

### 3. Rate Limiting

Limites configurées par service :

- **Orders v1** : 100 requêtes/minute par IP
- **Orders v2** : 50 requêtes/minute par IP
- **Payments** : 30 requêtes/minute par IP

Tester le rate limiting :
```bash
# Faire plus de 30 requêtes rapidement
for i in {1..35}; do curl http://localhost:8000/v1/payments; done
# Les dernières requêtes retourneront 429 Too Many Requests
```

### 4. Circuit Breaker

Protection automatique contre les pannes :

- Détection des timeouts (> 5s pour Orders, > 3s pour Payments)
- Retry automatique avec backoff
- Ouverture du circuit après plusieurs échecs

### 5. Tracing distribué

Chaque requête reçoit un `X-Correlation-ID` unique qui est propagé à tous les services :

```bash
curl -v http://localhost:8000/v1/orders
# Vérifier le header X-Correlation-ID dans la réponse
```

### 6. Monitoring

#### Prometheus
- URL : http://localhost:9090
- Métriques Kong : `/metrics` endpoint
- Métriques Services : `/actuator/prometheus`

#### Grafana
- URL : http://localhost:3000
- Login : `admin` / `admin`
- Dashboards pré-configurés pour Kong et les services

#### Jaeger
- URL : http://localhost:16686
- Interface de visualisation des traces

## 📊 Métriques disponibles

### Kong Metrics

- `kong_http_requests_total` : Nombre total de requêtes
- `kong_http_latency` : Latence des requêtes
- `kong_http_requests_total{code="200"}` : Requêtes réussies
- `kong_http_requests_total{code="429"}` : Requêtes limitées
- `kong_http_requests_total{code="5xx"}` : Erreurs serveur

### Service Metrics (Spring Boot Actuator)

- `http_server_requests_seconds` : Latence des requêtes
- `jvm_memory_used_bytes` : Utilisation mémoire
- `process_cpu_usage` : Utilisation CPU

## 🔍 Vérification et tests

### Test du routage

```bash
# Test Orders v1
curl http://localhost:8000/v1/orders

# Test Orders v2
curl http://localhost:8000/v2/orders

# Test Payments
curl http://localhost:8000/v1/payments
```

### Test du versioning

```bash
# Vérifier la version dans la réponse
curl http://localhost:8000/v1/orders/version
curl http://localhost:8000/v2/orders/version
```

### Test du rate limiting

```bash
# Faire plusieurs requêtes rapides
for i in {1..35}; do 
  echo "Request $i:"
  curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8000/v1/payments
done
```

### Test du canary routing

```bash
# Faire plusieurs requêtes et observer la distribution
for i in {1..20}; do 
  curl -s http://localhost:8000/canary/orders/version | jq
done
```

### Vérifier les logs

```bash
# Logs Kong
docker logs kong-gateway

# Logs Orders v1
docker logs orders-service-v1

# Logs Orders v2
docker logs orders-service-v2

# Logs Payments
docker logs payments-service
```

## 🛠️ Configuration Kong

### Admin API

- URL : http://localhost:8001
- Documentation : http://localhost:8001/docs

### Admin GUI

- URL : http://localhost:8002
- Interface graphique pour gérer les services, routes et plugins

### Vérifier la configuration

```bash
# Lister les services
curl http://localhost:8001/services | jq

# Lister les routes
curl http://localhost:8001/routes | jq

# Lister les plugins
curl http://localhost:8001/plugins | jq
```

## 📝 Structure du projet

```
SOA-AyoubDammak/
├── docker-compose.yml          # Orchestration de tous les services
├── kong/
│   ├── configure-kong.sh      # Script de configuration Kong (Linux/Mac)
│   └── configure-kong.ps1      # Script de configuration Kong (Windows)
├── services/
│   ├── orders-service/        # Service Orders (v1 et v2)
│   │   ├── src/
│   │   ├── pom.xml
│   │   └── Dockerfile
│   └── payments-service/       # Service Payments
│       ├── src/
│       ├── pom.xml
│       └── Dockerfile
├── monitoring/
│   ├── prometheus.yml          # Configuration Prometheus
│   └── grafana/
│       ├── datasources/        # Configuration datasources Grafana
│       └── dashboards/         # Dashboards Grafana
└── README.md                   # Cette documentation
```

## 🔐 Sécurité (Préparé pour projets 5 et 6)

L'architecture est préparée pour intégrer :

- **JWT OIDC** (Projet 5) : Authentification via plugins Kong
- **OAuth2 / OPA** (Projet 6) : Autorisation et politiques

Les microservices n'ont pas besoin de gérer l'authentification eux-mêmes, Kong centralise cette fonctionnalité.

## 🐛 Dépannage

### Kong ne démarre pas

```bash
# Vérifier les logs
docker logs kong-gateway

# Vérifier que PostgreSQL est prêt
docker logs kong-database

# Redémarrer Kong
docker-compose restart kong
```

### Services non accessibles

```bash
# Vérifier que les services sont démarrés
docker ps

# Vérifier les logs
docker logs orders-service-v1
docker logs orders-service-v2
docker logs payments-service
```

### Rate limiting trop restrictif

Modifier les limites dans `kong/configure-kong.sh` ou via l'Admin API :

```bash
# Lister les plugins de rate limiting
curl http://localhost:8001/plugins?name=rate-limiting | jq
```

## 📚 Ressources

- [Documentation Kong](https://docs.konghq.com/)
- [Kong Admin API](https://docs.konghq.com/gateway/latest/admin-api/)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)

## 👤 Auteur

Ayoub Dammak 

## 📄 Licence

Ce projet est un projet académique.

