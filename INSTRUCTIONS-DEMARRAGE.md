# Instructions de démarrage - Architecture API Gateway

## ⚠️ IMPORTANT : Différence entre l'application racine et l'architecture complète

### Application racine (ce que vous venez de lancer)
- **Fichier** : `SoaAyoubDammakApplication.java`
- **Statut** : Application Spring Boot vide (squelette)
- **Port** : 8080 (par défaut)
- **Utilisation** : Non utilisée dans ce projet

### Architecture complète (ce que vous devez lancer)
- **Composants** : Kong API Gateway + Microservices + Monitoring
- **Lancement** : Via Docker Compose
- **Ports** : 8000 (Kong), 8081-8083 (Services), 9090 (Prometheus), 3000 (Grafana)

---

## 🚀 DÉMARRAGE DE L'ARCHITECTURE COMPLÈTE

### Étape 1 : Arrêter l'application Spring Boot actuelle

Si vous avez lancé l'application depuis votre IDE :
- Arrêtez l'exécution (bouton Stop dans votre IDE)

### Étape 2 : Ouvrir PowerShell dans le dossier du projet

```powershell
cd C:\Users\Lenovo\Desktop\SOA-AyoubDammak
```

### Étape 3 : Vérifier que Docker est démarré

```powershell
docker --version
docker ps
```

**Si Docker n'est pas démarré :**
- Ouvrir Docker Desktop
- Attendre que Docker soit complètement démarré (icône dans la barre des tâches)

### Étape 4 : Démarrer l'architecture complète

```powershell
.\start.ps1
```

**OU manuellement :**

```powershell
docker-compose up -d
```

**Ce que cette commande fait :**
1. Démarre PostgreSQL (base de données pour Kong)
2. Lance la migration de la base de données Kong
3. Démarre Kong API Gateway (port 8000)
4. Build et démarre Orders Service v1 (port 8081)
5. Build et démarre Orders Service v2 (port 8082)
6. Build et démarre Payments Service (port 8083)
7. Démarre Prometheus (port 9090)
8. Démarre Grafana (port 3000)
9. Démarre Jaeger (port 16686)

**⏳ Temps d'attente :** 2-5 minutes (première fois, car il faut build les images)

### Étape 5 : Vérifier que tous les services sont démarrés

```powershell
docker ps
```

**Vous devriez voir 9 conteneurs :**
```
CONTAINER ID   IMAGE                    STATUS
xxx            kong:3.4                 Up X minutes
xxx            postgres:15-alpine        Up X minutes
xxx            orders-service-v1        Up X minutes
xxx            orders-service-v2        Up X minutes
xxx            payments-service         Up X minutes
xxx            prom/prometheus          Up X minutes
xxx            grafana/grafana          Up X minutes
xxx            jaegertracing/all-in-one Up X minutes
```

### Étape 6 : Attendre que Kong soit prêt

Attendez environ 30-60 secondes, puis vérifiez :

```powershell
Invoke-WebRequest -Uri "http://localhost:8001" -UseBasicParsing
```

**Si vous obtenez une réponse (même une erreur), Kong est prêt !**

### Étape 7 : Configurer Kong

```powershell
.\kong\configure-kong.ps1
```

**Ce que cette étape fait :**
- Crée les services dans Kong
- Configure les routes (/v1/orders, /v2/orders, /v1/payments)
- Configure le rate limiting
- Configure le circuit breaker
- Configure le tracing
- Configure Prometheus
- Configure le canary routing

**Temps d'exécution :** 10-20 secondes

**Résultat attendu :**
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

### Étape 8 : Tester l'API

```powershell
# Test simple
Invoke-RestMethod -Uri "http://localhost:8000/v1/orders" -Method Get

# OU utiliser le script de test complet
.\test-api.ps1
```

**Résultat attendu :** Liste JSON des commandes

---

## ✅ VÉRIFICATION COMPLÈTE

### 1. Vérifier les conteneurs
```powershell
docker ps
```
→ Tous doivent être "Up"

### 2. Vérifier Kong
```powershell
Invoke-WebRequest -Uri "http://localhost:8001" -UseBasicParsing
```
→ Doit retourner une réponse

