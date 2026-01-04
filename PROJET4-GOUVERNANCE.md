# Projet 4 : Gouvernance API avec API Gateway

## 📋 Vue d'ensemble

Ce projet implémente une architecture complète de gouvernance API utilisant **Kong** comme API Gateway. Il couvre tous les aspects de la gestion et du contrôle des API dans une architecture SOA.

## 🎯 Fonctionnalités implémentées

### 1. Routage dynamique (Service Discovery)

**Description** : L'API Gateway détecte automatiquement le service cible depuis l'URL ou les headers.

**Implémentation** :
- Routes configurées dans Kong basées sur les chemins d'URL
- `/v1/orders` → Service Commande v1
- `/v1/payments` → Service Paiement
- `/v2/orders` → Service Commande v2

**Exemple** :
```bash
# Route vers Orders v1
curl http://localhost:8000/v1/orders

# Route vers Payments
curl http://localhost:8000/v1/payments
```

**Configuration** : Routes définies dans `kong/configure-kong.sh`

### 2. Versioning d'API

**Description** : Permet la coexistence de plusieurs versions des API.

**Implémentation** :
- **v1** : Version stable actuelle
  - Endpoint : `/v1/orders`
  - Service : `orders-service-v1:8081`
  
- **v2** : Nouvelle version avec structure JSON améliorée
  - Endpoint : `/v2/orders`
  - Service : `orders-service-v2:8082`
  - Ajout de champs : `paymentMethod`, `currency`

**Exemple** :
```bash
# Version 1
curl http://localhost:8000/v1/orders
# Réponse : Structure JSON v1

# Version 2
curl http://localhost:8000/v2/orders
# Réponse : Structure JSON v2 avec nouveaux champs
```

**Avantages** :
- Migration progressive sans casser les clients existants
- Tests A/B possibles
- Rollback facile en cas de problème

### 3. Canary Routing

**Description** : Déploiement progressif avec distribution du trafic.

**Implémentation** :
- Route `/canary/orders` distribue le trafic :
  - **90%** vers Orders v1 (stable)
  - **10%** vers Orders v2 (nouvelle version)

**Configuration** :
```bash
# Upstream avec poids
orders-service-v1: weight=90
orders-service-v2: weight=10
```

**Exemple** :
```bash
# Faire 10 requêtes et observer la distribution
for i in {1..10}; do
  curl http://localhost:8000/canary/orders/version
done
# Environ 9 requêtes iront vers v1, 1 vers v2
```

**Utilisation** :
- Tester une nouvelle version avec un petit pourcentage de trafic
- Augmenter progressivement le pourcentage si tout va bien
- Rollback immédiat si problème détecté

### 4. Rate Limiting / Throttling

**Description** : Évite la surcharge sur les microservices critiques.

**Configuration par service** :

| Service | Limite par minute | Limite par heure | Limite par |
|---------|-------------------|------------------|------------|
| Orders v1 | 100 req/min | 5000 req/hour | IP |
| Orders v2 | 50 req/min | 2000 req/hour | IP |
| Payments | 30 req/min | 1000 req/hour | IP |

**Implémentation** :
- Plugin Kong `rate-limiting`
- Politique : `local` (en mémoire)
- Limite par : `ip` (adresse IP du client)

**Exemple de test** :
```bash
# Faire plus de 30 requêtes rapidement
for i in {1..35}; do
  curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8000/v1/payments
done
# Les requêtes après la 30ème retourneront 429 Too Many Requests
```

**Réponse en cas de limite atteinte** :
```json
{
  "message": "API rate limit exceeded"
}
```
HTTP Status: `429 Too Many Requests`

**Avantages** :
- Protection contre les attaques DDoS
- Évite la surcharge des services critiques
- Garantit des performances stables

### 5. Circuit Breaker / Retries

**Description** : Protection des services upstream avec retry automatique.

**Configuration** :

| Service | Timeout | Sleep Window | Max Retry | Min Health | Max Health |
|---------|---------|--------------|-----------|-----------|------------|
| Orders v1 | 5000ms | 30s | 60s | 2 | 5 |
| Orders v2 | 5000ms | 30s | 60s | 2 | 5 |
| Payments | 3000ms | 60s | 120s | 2 | 5 |

**Fonctionnement** :
1. **Détection** : Si un service ne répond pas dans le timeout
2. **Retry** : Tentative de retry automatique
3. **Circuit ouvert** : Si plusieurs échecs consécutifs
4. **Sleep window** : Période d'attente avant nouvelle tentative
5. **Circuit fermé** : Retour à la normale si le service récupère

**Implémentation** :
- Plugin Kong `circuit-breaker`
- Détection automatique des pannes
- Retry avec backoff exponentiel

**Avantages** :
- Évite la cascade de pannes
- Protection des ressources
- Récupération automatique

### 6. Observabilité

#### 6.1 Monitoring (Prometheus)

**Métriques collectées** :

**Kong Metrics** :
- `kong_http_requests_total` : Nombre total de requêtes
- `kong_http_latency` : Latence des requêtes (histogram)
- `kong_http_requests_total{code="200"}` : Requêtes réussies
- `kong_http_requests_total{code="429"}` : Requêtes limitées
- `kong_http_requests_total{code="5xx"}` : Erreurs serveur
- `kong_http_requests_total{service="orders-service-v1"}` : Par service

**Service Metrics** (Spring Boot Actuator) :
- `http_server_requests_seconds` : Latence des requêtes
- `jvm_memory_used_bytes` : Utilisation mémoire
- `process_cpu_usage` : Utilisation CPU
- `jvm_gc_pause_seconds` : Pauses GC

