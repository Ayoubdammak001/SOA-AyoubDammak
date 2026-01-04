# Guide de démarrage étape par étape

## 📋 Prérequis

Avant de commencer, assurez-vous d'avoir installé :

1. **Docker Desktop** (ou Docker + Docker Compose)
   - Télécharger depuis : https://www.docker.com/products/docker-desktop
   - Vérifier l'installation : `docker --version`
   - Vérifier Docker Compose : `docker-compose --version`

2. **Java 17+** (optionnel, pour build local)
   - Télécharger depuis : https://adoptium.net/

3. **Maven 3.9+** (optionnel, pour build local)
   - Télécharger depuis : https://maven.apache.org/download.cgi

## 🚀 Étape 1 : Ouvrir un terminal

### Windows
- Ouvrir **PowerShell** ou **Invite de commandes**
- Naviguer vers le dossier du projet :
```powershell
cd C:\Users\Lenovo\Desktop\SOA-AyoubDammak
```

### Linux/Mac
- Ouvrir un terminal
- Naviguer vers le dossier du projet :
```bash
cd ~/Desktop/SOA-AyoubDammak
```

## 🚀 Étape 2 : Vérifier Docker

Vérifiez que Docker fonctionne :

```powershell
# Windows PowerShell
docker --version
docker-compose --version
```

```bash
# Linux/Mac
docker --version
docker-compose --version
```

**Si Docker n'est pas installé ou ne fonctionne pas :**
- Installez Docker Desktop
- Démarrez Docker Desktop
- Attendez que Docker soit complètement démarré (icône Docker dans la barre des tâches)

## 🚀 Étape 3 : Démarrer les services

### Option A : Script automatique (Recommandé)

#### Windows (PowerShell)
```powershell
.\start.ps1
```

#### Linux/Mac
```bash
chmod +x start.sh
./start.sh
```

### Option B : Commande manuelle

```bash
docker-compose up -d
```

**Ce que cette commande fait :**
- Démarre PostgreSQL (base de données pour Kong)
- Démarre Kong (API Gateway)
- Démarre les microservices (Orders v1, Orders v2, Payments)
- Démarre Prometheus (monitoring)
- Démarre Grafana (dashboards)
- Démarre Jaeger (tracing)

**Temps d'attente :** Environ 30-60 secondes

## 🚀 Étape 4 : Vérifier que les services sont démarrés

Vérifiez que tous les conteneurs sont en cours d'exécution :

```bash
docker ps
```

Vous devriez voir 8 conteneurs :
- `kong-database`
- `kong-migration`
- `kong-gateway`
- `orders-service-v1`
- `orders-service-v2`
- `payments-service`
- `prometheus`
- `grafana`
- `jaeger`

**Si un conteneur ne démarre pas :**
```bash
# Voir les logs
docker logs <nom-du-conteneur>

# Exemple
docker logs kong-gateway
docker logs orders-service-v1
```

## 🚀 Étape 5 : Attendre que Kong soit prêt

Attendez environ 30 secondes que Kong soit complètement initialisé.

Vérifiez que Kong répond :

```bash
# Windows PowerShell
Invoke-WebRequest -Uri "http://localhost:8001" -UseBasicParsing

# Linux/Mac
curl http://localhost:8001
```

**Si vous obtenez une réponse (même une erreur), Kong est prêt !**

## 🚀 Étape 6 : Configurer Kong

Cette étape configure les routes, plugins et politiques dans Kong.

### Windows (PowerShell)
```powershell
.\kong\configure-kong.ps1
```

### Linux/Mac
```bash
chmod +x kong/configure-kong.sh
./kong/configure-kong.sh
```

**Ce que cette étape fait :**
- Crée les services (orders-service-v1, orders-service-v2, payments-service)
- Crée les routes (/v1/orders, /v2/orders, /v1/payments)
- Configure le rate limiting
- Configure le circuit breaker
- Configure le tracing (Correlation ID)
- Configure Prometheus
- Configure le canary routing

**Temps d'exécution :** Environ 10-20 secondes

**Vous devriez voir :**
```
[*] Configuration de Kong API Gateway...
[*] Attente de Kong...
[OK] Kong est pret!
[*] Creation des services...
[OK] Service orders-service-v1 cree
[OK] Service orders-service-v2 cree
[OK] Service payments-service cree
...
[OK] Configuration Kong terminee!
```

## 🚀 Étape 7 : Tester l'API

### Test simple

#### Windows (PowerShell)
```powershell
Invoke-RestMethod -Uri "http://localhost:8000/v1/orders" -Method Get
```

#### Linux/Mac
```bash
curl http://localhost:8000/v1/orders
```

**Résultat attendu :** Liste JSON des commandes

### Tests complets

#### Windows (PowerShell)
```powershell
.\test-api.ps1
```

#### Linux/Mac
```bash
chmod +x test-api.sh
./test-api.sh
```

### Tests manuels

```bash
# Test Orders v1
curl http://localhost:8000/v1/orders

# Test Orders v2
curl http://localhost:8000/v2/orders

# Test Payments
curl http://localhost:8000/v1/payments

# Test Version
curl http://localhost:8000/v1/orders/version
curl http://localhost:8000/v2/orders/version

# Test Canary Routing
curl http://localhost:8000/canary/orders/version
```

## 🚀 Étape 8 : Accéder aux interfaces

### Kong Admin API
- **URL :** http://localhost:8001
- **Utilisation :** API pour gérer Kong
- **Test :** Ouvrir dans le navigateur ou `curl http://localhost:8001`

