# Architecture du Projet 4 : Gouvernance API

## 🏗️ Vue d'ensemble de l'architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        CLIENT                               │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│              KONG API GATEWAY (Port 8000)                   │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  Fonctionnalités :                                   │  │
│  │  • Routage dynamique                                 │  │
│  │  • Versioning (/v1, /v2)                            │  │
│  │  • Rate Limiting (par service/IP)                   │  │
│  │  • Circuit Breaker                                  │  │
│  │  • Correlation ID (tracing)                          │  │
│  │  • Prometheus Metrics                                │  │
│  │  • Logging                                           │  │
│  └──────────────────────────────────────────────────────┘  │
└──────┬──────────────────┬──────────────────┬───────────────┘
       │                  │                  │
       ▼                  ▼                  ▼
┌─────────────┐   ┌─────────────┐   ┌─────────────┐
│ Orders v1   │   │ Orders v2   │   │ Payments    │
│  (8081)     │   │  (8082)      │   │  (8083)     │
│             │   │             │   │             │
│ Spring Boot │   │ Spring Boot │   │ Spring Boot │
│ Actuator    │   │ Actuator    │   │ Actuator    │
└─────────────┘   └─────────────┘   └─────────────┘
       │                  │                  │
       └──────────────────┴──────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│              OBSERVABILITÉ                                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐                  │
│  │Prometheus│  │ Grafana  │  │  Jaeger  │                  │
│  │  (9090)  │  │  (3000)  │  │  (16686) │                  │
│  └──────────┘  └──────────┘  └──────────┘                  │
└─────────────────────────────────────────────────────────────┘
```

## 📦 Composants détaillés

### 1. Kong API Gateway

**Rôle** : Point d'entrée unique pour toutes les requêtes API

**Fonctionnalités** :
- **Routage** : Distribution des requêtes vers les bons services
- **Versioning** : Gestion de plusieurs versions d'API
- **Rate Limiting** : Protection contre la surcharge
- **Circuit Breaker** : Protection contre les pannes
- **Tracing** : Génération et propagation de traceId
- **Monitoring** : Export de métriques Prometheus
- **Logging** : Logs centralisés

**Ports** :
- `8000` : Proxy (point d'entrée)
- `8001` : Admin API
- `8002` : Admin GUI

**Base de données** : PostgreSQL (configuration et plugins)

### 2. Microservices

#### Orders Service v1
- **Port** : 8081
- **Version** : v1
- **Endpoints** :
  - `GET /orders` : Liste des commandes
  - `GET /orders/{id}` : Détails d'une commande
  - `POST /orders` : Créer une commande
  - `GET /orders/version` : Version du service

#### Orders Service v2
- **Port** : 8082
- **Version** : v2
- **Endpoints** : Identiques à v1
- **Différences** : Structure JSON enrichie (paymentMethod, currency)

#### Payments Service
- **Port** : 8083
- **Endpoints** :
  - `GET /payments` : Liste des paiements
  - `GET /payments/{id}` : Détails d'un paiement
  - `POST /payments` : Traiter un paiement

**Technologie** : Spring Boot 3.2.0 avec Actuator

### 3. Observabilité

#### Prometheus
- **Rôle** : Collecte et stockage des métriques
- **Port** : 9090
- **Métriques collectées** :
  - Kong : Requêtes, latence, erreurs
  - Services : Métriques Spring Boot Actuator

#### Grafana
- **Rôle** : Visualisation des métriques
- **Port** : 3000
- **Dashboards** :
  - Kong API Gateway monitoring
  - Métriques par service

#### Jaeger
- **Rôle** : Tracing distribué
- **Port** : 16686
- **Fonctionnalités** :
  - Visualisation des traces
  - Analyse de performance
  - Debug des problèmes distribués

## 🔄 Flux de requête

### Exemple : Requête GET /v1/orders

```
1. Client
   │
   ├─> GET http://localhost:8000/v1/orders
   │
2. Kong API Gateway
   │
   ├─> Génère X-Correlation-ID (UUID)
   ├─> Applique Rate Limiting (vérifie quota)
   ├─> Route vers orders-service-v1 (basé sur /v1/orders)
   ├─> Vérifie Circuit Breaker (service disponible ?)
   ├─> Log la requête
   ├─> Enregistre métriques Prometheus
   │
3. Orders Service v1
   │
   ├─> Reçoit requête avec X-Correlation-ID
   ├─> Log avec traceId
   ├─> Traite la requête
   ├─> Retourne réponse
   │
4. Kong API Gateway
   │
   ├─> Reçoit réponse
   ├─> Ajoute X-Correlation-ID dans headers réponse
   ├─> Log la réponse
   ├─> Met à jour métriques
   │
