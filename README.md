# ENIC Connect v2.0 — Plateforme Académique Intelligente

Interface futuriste cyber-tech pour l'École Nationale d'Ingénieurs de Carthage.

---

## Architecture

```
enic-connect/
├── frontend/
│   └── index.html           ← SPA complète (HTML + CSS + JS vanilla)
└── backend/
    ├── pom.xml               ← Spring Boot 2.7 + MySQL + H2 + Lombok
    └── src/main/
        ├── resources/
        │   ├── application.properties         ← Prod (Aiven MySQL)
        │   ├── application-local.properties   ← Local (H2 in-memory)
        │   └── application-dev.properties     ← Dev (Aiven MySQL direct)
        └── java/com/enicconnect/
            ├── config/      ← Security, CORS, DB initializer
            ├── controller/  ← REST endpoints
            ├── dto/         ← Request/Response objects
            ├── model/       ← JPA Entities
            ├── repository/  ← Spring Data JPA
            └── service/     ← Business logic
```

---

## Demarrage Rapide

### Option A - Local (H2, sans Aiven)

```bash
cd backend
./mvnw spring-boot:run -Dspring-boot.run.profiles=local
```
API : http://localhost:8080/api  
H2 Console : http://localhost:8080/api/h2-console

### Option B - Avec Aiven MySQL (cloud)

```bash
cd backend
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
```

### Option C - Variables d'environnement (prod)

```bash
export DB_URL="jdbc:mysql://mysql-abef128-enicar-b07c.e.aivencloud.com:18087/defaultdb?useSSL=true&requireSSL=true&serverTimezone=UTC"
export DDL_AUTO="update"
cd backend && ./mvnw spring-boot:run
```

### Frontend

Ouvrez simplement `frontend/index.html` dans un navigateur.  
Ou servez-le avec Live Server VS Code / `python -m http.server 5500`.

---

## Comptes de demonstration

| Role       | Email                     | Mot de passe |
|------------|---------------------------|-------------|
| Etudiant   | ahmed.ben@enic.edu.tn     | demo123     |
| Professeur | mehdi.cherif@enic.edu.tn  | demo123     |
| Chair      | lina.slim@enic.edu.tn     | demo123     |

Crees automatiquement par DatabaseInitializer au premier demarrage.

---

## Endpoints API

### Auth
| Methode | URL            | Description           |
|---------|----------------|-----------------------|
| POST    | /auth/login    | Connexion utilisateur |
| POST    | /auth/register | Inscription           |

### Etudiant
| Methode | URL                          | Description                  |
|---------|------------------------------|------------------------------|
| GET     | /students/{id}/dashboard     | Tableau de bord etudiant     |
| GET     | /students/{id}/grades        | Toutes les notes             |
| GET     | /students/{id}/average       | Moyenne generale             |
| GET     | /students/risk               | Etudiants a risque eleve     |
| GET     | /students/specialty/{id}     | Etudiants par specialite     |
| POST    | /students/{id}/update-risk   | Recalcule le score de risque |

### Professeur
| Methode | URL                                   | Description              |
|---------|---------------------------------------|--------------------------|
| GET     | /professors/{id}/dashboard            | Tableau de bord prof     |
| POST    | /professors/{id}/grades               | Publier une note         |
| GET     | /professors/{id}/students             | Liste des etudiants      |
| GET     | /professors/{id}/resources/pending    | Ressources en attente    |
| POST    | /professors/resources/{id}/approve    | Approuver ressource      |
| POST    | /professors/resources/{id}/reject     | Rejeter ressource        |

### Evenements
| Methode | URL                  | Description              |
|---------|----------------------|--------------------------|
| GET     | /events              | Tous les evenements      |
| GET     | /events/upcoming     | Evenements a venir       |
| POST    | /events/create       | Creer un evenement       |
| PUT     | /events/{id}         | Modifier un evenement    |
| DELETE  | /events/{id}         | Supprimer un evenement   |
| GET     | /events/type/{type}  | Filtrer par type         |