**Accès** :
- Prometheus : http://localhost:9090
- Métriques Kong : http://localhost:8001/metrics
- Métriques Services : http://localhost:8081/actuator/prometheus

#### 6.2 Dashboards (Grafana)

**Dashboards disponibles** :
- **Kong API Gateway** : Monitoring complet de Kong
  - Requêtes par seconde
  - Latence (P50, P95, P99)
  - Taux d'erreur
  - Codes de statut HTTP
  - Distribution par service

**Accès** :
- Grafana : http://localhost:3000
- Login : `admin` / `admin`

#### 6.3 Logging

**Logs disponibles** :
- **Kong Access Logs** : Toutes les requêtes passant par Kong
- **Kong Error Logs** : Erreurs et exceptions
- **Service Logs** : Logs des microservices Spring Boot

**Format des logs** :
```
[timestamp] [service] TraceID: [correlation-id] - [message]
```

**Accès** :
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

#### 6.4 Tracing distribué (Jaeger)

**Description** : Suivi des requêtes à travers tous les services.

**Implémentation** :
- **Correlation ID** : Header `X-Correlation-ID` généré automatiquement
- **Propagation** : Le traceId est propagé à tous les services
- **Jaeger** : Collecte et visualisation des traces

**Format du traceId** :
- UUID généré automatiquement par Kong
- Propagé via header `X-Correlation-ID`
- Loggé dans tous les services

**Exemple** :
```bash
# Faire une requête
curl -v http://localhost:8000/v1/orders

# Vérifier le header dans la réponse
# X-Correlation-ID: 550e8400-e29b-41d4-a716-446655440000
```

**Accès** :
- Jaeger UI : http://localhost:16686
- Recherche par traceId, service, opération

**Avantages** :
- Debug facilité des problèmes distribués
- Visualisation du flux de requêtes
- Identification des goulots d'étranglement

### 7. Sécurité intégrée (Préparé)

**Architecture préparée pour** :
- **JWT OIDC** (Projet 5) : Authentification via plugins Kong
- **OAuth2 / OPA** (Projet 6) : Autorisation et politiques

**Avantages** :
- Les microservices n'ont pas besoin de gérer l'authentification
- Centralisation de la sécurité dans l'API Gateway
- Séparation des responsabilités

## 🔧 Configuration détaillée

### Services Kong

Les services sont configurés avec :
- **URL** : Point d'accès au microservice
- **Health checks** : Vérification de disponibilité
- **Timeouts** : Gestion des timeouts

### Routes Kong

Les routes sont configurées avec :
- **Paths** : Chemins d'URL à matcher
- **Strip path** : Conservation du chemin original
- **Methods** : Méthodes HTTP autorisées (GET, POST, etc.)

### Plugins Kong

**Plugins activés** :
1. **rate-limiting** : Limitation du débit
2. **circuit-breaker** : Protection contre les pannes
3. **correlation-id** : Génération et propagation du traceId
4. **prometheus** : Export des métriques
5. **file-log** : Logging des requêtes

## 📊 Métriques et KPIs

### Métriques clés à surveiller

1. **Throughput** :
   - Requêtes par seconde par service
   - Requêtes totales par jour

2. **Latence** :
   - P50 (médiane)
   - P95 (95ème percentile)
   - P99 (99ème percentile)

3. **Erreurs** :
   - Taux d'erreur 4xx
   - Taux d'erreur 5xx
   - Taux de timeouts

4. **Rate Limiting** :
   - Nombre de requêtes limitées (429)
   - Distribution par service

5. **Circuit Breaker** :
   - Nombre d'ouvertures de circuit
   - Temps de récupération

## 🧪 Tests et validation

### Tests de routage

```bash
# Test routage v1
curl http://localhost:8000/v1/orders

# Test routage v2
curl http://localhost:8000/v2/orders

# Test routage payments
curl http://localhost:8000/v1/payments
```

### Tests de versioning

```bash
# Vérifier la version
curl http://localhost:8000/v1/orders/version
curl http://localhost:8000/v2/orders/version
```

### Tests de rate limiting

```bash
# Faire 35 requêtes rapidement
for i in {1..35}; do
  curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8000/v1/payments
done
# Observer les 429 après la 30ème requête
```

### Tests de canary routing

```bash
# Faire 20 requêtes et observer la distribution
for i in {1..20}; do
  curl -s http://localhost:8000/canary/orders/version | jq -r '.version'
done
# Environ 18 v1, 2 v2
```

### Tests de tracing

```bash
# Faire une requête et vérifier le correlation ID
curl -v http://localhost:8000/v1/orders 2>&1 | grep -i correlation
```

## 📈 Évolutions possibles

1. **Service Discovery avancé** :
   - Intégration avec Consul
   - Intégration avec Kubernetes DNS

2. **Rate Limiting avancé** :
   - Par utilisateur (avec authentification)
   - Par clé API
   - Quotas personnalisés

3. **Monitoring avancé** :
   - Alertes Prometheus
   - Dashboards personnalisés
   - Intégration avec PagerDuty/Slack

4. **Sécurité** :
   - JWT OIDC (Projet 5)
   - OAuth2 / OPA (Projet 6)
   - WAF (Web Application Firewall)

5. **Performance** :
   - Cache des réponses
   - Compression
   - Load balancing avancé

## 🔗 Références

- [Documentation Kong](https://docs.konghq.com/)
- [Kong Plugins](https://docs.konghq.com/hub/)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)
- [Jaeger Documentation](https://www.jaegertracing.io/docs/)