5. Client
   │
   └─< Réponse JSON + X-Correlation-ID
```

## 🛡️ Politiques de gouvernance

### Rate Limiting

| Service | Limite/minute | Limite/heure | Critère |
|---------|---------------|--------------|---------|
| Orders v1 | 100 | 5000 | Par IP |
| Orders v2 | 50 | 2000 | Par IP |
| Payments | 30 | 1000 | Par IP |

**Comportement** :
- Si limite atteinte → HTTP 429 Too Many Requests
- Headers de réponse incluent : `X-RateLimit-Limit`, `X-RateLimit-Remaining`

### Circuit Breaker

**Configuration** :
- **Timeout** : 3-5 secondes selon le service
- **Sleep Window** : 30-60 secondes
- **Health Checks** : Min 2, Max 5

**États** :
1. **Closed** : Normal, requêtes passent
2. **Open** : Service en panne, requêtes bloquées
3. **Half-Open** : Test de récupération

### Versioning

**Stratégie** : URL-based versioning

- `/v1/orders` → Service v1 (stable)
- `/v2/orders` → Service v2 (nouvelle version)
- `/canary/orders` → Distribution 90% v1 / 10% v2

**Avantages** :
- Coexistence de versions
- Migration progressive
- Rollback facile

## 📊 Métriques clés

### Kong Metrics

- `kong_http_requests_total` : Total des requêtes
- `kong_http_latency_bucket` : Distribution de latence
- `kong_http_requests_total{code="200"}` : Requêtes réussies
- `kong_http_requests_total{code="429"}` : Requêtes limitées
- `kong_http_requests_total{code="5xx"}` : Erreurs serveur

### Service Metrics

- `http_server_requests_seconds` : Latence des requêtes
- `jvm_memory_used_bytes` : Mémoire utilisée
- `process_cpu_usage` : CPU utilisé
- `jvm_gc_pause_seconds` : Pauses garbage collection

## 🔐 Sécurité (Préparé)

L'architecture est préparée pour intégrer :

1. **JWT OIDC** (Projet 5)
   - Authentification centralisée dans Kong
   - Validation des tokens JWT
   - Pas besoin d'authentification dans les microservices

2. **OAuth2 / OPA** (Projet 6)
   - Autorisation basée sur les rôles
   - Politiques d'accès centralisées
   - Intégration avec Open Policy Agent

## 🌐 Service Discovery

**Méthode actuelle** : DNS Docker

Les services se découvrent via les noms de conteneurs Docker :
- `orders-service-v1:8081`
- `orders-service-v2:8082`
- `payments-service:8083`

**Évolutions possibles** :
- Consul pour service discovery avancé
- Kubernetes DNS pour déploiement K8s
- Eureka pour registre de services

## 📈 Scalabilité

### Horizontal Scaling

Les services peuvent être scalés horizontalement :

```yaml
# Exemple avec Docker Compose
orders-service-v1:
  deploy:
    replicas: 3
```

Kong gère automatiquement le load balancing entre les instances.

### Vertical Scaling

Ajustement des ressources par service selon les besoins :
- Orders : Plus de mémoire (gestion de données)
- Payments : Plus de CPU (traitement rapide)

## 🔄 Déploiement

### Développement

```bash
docker-compose up -d
```

### Production

1. **Build des images** :
```bash
docker-compose build
```

2. **Déploiement** :
```bash
docker-compose up -d
```

3. **Configuration Kong** :
```bash
./kong/configure-kong.sh
```

4. **Vérification** :
```bash
./test-api.sh
```

## 🧪 Tests

### Tests unitaires
- Tests des services Spring Boot
- Tests des contrôleurs

### Tests d'intégration
- Tests via l'API Gateway
- Tests de routage
- Tests de versioning

### Tests de charge
- Rate limiting
- Circuit breaker
- Performance sous charge

## 📚 Technologies utilisées

- **API Gateway** : Kong 3.4
- **Base de données** : PostgreSQL 15
- **Microservices** : Spring Boot 3.2.0
- **Monitoring** : Prometheus, Grafana
- **Tracing** : Jaeger
- **Orchestration** : Docker Compose
- **Build** : Maven 3.9

## 🔗 Références

- [Kong Documentation](https://docs.konghq.com/)
- [Spring Boot Actuator](https://docs.spring.io/spring-boot/docs/current/reference/html/actuator.html)
- [Prometheus](https://prometheus.io/docs/)
- [Grafana](https://grafana.com/docs/)
- [Jaeger](https://www.jaegertracing.io/docs/)

