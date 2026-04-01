# 🐳 ENIC Connect — Guide Docker

Ce guide explique comment lancer toute la stack ENIC Connect avec Docker Compose en une seule commande.

---

## Architecture

```
┌──────────────────────────────────────────────────────┐
│                    Docker Network                    │
│                                                      │
│  ┌─────────────┐    ┌─────────────┐    ┌──────────┐ │
│  │   frontend  │───▶│   backend   │───▶│    db    │ │
│  │  nginx:80   │    │  java:8080  │    │ mysql:   │ │
│  │             │    │             │    │  3306    │ │
│  └─────────────┘    └─────────────┘    └──────────┘ │
│       ▲                   ▲                          │
└───────┼───────────────────┼──────────────────────────┘
        │                   │
   Port 80              Port 8080
 (navigateur)         (API directe)
```

- **frontend** : Nginx sert `index.html` et proxy les appels `/api/*` vers le backend
- **backend** : Spring Boot (Java 17) — API REST sur `/api`
- **db** : MySQL 8 avec volume persistant

---

## Prérequis

- [Docker](https://docs.docker.com/get-docker/) ≥ 24
- [Docker Compose](https://docs.docker.com/compose/install/) ≥ 2.20

Vérifier :
```bash
docker --version
docker compose version
```

---

## Démarrage rapide

### 1. Configurer les variables d'environnement

```bash
cp .env.example .env
# Modifier .env si besoin (les valeurs par défaut fonctionnent en local)
```

### 2. Lancer la stack complète

```bash
docker compose up --build
```

L'ordre de démarrage est géré automatiquement :
1. MySQL démarre et attend d'être `healthy`
2. Le backend Spring Boot démarre et se connecte à MySQL
3. Nginx démarre et expose le frontend

### 3. Ouvrir l'application

| URL | Description |
|-----|-------------|
| http://localhost | Frontend (application complète) |
| http://localhost:8080/api/health | Health check du backend |
| http://localhost:3307 | MySQL (accès direct depuis l'hôte) |

**Comptes de démonstration :**
- Étudiant : `ahmed.ben@enic.edu.tn` / `demo123`
- Professeur : `mehdi.cherif@enic.edu.tn` / `demo123`

---

## Commandes utiles

```bash
# Démarrer en arrière-plan
docker compose up -d --build

# Voir les logs en temps réel
docker compose logs -f

# Logs d'un seul service
docker compose logs -f backend

# Arrêter la stack
docker compose down

# Arrêter ET supprimer les données MySQL
docker compose down -v

# Rebuilder uniquement le backend après un changement de code
docker compose up -d --build backend

# Accéder au shell du backend
docker exec -it enic-backend sh

# Accéder à MySQL en ligne de commande
docker exec -it enic-db mysql -u enicuser -penicpassword enicconnect
```

---

## Configuration avancée

### Utiliser la base Aiven (cloud) au lieu du MySQL local

Modifier `.env` :
```env
# Laisser ces variables vides pour ne pas démarrer le service db local
# et configurer le backend avec les credentials Aiven
```

Ou lancer le backend avec le profil `dev` :
```bash
SPRING_PROFILES_ACTIVE=dev docker compose up backend frontend
```

### Variables d'environnement disponibles

| Variable | Défaut | Description |
|----------|--------|-------------|
| `MYSQL_ROOT_PASSWORD` | `rootpassword` | Mot de passe root MySQL |
| `MYSQL_DATABASE` | `enicconnect` | Nom de la base |
| `MYSQL_USER` | `enicuser` | Utilisateur applicatif |
| `MYSQL_PASSWORD` | `enicpassword` | Mot de passe applicatif |

---

## Structure des fichiers Docker

```
enic-complete/
├── docker-compose.yml          ← Orchestration des 3 services
├── .env.example                ← Template des variables d'environnement
├── backend/
│   ├── Dockerfile              ← Build multi-stage Maven + JRE Alpine
│   ├── .dockerignore
│   └── src/main/resources/
│       └── application-docker.properties  ← Profil Spring pour Docker
└── frontend/
    ├── Dockerfile              ← Nginx Alpine
    ├── nginx.conf              ← Config Nginx + proxy /api → backend
    └── index.html              ← SPA (API_BASE adaptatif)
```

---

## Résolution de problèmes

**Le backend ne démarre pas / erreur de connexion DB**
```bash
# Vérifier que MySQL est healthy
docker compose ps
# Attendre ~30s après le démarrage, puis relancer le backend
docker compose restart backend
```

**Port 80 déjà utilisé**
```bash
# Modifier le port dans docker-compose.yml
ports:
  - "8090:80"   # utiliser 8090 à la place
```

**Rebuild après modification du code Java**
```bash
docker compose up -d --build backend
```