### Ressources
| Methode | URL                       | Description              |
|---------|---------------------------|--------------------------|
| GET     | /resources                | Ressources approuvees    |
| POST    | /resources/upload         | Deposer une ressource    |
| GET     | /resources/type/{type}    | Filtrer par type         |
| POST    | /resources/{id}/download  | Incrementer telecharg.   |

### Utilitaires
| Methode | URL               | Description             |
|---------|-------------------|-------------------------|
| GET     | /health           | Sante API + DB          |
| GET     | /health/ping      | Ping rapide             |
| GET     | /subjects         | Toutes les matieres     |
| GET     | /specialties      | Toutes les specialites  |

---

## Integration IA (Anthropic Claude)

Le frontend appelle l'API Anthropic pour le Generateur de TD IA.

Dans `frontend/index.html`, la configuration :

```javascript
const AI_API   = 'https://api.anthropic.com/v1/messages';
const AI_MODEL = 'claude-sonnet-4-20250514';
```

Flux :
1. L'utilisateur configure : matiere, niveau, nb questions, focus
2. Prompt structure envoye a Claude en JSON
3. Claude repond : `{questions:[{numero, type, enonce, conseil}], titre, duree_estimee}`
4. L'interface affiche les questions avec code couleur

NOTE : En production, les appels Anthropic doivent passer par un proxy backend pour securiser la cle API.

---

## Base de donnees Aiven

Connexion MySQL Aiven :
```
Host : mysql-abef128-enicar-b07c.e.aivencloud.com
Port : 18087
DB   : defaultdb
User : avnadmin
SSL  : obligatoire (useSSL=true&requireSSL=true)
```

Tables auto-creees par Hibernate (DDL = update) :

| Table       | Description                           |
|-------------|---------------------------------------|
| users       | Utilisateurs (STUDENT/PROFESSOR/CHAIR)|
| students    | Profil etudiant + risk score          |
| professors  | Profil enseignant/chair               |
| specialties | AI, CYBER, DATA, CLOUD, WEB, SOFTWARE |
| subjects    | Matieres avec coefficient             |
| grades      | Notes CC1/CC2/CC3/EXAM                |
| events      | Evenements academiques                |
| resources   | Fichiers pedagogiques                 |
| clubs       | Clubs etudiants                       |

---

## Fonctionnalites par Role

### Etudiant
- Tableau de bord avec score de risque (anneau SVG anime)
- Mes Notes (CC1, CC2, CC3, Examen Final)
- Generateur de TD IA (Claude Sonnet)
- Espace Carriere (Skill Gap, stages recommandes, mentors)
- Smart Planning (calendrier + progression)
- Evenements et ressources

### Professeur / Chair
- Tableau de bord avec alertes etudiants a risque
- Publier des notes avec commentaires pedagogiques
- Suivi etudiants (scores risque, recalcul IA)
- Valider / rejeter les ressources etudiantes
- Creer et gerer des evenements (Chair)

---

## Technologies

| Couche   | Stack                                        |
|----------|----------------------------------------------|
| Frontend | HTML5 + CSS3 + JS Vanilla                    |
| Design   | Glassmorphism, dark theme cyan (#00F5C4)     |
| Polices  | Outfit + JetBrains Mono + Fraunces           |
| Backend  | Spring Boot 2.7 + Spring Data JPA + Security |
| DB Prod  | Aiven MySQL (cloud)                          |
| DB Dev   | H2 in-memory (MODE=MySQL)                    |
| IA       | Anthropic Claude (claude-sonnet-4-20250514)  |
| Build    | Maven Wrapper                                |

---

## Depannage

| Probleme                     | Solution                                            |
|------------------------------|-----------------------------------------------------|
| Connection refused :8080     | Verifiez que le backend tourne                      |
| CORS error navigateur        | allowedOriginPatterns("*") actif dans SecurityConfig|
| Erreur DB Aiven              | SSL=true dans l'URL et port 18087                   |
| DDL validate echoue          | Changez en `update` premiere migration              |
| IA ne genere pas             | Cle API Anthropic invalide ou CORS bloque           |
| H2 console inaccessible      | Activez profil `local` uniquement                   |


