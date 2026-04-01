# 🚀 Démarrage Rapide — Windows

## Étape 1 — Installer Java 17 (si pas encore fait)

```powershell
winget install Microsoft.OpenJDK.17
```
Vérification : `java -version`  → doit afficher `17.x.x`

---

## Étape 2 — Installer Maven (si pas encore fait)

```powershell
winget install Apache.Maven
```
> ⚠️ Après installation, **fermez et rouvrez PowerShell** avant de continuer.

Vérification : `mvn -version`  → doit afficher `Apache Maven 3.x.x`

---

## Étape 3 — Lancer le Backend

### 🟢 Méthode recommandée — Double-clic

Double-cliquez sur **`start-backend.bat`** dans l'explorateur Windows.

---

### 🔵 Méthode PowerShell

```powershell
# Ouvrez PowerShell dans le dossier enic-complete\
# (Clic droit sur le dossier → "Ouvrir dans Terminal")

.\start-backend.ps1           # mode H2 local (recommandé)
.\start-backend.ps1 aiven     # mode Aiven MySQL
```

---

### 🔵 Méthode CMD/PowerShell manuelle

```powershell
# Aller dans le backend
cd backend

# Lancer (PowerShell — utilisez ; et non &&)
mvn spring-boot:run

# Avec profil Aiven MySQL
mvn spring-boot:run "-Dspring-boot.run.profiles=aiven"
```

> **Note PowerShell** : utilisez `;` pour enchaîner, pas `&&`
> ```powershell
> cd backend; mvn spring-boot:run      ✅
> cd backend && mvn spring-boot:run    ❌ erreur PowerShell
> ```

---

## Étape 4 — Vérifier que le backend tourne

Ouvrez dans le navigateur :

| URL | Résultat attendu |
|-----|------------------|
| `http://localhost:8080/api/health` | `{"success":true,"data":{"status":"UP",...}}` |
| `http://localhost:8080/api/health/ping` | `pong — ENIC Connect API v2.0` |

---

## Étape 5 — Lancer le Frontend

### VS Code Live Server (recommandé)
1. Ouvrez `enic-complete\` dans VS Code
2. Installez l'extension **Live Server** (ritwickdey.LiveServer)
3. Clic droit sur `frontend/index.html` → **Open with Live Server**
4. Navigateur : `http://127.0.0.1:5500`

### Ou Python
```powershell
cd frontend
python -m http.server 5500
```

---

## 🔑 Comptes de test

| Rôle | Email | Mot de passe |
|------|-------|-------------|
| **Étudiant** | `ahmed.ben@enic.edu.tn` | `demo123` |
| **Professeur** | `mehdi.cherif@enic.edu.tn` | `demo123` |
| **Chair Club** | `lina.slim@enic.edu.tn` | `demo123` |

---

## ❓ Problèmes fréquents

### `mvn` n'est pas reconnu
```powershell
winget install Apache.Maven
# Fermez et rouvrez PowerShell, puis réessayez
```

### `mvnw` n'est pas reconnu
```powershell
# mvnw n'existe pas — utilisez mvn directement :
mvn spring-boot:run
# ou le wrapper .cmd :
.\mvnw.cmd spring-boot:run
```

### `&&` ne fonctionne pas dans PowerShell
```powershell
# Remplacez && par ; dans PowerShell :
cd backend; mvn spring-boot:run
```

### Port 8080 déjà utilisé
```powershell
# Trouver le PID du processus sur 8080
netstat -ano | findstr :8080
# Tuer le processus (remplacez PID par le numéro trouvé)
taskkill /PID <PID> /F
```

### Erreur CORS
Le backend doit tourner **avant** d'ouvrir le frontend.
Vérifiez : `http://localhost:8080/api/health`

### Base de données vide (aucune note affichée)
C'est normal au premier démarrage. Connectez-vous avec le compte **professeur** et publiez des notes via "Publier des Notes".