### Kong Admin GUI
- **URL :** http://localhost:8002
- **Utilisation :** Interface graphique pour gérer Kong
- **Test :** Ouvrir dans le navigateur

### Prometheus
- **URL :** http://localhost:9090
- **Utilisation :** Visualiser les métriques
- **Test :** Ouvrir dans le navigateur, aller dans "Status" > "Targets"

### Grafana
- **URL :** http://localhost:3000
- **Login :** `admin` / `admin`
- **Utilisation :** Dashboards de monitoring
- **Test :** Se connecter et explorer les dashboards

### Jaeger
- **URL :** http://localhost:16686
- **Utilisation :** Visualiser les traces distribuées
- **Test :** Ouvrir dans le navigateur, rechercher des traces

## ✅ Vérification finale

Vérifiez que tout fonctionne :

1. **Services démarrés :**
   ```bash
   docker ps
   ```
   Tous les conteneurs doivent être "Up"

2. **Kong répond :**
   ```bash
   curl http://localhost:8001
   ```

3. **API fonctionne :**
   ```bash
   curl http://localhost:8000/v1/orders
   ```

4. **Prometheus collecte :**
   - Ouvrir http://localhost:9090
   - Aller dans "Status" > "Targets"
   - Tous les targets doivent être "UP"

5. **Grafana accessible :**
   - Ouvrir http://localhost:3000
   - Se connecter avec admin/admin

## 🛑 Arrêter l'application

### Option A : Script automatique

#### Windows (PowerShell)
```powershell
.\stop.ps1
```

#### Linux/Mac
```bash
./stop.sh
```

### Option B : Commande manuelle
```bash
docker-compose down
```

**Pour supprimer aussi les volumes (données) :**
```bash
docker-compose down -v
```

## 🐛 Problèmes courants et solutions

### Problème 1 : Docker ne démarre pas

**Symptôme :** `docker: command not found`

**Solution :**
- Installer Docker Desktop
- Redémarrer le terminal
- Vérifier que Docker Desktop est démarré

### Problème 2 : Port déjà utilisé

**Symptôme :** `Bind for 0.0.0.0:8000 failed: port is already allocated`

**Solution :**
```bash
# Trouver le processus qui utilise le port
# Windows
netstat -ano | findstr :8000

# Linux/Mac
lsof -i :8000

# Arrêter le processus ou changer le port dans docker-compose.yml
```

### Problème 3 : Kong ne démarre pas

**Symptôme :** Kong ne répond pas sur le port 8001

**Solution :**
```bash
# Vérifier les logs
docker logs kong-gateway

# Vérifier PostgreSQL
docker logs kong-database

# Redémarrer Kong
docker-compose restart kong
```

### Problème 4 : Services non accessibles

**Symptôme :** Erreur 502 ou connection refused

**Solution :**
```bash
# Vérifier que les services sont démarrés
docker ps

# Vérifier les logs
docker logs orders-service-v1
docker logs orders-service-v2
docker logs payments-service

# Redémarrer les services
docker-compose restart orders-service-v1 orders-service-v2 payments-service
```

### Problème 5 : Rate limiting trop restrictif

**Symptôme :** Erreur 429 Too Many Requests

**Solution :**
- C'est normal ! Le rate limiting fonctionne
- Attendre 1 minute ou modifier les limites dans `kong/configure-kong.ps1`

### Problème 6 : Script PowerShell avec erreur d'encodage

**Symptôme :** Erreur de parsing dans PowerShell

**Solution :**
- Utiliser PowerShell 5.1 ou supérieur
- Ou utiliser les commandes manuelles (docker-compose)

## 📚 Commandes utiles

### Voir les logs
```bash
# Logs de tous les services
docker-compose logs

# Logs d'un service spécifique
docker logs kong-gateway
docker logs orders-service-v1

# Logs en temps réel
docker logs -f kong-gateway
```

### Redémarrer un service
```bash
docker-compose restart <nom-du-service>
# Exemple
docker-compose restart orders-service-v1
```

### Reconstruire les images
```bash
docker-compose build
docker-compose up -d
```

### Voir l'utilisation des ressources
```bash
docker stats
```

### Nettoyer
```bash
# Arrêter et supprimer les conteneurs
docker-compose down

# Arrêter, supprimer les conteneurs et les volumes
docker-compose down -v

# Supprimer les images
docker-compose down --rmi all
```

## 🎯 Checklist de démarrage

- [ ] Docker installé et démarré
- [ ] Terminal ouvert dans le bon dossier
- [ ] `docker-compose up -d` exécuté
- [ ] Tous les conteneurs sont "Up" (`docker ps`)
- [ ] Kong répond sur le port 8001
- [ ] Script de configuration Kong exécuté
- [ ] Test API réussi (`curl http://localhost:8000/v1/orders`)
- [ ] Prometheus accessible (http://localhost:9090)
- [ ] Grafana accessible (http://localhost:3000)

## 📞 Support

Si vous rencontrez des problèmes :

1. Vérifier les logs : `docker logs <nom-du-conteneur>`
2. Vérifier que tous les ports sont libres
3. Vérifier que Docker a assez de ressources (mémoire, CPU)
4. Consulter la documentation dans `README.md`

## 🎉 Félicitations !

Si vous êtes arrivé jusqu'ici, votre architecture API Gateway est opérationnelle !

Vous pouvez maintenant :
- Tester les différentes routes
- Explorer les métriques dans Prometheus
- Visualiser les dashboards dans Grafana
- Tracer les requêtes dans Jaeger
- Expérimenter avec le rate limiting et le circuit breaker