### 3. Tester l'API
```powershell
Invoke-RestMethod -Uri "http://localhost:8000/v1/orders" -Method Get
```
→ Doit retourner des données JSON

### 4. Vérifier Prometheus
Ouvrir dans le navigateur : http://localhost:9090
→ Doit afficher l'interface Prometheus

### 5. Vérifier Grafana
Ouvrir dans le navigateur : http://localhost:3000
→ Login : `admin` / `admin`

---

## 🎯 ENDPOINTS DISPONIBLES

Une fois tout démarré, vous pouvez accéder à :

### API Gateway (via Kong)
- **Orders v1** : http://localhost:8000/v1/orders
- **Orders v2** : http://localhost:8000/v2/orders
- **Payments** : http://localhost:8000/v1/payments
- **Canary** : http://localhost:8000/canary/orders

### Interfaces d'administration
- **Kong Admin API** : http://localhost:8001
- **Kong Admin GUI** : http://localhost:8002
- **Prometheus** : http://localhost:9090
- **Grafana** : http://localhost:3000 (admin/admin)
- **Jaeger** : http://localhost:16686

### Services directs (pour debug)
- **Orders v1** : http://localhost:8081/orders
- **Orders v2** : http://localhost:8082/orders
- **Payments** : http://localhost:8083/payments

---

## 🐛 PROBLÈMES COURANTS

### Problème : "Port already in use"

**Solution :**
```powershell
# Trouver le processus qui utilise le port
netstat -ano | findstr :8000

# Arrêter l'application qui utilise le port
# OU changer le port dans docker-compose.yml
```

### Problème : "Cannot connect to Docker daemon"

**Solution :**
- Vérifier que Docker Desktop est démarré
- Redémarrer Docker Desktop
- Vérifier que Docker est en cours d'exécution : `docker ps`

### Problème : Les services ne démarrent pas

**Solution :**
```powershell
# Voir les logs
docker logs kong-gateway
docker logs orders-service-v1

# Redémarrer un service
docker-compose restart orders-service-v1
```

### Problème : Kong ne répond pas

**Solution :**
```powershell
# Vérifier les logs
docker logs kong-gateway

# Vérifier PostgreSQL
docker logs kong-database

# Redémarrer Kong
docker-compose restart kong
```

### Problème : Build des services échoue

**Solution :**
```powershell
# Rebuild les images
docker-compose build --no-cache

# Redémarrer
docker-compose up -d
```

---

## 🛑 ARRÊT DE L'ARCHITECTURE

```powershell
.\stop.ps1
```

**OU manuellement :**
```powershell
docker-compose down
```

**Pour supprimer aussi les données :**
```powershell
docker-compose down -v
```

---

## 📊 COMMANDES UTILES

### Voir les logs
```powershell
# Tous les services
docker-compose logs

# Un service spécifique
docker logs kong-gateway
docker logs orders-service-v1 -f  # -f pour suivre en temps réel
```

### Redémarrer un service
```powershell
docker-compose restart orders-service-v1
```

### Rebuild les images
```powershell
docker-compose build
docker-compose up -d
```

### Voir l'utilisation des ressources
```powershell
docker stats
```

### Nettoyer complètement
```powershell
# Arrêter et supprimer les conteneurs
docker-compose down

# Arrêter, supprimer les conteneurs et les volumes
docker-compose down -v

# Supprimer aussi les images
docker-compose down --rmi all
```

---

## 📝 RÉSUMÉ RAPIDE

```powershell
# 1. Démarrer
.\start.ps1

# 2. Attendre 30-60 secondes

# 3. Configurer Kong
.\kong\configure-kong.ps1

# 4. Tester
Invoke-RestMethod -Uri "http://localhost:8000/v1/orders" -Method Get

# 5. Arrêter
.\stop.ps1
```

---

## 🎉 C'EST TOUT !

Votre architecture API Gateway est maintenant opérationnelle !

Vous pouvez maintenant :
- ✅ Tester les différentes routes API
- ✅ Explorer les métriques dans Prometheus
- ✅ Visualiser les dashboards dans Grafana
- ✅ Tracer les requêtes dans Jaeger
- ✅ Expérimenter avec le rate limiting et le circuit breaker

