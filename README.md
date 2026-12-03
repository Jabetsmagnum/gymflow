# GOGYM

Application complète de gestion de salle de sport et d'abonnements, réalisée dans le cadre d'un examen universitaire.

- **Backend** : Node.js, Express, PostgreSQL, JWT, Zod
- **Mobile** : Flutter (Android), Material 3, thème sombre sportif
- **Langue** : interface, messages d'erreur, commentaires et documentation en français

---

## Sommaire

1. [Fonctionnalités](#fonctionnalités)
2. [Architecture du projet](#architecture-du-projet)
3. [Prérequis](#prérequis)
4. [Installation de la base de données](#installation-de-la-base-de-données)
5. [Lancement de l'API](#lancement-de-lapi)
6. [Création du compte administrateur](#création-du-compte-administrateur)
7. [Documentation de l'API](#documentation-de-lapi)
8. [Tests automatisés](#tests-automatisés)
9. [Application mobile Flutter](#application-mobile-flutter)
10. [Déploiement sur Render](#déploiement-sur-render)
11. [Sécurité](#sécurité)
12. [Dépannage](#dépannage)

---

## Fonctionnalités

### Gestion (ADMIN)

- Application réservée au personnel : le premier ADMIN est créé au lancement, sans inscription publique
- Tableau de bord avec KPI : membres, revenus du mois, abonnements actifs, entrées du jour
- Graphiques : évolution des revenus sur 6 mois, répartition des statuts
- Export PDF du tableau de bord et du rapport global
- Liste des membres : recherche, filtres (`ACTIF`, `EXPIRE`, `SUSPENDU`, `BIENTOT_EXPIRE`), pagination
- Création et modification d'une fiche membre, photo choisie dans la galerie, suspension/réactivation
- Fiche membre détaillée : abonnements, historique des passages, QR code, carte PDF, reçu PDF
- Génération automatique de la carte PDF (recto/verso) à la création d'un membre
- Formules d'abonnement : CRUD complet réservé à l'ADMIN
- Souscription et renouvellement d'abonnement avec calcul automatique des dates
- Contrôle d'accès par scan QR ou saisie manuelle du matricule, résultat plein écran
- Historique des passages filtrable par statut et par membre
- Alertes d'expiration : abonnements proches de l'échéance et abonnements expirés
- Gestion des comptes utilisateurs (ADMIN uniquement)
- Montants exprimés en dollars américains (`USD`), avec centimes

### Réception

- Accueil dédié au contrôle de présence
- Scan du QR code ou saisie manuelle du matricule
- Résultat d'accès affiché immédiatement et passage journalisé automatiquement
- Inscription d'un client : création de la fiche membre avec photo et carte PDF
- Souscription et renouvellement d'un abonnement à partir des formules existantes
- Consultation de l'annuaire et de la fiche d'un membre
- Aucune création ni modification de formule, aucune modification, suspension ou suppression de membre, aucun accès aux alertes, statistiques, historique global des passages ni comptes utilisateurs

### Espace personnel (MEMBRE)

- Tableau de bord personnel : statut, jours restants, jauge de progression
- Carte de membre numérique avec QR code, exportable en PDF
- Historique personnel des passages
- Profil et déconnexion

Les anciens comptes `MEMBRE` conservent cet espace personnel. La création de nouveaux comptes membres n'est plus proposée dans l'application.

### Règles métier principales

- Un membre sans abonnement valide est `EXPIRE`
- Un abonnement actif couvre la période `date_debut <= aujourd'hui <= date_fin`
- Une deuxième souscription active est refusée (`409`)
- Le renouvellement démarre le lendemain de la date de fin, ou aujourd'hui si l'abonnement est déjà expiré
- Les statuts sont recalculés automatiquement à chaque lecture ou mutation (`synchroniserStatuts`)
- Un membre `SUSPENDU` est toujours refusé au contrôle d'accès
- Les passages autorisés et refusés sont journalisés dans `logs_acces`

---

## Architecture du projet

```
gymflow/
├── backend/
│   ├── api-test/
│   │   ├── test-api.js          # Suite de tests automatisés (92 vérifications)
│   │   └── requests.http        # Collection REST Client
│   ├── database/
│   │   ├── schema.sql           # Tables, index, contraintes, triggers
│   │   ├── seed.sql             # Réinitialisation, aucun compte créé
│   │   └── appliquer-sql.js     # Application d'un script SQL (local ou Render)
│   ├── src/
│   │   ├── config/              # Environnement et pool PostgreSQL
│   │   ├── controllers/         # Couche HTTP
│   │   ├── middlewares/         # Authentification, rôles, validation, erreurs
│   │   ├── routes/              # Définition des routes /api/v1
│   │   ├── services/            # Logique métier et requêtes SQL
│   │   ├── utils/               # JWT, pagination, mappers, dates
│   │   ├── validators/          # Schémas Zod
│   │   ├── app.js               # Configuration Express
│   │   └── server.js            # Démarrage du serveur
│   ├── .env.example
│   └── package.json
├── mobile_app/
│   ├── android/                 # Configuration Android (permissions, minSdk 24)
│   ├── lib/
│   │   ├── core/                # Thème, réseau, stockage, widgets partagés
│   │   └── features/            # Auth, dashboard, membres, plans, accès, alertes...
│   ├── test/widget_test.dart
│   └── pubspec.yaml
├── render.yaml                  # Blueprint de déploiement Render
├── explication.md               # Fonctionnement, sécurité et déploiement
├── division_de_travail.md       # Répartition du travail en cinq parties
└── README.md
```

---

## Prérequis

| Outil | Version conseillée |
|---|---|
| Node.js | 18 ou supérieur |
| PostgreSQL | 14 ou supérieur |
| Flutter | 3.50 ou supérieur (Dart 3.14) |
| Android SDK | API 36 |

---

## Installation de la base de données

### 1. Créer la base

```bash
createdb -U postgres gymflow
```

Ou depuis `psql` :

```sql
CREATE DATABASE gymflow;
```

### 2. Appliquer le schéma et réinitialiser les données

```bash
cd backend
psql -U postgres -d gymflow -f database/schema.sql
psql -U postgres -d gymflow -f database/seed.sql
```

Le script `schema.sql` est réexécutable : il supprime les tables existantes avant de les recréer.
Le script `seed.sql` réinitialise toutes les données et ne crée aucun compte. Aucune formule, aucun membre, aucun abonnement et aucun passage ne sont chargés : les données réelles sont saisies depuis l'application.

> Au premier lancement, l'application détecte l'absence d'administrateur et affiche l'écran de configuration. Le compte ADMIN est créé directement dans l'application avec le nom complet, l'email et le mot de passe de votre choix. Une fois ce compte créé, l'initialisation est définitivement verrouillée.

---

## Lancement de l'API

```bash
cd backend
cp .env.example .env
npm install
npm start
```

Sous PowerShell, utilisez `npm.cmd` si l'exécution des scripts est désactivée :

```powershell
Copy-Item .env.example .env
npm.cmd install
npm.cmd start
```

L'API écoute par défaut sur `http://localhost:5000`.

### Variables d'environnement

| Variable | Description | Exemple |
|---|---|---|
| `NODE_ENV` | Environnement | `development` |
| `PORT` | Port d'écoute (fourni par Render) | `5000` |
| `DATABASE_URL` | Chaîne de connexion PostgreSQL | `postgresql://postgres:postgres@localhost:5432/gymflow` |
| `DB_SSL` | Forcer SSL (`true` sur une base distante) | `false` |
| `JWT_SECRET` | Secret de signature des jetons | chaîne aléatoire longue |
| `JWT_EXPIRES_IN` | Durée de validité du jeton | `12h` |
| `CORS_ORIGIN` | Origines autorisées, séparées par des virgules | `*` |

### Vérifier la santé du service

```bash
curl http://localhost:5000/sante
```

Réponse attendue :

```json
{
  "succes": true,
  "statut": "ok",
  "application": "GOGYM API",
  "version": "1.0.0",
  "baseDeDonnees": "connectée",
  "horodatage": "..."
}
```

---

## Création du compte administrateur

Le seed ne crée aucun compte. Au premier lancement, l'application appelle `GET /auth/initialisation` :

- si aucun compte administrateur n'existe, l'écran de configuration s'affiche ;
- l'utilisateur saisit son nom complet, son email et un mot de passe d'au moins 8 caractères ;
- `POST /auth/initialisation` crée le compte `ADMIN` et ouvre immédiatement la session.

Une fois qu'un administrateur existe, l'endpoint refuse toute nouvelle création (`409`). Les autres comptes du personnel (`ADMIN` ou `RECEPTIONNISTE`) sont créés par l'administrateur via **Plus > Comptes utilisateurs** (`/api/v1/utilisateurs`). L'application ne propose plus la création de comptes `MEMBRE` ; les anciens comptes membres restent pris en charge par l'API et conservent leur espace personnel. L'ancienne inscription publique `POST /auth/register` a été supprimée.

---

## Documentation de l'API

Base : `http://localhost:5000/api/v1`

Toutes les routes protégées attendent l'en-tête :

```
Authorization: Bearer <jeton>
```

### Format des réponses

Succès :

```json
{
  "succes": true,
  "donnees": {},
  "message": "Optionnel",
  "pagination": {}
}
```

Erreur :

```json
{
  "succes": false,
  "message": "Description en français",
  "erreurs": []
}
```

### Authentification

| Méthode | Route | Accès | Description |
|---|---|---|---|
| GET | `/auth/initialisation` | Public | Indique si le premier ADMIN doit être créé |
| POST | `/auth/initialisation` | Public | Crée le premier ADMIN (une seule fois) |
| POST | `/auth/login` | Public | Connexion, renvoie un jeton JWT |
| GET | `/auth/me` | Authentifié | Profil du compte connecté |

### Membres

| Méthode | Route | Accès | Description |
|---|---|---|---|
| GET | `/membres` | ADMIN, RECEPTIONNISTE | Liste, recherche et filtres |
| POST | `/membres` | ADMIN, RECEPTIONNISTE | Créer un membre |
| GET | `/membres/:id` | ADMIN, RECEPTIONNISTE | Fiche détaillée |
| PUT | `/membres/:id` | ADMIN | Modifier un membre |
| PATCH | `/membres/:id/statut` | ADMIN | Changer le statut |
| DELETE | `/membres/:id` | ADMIN | Supprimer un membre |
| GET | `/membres/moi/espace` | MEMBRE | Espace personnel complet |
| GET | `/membres/moi/acces` | MEMBRE | Historique personnel des passages |

Paramètres de liste : `page`, `limite`, `search`, `statut`, `plan_id`.
Valeurs de `statut` : `ACTIF`, `EXPIRE`, `SUSPENDU`, `BIENTOT_EXPIRE`.

### Formules d'abonnement

| Méthode | Route | Accès | Description |
|---|---|---|---|
| GET | `/plans` | ADMIN, RECEPTIONNISTE, MEMBRE | Liste des formules |
| GET | `/plans/:id` | ADMIN, RECEPTIONNISTE, MEMBRE | Détail d'une formule |
| POST | `/plans` | ADMIN | Créer une formule |
| PUT | `/plans/:id` | ADMIN | Modifier une formule |
| DELETE | `/plans/:id` | ADMIN | Supprimer une formule non utilisée |

### Abonnements

| Méthode | Route | Accès | Description |
|---|---|---|---|
| GET | `/abonnements` | ADMIN | Liste et filtres |
| POST | `/abonnements` | ADMIN, RECEPTIONNISTE | Souscrire un abonnement |
| GET | `/abonnements/:id` | ADMIN | Détail |
| POST | `/abonnements/:id/renouveler` | ADMIN, RECEPTIONNISTE | Renouveler |
| PATCH | `/abonnements/:id/annuler` | ADMIN | Annuler |
| DELETE | `/abonnements/:id` | ADMIN | Supprimer |

### Contrôle d'accès

| Méthode | Route | Accès | Description |
|---|---|---|---|
| POST | `/acces/verifier` | ADMIN, RECEPTIONNISTE | Vérifier un badge ou un matricule |
| GET | `/acces/historique` | ADMIN | Historique des passages |

Corps accepté par `POST /acces/verifier` :

```json
{ "qrCodeToken": "cccccccc-cccc-4ccc-8ccc-cccccccccc01" }
```

ou

```json
{ "matricule": "GYM-2026-001" }
```

La variante `qr_code_token` est également acceptée pour faciliter l'intégration.

Réponse :

```json
{
  "succes": true,
  "donnees": {
    "membre": {},
    "autorise": true,
    "joursRestants": 25,
    "motif": null,
    "dateHeure": "2026-11-29T10:00:00.000Z",
    "logId": "..."
  }
}
```

Lorsque l'accès est autorisé, `motif` vaut `null` ; en cas de refus, il contient la raison exacte.

Motifs de refus : `Badge invalide`, `Compte suspendu`, `Abonnement expiré`, `Aucun abonnement actif`.

### Alertes

| Méthode | Route | Accès | Description |
|---|---|---|---|
| GET | `/alertes/expirations?jours=7` | ADMIN | Abonnements proches de l'expiration et expirés |
| GET | `/alertes/resume` | ADMIN | Compteurs d'alertes |

### Tableau de bord

| Méthode | Route | Accès | Description |
|---|---|---|---|
| GET | `/dashboard/stats` | ADMIN | KPI, graphiques et dernières entrées |
| GET | `/dashboard/rapport` | ADMIN | Données complètes du rapport PDF |

### Utilisateurs

| Méthode | Route | Accès | Description |
|---|---|---|---|
| GET | `/utilisateurs` | ADMIN | Liste des comptes |
| POST | `/utilisateurs` | ADMIN | Créer un compte |
| PUT | `/utilisateurs/:id` | ADMIN | Modifier / désactiver |
| DELETE | `/utilisateurs/:id` | ADMIN | Désactivation logique |

Codes HTTP utilisés : `200`, `201`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `500`.

---

## Tests automatisés

La suite couvre l'ensemble des routes, les rôles, les validations, les calculs de dates, le contrôle d'accès et les contraintes d'intégrité. Le serveur doit être démarré et la base initialisée avec `schema.sql` puis `seed.sql` (sans aucun compte). La suite crée elle-même le premier `ADMIN` via `/auth/initialisation`, puis ses comptes `RECEPTIONNISTE` et `MEMBRE`, ses formules, ses membres et ses abonnements, avant de les nettoyer : elle ne dépend d'aucune donnée métier préchargée.

```bash
cd backend
npm run test:api
```

Pour cibler un serveur distant :

```bash
API_URL=https://mon-api.onrender.com/api/v1 npm run test:api
```

Sous PowerShell :

```powershell
$env:API_URL = "https://mon-api.onrender.com/api/v1"
npm.cmd run test:api
```

Résultat attendu : **92 vérifications réussies (100 %)**.

La collection `backend/api-test/requests.http` permet de tester manuellement les mêmes scénarios avec l'extension REST Client de VS Code.

---

## Application mobile Flutter

### Installation

```bash
cd mobile_app
flutter pub get
```

### Lancer sur émulateur Android

```bash
flutter run
```

Par défaut, l'application contacte `http://10.0.2.2:5000/api/v1`, l'adresse de la machine hôte vue depuis l'émulateur.

### Lancer sur appareil physique ou API distante

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000/api/v1
```

ou avec Render :

```bash
flutter run --dart-define=API_BASE_URL=https://mon-api.onrender.com/api/v1
```

### Construire l'APK de release

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://mon-api.onrender.com/api/v1
```

L'APK est généré dans :

```
mobile_app/build/app/outputs/flutter-apk/app-release.apk
```

> L'APK de distribution est signé avec la clé de debug Android afin de pouvoir être installé directement. Pour une publication sur le Play Store, configurez un keystore de release dans `android/app/build.gradle.kts`.
>
> L'APK déjà compilé dans `build/` cible l'API Render `https://gymflow-api-vitg.onrender.com/api/v1`. Pour l'émulateur local, relancez la commande avec `http://10.0.2.2:5000/api/v1`.

Avec l'URL locale de l'émulateur :

```bash
flutter build apk --release --dart-define=API_BASE_URL=http://10.0.2.2:5000/api/v1
```

### Vérifications

```bash
flutter analyze
flutter test
```

### Configuration Android

- `minSdk 24` (Android 7.0), `applicationId com.gymflow.app`
- Permissions `INTERNET` et `CAMERA`
- Trafic HTTP en clair autorisé pour le développement local
- Thème Material 3 sombre, orange `#F97316`, vert `#22C55E`, fond `#0B0F14`
- Polices Outfit / Work Sans via `google_fonts`
- Icône de lancement et écran de démarrage aux couleurs de GOGYM

---

## Déploiement sur Render

Le fichier `render.yaml` décrit :

- un service web Node.js `gymflow-api` (dossier `backend`)
- une base PostgreSQL `gymflow-db`

### Étapes

1. Pousser le projet sur un dépôt Git (GitHub/GitLab).
2. Sur Render : **New > Blueprint**, sélectionner le dépôt.
3. Render crée le service et la base, puis injecte `DATABASE_URL`.
4. `JWT_SECRET` est généré automatiquement.
5. Après le premier déploiement, copiez l'**External Database URL** depuis le tableau de bord Render, puis appliquez le schéma et le seed (aucun compte) depuis votre machine. L'utilitaire fourni ne nécessite aucun client PostgreSQL :

```powershell
cd backend
$env:DATABASE_URL = "postgresql://...render.com/gymflow"
$env:DB_SSL = "true"
npm.cmd run db:schema
npm.cmd run db:seed
```

6. Vérifier `https://<service>.onrender.com/sante`.
7. Construire l'APK avec l'URL Render :

```bash
cd mobile_app
flutter build apk --release --dart-define=API_BASE_URL=https://<service>.onrender.com/api/v1
```

Le plan gratuit Render met le service en veille après inactivité. L'application mobile utilise un délai de 60 secondes pour absorber le réveil.

### Mettre à jour un service existant

**API** : si le service Render est relié au dépôt GitHub, un simple push déclenche le redéploiement.

```powershell
cd C:\Users\gjabe\gymflow
git add .
git commit -m "Mise à jour de l'application"
git push origin main
```

Sinon, dans le tableau de bord Render : service `gymflow-api-vitg` > **Manual Deploy** > **Deploy latest commit**. Vérifiez ensuite `https://gymflow-api-vitg.onrender.com/sante`.

**Base de données** : le seed est destructif et remet la base à zéro (aucun compte). Au lancement suivant, l'application propose de créer le compte administrateur.

```powershell
cd C:\Users\gjabe\gymflow\backend
$env:DATABASE_URL = "<External Database URL>"
$env:DB_SSL = "true"
npm.cmd run db:seed
```

L'**External Database URL** se trouve dans Render : base PostgreSQL > **Connect** > **External Database URL**. Pour recréer aussi les tables, exécutez `npm.cmd run db:schema` avant `npm.cmd run db:seed`.

---

## Sécurité

- Mots de passe hachés avec bcrypt (10 rounds)
- Jetons JWT signés, expiration configurable
- Contrôle d'accès par rôle sur chaque route
- Requêtes SQL entièrement paramétrées
- Validation stricte des entrées avec Zod
- En-têtes de sécurité Helmet, CORS configurable
- Limitation de débit globale et renforcée sur `/auth`
- Aucun secret versionné : `.env` est ignoré par Git
- Messages d'erreur en français sans fuite d'informations sensibles en production

---

## Dépannage

### `psql` n'est pas reconnu

Ajoutez le dossier `bin` de PostgreSQL au `PATH`, ou utilisez le chemin complet :

```powershell
& "C:\Program Files\PostgreSQL\16\bin\psql.exe" -U postgres -d gymflow -f database/schema.sql
```

### `npm` est bloqué sous PowerShell

Utilisez `npm.cmd` :

```powershell
npm.cmd install
npm.cmd start
```

### L'émulateur ne joint pas l'API

- Vérifiez que le serveur écoute sur `0.0.0.0:5000`
- Utilisez `http://10.0.2.2:5000/api/v1` depuis l'émulateur Android
- Pour un appareil physique, utilisez l'adresse IP locale de la machine et autorisez le port dans le pare-feu

### Erreur `relation "users" does not exist`

Le schéma n'a pas été appliqué. Exécutez :

```bash
psql -U postgres -d gymflow -f database/schema.sql
psql -U postgres -d gymflow -f database/seed.sql
```

### Le scanner QR ne s'ouvre pas

- Vérifiez que la permission CAMERA est accordée
- Testez sur un appareil physique : l'émulateur ne dispose pas toujours d'une caméra fonctionnelle
- La saisie manuelle du matricule reste disponible en secours

---

## Auteur

Projet d'examen — **GOGYM**, gestion de salle de sport et d'abonnements.
